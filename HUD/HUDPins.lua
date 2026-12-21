-- HUDPins.lua : keeps the node pins right after the HUD resizes / zooms / rotates the Minimap.
-- Part of the HUD module (see HUD.lua for the file layout).
local _, GT = ...
local HUD = GT.HUD

---------------------------------------------------------------------------
-- Node pins on the HUD
---------------------------------------------------------------------------

-- GatherTimes' timers and spawn spots, GatherMate2 nodes and TomTom waypoints are all HereBeDragons pins that
-- hang on the Minimap frame. HereBeDragons positions them from the Minimap's size, zoom and rotation, but
-- only re-reads those while the player moves or turns. Standing still after the HUD was resized, the pins
-- therefore stayed where the old size had put them until the next step.
--
-- The library keeps its own "lay out everything again" routine private. The one public way to run it is
-- pins:SetMinimapObject(): it ends in a forced full update, in the same call. It is handed the Minimap object
-- the library already uses (another addon may have swapped it), so nothing about the library changes.
-- Library revisions that have no SetMinimapObject get the old guesses, any that exist are called.
--
-- This runs at once, not after a delay: the Minimap already has its new size when HUD.RefreshPins is called, and
-- the layout is only a loop over the pins. A slider that fires several times in one frame is answered once
-- per frame (GetTime() does not change inside a frame); the rest is caught by one run on the next frame.
-- The text restyle is the slow part (a SetFont on every pin label), it is not needed for a resize and stays on
-- the old 0.2 s debounce.
local PIN_REFRESH_CALLS = { "UpdateMinimapIconPositions", "UpdateMinimapPins", "UpdateMinimap" }
local RESTYLE_DELAY = 0.2

local lastRun = -1
local laterQueued, restyleQueued = false, false

-- Lays the pins out again. Returns true when the library accepted one of the calls.
local function LayoutPins()
    local lib = GT.HBDPins
    if not lib then return false end
    if type(lib.SetMinimapObject) == "function" then
        if pcall(lib.SetMinimapObject, lib, lib.Minimap or Minimap) then return true end
    end
    for _, name in ipairs(PIN_REFRESH_CALLS) do
        if type(lib[name]) == "function" and pcall(lib[name], lib) then return true end
    end
    return false
end

-- one function for every call: no closure is made each time the HUD (or the Eagle map) is applied
local function RunRestyle()
    restyleQueued = false
    if GT.RestylePins then pcall(GT.RestylePins) end    -- (does nothing when the pin font has not changed)
end

local function QueueRestyle()
    if restyleQueued then return end
    restyleQueued = true
    C_Timer.After(RESTYLE_DELAY, RunRestyle)
end

local function RunNow()
    laterQueued = false
    lastRun = GetTime()
    LayoutPins()
    QueueRestyle()
end

function HUD.RefreshPins()
    if GetTime() ~= lastRun then
        RunNow()
    elseif not laterQueued then
        laterQueued = true                       -- a second call inside the same frame: once more next frame
        C_Timer.After(0, RunNow)
    end
end

---------------------------------------------------------------------------
-- Ready-node donuts on the HUD
---------------------------------------------------------------------------
-- A node is ready when it has no timer running (a spawn spot) or its timer has run out. Each ready node gets a
-- donut on the minimap: a ring that grows out from the node and fades, tinted with the node's picked colour.
-- Ready-node markers stay visible throughout the HUD, including inside ring 1. With pulses off, they keep a static ring.
--
-- Cost: one texture per ready-able node, no allocation while it runs, and no work at all when no node is ready
-- (the driver stops). Rules are re-checked every RECHECK seconds, the donuts are redrawn DRAW_RATE times a second,
-- and a texture is only shown, hidden or recoloured when its state changes.
local DONUT_TEXTURE = "Interface\\AddOns\\GatherTimes\\Media\\donut.tga"
local DONUT_MIN = 8          -- diameter in px when the donut starts, around the node
local DONUT_MAX = 16         -- diameter when it fades out
local DONUT_ALPHA = 0.9      -- brightest point
local STATIC_DOT_SIZE = 8
local STATIC_DOT_ALPHA = 0.9
local PULSE_PERIOD = 1.6     -- seconds for one full donut
local DRAW_RATE = 20         -- donut redraws per second
local RECHECK = 0.3          -- seconds between rule checks (HUD visibility and colour)
local PHASE_STEP = 0.618034  -- golden-ratio step: each new node starts at a different point of the cycle

