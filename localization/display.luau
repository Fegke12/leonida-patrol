-- Display boundary for legacy strings assembled before the UI receives them.
-- Exact entries and prefix buckets are prepared offline. Never rewrite game state.
return function(exact, buckets, composed)
    local cache, count = {}, 0

    -- Local review queue only. Never log or persist rendered names or plates.
    local review = {}
    local function remember(text, result)
        if count >= 512 then
            cache, count = {}, 0
        end
        cache[text], count = result, count + 1
        if result:find("%a%a%a+%s+%a%a%a+") and not table.find(review, result) then
            table.insert(review, 1, result)
            if #review > 12 then table.remove(review) end
        end
        return result
    end

    local function translate(text)
        if type(text) ~= "string" or text == "" then return text end
        local hit = exact[text] or cache[text]
        if hit then return hit end
        if not string.find(text, "[A-Za-z]") then return text end

        local special = composed and composed(text, exact)
        if special then return remember(text, special) end

        local parts, cursor, scan = {}, 1, 1
        while scan <= #text do
            local a, b = string.find(text, "[%w_]+", scan)
            if not a then break end
            scan = b + 1
            local options = buckets[string.sub(text, a, b)]
            if options then
                for _, key in ipairs(options) do
                    local last = a + #key - 1
                    if string.sub(text, a, last) == key and
                        not string.find(string.sub(text, last, last + 1), "^[%w_][%w_]") then
                        table.insert(parts, string.sub(text, cursor, a - 1))
                        table.insert(parts, exact[key])
                        cursor, scan = last + 1, last + 1
                        break
                    end
                end
            end
        end
        local result = text
        if cursor > 1 then
            table.insert(parts, string.sub(text, cursor))
            result = table.concat(parts)
        end
        return remember(text, result)
    end

    local function rows(items)
        local out = {}
        for i, item in ipairs(items) do
            if type(item) == "table" then
                local copy = table.clone(item)
                copy.text = translate(item.text)
                out[i] = copy
            else
                out[i] = translate(item)
            end
        end
        return out
    end
    return { text = translate, rows = rows, review = review }
end
