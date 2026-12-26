return function(create, catalog)
    local ru = create(catalog, "ru")
    local en = create(catalog, "en")
    local fallback = create(catalog, "unknown")
    local count = 0
    for id, row in pairs(catalog) do
        assert(ru(id) == row.ru and en(id) == row.en and fallback(id) == row.en)
        count = count + 1
    end
    assert(count > 0)
    assert(ru("hud.duty") == "На службе")
    assert(ru("document.name", {name="Ёж %1 {name}"}) == "Имя: Ёж %1 {name}")
    assert(en("vehicle.plate", {plate=0}) == "Plate: 0")
    assert(ru("hint.accept", {}):find("{key}", 1, true))
    assert(en("unknown") == "[unknown]")
    for _, bad in ipairs({"", " ", "{oops}", "{key", "{key}{key}"}) do
        assert(not pcall(create, {test={en="{key}", ru=bad}}, "ru"))
    end
    assert(not pcall(create, {test={en="OK"}}, "en"))
    local reordered = create({test={en="{a} {b}", ru="{b} {a}"}}, "ru")
    assert(reordered("test", {a=1, b=2}) == "2 1")
    local alphabet = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя"
    assert(utf8.len(alphabet) == 66)
    assert(ru("document.name", {name=alphabet}) == "Имя: " .. alphabet)
    for _, broken in ipairs({string.char(208), "А" .. string.char(0) .. "Б", "�"}) do
        assert(not pcall(create, {test={en="OK", ru=broken}}, "ru"))
        assert(not pcall(create, {test={en=broken, ru="Да"}}, "en"))
    end
    print("Localization checks passed for " .. count .. " prototype entries")
end
