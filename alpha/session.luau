-- Only serializable summaries enter the alpha namespace. Never retain entity handles.
return function(api, config)
    local self = {config=config, api=api, diagnostics={}, dirty=false, retry=0, readonly=false}
    function self:push(list, value, limit)
        table.insert(list, 1, value)
        if #list > limit then table.remove(list) end
    end
    function self:log(message)
        self:push(self.diagnostics, message, config.limits.diagnostics)
        pcall(api.log, "[VCPDFR] " .. message)
    end
    local fields = {
        calls={kind="string",title="string",category="string",priority="number",status="string",
            seconds="number",assist="number",tow="number",ems="number"},
        reports={record="number",code="string",name="string",call="number"},
        shifts={seconds="number",xp="number",pay="number",rank="string",rep="number",
            arrests="number",tickets="number"},
        records={},
    }
    local function valid(data)
        if type(data) ~= "table" or data.schema ~= config.schema or type(data.seq) ~= "number"
            or data.seq < 0 or data.seq % 1 ~= 0 then return false end
        for key, limit in pairs(config.limits) do
            if key ~= "diagnostics" then
                local list = data[key]
                if type(list) ~= "table" or #list > limit then return false end
                for i, entry in pairs(list) do
                    if type(i) ~= "number" or i < 1 or i > #list or type(entry) ~= "table"
                        or type(entry.id) ~= "number" then return false end
                    if entry.id > data.seq or entry.id < 1 then return false end
                    for field, t in pairs(fields[key]) do
                        if type(entry[field]) ~= t then return false end
                    end
                    if key == "records" and type(entry.name) ~= "string" and type(entry.plate) ~= "string" then
                        return false
                    end
                    if key == "reports" and entry.code == "citation" and
                        (type(entry.fine) ~= "number" or type(entry.reason) ~= "string") then return false end
                    for _, v in pairs(entry) do
                        if type(v) ~= "string" and type(v) ~= "number" and type(v) ~= "boolean" then return false end
                    end
                end
            end
        end
        return true
    end
    local ok, saved = pcall(api.storage.get, config.storage)
    self.data = {schema=config.schema, seq=0, records={}, reports={}, calls={}, shifts={}}
    if ok and valid(saved) then
        self.data = saved
    elseif not ok or saved ~= nil then
        self.readonly = true
        self:log("Unknown storage or read failure. Session only.")
    end

    function self:add(key, item)
        self.data.seq += 1
        item.id = self.data.seq
        self:push(self.data[key], item, config.limits[key])
        self.dirty = true
        return item
    end
    function self:flush(dt, force)
        if self.readonly or not self.dirty then return end
        self.retry -= dt
        if not force and self.retry > 0 then return end
        local success, written = pcall(api.storage.set, config.storage, self.data)
        if success and written == true then
            self.dirty, self.retry = false, config.persistenceDelay
        else
            self.retry = config.retryDelay
            self:log("Write failed. Pending retry.")
        end
    end
    function self:guard(event, ...)
        local fn = self[event]
        if not fn or self.disabled then return end
        local success, err = pcall(fn, self, ...)
        if not success then
            if self.showing then
                self.showing = false
                pcall(api.lock, false)
            end
            self.disabled = true
            self:log(event .. " disabled: " .. tostring(err))
        end
    end
    return self
end
