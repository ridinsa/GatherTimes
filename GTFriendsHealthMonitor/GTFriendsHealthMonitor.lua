-- GTFriendsHealthMonitor: share your health with players you explicitly allow, and watch any number of players outside your party.
--
-- Protocol (addon whispers). The prefix stays "GTHealth" (WoW allows 16 characters at most, and it keeps the add-on
-- compatible with the older GTHealth):
-- watcher -> target:  "S" subscribe (sent again every RENEW seconds), "U" unsubscribe, "Q" one-time request (old GTHealth only)
--   target  -> watcher: "H:cur:max:feign:zone" health (pushed when it changes, plus a heartbeat), "R" access revoked
--              "L:mapID:x:y" optional map position (only when the target opts in), "L:0" clears it
--              "C:1" / "C:0" combat state (pushed when it changes, plus a heartbeat), "C:-" stopped sharing it
--              "E:name1,name2" hostile NPCs seen interacting with the player in combat
--              "I:quantity:itemLink" optional own-loot message (only when the target opts in)
--   allow   -> watcher: "A" you were allowed
--   hello (friends only): "P" ping, answered with "K" (has GTFriendsHealthMonitor); friends then allow each other and watch
--   automatically (/gth auto).
-- The target only answers players on its allow list. A subscription ends by itself when it is not renewed.

local PREFIX = "GTHealth"
local DEFAULT_ALERT = 25      -- low health alert threshold in percent (0 = off)

-- watcher side
local RENEW = 30              -- seconds between "S" messages
local NO_RESPONSE = 15        -- no first answer after this long: "no response"
local STALE_AFTER = 25        -- answers stopped for this long: "no recent response"
local LEGACY_AFTER = 6        -- no push after this long: ask with "Q" every POLL_INTERVAL (an old GTHealth target, which only answers "Q")
local POLL_INTERVAL = 5
local OFFLINE_RENEW = 120     -- target offline: try again only this often (each try shows a game error line)

-- target side
local SUB_TTL = 75            -- a subscription lives this long without a renewal
local HEARTBEAT = 10          -- send the health at least this often, changed or not
local MIN_GAP = 1             -- never more than one push per second per watcher
local CHANGE = 0.02           -- push when the health changed by this share of the maximum
local NOTICE_COOLDOWN = 60    -- one "X allowed you" chat line per player per minute

-- window
local ROW_STEP = 20
local ROW_H = 18

local frame = CreateFrame("Frame")
local statusFrame
local statusText
local X = {}                  -- shared helpers in one table: the main chunk is near the limit of 200 local variables
X.POLL_MAX_MISSES = 3        -- "Q" asks in a row without any health answer: then only one more per renewal
X.MISSING_GRACE = 30         -- a friend must be missing from the friend list this long before his auto bar goes
X.MAX_HEALTH_VALUE = 2147483647
X.POSITION_STALE = 30
X.POSITION_CACHE_SECONDS = 0.1   -- one read shared by the watchers of the same moment, never old
X.canonCache, X.canonCount = {}, 0     -- canon() remembers its answers (about 400 names at most)
X.zone, X.zoneAt = "", -math.huge       -- my zone, read at most every 2 s
local playerInput
local watchers = {}           -- ordered list of watched players
local byKey = {}              -- canonical name -> entry
local rows = {}               -- row frames, reused
local subs = {}               -- players watching me: canonical name -> { name, expires, cur, max, sentAt }
local lastRequest = {}
local lastNotice = {}
local recentTargets = {}
local notFoundPattern
local handleCommand
local hideTip
local openPlayerMenu               -- defined with the settings window (the bars call it)
local createStatusFrame
local layoutRows
local renderEntry
local refreshOptions
local friendZone               -- zone of an online friend from the friend list (set below)
local MEDIA_PATH = "Interface\\AddOns\\GatherTimes\\Media\\"
local SOUND_FILES = { "Alarm.ogg", "Bamboo.ogg", "BB.ogg", "Bell.ogg", "breaking glass.ogg", "Chimes.ogg", "Doorbell.ogg",
    "Echo.ogg", "Haciu.ogg", "Iphone.ogg", "Meteor.ogg", "Nokia.ogg", "Postman.ogg", "Postman2.ogg", "Pssst.ogg",
    "Signal.ogg", "Sims.ogg", "Telegram.ogg", "Tururu.ogg", "Water.ogg", "Xbox.ogg" }
