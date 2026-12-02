local scriptDir = arg and arg[0] and arg[0]:match("^(.*[\\\\/])") or ""
local root = scriptDir or ""
if root ~= "" then
    local f = io.open(root .. "Locales\\Locales.lua", "r")
    if f then f:close()
    else root = root .. "..\\"
    end
else root = "..\\"
end

local GT = {}
local codes = { "deDE", "frFR", "itIT", "koKR", "jaJP", "ruRU", "zhCN", "ptBR", "esES", "idID", "suID" }

local function loadFile(path)
    local chunk, err = loadfile(path)
    if not chunk then error(err, 2) end
    chunk("GatherTimes", GT)
end

loadFile(root .. "Locales\\Locales.lua")
for _, code in ipairs(codes) do loadFile(root .. "Locales\\" .. code .. ".lua") end
for _, code in ipairs(codes) do loadFile(root .. "Locales\\" .. code .. "_help.lua") end
loadFile(root .. "Locales\\Coverage.lua")
loadFile(root .. "Locales\\Missing.lua")
loadFile(root .. "Locales\\XPExtra.lua")
loadFile(root .. "Locales\\GatherExtra.lua")
loadFile(root .. "Locales\\Nodes.lua")

print("Locale|Total|Direct|Missing|Coverage")
local stats = GT.CoverageStats()
for _, row in ipairs(stats) do
    print(string.format("%s|%d|%d|%d|%.2f%%", row.code, row.total, row.translated, row.missing, row.coverage))
end

print("Help|Start|Panels|Tips|HUD|Cmds|Credits")
for _, code in ipairs(codes) do
    local h = GT.helpText and GT.helpText[code]
    local ok = type(h) == "table"
    print(string.format("%s|%s|%s|%s|%s|%s|%s",
        code,
        ok and h.start and "yes" or "no",
        ok and h.panels and "yes" or "no",
        ok and h.tips and "yes" or "no",
        ok and h.hud and "yes" or "no",
        ok and h.cmds and "yes" or "no",
        ok and h.credits and "yes" or "no"))
end

local audit = GT.LocaleAudit()
if #audit == 0 then
    print("Formatting audit|passed")
else
    print("Formatting audit|failed")
    for _, line in ipairs(audit) do print(line) end
    local function FormatTokens(fmt)
        local tokens, i = {}, 1
        while i <= #fmt do
            if fmt:sub(i, i + 1) == "%%" then tokens[#tokens + 1] = "%%"; i = i + 2
            elseif fmt:sub(i, i) == "%" then
                local token = fmt:sub(i):match("^%%[-+0]*%d*%.?%d*[cdiouxXeEfgGqs]")
                if token then tokens[#tokens + 1] = token; i = i + #token
                else i = i + 1 end
            else i = i + 1 end
        end
        return tokens
    end
    for _, code in ipairs(codes) do
        local t = GT.locales[code]
        if type(t) == "table" then
            for key, value in pairs(t) do
                if type(key) == "string" and type(value) == "string" then
                    local a, b = FormatTokens(key), FormatTokens(value)
                    if #a ~= #b then print("Mismatch|" .. code .. "|" .. key .. "|" .. value) end
                    if #a == #b then
                        for i = 1, #a do
                            if a[i] ~= b[i] then print("Mismatch|" .. code .. "|" .. key .. "|" .. value); break end
                        end
                    end
                end
            end
        end
    end
    os.exit(1)
end
