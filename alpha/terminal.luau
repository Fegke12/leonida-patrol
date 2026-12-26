-- MDT controller. Callbacks enqueue the next view instead of nesting host menus.
return function(s)
    local api = s.api
    local function tr(en, ru) return if api.ru then ru else en end
    s.tr = tr
    local function yes(value) return if value then tr("Yes","Да") else tr("No","Нет") end
    local function route(id, value, page)
        return function() s:go(id, value, page) end
    end
    function s:go(id, value, page)
        self.pending = {id=id, value=value, page=page or 1, elapsed=0}
    end
    local function page(title, parent)
        local m = {title=title, rows={}, parent=parent}
        function m:add(text, action)
            table.insert(self.rows, {text=text, action=action})
        end
        function m:link(label, id, value)
            self:add(label, route(id, value))
        end
        return m
    end
    s.page, s.route = page, route
    s.views = {}
    local views = s.views
    views.home = function()
        local m = page("VCPD  /  MDT    "..s.config.version)
        if s.live then m:link(tr("Active check","Текущая проверка"),"record",s.live) end
        m:link(tr("People","Граждане"),"search",{field="name",q=""})
        m:link(tr("Vehicles","Транспорт"),"search",{field="plate",q=""})
        m:link(tr("Reports & citations","Протоколы и штрафы"),"reports")
        m:link(tr("Dispatch","Диспетчерская"),"dispatch")
        m:link(tr("Officer","Сотрудник"),"career")
        m:link(tr("Diagnostics","Диагностика"),"health")
        return m
    end
    views.health = function()
        local m = page("MDT  /  "..tr("Diagnostics","Диагностика"),route("home"))
        m:add(tr("Session only","Только сеанс")..": "..yes(s.readonly))
        m:add(tr("Pending save","Ожидает записи")..": "..yes(s.dirty))
        m:add(tr("Records","Записи")..": "..#s.data.records)
        if api.review then m:link("Проверить перевод · "..#api.review,"review") end
        for _, line in ipairs(s.diagnostics) do m:add(line) end
        return m
    end
    views.review = function()
        local m=page("Возможные пропуски",route("health"))
        for _,line in ipairs(api.review) do m:add(line) end
        return m
    end
    views.search = function(filter)
        local m = page("MDT  /  "..(if filter.field=="plate" then tr("Plate","Номер") else tr("Name","Имя"))
            .."  "..filter.q, route("home"))
        local hits = s:find(filter.field,filter.q,true)
        if #hits == 0 then m:add(tr("No checked records","Нет проверенных записей")) end
        if #hits > 0 then m:link(tr("Filter by prefix","Поиск по началу"),"letters",filter) end
        if filter.q ~= "" then m:link(tr("Clear filter","Сбросить фильтр"),"search",{field=filter.field,q=""}) end
        for _, row in ipairs(hits) do
            m:link("#"..row.id.."  "..row[filter.field],"record",row)
        end
        return m
    end
    views.letters = function(filter)
        local m = page(tr("Prefix","Начало").."  "..filter.q,route("search",filter))
        local choices = {}
        for _, row in ipairs(s:find(filter.field, filter.q,true)) do
            local key = string.upper(row[filter.field]):gsub("[%s%-]","")
            local prefix = key:sub(1,#filter.q+1)
            if #prefix > #filter.q and prefix:match("^[A-Z0-9]+$") then choices[prefix]=true end
        end
        local sorted = {}
        for prefix in pairs(choices) do table.insert(sorted,prefix) end
        table.sort(sorted)
        for _, prefix in ipairs(sorted) do
            m:link(prefix,"search",{q=prefix,field=filter.field})
        end
        return m
    end
    views.record = function(row)
        local m = page("MDT  /  #"..row.id,route("home"))
        local function line(en,ru,value) m:add(tr(en,ru).."   "..value) end
        if row.name then
            m:add(row.name.."  /  "..tostring(row.age or "?"))
            line("License","Права",api.text(row.license or "-"))
            line("Warrant","Розыск",yes(row.warrant))
            line("Priors","Судимости",api.text(if row.priors=="" then "-" else row.priors))
        end
        if row.plate then
            m:add(row.plate.."  /  "..(row.owner or "-"))
            line("Registration","Регистрация",api.text(row.registration or "-"))
            line("Insurance","Страховка",api.text(row.insurance or "-"))
            line("Stolen","В угоне",yes(row.stolen))
        end
        m:link(tr("History","История"),"reports",row)
        if row==s.live then
            m:link(tr("Issue citation","Выписать штраф"),"fines",api.stop())
            for _, code in ipairs({"contact","warning"}) do
                m:add(if code=="contact" then tr("Log contact","Протокол контакта") else tr("Log warning","Записать предупреждение"),function()
                    s:result(s:file(row,code))
                end)
            end
        end
        return m
    end
    views.fines = function(stop)
        local m=page(tr("Verified offenses","Подтверждённые нарушения"),route("home"))
        for _, item in ipairs(s:offenses(stop)) do
            if s:eligible(stop,item) then
                m:link("$"..item.fine.."  "..api.text(item.text),"confirm",{stop=stop,item=item})
            end
        end
        if #m.rows==0 then m:add(tr("No eligible offenses","Нет доступных штрафов")) end
        return m
    end
    views.confirm = function(req)
        local m=page(tr("Confirm citation","Подтверждение штрафа"),route("fines",req.stop))
        m:add(req.stop.record.name)
        m:add(api.text(req.item.text))
        m:add(tr("Issue","Оформить").."  $"..req.item.fine,function() s:result(s:issue(req.stop,req.item)) end)
        return m
    end
    views.reports = function(row)
        local m=page(tr("Reports","Протоколы"),if row then route("record",row) else route("home"))
        for _, item in ipairs(s.data.reports) do
            if not row or item.record == row.id then
                local label = if item.code=="citation" then "$"..item.fine.." "..api.text(item.reason)
                    elseif item.code=="warning" then tr("Warning","Предупреждение") else tr("Contact","Контакт")
                m:add("#"..item.id.."  "..item.name.."  /  "..label)
            end
        end
        return m
    end
    function s:result(ok)
        api.notify(if ok then tr("Recorded","Записано") else tr("Unavailable or duplicate","Недоступно или уже записано"))
        self:flush(0,true)
    end
    function s:select(action)
        self.generation=(self.generation or 0)+1
        self.readout=nil
        self.showing=false
        api.lock(false)
        if action then action() end
    end
    function s:display(dt)
        local request=self.pending
        if not request then return end
        request.elapsed+=dt
        if request.elapsed>12 then self.pending=nil self:log("Menu busy") return end
        if api.busy() then return end
        self.pending=nil
        local m=views[request.id](request.value)
        local rows, actions = {}, {}
        local function add(text,fn)
            table.insert(rows,{text=text,enabled=fn~=nil})
            actions[#rows]=fn
        end
        add(m.title)
        local size=self.config.page
        local start=(request.page-1)*size+1
        for i=start,math.min(start+size-1,#m.rows) do
            local entry=m.rows[i]
            add(entry.text,entry.action)
        end
        if #m.rows==0 then add(tr("Empty","Нет записей")) end
        if start>1 then add("< "..tr("Previous","Назад"),route(request.id,request.value,request.page-1)) end
        if start+size<=#m.rows then add(tr("Next","Далее").." >",route(request.id,request.value,request.page+1)) end
        if m.parent then add(tr("Return","Вернуться"),m.parent) end
        add(tr("Close","Закрыть"),function() end)
        local generation=self.generation
        local used=false
        local function finish(index)
            if used or generation~=self.generation then return end
            used=true
            self:guard("select",actions[index])
        end
        local first=1
        while not actions[first] do first+=1 end
        local ok=api.menu(rows,{highlight=first,on_select=finish,on_cancel=function() finish(0) end})
        if ok and not used then
            self.showing=true
            self.readout=rows
            api.lock(true)
        elseif not ok then self:log("MDT unavailable") end
    end
end