local dotOwners = {}        -- [frame] = rec { node, key, kind, phase, show, vis, r, g, b }
local ownerCount = 0
local driverOn = false
local wantedNow = false     -- HUD on and option on, as of the last check
local activeNow = false
local markersNow = false
local allItemsNow = false
local pulseDebug = false
local pulseClock = 0
local drawAcc = 0
local recheckIn = 0
local phaseCount = 0
local driver = CreateFrame("Frame")

-- HBD positions the pin frame at the map coordinate; overlays must use this same center, not
-- recalculate a second minimap projection.
local function AnchorAtPinCenter(region, frame)
    region:SetPoint("CENTER", frame, "CENTER", 0, 0)
end

local function EnsureDebugMarker(frame)
    if frame._gtPulseDebug then return frame._gtPulseDebug end
    local marker = {}
    marker.horizontal = frame:CreateTexture(nil, "OVERLAY")
    marker.horizontal:SetTexture("Interface\\Buttons\\WHITE8X8")
    marker.horizontal:SetSize(10, 2)
    marker.horizontal:SetVertexColor(1, 0, 1, 1)
    marker.horizontal:SetDrawLayer("OVERLAY", 7)
    AnchorAtPinCenter(marker.horizontal, frame)
    marker.horizontal:Hide()
    marker.vertical = frame:CreateTexture(nil, "OVERLAY")
    marker.vertical:SetTexture("Interface\\Buttons\\WHITE8X8")
    marker.vertical:SetSize(2, 10)
    marker.vertical:SetVertexColor(1, 0, 1, 1)
    marker.vertical:SetDrawLayer("OVERLAY", 7)
    AnchorAtPinCenter(marker.vertical, frame)
    marker.vertical:Hide()
    frame._gtPulseDebug = marker
    return marker
end

local function UpdateDebugMarker(frame)
    if not pulseDebug or not dotOwners[frame] then
        local marker = frame._gtPulseDebug
        if marker then marker.horizontal:Hide(); marker.vertical:Hide() end
        return
    end
    local marker = EnsureDebugMarker(frame)
    if HUD.IsActive() then
        marker.horizontal:Show()
        marker.vertical:Show()
    else
        marker.horizontal:Hide()
        marker.vertical:Hide()
    end
end

local function UpdateDebugMarkers()
    for frame in pairs(dotOwners) do UpdateDebugMarker(frame) end
end

-- Adds the donut to a frame. Called once when the frame is made; pooled frames keep it.
function HUD.NodeDotCreate(frame)
    local ring = frame:CreateTexture(nil, "OVERLAY")
    ring:SetTexture(DONUT_TEXTURE)
    ring:SetSize(DONUT_MIN, DONUT_MIN)
    AnchorAtPinCenter(ring, frame)
    ring:Hide()
    frame.ring = ring
    return ring
end

-- Crosshairs remain independent of the pulse option and are never saved to the profile.
function HUD.SetPulseDebug(enabled)
    pulseDebug = enabled and true or false
    UpdateDebugMarkers()
    return pulseDebug
end

function HUD.PulseDebugEnabled()
    return pulseDebug
end

function HUD.RefreshPulseDebug()
    UpdateDebugMarkers()
end

-- True while ready-node circles should be shown: HUD on and their visibility option on
function HUD.NodeDotsVisible()
    local db = HUD.db
    return (db and db.nodeDotShow ~= false and HUD.IsActive()) and true or false
end

function HUD.NodeDotsShowAll()
    local db = HUD.db
    return (db and db.nodeDotShow ~= false and db.nodeDotsAll) and true or false
end

-- True while donuts should animate: HUD on and the pulse option on
function HUD.NodeDotsWanted()
    local db = HUD.db
    return (db and db.nodeDots and HUD.NodeDotsVisible()) and true or false
end

-- Radius of ring 1 in yards, or nil when the ring is off. Pixel rings are converted with the map's current
-- view radius, the same way HUDOverlay draws them, so this matches the ring on screen.
function HUD.RingRadiusYards()
    local db = HUD.db
    if not db then return nil end
    if db.ringUnit == "yd" then
        return (db.ringYd or 0) > 0 and db.ringYd or nil
    end
    local px = db.ring or 0
    if px <= 0 then return nil end
    local half = HUD.EffectiveSize(db) / 2
    if not half or half <= 0 then return nil end
    return px / half * HUD.MapRadiusYards()
end

