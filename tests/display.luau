local create = require("../localization/display")
local d = create({Call = "Вызов", ["Call accepted"] = "Вызов принят", Back = "Назад"},
    {Call = {"Call accepted", "Call"}, Back = {"Back"}})
assert(d.text("Call accepted: #42") == "Вызов принят: #42")
assert(d.text("Callsign ABC / Call #5") == "Callsign ABC / Вызов #5")
assert(d.text("Call_1") == "Call_1")
assert(d.text("Иван 25%") == "Иван 25%")
local items = {"Back", {text="Call", enabled=false, id="Call"}, 17}
local out = d.rows(items)
assert(items[2].text == "Call" and out[2].id == "Call" and not out[2].enabled)
assert(out[1] == "Назад" and out[2].text == "Вызов" and out[3] == 17)
for n=1,1025 do assert(d.text("Call " .. n) == "Вызов " .. n) end
print("Display checks passed")
