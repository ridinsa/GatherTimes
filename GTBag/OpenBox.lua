-- OpenBox.lua : opens clams, lockboxes and other unlocked boxes that sit in your bags.  Part of GTBag's always-loaded
-- folder, so it works at login even when the bag window (GTBag_Core, load-on-demand) is never opened.  Its settings
-- are the openBox table in GTBagDB; the Boxes tab of the GTBag settings window edits them through GTBagOpenBox.
--
-- How a box is found:  its name matches the Boxes list (Lockbox, Clam...) and does not match the exclude list.  Items
-- whose game data looks like a box (miscellaneous, with a use effect) are only suggested in chat, never opened: that
-- data also fits teleport items and toys, which must not be used by accident.
--
-- Safety: one box at a time, each one must actually disappear before the next is tried, a rate limit per minute, and
-- a pause after several boxes in a row fail.  Nothing happens in combat or while a loot window is open.
local ADDON = ...

local PREFIX = "|cffffd100GTBag|r: "
local CHECK_AFTER = 1.5         -- seconds to wait after opening a box before checking that it was used up
local MAX_TRIES = 3             -- a box that will not open is tried this many times, then left alone for a minute
local TRY_WINDOW = 60
local PAUSE_AFTER_FAILS = 3     -- this many boxes in a row that do not disappear pause the opener
local PAUSE_SECONDS = 120
local DEFAULT_PATTERNS = { "Lockbox", "Clam", "Strongbox", "Coffer", "Chest", "Cache" }
local DEFAULT_EXCLUDE = { "Key", "Pick" }
local KEY_WORDS = { "Key", "Pick" }       -- what a key or lockpick is called (their name, in your bags or a saved bag)
local PICK_LOCK_SPELL = 1804            -- the Pick Lock spell: a character that knows it can open a locked box
-- items that are never a box, though their game data can look like one: Hearthstone (6948) is a teleport. Opening it
-- with /gtopen add would use it, so it is never suggested either.
local NEVER_SUGGEST_IDS = { [6948] = true }

local function Print(text) print(PREFIX .. text) end

local function Copy(list)
    local out = {}
    for i, v in ipairs(list) do out[i] = v end
    return out
end

