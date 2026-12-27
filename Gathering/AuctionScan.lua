-- AuctionScan.lua : "GT Scan" button on the auction house (Classic-style AuctionFrame) and an own price list for ALL items.
-- One click reads the lowest buyout per item and replaces the saved list.  It uses the browse search (paged through
-- every result) when the client has it, and falls back to the full-scan request (once every 15 minutes) otherwise.
-- The price is shown in every item tooltip ("Auction (GatherTimes scan)")
-- together with how old the scan is, and it is used first by the herb / ore tooltip and the session summary.
-- Saved in GatherTimesDB.ahPrices[realm] = { t = scan time, p = { [itemId] = copper per item },
-- names = { [itemId] = item name } }.
local _, GT = ...

local COOLDOWN = 15 * 60          -- the server's limit for a full scan
local CHUNK = 1500                -- auctions read per frame, so a big realm does not freeze the game
local SLICE_BUDGET_MS = 3         -- also stop early on slow clients
local PROFILE_CHECK_EVERY = 50
local TIMEOUT = 45                -- seconds to wait for the server before giving up

local function Now() return (GetServerTime and GetServerTime()) or time() end
local function Realm() return (GT.RealmName and GT.RealmName()) or (GetRealmName and GetRealmName()) or "?" end

local function Money(copper)
    if GetCoinTextureString then return GetCoinTextureString(copper) end
    return string.format("%dg %ds %dc", math.floor(copper / 10000), math.floor((copper % 10000) / 100), math.floor(copper % 100))
end

local function Age(t)
    local d = Now() - (t or 0)
    if d < 90 then return GT.TR("just now") end
    if d < 5400 then return GT.TRF("%d min ago", math.floor(d / 60 + 0.5)) end
    if d < 129600 then return GT.TRF("%d h ago", math.floor(d / 3600 + 0.5)) end
    return GT.TRF("%d d ago", math.floor(d / 86400 + 0.5))
end

-- ---------------------------------------------------------------------------------------------- saved list
local function Saved()
    local all = GatherTimesDB and GatherTimesDB.ahPrices
    return type(all) == "table" and all[Realm()] or nil
end

-- copper per item and the time of the scan, or nil when the item is not in the last scan
function GT.ScanPrice(id)
    local s = Saved()
    local p = s and type(s.p) == "table" and s.p[id]
    if p and p > 0 then return p, s.t end
end

local function ItemName(id)
    if C_Item and C_Item.GetItemNameByID then
        local ok, name = pcall(C_Item.GetItemNameByID, id)
        if ok and type(name) == "string" and name ~= "" then return name end
    end
    if GetItemInfo then
        local ok, name = pcall(GetItemInfo, id)
        if ok and type(name) == "string" and name ~= "" then return name end
    end
end

-- Search the names and per-item prices from the latest full scan. Returns capped matches and the full match count.
function GT.ScanSearch(query, limit)
    local s = Saved()
    local prices = s and type(s.p) == "table" and s.p
    if not prices then return {}, 0 end
    local terms = {}
    for word in tostring(query or ""):lower():gmatch("%S+") do terms[#terms + 1] = word end
    if #terms == 0 then return {}, 0 end

    local names = type(s.names) == "table" and s.names or {}
    if s.names ~= names then s.names = names end
    local matches = {}
    for id, price in pairs(prices) do
        if GT.IsFiniteNumber(id) and id > 0 and GT.IsFiniteNumber(price) and price > 0 then
            local name = names[id]
            if type(name) ~= "string" or name == "" then
                name = ItemName(id)
                if name then names[id] = name end
            end
            if name then
                local lower = name:lower()
                local found = true
                for _, word in ipairs(terms) do
                    if not lower:find(word, 1, true) then found = false; break end
                end
                if found then
                    matches[#matches + 1] = {
                        id = id, name = name, price = price, t = s.t,
                    }
                end
            end
        end
    end
    table.sort(matches, function(a, b)
        local an, bn = a.name:lower(), b.name:lower()
        if an ~= bn then return an < bn end
        return a.id < b.id
    end)
    local count = #matches
    limit = GT.IsFiniteNumber(limit) and math.max(0, math.floor(limit)) or count
    for i = count, limit + 1, -1 do matches[i] = nil end
    return matches, count
end

-- adds the scan price to a tooltip once; returns true when a line is there
function GT.AddScanPrice(tt, id)
    if not (tt and id and tt.AddDoubleLine) then return false end
    if tt.gtScanDone == id then return true end
    local p, t = GT.ScanPrice(id)
    if not p then return false end
    tt.gtScanDone = id
    tt:AddDoubleLine(GT.TR("Auction") .. " (" .. GT.TR("GatherTimes scan") .. ")",
        Money(p) .. "  |cff999999" .. Age(t) .. "|r", 0.7, 0.7, 0.7, 1, 1, 1)
    return true
end

-- ---------------------------------------------------------------------------------------------- item tooltips
local function OnItem(tt, id)
    if not tt or (tt ~= GameTooltip and tt ~= ItemRefTooltip) then return end
    if not id and tt.GetItem then
        local _, link = tt:GetItem()
        id = link and tonumber(link:match("item:(%d+)"))
    end
    if id and GT.AddScanPrice(tt, id) and tt.Show then tt:Show() end       -- Show() resizes to the new line
end

if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt, data) OnItem(tt, data and data.id) end)
else
    GameTooltip:HookScript("OnTooltipSetItem", function(tt) OnItem(tt) end)
    if ItemRefTooltip and ItemRefTooltip.HookScript then
        pcall(ItemRefTooltip.HookScript, ItemRefTooltip, "OnTooltipSetItem", function(tt) OnItem(tt) end)
    end