local SOUND_CHOICES = { "default" }                         -- "default" = the game's raid warning sound
for _, file in ipairs(SOUND_FILES) do
    SOUND_CHOICES[#SOUND_CHOICES + 1] = file
end
SOUND_CHOICES[#SOUND_CHOICES + 1] = "off"
local DEFAULT_SOUND = "Alarm.ogg"
local friendState = {}        -- friends: canonical name -> { name, pinged, hasAddon, allowedMe, seen }
local revoked = {}            -- friends who revoked my access this session (no auto watch until they allow again)
local lastReply = {}
local announced = {}
local autoDirty = false

-- automatic friends mode
local SCAN_INTERVAL = 20      -- seconds between friend list scans
local PINGS_PER_SCAN = 5      -- hello messages per scan
X.REPING_STEPS = { 300, 1800, 7200 }   -- ask an online friend without an answer again after 5 min, then 30 min, then every 2 h
local REPLY_GAP = 10          -- answer one friend at most every 10 s

-- periodic work (one timer, not one per frame)
local TICK = 0.5                 -- the periodic work runs this often (seconds)
X.POSITION_TICK = 0.1            -- position is checked this often, so the interval is exact to about 0.1 s
local autoElapsed = SCAN_INTERVAL - 5
local onTick                     -- defined at the end of the file
local lastPrune = 0
local lastWhisperAt = 0          -- when the last message was sent: "no player named" lines only matter then
local FRIEND_CACHE_MAX_AGE = 60   -- the friend list is read again at least this often (game events do it sooner)
local PING_INTERVAL = 5          -- seconds between two live pings to a watched player (X / Y messages)
local PING_TIMEOUT = 10           -- no answer after this long: the ping shows as unknown
local deathLog = {}            -- this session only: { time, name, dead, zone }, newest last

---------------------------------------------------------------- names

local function trim(value)
    return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- lower case for UTF-8 names: ASCII, Latin-1, Latin Extended-A, Greek and Cyrillic capitals. CJK has no case.
local function lowerCodepoint(cp)
    if cp >= 0xC0 and cp <= 0xDE then
        return cp ~= 0xD7 and cp + 32 or cp              -- 0xD7 is the multiplication sign
    elseif cp >= 0x100 and cp <= 0x17F then
        if cp == 0x130 then return 0x69 end
        if cp == 0x138 or cp == 0x149 or cp == 0x17F then return cp end
        if cp == 0x178 then return 0xFF end
        if (cp >= 0x139 and cp <= 0x148) or (cp >= 0x179 and cp <= 0x17E) then
            return cp % 2 == 1 and cp + 1 or cp          -- these pairs start on an odd code point
        end
        return cp % 2 == 0 and cp + 1 or cp
    elseif cp >= 0x391 and cp <= 0x3A9 and cp ~= 0x3A2 then
        return cp + 32                                    -- Greek
    elseif cp >= 0x410 and cp <= 0x42F then
        return cp + 32                                    -- Cyrillic
    elseif cp >= 0x400 and cp <= 0x40F then
        return cp + 80
    end
    return cp
end

local function CompatNewTicker(interval, callback)
    if C_Timer and C_Timer.NewTicker then
        return C_Timer.NewTicker(interval, callback)
    end
    local ticker = CreateFrame("Frame")
    local elapsed = 0
    ticker:SetScript("OnUpdate", function(self, dt)
        elapsed = elapsed + dt
        if elapsed >= interval then
            elapsed = elapsed - interval
            callback(ticker)
        end
    end)
    function ticker:Cancel()
        self:SetScript("OnUpdate", nil)
    end
    return ticker
end

local function lower(text)
    text = string.lower(text)
    if not text:find("[\192-\223]") then
        return text                                       -- pure ASCII (or no two-byte capitals): nothing to do
    end
    return (text:gsub("([\192-\223])([\128-\191])", function(lead, cont)
        local cp = (lead:byte() - 192) * 64 + (cont:byte() - 128)
        local low = lowerCodepoint(cp)
        if low == cp then
            return nil
        end
        if low < 128 then
            return string.char(low)
        end
        return string.char(192 + math.floor(low / 64), 128 + low % 64)
    end))
end

-- cut a UTF-8 string to at most max bytes without splitting a character
local function utf8Cut(text, max)
    if #text <= max then
        return text
    end
    local cut = max
    while cut > 0 do
        local b = text:byte(cut + 1)                      -- first byte that would be dropped
        if not b or b < 128 or b >= 192 then
            break                                         -- a character starts here: cut before it
        end
        cut = cut - 1
    end
    return text:sub(1, cut)
end

-- One form for every spelling of a player: "name-realm", lower case, the own realm added when missing.
-- "Bob", "bob" and "Bob-MyRealm" are the same player; "Bob-OtherRealm" is not.
local function canon(name)
    local raw = name or ""
    local hit = X.canonCache[raw]
    if hit then
        return hit
    end
    name = trim(raw)
    local short, realm = name:match("^([^%-]+)%-(.+)$")
    if not short then
        short = name
        realm = GetNormalizedRealmName and GetNormalizedRealmName() or ""
    end
    short = short:gsub("%s+", "")
    realm = realm:gsub("[%s%-]", "")
    local result = lower(short) .. "-" .. lower(realm)
    if realm ~= "" then                                   -- an empty realm means the game does not know it yet: do not remember
        if X.canonCount >= 400 then
            X.canonCache, X.canonCount = {}, 0
        end
        X.canonCache[raw] = result
        X.canonCount = X.canonCount + 1
    end
    return result
end

local function samePlayer(first, second)
    return canon(first) == canon(second)
end

local function isSelf(name)
    return samePlayer(name, UnitName("player"))
end

-- the typed name, or the name of the targeted player when nothing was typed
local function resolveName(argument)
    if argument ~= "" then
        return argument
    end
    if UnitExists("target") and UnitIsPlayer("target") and not UnitIsUnit("target", "player") then
        return GetUnitName("target", true)
    end
end

---------------------------------------------------------------- messages

local function printMessage(message)
    DEFAULT_CHAT_FRAME:AddMessage("|cff66ccffGTFriendsHealthMonitor:|r " .. message)
end

X.enterSlashCommand = function(command)
    if ChatFrame_OpenChat then
        ChatFrame_OpenChat(command)
    else
        printMessage("Enter " .. command .. " in chat.")
    end
end

X.simKeys = {}                   -- test mode (/gth sim): canonical names of the fake friends, never whispered

-- Outgoing queue: the game throttles add-on messages, so a burst (many watchers) must not be sent at once.
-- A token bucket sends up to SEND_RATE messages per second (burst SEND_BURST). When the bucket is empty the message
-- waits in a queue that onTick drains. Health / position / combat / mob-list / ping messages are replaced by a newer
-- one of the same kind for the same player (only the latest matters); control messages (S U R A P K Q) are never replaced.
X.SEND_RATE, X.SEND_BURST, X.SEND_QUEUE_MAX = 6, 8, 150
X.sendTokens, X.sendAt, X.sendQueue = X.SEND_BURST, nil, {}
X.sendHead, X.sendTail, X.sendQueueCount = 1, 0, 0
X.REPLACEABLE = { H = true, L = true, C = true, E = true, X = true, Y = true, M = true }
X.IMPORTANT = { U = true, R = true, A = true }       -- must not get lost
X.RESENDABLE = { S = true, P = true, Q = true, K = true }   -- sent again later by the normal timers
X.stat = { sent = 0, received = 0, queued = 0, replaced = 0, dropped = 0, throttled = 0, since = GetTime() }   -- /gth perf: plain counters

local function sendMessage(target, message, retried)
    if X.simKeys[canon(target)] then
        return
    end
    local now = GetTime()
    X.sendAt = X.sendAt or now
    X.sendTokens = math.min(X.SEND_BURST, X.sendTokens + (now - X.sendAt) * X.SEND_RATE)
    X.sendAt = now
    local queue = X.sendQueue
    if X.sendQueueCount == 0 and X.sendTokens >= 1 then
        X.sendTokens = X.sendTokens - 1
        X.rawSend(target, message, retried)
        return
    end
    local kind = message:sub(1, 1)
    if X.REPLACEABLE[kind] then
        local key = canon(target)
        for i = X.sendHead, X.sendTail do
            local item = queue[i]
            if item and item.kind == kind and item.key == key and not item.retried then
                item.message = message
                X.stat.replaced = X.stat.replaced + 1
                return
            end
        end
    end
    if X.sendQueueCount >= X.SEND_QUEUE_MAX then
        for i = X.sendHead, X.sendTail do
            local item = queue[i]
            if item and X.REPLACEABLE[item.kind] then
                queue[i] = nil
                X.sendQueueCount = X.sendQueueCount - 1
                break
            end
        end
        if X.sendQueueCount >= X.SEND_QUEUE_MAX and X.IMPORTANT[kind] then
            -- an unsubscribe / revoke / allow must not get lost: make room by dropping a message that is sent again later
            for i = X.sendHead, X.sendTail do
                local item = queue[i]
                if item and X.RESENDABLE[item.kind] then
                    queue[i] = nil
                    X.sendQueueCount = X.sendQueueCount - 1
                    break
                end
            end
        end
        if X.sendQueueCount >= X.SEND_QUEUE_MAX then
            X.stat.dropped = X.stat.dropped + 1
            return
        end
    end
    X.stat.queued = X.stat.queued + 1
    X.sendTail = X.sendTail + 1
    queue[X.sendTail] = { target = target, message = message, retried = retried, kind = kind, key = canon(target) }
    X.sendQueueCount = X.sendQueueCount + 1
end

function X.drainSend()
    local queue = X.sendQueue
    if X.sendQueueCount == 0 then
        return
    end
    local now = GetTime()
    X.sendAt = X.sendAt or now
    X.sendTokens = math.min(X.SEND_BURST, X.sendTokens + (now - X.sendAt) * X.SEND_RATE)
    X.sendAt = now
    while X.sendQueueCount > 0 and X.sendTokens >= 1 do
        while X.sendHead <= X.sendTail and queue[X.sendHead] == nil do
            X.sendHead = X.sendHead + 1
        end
        if X.sendHead > X.sendTail then
            break
        end
        local item = queue[X.sendHead]
        queue[X.sendHead] = nil
        X.sendHead = X.sendHead + 1
        X.sendQueueCount = X.sendQueueCount - 1
        X.sendTokens = X.sendTokens - 1
        X.rawSend(item.target, item.message, item.retried)
    end
    if X.sendQueueCount == 0 then
        X.sendQueue, X.sendHead, X.sendTail = {}, 1, 0
    elseif X.sendHead > 64 and X.sendHead > X.sendTail / 2 then
        local compacted, count = {}, 0
        for i = X.sendHead, X.sendTail do
            local item = queue[i]
            if item then
                count = count + 1
                compacted[count] = item
            end
        end
        X.sendQueue, X.sendHead, X.sendTail = compacted, 1, count
    end
end

-- The game refused a message because it throttles add-on messages. Health, combat, mob-list, position, ping and subscribe
-- messages are not queued again (a queued copy would be old by then): the entry is marked "not sent yet", so the
-- next tick sends it again with fresh data.
function X.markUnsent(key, kind, now)
    local sub, w = subs[key], byKey[key]
    if kind == "H" and sub then
        sub.sentAt = -math.huge
    elseif kind == "C" and sub then
        sub.combat, sub.combatSentAt = nil, nil
    elseif kind == "E" and sub then
        sub.mobSentAt = nil
    elseif kind == "L" and sub then
        sub.positionSentAt = nil
    elseif kind == "S" and w then
        w.nextRenew = now + 2
    elseif kind == "X" and w then
        w.pingAt = nil
    elseif kind == "M" then
        X.mapRenewAt = 0
    elseif kind == "P" then
        local st = friendState[key]
        if st and not st.hasAddon then
            st.pinged = nil                                -- the hello was refused: ask again at the next scan
            st.pingCount = math.max((st.pingCount or 1) - 1, 0)
        end
    elseif kind == "K" then
        lastReply[key] = nil                               -- the answer was refused: answer his next hello
    elseif kind == "Q" and w then
        w.pollMiss = math.max((w.pollMiss or 1) - 1, 0)    -- not a real miss
        w.nextPoll = now + 2
    end
end

X.rawSend = function(target, message, retried)
    local key = canon(target)
    local now = GetTime()
    recentTargets[key] = now
    lastWhisperAt = now
    local send = (C_ChatInfo and C_ChatInfo.SendAddonMessage) or SendAddonMessage
    if type(send) ~= "function" then
        return
    end
    X.stat.sent = X.stat.sent + 1
    local ok, result = pcall(send, PREFIX, message, "WHISPER", target)
    local codes = Enum and Enum.SendAddonMessageResult
    -- only a numeric result code says "refused" (an older client may return a boolean: then nothing is assumed)
    if not ok or not codes or type(result) ~= "number" or result == codes.Success then
        return
    end
    local throttled = result == codes.AddonMessageThrottle
    if throttled then
        X.stat.throttled = X.stat.throttled + 1
    end
    -- unsubscribe, revoke and allow must not get lost, so try once more
    if (message == "U" or message == "R" or message == "A") then
        if not retried and C_Timer and C_Timer.After then
            C_Timer.After(2, function() sendMessage(target, message, true) end)
        end
    elseif throttled then
        X.markUnsent(key, message:sub(1, 1), now)
    end
end

-- "No player named 'X' is currently playing." -> a pattern that captures X
local function buildNotFoundPattern()
    local text = ERR_CHAT_PLAYER_NOT_FOUND_S
    if type(text) ~= "string" then
        return
    end
    text = text:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
    text = text:gsub("%%%%s", "(.+)")
    notFoundPattern = "^" .. text .. "$"
end

---------------------------------------------------------------- watched players

local function saveWatch()
    local names = {}
    for _, w in ipairs(watchers) do
        if not w.auto and not w.sim then                  -- automatic ones come back through the friend scan; fake test friends are never saved
            names[#names + 1] = w.name
        end
    end
    GTFriendsHealthMonitorCharDB.watch = names
end

local function soundName(value)
    if value == "off" then
        return "Off"
    elseif value == "default" then
        return "Raid warning"
    end
    return (tostring(value):gsub("%.ogg$", ""))
end

-- per player settings (set from the bar menu): own alert threshold, own sound, or muted
function X.playerPref(w)
    local list = GTFriendsHealthMonitorCharDB.perPlayer
    return list and w and w.key and list[w.key] or nil
end

function X.setPlayerPref(w, field, value)
    if not w or not w.key then
        return
    end
    local list = GTFriendsHealthMonitorCharDB.perPlayer
    if not list then
        list = {}
        GTFriendsHealthMonitorCharDB.perPlayer = list
    end
    local pref = list[w.key] or {}
    pref[field] = value
    if pref.alert == nil and pref.sound == nil and not pref.mute then
        list[w.key] = nil
    else
        list[w.key] = pref
    end
    if field == "alert" or field == "mute" then
        w.alerted, w.warned = false, false
    end
end

-- alert threshold in percent for this player (0 = no alert)
function X.thresholdFor(w)
    local pref = X.playerPref(w)
    if pref then
        if pref.mute then
            return 0
        end
        if pref.alert then
            return pref.alert
        end
    end
    return GTFriendsHealthMonitorCharDB.alert or 0
end

function X.soundFor(w)
    local pref = X.playerPref(w)
    return pref and pref.sound or nil          -- nil = the general sound
end

-- do not disturb: no alert of any kind (chat, sound, voice, red screen) while it is on; the bars still show the health
function X.dndActive()
    local db = GTFriendsHealthMonitorCharDB
    if db.dnd == true then
        return true
    end
    return type(db.dndUntil) == "number" and db.dndUntil == db.dndUntil
        and db.dndUntil < math.huge and db.dndUntil > -math.huge
        and time() < db.dndUntil
end

-- a clickable player name for chat lines: click = whisper, shift click = more options of the game
function X.nameLink(name)
    local short = GTFriendsHealthMonitorCharDB.shortNames and X.displayName(name) or (name:gsub("%-.*$", ""))
    return "|Hplayer:" .. name .. "|h[" .. short .. "]|h"
end

local function playAlertSound(override)
    local sound = override or GTFriendsHealthMonitorCharDB.sound
    if sound == "off" then
        return
    elseif sound == "default" then
        pcall(PlaySound, (SOUNDKIT and SOUNDKIT.RAID_WARNING) or 8959)
    else
        pcall(PlaySoundFile, MEDIA_PATH .. sound, "Master")
    end
end

-- my zone, sent along with my health so the watcher can say where I am
local function myZone()
    local now = GetTime()
    if now - X.zoneAt < 2 then
        return X.zone
    end
    X.zoneAt = now
    local zone = GetRealZoneText and GetRealZoneText() or ""
    if zone == "" and GetZoneText then
        zone = GetZoneText() or ""
    end
    X.zone = zone:gsub("[:|\r\n]", " ")
    return X.zone
end

---------------------------------------------------------------- voice (text to speech)

local SOUND_LENGTH = { ["Alarm.ogg"] = 4.1, ["Bamboo.ogg"] = 1.5, ["BB.ogg"] = 1.5, ["Bell.ogg"] = 2.0,
    ["breaking glass.ogg"] = 1.8, ["Chimes.ogg"] = 4.6, ["Doorbell.ogg"] = 2.0, ["Echo.ogg"] = 3.5, ["Haciu.ogg"] = 0.4,
    ["Iphone.ogg"] = 3.0, ["Meteor.ogg"] = 1.0, ["Nokia.ogg"] = 2.5, ["Postman.ogg"] = 1.4, ["Postman2.ogg"] = 1.0,
    ["Pssst.ogg"] = 7.4, ["Signal.ogg"] = 1.6, ["Sims.ogg"] = 1.4, ["Telegram.ogg"] = 1.0, ["Tururu.ogg"] = 1.7,
    ["Water.ogg"] = 1.9, ["Xbox.ogg"] = 1.6 }
local voiceAt                  -- when the last sentence was started
local VOICE_MAX_WAIT = 2          -- the voice starts after the sound, but never later than this

local function ttsVoices()
    if C_VoiceChat and C_VoiceChat.GetTtsVoices then
        local ok, voices = pcall(C_VoiceChat.GetTtsVoices)
        if ok and type(voices) == "table" then
            return voices
        end
    end
    return {}
end

local function ttsVoiceID()
    local voices = ttsVoices()
    if GTFriendsHealthMonitorCharDB.voiceID ~= nil then
        for _, voice in ipairs(voices) do
            if voice.voiceID == GTFriendsHealthMonitorCharDB.voiceID then
                return voice.voiceID
            end
        end
    end
    if C_TTSSettings and C_TTSSettings.GetVoiceOptionID and Enum and Enum.TtsVoiceType then
        local ok, id = pcall(C_TTSSettings.GetVoiceOptionID, Enum.TtsVoiceType.Standard)
        if ok and id ~= nil then
            return id
        end
    end
    return voices[1] and voices[1].voiceID
end

local function speakText(text)
    if not (C_VoiceChat and C_VoiceChat.SpeakText) then
        return false
    end
    local id = ttsVoiceID()
    if id == nil then
        return false
    end
    return (pcall(C_VoiceChat.SpeakText, id, text, GTFriendsHealthMonitorCharDB.voiceRate or 0, GTFriendsHealthMonitorCharDB.voiceVolume or 100))
end

local function voiceName()
    local id = ttsVoiceID()
    for _, voice in ipairs(ttsVoices()) do
        if voice.voiceID == id then
            return voice.name
        end
    end
    return "?"
end

---------------------------------------------------------------- on screen alert (red pulse)

local FLASH_TIME = 4              -- seconds the red border pulses
local FLASH_PERIOD = 0.8          -- one pulse
local flashEdges, flashLabel

local function createFlash()
    flashEdges = CreateFrame("Frame", "GTFriendsHealthMonitorFlashEdges", UIParent)
    flashEdges:SetAllPoints(UIParent)
    flashEdges:SetFrameStrata("FULLSCREEN_DIALOG")
    -- one gradient strip per side: strong at the screen edge, fading to nothing inward (smooth, no steps)
    local function fade(texture, orientation, from, to)   -- from: left / bottom, to: right / top
        if CreateColor and texture.SetGradient then
            local ok = pcall(texture.SetGradient, texture, orientation,
                CreateColor(0.95, 0.03, 0.03, from), CreateColor(0.95, 0.03, 0.03, to))
            if ok then return end
        end
        texture:SetVertexColor(0.95, 0.03, 0.03, from)
    end
    local STRONG, DEPTH = 0.65, 170
    local function edge(p1, p2, horizontal, orientation, from, to)
        local texture = flashEdges:CreateTexture(nil, "BACKGROUND")
        texture:SetTexture("Interface\\Buttons\\WHITE8X8")
        texture:SetVertexColor(1, 1, 1, 1)
        texture:SetPoint(p1, flashEdges, p1, 0, 0)
        texture:SetPoint(p2, flashEdges, p2, 0, 0)
        if horizontal then
            texture:SetWidth(DEPTH)
        else
            texture:SetHeight(DEPTH)
        end
        fade(texture, orientation, from, to)
    end
    edge("TOPLEFT", "BOTTOMLEFT", true, "HORIZONTAL", STRONG, 0)
    edge("TOPRIGHT", "BOTTOMRIGHT", true, "HORIZONTAL", 0, STRONG)
    edge("TOPLEFT", "TOPRIGHT", false, "VERTICAL", 0, STRONG)
    edge("BOTTOMLEFT", "BOTTOMRIGHT", false, "VERTICAL", STRONG, 0)

    flashLabel = CreateFrame("Frame", "GTFriendsHealthMonitorFlashLabel", UIParent)
    flashLabel:SetSize(700, 80)
    flashLabel:SetPoint("CENTER", UIParent, "CENTER", 0, 230)
    flashLabel:SetFrameStrata("FULLSCREEN_DIALOG")
    flashLabel.title = flashLabel:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    flashLabel.title:SetPoint("TOP", flashLabel, "TOP", 0, 0)
    flashLabel.title:SetTextColor(1, 0.15, 0.15)
    flashLabel.detail = flashLabel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    flashLabel.detail:SetPoint("TOP", flashLabel.title, "BOTTOM", 0, -6)
    flashLabel.detail:SetTextColor(1, 1, 1)

    flashEdges:SetScript("OnUpdate", function(self, elapsed)
        self.t = (self.t or 0) + elapsed
        if self.t >= FLASH_TIME then
            self:Hide()
            flashLabel:Hide()
            return
        end
        local fade = math.min(1, (FLASH_TIME - self.t) / 0.6)
        local pulse = 0.5 + 0.5 * math.sin(self.t * 2 * math.pi / FLASH_PERIOD - math.pi / 2)
        self:SetAlpha(fade * (0.2 + 0.8 * pulse))
        flashLabel:SetAlpha(fade)
    end)
    flashEdges:Hide()
    flashLabel:Hide()
end

local function showFlashText(title, detail)
    if not flashEdges then
        createFlash()
    end
    flashLabel.title:SetText(title)
    flashLabel.detail:SetText(detail or "")
    flashEdges.t = 0
    flashEdges:Show()
    flashLabel:Show()
end

local function showFlash(name, percent, zone)
    local detail = string.format("Health %d%%", percent)
    if zone and zone ~= "" then
        detail = detail .. "  -  " .. zone
    end
    showFlashText(name .. " IS IN DANGER!", detail)
end

X.hideFlash = function()
    if flashEdges then
        flashEdges:Hide()
    end
    if flashLabel then
        flashLabel:Hide()
    end
end

-- The voice speaks one sentence at a time, at least VOICE_GAP seconds apart. Sentences that have to wait are kept
-- in order (the same sentence is not queued twice, at most VOICE_QUEUE_MAX are kept, the oldest goes first), so
-- when several players drop at once each of them is still announced.
local VOICE_GAP = 3
local VOICE_QUEUE_MAX = 3
local voiceQueue, voiceScheduled = {}, false
X.voiceGeneration = 0

local function playPendingVoice(generation)
    if generation ~= X.voiceGeneration then
        return
    end
    voiceScheduled = false
    if #voiceQueue == 0 then
        return
    end
    local now = GetTime()
    if voiceAt and now - voiceAt < VOICE_GAP and C_Timer and C_Timer.After then
        voiceScheduled = true
        C_Timer.After(VOICE_GAP - (now - voiceAt), function() playPendingVoice(generation) end)
        return
    end
    local text = table.remove(voiceQueue, 1)
    voiceAt = now
    speakText(text)
    if #voiceQueue > 0 and C_Timer and C_Timer.After then    -- the rest follows after the gap
        voiceScheduled = true
        C_Timer.After(VOICE_GAP, function() playPendingVoice(generation) end)
    end
end

X.clearVoiceQueue = function()
    voiceQueue = {}
    X.voiceGeneration = X.voiceGeneration + 1
    voiceScheduled = false
end

local function queueVoice(text, delay)
    for _, queued in ipairs(voiceQueue) do
        if queued == text then
            return
        end
    end
    voiceQueue[#voiceQueue + 1] = text
    if #voiceQueue > VOICE_QUEUE_MAX then
        table.remove(voiceQueue, 1)
    end
    if voiceScheduled then
        return
    end
    if not (C_Timer and C_Timer.After) then
        playPendingVoice(X.voiceGeneration)
        return
    end
    voiceScheduled = true
    local generation = X.voiceGeneration
    C_Timer.After(math.max(delay or 0, 0), function() playPendingVoice(generation) end)
end

-- the alert sound, at most once per "soundGap" seconds when that option is set (0 = every alert)
local lastAlertSound = -math.huge
local function playAlertSoundThrottled(override)
    local gap = GTFriendsHealthMonitorCharDB.soundGap or 0
    local now = GetTime()
    if gap > 0 and now - lastAlertSound < gap then
        return
    end
    lastAlertSound = now
    playAlertSound(override)
end

-- how long the voice waits so it starts after the alert sound (never more than VOICE_MAX_WAIT)
function X.voiceDelay(sound)
    local delay = 0
    if sound == "default" then
        delay = 1.5
    elseif sound ~= "off" then
        delay = SOUND_LENGTH[sound] or 1.5
    end
    return math.min(delay, VOICE_MAX_WAIT)
end

-- the whole alert: red pulse, then the sound, then the voice: "<name> is in danger, health xx percent, in <zone>"
local function announce(name, percent, zone, soundValue)
    local short = (name:gsub("%-.*$", ""))
    if GTFriendsHealthMonitorCharDB.flash then
        showFlash(short, percent, zone)
    end
    playAlertSoundThrottled(soundValue)
    if GTFriendsHealthMonitorCharDB.voice then
        local text = string.format("%s is in danger, health %d percent", short, percent)
        if zone and zone ~= "" then
            text = text .. ", in " .. zone
        end
        queueVoice(text, X.voiceDelay(soundValue or GTFriendsHealthMonitorCharDB.sound))
    end
end

-- the zone of a watched player: the one he sends, else the one from the friend list
local function zoneOf(w)
    local zone = w.zone
    if not zone or zone == "" then
        zone = friendZone and friendZone(w.key)
    end
    return zone
end

-- one alert for a list of { name, percent, zone }: the single alert when it is one player,
-- otherwise one chat line, one pulse, one sound and one voice line for all of them
local groupRepeatAt = -math.huge
local function emit(list)
    groupRepeatAt = GetTime()
    if X.dndActive() then
        return
    end
    if #list == 1 then
        local a = list[1]
        printMessage(string.format("|cffff4040%s is at %d%% health!%s|r", X.nameLink(a.name), a.percent,
            (a.zone and a.zone ~= "") and (" (" .. a.zone .. ")") or ""))
        announce(a.name, a.percent, a.zone, a.sound)
        return
    end
    local shorts, parts = {}, {}
    for i, a in ipairs(list) do
        shorts[i] = (a.name:gsub("%-.*$", ""))
        parts[i] = string.format("%s %d%%", X.displayName(a.name), a.percent)
    end
    printMessage(string.format("|cffff4040%d players at low health: %s|r", #list, table.concat(parts, ", ")))
    if GTFriendsHealthMonitorCharDB.flash then
        local detail = GTFriendsHealthMonitorCharDB.pulseNames and table.concat(parts, "   ") or "several players are low"
        showFlashText(#list .. " FRIENDS IN DANGER!", detail)
    end
    playAlertSoundThrottled()
    if GTFriendsHealthMonitorCharDB.voice then
        local names = shorts[1]
        for i = 2, #shorts - 1 do
            names = names .. ", " .. shorts[i]
        end
        if #shorts > 1 then
            names = names .. " and " .. shorts[#shorts]
        end
        queueVoice(names .. " are in danger", X.voiceDelay(GTFriendsHealthMonitorCharDB.sound))
    end
end

local GROUP_WINDOW = 0.5            -- players who drop within this time are announced together
local pendingGroup, groupScheduled = {}, false
X.groupGeneration = 0

local function flushGroup(generation)
    if generation ~= X.groupGeneration then
        return
    end
    groupScheduled = false
    local list = pendingGroup
    pendingGroup = {}
    if #list > 0 then
        emit(list)
    end
end

-- a friend started Feign Death: drop his alert that is still waiting in the group window
X.cancelPendingFor = function(name)
    for i = #pendingGroup, 1, -1 do
        if pendingGroup[i].name == name then
            table.remove(pendingGroup, i)
        end
    end
end

X.clearPendingGroup = function()
    pendingGroup = {}
    X.groupGeneration = X.groupGeneration + 1
    groupScheduled = false
end

local function fireAlert(w, percent)
    w.alertAt = GetTime()
    groupRepeatAt = w.alertAt                       -- the combined repeat counts from the last alert
    if X.dndActive() then
        return
    end
    local zone = zoneOf(w)
    if GTFriendsHealthMonitorCharDB.groupAlerts and C_Timer and C_Timer.After then
        pendingGroup[#pendingGroup + 1] = { name = w.name, percent = percent, zone = zone, sound = X.soundFor(w) }
        if not groupScheduled then
            groupScheduled = true
            local generation = X.groupGeneration
            C_Timer.After(GROUP_WINDOW, function() flushGroup(generation) end)
        end
        return
    end
    emit({ { name = w.name, percent = percent, zone = zone, sound = X.soundFor(w) } })
end

-- early warning (first stage): a soft sound and a chat line when the health drops to "warnAt", before the real alert
function X.fireWarning(w, percent)
    if X.dndActive() then
        return
    end
    local zone = zoneOf(w)
    printMessage(string.format("|cffffd100%s is at %d%% health%s|r", X.nameLink(w.name), percent,
        (zone and zone ~= "") and (" (" .. zone .. ")") or ""))
    playAlertSoundThrottled(GTFriendsHealthMonitorCharDB.warnSound or "Bell.ogg")
end

-- a friend who was in danger went offline or stopped answering: we do not know if he is alive
function X.offlineNotice(w, reason)
    if w.offlineNoticed or not GTFriendsHealthMonitorCharDB.offlineWarn or not w.alerted or X.thresholdFor(w) <= 0 or X.dndActive() then
        return
    end
    w.offlineNoticed = true
    local short = (w.name:gsub("%-.*$", ""))
    local percent = (w.max and w.max > 0 and w.cur) and math.floor((w.cur / w.max) * 100 + 0.5) or nil
    local detail = percent and (" (last health " .. percent .. "%)") or ""
    printMessage(string.format("|cffff4040%s %s while in danger%s|r", X.nameLink(w.name), reason, detail))
    if GTFriendsHealthMonitorCharDB.flash then
        showFlashText(short:upper() .. " " .. reason:upper() .. "!", "was in danger" .. detail)
    end
    playAlertSoundThrottled(X.soundFor(w))
    if GTFriendsHealthMonitorCharDB.voice then
        queueVoice(string.format("%s %s while in danger", short, reason), 1)
    end
end

-- a friend started Feign Death at low health: this is not a normal "low health" alert (he is not dying), but the
-- watcher may still want to know. Alarm when his health is at or below the chosen level (/gth feign).
function X.feignAlarmApplies(percent)
    local db = GTFriendsHealthMonitorCharDB
    return db.feignAlarm and percent <= (db.feignAlarmAt or 70)
end

function X.fireFeignAlarm(w, percent)
    local pref = X.playerPref(w)
    if (pref and pref.mute) or X.dndActive() then
        return
    end
    local short = (w.name:gsub("%-.*$", ""))
    local zone = zoneOf(w)
    printMessage(string.format("|cffff9040%s feigned death at %d%% health%s|r", X.nameLink(w.name), percent,
        (zone and zone ~= "") and (" (" .. zone .. ")") or ""))
    if GTFriendsHealthMonitorCharDB.flash then
        showFlashText(short:upper() .. " FEIGNED DEATH!", string.format("health %d%%", percent))
    end
    playAlertSoundThrottled(X.soundFor(w))
    if GTFriendsHealthMonitorCharDB.voice then
        queueVoice(string.format("%s feigned death at %d percent", short, percent), 1)
    end
end

local function checkAlert(w, percent)
    if w.feigning then
        return                                            -- feigning is not dying: no alert, and keep the alert state so ending it does not alarm again
    end
    local threshold = X.thresholdFor(w)
    local pref = X.playerPref(w)
    if pref and pref.mute then
        return
    end
    local warn = GTFriendsHealthMonitorCharDB.warnAt or 0
    if warn > threshold then
        if percent <= warn and percent > threshold then
            if not w.warned and not w.alerted then
                w.warned = true
                X.fireWarning(w, percent)
            end
        elseif percent >= math.min(warn + 10, 100) then
            w.warned = false
        end
    end
    if threshold > 0 and percent <= threshold then
        if not w.alerted then
            w.alerted = true
            fireAlert(w, percent)
        end
    elseif percent >= math.min(threshold + 10, 100) then
        w.alerted = false
    end
end

local function showFrame()
    if not statusFrame then
        createStatusFrame()
    end
    statusFrame:Show()
    GTFriendsHealthMonitorCharDB.shown = true
end

local function removeWatch(w, silent, index, deferUpdate)
    if not silent then
        sendMessage(w.name, "U")
        X.clearLastPosition(w.key)
        if w.auto then
            GTFriendsHealthMonitorCharDB.autoIgnore[w.key] = true           -- removed by hand: do not add it again
        end
    end
    if X.hoverRow and X.hoverRow.entry == w then
        X.hoverRow = nil
        hideTip()
    end
    if index and watchers[index] == w then
        table.remove(watchers, index)
    else
        for i, entry in ipairs(watchers) do
            if entry == w then
                table.remove(watchers, i)
                break
            end
        end
    end
    byKey[w.key] = nil
    w.row = nil
    if X.releaseMapPin then
        X.releaseMapPin(w.key)
    end
    if not deferUpdate then
        saveWatch()
        layoutRows()
    end
end

local function addWatch(name, quiet, auto, deferUpdate)
    if not statusFrame then
        createStatusFrame()
    end

    local key = canon(name)
    local now = GetTime()
    local w = byKey[key]
    if w then
        w.state, w.last, w.started, w.legacy, w.alerted = "wait", nil, now, false, false
        w.pollMiss, w.missingSince = nil, nil
        w.nextRenew = now + RENEW
        w.cur, w.max, w.zone, w.dead, w.feigning, w.position, w.combat = nil, nil, nil, nil, nil, nil, nil
        w.combatMobs = nil
        w.warned, w.predicted, w.samples, w.offlineNoticed = false, false, nil, nil
        w.ping, w.pingAt, w.pingAnswered, w.nextPing = nil, nil, nil, nil
        if not auto then
            w.auto = false                                -- a hand-made watch is kept after relog
        end
    else
        w = { name = name, key = key, state = "wait", started = now, nextRenew = now + RENEW, legacy = false, auto = auto and true or false }
        watchers[#watchers + 1] = w
        byKey[key] = w
    end
    sendMessage(name, "S")
    if not deferUpdate then
        saveWatch()
        layoutRows()
    end
    if not quiet or GTFriendsHealthMonitorCharDB.shown ~= false then
        showFrame()
    end
    return w
end

local function stopAll()
    -- Temporary stop: friends are unsubscribed but NOT put on the "removed by hand" list.
    -- Auto-watch pauses until /gth watch, /gth auto or a reload, so nobody is blocked for good.
    X.autoPaused = true
    if #watchers > 0 then
        for i = #watchers, 1, -1 do
            sendMessage(watchers[i].name, "U")
            X.clearLastPosition(watchers[i].key)
            removeWatch(watchers[i], true, i, true)
        end
        saveWatch()
        layoutRows()
    end
end

---------------------------------------------------------------- friend list picker

-- the friends of this character, online ones first
local function readFriends()
    local list, seen = {}, {}
    local selfKey = canon(UnitName("player") or "")
    local modern = C_FriendList
    local count
    if modern and modern.GetNumFriends then
        local ok, n = pcall(modern.GetNumFriends)
        count = ok and tonumber(n) or 0
    elseif GetNumFriends then
        local ok, n = pcall(GetNumFriends)
        count = ok and tonumber(n) or 0
    else
        count = 0
    end
    for i = 1, count do
        local name, online, area
        if modern and modern.GetFriendInfoByIndex then
            local ok, info = pcall(modern.GetFriendInfoByIndex, i)
            if ok and info then
                name, online, area = info.name, info.connected, info.area
            end
        elseif GetFriendInfo then
            local ok, legacyName, _, _, legacyArea, legacyConnected = pcall(GetFriendInfo, i)
            if ok then
                name, area, online = legacyName, legacyArea, legacyConnected
            end
        end
        if type(name) == "string" and name ~= "" then
            local key = canon(name)
            if key ~= selfKey and not seen[key] then
                seen[key] = true
                list[#list + 1] = { name = name, key = key, online = online and true or false, area = area }
            end
        end
    end
    -- Battle.net friends with a WoW character: the ones online now, and the ones offline whose last
    -- WoW character is known (the game lists them with "last online ... ago")
    if C_BattleNet and C_BattleNet.GetFriendAccountInfo and BNGetNumFriends then
        local ownRealm = GetNormalizedRealmName and GetNormalizedRealmName() or ""
        for i = 1, (BNGetNumFriends() or 0) do
            local account = C_BattleNet.GetFriendAccountInfo(i)
            local game = account and account.gameAccountInfo
            if game and type(game.characterName) == "string" and game.characterName ~= ""
                and (game.clientProgram == "WoW" or (not game.isOnline and type(game.realmName) == "string" and game.realmName ~= ""))
                and (not WOW_PROJECT_ID or game.wowProjectID == nil or game.wowProjectID == WOW_PROJECT_ID) then
                local name = game.characterName
                local realm = type(game.realmName) == "string" and (game.realmName:gsub("[%s%-]", "")) or ""
                if realm ~= "" and realm ~= ownRealm then
                    name = name .. "-" .. realm
                end
                local key = canon(name)
                if key ~= selfKey and not seen[key] then
                    seen[key] = true
                    list[#list + 1] = { name = name, key = key, online = game.isOnline and true or false,
                        area = game.isOnline and game.areaName or nil }
                end
            end
        end
    end
    -- the sort key is computed once per name, not on every comparison
    for _, item in ipairs(list) do
        item.sortKey = lower(item.name)
    end
    table.sort(list, function(first, second)
        if first.online ~= second.online then
            return first.online
        end
        return first.sortKey < second.sortKey
    end)
    return list
end
---------------------------------------------------------------- automatic friends mode

-- The friend list is read again only when the game reports a change, or after FRIEND_CACHE_MAX_AGE seconds.
-- Before, every whisper from any player and every hover over a bar rebuilt the whole list (Battle.net included).
local friendCache = { list = {}, map = {} }
local friendCacheAt = -math.huge
local friendsDirty = true

local function friendData()
    local now = GetTime()
    if friendsDirty or now - friendCacheAt > FRIEND_CACHE_MAX_AGE then
        local list = readFriends()
        local map = {}
        for _, friend in ipairs(list) do
            map[friend.key] = friend
        end
        friendCache = { list = list, map = map }
        friendCacheAt, friendsDirty = now, false
    end
    return friendCache
end

local function friendLookup()
    return friendData().map
end

friendZone = function(key)
    local friend = friendLookup()[key]
    return friend and friend.area
end

-- allow a friend to see my health (unless I revoked him by hand)
local function autoAllowPlayer(name, key)
    if not GTFriendsHealthMonitorCharDB.autoAllow or GTFriendsHealthMonitorCharDB.autoBlock[key] or isSelf(name) then
        return false
    end
    if not GTFriendsHealthMonitorCharDB.allowed[key] then
        GTFriendsHealthMonitorCharDB.allowed[key] = name
        printMessage("Auto: " .. X.displayName(name) .. " (friend) can now see your health.")
    end
    return true
end

-- watch a friend who allowed me (unless I removed him by hand or he revoked me)
local function autoWatchPlayer(name, key)
    if X.autoPaused or not GTFriendsHealthMonitorCharDB.autoWatch or GTFriendsHealthMonitorCharDB.autoIgnore[key] or revoked[key] or isSelf(name) or byKey[key] then
        return
    end
    if addWatch(name, true, true) and not announced[key] then
        announced[key] = true
        printMessage("Auto: watching " .. X.displayName(name) .. ".")
    end
end

-- "P" (ping) or "K" (answer) from a friend: he has GTFriendsHealthMonitor. Allow him, and tell him so, so he can watch me.
local function handleHello(sender, key, isPing)
    local friend = friendLookup()[key]
    if not friend then
        return                                            -- only friends take part
    end
    local state = friendState[key]
    if not state then
        state = { name = friend.name }
        friendState[key] = state
    end
    state.hasAddon = true
    state.seen = GetTime()
    autoAllowPlayer(friend.name, key)

    local now = GetTime()
    if not lastReply[key] or now - lastReply[key] >= REPLY_GAP then
        lastReply[key] = now
        if isPing then
            sendMessage(sender, "K")
        end
        if GTFriendsHealthMonitorCharDB.allowed[key] then
            sendMessage(sender, "A")
        end
    end
end

-- ping online friends that may have GTFriendsHealthMonitor, forget the ones that went offline
local function scanFriends()
    local now = GetTime()
    local online, sent, removeAuto, known = {}, 0, {}, {}
    for _, friend in ipairs(friendData().list) do
        local key = friend.key
        known[key] = true
        if friend.online then
            online[key] = true
            local state = friendState[key]
            if not state then
                state = { name = friend.name }
                friendState[key] = state
            end
            if state.hasAddon then
                local newlyAllowed = not GTFriendsHealthMonitorCharDB.allowed[key]
                if autoAllowPlayer(friend.name, key) and newlyAllowed then
                    sendMessage(friend.name, "A")
                end
            end
            if state.allowedMe and GTFriendsHealthMonitorCharDB.autoWatch then
                autoWatchPlayer(friend.name, key)
            end
            if (GTFriendsHealthMonitorCharDB.autoAllow or GTFriendsHealthMonitorCharDB.autoWatch) and not state.hasAddon
                and (not state.pinged or now - state.pinged >= X.REPING_STEPS[math.min(state.pingCount or 1, #X.REPING_STEPS)])
                and sent < PINGS_PER_SCAN then
                state.pinged = now
                state.pingCount = (state.pingCount or 0) + 1
                sent = sent + 1
                sendMessage(friend.name, "P")
            end
        end
    end
    for key, state in pairs(friendState) do
        if not online[key] and not (state.seen and now - state.seen < 60) then
            if state.allowedMe and known[key] then
                state.hasAddon, state.seen, state.pinged, state.pingCount = nil, nil, nil, nil
            else
                friendState[key] = nil
            end
            announced[key] = nil
            local w = byKey[key]
            if w and w.auto then
                removeAuto[w] = true                      -- offline friend: the row goes, it returns when he logs in
            end
        end
    end
    for _, w in ipairs(watchers) do
        if w.auto and not w.sim then
            if known[w.key] then
                w.missingSince = nil
            else
                -- not on my friend list (any more): the auto row goes, but only after X.MISSING_GRACE seconds, so a
                -- friend list that is briefly empty or still loading does not drop everybody
                w.missingSince = w.missingSince or now
                if now - w.missingSince >= X.MISSING_GRACE then
                    removeAuto[w] = true
                    if w.state ~= "offline" then
                        sendMessage(w.name, "U")          -- tell him, so he stops sending until his subscription runs out
                    end
                end
            end
        end
    end
    local removed = false
    for i = #watchers, 1, -1 do
        local w = watchers[i]
        if removeAuto[w] then
            removeWatch(w, true, i, true)
            removed = true
        end
    end
    if removed then
        saveWatch()
        layoutRows()
    end
end

local function autoStatus()
    printMessage(string.format("Auto allow friends: %s, auto watch friends: %s. (/gth auto on/off/allow on/allow off/watch on/watch off/reset)",
        GTFriendsHealthMonitorCharDB.autoAllow and "ON" or "off", GTFriendsHealthMonitorCharDB.autoWatch and "ON" or "off"))
end

local function dropAutoWatchers()
    local removed = false
    for i = #watchers, 1, -1 do
        local w = watchers[i]
        if w.auto then
            sendMessage(w.name, "U")
            removeWatch(w, true, i, true)
            removed = true
        end
    end
    if removed then
        saveWatch()
        layoutRows()
    end
end

local function handleAuto(argument)
    local sub, rest = argument:match("^(%S*)%s*(.-)$")
    sub, rest = lower(sub or ""), lower(rest or "")
    local function toggle(value)
        if value == "on" then return true end
        if value == "off" then return false end
    end
    if sub == "on" or sub == "off" then
        GTFriendsHealthMonitorCharDB.autoAllow, GTFriendsHealthMonitorCharDB.autoWatch = sub == "on", sub == "on"
        if sub == "on" then
            X.autoPaused = nil                            -- only an explicit "on" or "reset" ends the pause of /gth stop
        end
    elseif sub == "allow" and toggle(rest) ~= nil then
        GTFriendsHealthMonitorCharDB.autoAllow = toggle(rest)
    elseif sub == "watch" and toggle(rest) ~= nil then
        GTFriendsHealthMonitorCharDB.autoWatch = toggle(rest)
        if toggle(rest) then
            X.autoPaused = nil
        end
    elseif sub == "reset" then
        X.autoPaused = nil
        GTFriendsHealthMonitorCharDB.autoBlock, GTFriendsHealthMonitorCharDB.autoIgnore = {}, {}
        wipe(revoked)
        printMessage("Auto mode forgot the friends you revoked or removed by hand.")
    end
    if not GTFriendsHealthMonitorCharDB.autoWatch then
        dropAutoWatchers()
    end
    if sub ~= "" and sub ~= "reset" and not GTFriendsHealthMonitorCharDB.autoAllow then
        printMessage("Friends already allowed stay allowed: use /gth list and /gth revoke to change that.")
    end
    autoDirty = true
    if refreshOptions then
        refreshOptions()
    end
    autoStatus()
end

---------------------------------------------------------------- window: flat look, same as the GatherTimes menu

local FLAT = "Interface\\Buttons\\WHITE8X8"
local C = {                                               -- the GatherTimes default colours
    bg     = { 0.07, 0.07, 0.07, 0.95 },
    header = { 0.12, 0.12, 0.12, 1 },
    border = { 0, 0, 0, 1 },
    button = { 0.16, 0.16, 0.16, 1 },
    hover  = { 0.26, 0.26, 0.26, 1 },
    active = { 0.20, 0.45, 0.30, 1 },
    close  = { 0.75, 0.20, 0.20, 1 },
    field  = { 0.04, 0.04, 0.04, 1 },
}
local PANEL_W = 300
local PAD = 6
local ROWS_TOP = 29               -- first bar: 1 px border + 22 px header + 6 px
local BAR_W = 268                 -- bar width; the x button sits right of it
local panels = {}
local settingsButton, settingsPanel, currentTab
local settingsMoving = false     -- true while the settings window is dragged: the main window stays still
local tabBodies, tabButtons = {}, {}
local refreshers = {}             -- functions that re-read the settings into the widgets

local function newBackdrop(kind, name, parent, w, h, role)
    local f = CreateFrame(kind, name, parent, BackdropTemplateMixin and "BackdropTemplate" or nil)
    f:SetSize(w, h)
    f:SetBackdrop({ bgFile = FLAT, edgeFile = FLAT, edgeSize = 1 })
    local color = C[role or "bg"]
    f:SetBackdropColor(color[1], color[2], color[3], color[4])
    f:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], C.border[4])
    return f
end

local function setButtonColor(button, color)
    button.base = color
    button:SetBackdropColor(color[1], color[2], color[3], color[4])
end

local function setActive(button, active)
    if button then
        setButtonColor(button, active and C.active or C.button)
    end
end

local function flatButton(parent, text, w, h, role)
    local b = newBackdrop("Button", nil, parent, w, h, "button")
    b.base = C.button
    b.hover = role == "close" and C.close or C.hover
    b.label = b:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    b.label:SetPoint("CENTER")
    b.label:SetText(text)
    b:SetScript("OnEnter", function(self)
        self:SetBackdropColor(self.hover[1], self.hover[2], self.hover[3], self.hover[4])
    end)
    b:SetScript("OnLeave", function(self)
        self:SetBackdropColor(self.base[1], self.base[2], self.base[3], self.base[4])
    end)
    return b
end

-- Small tooltip drawn by the add-on (the game tooltip is large). lines = { { text, r, g, b, wrap }, ... }
local tooltipFrame
local TIP_WIDTH = 210

local function showTip(owner, anchor, lines)
    if not tooltipFrame then
        tooltipFrame = newBackdrop("Frame", "GTFriendsHealthMonitorTooltip", UIParent, 10, 10, "bg")
        tooltipFrame:SetFrameStrata("TOOLTIP")
        tooltipFrame:SetClampedToScreen(true)
        tooltipFrame.lines = {}
        tooltipFrame:Hide()
    end
    local f = tooltipFrame
    local y = -4
    for i, line in ipairs(lines) do
        local fs = f.lines[i]
        if not fs then
            fs = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            f.lines[i] = fs
        end
        fs:ClearAllPoints()
        fs:SetPoint("TOPLEFT", f, "TOPLEFT", 6, y)
        fs:SetWidth(TIP_WIDTH - 12)
        fs:SetWordWrap(line[5] and true or false)
        fs:SetJustifyH("LEFT")
        fs:SetText(line[1])
        fs:SetTextColor(line[2] or 1, line[3] or 1, line[4] or 1)
        fs:Show()
        y = y - (fs:GetStringHeight() or 11) - 2
    end
    for i = #lines + 1, #f.lines do
        f.lines[i]:Hide()
    end
    f:SetSize(TIP_WIDTH, math.abs(y) + 4)
    f:ClearAllPoints()
    if anchor == "ANCHOR_RIGHT" then
        f:SetPoint("LEFT", owner, "RIGHT", 6, 0)
    else
        f:SetPoint("BOTTOM", owner, "TOP", 0, 4)
    end
    f:Show()
end

hideTip = function()
    if tooltipFrame then
        tooltipFrame:Hide()
    end
end

local function tip(widget, title, text, anchor)
    widget:HookScript("OnEnter", function(self)
        local lines = { { title, 1, 0.82, 0 } }
        if text then
            lines[2] = { text, 0.75, 0.75, 0.75, true }
        end
        showTip(self, anchor or "ANCHOR_TOP", lines)
    end)
    widget:HookScript("OnLeave", hideTip)
end

local function flatHeader(parent, title, onClose)
    local header = newBackdrop("Frame", nil, parent, 10, 22, "header")
    header:SetHeight(22)
    header:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -1, -1)
    header.title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    header.title:SetPoint("LEFT", 8, 0)
    header.title:SetText(title)
    header.close = flatButton(header, "x", 18, 18, "close")
    header.close:SetPoint("RIGHT", -2, 0)
    -- the long name must not run under the header buttons (wrench + X) or past the frame border: clip it
    header.title:SetPoint("RIGHT", header.close, "LEFT", -24, 0)
    header.title:SetJustifyH("LEFT")
    header.title:SetWordWrap(false)
    header.close:SetScript("OnClick", onClose)
    return header
end

-- check box with a caption on its right; getter() -> bool, setter(bool)
local function flatCheck(parent, text, getter, setter)
    local b = newBackdrop("Button", nil, parent, 14, 14, "button")
    b.base = C.button
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetTexture(FLAT)
    b.mark:SetPoint("TOPLEFT", 3, -3)
    b.mark:SetPoint("BOTTOMRIGHT", -3, 3)
    b.mark:SetVertexColor(C.active[1], C.active[2], C.active[3], 1)
    local caption = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    caption:SetPoint("LEFT", b, "RIGHT", 6, 0)
    caption:SetText(text)
    b:SetHitRectInsets(0, -(6 + (caption:GetStringWidth() or 0)), 0, 0)
    function b:Refresh()
        self.checked = getter() and true or false
        self.mark:SetShown(self.checked)
    end
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(C.hover[1], C.hover[2], C.hover[3], 1) end)
    b:SetScript("OnLeave", function(self) self:SetBackdropColor(C.button[1], C.button[2], C.button[3], 1) end)
    b:SetScript("OnClick", function(self)
        self.checked = not self.checked
        self.mark:SetShown(self.checked)
        setter(self.checked)
    end)
    refreshers[#refreshers + 1] = function() b:Refresh() end
    b:Refresh()
    return b
end

-- slider with a caption above it; label is a format string ("Low health alert: %s")
local function flatSlider(parent, w, label, minV, maxV, step, getter, setter, fmt)
    local c = CreateFrame("Frame", nil, parent)
    c:SetSize(w, 32)
    c.text = c:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    c.text:SetPoint("TOPLEFT", 0, 0)

    local s = CreateFrame("Slider", nil, c)
    s:SetOrientation("HORIZONTAL")
    s:SetSize(w - 48, 12)
    s:SetPoint("TOPLEFT", 24, -17)
    s:SetMinMaxValues(minV, maxV)
    s:SetValueStep(step)
    if s.SetObeyStepOnDrag then
        s:SetObeyStepOnDrag(true)
    end
    local track = s:CreateTexture(nil, "BACKGROUND")
    track:SetTexture(FLAT)
    track:SetVertexColor(0.2, 0.2, 0.2, 1)
    track:SetPoint("LEFT")
    track:SetPoint("RIGHT")
    track:SetHeight(4)
    s:SetThumbTexture(FLAT)
    local thumb = s:GetThumbTexture()
    thumb:SetSize(8, 12)
    thumb:SetVertexColor(0.55, 0.55, 0.55, 1)

    -- < and > step the value by one step (same clamping and rounding as dragging)
    local function nudge(delta)
        local value = math.floor(s:GetValue() / step + 0.5) * step + delta * step
        s:SetValue(math.max(minV, math.min(maxV, value)))
    end
    local left = flatButton(c, "<", 18, 14)
    left:SetPoint("TOPLEFT", 2, -16)
    left:SetScript("OnClick", function() nudge(-1) end)
    tip(left, "Decrease", "Lower the value by one step.")
    local right = flatButton(c, ">", 18, 14)
    right:SetPoint("TOPRIGHT", -2, -16)
    right:SetScript("OnClick", function() nudge(1) end)
    tip(right, "Increase", "Raise the value by one step.")

    local function caption(value)
        c.text:SetText(string.format(label, fmt and fmt(value) or tostring(value)))
    end
    function c:Refresh()
        self.syncing = true
        local value = getter()
        s:SetValue(value)
        caption(value)
        self.syncing = false
    end
    s:SetScript("OnValueChanged", function(_, value)
        if c.syncing then
            return
        end
        value = math.floor(value / step + 0.5) * step
        setter(value)
        caption(value)
    end)
    c.slider = s
    refreshers[#refreshers + 1] = function() c:Refresh() end
    c:Refresh()
    return c
end

local function flatEditBox(parent, w, h)
    local e = newBackdrop("EditBox", nil, parent, w, h, "field")
    e:SetFontObject(GameFontHighlightSmall)
    e:SetAutoFocus(false)
    e:SetTextInsets(4, 4, 0, 0)
    e:SetJustifyH("CENTER")
    e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    e:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    e:HookScript("OnEditFocusGained", function(self)
        self:SetBackdropBorderColor(C.active[1], C.active[2], C.active[3], 1)
    end)
    e:HookScript("OnEditFocusLost", function(self)
        self:SetBackdropBorderColor(C.border[1], C.border[2], C.border[3], 1)
    end)
    return e
end

-- one full-screen click catcher for all dropdowns: a click anywhere else closes the open list
local sharedCatcher, openList
local function getCatcher()
    if not sharedCatcher then
        sharedCatcher = CreateFrame("Button", nil, UIParent)
        sharedCatcher:SetAllPoints(UIParent)
        sharedCatcher:SetFrameStrata("DIALOG")
        sharedCatcher:SetFrameLevel(49)
        sharedCatcher:Hide()
        sharedCatcher:SetScript("OnClick", function()
            if openList then
                openList:Hide()
            end
        end)
    end
    return sharedCatcher
end

-- dropdown: a flat button that opens a flat list (scrolls with the mouse wheel).
-- getItems() -> { { text, color = {r,g,b}, selected = bool, value = any }, ... }, onSelect(item)
local function flatDropdown(parent, w, h, getItems, onSelect, maxRows)
    maxRows = maxRows or 10
    local ROW = 18
    local dd = flatButton(parent, "", w, h)
    dd.label:ClearAllPoints()
    dd.label:SetPoint("LEFT", 8, 0)
    dd.label:SetPoint("RIGHT", -18, 0)
    dd.label:SetJustifyH("LEFT")
    dd.label:SetWordWrap(false)
    dd.arrow = dd:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    dd.arrow:SetPoint("RIGHT", -6, 0)
    dd.arrow:SetText("v")

    local list = newBackdrop("Frame", nil, dd, w, 2 + ROW, "bg")
    list:SetPoint("TOPLEFT", dd, "BOTTOMLEFT", 0, -1)
    list:SetFrameStrata("DIALOG")
    list:SetFrameLevel(50)
    list:EnableMouseWheel(true)
    list:Hide()
    dd.list = list

    local thumb = list:CreateTexture(nil, "OVERLAY")
    thumb:SetTexture(FLAT)
    thumb:SetVertexColor(0.70, 0.70, 0.70, 1)            -- a clearly visible scroll bar
    thumb:SetWidth(4)
    thumb:Hide()

    local items, offset, uiRows = {}, 0, {}

    local function createOption(i)
        local row = CreateFrame("Button", nil, list)
        row:SetHeight(ROW)
        row:SetPoint("TOPLEFT", list, "TOPLEFT", 1, -1 - (i - 1) * ROW)
        row:SetPoint("TOPRIGHT", list, "TOPRIGHT", -1, -1 - (i - 1) * ROW)
        row.hl = row:CreateTexture(nil, "BACKGROUND")
        row.hl:SetAllPoints()
        row.hl:SetTexture(FLAT)
        row.hl:SetVertexColor(C.hover[1], C.hover[2], C.hover[3], 1)
        row.hl:Hide()
        row.accent = row:CreateTexture(nil, "OVERLAY")        -- green mark: the picked entry
        row.accent:SetWidth(2)
        row.accent:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
        row.accent:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
        row.accent:SetColorTexture(0.2, 0.85, 0.35, 1)
        row.accent:Hide()
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.text:SetPoint("LEFT", 7, 0)
        row.text:SetPoint("RIGHT", -8, 0)
        row.text:SetJustifyH("LEFT")
        row.text:SetWordWrap(false)
        row:SetScript("OnEnter", function(self) self.hl:Show() end)
        row:SetScript("OnLeave", function(self) self.hl:Hide() end)
        row:SetScript("OnClick", function(self)
            list:Hide()
            if self.item and onSelect then
                onSelect(self.item)
            end
        end)
        return row
    end

    local function render()
        local total = #items
        local shown = math.min(total, maxRows)
        offset = math.max(0, math.min(offset, total - shown))
        for i = 1, maxRows do
            local row = uiRows[i]
            if i <= shown then
                row = row or createOption(i)
                uiRows[i] = row
                local item = items[offset + i]
                row.item = item
                row.text:SetText(item.text)
                local color = item.color or { 1, 1, 1 }
                row.text:SetTextColor(color[1], color[2], color[3])
                row.accent:SetShown(item.selected == true)
                row:Show()
            elseif row then
                row:Hide()
            end
        end
        if total > maxRows then
            local height = shown * ROW
            local thumbHeight = math.max(10, height * shown / total)
            thumb:SetHeight(thumbHeight)
            thumb:ClearAllPoints()
            thumb:SetPoint("TOPRIGHT", list, "TOPRIGHT", -1, -1 - (height - thumbHeight) * offset / (total - shown))
            thumb:Show()
        else
            thumb:Hide()
        end
    end

    list:SetScript("OnMouseWheel", function(_, delta)
        offset = offset - delta * 2
        render()
    end)
    list:SetScript("OnShow", function()
        openList = list
        getCatcher():Show()
        dd.arrow:SetText("^")
    end)
    list:SetScript("OnHide", function()
        if openList == list then
            openList = nil
        end
        getCatcher():Hide()
        dd.arrow:SetText("v")
    end)
    dd:SetScript("OnClick", function()
        if list:IsShown() then
            list:Hide()
            return
        end
        items = getItems()
        offset = 0
        for i, item in ipairs(items) do
            if item.selected then
                offset = math.max(0, i - 3)                     -- open with the picked entry in view
                break
            end
        end
        local height = 2 + math.min(#items, maxRows) * ROW
        list:SetHeight(height)
        -- the list does not fit below inside the settings window but does fit above the button: open it upwards,
        -- so it does not hang over the window border (a list taller than the window keeps opening downwards)
        local up = false
        if settingsPanel and settingsPanel:IsShown() and dd:GetBottom() and dd:GetTop()
            and settingsPanel:GetBottom() and settingsPanel:GetTop() then
            local scale, panelScale = dd:GetEffectiveScale(), settingsPanel:GetEffectiveScale()
            local fitsBelow = (dd:GetBottom() - 1 - height) * scale >= settingsPanel:GetBottom() * panelScale
            local fitsAbove = (dd:GetTop() + 1 + height) * scale <= settingsPanel:GetTop() * panelScale
            up = not fitsBelow and fitsAbove
        end
        list:ClearAllPoints()
        if up then
            list:SetPoint("BOTTOMLEFT", dd, "TOPLEFT", 0, 1)
        else
            list:SetPoint("TOPLEFT", dd, "BOTTOMLEFT", 0, -1)
        end
        render()
        list:Show()
    end)
    return dd
end

---------------------------------------------------------------- window: health bars

-- text of a bar: the health part from the dropdown (both / total / percent / ping) and, optionally, the ping
local function pingText(w)
    return w.ping and (w.ping .. " ms") or "-- ms"
end

local function healthText(w, percent)
    local mode = GTFriendsHealthMonitorCharDB.display or "both"
    local withPing = mode:sub(-5) == "_ping"
    local base = withPing and mode:sub(1, -6) or mode
    if base == "ping" then
        return pingText(w)
    end
    local health
    if base == "total" then
        health = string.format("%d / %d", w.cur, w.max)
    elseif base == "percent" then
        health = string.format("%d%%", percent)
    else
        health = string.format("%d / %d   %d%%", w.cur, w.max, percent)
    end
    if withPing then
        return health .. "   " .. pingText(w)
    end
    return health
end

-- a friend's combat state, only while it is fresh (the target repeats it every heartbeat)
X.COMBAT_STALE = 30
function X.isInCombat(w)
    return w.state == "ok" and not w.dead and w.combat == true and GetTime() - (w.combatSeen or 0) <= X.COMBAT_STALE
end

function X.displayName(name)
    if not GTFriendsHealthMonitorCharDB.shortNames then
        return name
    end
    local short = name:gsub("%-.*$", "")
    local first, fourth
    local index, position = 1, 0
    while index <= #short do
        local lead = short:byte(index)
        local length = lead >= 240 and 4 or (lead >= 224 and 3 or (lead >= 192 and 2 or 1))
        position = position + 1
        if position == 1 then
            first = short:sub(index, index + length - 1)
        elseif position == 4 then
            fourth = short:sub(index, index + length - 1)
            break
        end
        index = index + length
    end
    if first and fourth then
        return first:upper() .. fourth:upper()
    end
    return name
end

-- the bar tooltip; drawn again when the hovered player sends news, so it never shows old numbers
X.PING_HOVER = 8                  -- seconds a ping is measured after the mouse was on the bar
function X.showRowTip(row)
    local w = row.entry
    if not w then
        return
    end
    local lines = { { X.displayName(w.name), 1, 0.82, 0 } }
    if w.state == "ok" and w.max and w.max > 0 then
        lines[#lines + 1] = { string.format("Health: %d / %d (%d%%)", w.cur, w.max, math.floor((w.cur / w.max) * 100 + 0.5)), 1, 1, 1 }
    end
    if w.feigning then
        lines[#lines + 1] = { "Status: Feign Death", 1, 0.75, 0.25 }
    end
    if w.state == "ok" and not w.dead and w.combat ~= nil
        and (w.combat == false or GetTime() - (w.combatSeen or 0) <= X.COMBAT_STALE) then
        if w.combat then
            lines[#lines + 1] = { "Combat: IN COMBAT", 1, 0.3, 0.3 }
            if w.combatMobs and #w.combatMobs > 0 then
                lines[#lines + 1] = { "In combat with: " .. table.concat(w.combatMobs, ", "), 1, 0.7, 0.45, true }
            end
        else
            lines[#lines + 1] = { "Combat: out of combat", 0.6, 0.9, 0.6 }
        end
    end
    local zone = w.zone
    if not zone or zone == "" then
        zone = friendZone and friendZone(w.key)
    end
    if zone and zone ~= "" then
        lines[#lines + 1] = { "Zone: " .. zone, 0.6, 0.85, 1 }
    end
    local position = w.position
    if position and GetTime() - position.seen <= X.POSITION_STALE then
        local mapName = "Map " .. position.mapID
        if C_Map and C_Map.GetMapInfo then
            local mapInfo = C_Map.GetMapInfo(position.mapID)
            if mapInfo and mapInfo.name then
                mapName = mapInfo.name
            end
        end
        lines[#lines + 1] = { string.format("Position: %s  %.1f%%, %.1f%%", mapName, position.x * 100, position.y * 100), 0.8, 0.9, 0.65, true }
    end
    lines[#lines + 1] = { "Ping: " .. pingText(w), 0.7, 0.9, 0.7 }
    showTip(row.bar, "ANCHOR_TOP", lines)
end

function X.refreshTipFor(w)
    local row = X.hoverRow
    if row and row.entry == w then
        X.showRowTip(row)
    end
end

local function createRow()
    local row = CreateFrame("Frame", nil, statusFrame)
    row:SetSize(288, 18)

    row.box = newBackdrop("Frame", nil, row, BAR_W, 18, "field")
    row.box:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)

    row.bar = CreateFrame("StatusBar", nil, row.box)
    row.bar:SetPoint("TOPLEFT", row.box, "TOPLEFT", 1, -1)
    row.bar:SetPoint("BOTTOMRIGHT", row.box, "BOTTOMRIGHT", -1, 1)
    row.bar:SetStatusBarTexture(FLAT)
    row.bar:SetMinMaxValues(0, 1)
    row.bar:SetValue(0)

    row.name = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.name:SetPoint("LEFT", row.bar, "LEFT", 5, 0)
    row.name:SetWidth(120)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)

    row.info = row.bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.info:SetPoint("RIGHT", row.bar, "RIGHT", -5, 0)
    row.info:SetWidth(130)
    row.info:SetJustifyH("RIGHT")
    row.info:SetWordWrap(false)

    row.combat = row.bar:CreateTexture(nil, "OVERLAY")            -- the crossed swords: this friend is in combat
    row.combat:SetSize(14, 14)
    row.combat:SetTexture("Interface\\CharacterFrame\\UI-StateIcon")
    row.combat:SetTexCoord(0.5, 1, 0, 0.49)
    row.combat:SetPoint("RIGHT", row.info, "LEFT", -3, 0)
    row.combat:Hide()

    row.bar:EnableMouse(true)
    row.bar:SetScript("OnMouseUp", function(self, button)
        if not row.entry then
            return
        end
        if button == "RightButton" then
            openPlayerMenu(row.entry, self)
        elseif button == "LeftButton" then
            if IsShiftKeyDown() then
                if ChatFrame_SendTell then
                    pcall(ChatFrame_SendTell, row.entry.name)      -- shift click: whisper
                end
            else
                X.enterSlashCommand("/targetexact " .. row.entry.name)
            end
        end
    end)
    row.bar:SetScript("OnEnter", function()
        local w = row.entry
        if not w then
            return
        end
        X.hoverRow = row
        w.pingWantedUntil = GetTime() + X.PING_HOVER           -- measure the ping while the tooltip is open
        w.nextPing = nil
        X.showRowTip(row)
    end)
    row.bar:SetScript("OnLeave", function()
        if X.hoverRow == row then
            X.hoverRow = nil
        end
        hideTip()
    end)

    return row
end

local MIN_BAR, MAX_BAR = 190, 460      -- MIN_BAR: the header (title and two buttons) must fit; MAX_BAR: room for long nicknames with spaces

-- the window fits its content: the width follows the widest name + health text (between MIN_BAR and MAX_BAR),
-- the height follows the number of bars
local widthDirty = false

local function fitWidth()
    if not statusFrame then
        return
    end
    local need = 0
    for _, w in ipairs(watchers) do
        if w.row then
            need = math.max(need, (w.row.name:GetStringWidth() or 0) + (w.row.info:GetStringWidth() or 0) + 24
                + ((w.row.combat and w.row.combat:IsShown()) and 18 or 0))
        end
    end
    local barW = math.max(MIN_BAR, math.min(MAX_BAR, need))
    for _, w in ipairs(watchers) do
        local row = w.row
        if row then
            local infoW = row.info:GetStringWidth() or 0
            local nameW = math.max(40, barW - infoW - 16 - ((row.combat and row.combat:IsShown()) and 18 or 0))
            if row.fitBar ~= barW then
                row.fitBar = barW
                row:SetWidth(barW)
                row.box:SetWidth(barW)
            end
            if row.fitInfo ~= infoW + 4 then
                row.fitInfo = infoW + 4
                row.info:SetWidth(infoW + 4)
            end
            if row.fitName ~= nameW then
                row.fitName = nameW
                row.name:SetWidth(nameW)
            end
        end
    end
    if X.fitFrameW ~= barW then
        X.fitFrameW = barW
        statusFrame:SetWidth(barW + PAD * 2)
    end
    widthDirty = false
end

X.COL = { grey = { 0.65, 0.65, 0.65 }, white = { 1, 1, 1 }, feign = { 1, 0.75, 0.25 }, dead = { 1, 0.25, 0.25 } }

renderEntry = function(w)
    local row = w.row
    if not row then
        return
    end
    local displayName = X.displayName(w.name)
    -- draw only when something the bar shows has changed (most messages repeat the same health)
    local mode = GTFriendsHealthMonitorCharDB.display or "both"
    local inCombat = X.isInCombat(w)
    local threshold = X.thresholdFor(w)
    if row.sState == w.state and row.sCur == w.cur and row.sMax == w.max and row.sDead == w.dead
        and row.sFeign == w.feigning and row.sCombat == inCombat and row.sMode == mode and row.sRed == threshold
        and row.sPing == w.ping and row.nameText == displayName then
        return
    end
    row.sState, row.sCur, row.sMax, row.sDead, row.sFeign = w.state, w.cur, w.max, w.dead, w.feigning
    row.sCombat, row.sMode, row.sRed, row.sPing = inCombat, mode, threshold, w.ping
    local value, r, g, b = 0, 0.35, 0.35, 0.35
    local info, infoColor = "", X.COL.grey
    if w.state == "ok" and w.feigning then
        info = "FEIGN DEATH"
        infoColor = X.COL.feign
        value = 0
    elseif w.state == "ok" and w.dead then
        info = "DEAD"                                           -- dead: empty grey bar and a red DEAD label
        infoColor = X.COL.dead
    elseif w.state == "ok" and w.max and w.max > 0 then
        local percent = math.floor((w.cur / w.max) * 100 + 0.5)
        info = healthText(w, percent)
        infoColor = X.COL.white
        value = math.min(w.cur / w.max, 1)
        local redAt = threshold > 0 and threshold or 25
        if percent <= redAt then
            r, g, b = 0.75, 0.20, 0.20                          -- flat red (the close button red)
        elseif percent <= math.max(50, redAt) then
            r, g, b = 0.80, 0.62, 0.15
        else
            r, g, b = 0.20, 0.55, 0.32                          -- flat green (the active button green)
        end
    elseif w.state == "ok" then
        info = "health unavailable"
    elseif w.state == "stale" then
        info = "no recent response"
    elseif w.state == "none" then
        info = "no response"
    elseif w.state == "offline" then
        info = "offline"
    else
        info = "requesting..."
    end
    if row.nameText ~= displayName then
        row.nameText = displayName
        row.name:SetText(displayName)
        widthDirty = true
    end
    if row.infoText ~= info then
        row.infoText = info
        row.info:SetText(info)
        widthDirty = true
    end
    row.info:SetTextColor(infoColor[1], infoColor[2], infoColor[3])
    if row.combat and row.combat:IsShown() ~= inCombat then
        row.combat:SetShown(inCombat)
        widthDirty = true
    end
    row.bar:SetValue(value)
    row.bar:SetStatusBarColor(r, g, b, 1)
end

layoutRows = function()
    if not statusFrame then
        return
    end
    for i, w in ipairs(watchers) do
        rows[i] = rows[i] or createRow()
        local row = rows[i]
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", statusFrame, "TOPLEFT", PAD, -(ROWS_TOP + (i - 1) * ROW_STEP))
        row.entry = w
        w.row = row
        row:Show()
        renderEntry(w)
    end
    for i = #watchers + 1, #rows do
        rows[i].entry = nil
        rows[i]:Hide()
    end
    statusText:SetShown(#watchers == 0)
    fitWidth()
    -- header, then the bars, with the same 6 px padding at the bottom
    statusFrame:SetHeight(ROWS_TOP + math.max(#watchers, 1) * ROW_STEP - (ROW_STEP - ROW_H) + PAD)
end

---------------------------------------------------------------- window: settings panel

local function hidePanels()
    for _, panel in pairs(panels) do
        panel:Hide()
    end
    if settingsButton then
        setActive(settingsButton, false)
    end
end

local function newPanel(key, title, height)
    local panel = newBackdrop("Frame", "GTFriendsHealthMonitorPanel" .. key, statusFrame, PANEL_W, height, "bg")
    panel:SetPoint("TOPLEFT", statusFrame, "TOPRIGHT", 2, 0)
    panel:Hide()
    panel.header = flatHeader(panel, title, hidePanels)
    panel.content = CreateFrame("Frame", nil, panel)
    panel.content:SetPoint("TOPLEFT", panel.header, "BOTTOMLEFT", PAD, -PAD)
    panel.content:SetPoint("BOTTOMRIGHT", panel, "BOTTOMRIGHT", -PAD, PAD)
    panels[key] = panel
    return panel
end

-- the settings window has two tabs; each tab is a body frame below the tab row
local function newTab(key)
    local body = CreateFrame("Frame", nil, settingsPanel.content)
    body:SetPoint("TOPLEFT", settingsPanel.content, "TOPLEFT", 0, -26)
    body:SetPoint("BOTTOMRIGHT", settingsPanel.content, "BOTTOMRIGHT", 0, 0)
    body:Hide()
    tabBodies[key] = body
    return body
end

local FRIEND_PICKER_ROWS = 14

local function friendItems()
    local friends = readFriends()
    local online = 0
    local items = {}
    for _, friend in ipairs(friends) do
        if friend.online then
            online = online + 1
        end
        items[#items + 1] = {
            text = friend.online and friend.name or (friend.name .. "  (offline)"),
            color = friend.online and { 0.30, 0.85, 0.40 } or { 0.55, 0.55, 0.55 },
            value = friend.name,
        }
    end
    if #items == 0 then
        items[1] = { text = "Your friend list is empty", color = { 0.55, 0.55, 0.55 } }
        return items
    end
    -- the count first, so the list can be checked against the game's friend list
    table.insert(items, 1, { text = string.format("%d friends, %d online", #friends, online), color = { 0.85, 0.75, 0.35 } })
    if #items > FRIEND_PICKER_ROWS then
        items[#items + 1] = { text = "scroll the list for more", color = { 0.55, 0.55, 0.55 } }
    end
    return items
end

local function buildPlayers()
    local content = newTab("players")

    local label = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    label:SetPoint("TOPLEFT", 0, 0)
    label:SetText("Player (Name or Name-Realm)")

    playerInput = flatEditBox(content, 288, 20)
    playerInput:SetPoint("TOPLEFT", 0, -16)
    playerInput:SetScript("OnEnterPressed", function(self)
        handleCommand("watch", self:GetText())
        self:ClearFocus()
    end)
    tip(playerInput, "Player name", "Leave it empty to use your target, or pick a friend below.")

    local picker = flatDropdown(content, 288, 20, friendItems, function(item)
        if item.value then
            playerInput:SetText(item.value)
        end
    end, FRIEND_PICKER_ROWS)
    picker:SetPoint("TOPLEFT", 0, -42)
    picker.label:SetText("Pick a friend...")
    tip(picker, "Friend list", "Online friends are green. Click one to put the name in the box.")

    local tips = {
        watch = "Add this player to the list. They must have allowed you.",
        allow = "Let this player see your health.",
        revoke = "Stop this player from seeing your health.",
        stop = "Stop watching the typed player, or everyone when the box is empty.",
    }
    local names = { { "Watch", "watch" }, { "Allow", "allow" }, { "Revoke", "revoke" }, { "Stop", "stop" } }
    for i, entry in ipairs(names) do
        local button = flatButton(content, entry[1], 69, 20)
        button:SetPoint("TOPLEFT", (i - 1) * 73, -68)
        button:SetScript("OnClick", function()
            handleCommand(entry[2], playerInput:GetText())
        end)
        tip(button, entry[1], tips[entry[2]])
    end

    local note = content:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    note:SetPoint("TOPLEFT", 0, -96)
    note:SetWidth(288)
    note:SetJustifyH("LEFT")
    note:SetText("Friends with GTFriendsHealthMonitor need none of this. The options below do it for them.")

    local autoAllow = flatCheck(content, "Auto allow friends", function() return GTFriendsHealthMonitorCharDB.autoAllow end, function(value)
        GTFriendsHealthMonitorCharDB.autoAllow = value
        autoDirty = true
    end)
    autoAllow:SetPoint("TOPLEFT", 0, -136)
    tip(autoAllow, "Auto allow friends", "Friends who run GTFriendsHealthMonitor can see your health without you typing anything.", "ANCHOR_RIGHT")

    local autoWatch = flatCheck(content, "Auto watch friends", function() return GTFriendsHealthMonitorCharDB.autoWatch end, function(value)
        GTFriendsHealthMonitorCharDB.autoWatch = value
        if value then
            X.autoPaused = nil                            -- ticking the box again ends the pause of /gth stop
        else
            dropAutoWatchers()
        end
        autoDirty = true
    end)
    autoWatch:SetPoint("TOPLEFT", 0, -158)
    tip(autoWatch, "Auto watch friends", "Friends who allowed you get a health bar by themselves.", "ANCHOR_RIGHT")

    local sharePosition = flatCheck(content, "Share my map position (opt-in)", function() return GTFriendsHealthMonitorCharDB.sharePosition end, function(value)
        handleCommand("sharepos", value and "on" or "off")
    end)
    sharePosition:SetPoint("TOPLEFT", 0, -180)
    tip(sharePosition, "Share my map position", "When on, players you have allowed who are watching you receive your map and coordinates about every 10 seconds, faster while they have the world map open (Advanced tab). Off by default. They can see it by hovering your bar.", "ANCHOR_RIGHT")

    local shareLoot = flatCheck(content, "Share my loot messages (opt-in)", function() return GTFriendsHealthMonitorCharDB.shareLoot end, function(value)
        handleCommand("loot", value and "on" or "off")
    end)
    shareLoot:SetPoint("TOPLEFT", 0, -202)
    tip(shareLoot, "Share my loot messages", "When on, players you have allowed who are watching you see the items you loot in chat, in any zone. Off by default.", "ANCHOR_RIGHT")

    local DISPLAY = {
        { "both", "Both: 3207 / 3207   100%" },
        { "total", "Total health: 3207 / 3207" },
        { "percent", "Percentage: 100%" },
        { "ping", "Ping only: 45 ms" },
        { "both_ping", "Both + ping: 3207 / 3207   100%   45 ms" },
        { "total_ping", "Total + ping: 3207 / 3207   45 ms" },
        { "percent_ping", "Percentage + ping: 100%   45 ms" },
    }
    local function displayItems()
        local items = {}
        for _, d in ipairs(DISPLAY) do
            items[#items + 1] = { text = d[2], value = d[1], selected = (GTFriendsHealthMonitorCharDB.display or "both") == d[1] }
        end
        return items
    end
    local showLabel = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    showLabel:SetPoint("TOPLEFT", 0, -230)
    showLabel:SetText("Health text on the bars")
    local show = flatDropdown(content, 288, 20, displayItems, function(item)
        if item.value then
            GTFriendsHealthMonitorCharDB.display = item.value
            for _, w in ipairs(watchers) do
                renderEntry(w)
            end
            refreshOptions()
        end
    end, #DISPLAY)
    show:SetPoint("TOPLEFT", 0, -246)
    tip(show, "Health text", "Show the total health, the percentage, or both on each bar.")
    refreshers[#refreshers + 1] = function()
        local current = GTFriendsHealthMonitorCharDB.display or "both"
        for _, d in ipairs(DISPLAY) do
            if d[1] == current then
                show.label:SetText("Show: " .. d[2]:gsub(":.*$", ""))
            end
        end
    end

    local shortNames = flatCheck(content, "Short names on bars and tooltips", function()
        return GTFriendsHealthMonitorCharDB.shortNames
    end, function(value)
        GTFriendsHealthMonitorCharDB.shortNames = value
        for _, w in ipairs(watchers) do
            renderEntry(w)
            X.refreshTipFor(w)
        end
        X.updateMapPins()
    end)
    shortNames:SetPoint("TOPLEFT", 0, -272)
    tip(shortNames, "Short names", "Shows the first and fourth characters in uppercase (Bigducxz -> BD) on bars, tooltips, map pins and add-on chat. Names shorter than four characters stay unchanged. Full names remain in menus and command arguments.")
    return content
end

local function soundItems()
    local items = {}
    for _, value in ipairs(SOUND_CHOICES) do
        items[#items + 1] = { text = soundName(value), value = value, selected = value == GTFriendsHealthMonitorCharDB.sound }
    end
    return items
end

local function voiceItems()
    local items, current = {}, ttsVoiceID()
    for _, voice in ipairs(ttsVoices()) do
        items[#items + 1] = { text = tostring(voice.name), value = voice.voiceID, selected = voice.voiceID == current }
    end
    if #items == 0 then
        items[1] = { text = "No text to speech voice installed", color = { 0.55, 0.55, 0.55 } }
    end
    return items
end

-- window height per tab = header and padding (29) + tab row (26) + the lowest control + bottom padding (6) + a little room
X.TAB_HEIGHT = { players = 354, alerts = 322, advanced = 330, help = 330 }     -- help: short fixed height, the text scrolls

-- simple settings: the few things most people need
local function buildAlerts()
    local content = newTab("alerts")

    local level = flatSlider(content, 288, "Low health alert: %s", 0, 100, 5,
        function() return GTFriendsHealthMonitorCharDB.alert or 0 end,
        function(value)
            GTFriendsHealthMonitorCharDB.alert = value
            for _, w in ipairs(watchers) do
                w.alerted, w.warned = false, false
                renderEntry(w)
            end
        end,
        function(value) return value > 0 and (value .. "%") or "off" end)
    level:SetPoint("TOPLEFT", 0, 0)
    tip(level.slider, "Low health alert", "The alert starts when a watched player drops to this health or lower. Off = no alert.")

    local sound = flatDropdown(content, 288, 20, soundItems, function(item)
        GTFriendsHealthMonitorCharDB.sound = item.value
        refreshOptions()
        playAlertSound()
    end, 10)
    sound:SetPoint("TOPLEFT", 0, -42)
    tip(sound, "Alert sound", "Click to choose. The sound plays when you pick it.")
    refreshers[#refreshers + 1] = function()
        sound.label:SetText("Sound: " .. soundName(GTFriendsHealthMonitorCharDB.sound))
    end

    local voiceCheck = flatCheck(content, "Voice alert (name, health, zone)", function() return GTFriendsHealthMonitorCharDB.voice end, function(value)
        GTFriendsHealthMonitorCharDB.voice = value
        if not value then
            X.clearVoiceQueue()
        end
    end)
    voiceCheck:SetPoint("TOPLEFT", 0, -74)

    local flashCheck = flatCheck(content, "Screen alert (red pulse)", function() return GTFriendsHealthMonitorCharDB.flash end, function(value)
        GTFriendsHealthMonitorCharDB.flash = value
        if value then
            showFlash(UnitName("player"), 20, myZone())
        else
            X.hideFlash()
        end
    end)
    flashCheck:SetPoint("TOPLEFT", 0, -96)

    local warn = flatSlider(content, 288, "Early warning at: %s", 0, 90, 5,
        function() return GTFriendsHealthMonitorCharDB.warnAt or 0 end,
        function(value)
            GTFriendsHealthMonitorCharDB.warnAt = value
            for _, w in ipairs(watchers) do
                w.warned = false
            end
        end,
        function(value) return value > 0 and (value .. "%") or "off" end)
    warn:SetPoint("TOPLEFT", 0, -122)
    tip(warn.slider, "Early warning", "A soft sound and a chat line when a friend drops to this health, before the real alert. Off = no early warning. /gth warn <percent>.")

    local dndCheck = flatCheck(content, "Do not disturb (silence all alerts)", function() return X.dndActive() end, function(value)
        GTFriendsHealthMonitorCharDB.dnd = value
        GTFriendsHealthMonitorCharDB.dndUntil = nil
        if value then
            X.clearVoiceQueue()
            X.clearPendingGroup()
            X.hideFlash()
        end
        if X.updateDndTitle then
            X.updateDndTitle()
        end
    end)
    dndCheck:SetPoint("TOPLEFT", 0, -162)
    tip(dndCheck, "Do not disturb", "No chat line, sound, voice or red screen while it is on. The bars still show the health. /gth dnd <minutes> sets a timer.", "ANCHOR_RIGHT")

    local test = flatButton(content, "Test alert", 288, 22)
    test:SetPoint("TOPLEFT", 0, -190)
    test:SetScript("OnClick", function()
        announce(UnitName("player"), 20, myZone())
    end)
    tip(test, "Test alert", "Plays the whole alert on yourself: red pulse, sound and voice.")

    local more = content:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    more:SetPoint("TOPLEFT", 0, -222)
    more:SetWidth(288)
    more:SetJustifyH("LEFT")
    more:SetText("More options are in the Advanced tab.")
    return content
end

-- advanced settings: fine tuning
X.buildAdvanced = function()
    local body = newTab("advanced")

    -- three pages under a small tab row keep the window short: Warnings, Danger, Window
    local pages, pageButtons = {}, {}
    local function showPage(n)
        X.advPage = n
        for i, page in ipairs(pages) do
            page:SetShown(i == n)
            setActive(pageButtons[i], i == n)
        end
    end
    local pageNames = { "Warnings", "Danger", "Window" }
    for i, name in ipairs(pageNames) do
        local b = flatButton(body, name, 92, 18)
        b:SetPoint("TOPLEFT", body, "TOPLEFT", (i - 1) * 98, 0)
        b:SetScript("OnClick", function() showPage(i) end)
        pageButtons[i] = b
        local page = CreateFrame("Frame", nil, body)
        page:SetPoint("TOPLEFT", body, "TOPLEFT", 0, -26)
        page:SetPoint("BOTTOMRIGHT", body, "BOTTOMRIGHT", 0, 0)
        page:Hide()
        pages[i] = page
    end
    local content = pages[1]

    local repeatEvery = flatSlider(content, 288, "Repeat warning: %s", 0, 60, 1,
        function() return GTFriendsHealthMonitorCharDB.repeatEvery or 0 end,
        function(value) GTFriendsHealthMonitorCharDB.repeatEvery = value end,
        function(value) return value > 0 and ("every " .. value .. " s") or "off (once)" end)
    repeatEvery:SetPoint("TOPLEFT", 0, 0)
    tip(repeatEvery.slider, "Repeat the warning", "While a player stays at or below the alert level the warning repeats every 1 to 60 seconds. Off = only once.")

    local voice = flatDropdown(content, 288, 20, voiceItems, function(item)
        if item.value ~= nil then
            GTFriendsHealthMonitorCharDB.voiceID = item.value
            GTFriendsHealthMonitorCharDB.voice = true
            refreshOptions()
            announce(UnitName("player"), 20, myZone())
        end
    end, 10)
    voice:SetPoint("TOPLEFT", 0, -42)
    tip(voice, "Voice", "The text to speech voice that reads the alert.")
    refreshers[#refreshers + 1] = function()
        voice.label:SetText(#ttsVoices() == 0 and "Voice: not available" or ("Voice: " .. voiceName()))
    end

    local groupLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    groupLabel:SetPoint("TOPLEFT", 0, -74)
    groupLabel:SetText("When several friends drop at once")

    local groupCheck = flatCheck(content, "Combine into one alert", function() return GTFriendsHealthMonitorCharDB.groupAlerts end, function(value)
        GTFriendsHealthMonitorCharDB.groupAlerts = value
    end)
    groupCheck:SetPoint("TOPLEFT", 0, -94)
    tip(groupCheck, "Combine into one alert", "Players who drop within half a second are announced once: one line, one pulse, one sound, one voice line.", "ANCHOR_RIGHT")

    local namesCheck = flatCheck(content, "Show all names on the red screen", function() return GTFriendsHealthMonitorCharDB.pulseNames end, function(value)
        GTFriendsHealthMonitorCharDB.pulseNames = value
    end)
    namesCheck:SetPoint("TOPLEFT", 0, -116)
    tip(namesCheck, "Names on screen", "The red screen alert lists every player in danger, with health.", "ANCHOR_RIGHT")

    local groupRepeat = flatCheck(content, "Repeat the combined warning once", function() return GTFriendsHealthMonitorCharDB.groupRepeat end, function(value)
        GTFriendsHealthMonitorCharDB.groupRepeat = value
    end)
    groupRepeat:SetPoint("TOPLEFT", 0, -138)
    tip(groupRepeat, "Combined repeat", "Instead of one repeat per player, repeat one warning for everybody still low (uses the repeat interval above).", "ANCHOR_RIGHT")

    local gap = flatSlider(content, 288, "Alert sound at most every: %s", 0, 10, 1,
        function() return GTFriendsHealthMonitorCharDB.soundGap or 0 end,
        function(value) GTFriendsHealthMonitorCharDB.soundGap = value end,
        function(value) return value > 0 and (value .. " s") or "every alert" end)
    gap:SetPoint("TOPLEFT", 0, -164)
    tip(gap.slider, "Sound gap", "Minimum time between two alert sounds. Stops many sounds overlapping. 0 = every alert plays its sound.")

    content = pages[2]
    local predLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    predLabel:SetPoint("TOPLEFT", 0, 0)
    predLabel:SetText("Before a friend dies")

    local predCheck = flatCheck(content, "Warn when a friend is about to die", function() return GTFriendsHealthMonitorCharDB.predict end, function(value)
        GTFriendsHealthMonitorCharDB.predict = value
        for _, w in ipairs(watchers) do
            w.predicted = false
        end
    end)
    predCheck:SetPoint("TOPLEFT", 0, -20)
    tip(predCheck, "Danger prediction", "Warns when a watched player is losing health fast enough to reach 0 within the time below, even while still above the low health alert.", "ANCHOR_RIGHT")

    local predSecs = flatSlider(content, 288, "Warn when death is within: %s", 2, 15, 1,
        function() return GTFriendsHealthMonitorCharDB.predictSecs or 5 end,
        function(value) GTFriendsHealthMonitorCharDB.predictSecs = value end,
        function(value) return value .. " s" end)
    predSecs:SetPoint("TOPLEFT", 0, -44)
    tip(predSecs.slider, "Prediction window", "Time left before 0 health, estimated from the last few seconds of damage.")

    local deathCheck = flatCheck(content, "Chat line on death or back up", function() return GTFriendsHealthMonitorCharDB.deathChat end, function(value)
        GTFriendsHealthMonitorCharDB.deathChat = value
    end)
    deathCheck:SetPoint("TOPLEFT", 0, -86)
    tip(deathCheck, "Death log", "Prints a chat line when a watched player dies or is back up. /gth deaths shows the list.", "ANCHOR_RIGHT")

    local offlineCheck = flatCheck(content, "Warn when a friend in danger goes offline", function() return GTFriendsHealthMonitorCharDB.offlineWarn end, function(value)
        GTFriendsHealthMonitorCharDB.offlineWarn = value
    end)
    offlineCheck:SetPoint("TOPLEFT", 0, -108)
    tip(offlineCheck, "Offline in danger", "One warning when a friend who was in danger goes offline or stops answering.", "ANCHOR_RIGHT")

    local feignCheck = flatCheck(content, "Alarm when a friend feigns death at low health", function() return GTFriendsHealthMonitorCharDB.feignAlarm end, function(value)
        GTFriendsHealthMonitorCharDB.feignAlarm = value
    end)
    feignCheck:SetPoint("TOPLEFT", 0, -130)
    tip(feignCheck, "Feign Death alarm", "A hunter who feigns death never triggers the normal low health alert. With this on, you get an alarm when a friend feigns death at or below the health set below. /gth feign.", "ANCHOR_RIGHT")

    local feignAt = flatSlider(content, 288, "Feign Death alarm at or below: %s", 20, 100, 5,
        function() return GTFriendsHealthMonitorCharDB.feignAlarmAt or 70 end,
        function(value) GTFriendsHealthMonitorCharDB.feignAlarmAt = value end,
        function(value) return value .. "%" end)
    feignAt:SetPoint("TOPLEFT", 0, -152)
    tip(feignAt.slider, "Feign Death level", "Feign Death above this health: no alarm. At or below it: alarm. 100% = always alarm.")

    content = pages[3]
    local windowLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    windowLabel:SetPoint("TOPLEFT", 0, 0)
    windowLabel:SetText("Main window")

    local scale = flatSlider(content, 288, "Window size: %s", 60, 150, 5,
        function() return math.floor((GTFriendsHealthMonitorCharDB.scale or 1) * 100 + 0.5) end,
        function(value)
            GTFriendsHealthMonitorCharDB.scale = value / 100
            if statusFrame then
                local old = statusFrame:GetScale()
                local point, _, relativePoint, x, y = statusFrame:GetPoint()
                statusFrame:SetScale(value / 100)
                if point and old and old > 0 then
                    -- the offset is in scaled units: rescale it so the window stays where it is
                    x, y = x * old / (value / 100), y * old / (value / 100)
                    statusFrame:ClearAllPoints()
                    statusFrame:SetPoint(point, UIParent, relativePoint, x, y)
                    GTFriendsHealthMonitorCharDB.pos = { point, relativePoint, x, y }
                end
            end
        end,
        function(value) return value .. "%" end)
    scale:SetPoint("TOPLEFT", 0, -20)
    tip(scale.slider, "Window size", "Makes the main window bigger or smaller. 100% = normal.")

    local lockCheck = flatCheck(content, "Lock the window position", function() return GTFriendsHealthMonitorCharDB.locked end, function(value)
        GTFriendsHealthMonitorCharDB.locked = value
    end)
    lockCheck:SetPoint("TOPLEFT", 0, -58)
    tip(lockCheck, "Lock position", "The main window cannot be dragged by accident. Untick to move it again.", "ANCHOR_RIGHT")

    local resetPos = flatButton(content, "Reset window position", 288, 22)
    resetPos:SetPoint("TOPLEFT", 0, -84)
    resetPos:SetScript("OnClick", function()
        handleCommand("reset", "")
    end)
    tip(resetPos, "Reset position", "Moves the main window back to the middle of the screen.")

    local posLabel = content:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    posLabel:SetPoint("TOPLEFT", 0, -120)
    posLabel:SetText("Map position sharing")
    local posRate = flatSlider(content, 288, "Position update (map open): %s", 3, 10, 1,
        function() return GTFriendsHealthMonitorCharDB.posInterval or 5 end,
        function(value) GTFriendsHealthMonitorCharDB.posInterval = value end,
        function(value) return "every " .. value .. " s" end)
    posRate:SetPoint("TOPLEFT", 0, -138)
    tip(posRate.slider, "Position update", "How often your position is sent to a watcher who has the world map open. Without an open map it is sent every 10 s. Only used when Share my map position is on. /gth posrate <3-10>.")
    showPage(X.advPage or 1)
    return body
end

-- help tab: who made it, and how to use it step by step
X.buildHelp = function()
    local content = newTab("help")
    local texts, last = {}, nil

    -- the text sits in a scroll frame (mouse wheel and a thin flat scroll bar), so the window can stay short
    local HELP_W, BAR_W = 270, 6
    local scroll = CreateFrame("ScrollFrame", nil, content)
    scroll:SetPoint("TOPLEFT", content, "TOPLEFT", 0, 0)
    scroll:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -(BAR_W + 6), 0)
    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(HELP_W, 10)
    scroll:SetScrollChild(child)

    local bar = CreateFrame("Slider", nil, content)
    bar:SetOrientation("VERTICAL")
    bar:SetPoint("TOPRIGHT", content, "TOPRIGHT", 0, 0)
    bar:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", 0, 0)
    bar:SetWidth(BAR_W)
    bar:SetMinMaxValues(0, 0)
    bar:SetValueStep(1)
    bar:SetValue(0)
    local track = bar:CreateTexture(nil, "BACKGROUND")
    track:SetAllPoints()
    track:SetTexture(FLAT)
    track:SetVertexColor(0.2, 0.2, 0.2, 1)
    bar:SetThumbTexture(FLAT)
    local thumb = bar:GetThumbTexture()
    thumb:SetSize(BAR_W, 30)
    thumb:SetVertexColor(0.70, 0.70, 0.70, 1)
    bar:SetScript("OnValueChanged", function(_, value)
        scroll:SetVerticalScroll(value)
    end)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        bar:SetValue(bar:GetValue() - delta * 36)
    end)

    local function add(font, text, gap)
        local fs = child:CreateFontString(nil, "OVERLAY", font)
        if last then
            fs:SetPoint("TOPLEFT", last, "BOTTOMLEFT", 0, -(gap or 6))
        else
            fs:SetPoint("TOPLEFT", child, "TOPLEFT", 0, 0)
        end
        fs:SetWidth(HELP_W)
        fs:SetJustifyH("LEFT")
        fs:SetText(text)
        texts[#texts + 1] = { fs = fs, gap = last and (gap or 6) or 0 }
        last = fs
        return fs
    end

    local getMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    local version = getMeta and getMeta("GTFriendsHealthMonitor", "Version") or ""
    add("GameFontNormal", "GTFriendsHealthMonitor " .. version)
    add("GameFontHighlightSmall", "Author: miRidinsa\nWebsite: https://github.com/ridinsa/\nLicense: GNU GPL v3 or later (see the LICENSE file in the addon folder).", 4)
    add("GameFontNormalSmall", "How to use it, step by step", 12)

    local steps = {
        "|cffffd1001. Install|r  You and your friends need GTFriendsHealthMonitor. Type /gth to open the window. The wrench button opens these settings.",
        "|cffffd1002. Friends|r  In the Players tab keep Auto allow friends and Auto watch friends ticked. Friends who run the add-on get a health bar by themselves. You do not need to be in a party.",
        "|cffffd1003. Other players|r  Type the name in the Players tab. Press Allow so they can see you, and Watch to see them. They must allow you too.",
        "|cffffd1004. Alerts|r  In the Alerts tab choose the low health alert, a sound, voice and screen alert. Press Test alert to hear it. More options are in the Advanced tab.",
        "|cffffd1005. Close the window|r  The X only hides it. Alerts keep working. Open it again with /gth.",
        "|cffffd1006. Optional location|r  /gth sharepos on shares your map and coordinates with players you allow who are watching you. Turn it off with /gth sharepos off. Hover a friend's bar to see their shared position, or right click the bar and choose Show on map. Online pins are purple; offline friends with a saved position appear dimmed at their last shared location.",
        "|cffffd1007. Loot messages|r  In Players, turn on Share my loot messages to send your item loot lines to players you allow who are watching you. It is off by default. Use /gth loot on/off; /gth loot test previews a simulated message.",
        "|cffffd1008. Bars|r  Click a bar to target the friend, shift click to whisper, right click for that friend's own alert level, sound or mute.",
        "|cffffd1009. Combat and Feign Death|r  A friend in combat shows crossed swords on the bar. This client shares combat state but cannot collect hostile NPC names because WoW blocks combat-log access from addons; names sent by compatible clients can still appear when you hover a bar. A hunter who feigns death never sets off the low health alert. In the Advanced tab you can still get an alarm when a friend feigns death at or below a chosen health (default 70%). Above it nothing happens. /gth feign on/off/20-100.",
        "|cffffd10010. Quiet time|r  /gth dnd silences all alerts, /gth dnd 30 for 30 minutes, /gth dnd off to end it.",
        "|cffffd10011. Try it alone|r  /gth sim starts a 60 second test with three fake friends: low health, Feign Death, combat and simulated hostile NPC names on hover, a death and map pins. /gth sim off stops it.",
        "|cffffd10012. Problems|r  /gth status shows who has the add-on. Your friend must be online, on the same realm and faction, and have allowed you. A friend who died shows 0 health until he is alive again.",
    }
    for _, text in ipairs(steps) do
        add("GameFontHighlightSmall", text, 8)
    end

    -- the window keeps a fixed short height; the text height only sets the scroll range
    X.helpFit = function()
        local total = 0
        for _, entry in ipairs(texts) do
            total = total + entry.gap + math.ceil(entry.fs:GetStringHeight() or 0)
        end
        child:SetHeight(math.max(total, 1))
        local view = X.TAB_HEIGHT.help - 29 - 26 - 6            -- visible height of the text area
        local range = math.max(0, total - view)
        bar:SetMinMaxValues(0, range)
        bar:SetShown(range > 0)
        thumb:SetHeight(math.max(16, view * view / math.max(total, view)))
        if bar:GetValue() > range then
            bar:SetValue(range)
        end
    end
    X.helpFit()
    return content
end

-- a panel opens to the right of the window, or to the left when the window is at the right edge of the screen
local function placePanel(panel)
    panel:ClearAllPoints()
    local right = statusFrame:GetRight()
    local width = UIParent:GetWidth()
    local top, height = statusFrame:GetTop(), panel:GetHeight()
    local bottomAligned = top and height and top - height < 0      -- too tall for the space below the top edge
    local left = right and width and right + PANEL_W + 2 > width
    if bottomAligned then
        if left then
            panel:SetPoint("BOTTOMRIGHT", statusFrame, "BOTTOMLEFT", -2, 0)
        else
            panel:SetPoint("BOTTOMLEFT", statusFrame, "BOTTOMRIGHT", 2, 0)
        end
    elseif left then
        panel:SetPoint("TOPRIGHT", statusFrame, "TOPLEFT", -2, 0)
    else
        panel:SetPoint("TOPLEFT", statusFrame, "TOPRIGHT", 2, 0)
    end
end

local function showTab(key)
    currentTab = key
    for k, body in pairs(tabBodies) do
        body:SetShown(k == key)
    end
    for k, b in pairs(tabButtons) do
        setActive(b, k == key)
    end
    if key == "help" and X.helpFit then
        X.helpFit()
    end
    if settingsPanel and X.TAB_HEIGHT[key] then
        settingsPanel:SetHeight(X.TAB_HEIGHT[key])
    end
    refreshOptions()
end

local function ensureSettings()
    if settingsPanel then
        return settingsPanel
    end
    settingsPanel = newPanel("settings", "Settings", 292)
    table.insert(UISpecialFrames, settingsPanel:GetName())     -- Escape closes it
    settingsPanel:HookScript("OnHide", function()
        if settingsButton then
            setActive(settingsButton, false)
        end
    end)
    -- the settings window is its own window: it can be dragged by its title bar, and once moved it stays put
    settingsPanel:SetParent(UIParent)
    settingsPanel:SetMovable(true)
    settingsPanel:SetClampedToScreen(true)
    settingsPanel.header:EnableMouse(true)
    settingsPanel.header:RegisterForDrag("LeftButton")
    settingsPanel.header:SetScript("OnDragStart", function()
        settingsMoving = true
        settingsPanel:StartMoving()
    end)
    settingsPanel.header:SetScript("OnDragStop", function()
        settingsMoving = false
        settingsPanel:StopMovingOrSizing()
        local left, top = settingsPanel:GetLeft(), settingsPanel:GetTop()
        if left and top then
            settingsPanel:ClearAllPoints()
            settingsPanel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", left, top)
            GTFriendsHealthMonitorCharDB.settingsPos = { left, top }
        end
    end)
    local names = { { "players", "Players" }, { "alerts", "Alerts" }, { "advanced", "Advanced" }, { "help", "Help" } }
    local tabWidth = (PANEL_W - PAD * 2 - 12) / 4
    for i, entry in ipairs(names) do
        local b = flatButton(settingsPanel.content, entry[2], tabWidth, 20)
        b:SetPoint("TOPLEFT", settingsPanel.content, "TOPLEFT", (i - 1) * (tabWidth + 4), 0)
        b:SetScript("OnClick", function()
            showTab(entry[1])
        end)
        tabButtons[entry[1]] = b
    end
    buildPlayers()
    buildAlerts()
    X.buildAdvanced()
    X.buildHelp()
    return settingsPanel
end

-- the header button opens the settings (toggle); tab is "players", "alerts" (simple), "advanced" or "help"
local function showSettings(tab, forceOpen)
    if not statusFrame then
        createStatusFrame()
    end
    local panel = ensureSettings()
    local wasOpen = panel:IsShown()
    local sameTab = tab == nil or tab == currentTab
    hidePanels()
    if wasOpen and not forceOpen and sameTab then
        return
    end
    showTab(tab or currentTab or "players")                 -- first: the height depends on the tab, and so does the place
    local pos = GTFriendsHealthMonitorCharDB.settingsPos
    local function finitePosition(v)
        return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
    end
    if type(pos) == "table" and finitePosition(pos[1]) and finitePosition(pos[2]) then
        panel:ClearAllPoints()                              -- the place the user moved it to
        panel:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", pos[1], pos[2])
    else
        placePanel(panel)                                   -- beside the main window
    end
    panel:Show()
    setActive(settingsButton, true)
end

refreshOptions = function()
    for _, refresh in ipairs(refreshers) do
        refresh()
    end
end

---------------------------------------------------------------- window: main frame

createStatusFrame = function()
    statusFrame = newBackdrop("Frame", "GTFriendsHealthMonitorStatusFrame", UIParent, 300, 80, "bg")
    statusFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 180)
    statusFrame:SetFrameStrata("MEDIUM")
    statusFrame:SetMovable(true)
    statusFrame:SetClampedToScreen(true)
    statusFrame:SetScale(GTFriendsHealthMonitorCharDB.scale or 1)
    statusFrame:EnableMouse(true)
    statusFrame:RegisterForDrag("LeftButton")
    local function startMove()
        if not settingsMoving and not GTFriendsHealthMonitorCharDB.locked then   -- locked while the settings window moves, or by the option
            statusFrame:StartMoving()
        end
    end
    local function stopMove()
        statusFrame:StopMovingOrSizing()
        local point, _, relativePoint, x, y = statusFrame:GetPoint()
        GTFriendsHealthMonitorCharDB.pos = { point, relativePoint, x, y }
    end
    statusFrame:SetScript("OnDragStart", startMove)
    statusFrame:SetScript("OnDragStop", stopMove)

    local pos = GTFriendsHealthMonitorCharDB.pos
    local validPoint = { TOPLEFT=true, TOPRIGHT=true, BOTTOMLEFT=true, BOTTOMRIGHT=true,
        TOP=true, BOTTOM=true, LEFT=true, RIGHT=true, CENTER=true }
    local function finitePosition(v)
        return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge
    end
    if type(pos) == "table" and type(pos[1]) == "string" and validPoint[pos[1]]
        and type(pos[2]) == "string" and validPoint[pos[2]]
        and finitePosition(pos[3]) and finitePosition(pos[4]) then
        statusFrame:ClearAllPoints()
        statusFrame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    end

    -- the X only hides the window; watching and the alerts go on. "Stop" (Players) ends the watching.
    local header = flatHeader(statusFrame, "GTFriendsHealthMonitor", function()
        GTFriendsHealthMonitorCharDB.shown = false
        statusFrame:Hide()
    end)
    local normalTitle = "GTFriendsHealthMonitor"
    local shownDnd
    X.updateDndTitle = function()
        local on = X.dndActive()
        if on ~= shownDnd then
            shownDnd = on
            header.title:SetText(on and "|cffff9900Do not disturb|r" or normalTitle)
            if refreshOptions then
                refreshOptions()
            end
        end
    end
    X.updateDndTitle()
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", startMove)
    header:SetScript("OnDragStop", stopMove)
    tip(header.close, "Hide", "Hides the window. Watching and the alerts keep running. /gth opens it again.")

    statusText = statusFrame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    statusText:SetPoint("TOPLEFT", statusFrame, "TOPLEFT", PAD + 2, -(ROWS_TOP + 3))
    statusText:SetPoint("TOPRIGHT", statusFrame, "TOPRIGHT", -(PAD + 2), -(ROWS_TOP + 3))
    statusText:SetJustifyH("LEFT")
    statusText:SetWordWrap(false)                     -- one line, clipped inside the frame border
    statusText:SetText("Waiting for friends...")

    -- settings: one wrench button in the header, before the X
    settingsButton = flatButton(header, "", 18, 18)
    settingsButton:SetPoint("RIGHT", header.close, "LEFT", -2, 0)
    settingsButton.label:SetText("")
    local icon = settingsButton:CreateTexture(nil, "OVERLAY")
    icon:SetPoint("TOPLEFT", 2, -2)
    icon:SetPoint("BOTTOMRIGHT", -2, 2)
    icon:SetTexture("Interface\\Icons\\Trade_Engineering")
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    settingsButton:SetScript("OnClick", function()
        showSettings(nil)
    end)
    tip(settingsButton, "Settings", "Players and alerts options.")

    statusFrame:SetScript("OnHide", hidePanels)
    layoutRows()
    if GTFriendsHealthMonitorCharDB.shown == false then                  -- closed with the X last time: stay hidden until asked
        statusFrame:Hide()
    end
end

---------------------------------------------------------------- right-click menu on a bar

local playerMenu

local function getPlayerMenu()
    if not playerMenu then
        playerMenu = newBackdrop("Frame", "GTFriendsHealthMonitorPlayerMenu", UIParent, 150, 10, "bg")
        playerMenu:SetFrameStrata("DIALOG")
        playerMenu:SetFrameLevel(60)
        playerMenu:SetClampedToScreen(true)
        playerMenu.buttons = {}
        playerMenu:SetScript("OnHide", function()
            if openList == playerMenu then
                openList = nil
            end
            getCatcher():Hide()
        end)
        playerMenu:Hide()
    end
    return playerMenu
end

local function whisperPlayer(name)
    pcall(ChatFrame_SendTell, name)
end

local function invitePlayer(name)
    X.enterSlashCommand("/invite " .. name)
end

X.ALERT_PRESETS = { false, 10, 15, 25, 40, 50 }     -- false = the general threshold

function X.nextPreset(current)
    for i, value in ipairs(X.ALERT_PRESETS) do
        if (value or nil) == current then
            return X.ALERT_PRESETS[i % #X.ALERT_PRESETS + 1] or nil
        end
    end
    return X.ALERT_PRESETS[2]
end

function X.nextSound(current)
    if current == nil then
        return SOUND_CHOICES[1]
    end
    for i, value in ipairs(SOUND_CHOICES) do
        if value == current then
            return SOUND_CHOICES[i + 1]          -- past the last one: back to the general sound (nil)
        end
    end
end

openPlayerMenu = function(w, anchor, keepPosition)
    local m = getPlayerMenu()
    local name = w.name
    local pref = X.playerPref(w) or {}
    local items = {
        { "Whisper", function() whisperPlayer(name) end },
        { "Show on map", function() X.showOnMap(w) end },
        { "Follow", function() X.enterSlashCommand("/follow " .. name) end },
        { "Invite to group", function() invitePlayer(name) end },
        { "Alert at: " .. (pref.alert and (pref.alert .. "%") or ("general (" .. (GTFriendsHealthMonitorCharDB.alert or 0) .. "%)")),
            function()
                X.setPlayerPref(w, "alert", X.nextPreset(pref.alert))
                renderEntry(w)
                openPlayerMenu(w, anchor, true)
            end, true },
        { "Sound: " .. (pref.sound and soundName(pref.sound) or "general"),
            function()
                local choice = X.nextSound(pref.sound)
                X.setPlayerPref(w, "sound", choice)
                if choice then
                    playAlertSound(choice)
                end
                openPlayerMenu(w, anchor, true)
            end, true },
        { "Mute alerts: " .. (pref.mute and "ON" or "off"),
            function()
                X.setPlayerPref(w, "mute", (not pref.mute) or nil)
                openPlayerMenu(w, anchor, true)
            end, true },
        { "Allow", function() handleCommand("allow", name) end },
        { "Revoke", function() handleCommand("revoke", name) end },
        { "Stop watching", function() handleCommand("stop", name) end },
        { "Options", function()
            showSettings("players", true)
            if playerInput then
                playerInput:SetText(name)
            end
        end },
    }
    if X.hasTomTom() then                                   -- right after "Show on map"
        local pinned = X.tomtomPinned(w)
        table.insert(items, 3, { pinned and "Clear TomTom waypoint" or "Add TomTom waypoint", function()
            if X.tomtomPinned(w) then
                X.tomtomClear(w)
            else
                X.tomtomAdd(w)
            end
        end })
    end
    for i, item in ipairs(items) do
        local b = m.buttons[i]
        if not b then
            b = flatButton(m, "", 146, 20)
            b.label:ClearAllPoints()
            b.label:SetPoint("LEFT", 8, 0)
            b.label:SetJustifyH("LEFT")
            m.buttons[i] = b
        end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", m, "TOPLEFT", 2, -2 - (i - 1) * 21)
        b.label:SetText(item[1])
        b:SetScript("OnClick", function()
            if not item[3] then                   -- the settings rows keep the menu open and refresh it
                m:Hide()
            end
            item[2]()
        end)
        b:Show()
    end
    for i = #items + 1, #m.buttons do
        m.buttons[i]:Hide()
    end
    m:SetSize(150, #items * 21 + 4)
    if keepPosition and m:IsShown() then
        openList = m
        getCatcher():Show()
        return
    end
    m:ClearAllPoints()
    local x, y = GetCursorPosition and GetCursorPosition()
    local scale = UIParent:GetEffectiveScale()
    if x and y and scale and scale > 0 then
        m:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
    elseif anchor then
        m:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    else
        m:SetPoint("CENTER", UIParent, "CENTER")
    end
    m:Show()
    openList = m
    getCatcher():Show()                     -- a click anywhere else closes the menu
end

---------------------------------------------------------------- sharing my health (target side)

-- Feign Death on myself: the API call, plus a look for the buff itself (5384) in case the call is missing or late
X.FEIGN_SPELL = 5384
function X.scanFeigning()
    if UnitIsFeignDeath and UnitIsFeignDeath("player") then
        return true
    end
    if UnitBuff then
        local feignName = X.feignName
        if not feignName and GetSpellInfo then
            feignName = GetSpellInfo(X.FEIGN_SPELL)
            X.feignName = feignName
        end
        for i = 1, 40 do
            local name, _, _, _, _, _, _, _, _, spellId = UnitBuff("player", i)
            if not name then
                break
            end
            if spellId == X.FEIGN_SPELL or (feignName and name == feignName) then
                return true
            end
        end
    end
    return false
end

-- The buff scan is the costly part, so the answer is kept: it is read again only after one of my auras changed
-- (UNIT_AURA sets feignDirty) or after 5 s as a safety net.
X.feignDirty, X.feignValue, X.feignAt = true, false, -math.huge
function X.playerFeigning()
    local now = GetTime()
    if not X.feignDirty and now - X.feignAt < 5 then
        return X.feignValue
    end
    X.feignDirty, X.feignAt = false, now
    X.feignValue = X.scanFeigning()
    return X.feignValue
end

-- my health for watchers: a dead or released player counts as 0 (a ghost reports 1 health, which would look "back up")
function X.myHealth(feigning)
    local cur, max = UnitHealth("player"), UnitHealthMax("player")
    if max > 0 and cur > max then
        cur = max                                          -- the watcher drops a message with more health than maximum
    end
    if UnitIsDeadOrGhost and UnitIsDeadOrGhost("player")
        and not (feigning == true or (feigning == nil and X.playerFeigning())) then
        cur = 0
    end
    return cur, max
end

-- Sends my health to one watcher when it changed enough, when the heartbeat is due, or when forced.
-- cur / max / zone come from pushAll (read once per round); a single call reads them itself.
local function pushTo(sub, now, force, cur, max, zone, feigning, combatState)
    if not cur or not max then
        cur, max = X.myHealth(feigning)
    end
    zone = zone or myZone()
    if feigning == nil then
        feigning = X.playerFeigning()
    end
    local feignValue = feigning and 1 or 0
    -- 0/0 = no valid health yet: no health message (the next tick tries again), but position and combat still go
    local due = max > 0 and (force or sub.cur == nil
        or zone ~= sub.zone
        or max ~= sub.max
        or math.abs(cur - sub.cur) >= max * CHANGE
        or (cur == 0) ~= (sub.cur == 0)
        or (cur == max) ~= (sub.cur == sub.max)
        or feignValue ~= sub.feigning
        or now - sub.sentAt >= HEARTBEAT)
    if due and (force or now - sub.sentAt >= MIN_GAP) then
        sub.cur, sub.max, sub.sentAt, sub.zone, sub.feigning = cur, max, now, zone, feignValue
        sendMessage(sub.name, string.format("H:%d:%d:%d:%s", cur, max, feignValue, zone))
    end
    if force then
        X.sendPosition(sub, now, true)           -- a new watcher gets my position at once
    end
    X.sendCombat(sub, now, force, combatState)
end

function X.auraFlush()
    X.auraPending = false
    X.onMyAura()
end

-- Feign Death started or ended: tell every watcher at once instead of at the next tick
X.lastFeign = false
function X.onMyAura()
    X.feignDirty = true
    local feigning = X.playerFeigning()
    if feigning == X.lastFeign then
        return
    end
    X.lastFeign = feigning
    if next(subs) == nil then
        return
    end
    local now = GetTime()
    local cur, max = X.myHealth(feigning)
    local zone = myZone()
    local combatState = (UnitAffectingCombat and UnitAffectingCombat("player")) and true or false
    for _, sub in pairs(subs) do
        if now <= sub.expires then
            pushTo(sub, now, true, cur, max, zone, feigning, combatState)
        end
    end
end

local function pushAll(now)
    if next(subs) == nil then
        return
    end
    local feigning = X.playerFeigning()
    local cur, max = X.myHealth(feigning)
    local zone = myZone()
    local combatState = (UnitAffectingCombat and UnitAffectingCombat("player")) and true or false
    for key, sub in pairs(subs) do
        if now > sub.expires then
            subs[key] = nil
        else
            pushTo(sub, now, false, cur, max, zone, feigning, combatState)
        end
    end
end

X.readPlayerPosition = function(now)
    if not C_Map or not C_Map.GetBestMapForUnit or not C_Map.GetPlayerMapPosition then
        return
    end
    if X.positionCacheAt and now - X.positionCacheAt < X.POSITION_CACHE_SECONDS then
        local cached = X.positionCache
        if cached then
            return cached.mapID, cached.x, cached.y
        end
        return
    end
    X.positionCacheAt = now
    local mapID = C_Map.GetBestMapForUnit("player")
    if type(mapID) ~= "number" or mapID < 1 or mapID > 100000 then
        X.positionCache = false
        return
    end
    local position = C_Map.GetPlayerMapPosition(mapID, "player")
    if not position then
        X.positionCache = false
        return
    end
    local x, y
    if position.GetXY then
        x, y = position:GetXY()
    else
        x, y = position.x, position.y
    end
    if type(x) == "number" and type(y) == "number" and x == x and y == y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
        X.positionCache = { mapID = math.floor(mapID), x = x, y = y }
        return math.floor(mapID), x, y
    end
    X.positionCache = false
end

-- seconds between two position messages to this watcher: the chosen short interval while he has the world map open
-- (he says so with "M:1", renewed every 10 s), else the slow heartbeat
function X.positionGap(sub, now)
    if sub.mapUntil and now < sub.mapUntil then
        return GTFriendsHealthMonitorCharDB.posInterval or 5
    end
    return HEARTBEAT
end

X.sendPosition = function(sub, now, force)
    if not GTFriendsHealthMonitorCharDB.sharePosition
        or (not force and now - (sub.positionSentAt or 0) < X.positionGap(sub, now)) then
        return
    end
    sub.positionSentAt = now
    local mapID, x, y = X.readPlayerPosition(now)
    if mapID then
        sendMessage(sub.name, string.format("L:%d:%.4f:%.4f", mapID, x, y))
    else
        sendMessage(sub.name, "L:0")
    end
end

-- my combat state to one watcher: when it changes, and again every heartbeat (so the other side knows it is fresh)
X.sendCombat = function(sub, now, force, state)
    if GTFriendsHealthMonitorCharDB.shareCombat == false then
        return
    end
    local inCombat = state
    if inCombat == nil then
        inCombat = (UnitAffectingCombat and UnitAffectingCombat("player")) and true or false
    end
    -- out of combat nothing is repeated (the other side keeps "out of combat" until told otherwise);
    -- in combat the heartbeat keeps the crossed swords fresh
    if not force and sub.combat == inCombat and (not inCombat or now - (sub.combatSentAt or 0) < HEARTBEAT) then
        return
    end
    sub.combat, sub.combatSentAt = inCombat, now
    sendMessage(sub.name, inCombat and "C:1" or "C:0")
    X.sendCombatMobs(sub, now, force)
end

X.combatMobs, X.combatMobSignature = {}, ""

function X.combatMobSnapshot()
    local names = {}
    for _, name in pairs(X.combatMobs) do
        names[#names + 1] = name
    end
    table.sort(names, function(first, second)
        local a, b = lower(first), lower(second)
        return a == b and first < second or a < b
    end)

    local signature = table.concat(names, "\1")
    local message, included = "E:", 0
    for _, name in ipairs(names) do
        local separator = included > 0 and ", " or ""
        if #message + #separator + #name > 220 then
            local suffix = included > 0 and ", ..." or "..."
            if #message + #suffix <= 220 then
                message = message .. suffix
            end
            break
        end
        message = message .. separator .. name
        included = included + 1
    end
    return message, signature
end

function X.sendCombatMobs(sub, now, force)
    if GTFriendsHealthMonitorCharDB.shareCombat == false then
        return
    end
    local message, signature = X.combatMobSnapshot()
    if force or signature ~= sub.mobSignature or sub.mobSentAt == nil or now - sub.mobSentAt >= HEARTBEAT then
        sub.mobSignature, sub.mobSentAt = signature, now
        sendMessage(sub.name, message)
    end
end

function X.refreshCombatMobs()
    local _, signature = X.combatMobSnapshot()
    if signature == X.combatMobSignature then
        return
    end
    X.combatMobSignature = signature
    local now = GetTime()
    for _, sub in pairs(subs) do
        if now <= sub.expires then
            X.sendCombatMobs(sub, now, true)
        end
    end
end

-- entering / leaving combat: tell every watcher at once
function X.onMyCombat(inCombat)
    if not inCombat then
        wipe(X.combatMobs)
        X.combatMobSignature = ""
    end
    if next(subs) == nil then
        return
    end
    local now = GetTime()
    for _, sub in pairs(subs) do
        if now <= sub.expires then
            X.sendCombat(sub, now, true, inCombat)
        end
    end
end

---------------------------------------------------------------- friends on the world map (watcher side)
X.mapPins = {}                   -- canonical name -> pin frame
X.mapPinPool = {}
X.usedPins = {}                  -- reused by updateMapPins
X.offlinePinWatchers = {}        -- reusable entries backed by saved opt-in positions

-- a friend's shared position, only while it is fresh
function X.freshPosition(w)
    local position = w.position
    if position and GetTime() - position.seen <= X.POSITION_STALE then
        return position
    end
end

X.saveLastPosition = function(w)
    if w.sim then
        return
    end
    local positions = GTFriendsHealthMonitorCharDB.lastPositions
    if type(positions) ~= "table" then
        positions = {}
        GTFriendsHealthMonitorCharDB.lastPositions = positions
    end
    positions[w.key] = {
        mapID = w.position.mapID,
        x = w.position.x,
        y = w.position.y,
        savedAt = time(),
    }
end

X.clearLastPosition = function(key)
    local positions = GTFriendsHealthMonitorCharDB and GTFriendsHealthMonitorCharDB.lastPositions
    if type(positions) == "table" then
        positions[key] = nil
    end
    local offline = X.offlinePinWatchers[key]
    if offline then
        offline.position = nil
    end
end

X.positionAgeText = function(position, offline)
    local age = offline and (time() - position.savedAt) or (GetTime() - position.seen)
    age = math.max(0, age)
    if age < 60 then
        return string.format("%.0f s ago", age)
    elseif age < 3600 then
        return string.format("%.0f min ago", age / 60)
    elseif age < 86400 then
        return string.format("%.1f h ago", age / 3600)
    end
    return string.format("%.1f d ago", age / 86400)
end

X.PIN_PULSE_SECONDS = 1.2         -- one pulse of a friend's map pin: it grows and fades, then starts again

function X.getMapPin(w)
    local pin = X.mapPins[w.key]
    if pin then
        return pin
    end
    local pool = X.mapPinPool
    pin = pool[#pool]
    if pin then
        pool[#pool] = nil
        X.mapPins[w.key] = pin
        return pin
    end
    -- a child of the map window itself, not of the picture: it is then drawn above every map layer and overlay
    pin = CreateFrame("Frame", nil, WorldMapFrame)
    pin:SetSize(11, 11)
    pin:SetFrameStrata("DIALOG")
    pin:SetFrameLevel(100)
    pin:SetAlpha(1)
    pin.icon = pin:CreateTexture(nil, "OVERLAY")
    pin.icon:SetAllPoints()
    pin.icon:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_3")   -- purple diamond
    pin.pulse = pin:CreateTexture(nil, "BACKGROUND")       -- the pulse behind the triangle
    pin.pulse:SetPoint("CENTER")
    pin.pulse:SetColorTexture(0.75, 0.35, 1, 1)
    pin.pulseClock = 0
    pin:SetScript("OnUpdate", function(self, elapsed)      -- only runs while the pin is shown
        if self.offline then return end
        local t = (self.pulseClock + elapsed) % X.PIN_PULSE_SECONDS
        self.pulseClock = t
        local f = t / X.PIN_PULSE_SECONDS
        local size = 11 * (1 + f * 1.5)
        self.pulse:SetSize(size, size)
        self.pulse:SetAlpha(0.6 * (1 - f))
    end)
    pin.label = pin:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    pin.label:SetPoint("TOP", pin, "BOTTOM", 0, -1)
    pin:EnableMouse(true)
    pin:SetScript("OnEnter", function(self)
        -- a list: one label on the left, its value on the right
        local w = self.watcher
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.displayName or "", 1, 0.7, 0.3)
        if w and w.cur and w.max and w.max > 0 then
            GameTooltip:AddDoubleLine("Health", string.format("%d / %d (%d%%)", w.cur, w.max, math.floor((w.cur / w.max) * 100 + 0.5)), 0.7, 0.7, 0.7, 1, 1, 1)
        elseif self.percent then
            GameTooltip:AddDoubleLine("Health", self.percent .. "%", 0.7, 0.7, 0.7, 1, 1, 1)
        end
        if w and w.offline then
            GameTooltip:AddDoubleLine("Status", "Offline", 0.7, 0.7, 0.7, 0.75, 0.75, 0.75)
        end
        if w and w.zone and w.zone ~= "" then
            GameTooltip:AddDoubleLine("Zone", w.zone, 0.7, 0.7, 0.7, 1, 1, 1)
        end
        if w and not w.offline then
            GameTooltip:AddDoubleLine("Combat", w.combat and "In combat" or "Out of combat", 0.7, 0.7, 0.7, 1, 1, 1)
        end
        if w and w.position then
            GameTooltip:AddDoubleLine(w.offline and "Last known position" or "Position",
                string.format("%.1f%%, %.1f%%", w.position.x * 100, w.position.y * 100), 0.7, 0.7, 0.7, 1, 1, 1)
            GameTooltip:AddDoubleLine(w.offline and "Last shared" or "Updated",
                X.positionAgeText(w.position, w.offline), 0.7, 0.7, 0.7, 1, 1, 1)
        end
        GameTooltip:Show()
    end)
    pin:SetScript("OnLeave", function() GameTooltip:Hide() end)
    X.mapPins[w.key] = pin
    return pin
end

function X.releaseMapPin(key)
    local pin = X.mapPins[key]
    if pin then
        pin:Hide()
        pin:ClearAllPoints()
        pin.displayName, pin.percent = nil, nil
        pin.watcher, pin.offline = nil, nil
        pin.px, pin.py, pin.pcanvas, pin.labelFor = nil, nil, nil, nil
        pin.label:SetText("")
        X.mapPins[key] = nil
        local pool = X.mapPinPool
        pool[#pool + 1] = pin
    end
end

-- draws fresh shared positions and saved last-known positions for offline friends on the world map
-- the frame that holds the map picture, and the map id it shows (new style map first, old style map as a fallback)
function X.mapCanvas()
    local map = WorldMapFrame
    if not map then
        return
    end
    local canvas = map.GetCanvas and map:GetCanvas()
    return canvas or WorldMapDetailFrame or WorldMapButton
end

function X.shownMapID()
    local map = WorldMapFrame
    if not map then
        return
    end
    local id = map.GetMapID and map:GetMapID() or map.mapID
    return type(id) == "number" and id or nil
end

X.placeMapPin = function(w, position, mapID, canvas, width, height, ratio, container, used)
    if not (position and position.mapID == mapID and width and width > 0) then
        return
    end
    local map = WorldMapFrame
    local pin = X.getMapPin(w)
    pin.watcher = w
    pin.offline = w.offline == true
    pin:SetAlpha(pin.offline and 0.65 or 1)
    if pin.offline then
        pin.icon:SetVertexColor(0.65, 0.65, 0.65)
        pin.pulse:Hide()
    else
        pin.icon:SetVertexColor(1, 1, 1)
        pin.pulse:Show()
    end
    local px, py = position.x * width * ratio, -position.y * height * ratio
    if pin.px ~= px or pin.py ~= py or pin.pcanvas ~= canvas then
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", canvas, "TOPLEFT", px, py)
        pin.px, pin.py, pin.pcanvas = px, py, canvas
    end
    local displayName = X.displayName(w.name)
    pin.displayName = displayName
    pin.percent = (w.max and w.max > 0 and w.cur) and math.floor((w.cur / w.max) * 100 + 0.5) or nil
    if pin.labelFor ~= displayName then
        pin.labelFor = displayName
        pin.label:SetText(displayName:gsub("%-.*$", ""))
    end
    -- zoomed in and panned away: a pin outside the visible part of the picture is not drawn
    local outside = false
    local cx, cy = pin:GetCenter()
    if cx and container and container ~= map and container.GetRect then
        local l, b, cw, ch = container:GetRect()
        if l then
            local pe, ce = pin:GetEffectiveScale(), container:GetEffectiveScale()
            local px, py = cx * pe, cy * pe
            outside = px < l * ce or px > (l + cw) * ce or py < b * ce or py > (b + ch) * ce
        end
    end
    if outside then
        pin:Hide()
    else
        pin:Show()
        used[w.key] = true
    end
end

function X.updateMapPins()
    local map = WorldMapFrame
    local canvas = X.mapCanvas()
    local shownMap = map and map:IsShown() and GTFriendsHealthMonitorCharDB.mapPins ~= false
    local mapID = shownMap and X.shownMapID()
    local used = X.usedPins
    wipe(used)
    if mapID and canvas then
        local width, height = canvas:GetWidth(), canvas:GetHeight()
        -- the pin is a child of the map window (scale 1), the picture may have another scale: an anchor offset is
        -- counted in the pin's own scale, so the picture offset is converted with the ratio of the two scales
        local ratio = (canvas:GetEffectiveScale() or 1) / (map:GetEffectiveScale() or 1)
        local container = canvas:GetParent()
        for _, w in ipairs(watchers) do
            X.placeMapPin(w, X.freshPosition(w), mapID, canvas, width, height, ratio, container, used)
        end
        local savedPositions = GTFriendsHealthMonitorCharDB.lastPositions or {}
        for _, friend in ipairs(friendData().list) do
            local active = byKey[friend.key]
            local saved = savedPositions[friend.key]
            if not friend.online and saved
                and not (active and active.state ~= "offline" and X.freshPosition(active)) then
                local offline = X.offlinePinWatchers[friend.key]
                if not offline then
                    offline = { key = friend.key }
                    X.offlinePinWatchers[friend.key] = offline
                end
                offline.name, offline.offline, offline.position = friend.name, true, saved
                X.placeMapPin(offline, saved, mapID, canvas, width, height, ratio, container, used)
            end
        end
    end
    for key, pin in pairs(X.mapPins) do
        if not used[key] then
            pin:Hide()
        end
    end
end

-- tell every watched player who answers when my world map is open (renewed every 10 s) or closed, so they send
-- their position often only while somebody looks at the map
X.mapWasOpen, X.mapRenewAt = false, 0
function X.notifyMapOpen(now)
    local open = (WorldMapFrame ~= nil and WorldMapFrame:IsShown()) and true or false
    if open == X.mapWasOpen and not (open and now >= X.mapRenewAt) then
        return
    end
    X.mapWasOpen = open
    X.mapRenewAt = now + 10
    for _, w in ipairs(watchers) do
        if w.state == "ok" and not w.sim then
            sendMessage(w.name, open and "M:1" or "M:0")
        end
    end
end

-- TomTom waypoints from the right click menu: one per watched player, kept by the player's key
X.tomtomWaypoints = {}

function X.hasTomTom()
    return type(TomTom) == "table" and type(TomTom.AddWaypoint) == "function" and type(TomTom.RemoveWaypoint) == "function"
end

function X.tomtomPinned(w)
    return X.tomtomWaypoints[w.key] ~= nil
end

function X.tomtomAdd(w)
    if not X.hasTomTom() then
        printMessage("TomTom is not installed or not enabled.")
        return
    end
    if X.tomtomPinned(w) then
        return
    end
    local position = X.freshPosition(w)
    if not position then
        printMessage(X.displayName(w.name) .. " is not sharing a map position. They must turn on /gth sharepos, allow you and be online.")
        return
    end
    local ok, uid = pcall(TomTom.AddWaypoint, TomTom, position.mapID, position.x, position.y, {
        title = X.displayName(w.name),
        persistent = false,
        minimap = true,
        world = true,
        from = "GTFriendsHealthMonitor",
    })
    if ok and uid then
        X.tomtomWaypoints[w.key] = uid
        printMessage("TomTom waypoint set on " .. X.displayName(w.name) .. ".")
    else
        printMessage("TomTom could not set a waypoint.")
    end
end

function X.tomtomClear(w)
    local uid = X.tomtomWaypoints[w.key]
    X.tomtomWaypoints[w.key] = nil
    if uid and X.hasTomTom() then
        pcall(TomTom.RemoveWaypoint, TomTom, uid)
    end
end

-- open the world map on the friend's map (right click menu: "Show on map")
function X.showOnMap(w)
    local position = X.freshPosition(w)
    if not position and w.state == "offline" then
        local saved = GTFriendsHealthMonitorCharDB.lastPositions
        position = saved and saved[w.key]
    end
    if not position then
        printMessage(X.displayName(w.name) .. " has no saved map position. They must turn on /gth sharepos while you are watching.")
        return
    end
    if not WorldMapFrame then
        return
    end
    if not WorldMapFrame:IsShown() then
        ToggleWorldMap()
    end
    if WorldMapFrame.SetMapID then
        WorldMapFrame:SetMapID(position.mapID)
    end
    X.updateMapPins()
    if C_Timer and C_Timer.After then
        C_Timer.After(0.5, X.updateMapPins)               -- the map may not have its size yet when it has just opened
    end
end

-- /gth mapdebug: what the pins see, to find out why one is missing
function X.mapDebug()
    local map = WorldMapFrame
    local canvas = X.mapCanvas()
    printMessage(string.format("Map frame: %s, shown: %s, canvas: %s (%s x %s), displayed map id: %s, pins option: %s",
        map and "yes" or "NO", tostring(map and map:IsShown()), canvas and "yes" or "NO",
        canvas and math.floor(canvas:GetWidth() + 0.5) or "?", canvas and math.floor(canvas:GetHeight() + 0.5) or "?",
        tostring(X.shownMapID()), GTFriendsHealthMonitorCharDB.mapPins ~= false and "on" or "off"))
    local count = 0
    for _, w in ipairs(watchers) do
        local position = w.position
        local pin = X.mapPins[w.key]
        count = count + 1
        if position then
            printMessage(string.format("%s: position map %d (%.3f, %.3f), %.0f s old%s, pin: %s",
                X.displayName(w.name), position.mapID, position.x, position.y, GetTime() - position.seen,
                X.freshPosition(w) and "" or " (STALE)", pin and (pin:IsShown() and "shown" or "hidden") or "not created"))
        else
            printMessage(X.displayName(w.name) .. ": no position received")
        end
    end
    if count == 0 then
        printMessage("No watched players.")
    end
    if canvas and map then
        printMessage(string.format("Scales: map window %.3f, picture %.3f. Picture strata/level: %s / %d, parent: %s",
            map:GetEffectiveScale(), canvas:GetEffectiveScale(), canvas:GetFrameStrata(), canvas:GetFrameLevel(),
            tostring(canvas:GetParent() and canvas:GetParent():GetName())))
    end
    for _, w in ipairs(watchers) do
        local pin = X.mapPins[w.key]
        if pin and pin:IsShown() then
            local cx, cy = pin:GetCenter()
            printMessage(string.format("Pin %s: visible %s, strata/level %s / %d, size %dx%d, alpha %.2f, center on screen %s, %s",
                X.displayName(w.name), tostring(pin:IsVisible()), pin:GetFrameStrata(), pin:GetFrameLevel(), pin:GetWidth(), pin:GetHeight(),
                pin:GetAlpha(), cx and math.floor(cx * pin:GetEffectiveScale() + 0.5) or "?", cy and math.floor(cy * pin:GetEffectiveScale() + 0.5) or "?"))
        end
    end
end

function X.hookWorldMap()
    if X.mapHooked or not WorldMapFrame then
        return
    end
    X.mapHooked = true
    if WorldMapFrame.HookScript then
        WorldMapFrame:HookScript("OnShow", X.updateMapPins)
        WorldMapFrame:HookScript("OnHide", X.updateMapPins)
    end
    if hooksecurefunc and WorldMapFrame.OnMapChanged then
        pcall(hooksecurefunc, WorldMapFrame, "OnMapChanged", X.updateMapPins)
    end
end

---------------------------------------------------------------- commands

-- /gth perf: memory, CPU (needs /console scriptProfile 1) and message counters
function X.perf(argument)
    local stat = X.stat
    if lower(argument or "") == "reset" then
        for key in pairs(stat) do
            stat[key] = 0
        end
        stat.since = GetTime()
        printMessage("Counters reset.")
        return
    end
    local name = "GTFriendsHealthMonitor"
    local getMemory = GetAddOnMemoryUsage or (C_AddOns and C_AddOns.GetAddOnMemoryUsage)
    if UpdateAddOnMemoryUsage then
        pcall(UpdateAddOnMemoryUsage)
    end
    local okMem, memory = false, nil
    if getMemory then
        okMem, memory = pcall(getMemory, name)
    end
    printMessage(okMem and type(memory) == "number" and string.format("Memory: %.0f KB", memory) or "Memory: not available")
    local profiling = GetCVar and GetCVar("scriptProfile") == "1"
    if profiling and UpdateAddOnCPUUsage and GetAddOnCPUUsage then
        pcall(UpdateAddOnCPUUsage)
        local okCpu, cpu = pcall(GetAddOnCPUUsage, name)
        printMessage(okCpu and type(cpu) == "number" and string.format("CPU: %.0f ms since login", cpu) or "CPU: not available")
    else
        printMessage("CPU: profiling is off (/console scriptProfile 1, then /reload).")
    end
    local minutes = math.max((GetTime() - stat.since) / 60, 1 / 60)
    printMessage(string.format("Messages in %.1f min: sent %d (%.1f/min), received %d, replaced in queue %d, dropped %d, refused by the game %d. Waiting now: %d.",
        minutes, stat.sent, stat.sent / minutes, stat.received, stat.replaced, stat.dropped, stat.throttled, X.sendQueueCount))
    local watching, watchedBy, friends = #watchers, 0, 0
    for _ in pairs(subs) do
        watchedBy = watchedBy + 1
    end
    for _ in pairs(friendState) do
        friends = friends + 1
    end
    printMessage(string.format("Watching %d, watched by %d, friends tracked %d.", watching, watchedBy, friends))
end

local function sortedAllowed()
    local names = {}
    for _, name in pairs(GTFriendsHealthMonitorCharDB.allowed) do
        names[#names + 1] = name
    end
    table.sort(names, function(first, second)
        return lower(first) < lower(second)
    end)
    for i, name in ipairs(names) do
        names[i] = X.displayName(name)
    end
    return names
end

local function handleSound(argument)
    if argument == "" then
        local list = {}
        for i, value in ipairs(SOUND_CHOICES) do
            list[i] = i .. ") " .. soundName(value)
        end
        printMessage("Alert sound: " .. soundName(GTFriendsHealthMonitorCharDB.sound) .. ". Pick one with /gth sound <number or name>:")
        printMessage(table.concat(list, "  "))
        return
    end
    local choice
    local number = tonumber(argument)
    if number then
        choice = SOUND_CHOICES[math.floor(number)]
    else
        local needle = lower(argument):gsub("%.ogg$", "")
        for _, value in ipairs(SOUND_CHOICES) do
            if lower(soundName(value)) == needle or value == needle then
                choice = value
                break
            end
        end
        if not choice then
            for _, value in ipairs(SOUND_CHOICES) do
                if lower(soundName(value)):find(needle, 1, true) then
                    choice = value
                    break
                end
            end
        end
    end
    if not choice then
        printMessage("Unknown sound. /gth sound lists them.")
        return
    end
    GTFriendsHealthMonitorCharDB.sound = choice
    refreshOptions()
    playAlertSound()
    printMessage("Alert sound: " .. soundName(choice) .. ".")
end

local function handleVoice(argument)
    argument = lower(argument or "")
    if argument == "on" or argument == "off" then
        GTFriendsHealthMonitorCharDB.voice = argument == "on"
        if argument == "off" then
            X.clearVoiceQueue()
        end
        refreshOptions()
    elseif argument == "test" then
        announce(UnitName("player"), 20, myZone())
        return
    elseif tonumber(argument) then
        local voice = ttsVoices()[math.floor(tonumber(argument))]
        if not voice then
            printMessage("No such voice. /gth voice lists them.")
            return
        end
        GTFriendsHealthMonitorCharDB.voiceID = voice.voiceID
        GTFriendsHealthMonitorCharDB.voice = true
        refreshOptions()
        announce(UnitName("player"), 20, myZone())
    end
    local voices = ttsVoices()
    if #voices == 0 then
        printMessage("Voice: this game version has no text to speech voice, only the sound and the screen alert are used.")
        return
    end
    printMessage("Voice alert is " .. (GTFriendsHealthMonitorCharDB.voice and "ON" or "off") .. ", voice: " .. voiceName() .. ". /gth voice on/off/test/<number>")
    local list = {}
    for i, voice in ipairs(voices) do
        list[i] = i .. ") " .. tostring(voice.name)
    end
    printMessage(table.concat(list, "  "))
end

local function handleRepeat(argument)
    argument = lower(argument or "")
    local value = tonumber(argument)
    if argument == "off" then
        value = 0
    end
    if value then
        GTFriendsHealthMonitorCharDB.repeatEvery = math.max(0, math.min(60, math.floor(value)))
        refreshOptions()
    end
    local seconds = GTFriendsHealthMonitorCharDB.repeatEvery or 0
    if seconds > 0 then
        printMessage("The warning repeats every " .. seconds .. " s while a player stays low (/gth repeat <1-60>, /gth repeat off).")
    else
        printMessage("The warning is given once (/gth repeat <1-60> repeats it).")
    end
end

local function handleFlash(argument)
    argument = lower(argument or "")
    if argument == "on" or argument == "off" then
        GTFriendsHealthMonitorCharDB.flash = argument == "on"
        if argument == "off" then
            X.hideFlash()
        end
        refreshOptions()
    elseif argument == "test" then
        showFlash(UnitName("player"), 20, myZone())
        return
    end
    printMessage("Screen alert (red pulse) is " .. (GTFriendsHealthMonitorCharDB.flash and "ON" or "off") .. ". /gth flash on/off/test")
end

local function joinNames(names)
    table.sort(names, function(first, second)
        return lower(first) < lower(second)
    end)
    for i, name in ipairs(names) do
        names[i] = X.displayName(name)
    end
    return #names > 0 and table.concat(names, ", ") or "-"
end

-- who runs GTFriendsHealthMonitor among my friends, who I allow, who allowed me
local function showStatus()
    local withAddon, without = {}, {}
    for _, friend in ipairs(readFriends()) do
        if friend.online then
            local state = friendState[canon(friend.name)]
            if state and state.hasAddon then
                withAddon[#withAddon + 1] = friend.name
            else
                without[#without + 1] = friend.name
            end
        end
    end
    local allowedMe, waiting = {}, {}
    for _, w in ipairs(watchers) do
        if w.state == "ok" then
            allowedMe[#allowedMe + 1] = w.name
        else
            waiting[#waiting + 1] = w.name
        end
    end
    local allowed = sortedAllowed()
    printMessage(string.format("Friends online with GTFriendsHealthMonitor (%d): %s", #withAddon, joinNames(withAddon)))
    printMessage(string.format("Friends online, no answer (%d, add-on missing or too old): %s", #without, joinNames(without)))
    printMessage(string.format("Allowed you and sending (%d): %s", #allowedMe, joinNames(allowedMe)))
    printMessage(string.format("Watched, no health yet (%d): %s", #waiting, joinNames(waiting)))
    printMessage(string.format("You allow (%d): %s", #allowed, joinNames(allowed)))
end

handleCommand = function(command, argument)
    command = lower(command or "")
    argument = trim(argument or "")

    if command == "" then
        showFrame()
    elseif command == "allow" or command == "revoke" or command == "watch" then
        local name = resolveName(argument)
        if not name then
            printMessage("Type a player name or target a player first.")
            showFrame()
            return
        end

        if command == "allow" then
            if isSelf(name) then
                printMessage("You cannot allow yourself.")
                return
            end
            GTFriendsHealthMonitorCharDB.allowed[canon(name)] = name
            GTFriendsHealthMonitorCharDB.autoBlock[canon(name)] = nil
            sendMessage(name, "A")
            printMessage("Allowing " .. X.displayName(name) .. " to see your health. Use /gth revoke " .. name .. " to stop.")
        elseif command == "revoke" then
            local key = canon(name)
            GTFriendsHealthMonitorCharDB.autoBlock[key] = true              -- auto mode must not allow him again
            if GTFriendsHealthMonitorCharDB.allowed[key] then
                GTFriendsHealthMonitorCharDB.allowed[key] = nil
                subs[key] = nil
                sendMessage(name, "R")                  -- the watcher learns right away that the access ended
                printMessage("Revoked health access for " .. X.displayName(name) .. ".")
            else
                printMessage(X.displayName(name) .. " is not on your allowed list (/gth list).")
            end
        else
            if isSelf(name) then
                printMessage("You cannot watch yourself.")
                return
            end
            GTFriendsHealthMonitorCharDB.autoIgnore[canon(name)] = nil
            revoked[canon(name)] = nil
            X.autoPaused = nil
            if addWatch(name) then
                printMessage("Watching " .. X.displayName(name) .. ". Use /gth stop " .. name .. " to stop.")
            end
        end
    elseif command == "stop" then
        if argument ~= "" then
            local w = byKey[canon(argument)]
            if w then
                removeWatch(w)
                printMessage("Stopped watching " .. X.displayName(w.name) .. ".")
            else
                printMessage("You are not watching " .. X.displayName(argument) .. ".")
            end
        else
            stopAll()
            printMessage("Health watch stopped. Auto-watch is paused until /gth watch, /gth auto or a reload; nobody was blocked.")
        end
    elseif command == "list" then
        local names = sortedAllowed()
        if #names == 0 then
            printMessage("Nobody is allowed to see your health.")
        else
            printMessage("Allowed to see your health: " .. table.concat(names, ", "))
        end
        local watching = {}
        for i, w in ipairs(watchers) do
            watching[i] = X.displayName(w.name)
        end
        printMessage(#watching > 0 and ("Watching: " .. table.concat(watching, ", ")) or "Watching: nobody")
    elseif command == "status" then
        showStatus()
    elseif command == "auto" then
        handleAuto(argument)
    elseif command == "sound" then
        handleSound(argument)
    elseif command == "voice" then
        handleVoice(argument)
    elseif command == "flash" then
        handleFlash(argument)
    elseif command == "sharepos" then
        local setting = lower(argument)
        if setting == "on" or setting == "off" then
            GTFriendsHealthMonitorCharDB.sharePosition = setting == "on"
            local now = GetTime()
            for _, sub in pairs(subs) do
                if setting == "on" then
                    if sub.expires > now then
                        X.sendPosition(sub, now, true)
                    end
                else
                    sendMessage(sub.name, "L:0")
                    sub.positionSentAt = nil
                end
            end
            refreshOptions()
        elseif setting ~= "" and setting ~= "status" then
            printMessage("Use /gth sharepos on/off/status.")
            return
        end
        printMessage("Map position sharing is " .. (GTFriendsHealthMonitorCharDB.sharePosition and "ON" or "off")
            .. ". Only players you allow who are actively watching you receive it.")
    elseif command == "loot" then
        local setting = lower(argument)
        if setting == "test" then
            X.simLoot()
            return
        elseif setting == "on" or setting == "off" then
            GTFriendsHealthMonitorCharDB.shareLoot = setting == "on"
            X.updateLootEvent()
            refreshOptions()
        elseif setting ~= "" and setting ~= "status" then
            printMessage("Use /gth loot on/off/status/test.")
            return
        end
        printMessage("Loot message sharing is " .. (GTFriendsHealthMonitorCharDB.shareLoot and "ON" or "off")
            .. ". Only your own loot messages go to players you allow who are watching you.")
    elseif command == "posrate" then
        local value = tonumber(argument)
        if value then
            GTFriendsHealthMonitorCharDB.posInterval = math.max(3, math.min(10, math.floor(value + 0.5)))
            refreshOptions()
        end
        printMessage("Position is sent every " .. (GTFriendsHealthMonitorCharDB.posInterval or 5)
            .. " s to a watcher who has the world map open, else every 10 s. (/gth posrate <3-10>)")
    elseif command == "perf" then
        X.perf(argument)
    elseif command == "mapdebug" then
        X.mapDebug()
    elseif command == "sim" then
        local setting = lower(argument)
        if setting == "off" or (setting == "" and X.simTicker) then
            X.simStop()
        else
            X.simStart()
        end
    elseif command == "sharecombat" then
        local setting = lower(argument)
        if setting == "on" or setting == "off" then
            GTFriendsHealthMonitorCharDB.shareCombat = setting == "on"
            local now = GetTime()
            if setting == "off" then
                wipe(X.combatMobs)
                X.combatMobSignature = ""
            end
            for _, sub in pairs(subs) do
                if sub.expires > now then
                    if setting == "on" then
                        X.sendCombat(sub, now, true)
                    else
                        sendMessage(sub.name, "C:-")
                        sendMessage(sub.name, "E:")
                        sub.combat, sub.combatSentAt = nil, nil
                    end
                end
            end
        elseif setting ~= "" and setting ~= "status" then
            printMessage("Use /gth sharecombat on/off/status.")
            return
        end
        printMessage("Sharing my combat state is " .. (GTFriendsHealthMonitorCharDB.shareCombat ~= false and "ON" or "off")
            .. ". Only players you allow who are watching you receive it.")
    elseif command == "combat" then
        local setting = lower(argument)
        if setting == "on" or setting == "off" then
            GTFriendsHealthMonitorCharDB.combatNotice = setting == "on"
        elseif setting ~= "" and setting ~= "status" then
            printMessage("Use /gth combat on/off/status.")
            return
        end
        printMessage("Chat line when a friend enters or leaves combat: " .. (GTFriendsHealthMonitorCharDB.combatNotice and "ON" or "off") .. ".")
    elseif command == "mappins" then
        local setting = lower(argument)
        if setting == "on" or setting == "off" then
            GTFriendsHealthMonitorCharDB.mapPins = setting == "on"
            X.updateMapPins()
        elseif setting ~= "" and setting ~= "status" then
            printMessage("Use /gth mappins on/off/status.")
            return
        end
        printMessage("Friends on the world map are " .. (GTFriendsHealthMonitorCharDB.mapPins ~= false and "ON" or "off")
            .. ". Offline pins show only a friend's last position shared while you were watching.")
    elseif command == "repeat" then
        handleRepeat(argument)
    elseif command == "test" then
        announce(UnitName("player"), 20, myZone())
    elseif command == "options" or command == "config" then
        showFrame()
        showSettings(lower(argument or "") == "advanced" and "advanced" or "alerts", true)
    elseif command == "help" then
        showFrame()
        showSettings("help", true)
    elseif command == "advanced" then
        showFrame()
        showSettings("advanced", true)
    elseif command == "players" then
        showFrame()
        showSettings("players", true)
    elseif command == "alert" then
        local value = tonumber(argument)
        if value then
            GTFriendsHealthMonitorCharDB.alert = math.max(0, math.min(100, math.floor(value)))
            for _, w in ipairs(watchers) do
                w.alerted, w.warned = false, false
                renderEntry(w)
            end
            refreshOptions()
        end
        if GTFriendsHealthMonitorCharDB.alert > 0 then
            printMessage("Low health alert at " .. GTFriendsHealthMonitorCharDB.alert .. "% (/gth alert 0 turns it off).")
        else
            printMessage("Low health alert is off (/gth alert 25 turns it on at 25%).")
        end
    elseif command == "dnd" then
        local db = GTFriendsHealthMonitorCharDB
        local arg = lower(argument or "")
        local minutes = tonumber(arg)
        if arg == "off" or (arg == "" and X.dndActive()) then
            db.dnd, db.dndUntil = false, nil
            printMessage("Do not disturb is off: alerts are back.")
        elseif minutes and minutes > 0 then
            db.dnd, db.dndUntil = false, time() + math.floor(minutes * 60)
            printMessage("Do not disturb for " .. minutes .. " min: no alerts. /gth dnd off ends it.")
        else
            db.dnd, db.dndUntil = true, nil
            printMessage("Do not disturb is ON: no alerts. /gth dnd off ends it, /gth dnd <minutes> sets a timer.")
        end
        if X.dndActive() then
            X.clearVoiceQueue()
            X.clearPendingGroup()
            X.hideFlash()
        end
        refreshOptions()
        if X.updateDndTitle then
            X.updateDndTitle()
        end
    elseif command == "warn" then
        local value = tonumber(argument)
        if value then
            GTFriendsHealthMonitorCharDB.warnAt = math.max(0, math.min(90, math.floor(value)))
            for _, w in ipairs(watchers) do
                w.warned = false
            end
            refreshOptions()
        end
        local at = GTFriendsHealthMonitorCharDB.warnAt or 0
        if at > 0 then
            printMessage("Early warning (soft sound) at " .. at .. "%, before the alert at " .. (GTFriendsHealthMonitorCharDB.alert or 0) .. "% (/gth warn 0 turns it off).")
        else
            printMessage("Early warning is off (/gth warn 40 turns it on at 40%).")
        end
    elseif command == "feign" then
        local db = GTFriendsHealthMonitorCharDB
        local sub = lower(argument or "")
        if sub == "on" or sub == "off" then
            db.feignAlarm = sub == "on"
        elseif tonumber(sub) then
            db.feignAlarmAt = math.max(20, math.min(100, math.floor(tonumber(sub) / 5 + 0.5) * 5))
            db.feignAlarm = true
        end
        refreshOptions()
        printMessage(string.format("Feign Death alarm: %s. A friend who feigns death at or below %d%% health sets off an alarm, above it nothing. (/gth feign on/off/20-100)",
            db.feignAlarm and "ON" or "off", db.feignAlarmAt or 70))
    elseif command == "deaths" then
        if #deathLog == 0 then
            printMessage("No deaths or resurrections seen this session.")
        else
            local now = GetTime()
            for i = math.max(1, #deathLog - 9), #deathLog do
                local e = deathLog[i]
                local age = math.floor(now - e.time)
                local ago = age >= 60 and (math.floor(age / 60) .. " min") or (age .. " s")
                printMessage(string.format("%s %s, %s ago%s", X.displayName(e.name), e.dead and "died" or "is back up", ago,
                    e.zone ~= "" and (" (" .. e.zone .. ")") or ""))
            end
        end
    elseif command == "reset" then
        GTFriendsHealthMonitorCharDB.pos = nil
        GTFriendsHealthMonitorCharDB.settingsPos = nil
        if statusFrame then
            statusFrame:ClearAllPoints()
            statusFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 180)
        end
        if settingsPanel and statusFrame then
            placePanel(settingsPanel)
        end
        showFrame()
        printMessage("Window position reset.")
    else
        showFrame()
        printMessage("Commands: /gth allow [Player], /gth revoke [Player], /gth watch [Player], /gth stop [Player]")
        printMessage("More: /gth players, /gth options (simple alert settings), /gth advanced, /gth help (step by step), /gth test (try the alert), /gth repeat <1-60>, /gth voice, /gth flash, /gth sound, /gth loot on/off/status/test (loot sharing), /gth sharepos on/off/status (opt-in map sharing), /gth mappins on/off/status (friends on the world map), /gth posrate <3-10> (how often my position is sent while a friend has the map open), /gth perf [reset] (memory, CPU and message counters), /gth mapdebug (why is a pin missing), /gth sim [off] (test mode with fake friends), /gth sharecombat on/off/status (combat state sharing), /gth combat on/off/status (chat line when a friend enters or leaves combat), /gth status (who has GTFriendsHealthMonitor), /gth deaths (log), /gth feign on/off/<20-100> (alarm when a friend feigns death at low health), /gth auto (friends allow + watch automatically), /gth list, /gth alert <percent>, /gth warn <percent> (early warning), /gth dnd [minutes/off] (do not disturb), /gth reset. Click a bar to target the friend, shift click to whisper, right click for per friend alerts. Without a name the command uses your target.")
        printMessage("Both players need GTFriendsHealthMonitor, on the same realm and faction. The watched player must allow you first.")
    end
end

---------------------------------------------------------------- events

local ownLootPatterns

-- CHAT_MSG_LOOT fires for everybody's loot in a group: listen only while loot sharing is on
function X.updateLootEvent()
    if GTFriendsHealthMonitorCharDB and GTFriendsHealthMonitorCharDB.shareLoot then
        pcall(frame.RegisterEvent, frame, "CHAT_MSG_LOOT")
    else
        pcall(frame.UnregisterEvent, frame, "CHAT_MSG_LOOT")
    end
end

local function formatPattern(format)
    format = format:gsub("%%%d%$", "%%")
    format = format:gsub("%%[sd]", function(token)
        return token == "%s" and "\1" or "\2"
    end)
    format = format:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
    return "^" .. format:gsub("\1", ".+"):gsub("\2", "%%d+") .. "$"
end

local function isOwnLootMessage(message, guidA, guidB)
    if type(message) ~= "string" then
        return false
    end
    local playerGUID = UnitGUID and UnitGUID("player")
    if type(playerGUID) == "string" and playerGUID ~= "" then
        if guidA == playerGUID or guidB == playerGUID then
            return true
        end
    end
    local hasLootGUID = (type(guidA) == "string" and guidA:match("^Player%-"))
        or (type(guidB) == "string" and guidB:match("^Player%-"))
    if hasLootGUID then
        return false
    end

    if not ownLootPatterns then
        ownLootPatterns = {}
        for _, name in ipairs({ "LOOT_ITEM_SELF", "LOOT_ITEM_SELF_MULTIPLE" }) do
            local format = _G[name]
            if type(format) == "string" and format ~= "" then
                ownLootPatterns[#ownLootPatterns + 1] = formatPattern(format)
            end
        end
    end
    for _, pattern in ipairs(ownLootPatterns) do
        if message:match(pattern) then
            return true
        end
    end
    return false
end

local function shareLootMessage(message, guidA, guidB)
    if not GTFriendsHealthMonitorCharDB.shareLoot or not isOwnLootMessage(message, guidA, guidB) then
        return
    end
    local itemLink = message:match("(|Hitem:%d+[^|]*|h%[[^|]-|h)")
    if not itemLink then
        return
    end
    local _, linkEnd = message:find(itemLink, 1, true)
    local suffix = message:sub(linkEnd + 1)
    local quantity = tonumber(suffix:match("^|r%s*[xX](%d+)")) or tonumber(suffix:match("^%s*[xX](%d+)")) or 1
    if quantity < 1 or quantity > 100000 then
        return
    end
    local payload = "I:" .. quantity .. ":" .. itemLink
    if #payload > 240 then
        return
    end

    local now = GetTime()
    for key, sub in pairs(subs) do
        if sub.expires and sub.expires > now and GTFriendsHealthMonitorCharDB.allowed[key] then
            sendMessage(sub.name, payload)
        end
    end
end

local function showLootMessage(name, message, simulated)
    if #message > 240 then
        return false
    end
    local quantityText, itemLink = message:match("^I:(%d+):(.+)$")
    local itemID = itemLink and tonumber(itemLink:match("^|Hitem:(%d+)[^|]*|h%[[^|]-|h$"))
    local quantity = tonumber(quantityText)
    if not itemID or itemID < 1 or not quantity or quantity < 1 or quantity > 100000 then
        return false
    end
    printMessage((simulated and "|cffaaaaaa[Sim] |r" or "") .. X.nameLink(name) .. " looted " .. itemLink
        .. (quantity > 1 and (" x" .. quantity) or ""))
    return true
end

---------------------------------------------------------------- deaths and danger prediction

local PREDICT_WINDOW = 6           -- seconds of health history used to measure how fast a player loses health
local DEATH_LOG_MAX = 50

local function logDeath(w, dead)
    local zone = zoneOf(w) or ""
    deathLog[#deathLog + 1] = { time = GetTime(), name = w.name, dead = dead, zone = zone }
    if #deathLog > DEATH_LOG_MAX then
        table.remove(deathLog, 1)
    end
    if GTFriendsHealthMonitorCharDB.deathChat then
        if dead then
            printMessage(string.format("|cffff4040%s died%s|r", X.displayName(w.name), zone ~= "" and (" (" .. zone .. ")") or ""))
        else
            printMessage(string.format("|cff40ff40%s is back up|r", X.displayName(w.name)))
        end
    end
end

-- seconds until this player reaches 0 at the rate of the last few seconds, or nil when not losing health
local function predictSeconds(w, current, maximum, now)
    local samples = w.samples                              -- flat list: time, health, time, health ...
    if not samples then
        return nil
    end
    local oldT, oldCur
    for i = 1, #samples - 1, 2 do
        if now - samples[i] <= PREDICT_WINDOW then
            oldT, oldCur = samples[i], samples[i + 1]
            break
        end
    end
    if not oldT or now - oldT < 2 or maximum <= 0 then
        return nil
    end
    local lost = oldCur - current
    if lost < maximum * 0.05 then                          -- less than 5% lost: too little to judge
        return nil
    end
    local rate = lost / (now - oldT)                       -- health per second
    return current / rate
end

local function firePrediction(w, secs, percent)
    if X.dndActive() then
        return
    end
    local short = (w.name:gsub("%-.*$", ""))
    local s = math.max(1, math.floor(secs + 0.5))
    local zone = zoneOf(w)
    printMessage(string.format("|cffff9900%s may die in about %d s (health %d%%)%s|r", X.displayName(w.name), s, percent,
        (zone and zone ~= "") and (" (" .. zone .. ")") or ""))
    if GTFriendsHealthMonitorCharDB.flash then
        showFlashText(short .. " MAY DIE!", string.format("about %d s   -   health %d%%", s, percent))
    end
    playAlertSoundThrottled()
    if GTFriendsHealthMonitorCharDB.voice then
        queueVoice(string.format("%s may die in about %d seconds", short, s), 1)
    end
end

local function checkPrediction(w, current, maximum, now)
    if w.feigning or not GTFriendsHealthMonitorCharDB.predict or (X.playerPref(w) and X.playerPref(w).mute) then
        w.predicted = false
        return
    end
    local secs = predictSeconds(w, current, maximum, now)
    local limit = GTFriendsHealthMonitorCharDB.predictSecs or 5
    if secs and secs <= limit then
        if not w.predicted then
            w.predicted = true
            firePrediction(w, secs, math.floor((current / maximum) * 100 + 0.5))
        end
    elseif not secs or secs > limit * 2 then
        w.predicted = false                                -- the loss stopped or clearly slowed: arm again
    end
end

-- every health message: death / resurrection log, and the health history for the prediction
local function onHealth(w, current, maximum, now)
    if maximum <= 0 then
        return                                              -- 0/0 is "no health data", not a death
    end
    if w.feigning then
        w.dead = false
        w.samples = nil
        w.predicted = false
        return
    end
    if current == 0 then
        if w.dead ~= true then
            logDeath(w, true)
        end
        w.dead = true
        w.samples = nil
        w.predicted = false
        return
    end
    if w.dead == true then
        logDeath(w, false)
    end
    w.dead = false
    if maximum <= 0 then
        return
    end
    if not GTFriendsHealthMonitorCharDB.predict then      -- no prediction: no history either
        w.samples = nil
        w.predicted = false
        return
    end
    -- history as one flat list (time, health pairs): no table per message
    local samples = w.samples
    if not samples then
        samples = {}
        w.samples = samples
    end
    local total = #samples
    samples[total + 1] = now
    samples[total + 2] = current
    total = total + 2
    local first = 1
    while first + 1 < total and (now - samples[first] > PREDICT_WINDOW + 2 or (total - first + 1) > 60) do
        first = first + 2
    end
    if first > 1 then
        local kept = total - first + 1
        for i = 1, kept do
            samples[i] = samples[i + first - 1]
        end
        for i = kept + 1, total do
            samples[i] = nil
        end
    end
    checkPrediction(w, current, maximum, now)
end

local function handleAddonMessage(sender, message)
    if isSelf(sender) then
        return
    end
    X.stat.received = X.stat.received + 1

    local senderKey = canon(sender)
    local now = GetTime()
    if friendState[senderKey] then
        friendState[senderKey].seen = now
    end
    if message == "P" or message == "K" then
        handleHello(sender, senderKey, message == "P")
        return
    end
    if message == "S" then
        -- a player asks to follow my health: only an allowed player gets an answer (and then updates)
        if not GTFriendsHealthMonitorCharDB.allowed[senderKey] and GTFriendsHealthMonitorCharDB.autoAllow and not GTFriendsHealthMonitorCharDB.autoBlock[senderKey] then
            local friend = friendLookup()[senderKey]
            if friend then
                autoAllowPlayer(friend.name, senderKey)   -- a friend who watches me is allowed at once
            end
        end
        if GTFriendsHealthMonitorCharDB.allowed[senderKey] then
            local sub = subs[senderKey]
            if not sub then
                sub = { name = sender, sentAt = 0 }
                subs[senderKey] = sub
            end
            sub.name = sender
            sub.expires = now + SUB_TTL
            local feigning = X.playerFeigning()
            local cur, max = X.myHealth(feigning)
            local combatState = (UnitAffectingCombat and UnitAffectingCombat("player")) and true or false
            pushTo(sub, now, sub.cur == nil, cur, max, myZone(), feigning, combatState) -- a new watcher sees my health at once
        end
    elseif message == "U" then
        subs[senderKey] = nil
    elseif message == "Q" then
        -- one-time request from an old GTHealth
        if GTFriendsHealthMonitorCharDB.allowed[senderKey] and (not lastRequest[senderKey] or now - lastRequest[senderKey] >= 1) then
            lastRequest[senderKey] = now
            local isFeigning = X.playerFeigning()
            local feigning = isFeigning and 1 or 0
            local cur, max = X.myHealth(isFeigning)
            if max > 0 then
                sendMessage(sender, string.format("H:%d:%d:%d:%s", cur, max, feigning, myZone()))
            end
        end
    elseif message == "A" then
        revoked[senderKey] = nil                          -- he allows me again
        local friend = friendLookup()[senderKey]
        if friend then
            local state = friendState[senderKey]
            if not state then
                state = { name = friend.name }
                friendState[senderKey] = state
            end
            state.allowedMe, state.seen = true, now
            if GTFriendsHealthMonitorCharDB.autoWatch then
                autoWatchPlayer(friend.name, senderKey)
                return
            end
        end
        if not lastNotice[senderKey] or now - lastNotice[senderKey] >= NOTICE_COOLDOWN then
            lastNotice[senderKey] = now
            printMessage(X.displayName(sender) .. " allowed you to view their health. Use /gth watch " .. sender .. ".")
        end
    elseif message == "X" then
        -- live ping from a player I allow: answer at once, so he can time the round trip
        if GTFriendsHealthMonitorCharDB.allowed[senderKey] then
            sendMessage(sender, "Y")
        end
    elseif message == "M:1" or message == "M:0" then
        local sub = subs[senderKey]
        if sub then
            if message == "M:1" then
                sub.mapUntil = now + 20                   -- renewed every 10 s while his map is open
                X.sendPosition(sub, now, false)           -- the first fast update at once
            else
                sub.mapUntil = nil
            end
        end
    elseif message == "Y" then
        local w = byKey[senderKey]
        if w then
            w.legacy = false                              -- he runs the new add-on: stop polling "Q", live ping works again
        end
        if w and w.pingAt then
            w.ping = math.max(1, math.floor((now - w.pingAt) * 1000 + 0.5))
            w.pingAt = nil
            w.pingAnswered = now
            if X.pingInBar() then
                renderEntry(w)
            end
            X.refreshTipFor(w)
        end
    elseif message:sub(1, 2) == "I:" then
        local w = byKey[senderKey]
        if w then
            local tokens = math.min(5, (w.lootTokens or 5) + (now - (w.lootAt or now)) / 2)
            w.lootAt = now
            if tokens >= 1 then
                w.lootTokens = tokens - 1
                showLootMessage(w.name, message, w.sim)
            else
                w.lootTokens = tokens
            end
        end
    elseif message == "L:0" then
        X.clearLastPosition(senderKey)
        local w = byKey[senderKey]
        if w then
            w.legacy = false
            w.position = nil
            X.refreshTipFor(w)
        end
        X.updateMapPins()
    elseif message:sub(1, 2) == "E:" then
        local w = byKey[senderKey]
        if not w then
            return
        end
        local body = message:sub(3)
        if #body > 220 then
            return
        end
        local names = {}
        for name in body:gmatch("[^,]+") do
            name = trim(name:gsub("[%c|]", " "))
            if name ~= "" then
                names[#names + 1] = utf8Cut(name, 60)
            end
        end
        w.legacy = false
        w.combatMobs = names
        X.refreshTipFor(w)
    elseif message:sub(1, 2) == "L:" then
        local w = byKey[senderKey]
        if not w then
            return
        end
        w.legacy = false
        local mapText, xText, yText = message:match("^L:(%d+):([%d%.]+):([%d%.]+)$")
        if mapText and #mapText <= 6 and #xText <= 8 and #yText <= 8 then
            local mapID, x, y = tonumber(mapText), tonumber(xText), tonumber(yText)
            if mapID and mapID > 0 and mapID <= 100000 and x and y and x >= 0 and x <= 1 and y >= 0 and y <= 1 then
                w.position = { mapID = math.floor(mapID), x = x, y = y, seen = now }
                X.saveLastPosition(w)
                X.refreshTipFor(w)
                X.updateMapPins()
            end
        end
    elseif message:sub(1, 2) == "C:" then
        local w = byKey[senderKey]
        if not w then
            return
        end
        w.legacy = false
        local value = message:sub(3)
        if value == "1" or value == "0" then
            local inCombat = value == "1"
            local changed = w.combat ~= inCombat
            w.combat, w.combatSeen = inCombat, now
            if not inCombat then
                w.combatMobs = nil
            end
            if changed and GTFriendsHealthMonitorCharDB.combatNotice and not w.dead and not X.dndActive() then
                local zone = zoneOf(w)
                printMessage(string.format(inCombat and "|cffff9040%s entered combat%s|r" or "|cff80d080%s left combat%s|r",
                    X.nameLink(w.name), (zone and zone ~= "") and (" (" .. zone .. ")") or ""))
            end
            renderEntry(w)
            X.refreshTipFor(w)
        elseif value == "-" then
            w.combat = nil                                -- he stopped sharing his combat state
            w.combatMobs = nil
            renderEntry(w)
            X.refreshTipFor(w)
        end
    else
        local w = byKey[senderKey]
        if message == "R" then
            X.clearLastPosition(senderKey)
            if w or friendState[senderKey] then
                revoked[senderKey] = true
                if friendState[senderKey] then
                    friendState[senderKey].allowedMe = nil
                end
                if w then
                    printMessage(X.displayName(sender) .. " ended your access to their health.")
                    removeWatch(w, true)
                end
            end
            X.updateMapPins()
            return
        end
        if not w then
            return
        end
        local currentText, maximumText, tail = message:match("^H:(%d+):(%d+):?(.*)$")
        if currentText and #currentText <= 10 and #maximumText <= 10 then
            local current, maximum = tonumber(currentText), tonumber(maximumText)
            if not current or not maximum or current > X.MAX_HEALTH_VALUE or maximum > X.MAX_HEALTH_VALUE
                or (maximum > 0 and current > maximum) then
                return
            end
            local feignText, zoneText
            feignText, zoneText = tail:match("^([01]):(.*)$")
            local feigning = feignText == "1"
            if feignText then
                w.legacy = false                          -- the new format (feign flag + zone): he runs this add-on, stop asking with "Q"
            end
            local zone = feignText and zoneText or tail
            zone = zone and utf8Cut((zone:gsub("[%c|:]", " ")), 80)
            if zone and zone ~= "" then
                w.zone = zone                             -- newer targets send their zone; old GTHealth does not
            end
            local feignStarted = feigning and not w.feigning and w.last ~= nil     -- not for a friend who is already feigning when I start watching
            if feigning and not w.feigning then
                X.cancelPendingFor(w.name)                 -- he just feigned: an alert still queued for him is wrong
            end
            w.feigning = feigning
            w.cur, w.max, w.last, w.state = current, maximum, now, "ok"
            w.pollMiss = 0                                -- he answers: "Q" may go on
            w.offlineNoticed = nil
            onHealth(w, current, maximum, now)         -- first: the death state must be known when the row is drawn
            renderEntry(w)
            X.refreshTipFor(w)
            if maximum > 0 then
                local percent = math.floor((current / maximum) * 100 + 0.5)
                checkAlert(w, percent)
                if feignStarted and current > 0 and X.feignAlarmApplies(percent) then
                    X.fireFeignAlarm(w, percent)
                end
            end
        end
    end
end

local function updateWatchers(now)
    for _, w in ipairs(watchers) do
        if w.combat == true and now - (w.combatSeen or 0) > X.COMBAT_STALE then
            w.combat = nil                                -- no news for a long time: do not keep showing combat
            w.combatMobs = nil
            renderEntry(w)
            X.refreshTipFor(w)
        end
        if now >= w.nextRenew then
            if (w.pollMiss or 0) >= X.POLL_MAX_MISSES then
                w.pollMiss = X.POLL_MAX_MISSES - 1           -- one more "Q" now and then: an old GTHealth target may be back
            end
            sendMessage(w.name, "S")
            w.nextRenew = now + (w.state == "offline" and OFFLINE_RENEW or RENEW)
        end

        if w.state ~= "offline" then
            -- no push at all: the target may run an old GTHealth, which only answers "Q"
            if not w.last and not w.legacy and now - w.started > LEGACY_AFTER then
                w.legacy = true
                w.nextPoll = now
            end
            if w.legacy and now >= w.nextPoll then
                if (w.pollMiss or 0) < X.POLL_MAX_MISSES then   -- a target that never answers is not asked for ever
                    w.pollMiss = (w.pollMiss or 0) + 1
                    sendMessage(w.name, "Q")
                end
                w.nextPoll = now + POLL_INTERVAL
            end
        end

        -- keep warning while he stays at or below the alert level (not when dead, offline or silent)
        local interval = GTFriendsHealthMonitorCharDB.repeatEvery or 0
        if interval > 0 and not GTFriendsHealthMonitorCharDB.groupRepeat and w.alerted and not w.feigning and w.state == "ok" and w.max and w.max > 0 and w.cur and w.cur > 0
            and now - (w.alertAt or now) >= interval then
            local percent = math.floor((w.cur / w.max) * 100 + 0.5)
            if X.thresholdFor(w) > 0 and percent <= X.thresholdFor(w) then
                fireAlert(w, percent)
            end
        end

        if w.last then
            if w.state == "ok" and now - w.last > STALE_AFTER then
                w.state = "stale"
                X.offlineNotice(w, "stopped responding")
                renderEntry(w)
                X.refreshTipFor(w)
            end
        elseif w.state == "wait" and now - w.started > NO_RESPONSE then
            w.state = "none"
            renderEntry(w)
            X.refreshTipFor(w)
        end
    end

    -- combined repeat: one warning for everybody who is still low, once per interval
    local interval = GTFriendsHealthMonitorCharDB.repeatEvery or 0
    if interval > 0 and GTFriendsHealthMonitorCharDB.groupRepeat and now - groupRepeatAt >= interval then
        local list = {}
        for _, w in ipairs(watchers) do
            if w.alerted and not w.feigning and w.state == "ok" and w.max and w.max > 0 and w.cur and w.cur > 0 then
                local percent = math.floor((w.cur / w.max) * 100 + 0.5)
                if X.thresholdFor(w) > 0 and percent <= X.thresholdFor(w) then
                    list[#list + 1] = { name = w.name, percent = percent, zone = zoneOf(w) }
                end
            end
        end
        if #list > 0 then
            emit(list)
        end
    end
end

---------------------------------------------------------------- test mode (/gth sim)
-- Three fake friends play a 60 second script through the same code that handles real friends, so every
-- feature can be tried alone: low health alert, Feign Death, combat icon and mob names, death and back up, map pins and loot.

X.SIM_PERIOD = 60
X.SIM_FRIENDS = {
    { name = "SimHunter",  max = 1200, zone = "Elwynn Forest", map = 1429 },
    { name = "SimMage",    max = 900,  zone = "Durotar",       map = 1411 },
    { name = "SimWarrior", max = 1500, zone = "Westfall",      map = 1436 },
}

function X.simLoot()
    local name, payload = "SimHunter", "I:2:|Hitem:2447::::::::1:::::::|h[Peacebloom]|h"
    local w = byKey[canon(name)]
    if w and w.sim then
        handleAddonMessage(name, payload)
    else
        showLootMessage(name, payload, true)
    end
end

-- health percent, feigning, in combat for one fake friend at second t of the script
function X.simState(name, t)
    if name == "SimHunter" then
        local pct
        if t < 5 then
            pct = 100
        elseif t <= 10 then
            pct = 100 - (t - 4) * 13                 -- falls to 22%: the low health alert
        elseif t <= 14 then
            pct = 22 - (t - 10)
        elseif t <= 23 then
            pct = 18                                 -- t 15 to 22: Feign Death (no alarm), then it ends (no second alarm)
        else
            pct = math.min(100, 18 + (t - 23) * 8)   -- heals up
        end
        return pct, t >= 15 and t <= 22, t >= 5 and t < 24
    elseif name == "SimMage" then
        return (t >= 12 and t <= 18) and 55 or 100, false, t >= 10 and t <= 20
    end
    -- SimWarrior: fights, dies at 30, is back up at 42
    local pct
    if t < 30 then
        pct = 100
    elseif t < 42 then
        pct = 0
    else
        pct = math.min(100, 40 + (t - 42) * 5)
    end
    return pct, false, t >= 20 and t < 30
end

function X.simStep()
    local t = X.simT % X.SIM_PERIOD
    X.simT = X.simT + 1
    local any = false
    for _, f in ipairs(X.SIM_FRIENDS) do
        if byKey[canon(f.name)] then
            any = true
            local pct, feigning, combat = X.simState(f.name, t)
            handleAddonMessage(f.name, string.format("H:%d:%d:%d:%s", math.floor(f.max * pct / 100), f.max, feigning and 1 or 0, f.zone))
            if t % 3 == 0 then
                -- walks slowly on its own map
                handleAddonMessage(f.name, string.format("L:%d:%.4f:%.4f", f.map, 0.40 + 0.002 * t, 0.60 - 0.001 * t))
            end
            handleAddonMessage(f.name, combat and "C:1" or "C:0")
            local mobs = ""
            if combat then
                if f.name == "SimHunter" then
                    mobs = "Black Wolf, Forest Spider"
                elseif f.name == "SimMage" then
                    mobs = "Razormane Scout"
                else
                    mobs = "Kobold Miner, Kobold Geomancer"
                end
            end
            handleAddonMessage(f.name, "E:" .. mobs)
        end
    end
    if any and t == 8 then
        X.simLoot()
    end
    if not any then
        X.simStop(true)
    end
end

function X.simStart()
    if X.simTicker then
        return
    end
    for _, f in ipairs(X.SIM_FRIENDS) do
        if byKey[canon(f.name)] then
            printMessage("Test mode cannot start while you are already watching " .. X.displayName(f.name) .. ". Stop watching that player first.")
            return
        end
    end
    for _, f in ipairs(X.SIM_FRIENDS) do
        X.simKeys[canon(f.name)] = true
    end
    for _, f in ipairs(X.SIM_FRIENDS) do
        local w = addWatch(f.name, true, true, true)
        if w then
            w.sim = true
        end
    end
    layoutRows()
    showFrame()
    X.simT = 0
    X.simTicker = CompatNewTicker(1, X.simStep)
    printMessage("Test mode ON: SimHunter, SimMage and SimWarrior play a 60 second script, including simulated combat mob names and loot. Hover their bars to see names while in combat. SimHunter drops to low health, feigns death (no alarm), then heals. SimWarrior dies and comes back. Open the world map to see the pins. Stop with /gth sim off.")
end

function X.simStop(silent)
    if X.simTicker then
        X.simTicker:Cancel()
        X.simTicker = nil
    end
    for i = #watchers, 1, -1 do
        if watchers[i].sim then
            removeWatch(watchers[i], true, i, true)
        end
    end
    wipe(X.simKeys)
    saveWatch()
    layoutRows()
    X.updateMapPins()
    if not silent then
        printMessage("Test mode off.")
    end
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:RegisterEvent("CHAT_MSG_SYSTEM")
frame:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName ~= "GTFriendsHealthMonitor" then
            return
        end

        if type(GTFriendsHealthMonitorCharDB) ~= "table" then
            -- first load of this character: start from a copy of the old account-wide GTHealth settings, if any
            local function copy(value)
                if type(value) ~= "table" then
                    return value
                end
                local result = {}
                for k, v in pairs(value) do
                    result[k] = copy(v)
                end
                return result
            end
            GTFriendsHealthMonitorCharDB = type(GTHealthDB) == "table" and copy(GTHealthDB) or {}
        end
        if type(GTFriendsHealthMonitorCharDB.allowed) ~= "table" then
            GTFriendsHealthMonitorCharDB.allowed = {}
        end
        do   -- saved choices used "BreakingGlass.ogg"; the shared GatherTimes asset has a space in its name
            local old, new = "BreakingGlass.ogg", "breaking glass.ogg"
            local saved = GTFriendsHealthMonitorCharDB
            for _, key in ipairs({ "sound", "warnSound" }) do
                if saved[key] == old then
                    saved[key] = new
                end
            end
            if type(saved.perPlayer) == "table" then
                for _, pref in pairs(saved.perPlayer) do
                    if type(pref) == "table" and pref.sound == old then
                        pref.sound = new
                    end
                end
            end
        end
        if type(GTFriendsHealthMonitorCharDB.perPlayer) ~= "table" then
            GTFriendsHealthMonitorCharDB.perPlayer = {}
        else
            for key, pref in pairs(GTFriendsHealthMonitorCharDB.perPlayer) do
                if type(key) ~= "string" or type(pref) ~= "table" then
                    GTFriendsHealthMonitorCharDB.perPlayer[key] = nil
                else
                    if pref.alert ~= nil and not (type(pref.alert) == "number" and pref.alert >= 0 and pref.alert <= 100) then
                        pref.alert = nil
                    end
                    if pref.sound ~= nil and type(pref.sound) ~= "string" then
                        pref.sound = nil
                    end
                    if pref.sound ~= nil then
                        local validSound = false
                        for _, value in ipairs(SOUND_CHOICES) do
                            if value == pref.sound then
                                validSound = true
                                break
                            end
                        end
                        if not validSound then
                            pref.sound = nil
                        end
                    end
                    if pref.mute ~= true then
                        pref.mute = nil
                    end
                    if pref.alert == nil and pref.sound == nil and pref.mute == nil then
                        GTFriendsHealthMonitorCharDB.perPlayer[key] = nil
                    end
                end
            end
        end
        -- settings: fill in defaults and force every value into its valid range
        local db = GTFriendsHealthMonitorCharDB
        local function finite(value)
            return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
        end
        local validPoint = { TOPLEFT=true, TOPRIGHT=true, BOTTOMLEFT=true, BOTTOMRIGHT=true,
            TOP=true, BOTTOM=true, LEFT=true, RIGHT=true, CENTER=true }
        if type(db.settingsPos) == "table" then
            if not (finite(db.settingsPos[1]) and finite(db.settingsPos[2])) then db.settingsPos = nil end
        elseif db.settingsPos ~= nil then
            db.settingsPos = nil
        end
        if type(db.pos) == "table" then
            if not (type(db.pos[1]) == "string" and validPoint[db.pos[1]]
                and type(db.pos[2]) == "string" and validPoint[db.pos[2]]
                and finite(db.pos[3]) and finite(db.pos[4])) then db.pos = nil end
        elseif db.pos ~= nil then
            db.pos = nil
        end
        if type(db.lastPositions) ~= "table" then
            db.lastPositions = {}
        else
            for key, position in pairs(db.lastPositions) do
                local mapID = type(position) == "table" and position.mapID
                local x = type(position) == "table" and position.x
                local y = type(position) == "table" and position.y
                local savedAt = type(position) == "table" and position.savedAt
                if type(key) ~= "string" or key == "" or type(position) ~= "table"
                    or not finite(mapID) or mapID < 1 or mapID > 100000 or mapID ~= math.floor(mapID)
                    or not finite(x) or x < 0 or x > 1
                    or not finite(y) or y < 0 or y > 1
                    or not finite(savedAt) or savedAt <= 0 then
                    db.lastPositions[key] = nil
                end
            end
        end
        for _, d in ipairs({                                       -- key, default, min, max, step
            { "alert", DEFAULT_ALERT, 0, 100, 1 },                   -- low health alert (percent)
            { "repeatEvery", 10, 0, 60, 1 },                         -- repeat the warning every 10 s while he stays low
            { "warnAt", 40, 0, 90, 1 },                              -- early warning: soft sound at 40%
            { "predictSecs", 5, 2, 15, 1 },
            { "soundGap", 0, 0, 10, 1 },
            { "feignAlarmAt", 70, 20, 100, 5 },                      -- Feign Death at or below this health: alarm
            { "posInterval", 5, 3, 10, 1 },                          -- seconds between position messages while the watcher has the map open
        }) do
            local value = db[d[1]]
            if finite(value) then
                db[d[1]] = math.max(d[3], math.min(d[4], math.floor(value / d[5] + 0.5) * d[5]))
            else
                db[d[1]] = d[2]
            end
        end
        for key, default in pairs({
            voice = true, flash = true,                              -- the alert is spoken, red pulse on screen
            autoAllow = true, autoWatch = true,                      -- friends with the add-on are allowed and watched automatically
            shareCombat = true, combatNotice = false,
            mapPins = true, sharePosition = false, shareLoot = false, -- map positions and loot messages are opt-in
            shortNames = false,
            groupAlerts = false, pulseNames = false, groupRepeat = false, predict = false,
            feignAlarm = true, offlineWarn = true, deathChat = true,
            locked = false, dnd = false,
        }) do
            if type(db[key]) ~= "boolean" then
                db[key] = default
            end
        end
        for _, key in ipairs({ "autoBlock", "autoIgnore" }) do     -- revoked by hand: never auto allowed; removed by hand: never auto watched
            if type(db[key]) ~= "table" then
                db[key] = {}
            end
        end
        -- player keys saved by older versions were lower-cased for Latin-1 only: lower-case them again with the
        -- current rules (Cyrillic, Greek, Latin Extended-A), so removed / revoked / per-player settings still match
        for _, key in ipairs({ "autoBlock", "autoIgnore", "perPlayer" }) do
            local list, renamed = db[key], {}
            if type(list) == "table" then
                for oldKey, value in pairs(list) do
                    if type(oldKey) == "string" and lower(oldKey) ~= oldKey then
                        renamed[#renamed + 1] = oldKey
                    end
                end
                for _, oldKey in ipairs(renamed) do
                    local newKey = lower(oldKey)
                    if list[newKey] == nil then
                        list[newKey] = list[oldKey]
                    end
                    list[oldKey] = nil
                end
            end
        end
        if type(db.warnSound) ~= "string" then
            db.warnSound = "Bell.ogg"
        end
        local knownSound = false
        for _, value in ipairs(SOUND_CHOICES) do
            if value == db.sound then
                knownSound = true
            end
        end
        if not knownSound then
            db.sound = DEFAULT_SOUND
        end
        local validDisplay = { both = true, total = true, percent = true, ping = true, both_ping = true, total_ping = true, percent_ping = true }
        if not validDisplay[db.display] then
            db.display = "both"
        end
        if not finite(db.scale) or db.scale < 0.5 or db.scale > 2 then
            db.scale = 1
        end
        if not finite(db.dndUntil) or db.dndUntil < 0 then
            db.dndUntil = nil
        end

        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)
        elseif RegisterAddonMessagePrefix then
            pcall(RegisterAddonMessagePrefix, PREFIX)
        end
        -- position has its own timer, so the chosen interval is kept exactly (not rounded to the 0.5 s main tick)
        CompatNewTicker(X.POSITION_TICK, function()
            local now = GetTime()
            for key, sub in pairs(subs) do
                if now > sub.expires then
                    subs[key] = nil
                else
                    X.sendPosition(sub, now, false)
                end
            end
        end)
        local last = GetTime()
        CompatNewTicker(TICK, function()
            local now = GetTime()
            local step = now - last                      -- the real time, not a fixed TICK: a low frame rate delays the ticker
            last = now
            if step <= 0 or step > 30 then
                step = TICK
            end
            onTick(step)
        end)
        SLASH_GTFRIENDSHEALTHMONITOR1 = "/gth"
        SLASH_GTFRIENDSHEALTHMONITOR2 = "/gthm"            -- always ours, even if the old GTHealth also claims /gth
        SlashCmdList.GTFRIENDSHEALTHMONITOR = function(text)
            local command, argument = (text or ""):match("^%s*(%S+)%s*(.-)%s*$")
            handleCommand(command, argument)
        end
        buildNotFoundPattern()
        if frame.RegisterUnitEvent then
            pcall(frame.RegisterUnitEvent, frame, "UNIT_AURA", "player")   -- Feign Death on me: tell my watchers at once
        else
            pcall(frame.RegisterEvent, frame, "UNIT_AURA")
        end
        pcall(frame.RegisterEvent, frame, "PLAYER_REGEN_DISABLED")           -- I entered combat
        pcall(frame.RegisterEvent, frame, "PLAYER_REGEN_ENABLED")            -- I left combat
        X.updateLootEvent()
        for _, name in ipairs({ "FRIENDLIST_UPDATE", "BN_FRIEND_ACCOUNT_ONLINE", "BN_FRIEND_ACCOUNT_OFFLINE", "BN_FRIEND_INFO_CHANGED" }) do
            pcall(frame.RegisterEvent, frame, name)
        end
        frame:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        -- the realm name is known now: bring the saved names (older versions) into the one canonical form
        local isLoaded = (C_AddOns and C_AddOns.IsAddOnLoaded) or IsAddOnLoaded
        if isLoaded and isLoaded("GTHealth") then
            printMessage("|cffff4040Warning:|r the old GTHealth add-on is also loaded. Both use the \"GTHealth\" message prefix and the /gth command, so they answer each other's messages and fight over /gth. Disable GTHealth; use /gthm for this add-on meanwhile.")
        end
        local migrated = {}
        for _, name in pairs(GTFriendsHealthMonitorCharDB.allowed) do
            if type(name) == "string" and name ~= "" then
                migrated[canon(name)] = name
            end
        end
        GTFriendsHealthMonitorCharDB.allowed = migrated
        autoStatus()
        X.hookWorldMap()

        -- keep watching the same players after a reload / relog (old GTHealth saved a single name)
        local saved = GTFriendsHealthMonitorCharDB.watch
        if type(saved) == "string" then
            saved = { saved }
        end
        if type(saved) == "table" then
            local restored = false
            for _, name in ipairs(saved) do
                if type(name) == "string" and name ~= "" and not isSelf(name) then
                    if addWatch(name, true, nil, true) then
                        restored = true
                    end
                end
            end
            if restored then
                saveWatch()
                layoutRows()
            end
        end
    elseif event == "PLAYER_REGEN_DISABLED" then
        X.onMyCombat(true)
    elseif event == "PLAYER_REGEN_ENABLED" then
        X.onMyCombat(false)
    elseif event == "UNIT_AURA" then
        if (...) == "player" then
            -- many aura events come in a burst: one check, a moment later, and only when somebody watches me
            X.feignDirty = true
            if next(subs) ~= nil and not X.auraPending then
                X.auraPending = true
                C_Timer.After(0.2, X.auraFlush)
            end
        end
    elseif event == "FRIENDLIST_UPDATE" or event:find("^BN_FRIEND") then
        autoDirty = true
        friendsDirty = true
    elseif event == "CHAT_MSG_LOOT" then
        local message = ...
        shareLootMessage(message, (select(12, ...)))
    elseif event == "CHAT_MSG_ADDON" then
        local prefix, message, channel, sender = ...
        if prefix ~= PREFIX or channel ~= "WHISPER" or not sender or type(message) ~= "string" then
            return
        end
        handleAddonMessage(sender, message)
    elseif event == "CHAT_MSG_SYSTEM" then
        -- the game says the player we just whispered is not online: tell the user instead of waiting for nothing
        local message = ...
        -- only a whisper we just sent can come back as "not found": skip the pattern match otherwise
        local name = notFoundPattern and GetTime() - lastWhisperAt < 3 and type(message) == "string" and message:match(notFoundPattern)
        if name then
            local key = canon(name)
            local sentAt = recentTargets[key]
            if sentAt and GetTime() - sentAt < 3 then
                local w = byKey[key]
                local st = friendState[key]
                if st and not st.hasAddon then                  -- a friend we cannot reach (other realm / faction): ask rarely
                    st.pingCount = math.max(st.pingCount or 1, #X.REPING_STEPS)
                end
                if w then
                    if w.state ~= "offline" then
                        X.offlineNotice(w, "went offline")
                        printMessage(X.displayName(w.name) .. " is offline or does not exist - GTFriendsHealthMonitor needs both players online.")
                    end
                    w.state = "offline"
                    w.nextRenew = GetTime() + OFFLINE_RENEW
                    w.combat, w.combatMobs, w.combatSeen = nil, nil, nil
                    renderEntry(w)
                    X.refreshTipFor(w)
                elseif not subs[key] then
                    printMessage(X.displayName(name) .. " is offline or does not exist - GTFriendsHealthMonitor needs both players online.")
                end
                subs[key] = nil                          -- a watcher that went offline is dropped
            end
        end
    end
end)

-- live ping: every PING_INTERVAL seconds each watched player who runs GTFriendsHealthMonitor gets one "X"; the answer "Y" gives the round trip
-- is the ping on the bars (display modes "ping" and "... + ping")?
function X.pingInBar()
    local mode = GTFriendsHealthMonitorCharDB.display or "both"
    return mode == "ping" or mode:sub(-5) == "_ping"
end

-- a ping is only measured when somebody can see it: it is on the bars, or the mouse is on that bar
function X.pingWanted(w, now)
    if X.pingInBar() then
        return true
    end
    if X.hoverRow and X.hoverRow.entry == w then
        w.pingWantedUntil = now + X.PING_HOVER
    end
    return w.pingWantedUntil ~= nil and now < w.pingWantedUntil
end

local function pingWatchers(now)
    for _, w in ipairs(watchers) do
        if w.pingAt and now - w.pingAt > PING_TIMEOUT then
            w.pingAt = nil
            w.ping = nil
            renderEntry(w)
            X.refreshTipFor(w)
        end
        if w.state == "ok" and w.last and not w.legacy and not w.pingAt and (not w.nextPing or now >= w.nextPing)
            and X.pingWanted(w, now) then
            w.pingAt = now
            w.nextPing = now + PING_INTERVAL
            sendMessage(w.name, "X")
        end
    end
end

-- The periodic work: friend scans, pushes to watchers, watch renewals, alert repeats and pruning of the
-- throttle tables. It runs every TICK seconds, not every frame, so an idle addon costs almost nothing.
onTick = function(elapsed)
    if not GTFriendsHealthMonitorCharDB then
        return
    end
    X.drainSend()
    autoElapsed = autoElapsed + elapsed
    if autoElapsed >= SCAN_INTERVAL then
        autoElapsed, autoDirty = 0, false
        friendsDirty = true                              -- reread the current list; the game updates it via friend-list events
        autoDirty = true                                 -- scan shortly after invalidating the friend cache, not on this tick
    elseif autoDirty and autoElapsed >= 2 then           -- the friend list changed: scan soon, not at once
        autoElapsed, autoDirty = 0, false
        scanFriends()
    end

    local now = GetTime()
    pushAll(now)
    if X.updateMapPins and WorldMapFrame and WorldMapFrame:IsShown() then
        X.updateMapPins()                                -- keeps friends moving on the open world map
    end
    if #watchers > 0 then
        updateWatchers(now)
        pingWatchers(now)
        X.notifyMapOpen(now)
    end
    if X.updateDndTitle then
        X.updateDndTitle()
    end
    if widthDirty then
        fitWidth()
    end

    if now - lastPrune >= 60 then                       -- forget old throttle entries, so the tables stay small
        lastPrune = now
        for _, tbl in ipairs({ lastRequest, lastNotice, lastReply }) do
            for key, at in pairs(tbl) do
                if now - at > 300 then
                    tbl[key] = nil
                end
            end
        end
        for key, at in pairs(recentTargets) do
            if now - at > 10 then
                recentTargets[key] = nil
            end
        end
    end
end

-- Other addons open and close this window through this table (GatherTimes' GTH button).
_G.GTFriendsHealthMonitor = {
    ToggleWindow = function()
        if statusFrame and statusFrame:IsShown() then
            GTFriendsHealthMonitorCharDB.shown = false     -- same as the X: stays hidden until asked
            statusFrame:Hide()
        else
            showFrame()
        end
    end,
}
