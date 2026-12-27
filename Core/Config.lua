-- Config.lua
local _, GT = ...
local COLORS = GT.COLORS
local DEFAULT_COLOR = GT.DEFAULT_COLOR
local nodes = GT.nodes
local spawnBySid = GT.spawnBySid

local DB_VERSION = 3          -- 1 = before realm tagging, 2 = timers carry their realm, 3 = the realm tag also carries Hardcore
local STASH_MAX_AGE = 6 * 3600   -- parked timers older than this are long expired: dropped
local MAX_AH_PRICE_REALMS = 8   -- auction prices are a replaceable cache; bound account-wide realm history

function GT.cfg() return GatherTimesDB._cfg end
function GT.RouteResourceSelected(key)
    local selection = GT.cfg().routeItem
    return selection == nil or selection == "all" or selection == key
        or (type(selection) == "table" and selection[key] == true)
end
function GT.ToggleRouteResourceSelection(key)
    if not nodes[key] then return false end
    local selection, selected = GT.cfg().routeItem, {}
    if type(selection) == "table" then
        for selectedKey, value in pairs(selection) do
            if value then selected[selectedKey] = true end
        end
    elseif selection == "all" or selection == nil then
        for _, selectedKey in ipairs(GT.order) do
            if GT.IsEnabled(selectedKey) then selected[selectedKey] = true end
        end
    elseif type(selection) == "string" then
        selected[selection] = true
    end
    if selected[key] then selected[key] = nil else selected[key] = true end
    GT.cfg().routeItem = selected
    return true
end

-- Per-character options, saved in GatherTimesDB._char["Name-Realm"].  A character that never set the option gets the default.
local function CharKey()
    local name = UnitName and UnitName("player")
    if not name then return nil end
    return name .. "-" .. (GT.RealmName and GT.RealmName() or ((GetRealmName and GetRealmName()) or ""))
end
function GT.CharGet(key, default)
    local k = CharKey()
    local all = GatherTimesDB and GatherTimesDB._char
    local t = k and type(all) == "table" and all[k]
    if type(t) == "table" and t[key] ~= nil then return t[key] end
    return default
end
function GT.CharSet(key, value)
    local k = CharKey()
    if not (k and GatherTimesDB) then return end
    if type(GatherTimesDB._char) ~= "table" then GatherTimesDB._char = {} end
    if type(GatherTimesDB._char[k]) ~= "table" then GatherTimesDB._char[k] = {} end
    GatherTimesDB._char[k][key] = value
end

