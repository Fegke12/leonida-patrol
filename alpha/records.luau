return function(s)
    local function normalize(text)
        return (string.upper(text):gsub("[%s%-]", ""))
    end

    function s:observe(stop)
        if not stop or not stop.record then
            self.source, self.live = nil, nil
            return
        end
        local r = stop.record
        if self.source ~= r then
            self.source, self.live = r, nil
        end
        local id, plate = r.checked == true, r.plate_run == true and not stop.foot
        if not id and not plate then return end
        local row = self.live or self:add("records", {})
        self.live = row
        if id and not row.name then
            row.name, row.age = r.name, r.age
            row.license, row.warrant = r.license, r.warrant == true
            row.priors = table.concat(r.priors or {}, ", ")
            self.dirty = true
        end
        if plate and not row.plate then
            row.plate, row.owner = r.plate, r.owner
            row.registration, row.insurance = r.registration, r.insurance
            row.stolen = r.stolen == true
            self.dirty = true
        end
    end

    function s:find(field, query, prefix)
        local results = {}
        if field ~= "name" and field ~= "plate" then return results end
        local needle = normalize(query)
        for _, row in ipairs(self.data.records) do
            local value = row[field]
            if value and string.find(normalize(value), needle, 1, true) and (not prefix or normalize(value):sub(1,#needle) == needle) then
                table.insert(results, row)
            end
        end
        return results
    end

    function s:ticket(stop, offense)
        self:observe(stop)
        self:add("reports", {
            record=self.live and self.live.id or 0, name=stop.record.name,
            code="citation", reason=offense.text, fine=offense.fine,
            call=self.current and self.current.id or 0,
        })
    end

    function s:offenses(stop)
        if stop and stop.foot then return self.api.constants.FOOT_OFFENSES or {} end
        return self.api.constants.OFFENSES
    end

    function s:eligible(stop, offense)
        if not stop or not self.api.duty() or stop ~= self.api.stop() or stop.stage ~= "stopped"
            or not stop.record.checked or not stop.kind then return false end
        if stop.cited and stop.cited[offense.text] then return false end
        if offense.proof and not stop.record[offense.proof] then return false end
        return offense.applies(stop.record, stop.kind)
    end

    function s:issue(stop, offense)
        if not stop or stop ~= self.api.stop() then return false end
        for _, known in ipairs(self:offenses(stop)) do
            if known == offense and self:eligible(stop, known) then
                self.api.cite(stop, offense)
                return true
            end
        end
        return false
    end

    function s:file(row, code)
        if not self.api.duty() or not row or self.live ~= row or self.api.stop() == nil
            or self.api.stop().record ~= self.source then return false end
        if code ~= "contact" and code ~= "warning" then return false end
        for _, entry in ipairs(self.data.reports) do
            if entry.record == row.id and entry.code == code then return false end
        end
        self:add("reports", {record=row.id, name=row.name or row.plate, code=code,
            call=self.current and self.current.id or 0})
        return true
    end
end
