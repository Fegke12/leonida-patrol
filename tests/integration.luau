local mock=require("./mock")
local runtime=require("../alpha/runtime")
local modules={
    session=require("../alpha/session"), config=require("../alpha/config"),
    panel=require("../alpha/panel"),
    records=require("../alpha/records"), terminal=require("../alpha/terminal"),
    career=require("../alpha/career"), dispatch=require("../alpha/dispatch"),
}
for _, ru in ipairs({true,false}) do
    local api,state=mock(ru)
    local s=runtime(api,modules)
    local function tick() s:tick(0.1) end
    local function click(text)
        for i,row in ipairs(state.rows) do
            if row.enabled and row.text==text then
                local fn=state.callback.on_select
                fn(i)
                fn(i) -- duplicate event must have no effect
                tick()
                return
            end
        end
        error("missing "..text)
    end
    state.busy=true
    s:open()
    tick()
    assert(not state.rows)
    state.busy=false
    tick()
    local painted=0
    local draw={width=function()return 1920 end,rect=function()end,round_rect=function()end,
        count=function()return painted end,cap_size=function(n)return n end,
        text=function(t) painted+=#t end}
    assert(s:panel(draw) and painted>0)
    assert(not s:panel({}) and s.panelFailed and not s.disabled)
    click(ru and "Сотрудник" or "Officer")
    click(ru and "Доступ к автопарку" or "Fleet eligibility")
    assert(state.rows[2].text:find(ru and "Доступно" or "Eligible"))
    assert(state.rows[3].text:find("500 XP"))
    state.callback.on_cancel()
    s:open()
    tick()
    click(ru and "Диспетчерская" or "Dispatch")
    click(ru and "+ Скорая" or "+ Ambulance")
    assert(#state.sends==1 and state.sends[1]=="ems")
    s:accept({id="traffic",title="Test"})
    state.stop={stage="stopped",kind={},record={checked=true,name="Ana",age=29,license="Valid"}}
    tick()
    s:open()
    tick()
    click(ru and "Граждане" or "People")
    click(ru and "Поиск по началу" or "Filter by prefix")
    click("A")
    click("#2  Ana")
    click(ru and "Протокол контакта" or "Log contact")
    assert(#s.data.reports==1 and s.data.reports[1].call==1)
    s:endShift()
    assert(s.data.shifts[1].pay==100 and state.store.xp==250)
    local restored=runtime(api,modules)
    assert(#restored.data.records==1 and restored.data.calls[1].status=="interrupted")
    for i=1,35 do s:add("records",{name="Case"..i}) end
    s:go("search",{field="name",q=""})
    tick()
    click(ru and "Далее >" or "Next >")
    assert(#state.rows==12)
    state.callback.on_cancel()
    local start=os.clock()
    for _=1,100000 do s:guard("tick",0.016) end
    assert(not s.disabled and state.writes<10)
    print(ru and "RU" or "EN", "100k simulated ticks (ms)", (os.clock()-start)*1000, "writes",state.writes)
end