function GT.PruneAuctionPriceRealms(db)
    local all = type(db) == "table" and db.ahPrices
    if type(all) ~= "table" then return 0 end
    local realms = {}
    for realm, scan in pairs(all) do
        local last = 0
        if type(scan) == "table" then
            if GT.IsFiniteNumber(scan.t) then last = math.max(last, scan.t) end
            if GT.IsFiniteNumber(scan.lastFullScan) then last = math.max(last, scan.lastFullScan) end
        end
        realms[#realms + 1] = { name = realm, last = last }
    end
    if #realms <= MAX_AH_PRICE_REALMS then return 0 end
    table.sort(realms, function(a, b)
        if a.last ~= b.last then return a.last > b.last end
        return tostring(a.name) < tostring(b.name)
    end)
    local removed = 0
    for i = MAX_AH_PRICE_REALMS + 1, #realms do
        all[realms[i].name] = nil
        removed = removed + 1
    end
    return removed
end

local function InitCfg()
    local db = GatherTimesDB
    if type(db._cfg) ~= "table" then db._cfg = {} end
    local c = db._cfg
    if type(db._char) ~= "table" then db._char = {} end
    for charKey, char in pairs(db._char) do
        if type(charKey) ~= "string" or charKey == "" or type(char) ~= "table" then
            db._char[charKey] = nil
        end
    end
    if type(db._otherRealms) ~= "table" then db._otherRealms = {} else
        for realmName, realmData in pairs(db._otherRealms) do
            if type(realmName) ~= "string" or realmName == "" or type(realmData) ~= "table" then
                db._otherRealms[realmName] = nil
            end
        end
    end
    if type(c.enabled) ~= "table" then
        c.enabled = type(db._enabled) == "table" and db._enabled or {}
    end
    for key, enabled in pairs(c.enabled) do
        if type(key) ~= "string" or type(enabled) ~= "boolean" then
            c.enabled[key] = nil
        end
    end

    function GT.SanitizeSpotNote(note)
        if type(note) ~= "string" then return nil end
        note = note:sub(1, 960)
            :gsub("|[cC]%x%x%x%x%x%x%x%x", "")
            :gsub("|[rR]", "")
            :gsub("|", "")
            :gsub("[%c]", " "):gsub("%s+", " ")
            :gsub("^%s+", ""):gsub("%s+$", "")
        if #note > 240 then
            note = note:sub(1, 240)
            while note:byte(-1) and note:byte(-1) >= 128 and note:byte(-1) < 192 do
                note = note:sub(1, -2)
            end
            local lead = note:byte(-1)
            if lead and lead >= 192 and lead <= 244 then note = note:sub(1, -2) end
        end
        return note ~= "" and note or nil
    end
    db._enabled = nil
    if type(c.timers) ~= "table" then c.timers = {} end
    if type(c.colors) ~= "table" then c.colors = {} end
    if type(c.sounds) ~= "table" then c.sounds = {} end
    if type(c.alertItems) ~= "table" then c.alertItems = {} end
    if type(c.learn) ~= "table" then c.learn = {} end
    if type(c.learnZone) ~= "table" then c.learnZone = {} end       -- learnZone[key][mapID] = { samples }
    if c.learnMode ~= "zone" then c.learnMode = "item" end          -- "item" (default) | "zone"
    if c.softTargetArcOriginal ~= "0" and c.softTargetArcOriginal ~= "1" and c.softTargetArcOriginal ~= "2" then
        c.softTargetArcOriginal = nil
    end
    if c.autoLearn == nil then c.autoLearn = false end
    if c.detectEmpty == nil then c.detectEmpty = true end
    local legacyItemTags = c.itemTags ~= false
    if c.pinItemIcons == nil then c.pinItemIcons = legacyItemTags end
    if c.chipItemIcons == nil then c.chipItemIcons = c.itemTags ~= nil and legacyItemTags or false end
    c.itemTags = nil
    if c.otherDots == nil then c.otherDots = true end        -- small dots on world-map pins that have no label (Pins.lua)
    if c.groupMode == nil then c.groupMode = true end
    if type(c.groupCounts) ~= "table" then c.groupCounts = {} end
    c.mmAngle = GT.Clamp(c.mmAngle, 0, 360, 225)
    if c.fadeMoving == nil then c.fadeMoving = true end
    c.moveAlpha = math.max(0.1, math.min(0.9, tonumber(c.moveAlpha) or 0.35))
    if c.chime == nil then c.chime = true end
    if c.soundOutOfRange == nil then c.soundOutOfRange = true end   -- ready sound even outside the alert range
    if not GT.IsValidLang(c.lang) then c.lang = "enUS" end        -- interface language (Locales\)
    c.chimeRange = tonumber(c.chimeRange) or 35
    if c.msgDetect == nil then c.msgDetect = true end
    if c.softTargetNotice == nil then c.softTargetNotice = true end
    if type(c.softTargetPulse) ~= "boolean" then c.softTargetPulse = true end
    if c.leaveAlert == nil then c.leaveAlert = true end
    c.leaveEarly = GT.Clamp(c.leaveEarly, 0, 300, 10)      -- seconds
    if c.menuMap == nil then c.menuMap = true end
    if c.nodeTips == nil then c.nodeTips = true end       -- item tooltip on hover: Nodes panel, world map and inventory
    if type(c.groupStore) ~= "table" then c.groupStore = {} end
    c.groupCap = math.max(1, math.min(3, tonumber(c.groupCap) or 1))
    if c.screenAlert == nil then c.screenAlert = false end
    if type(c.alertStyle) ~= "string" then c.alertStyle = "text" end       -- text | banner | toast | flash (Alerts.lua)
    c.alertTime = math.max(2, math.min(10, tonumber(c.alertTime) or 4))     -- seconds an on-screen alert stays
    -- server maintenance alert (Alerts.lua): flash + banner when the system chat announces a restart / maintenance
    if c.maintAlert == nil then c.maintAlert = true end
    c.maintColorIdx = math.max(1, math.min(7, math.floor(tonumber(c.maintColorIdx) or 1)))   -- 1..7, see GT.MAINT_COLORS
    c.zoneOnly = true   -- always on; the option is no longer shown in Settings
    if c.clearOnZone == nil then c.clearOnZone = false end   -- Timing panel: clear timers + alerts when the zone changes
    if c.lowHP == nil then c.lowHP = false end
    c.alertRange = GT.Clamp(c.alertRange, 0, 500, 0)
    c.alertMinRange = GT.Clamp(c.alertMinRange, 0, 500, 0)
    for key, enabled in pairs(c.alertItems) do
        if not nodes[key] or type(enabled) ~= "boolean" then c.alertItems[key] = nil end
    end
    c.nodeOffsetYd = tonumber(c.nodeOffsetYd) or 3   -- yards from you to the node while gathering
    c.fontMini = GT.Clamp(c.fontMini, 8, 24, 8)        -- same range as the Display slider
    if type(c.font) ~= "string" then c.font = "default" end          -- font style (Locales.lua GT.FONT_CHOICES)
    if type(c.newSessionOnLogin) ~= "boolean" then c.newSessionOnLogin = false end   -- false = resume the last session
    if type(c.gm2Auto) ~= "boolean" then c.gm2Auto = true end                        -- false = GatherMate2 import only by button (manual)
    if type(c.guildOnline) ~= "boolean" then c.guildOnline = true end
    if c.guildOnlineSecs ~= 3 and c.guildOnlineSecs ~= 6 and c.guildOnlineSecs ~= 10 and c.guildOnlineSecs ~= 20 then c.guildOnlineSecs = 10 end
    if type(c.guildSpeak) ~= "boolean" then c.guildSpeak = true end
    if type(c.whisperSound) ~= "string" then c.whisperSound = "Tururu.ogg" end      -- sound for a received whisper: "Off", "Game default" or a Media file (Modules.lua)
    c.fontScale = math.max(80, math.min(130, tonumber(c.fontScale) or 100))   -- text size, percent
    c.lowHPPct = GT.Clamp(c.lowHPPct, 10, 80, 35)      -- same range as the Settings slider
    -- performance helpers (Graphics.lua): quality level 0..3 with a backup of the player's own CVars, and the
    -- last choices for screen effects / weather / camera zoom (nil = never touched, the game's value stays)
    c.gfxLevel = GT.Clamp(c.gfxLevel, 0, 3, 0)
    if type(c.gfxBackup) ~= "table" then c.gfxBackup = {} end
    if type(c.fxScreen) ~= "boolean" then c.fxScreen = nil end
    if type(c.fxHaze) ~= "boolean" then c.fxHaze = nil end
    c.fxWeather = tonumber(c.fxWeather) and GT.Clamp(c.fxWeather, 0, 3, 0) or 0
    c.fxZoom = tonumber(c.fxZoom) and GT.Clamp(c.fxZoom, 10, 40, 40) or 40
    c.sessions = GT.IsFiniteNumber(c.sessions) and math.floor(tonumber(c.sessions)) or 0
    if c.includeUnchecked == nil then c.includeUnchecked = false end
    if type(c.miniChipAuto) ~= "boolean" then c.miniChipAuto = false end
    if type(c.miniChipTip) ~= "boolean" then c.miniChipTip = false end
    if type(c.miniSummaryAll) ~= "boolean" then c.miniSummaryAll = true end     -- minimized bar tooltip: all items / checked items only
    if type(c.miniSortUrgency) ~= "boolean" then c.miniSortUrgency = false end     -- minimized bar: urgency within each item
    if type(c.miniBagZone) ~= "boolean" then c.miniBagZone = false end               -- bag items on the bar: only this zone's items
    if type(c.miniHideIdle) ~= "boolean" then c.miniHideIdle = false end
    if type(c.miniGroupsPickClose) ~= "boolean" then c.miniGroupsPickClose = false end   -- Groups card: a left-click on a chip closes it           -- minimized bar: only running / ready groups
    -- minimized bar mode: "bar" = normal paged chips, "groups" = a separate frame with every chip
    if c.miniBarMode ~= "bar" and c.miniBarMode ~= "groups" then c.miniBarMode = (c.miniGroupsFrame == true) and "groups" or "bar" end
    c.miniGroupsFrame = nil
    c.miniBlinkSecs = GT.Clamp(c.miniBlinkSecs, 0, 30, 30)         -- minimized bar: blink at or below this many seconds (0 = off)
    c.miniYellowSecs = GT.Clamp(c.miniYellowSecs, 0, 300, 60)     -- urgency colours: yellow at or below this many seconds
    c.miniRedSecs = GT.Clamp(c.miniRedSecs, 0, 300, 15)           -- ... red at or below this many seconds
    if c.miniRedSecs > c.miniYellowSecs then c.miniRedSecs = c.miniYellowSecs end
    c.miniBgAlpha = GT.Clamp(c.miniBgAlpha, 0, 100, 100)           -- minimized bar: background opacity, percent
    c.miniXPFrameAlpha = GT.Clamp(c.miniXPFrameAlpha, 0, 100, 30) -- XP summary frame (XP mode + "G"): background opacity, percent
    c.miniXPAlmostN = math.floor(GT.Clamp(c.miniXPAlmostN, 1, 20, 2) + 0.5)
    if type(c.miniShowXP) ~= "boolean" then c.miniShowXP = true end
    if type(c.miniXPHero) ~= "boolean" then c.miniXPHero = true end
    if type(c.miniXPRate) ~= "boolean" then c.miniXPRate = true end
    if type(c.miniXPLevelIn) ~= "boolean" then c.miniXPLevelIn = true end
    if type(c.miniXPRested) ~= "boolean" then c.miniXPRested = true end
    if type(c.miniXPPet) ~= "boolean" then c.miniXPPet = false end
    if type(c.miniXPGold) ~= "boolean" then c.miniXPGold = true end
    if type(c.miniXPIdle) ~= "boolean" then c.miniXPIdle = true end
    if type(c.miniXPLevelAlert) ~= "boolean" then c.miniXPLevelAlert = false end
    if type(c.miniXPAlmost) ~= "boolean" then c.miniXPAlmost = false end
    c.tipSecs = GT.Clamp(c.tipSecs, 0, 60, 1)                      -- GTTips: unit tooltip hides this many seconds after the cursor leaves the unit
    if type(c.miniFadeCombat) ~= "boolean" then c.miniFadeCombat = false end      -- minimized bar: fade while in combat
    if type(c.miniFadeMouse) ~= "boolean" then c.miniFadeMouse = false end        -- minimized bar: fade while the mouse is not over it
    if type(c.miniFadeIdle) ~= "boolean" then c.miniFadeIdle = false end             -- minimized bar: fade when no group changes for a while
    c.miniFadeIdleSecs = GT.Clamp(c.miniFadeIdleSecs, 10, 120, 30)                   -- ... after this many seconds
    c.miniFadeAlpha = GT.Clamp(c.miniFadeAlpha, 0, 100, 30)        -- minimized bar: opacity while faded, percent
    if type(c.miniUrgencyColors) ~= "boolean" then c.miniUrgencyColors = false end -- minimized bar: white / yellow / red progress bar
    if type(c.miniAlwaysShow) ~= "boolean" then c.miniAlwaysShow = true end        -- minimized bar: open by itself when the addon loads
    -- minimized bar: fps, home latency and world latency, one switch each (the old single switch miniPerf carries over)
    local perfWas = c.miniPerf ~= false
    if type(c.miniFps) ~= "boolean" then c.miniFps = perfWas end
    if type(c.miniHomePing) ~= "boolean" then c.miniHomePing = perfWas end
    if type(c.miniWorldPing) ~= "boolean" then c.miniWorldPing = perfWas end
    if type(c.miniPingSound) ~= "boolean" then c.miniPingSound = true end
    c.miniPingDelay = GT.Clamp(c.miniPingDelay, 1, 60, 30)
    if type(c.miniLayer) ~= "boolean" then c.miniLayer = true end                 -- ... and the layer, "L:1/2" (current / known)
    if type(c.miniDurability) ~= "boolean" then c.miniDurability = true end        -- ... and gear durability, "D:87%"
    c.miniPerf = nil
    if c.showSpawns == nil then c.showSpawns = true end
    if c.smartClusters == nil then c.smartClusters = true end
    -- speed is a divisor ("Leave now" = distance / speed, route costs): 0 or less would make every alert fire at once
    c.speed = GT.Clamp(c.speed, 1, 40, 11)                 -- yards per second
    c.routeRange = GT.Clamp(c.routeRange, 10, 1000, 500)   -- yards (the slider goes 10..500)
    if c.showGroups == nil then c.showGroups = true end
    c.groupSize = math.max(2, math.min(50, math.floor(GT.Clamp(c.groupSize, 2, 50, 5) + 0.5)))
    c.groupSizeOre = math.max(2, math.min(50, math.floor(GT.Clamp(c.groupSizeOre or c.groupSize, 2, 50, c.groupSize) + 0.5)))
    if c.nodeShowAll == nil then c.nodeShowAll = false end
    if c.tomtom == nil then c.tomtom = false end
    if c.tomTomAutoNearest == nil then c.tomTomAutoNearest = false end
    c.groupCapOre = math.max(1, math.min(3, tonumber(c.groupCapOre) or 1))
    c.routeMaxNodes = math.floor(GT.Clamp(c.routeMaxNodes, 10, 100, 50) + 0.5)
    if c.routeOnlyReady == nil then c.routeOnlyReady = true end
    if c.routeConfirmedOnly == nil then c.routeConfirmedOnly = false end
    c.routeTimeWindow = GT.Clamp(c.routeTimeWindow, 60, 1800, 600)
    if c.routeLowStock == nil then c.routeLowStock = false end
    c.routeStockTarget = math.floor(GT.Clamp(c.routeStockTarget, 1, 200, 20) + 0.5)
    if type(c.routeItem) == "string" then
        if c.routeItem ~= "all" and not nodes[c.routeItem] then c.routeItem = "all" end
    elseif type(c.routeItem) == "table" then
        for key, selected in pairs(c.routeItem) do
            if not nodes[key] or selected ~= true then c.routeItem[key] = nil end
        end
    else
        c.routeItem = "all"
    end
    if c.routeAutoArrow == nil then c.routeAutoArrow = false end
    if c.routeDrawMap == nil then c.routeDrawMap = true end
    if c.routeAutoLine == nil then c.routeAutoLine = true end
    c.readyLinger = math.max(30, math.min(1800, tonumber(c.readyLinger) or GT.READY_LINGER or 120))  -- seconds a node stays READY before it goes Idle
    for key, def in pairs(nodes) do
        local t = tonumber(c.timers[key])
        if t and t > 0 then
            t = GT.ClampTimer(t, def.defaultTimer)          -- a hand-edited / damaged value stays in 30 s .. 2 h
            c.timers[key] = t
            def.timer = t
        elseif c.timers[key] ~= nil then
            c.timers[key] = nil                              -- zero, negative, NaN or text: back to the default
        end
        if not COLORS[c.colors[key] or 0] then c.colors[key] = DEFAULT_COLOR[key] or 1 end
        local sv = c.sounds[key] or 0
        local media = type(sv) == "string" and sv:match("^file:(.+)$")
        local listed = false
        if media and GT.SoundList then
            for _, n in ipairs(GT.SoundList()) do if n == media then listed = true end end
        end
        if not GT.SoundEntry(sv) or (media and GT.SoundList and not listed) then c.sounds[key] = 7 end
        if type(c.learn[key]) ~= "table" then c.learn[key] = {} end
        if type(c.learnZone[key]) ~= "table" then c.learnZone[key] = {} end
    end
end

-- ============================================================
-- SAVED DATA: realm tagging + cleanup  (plain Lua on a table: also run by Tests\run.lua)
-- ============================================================
-- Respawn timers belong to one realm AND one game mode: the same herb spot is a different node on another realm,
-- and on a Hardcore character.  Every timer carries .realm ("Realm" or "Realm-Hardcore", GT.RealmName).  At load,
-- timers of other realms / modes are parked in db._otherRealms[realm][key] and the ones parked for this realm
-- come back.  Timers saved before realm tagging (no .realm) are assumed to belong to the realm you log in on now:
-- they are at most a few minutes old, so this cannot do much harm.
-- Layout 3 (Hardcore stamp): timers and parked timers tagged with the bare realm name by layout 2 get the same
-- assumption once, for the same reason.
-- Returns the number of timers parked.
function GT.MigrateRealm(db, realm, now)
    if type(db) ~= "table" or type(realm) ~= "string" or realm == "" then return 0 end      -- realm unknown yet: change nothing
    now = tonumber(now) or 0
    if not GT.IsFiniteNumber(now) then now = 0 end
    local other = db._otherRealms
    if type(other) ~= "table" then other = {}; db._otherRealms = other end
    local bare = (realm:gsub("%-Hardcore$", ""))
    local upgrade = (tonumber(db._dbVersion) or 0) < 3 and bare ~= realm     -- only a Hardcore login has something to adopt
    local parked = 0
    for key in pairs(nodes) do
        local list = db[key]
        if type(list) == "table" then
            for i = #list, 1, -1 do
                local n = list[i]
                if type(n) ~= "table" then
                    table.remove(list, i)
                elseif n.realm == nil or (upgrade and n.realm == bare) then
                    n.realm = realm
                elseif n.realm ~= realm then
                    local r = other[n.realm]
                    if type(r) ~= "table" then r = {}; other[n.realm] = r end
                    local rl = r[key]
                    if type(rl) ~= "table" then rl = {}; r[key] = rl end
                    rl[#rl + 1] = n
                    if GT.RemoveTextTimer then pcall(GT.RemoveTextTimer, n) end     -- no label for a parked timer
                    table.remove(list, i)
                    parked = parked + 1
                end
            end
            for _, name in ipairs(upgrade and { realm, bare } or { realm }) do
                local mine = type(other[name]) == "table" and other[name][key]
                if type(mine) == "table" then
                    for _, n in ipairs(mine) do
                        if type(n) == "table"
                            and GT.IsFiniteNumber(n.mapID) and GT.IsFiniteNumber(n.x)
                            and GT.IsFiniteNumber(n.y) and GT.IsFiniteNumber(n.time)
                            and n.x >= 0 and n.x <= 1 and n.y >= 0 and n.y <= 1 then
                            n.realm = realm
                            list[#list + 1] = n
                        end
                    end
                    other[name][key] = nil
                end
            end
        end
    end
    -- tidy the parking lot: drop long-expired or malformed timers and empty realms
    for rname, r in pairs(other) do
        if type(rname) ~= "string" or type(r) ~= "table" then
            other[rname] = nil
        else
            for key, rl in pairs(r) do
                if type(key) ~= "string" or type(rl) ~= "table" then
                    r[key] = nil
                else
                    for i = #rl, 1, -1 do
                        local n = rl[i]
                        if type(n) ~= "table"
                            or not GT.IsFiniteNumber(n.mapID) or not GT.IsFiniteNumber(n.x)
                            or not GT.IsFiniteNumber(n.y) or not GT.IsFiniteNumber(n.time)
                            or n.x < 0 or n.x > 1 or n.y < 0 or n.y > 1
                            or (now > 0 and n.time < now - STASH_MAX_AGE) then
                            table.remove(rl, i)
                        end
                    end
                    if #rl == 0 then r[key] = nil end
                end
            end
            if next(r) == nil then other[rname] = nil end
        end
    end
    local dbVersion = GT.IsFiniteNumber(db._dbVersion) and tonumber(db._dbVersion) or 0
    dbVersion = math.floor(math.max(0, math.min(DB_VERSION, dbVersion)))
    db._dbVersion = math.max(dbVersion, DB_VERSION)   -- an older version never lowers the stamp
    return parked
end

-- Saved settings that no longer mean anything.  Everything is removed by NAME or by shape, never by a
-- "not in my list" rule, so settings of other modules (the HUD keeps its own in db.hud) and of newer
-- versions are never touched.
local OBSOLETE_CFG = { "maintColor", "maintStrength", "maintAutoPreview", "trackSwitch",
    "bagWarn", "bagWarnSlots", "miniMem", "extraSounds",
    "fontWorld", "logTomTom", "timingZoneOnly", "showMapPins", "showGroupPins", "showMiniPins",
    "pinSize", "uiScale", "showMinimapButton" }
local OBSOLETE_UI = { "trackSwitch", "miniMem", "miniGroupsFrame" }
local PER_NODE_CFG = { "enabled", "timers", "colors", "sounds", "learn", "learnZone" }   -- c[name][nodeKey]

local function CleanSamples(l)
    if type(l) ~= "table" then return {} end
    for i = #l, 1, -1 do
        if not GT.IsFiniteNumber(l[i]) or l[i] <= 0 then table.remove(l, i) end
    end
    return l
end

function GT.CleanSavedKeys(db)
    local c = db._cfg
    if type(c) ~= "table" then return end
    db.extraSounds = nil
    for _, k in ipairs(OBSOLETE_CFG) do c[k] = nil end
    if type(db._ui) == "table" then
        for _, k in ipairs(OBSOLETE_UI) do db._ui[k] = nil end
    end
    -- settings of item types this version does not know are KEPT (a newer version may use them);
    -- only entries that are not even the right shape are dropped
    for _, name in ipairs(PER_NODE_CFG) do
        local t = c[name]
        if type(t) == "table" then
            for k in pairs(t) do
                if type(k) ~= "string" then t[k] = nil end
            end
        end
    end
    -- respawn samples: numbers only
    if type(c.learn) == "table" then
        for k, l in pairs(c.learn) do
            if type(l) == "table" then CleanSamples(l) elseif nodes[k] then c.learn[k] = {} else c.learn[k] = nil end
        end
    end
    if type(c.learnZone) == "table" then
        for _, zones in pairs(c.learnZone) do
            if type(zones) == "table" then
                for mapID, l in pairs(zones) do
                    if type(mapID) ~= "number" or type(l) ~= "table" then zones[mapID] = nil
                    else zones[mapID] = CleanSamples(l) end
                end
            end
        end
    end
    -- group data is keyed "<item key>:<mapID>". These saved caches are read during timer updates,
    -- so validate their values as well as their keys before the grouping code can use them.
    local maxGroups = GT.MAX_SPAWNS or 3000
    local groupCounts = c.groupCounts
    if type(groupCounts) == "table" then
        for k, count in pairs(groupCounts) do
            if not (type(k) == "string" and k:match("^.-:%d+$"))
                or not GT.IsFiniteNumber(count) or count < 1 or count ~= math.floor(count) then
                groupCounts[k] = nil
            else
                groupCounts[k] = math.min(maxGroups, count)
            end
        end
    end
    local groupStore = c.groupStore
    if type(groupStore) == "table" then
        for k, st in pairs(groupStore) do
            if not (type(k) == "string" and k:match("^.-:%d+$"))
                or type(st) ~= "table" or type(st.of) ~= "table"
                or not GT.IsFiniteNumber(st.n) or st.n < 0 or st.n ~= math.floor(st.n) then
                groupStore[k] = nil
            else
                st.n = math.min(maxGroups, st.n)
                for sid, group in pairs(st.of) do
                    if not GT.IsFiniteNumber(sid) or sid < 1 or sid ~= math.floor(sid)
                        or not GT.IsFiniteNumber(group) or group < 1
                        or group ~= math.floor(group) or group > st.n then
                        st.of[sid] = nil
                    end
                end
                if st.cap ~= nil then
                    if type(st.cap) ~= "table" then
                        st.cap = nil
                    else
                        for group, cap in pairs(st.cap) do
                            if not GT.IsFiniteNumber(group) or group < 1
                                or group ~= math.floor(group) or group > st.n
                                or not GT.IsFiniteNumber(cap) or cap < 1
                                or cap ~= math.floor(cap) then
                                st.cap[group] = nil
                            else
                                st.cap[group] = math.min(maxGroups, cap)
                            end
                        end
                        if next(st.cap) == nil then st.cap = nil end
                    end
                end
            end
        end
    end
end

function GT.SanitizeDB()
    local db = GatherTimesDB
    -- Unknown top-level keys are LEFT ALONE (they may belong to a newer version or another module: deleting
    -- them made a downgrade wipe data).  Only the keys this version knows are checked below.
    InitCfg()
    if type(db._session) ~= "table" then
        db._session = nil
    else
        for key, session in pairs(db._session) do
            if type(key) ~= "string" or type(session) ~= "table" then
                db._session[key] = nil
            else
                if type(session.counts) ~= "table" then
                    session.counts = nil
                else
                    for nodeKey, count in pairs(session.counts) do
                        count = tonumber(count)
                        if not nodes[nodeKey] or not GT.IsFiniteNumber(count)
                            or count <= 0 then
                            session.counts[nodeKey] = nil
                        else
                            session.counts[nodeKey] = math.floor(math.min(1000000000, count))
                        end
                    end
                end
                if type(session.other) ~= "table" then
                    session.other = nil
                else
                    for itemID, count in pairs(session.other) do
                        local numericID = tonumber(itemID)
                        count = tonumber(count)
                        if not GT.IsFiniteNumber(numericID) or not GT.IsFiniteNumber(count)
                            or numericID <= 0 or numericID ~= math.floor(numericID) or count <= 0 then
                            session.other[itemID] = nil
                        else
                            if numericID ~= itemID then
                                session.other[itemID] = nil
                                itemID = numericID
                            end
                            session.other[itemID] = math.floor(math.min(1000000000, count))
                        end
                    end
                end
                if not GT.IsFiniteNumber(session.elapsed) then session.elapsed = nil
                else session.elapsed = math.max(0, math.min(365 * 86400, tonumber(session.elapsed))) end
            end
        end
    end
    for k in pairs(nodes) do
        if type(db[k]) ~= "table" then db[k] = {} end
        local list = db[k]
        for i = #list, 1, -1 do
            local n = list[i]
            if type(n) ~= "table"
                or type(n.mapID) ~= "number" or type(n.x) ~= "number"
                or type(n.y) ~= "number" or type(n.time) ~= "number" then
                table.remove(list, i)
            elseif not GT.IsFiniteNumber(n.mapID) or not GT.IsFiniteNumber(n.x)
                or not GT.IsFiniteNumber(n.y) or not GT.IsFiniteNumber(n.time)
                or n.x < 0 or n.x > 1 or n.y < 0 or n.y > 1 then
                table.remove(list, i)
            else
                n.x, n.y = GT.Round5(n.x), GT.Round5(n.y)        -- smaller saved file
                -- _hasAlerted / _leaveAlerted are SAVED ON PURPOSE (see Events.lua, PLAYER_LOGOUT): after a quick relog
                -- or /reload a timer that already alerted must not alert again.  Only `true` is a valid value.
                if n._hasAlerted ~= true then n._hasAlerted = nil end
                if n._leaveAlerted ~= true then n._leaveAlerted = nil end
                if n._soundDone ~= true then n._soundDone = nil end
                if n.taken ~= true then n.taken = nil end              -- found empty: someone else took it (Learn.lua MarkEmpty)
                if n.est ~= true then n.est = nil end
                if not GT.IsFiniteNumber(n.sid) or n.sid ~= math.floor(n.sid) or n.sid <= 0 then
                    n.sid = nil
                end
                if not GT.IsFiniteNumber(n.qty) or n.qty ~= math.floor(n.qty) or n.qty < 1 then
                    n.qty = nil
                else
                    n.qty = math.floor(math.min(1000000, n.qty))
                end
            end
        end
    end
    if type(db._spawns) ~= "table" then db._spawns = {} end
    GT.spawns = db._spawns
    wipe(spawnBySid)
    local maxSid = 0
    -- spots of item types this version does not know stay in the file, but their ids still count so that a
    -- new spot never gets the same id
    for k, list in pairs(GT.spawns) do
        if not nodes[k] and type(list) == "table" then
            for _, sp in ipairs(list) do
                if type(sp) == "table" and GT.IsFiniteNumber(sp.sid)
                    and sp.sid == math.floor(sp.sid) and sp.sid > 0 and sp.sid > maxSid then
                    maxSid = sp.sid
                end
            end
        end
    end
    for k in pairs(nodes) do
        if type(GT.spawns[k]) ~= "table" then GT.spawns[k] = {} end
        local list = GT.spawns[k]
        for i = #list, 1, -1 do
            local sp = list[i]
            if type(sp) ~= "table" or type(sp.sid) ~= "number" or type(sp.mapID) ~= "number"
                or type(sp.x) ~= "number" or type(sp.y) ~= "number" or spawnBySid[sp.sid] then
                table.remove(list, i)
            elseif not GT.IsFiniteNumber(sp.sid) or not GT.IsFiniteNumber(sp.mapID)
                or not GT.IsFiniteNumber(sp.x) or not GT.IsFiniteNumber(sp.y)
                or sp.x < 0 or sp.x > 1 or sp.y < 0 or sp.y > 1 then
                table.remove(list, i)
            else
                -- sp.nexts (spot -> how often you went there next) is created by RegisterLoot when first needed;
                -- an empty or damaged one is dropped here, which also cleans files saved by older versions
                if type(sp.nexts) ~= "table" or next(sp.nexts) == nil then sp.nexts = nil end
                sp.imported = sp.imported == true or nil
                sp.x, sp.y = GT.Round5(sp.x), GT.Round5(sp.y)        -- smaller saved file
                sp.lootTime = GT.IsFiniteNumber(sp.lootTime)
                    and math.max(0, math.min(1000000000, math.floor(tonumber(sp.lootTime)))) or nil
                sp.hits = GT.IsFiniteNumber(sp.hits)
                    and math.max(sp.imported and 0 or 1, math.min(1000000000, math.floor(tonumber(sp.hits))))
                    or (sp.imported and 0 or 1)
                if sp.imported and not sp.lootTime then sp.hits = 0 end
                sp.last = GT.IsFiniteNumber(sp.last)
                    and math.max(0, math.min(1000000000, math.floor(tonumber(sp.last)))) or 0
                sp.misses = GT.IsFiniteNumber(sp.misses)
                    and math.max(0, math.min(1000000000, math.floor(tonumber(sp.misses)))) or 0
                sp.note = GT.SanitizeSpotNote(sp.note)
                spawnBySid[sp.sid] = sp
                if sp.sid > maxSid then maxSid = sp.sid end
            end
        end
    end
    local spawnNext = GT.IsFiniteNumber(db._spawnNext) and math.floor(tonumber(db._spawnNext)) or 1
    if spawnNext < 1 then spawnNext = 1
    elseif spawnNext > 1000000000 then spawnNext = 1000000000 end
    db._spawnNext = math.floor(math.max(spawnNext, maxSid + 1))
    GT.CleanSavedKeys(db)
    if type(db._cfg.compete) == "table" then
        for mapID, zone in pairs(db._cfg.compete) do
            local numericMap = tonumber(mapID)
            if not GT.IsFiniteNumber(numericMap) or numericMap <= 0
                or numericMap ~= math.floor(numericMap) or type(zone) ~= "table" then
                db._cfg.compete[mapID] = nil
            else
                if numericMap ~= mapID then
                    db._cfg.compete[mapID] = nil
                    mapID = numericMap
                end
                for hour, entry in pairs(zone) do
                    if type(hour) ~= "number" or hour ~= math.floor(hour) or hour < 0 or hour > 23
                        or type(entry) ~= "table" then
                        zone[hour] = nil
                    else
                        for _, field in ipairs({ "f", "t" }) do
                            local value = tonumber(entry[field])
                            if not GT.IsFiniteNumber(value) or value < 0 then
                                entry[field] = 0
                            else
                                entry[field] = math.floor(math.min(1000000000, value))
                            end
                        end
                    end
                end
                if next(zone) ~= nil then db._cfg.compete[mapID] = zone
                else db._cfg.compete[mapID] = nil end
            end
        end
    end
    -- Auction prices are cache data, not code. Reject damaged realms, timestamps and item ids.
    if type(db.ahPrices) ~= "table" then
        db.ahPrices = nil
    else
        for realm, scan in pairs(db.ahPrices) do
            if type(realm) ~= "string" or type(scan) ~= "table" then
                db.ahPrices[realm] = nil
            else
                if not GT.IsFiniteNumber(scan.t) then scan.t = nil end
                if not GT.IsFiniteNumber(scan.lastFullScan) then scan.lastFullScan = nil end
                if type(scan.p) ~= "table" then
                    scan.p = {}
                else
                    for id, price in pairs(scan.p) do
                        if not GT.IsFiniteNumber(id) or not GT.IsFiniteNumber(price)
                            or id <= 0 or price <= 0 then
                            scan.p[id] = nil
                        else
                            scan.p[id] = math.floor(price)
                        end
                    end
                end
                if type(scan.names) ~= "table" then
                    scan.names = {}
                else
                    for id, name in pairs(scan.names) do
                        if not GT.IsFiniteNumber(id) or id <= 0 or scan.p[id] == nil
                            or type(name) ~= "string" or name == "" or #name > 256 then
                            scan.names[id] = nil
                        end
                    end
                end
                scan.sellers = nil
            end
        end
        GT.PruneAuctionPriceRealms(db)
    end
    local realm = GT.RealmName()
    GT.MigrateRealm(db, realm, GetServerTime and GetServerTime() or 0)
    -- MigrateRealm can restore parked timers, so prune references after migration, not before.
    GT.PruneSpotRefs(db)
    if GT.MigrateHardcoreCharacterKeys then GT.MigrateHardcoreCharacterKeys(db) end
    GT.realmAtLoad = realm
    if GT.SanitizeZoneYield then GT.SanitizeZoneYield(db) end
end
-- (SanitizeDB() is now called from Events.lua on ADDON_LOADED)

-- The Hardcore stamp comes from C_GameRules.IsHardcoreActive(), which may not answer yet while the addon loads
-- (ADDON_LOADED).  On a Hardcore character the timers would then be tagged / sorted as "Realm" instead of
-- "Realm-Hardcore" and parked.  PLAYER_ENTERING_WORLD calls this: when the realm tag is different from the one used at
-- load, the timers are sorted again with the right tag (timers parked under it come back).  Returns true when it did.
function GT.RecheckRealm()
    local realm = GT.RealmName()
    if not realm or realm == GT.realmAtLoad then return false end
    GT.MigrateRealm(GatherTimesDB, realm, GetServerTime and GetServerTime() or 0)
    GT.PruneSpotRefs(GatherTimesDB)
    if GT.MigrateHardcoreCharacterKeys then GT.MigrateHardcoreCharacterKeys(GatherTimesDB) end
    GT.realmAtLoad = realm
    return true
end

-- Spot ids that no longer exist (an imported spot that was evicted, a damaged one dropped above) must not stay in the
-- file: neither in the saved group membership (cfg.groupStore[<item>:<map>].of) nor in other spots' "went there
-- next" counts (sp.nexts).  Runs after spawnBySid is rebuilt.  Item types this version does not know are left alone.
function GT.PruneSpotRefs(db)
    local c = db._cfg
    if type(c) == "table" and type(c.groupStore) == "table" then
        for ck, st in pairs(c.groupStore) do
            local key = type(ck) == "string" and ck:match("^(.-):%d+$")
            if key and nodes[key] and type(st) == "table" and type(st.of) == "table" then
                for sid in pairs(st.of) do
                    if not spawnBySid[sid] then st.of[sid] = nil end
                end
            end
        end
    end
    for key in pairs(nodes) do
        for _, sp in ipairs(GT.spawns[key] or {}) do
            local nx = sp.nexts
            if nx then
                for sid, cnt in pairs(nx) do
                    if not spawnBySid[sid] or type(cnt) ~= "number" or cnt ~= cnt or cnt <= 0 then nx[sid] = nil end
                end
                GT.TrimNexts(nx)                      -- files from older versions: keep the strongest GT.NEXTS_MAX
                if next(nx) == nil then sp.nexts = nil end
            end
        end
    end
end

function GT.IsEnabled(key)
    return GT.cfg().enabled[key] ~= false
end
function GT.Col(key)
    return COLORS[GT.cfg().colors[key]] or COLORS[1]
end

-- View mode reflects the main-window dropdown's checked-item set; an old single-item selection is still supported.
function GT.ViewMode()
    local ui = GatherTimesDB and GatherTimesDB._ui
    local selected = ui and ui.mainItems
    if type(selected) == "table" then
        local count = 0
        for key, value in pairs(selected) do
            if value == true and nodes[key] and GT.IsEnabled(key) then count = count + 1 end
        end
        return count == 1 and "item" or "checked"
    end
    local sel = ui and ui.mainItem
    if sel and sel ~= "all" and nodes[sel] then return "item" end
    return "checked"
end

-- DISPLAY filter (main table, map / minimap pins and labels). IsEnabled remains the tracking switch.
function GT.IsShown(key)
    local ui = GatherTimesDB and GatherTimesDB._ui
    local selected = ui and ui.mainItems
    if type(selected) == "table" then
        return nodes[key] ~= nil and selected[key] == true and GT.IsEnabled(key)
    end
    local sel = ui and ui.mainItem
    if sel and sel ~= "all" and nodes[sel] then return key == sel and GT.IsEnabled(key) end
    return GT.IsEnabled(key)
end

function GT.CanReadyAlert(key, node)
    local c = GT.cfg()
    if c.alertItems[key] == false then return false end
    local dist = node._dist
    if c.alertMinRange > 0 or c.alertRange > 0 then
        if not dist then dist = GT.GetDistance(node) end
        if not dist then return c.alertMinRange <= 0 and c.alertRange <= 0 end
        if c.alertMinRange > 0 and dist < c.alertMinRange then return false end
        if c.alertRange > 0 and dist > c.alertRange then return false end
    end
    return true
end
-- Plays the sound chosen for this node type in the Nodes panel ("None" = silent).
-- throttle = true: at most one sound per node type every 20 seconds, so several nodes of the same
-- type becoming ready together (or spots passed one after another) do not stack up as a "loop".
local soundAt = {}
function GT.PlayHerbSound(key, throttle)
    local s = GT.SoundEntry(GT.cfg().sounds[key] or 1)
    if not (s and (s.file or s.id ~= 0)) then return false end
    if throttle then
        local t = GetTime()
        if t - (soundAt[key] or -999) < 20 then return false end
        soundAt[key] = t
    end
    GT.PlaySoundEntry(s)
    return true
end

-- ============================================================
-- ALERT SYSTEM

-- Like the original: build a valid default DB at load time so cfg() works for code that
-- runs while files load. WoW replaces the global with the real saved data afterwards,
-- and Events.lua sanitizes again on ADDON_LOADED.
GatherTimesDB = GatherTimesDB or {}
GT.SanitizeDB()