-- Tints the donut with the node's colour (picked for that item in the settings). Sets it only when it changes.
local function ApplyColour(frame, rec)
    local col = rec.key and GT.Col and GT.Col(rec.key)
    if not (col and frame.ring) then return end
    local r, g, b = col[1], col[2], col[3]
    if rec.r ~= r or rec.g ~= g or rec.b ~= b then
        rec.r, rec.g, rec.b = r, g, b
        frame.ring:SetVertexColor(r, g, b)
    end
end

-- Hides a donut, only if it is showing
local function Hide(frame, rec)
    if rec.vis then
        frame.ring:Hide()
        rec.vis = false
    end
end

local function ShowStatic(frame, rec)
    if not rec.static then
        frame.ring:SetSize(STATIC_DOT_SIZE, STATIC_DOT_SIZE)
        frame.ring:SetAlpha(STATIC_DOT_ALPHA)
        rec.static = true
    end
    if not rec.vis then
        frame.ring:Show()
        rec.vis = true
    end
end

-- Rule check: HUD on/off, ring distance, tracking, and colour. Runs every RECHECK seconds.
local function Recheck()
    activeNow = HUD.IsActive()
    markersNow = HUD.NodeDotsVisible()
    local showAll = HUD.NodeDotsShowAll()
    allItemsNow = showAll
    wantedNow = HUD.NodeDotsWanted()
    if not activeNow or not markersNow then
        for frame, rec in pairs(dotOwners) do Hide(frame, rec) end
        return
    end
    for frame, rec in pairs(dotOwners) do
        if rec.key then
            if showAll then
                rec.show = not GT.IsEnabled or GT.IsEnabled(rec.key)
            else
                rec.show = not GT.IsShown or GT.IsShown(rec.key)
            end
        else
            rec.show = true
        end
        ApplyColour(frame, rec)     -- picks in the settings show up within RECHECK seconds
        if not rec.show then
            Hide(frame, rec)
        elseif not wantedNow then
            ShowStatic(frame, rec)
        else
            rec.static = false
        end
    end
end

-- Draws every showing donut for the current point of the cycle
local function Draw()
    local clock = pulseClock / PULSE_PERIOD
    for frame, rec in pairs(dotOwners) do
        if rec.show then
            local p = (clock + rec.phase) % 1         -- 0 = just started, 1 = end of the cycle
            local size = DONUT_MIN + (DONUT_MAX - DONUT_MIN) * p
            local ring = frame.ring
            rec.static = false
            ring:SetSize(size, size)
            ring:SetAlpha(DONUT_ALPHA * (1 - p))
            if not rec.vis then
                ring:Show()
                rec.vis = true
            end
        end
    end
end

local function Driver(_, elapsed)
    if HUD.NodeDotsWanted() ~= wantedNow or HUD.NodeDotsVisible() ~= markersNow
        or HUD.NodeDotsShowAll() ~= allItemsNow
        or HUD.IsActive() ~= activeNow then Recheck() end
    recheckIn = recheckIn - elapsed
    if recheckIn <= 0 then
        recheckIn = RECHECK
        Recheck()
    end
    if not wantedNow then return end
    drawAcc = drawAcc + elapsed
    local step = 1 / DRAW_RATE
    if drawAcc < step then return end
    drawAcc = drawAcc - step
    pulseClock = (pulseClock + step) % PULSE_PERIOD
    Draw()
end

local function StartDriver()
    if driverOn then return end
    driverOn = true
    recheckIn = 0
    driver:SetScript("OnUpdate", Driver)
end

local function StopDriver()
    if not driverOn then return end
    driverOn = false
    wantedNow = false
    activeNow = false
    markersNow = false
    allItemsNow = false
    driver:SetScript("OnUpdate", nil)
end

-- Marks a frame (a spot pin or a timer frame) as ready (on) or not ready. node is the spot or timer node, key is
-- the item key (e.g. "peacebloom"). The driver draws the donut.
function HUD.NodeDotSet(frame, on, node, key)
    if not (frame and frame.ring) then return end
    local rec = dotOwners[frame]
    if on then
        if not rec then
            -- a new node gets its own phase, so nearby nodes do not pulse in step
            phaseCount = phaseCount + 1
            rec = { phase = (phaseCount * PHASE_STEP) % 1, vis = false }
            dotOwners[frame] = rec
            ownerCount = ownerCount + 1
        end
        rec.key = key
        rec.show = true
        ApplyColour(frame, rec)
        UpdateDebugMarker(frame)
        StartDriver()
    elseif rec then
        Hide(frame, rec)
        frame.ring:Hide()
        dotOwners[frame] = nil
        UpdateDebugMarker(frame)
        ownerCount = ownerCount - 1
        if ownerCount == 0 then StopDriver() end
    end
end
