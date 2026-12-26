"""Generate a local Luau harness from a trusted installed fixture. Keep output private."""
import json
from pathlib import Path
import sys

HEADER = r"""
local modules,cache={},{}
local function require(key)
    if not cache[key] then cache[key]=assert(modules[key],key)() end
    return cache[key]
end
local command, published, rows, callbacks
local function noop() end
local function off() return false end
local db={xp=400, duty_pay=600, reputation=72}
local vise={
    storage={get=function(k) return db[k] end,set=function(k,v) db[k]=v return true end,
             remove=function(k) db[k]=nil return true end},
    menu={poll_cmd=function() return command end,sync=function(text) published=text return true end},
    input={is_down=off,just_pressed=off,is_key_down=off,pad_is_down=off,pad_just_pressed=off},
    on_tick=noop,on_unload=noop,events={on=noop,emit=noop},native={available=off},
    joaat=function() return 1 end,ui={on_hud=noop},time={clock=os.clock},
    log=function(text) if text:find("VCPDFR") or text:find("could not be built") then print(text) end end,
}
modules.game_ui=function() return {
    menu=function(entries,options) rows,callbacks=entries,options return true end,
    is_menu_open=off,blip=noop,remove_blip=noop,
} end
"""
FOOTER = r"""
assert(V.alpha)
for i=1,20 do V.menu_build() end
V.menu_tick(0.3)
assert(published and published:find("vcpdfr_terminal"))
command='{"seq":5,"menu_id":"leonida_patrol","item_id":"vcpdfr_terminal","type":"action"}'
V.menu_tick(0.3)
assert(V.alpha.pending)
V.alpha:guard("tick",0.1)
assert(rows and rows[1].text:find("VCPD") and #rows<=12)
print(rows[2].text,rows[3].text)
callbacks.on_cancel()
assert(not V.talk_open)
on_duty=true
offer=C.CALLOUTS[1]
V.alpha:guard("offer",offer)
V.alpha:guard("accept",offer)
stop={stage="stopped",kind=offer,record={name="Case Test",age=29,license="Expired",
    checked=true,plate_run=true,plate="ABC 123",owner="Case Test",priors={},registration="Valid",
    insurance="Valid",bac=0,stolen=false}}
V.alpha:guard("tick",0.1)
assert(V.alpha.live and V.alpha.live.plate=="ABC 123")
local target
for _,o in ipairs(C.OFFENSES) do if o.text=="Expired driver's license" then target=o end end
assert(target)
local prior=citations
assert(V.alpha:issue(stop,target))
assert(citations==prior+1 and not V.alpha:issue(stop,target))
assert(#V.alpha.data.reports==1)
V.alpha:guard("request","ems")
assert(V.want_service=="ems")
V.alpha:guard("endShift")
assert(db.vcpdfr_alpha_2.shifts[1].tickets==1 and not V.alpha.disabled)
print("OK", db.xp, db.duty_pay, db.reputation)
"""


def generate(scripts):
    yield HEADER
    for p in sorted((scripts / "lib").glob("*.luau")):
        if p.stem.startswith(("leonida_patrol_", "vcpdfr_")) or p.stem == "menu_bridge":
            yield "modules[" + json.dumps(p.stem) + "] = function()"
            yield p.read_text("utf-8-sig")
            yield "end"
    yield (scripts / "leonida_patrol.luau").read_text("utf-8-sig")
    yield FOOTER


if __name__ == "__main__":
    print("\n".join(generate(Path(sys.argv[1]))))
