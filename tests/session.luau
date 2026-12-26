local create = require("../alpha/session")
local config = require("../alpha/config")
local writes = 0
local api = {storage={get=function() return nil end, set=function()
    writes += 1
    return writes > 1
end}, log=function() end}
local s = create(api, config)
for i=1,100 do s:add("reports",{n=i}) end
assert(#s.data.reports==config.limits.reports and s.data.reports[1].n==100)
s:flush(0)
s:flush(1)
assert(writes==1 and s.dirty)
s:flush(30)
assert(writes==2 and not s.dirty)
api.storage.get=function() return {schema=999} end
local other=create(api,config)
other:add("reports",{})
other:flush(0,true)
assert(other.readonly and writes==2)
other.crash=function() error("fixture") end
other:guard("crash")
assert(other.disabled)
print("Session OK")
api.storage.get=function()
    return {schema=1,seq=1,records={},calls={{id=1}},shifts={},reports={}}
end
assert(create(api,config).readonly)
