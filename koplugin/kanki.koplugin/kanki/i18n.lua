-- Private, data-only catalogs. KOReader's gettext is shared by the entire process.
local gettext = require("gettext")
local JSON = require("kanki/json")
local I18n = {}
local catalogs, aliases, codes = {}, {}, {}

local function normalize(code)
    return tostring(code or ""):lower():gsub("-", "_"):match("^[a-z0-9_]+") or ""
end

local function slots(text)
    local list = {}
    for token in text:gmatch("%%[0-9]+") do list[#list + 1] = token end
    table.sort(list)
    return table.concat(list)
end

local function validList(values, size)
    if type(values) ~= "table" or #values ~= size then return false end
    for _, v in ipairs(values) do
        if type(v) ~= "string" or v == "" then return false end
    end
    return true
end

local function readCatalog(path)
    local file = io.open(path, "rb")
    if not file then return end
    local data = file:read("*a")
    file:close()
    local cat = JSON.decode(data)
    if type(cat) ~= "table" or type(cat.name) ~= "string" or cat.name == ""
        or type(cat.messages) ~= "table" then return end
    for key, value in pairs(cat.messages) do
        if type(key) ~= "string" or type(value) ~= "string" or value == ""
            or slots(value) ~= slots(key) then cat.messages[key] = nil end
    end
    if not validList(cat.weekdays, 7) then cat.weekdays = nil end
    if not validList(cat.months, 12) then cat.months = nil end
    if type(cat.intervals) ~= "table" then cat.intervals = {} end
    if type(cat.aliases) ~= "table" then cat.aliases = {} end
    return cat
end

-- PluginLoader temporarily prepends the plugin directory before loading _meta.lua
-- and main.lua. Capture it here, before the first plugin instance has a path.
local function discover()
    local path = package.searchpath("kanki/i18n", package.path)
    local root = path and path:match("^(.*)/kanki/i18n%.lua$")
    if not root then return end
    local dir = root .. "/locales"
    local ok, lfs = pcall(require, "libs/libkoreader-lfs")
    if not ok then lfs = require("lfs") end -- standalone desktop tools
    if lfs.attributes(dir, "mode") ~= "directory" then return end
    local files = {}
    for file in lfs.dir(dir) do
        if file:match("^[a-zA-Z][a-zA-Z0-9_-]*%.json$") then files[#files + 1] = file end
    end
    table.sort(files)
    for _, file in ipairs(files) do
        local code = file:sub(1, -6)
        local key = normalize(code)
        local loaded, cat = pcall(readCatalog, dir .. "/" .. file)
        if loaded and cat and key ~= "auto" and key ~= "en" and not aliases[key] then
            codes[#codes + 1] = code
            catalogs[code], aliases[key] = cat, code
        end
    end
    -- Exact file names win over aliases, independently of directory order.
    for _, code in ipairs(codes) do
        for _, alias in ipairs(catalogs[code].aliases) do
            local key = normalize(alias)
            if key ~= "" and not aliases[key] then aliases[key] = code end
        end
    end
end

discover()

function I18n.preference()
    if not G_reader_settings then return "auto" end
    local value = require("kanki/settings"):get("language")
    return (value == "en" or catalogs[value]) and value or "auto"
end

function I18n.language()
    local pref = I18n.preference()
    if pref ~= "auto" then return pref end
    local key = normalize(G_reader_settings and G_reader_settings:readSetting("language"))
    -- Only a real base catalog (e.g. fr.json) covers other regions.
    -- A "zh" alias for zh_CN must never capture zh_TW.
    local base = key:match("^([a-z]+)_")
    return aliases[key] or (catalogs[base] and base) or "auto"
end

function I18n.options()
    local items = { { code = "auto", name = I18n.translate("Follow KOReader") } }
    for _, code in ipairs(codes) do
        items[#items + 1] = { code = code, name = catalogs[code].name }
    end
    items[#items + 1] = { code = "en", name = "English" }
    return items
end

function I18n.translate(msg)
    local lang = I18n.language()
    local cat = catalogs[lang]
    if cat and cat.messages[msg] then return cat.messages[msg] end
    if lang == "auto" or (cat and I18n.preference() == "auto") then return gettext(msg) end
    return msg
end

function I18n.calendar()
    local cat = catalogs[I18n.language()]
    if cat then return cat.weekdays, cat.months end
end

function I18n.interval(value)
    local cat = catalogs[I18n.language()]
    if not cat then return value end
    local amount, unit = value:match("^([<~]?%d+%.?%d*)%s*(%a+)$")
    local format = cat.intervals[unit]
    if type(format) ~= "string" or slots(format) ~= "%1" then return value end
    return (format:gsub("%%1", amount))
end

return I18n