end
GameTooltip:HookScript("OnTooltipCleared", function(tt) tt.gtScanDone = nil end)
if ItemRefTooltip and ItemRefTooltip.HookScript then
    pcall(ItemRefTooltip.HookScript, ItemRefTooltip, "OnTooltipCleared", function(tt) tt.gtScanDone = nil end)
end

-- ---------------------------------------------------------------------------------------------- the scan
local btn, status
local resultEvents = {}
local scanning, processing, scanMode = false, false, nil
local lastStart = 0                          -- when the last full scan request was accepted
local scanRequestedAt
local scanToken = 0
local browseBest = nil

local function PersistedLastStart()
    local all = GatherTimesDB and GatherTimesDB.ahPrices
    local s = type(all) == "table" and all[Realm()]
    local t = s and s.lastFullScan
    return GT.IsFiniteNumber(t) and t or 0
end

local function PersistLastStart(now)
    local all = GatherTimesDB.ahPrices
    if type(all) ~= "table" then all = {}; GatherTimesDB.ahPrices = all end
    local s = all[Realm()]
    if type(s) ~= "table" then s = {}; all[Realm()] = s end
    s.lastFullScan = now
end

local function SetStatus(text)
    if status then status:SetText(text or "") end
end

local function IdleStatus()
    local s = Saved()
    if s and s.t then
        local n = 0
        for _ in pairs(s.p or {}) do n = n + 1 end
        SetStatus(GT.TRF("Last scan: %s (%d items)", Age(s.t), n))
    else
        SetStatus(GT.TR("No scan yet"))
    end
end

local runner = CreateFrame("Frame")
runner:Hide()

-- the button shows the time left until the next full scan is allowed ("GT Scan 12:34"), or just "GT Scan" when it is ready
local function RefreshButton()
    if not btn or scanning then return end
    local started = math.max(lastStart, PersistedLastStart())
    local left = started > 0 and (COOLDOWN - (Now() - started)) or 0
    if left > 0 then
        btn:SetText(string.format("GT Scan %d:%02d", math.floor(left / 60), math.floor(left % 60)))
    else
        btn:SetText("GT Scan")
    end
end

local function Stop(text)
    scanToken = scanToken + 1
    scanning, processing, scanMode = false, false, nil
    scanRequestedAt = nil
    browseBest = nil
    if C_AuctionHouse and C_AuctionHouse.ClearBrowseResults then
        pcall(C_AuctionHouse.ClearBrowseResults)
    end
    if runner then
        runner:Hide()
        runner:SetScript("OnUpdate", nil)
    end
    if btn then btn:Enable() end
    RefreshButton()
    if text then SetStatus(text) else IdleStatus() end
end

local function Finish(best, names)
    local all = GatherTimesDB.ahPrices
    if type(all) ~= "table" then all = {}; GatherTimesDB.ahPrices = all end
    all[Realm()] = { t = Now(), p = best, names = names or {}, lastFullScan = lastStart }
    GT.PruneAuctionPriceRealms(GatherTimesDB)
    local n = 0
    for _ in pairs(best) do n = n + 1 end
    runner:Hide()
    runner:SetScript("OnUpdate", nil)
    Stop()
    GT.cprint(GT.TRF("Auction scan done: %d items with a price.", n))
