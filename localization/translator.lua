-- Inject the catalog so module loading stays independent of the game host.
local token = "{([A-Za-z_][A-Za-z_0-9]*)}"

local function signature(value, id)
    assert(type(value) == "string" and value:find("%S"), id)
    assert(utf8.len(value), "Invalid UTF-8: " .. id)
    assert(not value:find(string.char(0), 1, true), "Embedded NUL: " .. id)
    assert(not value:find("�", 1, true), "Replacement character: " .. id)
    local names = {}
    local rest = value:gsub(token, function(name)
        table.insert(names, name)
        return ""
    end)
    assert(not rest:find("[{}]"), id)
    table.sort(names)
    return table.concat(names, ",")
end

return function(catalog, language)
    local selected = {}
    local dynamic = {}
    for id, row in pairs(catalog) do
        local params = signature(row.en, id)
        assert(params == signature(row.ru, id), "Placeholder mismatch: " .. id)
        selected[id] = language == "ru" and row.ru or row.en
        dynamic[id] = params ~= ""
    end
    return function(id, values)
        local message = selected[id]
        if not message then return "[" .. id .. "]" end
        if not dynamic[id] or not values then return message end
        return (message:gsub(token, function(name)
            local value = values[name]
            if value ~= nil then return tostring(value) end
            return nil
        end))
    end
end