local function IsFiniteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function CleanList(value, defaults)
    if type(value) ~= "table" then return Copy(defaults) end
    local out = {}
    for _, text in ipairs(value) do
        if type(text) == "string" then
            text = text:gsub("^%s+", ""):gsub("%s+$", "")
            if text ~= "" then out[#out + 1] = text end
        end
    end
    return out
end

local function Settings()
    if type(GTBagDB) ~= "table" then GTBagDB = {} end
    local b = GTBagDB.openBox
    if type(b) ~= "table" then b = {}; GTBagDB.openBox = b end
    if b.enabled == nil then b.enabled = true
    elseif type(b.enabled) ~= "boolean" then b.enabled = false end    -- fail closed: do not auto-open on corrupt state
    for _, key in ipairs({ "notify", "suggest", "stopInCombat" }) do
        if type(b[key]) ~= "boolean" then b[key] = true end
    end
    local rate = b.maxPerMinute
    if not IsFiniteNumber(rate) then rate = 10 end
    b.maxPerMinute = math.floor(math.max(1, math.min(30, rate)) + 0.5)
    b.patterns = CleanList(b.patterns, DEFAULT_PATTERNS)
    b.exclude = CleanList(b.exclude, DEFAULT_EXCLUDE)
    if type(b.lockpickers) ~= "table" then
        b.lockpickers = {}
    else
        for key, value in pairs(b.lockpickers) do
            if type(key) ~= "string" or key == "" or value ~= true then b.lockpickers[key] = nil end
        end
    end
    return b
end

local function Contains(list, text)
    local lower = text:lower()
    for _, p in ipairs(list) do
        if p ~= "" and lower:find(p:lower(), 1, true) then return true end
    end
    return false
end

local function IsOpenable(name)
    local b = Settings()
    return Contains(b.patterns, name) and not Contains(b.exclude, name)
end

-- item names load asynchronously; nil means "not cached yet, ask again soon"
local function ItemName(link)
    local get = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if type(get) ~= "function" then return nil end
    local ok, name = pcall(get, link)
    if ok then return name end
    return nil
end

-- this character's key in GTBagDB.chars (the same "Name-Realm" form GTBag uses)
local function MyKey()
    return (UnitName("player") or "?") .. "-" .. (GetRealmName() or "?")
end

local function NameFromLink(link)
    return type(link) == "string" and link:match("%[(.-)%]") or nil
end

-- ---------------------------------------------------------------------------------------------- session state
local session = { opened = 0, failed = 0, locked = 0, byName = {} }
local reportedLocked, suggested, tries = {}, {}, {}
local openTimes = {}                    -- when each box was opened in the last minute (rate limit)
local pending                           -- the box just used: { bag, slot, name, t }, checked after CHECK_AFTER
local fails = 0                         -- boxes in a row that did not disappear
local pausedUntil = 0

local function PruneOpenTimes(now)
    local write = 1
    for i = 1, #openTimes do
        local t = openTimes[i]
        if now - t < 60 then openTimes[write] = t; write = write + 1 end
    end
    for i = #openTimes, write, -1 do openTimes[i] = nil end
end

local function TooManyTries(key)
    local now = GetTime()
    for oldKey, oldTry in pairs(tries) do
        if now - oldTry.first > TRY_WINDOW then tries[oldKey] = nil end
    end
    local t = tries[key]
    if not t then tries[key] = { first = now, count = 1 }; return false end
    t.count = t.count + 1
    return t.count > MAX_TRIES
end

-- ---------------------------------------------------------------------------------------------- keys and alts
-- a key (or lockpick) in your own bags.  Returns true, false, or "wait" while item names are loading.
local function ContainerNumSlots(bag)
    local fn = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
    if type(fn) ~= "function" then return 0 end
    local ok, n = pcall(fn, bag)
    return ok and tonumber(n) or 0
end

local function ContainerItemInfo(bag, slot)
    local fn = (C_Container and C_Container.GetContainerItemInfo) or GetContainerItemInfo
    if type(fn) ~= "function" then return nil end
    local ok, info = pcall(fn, bag, slot)
    return ok and info or nil
end

local function HaveKeyHere()
    local waiting = false
    local bags = {}
    bags[#bags + 1] = 0
    for bag = 1, NUM_BAG_SLOTS or 4 do bags[#bags + 1] = bag end
    if Enum and Enum.BagIndex and Enum.BagIndex.ReagentBag then bags[#bags + 1] = Enum.BagIndex.ReagentBag end
    if KEYRING_CONTAINER then bags[#bags + 1] = KEYRING_CONTAINER end
    for _, bag in ipairs(bags) do
        for slot = 1, ContainerNumSlots(bag) do
            local info = ContainerItemInfo(bag, slot)
            if info and info.hyperlink then
                local name = ItemName(info.hyperlink)
                if not name then waiting = true
                elseif Contains(KEY_WORDS, name) then return true end
            end
        end
    end
    return waiting and "wait" or false
end

-- does this character know Pick Lock (it can open a locked box without a key)?
local function KnowsPickLock()
    local fn = IsPlayerSpell or IsSpellKnown
    if not fn then return false end
    local ok, known = pcall(fn, PICK_LOCK_SPELL)
    return ok and known and true or false
end

-- remember at login (and when spells change) whether this character can pick locks
local function RecordLockpicking()
    local lockpickers = Settings().lockpickers
    lockpickers[MyKey()] = KnowsPickLock() or nil
end

-- another character that is known to pick locks
local function AltWithLockpick(me)
    for key in pairs(Settings().lockpickers) do
        if key ~= me then return key:match("^(.-)%-") or key end
    end
    return nil
end

-- another character whose saved bags hold a key for this box (from GTBag's snapshots: no login needed)
local function AltWithKey(me)
    for key, rec in pairs(GTBagDB.chars or {}) do
        if key ~= me and type(rec) == "table" and type(rec.bags) == "table" then
            for _, c in pairs(rec.bags) do
                if type(c) == "table" then
                    for slot = 1, c.n or 0 do
                        local p = c[slot]
                        local name = type(p) == "table" and NameFromLink(p[3])
                        if name and Contains(KEY_WORDS, name) then return key:match("^(.-)%-") or key end
                    end
                end
            end
        end
    end
    return nil
end

-- ---------------------------------------------------------------------------------------------- suggestions
-- game data: a miscellaneous item with a use effect could be a box.  Suggested in chat only (see the header).
local function LooksLikeBox(link)
    local getInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if type(getInstant) ~= "function" then return false end
    local ok, itemID, _, _, _, _, classID, subclassID = pcall(getInstant, link)
    if not ok or not itemID or classID ~= 15 or subclassID ~= 0 then return false end
    if NEVER_SUGGEST_IDS[itemID] then return false end
    local getSpell = (C_Item and C_Item.GetItemSpell) or GetItemSpell
    if type(getSpell) ~= "function" then return false end
    local okSpell, spell = pcall(getSpell, itemID)
    return okSpell and spell ~= nil
end

-- ---------------------------------------------------------------------------------------------- opening
local function RecordOpen(now, key, bag, slot, name)
    pending = { key = key, bag = bag, slot = slot, name = name, t = now }
    openTimes[#openTimes + 1] = now
    session.opened = session.opened + 1
    session.byName[name] = (session.byName[name] or 0) + 1
    local use = (C_Container and C_Container.UseContainerItem) or UseContainerItem
    if type(use) == "function" then pcall(use, bag, slot) end
end

-- one pass: find the first box to act on.  Returns "open", "wait" (names still loading), "limit" with the seconds to
-- wait (rate limit), or false when there is nothing to do.
local function OpenOne(now)
    local b = Settings()
    local waiting = false
    local keyHere
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, ContainerNumSlots(bag) do
            local info = ContainerItemInfo(bag, slot)
            if info and info.hyperlink then
                local name = ItemName(info.hyperlink)
                if not name then
                    waiting = true
                elseif IsOpenable(name) then
                    local key = bag .. ":" .. slot .. ":" .. name
                    local ready = true
                    if info.isLocked then
                        if keyHere == nil then keyHere = HaveKeyHere() end
                        ready = false
                        if keyHere == "wait" then waiting = true
                        elseif keyHere then ready = true               -- a key is in your bags: try the box
                        elseif KnowsPickLock() then ready = true       -- no key, but this character can pick the lock
                        elseif not reportedLocked[name] then
                            reportedLocked[name] = true
                            session.locked = session.locked + 1
                            local me = MyKey()
                            local keyAlt, pickAlt = AltWithKey(me), AltWithLockpick(me)
                            local hint = keyAlt and (keyAlt .. " has a key for it in their saved bags.")
                                or pickAlt and (pickAlt .. " can pick its lock (lockpicking, from saved data).")
                                or "It needs a key or lockpicking."
                            if b.notify then Print(name .. " is locked. " .. hint) end
                        end
                    end
                    if ready then
                        PruneOpenTimes(now)
                        local recent = 0
                        for _, t in ipairs(openTimes) do if now - t < 60 then recent = recent + 1 end end
                        if recent >= b.maxPerMinute then
                            local oldest
                            for _, t in ipairs(openTimes) do if now - t < 60 and (not oldest or t < oldest) then oldest = t end end
                            return "limit", math.max(1, (oldest or now) + 60 - now)
                        end
                        if not TooManyTries(key) then
                            RecordOpen(now, key, bag, slot, name)
                            if b.notify then Print("opening " .. name) end
                            return "open"
                        end
                    end
                elseif b.suggest and not suggested[info.hyperlink] and not Contains(b.exclude, name) and LooksLikeBox(info.hyperlink) then
                    suggested[info.hyperlink] = true
                    Print(name .. " may be a box. If it opens when used, add it with /gtopen add " .. name)
                end
            end
        end
    end
    return waiting and "wait" or false
end

-- ---------------------------------------------------------------------------------------------- the loop
-- "epoch" changes when the queue is cancelled (entering combat with "stop in combat" on): timers from before that
-- are ignored, so nothing queued earlier opens a box later
local scheduled = false
local epoch = 0
local Scan

local function Later(delay)
    scheduled = true
    local mine = epoch
    C_Timer.After(delay, function() if mine == epoch then Scan() end end)
end

local function CancelQueue()
    epoch = epoch + 1
    scheduled = false
    pending = nil
end

Scan = function()
    scheduled = false
    local b = Settings()
    if not b.enabled then return end
    -- not while a loot window is open (the game's own looting comes first); in combat only if "stop in combat" is off
    if LootFrame and LootFrame:IsShown() then return end
    if InCombatLockdown() and b.stopInCombat then return end
    local now = GetTime()

    -- the box opened last time must be gone; if it is still there, that was a failure
    if pending then
        local wait = pending.t + CHECK_AFTER - now
        if wait > 0 then return Later(wait) end
        local info = ContainerItemInfo(pending.bag, pending.slot)
        local still = info and info.hyperlink and ItemName(info.hyperlink) == pending.name
        if still then
            tries[pending.key] = { first = now, count = MAX_TRIES + 1 }   -- this box refused: leave it alone for a minute
            fails = fails + 1
            session.failed = session.failed + 1
            session.opened = session.opened - 1
            local n = (session.byName[pending.name] or 1) - 1
            session.byName[pending.name] = n > 0 and n or nil
            if fails >= PAUSE_AFTER_FAILS then
                pending = nil
                pausedUntil = now + PAUSE_SECONDS
                fails = 0
                Print(string.format("%d boxes in a row did not open. Paused for %d minutes; check the box names with /gtopen status.",
                    PAUSE_AFTER_FAILS, PAUSE_SECONDS / 60))
                return Later(PAUSE_SECONDS)
            end
        else
            fails = 0
        end
        pending = nil
    end

    if now < pausedUntil then return Later(pausedUntil - now) end

    local result, wait = OpenOne(now)
    if result == "open" then Later(CHECK_AFTER)
    elseif result == "wait" then Later(0.5)
    elseif result == "limit" then Later(wait)
    end
end

local function Request(delay)
    if scheduled then return end
    Later(delay or 0.3)
end

-- ---------------------------------------------------------------------------------------------- summary
local function SessionText()
    local names = {}
    for name, n in pairs(session.byName) do names[#names + 1] = { name, n } end
    table.sort(names, function(a, b) if a[2] ~= b[2] then return a[2] > b[2] end return a[1] < b[1] end)
    local parts = {}
    for _, e in ipairs(names) do parts[#parts + 1] = string.format("%s x%d", e[1], e[2]) end
    local head = string.format("This session: %d opened, %d locked, %d failed", session.opened, session.locked, session.failed)
    if #parts > 0 then head = head .. " (" .. table.concat(parts, ", ") .. ")" end
    return head
end

-- ---------------------------------------------------------------------------------------------- settings API
-- used by the Boxes tab of the GTBag settings window (GTBag_Core/Settings.lua)
local function ParseList(text)
    local out = {}
    for part in (text or ""):gmatch("[^,]+") do
        local t = part:gsub("^%s+", ""):gsub("%s+$", "")
        if t ~= "" then out[#out + 1] = t end
    end
    return out
end

local function ListText(list) return table.concat(list, ", ") end

local function LockpickText()
    return KnowsPickLock() and "This character can pick locks." or "This character cannot pick locks."
end

GTBagOpenBox = {
    Get = function(key) return Settings()[key] end,
    Set = function(key, value)
        Settings()[key] = value
        if key == "stopInCombat" and value and InCombatLockdown() then CancelQueue() end
        Request(0)
    end,
    PatternsText = function() return ListText(Settings().patterns) end,
    SetPatternsText = function(text) Settings().patterns = ParseList(text); Request(0) end,
    ExcludeText = function() return ListText(Settings().exclude) end,
    SetExcludeText = function(text) Settings().exclude = ParseList(text); Request(0) end,
    SessionText = SessionText,
    OpenedCount = function() return session.opened or 0 end,   -- boxes opened this session (the bag footer shows it)
    LockpickText = LockpickText,
    ResetLists = function()
        local b = Settings()
        b.patterns, b.exclude = Copy(DEFAULT_PATTERNS), Copy(DEFAULT_EXCLUDE)
        Request(0)
    end,
}

-- ---------------------------------------------------------------------------------------------- slash commands
local function ShowStatus()
    local b = Settings()
    Print(string.format("%s, notices %s, suggestions %s, up to %d a minute, stop in combat %s",
        b.enabled and "on" or "off", b.notify and "on" or "off", b.suggest and "on" or "off", b.maxPerMinute,
        b.stopInCombat and "on" or "off"))
    Print("opens items named like: " .. ListText(b.patterns))
    Print("never opens: " .. ListText(b.exclude))
    Print(SessionText())
    Print(LockpickText())
end

local function Help()
    Print("box commands:")
    print("  /gtopen on | off         open boxes automatically")
    print("  /gtopen notify on | off  chat lines when a box is opened or locked")
    print("  /gtopen add <text>       also open items whose name contains <text>")
    print("  /gtopen remove <text>    stop opening items with that name text")
    print("  /gtopen exclude <text>   never open items whose name contains <text>")
    print("  /gtopen combat on | off  stop opening boxes when combat starts")
    print("  /gtopen status           show the settings and this session's count")
    print("  /gtopen reset            restore the default lists")
end

local function RemoveFrom(list, text)
    for i = #list, 1, -1 do
        if list[i]:lower() == text:lower() then table.remove(list, i); return true end
    end
    return false
end

SLASH_GTOPENBOX1 = "/gtopen"
SlashCmdList["GTOPENBOX"] = function(msg)
    local b = Settings()
    local cmd, rest = (msg or ""):match("^%s*(%S*)%s*(.-)%s*$")
    cmd = cmd:lower()
    if cmd == "" or cmd == "help" then Help()
    elseif cmd == "on" then b.enabled = true; Print("on"); Request(0)
    elseif cmd == "off" then b.enabled = false; Print("off")
    elseif cmd == "notify" then
        local v = rest:lower()
        if v == "on" or v == "off" then b.notify = v == "on"; Print("notices " .. v)
        else Print("use /gtopen notify on or off") end
    elseif cmd == "add" and rest ~= "" then
        if not Contains(b.patterns, rest) then table.insert(b.patterns, rest) end
        Print("will also open items named like '" .. rest .. "'"); Request(0)
    elseif cmd == "remove" and rest ~= "" then
        Print(RemoveFrom(b.patterns, rest) and ("no longer opening '" .. rest .. "'") or ("'" .. rest .. "' is not in the list"))
    elseif cmd == "exclude" and rest ~= "" then
        if not Contains(b.exclude, rest) then table.insert(b.exclude, rest) end
        Print("never opening items named like '" .. rest .. "'")
    elseif cmd == "combat" then
        local v = rest:lower()
        if v == "on" or v == "off" then GTBagOpenBox.Set("stopInCombat", v == "on"); Print("stop in combat " .. v)
        else Print("use /gtopen combat on or off") end
    elseif cmd == "status" then ShowStatus()
    elseif cmd == "reset" then GTBagOpenBox.ResetLists(); Print("box lists restored to the defaults")
    else Help() end
end

-- ---------------------------------------------------------------------------------------------- events
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("BAG_UPDATE_DELAYED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("LOOT_CLOSED")
frame:RegisterEvent("SPELLS_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then Settings() end
    elseif event == "PLAYER_LOGIN" then
        RecordLockpicking()
        Request(1)
    elseif event == "SPELLS_CHANGED" then
        RecordLockpicking()
    elseif event == "PLAYER_REGEN_DISABLED" then
        if Settings().stopInCombat then CancelQueue() end
    else
        Request()
    end
end)