end

local function RecordAuction(best, names, name, count, buyout, id, link)
    if (not id or id == 0) and type(link) == "string" then id = tonumber(link:match("item:(%d+)")) end
    if GT.IsFiniteNumber(id) and GT.IsFiniteNumber(count) and GT.IsFiniteNumber(buyout)
        and id > 0 and count > 0 and buyout > 0 then
        id, count, buyout = math.floor(id), math.floor(count), math.floor(buyout)
        local unit = math.floor(buyout / count)
        if unit > 0 then
            if not names[id] and type(name) == "string" and name ~= "" then names[id] = name end
            if not best[id] or unit < best[id] then best[id] = unit end
        end
    end
end

local function ReadLegacyAuction(index)
    local name, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, id =
        GetAuctionItemInfo("list", index)
    local link = (not id or id == 0) and GetAuctionItemLink and GetAuctionItemLink("list", index)
    return name, count, buyout, id, link
end

local function ReadReplicatedAuction(index)
    local api = C_AuctionHouse
    local name, _, count, _, _, _, _, _, _, buyout, _, _, _, _, _, _, id =
        api.GetReplicateItemInfo(index)
    local link = api.GetReplicateItemLink and api.GetReplicateItemLink(index)
    return name, count, buyout, id, link
end

local function ProcessListings(batch, first, readAuction)
    if not GT.IsFiniteNumber(batch) or batch < 0 then return false end
    batch = math.floor(batch)
    if batch == 0 then
        Finish({}, {})
        return true
    end
    processing = true
    local best, names, i = {}, {}, first
    runner:SetScript("OnUpdate", function()
        local last = math.min(i + CHUNK - 1, first + batch - 1)
        local started = debugprofilestop and debugprofilestop()
        local nextIndex = last + 1
        for k = i, last do
            RecordAuction(best, names, readAuction(k))
            if started and (k - i + 1) % PROFILE_CHECK_EVERY == 0
                and debugprofilestop() - started > SLICE_BUDGET_MS then
                nextIndex = k + 1
                break
            end
        end
        i = nextIndex
        local done = math.min(i - first, batch)
        SetStatus(GT.TRF("Reading... %d%%", math.floor(100 * done / batch)))
        if done >= batch then Finish(best, names) end
    end)
    runner:Show()
    return true
end

local function ProcessLegacy()
    local batch = GetNumAuctionItems and GetNumAuctionItems("list") or 0
    return ProcessListings(batch, 1, ReadLegacyAuction)
end

local function ProcessReplicated()
    local api = C_AuctionHouse
    local batch = api and api.GetNumReplicateItems and api.GetNumReplicateItems() or 0
    return ProcessListings(batch, 0, ReadReplicatedAuction)
end

-- ---------------------------------------------------------------------------------------------- browse scan
-- Uses the normal auction search (the request the Auction House window sends) and pages through the results.
-- Used when the server does not answer the full-scan request.
local function BrowseQuery()
    local sortOrder = (Enum and Enum.AuctionHouseSortOrder and Enum.AuctionHouseSortOrder.Price) or 0
    return { searchString = "", sorts = { { sortOrder = sortOrder, reverseSort = false } },
        filters = {}, itemClassFilters = {} }
end

-- copies the cheapest unit price of every item in the current browse page into best
local function ReadBrowse(best)
    local ok, list = pcall(C_AuctionHouse.GetBrowseResults)
    if not ok or type(list) ~= "table" then return end
    for _, r in ipairs(list) do
        if type(r) == "table" and type(r.itemKey) == "table" then
            local id, price = r.itemKey.itemID, r.minPrice
            if GT.IsFiniteNumber(id) and GT.IsFiniteNumber(price) and id > 0 and price > 0 then
                id, price = math.floor(id), math.floor(price)
                if not best[id] or price < best[id] then best[id] = price end
            end
        end
    end
end

