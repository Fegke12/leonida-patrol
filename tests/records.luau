local create = require("../alpha/session")
local config = require("../alpha/config")
local stop = {kind={},stage="stopped",record={name="Ana Lee",plate="ABC 126",priors={"A","B"}}}
local offense = {text="fixture",fine=50,proof="plate_run",applies=function() return true end}
local s
local api = {storage={get=function() end},constants={OFFENSES={offense}},
    stop=function() return stop end, duty=function() return true end,
    cite=function(target,o) target.cited={[o.text]=true} s:ticket(target,o) end}
s=create(api,config)
require("../alpha/records")(s)
s:observe(stop)
assert(#s.data.records==0)
stop.record.checked=true
s:observe(stop)
assert(s:find("name","LEe")[1].priors=="A, B" and #s:find("plate","AB")==0)
assert(not s:issue(stop,offense))
stop.record.plate_run=true
s:observe(stop)
assert(s:find("plate","bc-12")[1]==s.live and #s:find("name","%")==0)
assert(s:issue(stop,offense) and not s:issue(stop,offense))
assert(s:file(s.live,"contact") and not s:file(s.live,"contact"))
assert(#s.data.reports==2 and #s.data.records==1)
local old=stop
stop=nil
assert(not s:file(s.live,"warning") and not s:issue(old,offense))
stop={foot=true,kind={},stage="stopped",record={name="Ped",checked=true}}
local foot={text="Foot",fine=20,applies=function() return true end}
api.constants.FOOT_OFFENSES={foot}
assert(not s:issue(stop,offense))
assert(s:issue(stop,foot) and not s:issue(stop,foot))
print("Records OK")
