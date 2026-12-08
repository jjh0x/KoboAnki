-- The UI language belongs to this plugin, never to the collection or KOReader.
local gettext = require("gettext")
local zh = require("kanki/zh_CN")
local I18n = {}

function I18n.preference()
    if not G_reader_settings then return "auto" end -- standalone tools
    local value = require("kanki/settings"):get("language")
    if value == "en" or value == "zh_CN" then return value end
    return "auto"
end

function I18n.language()
    local pref = I18n.preference()
    if pref ~= "auto" then return pref end
    local lang = G_reader_settings and G_reader_settings:readSetting("language")
    lang = tostring(lang or ""):lower():gsub("-", "_")
    if lang == "zh" or lang == "zh_cn" or lang == "zh_sg" or lang:match("^zh_hans") then
        return "zh_CN"
    end
    return "auto"
end

function I18n.translate(msg)
    local lang = I18n.language()
    if lang == "zh_CN" then return zh[msg] or msg end
    if lang == "en" then return msg end
    return gettext(msg)
end

-- Only translate the display value. Never change the server's rating or interval.
local units = { s = "秒", m = "分", h = "小时", d = "天", mo = "个月", y = "年" }
function I18n.interval(value)
    if I18n.language() ~= "zh_CN" then return value end
    local amount, unit = value:match("^([<~]?%d+%.?%d*)%s*(%a+)$")
    if not units[unit] then return value end
    return amount .. " " .. units[unit]
end

return I18n