local function CountKeys(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

-- every page gets its own timeout; a page that never arrives stops the scan
local function ArmBrowseTimeout()
    scanToken = scanToken + 1
    local token = scanToken
    if C_Timer and C_Timer.After then
        C_Timer.After(TIMEOUT, function()
            if scanning and scanToken == token then
                Stop(GT.TR("No answer from the server."))
            end
        end)
    end
end

local function BrowseReceived()
    if not scanning or scanMode ~= "browse" or not browseBest then return end
    ReadBrowse(browseBest)
    SetStatus(GT.TRF("Reading... %d items", CountKeys(browseBest)))

    local full = true
    if C_AuctionHouse.HasFullBrowseResults then
        local ok, res = pcall(C_AuctionHouse.HasFullBrowseResults)
        full = (not ok) or (res and true or false)
    end

    if full then
        local best = browseBest
        browseBest = nil
        Finish(best, {})
    else
        ArmBrowseTimeout()
        C_Timer.After(0.5, function()
            if scanning and scanMode == "browse" then
                pcall(C_AuctionHouse.RequestMoreBrowseResults)
            end
        end)
    end
end

local function StartScan()
    if scanning then return end
    local api = C_AuctionHouse
    local canReplicate = resultEvents.REPLICATE_ITEM_LIST_UPDATE
        and api and api.ReplicateItems and api.GetNumReplicateItems and api.GetReplicateItemInfo
    local canLegacy = resultEvents.AUCTION_ITEM_LIST_UPDATE
        and QueryAuctionItems and GetNumAuctionItems and GetAuctionItemInfo
    local canBrowse = resultEvents.AUCTION_HOUSE_BROWSE_RESULTS_UPDATED and api
        and api.SendBrowseQuery and api.GetBrowseResults and api.RequestMoreBrowseResults
    if not (canBrowse or canReplicate or canLegacy) then
        GT.cprint(GT.TR("This game version has no full auction scan."))
        return
    end
    local persisted = PersistedLastStart()
    if persisted > lastStart then lastStart = persisted end
    local left = COOLDOWN - (Now() - lastStart)
    if not canBrowse and lastStart > 0 and left > 0 then
        GT.cprint(GT.TRF("Full scan is not ready yet. Try again in about %d min.", math.ceil(left / 60)))
        return
    end
    local mode = canBrowse and "browse" or (canReplicate and "replicate" or "legacy")
    if mode == "legacy" then
        local canQuery, canMass = true, true
        if CanSendAuctionQuery then canQuery, canMass = CanSendAuctionQuery() end
        if not (canQuery and canMass) then
            GT.cprint(GT.TR("Full scan is not ready yet (the game allows one every 15 minutes, another addon may have used it)."))
            return
        end
    elseif api.IsThrottledMessageSystemReady then
        local readyOK, ready = pcall(api.IsThrottledMessageSystemReady)
        if not readyOK then
            GT.ReportError("auction scan readiness", ready)
            return
        elseif not ready then
            GT.cprint(GT.TR("Full scan is not ready yet (the game allows one every 15 minutes, another addon may have used it)."))
            return
        end
    end
    scanning = true
    scanMode = mode
    scanRequestedAt = Now()
    scanToken = scanToken + 1
    local token = scanToken
    if btn then btn:Disable(); btn:SetText("GT Scan") end
    SetStatus(GT.TR("Asking the server..."))
    local ok, result
    if mode == "browse" then
        browseBest = {}
        lastStart = Now()
        PersistLastStart(lastStart)
        ArmBrowseTimeout()
        ok, result = pcall(api.SendBrowseQuery, BrowseQuery())
    elseif mode == "replicate" then
        ok, result = pcall(api.ReplicateItems)
    else
        -- text, minLevel, maxLevel, page, usable, rarity, getAll, exactMatch, filterData
        ok, result = pcall(QueryAuctionItems, "", nil, nil, 0, false, 0, true, false, nil)
    end
    if not ok or (mode ~= "legacy" and result == false) then
        Stop()
        GT.ReportError("auction scan", ok and "the auction house rejected the full scan request" or result)
        return
    end
    if mode ~= "browse" and C_Timer and C_Timer.After then
        C_Timer.After(TIMEOUT, function()
            if scanning and scanToken == token then
                Stop(GT.TR(processing and "Auction scan timed out." or "No answer from the server."))
            end
        end)
    end
end

local EnsureButton
local hookedAuctionFrames = {}

local function IsShown(frame)
    if not (frame and frame.IsShown) then return false end
    local ok, shown = pcall(frame.IsShown, frame)
    return ok and shown or false
end

local function CreateButton(auctionFrame)
    if not auctionFrame then return end
    if not btn then
        btn = CreateFrame("Button", "GatherTimesScanButton", UIParent, "UIPanelButtonTemplate")
        btn:SetSize(104, 22)                                -- wide enough for the cooldown ("GT Scan 12:34")
        btn:SetFrameStrata("DIALOG")
        btn:SetText("GT Scan")
        btn:SetScript("OnClick", StartScan)
        btn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:AddLine("GatherTimes", 1, 0.82, 0)
            GameTooltip:AddLine(GT.TR("Searches the auction house and saves the lowest price of each item. It shows in all item tooltips."), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
        status = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        status:SetJustifyH("RIGHT")
        btn:SetScript("OnShow", function() if not scanning then IdleStatus() end; RefreshButton() end)
        local acc = 0
        btn:SetScript("OnUpdate", function(_, elapsed)
            acc = acc + elapsed
            if acc >= 1 then acc = 0; RefreshButton() end
        end)
    end

    btn:ClearAllPoints()
    local close = auctionFrame == _G.AuctionHouseFrame
        and _G.AuctionHouseFrameCloseButton or _G.AuctionFrameCloseButton
    if close then
        btn:SetPoint("RIGHT", close, "LEFT", 2, -1)
    else
        btn:SetPoint("TOPRIGHT", auctionFrame, "TOPRIGHT", -40, -14)
    end
    status:ClearAllPoints()
    status:SetPoint("RIGHT", btn, "LEFT", -6, 0)
    IdleStatus()
    RefreshButton()
end

EnsureButton = function()
    local modern, classic = _G.AuctionHouseFrame, _G.AuctionFrame
    local auctionFrame = (IsShown(modern) and modern) or (IsShown(classic) and classic) or modern or classic
    if not auctionFrame then return end

    for _, frame in pairs({ modern, classic }) do
        if frame and not hookedAuctionFrames[frame] and frame.HookScript then
            local ok = pcall(frame.HookScript, frame, "OnShow", EnsureButton)
            if ok then
                pcall(frame.HookScript, frame, "OnHide", EnsureButton)
                hookedAuctionFrames[frame] = true
            end
        end
    end

    CreateButton(auctionFrame)
    if IsShown(auctionFrame) then btn:Show() else btn:Hide() end
end

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("AUCTION_HOUSE_SHOW")
f:RegisterEvent("AUCTION_HOUSE_CLOSED")
for _, eventName in ipairs({ "AUCTION_ITEM_LIST_UPDATE", "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED", "AUCTION_HOUSE_BROWSE_RESULTS_ADDED" }) do
    local ok = pcall(f.RegisterEvent, f, eventName)
    if ok then resultEvents[eventName] = true end
end
if C_AuctionHouse and C_AuctionHouse.ReplicateItems and C_AuctionHouse.GetNumReplicateItems
    and C_AuctionHouse.GetReplicateItemInfo then
    local ok = pcall(f.RegisterEvent, f, "REPLICATE_ITEM_LIST_UPDATE")
    if ok then resultEvents.REPLICATE_ITEM_LIST_UPDATE = true end
end
f:SetScript("OnEvent", function(_, event)
    if event == "ADDON_LOADED" or event == "PLAYER_ENTERING_WORLD" or event == "AUCTION_HOUSE_SHOW" then
        EnsureButton()
        if event == "AUCTION_HOUSE_SHOW" and C_Timer and C_Timer.After then
            for attempt = 1, 3 do
                C_Timer.After(attempt * 0.1, EnsureButton)
            end
        end
    elseif event == "AUCTION_HOUSE_CLOSED" then
        if scanning then
            runner:Hide()
            runner:SetScript("OnUpdate", nil)
            Stop(GT.TR("Scan stopped: the auction house was closed."))
        end
        EnsureButton()
    elseif scanning and scanMode == "browse"
        and (event == "AUCTION_HOUSE_BROWSE_RESULTS_UPDATED" or event == "AUCTION_HOUSE_BROWSE_RESULTS_ADDED") then
        BrowseReceived()
    elseif scanning and not processing
        and ((event == "AUCTION_ITEM_LIST_UPDATE" and scanMode == "legacy")
            or (event == "REPLICATE_ITEM_LIST_UPDATE" and scanMode == "replicate")) then
        lastStart = scanRequestedAt or Now()
        PersistLastStart(lastStart)
        scanRequestedAt = nil
        local process = scanMode == "replicate" and ProcessReplicated or ProcessLegacy
        local ok, started = pcall(process)
        if not ok then
            Stop()
            GT.ReportError("auction scan", started)
        end
    end
end)
EnsureButton()
