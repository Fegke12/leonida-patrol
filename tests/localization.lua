local create = dofile("localization/translator.lua")
local catalog = dofile("localization/catalog.lua")
local check = dofile("tests/check.lua")
check(create, catalog)
