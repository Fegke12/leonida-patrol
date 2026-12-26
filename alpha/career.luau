-- Use patrol's actual rank thresholds, pay and reputation. Never award XP twice.
return function(s)
    local api, tr = s.api, s.tr
    function s:endShift()
        local stats, shift = api.stats(), api.shift()
        if not shift then return end
        self:close("interrupted")
        self:add("shifts", {seconds=math.floor(shift.secs or 0),xp=shift.xp or 0,
            pay=shift.pay or 0,rep=stats.rep,arrests=shift.arrests or 0,
            tickets=shift.citations or 0,rank=stats.rank})
        self:flush(0,true)
    end
    s.views.career=function()
        local m=s.page(tr("Officer","Сотрудник"),s.route("home"))
        local stats=api.stats()
        m:add(api.text(stats.rank).."  /  "..stats.xp.." XP")
        m:add(if stats.nextXP then tr("Promotion in ","До повышения ")..(stats.nextXP-stats.xp).." XP"
            else tr("Top rank","Высшее звание"))
        m:add(tr("Duty funds","Средства").."  $"..stats.balance)
        m:add(tr("Reputation","Репутация").."  "..stats.rep.."/100")
        m:add(tr("Arrests","Аресты").."  "..stats.arrests.."    "..tr("Tickets","Штрафы").."  "..stats.tickets)
        m:link(tr("Fleet eligibility","Доступ к автопарку"),"fleet")
        m:link(tr("Shift history","История смен"),"shifts")
        return m
    end
    s.views.fleet=function()
        local m=s.page(tr("Fleet","Автопарк"),s.route("career"))
        local stats=api.stats()
        local list={}
        for _, car in pairs(api.constants.SHOP_CARS or {}) do
            local access=if stats.xp < car.xp then tostring(car.xp).." XP"
                elseif stats.balance < car.price then tr("Low funds","Мало средств") else tr("Eligible","Доступно")
            table.insert(list,car.name.."  $"..car.price.."  /  "..access)
        end
        table.sort(list)
        for _,line in ipairs(list) do m:add(line) end
        return m
    end
    s.views.shifts=function()
        local m=s.page(tr("Shift history","История смен"),s.route("career"))
        for _, entry in ipairs(s.data.shifts) do
            m:link("#"..entry.id.."  "..math.floor(entry.seconds/60)..tr(" min"," мин")
                .."  /  "..entry.xp.." XP  /  $"..entry.pay,"shift",entry)
        end
        return m
    end
    s.views.shift=function(entry)
        local m=s.page("#"..entry.id.."  /  "..api.text(entry.rank),s.route("shifts"))
        m:add(tr("Shift pay","Оплата смены").."  $"..entry.pay)
        m:add(tr("Reputation","Репутация").."  "..entry.rep)
        m:add(tr("Arrests","Аресты").."  "..entry.arrests)
        m:add(tr("Tickets","Штрафы").."  "..entry.tickets)
        return m
    end
end
