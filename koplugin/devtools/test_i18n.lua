-- luajit test_i18n.lua (same dependencies as test_ui_smoke.lua)
local dir = arg[0]:match("^(.*)/[^/]*$") or "."
package.path = dir .. "/stubs/?.lua;" .. dir .. "/../kanki.koplugin/?.lua;" .. package.path
require("koreader_stubs")
local system = "zh_CN"
G_reader_settings.readSetting = function(_, key)
    if key == "language" then return system end
end
local I18n = require("kanki/i18n")
local App = require("kanki/app")
local Settings = require("kanki/settings")
local Reviewer = require("kanki/reviewer")
local main = App:mainMenuTable().sub_item_table
assert(main[1].text_func() == "牌组" and main[5].text_func() == "设置")
local function choose(code)
    local index
    for i, choice in ipairs(I18n.options()) do
        if choice.code == code then index = i end
    end
    assert(index, code)
    local options = main[5].sub_item_table_func()[1].sub_item_table
    local closed = false
    options[index].callback({ closeMenu = function() closed = true end })
    assert(closed and options[index].checked_func())
end
local r = setmetatable({
    screen_w = 1264, side_pad = 8, gap = 10, bottom_h = 150, bottom_total_h = 170,
    card = { buttons = { {rating=1, label="Again", interval="<1m"},
                         {rating=3, label="Good", interval="1d"} } },
}, { __index = Reviewer })
r:_ratingBar()
for i, label in ipairs({"重来", "困难", "良好", "简单"}) do
    assert(r.rating_buttons[i].label == label)
end
assert(r.rating_buttons[1].sublabel == "<1 分" and r.rating_buttons[3].sublabel == "1 天")
assert(I18n.interval("2.5mo") == "2.5 个月" and I18n.interval("custom") == "custom")
assert(I18n.translate("not in catalog") == "not in catalog")
local button = {width=120, setText=function(self, value, width)
    assert(width == self.width)
    self.text = value
end}
App.decklist = {header={sync_button=button}}
choose("en")
assert(button.text == "Sync" and Settings:get("language") == "en")
assert(main[1].text_func() == "Decks" and main[5].text_func() == "Settings")
r:_ratingBar()
assert(r.rating_buttons[1].label == "Again" and r.rating_buttons[3].sublabel == "1d")
system = "en"
choose("zh_CN")
assert(button.text == "同步" and main[1].text_func() == "牌组" and system == "en")
choose("auto")
assert(main[1].text_func() == "Decks")
system = "zh-Hans"
assert(main[1].text_func() == "牌组")
system = "zh_TW"
assert(I18n.language() ~= "zh_CN")
assert(r.card.buttons[1].label == "Again" and r.card.buttons[1].interval == "<1m")
print("Language switching, rating labels and intervals OK")
