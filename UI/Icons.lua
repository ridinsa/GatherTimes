-- Icons.lua : the icon font (Tabler icons, outline style, MIT licence: Media\Fonts\LICENSE-tabler-icons.txt).
-- Media\Fonts\tabler-icons-outline-subset.ttf holds only the glyphs in GT.ICONS, so the file stays small.
-- To add an icon: take its code point from tabler-icons-outline.css in the Tabler package, add it to the subset
-- (pyftsubset ... --unicodes=U+XXXX) and add one line below with its UTF-8 bytes.
-- Usage: GT.SetIcon(fontString, "volume", "Sound", 13)   -- the text is the fallback if the font does not load.
local _, GT = ...

local ICON_FONT = "Interface\\AddOns\\GatherTimes\\Media\\Fonts\\tabler-icons-outline-subset.ttf"

-- On: the bar uses the icons. Off: the bar uses its text labels (x, ^, Sound / Muted, < >).
GT.ICON_FONT_ENABLED = true

GT.ICONS = {
    ["chevron-left"]  = "\238\169\160",   -- U+EA60
    ["chevron-right"] = "\238\169\161",   -- U+EA61
    ["maximize"]      = "\238\171\170",   -- U+EAEA
    ["volume"]        = "\238\173\145",   -- U+EB51
    ["x"]             = "\238\173\149",   -- U+EB55
}

-- every icon label, so they can be set again after login (see GT.RefreshIcons)
local registry = {}

function GT.SetIcon(fs, name, fallback, size)
    if not fs then return end
    registry[fs] = { name = name, fallback = fallback, size = size }
    local glyph = GT.ICON_FONT_ENABLED and GT.ICONS[name] or nil
    if glyph and fs._iconFont == nil then
        local px = size or 13
        local ok = fs:SetFont(ICON_FONT, px, "")
        fs._iconFont = (ok ~= false) and fs:GetFont() ~= nil   -- false when the font could not be loaded: the text is used
        -- GT.FitText (run by the buttons on resize and skin changes) sets the label back to fitFont: keep the icon font there
        fs.fitFont, fs.fitSize, fs.fitFlags = ICON_FONT, px, ""
    end
    fs:SetText((glyph and fs._iconFont) and glyph or (fallback or ""))
end

-- Sets the font of every icon label again. On a first login WoW can draw the icon codes as boxes until the font has
-- been applied once more; setting it again after login gives the same result as a /reload.
function GT.RefreshIcons()
    for fs, e in pairs(registry) do
        fs._iconFont = nil
        GT.SetIcon(fs, e.name, e.fallback, e.size)
    end
end

local loginFrame = CreateFrame("Frame")
loginFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
loginFrame:SetScript("OnEvent", function()
    for _, delay in ipairs({ 0.5, 2, 5 }) do
        C_Timer.After(delay, GT.RefreshIcons)
    end
end)
