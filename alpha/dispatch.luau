return function(s)
    local api, tr = s.api, s.tr
    local rules = {}
    local categories = {
        traffic=tr("Traffic","Дорога"), crime=tr("Crime","Преступление"),
        emergency=tr("Emergency","Экстренный"), public=tr("Public order","Порядок"),
        other=tr("Other","Прочее")
    }
    local statuses = {
        offered=tr("Offered","Предложен"), accepted=tr("En route","В пути"),
        active=tr("On scene","На месте"), closed=tr("Closed","Закрыт"),
        expired=tr("Reassigned","Передан"), interrupted=tr("Interrupted","Прерван"),
    }
    local services={assist=tr("Police","Полиция"),tow=tr("Tow","Эвакуатор"),ems=tr("Ambulance","Скорая")}
    for _, rule in ipairs(s.config.categories) do
        for id in rule.ids:gmatch("%S+") do
            assert(not rules[id], "duplicate call type")
            rules[id]=rule
        end
    end
    for _, entry in ipairs(s.data.calls) do
        if entry.status=="offered" or entry.status=="accepted" or entry.status=="active" then
            entry.status="interrupted"
            s.dirty=true
        end
    end
    function s:close(status)
        local entry=self.current
        if not entry then return end
        entry.status=status
        self.current=nil
        self.dirty=true
    end
    function s:offer(kind)
        self:close("interrupted")
        local rule=rules[kind.id] or {name="other",priority=3}
        self.current=self:add("calls",{kind=kind.id,title=kind.title,category=rule.name,
            priority=rule.priority,status="offered",seconds=0,assist=0,tow=0,ems=0})
        self.idle=0
    end
    function s:accept(kind)
        if not self.current or self.current.kind~=kind.id then self:offer(kind) end
        self.current.status="accepted"
        self.dirty=true
    end
    function s:dispatchTick(dt)
        local c=self.current
        if not c then return end
        c.seconds+=dt
        if not api.duty() then self:close("interrupted")
        elseif c.status=="offered" then
            if not api.offered() then self:close("expired") end
        elseif api.scene() or api.stop() then
            self.idle=0
            if c.status~="active" then c.status="active" self.dirty=true end
        elseif api.travel() then self.idle=0
        else
            self.idle+=dt
            if self.idle>=self.config.idleClose then self:close("closed") end
        end
    end
    function s:request(role)
        if not services[role] or not api.duty() or not api.request(role) then
            api.notify(tr("Request unavailable","Запрос недоступен"))
            return
        end
        if self.current and self.current.status~="offered" then
            self.current[role]+=1
            self.dirty=true
        end
        api.notify(tr("Requested: ","Запрошено: ")..services[role])
    end
    local function label(c)
        return "P"..c.priority.."  "..api.text(c.title).."  /  "..statuses[c.status]
    end
    s.views.dispatch=function()
        local m=s.page(tr("Dispatch","Диспетчерская"),s.route("home"))
        if s.current then m:link(label(s.current),"incident",s.current) end
        for _,code in ipairs({"assist","tow","ems"}) do
            m:add("+ "..services[code],function() s:request(code) end)
        end
        m:link(tr("Call log","Журнал вызовов"),"calls")
        return m
    end
    s.views.calls=function()
        local m=s.page(tr("Call log","Журнал вызовов"),s.route("dispatch"))
        for _, c in ipairs(s.data.calls) do m:link("#"..c.id.." "..label(c),"incident",c) end
        return m
    end
    s.views.incident=function(c)
        local m=s.page("#"..c.id.."  "..categories[c.category],s.route("calls"))
        m:add(label(c))
        m:add(tr("Duration (s) ","Время (с) ")..math.floor(c.seconds))
        for _,code in ipairs({"assist","tow","ems"}) do
            m:add(services[code].."  "..c[code])
        end
        for _, report in ipairs(s.data.reports) do
            if report.call==c.id then m:add("#"..report.id.."  "..report.name.."  "..api.text(report.reason or report.code)) end
        end
        return m
    end
end
