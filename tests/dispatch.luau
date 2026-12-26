local duty,active=true,false
local api={storage={get=function() end},duty=function()return duty end,scene=function()return active end,
    stop=function()end,offered=function()return false end,travel=function()return false end,
    request=function()return true end,notify=function()end,text=function(t)return t end}
local s=require("../alpha/session")(api,require("../alpha/config"))
require("../alpha/terminal")(s)
require("../alpha/dispatch")(s)
local kind={id="robbery",title="Test"}
s:offer(kind)
assert(s.current.priority==1)
s:dispatchTick(1)
assert(s.data.calls[1].status=="expired")
s:accept(kind)
active=true
s:dispatchTick(1)
assert(s.current.status=="active")
s:request("ems")
active=false
s:dispatchTick(4)
local done=s.data.calls[1]
assert(done.ems==1 and done.status=="closed" and done.seconds==5)
s:offer({id="future",title="New"})
assert(s.current.category=="other")
duty=false
s:dispatchTick(1)
assert(not s.current)
print("Dispatch OK")
