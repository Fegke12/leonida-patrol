-- Explicit subset of the host and patrol boundary. No game assets.
return function(ru)
    local state={store={xp=250}, logs={}, sends={}, duty=true, busy=false, writes=0}
    local api={ru=ru, constants={OFFENSES={},SHOP_CARS={a={name="A",price=99,xp=250},b={name="B",price=99,xp=500}}}}
    api.storage={
        get=function(key) return state.store[key] end,
        set=function(key,value)
            assert(key=="vcpdfr_alpha_2")
            state.writes+=1
            state.store[key]=value
            return true
        end,
    }
    api.log=function(message) table.insert(state.logs,message) end
    api.text=function(text) return text end
    api.notify=function(message) state.last=message end
    api.duty=function() return state.duty end
    api.stop=function() return state.stop end
    api.scene=function() return state.scene end
    api.travel=function() return state.travel end
    api.offered=function() return state.offer end
    api.request=function(role) table.insert(state.sends,role) return true end
    api.busy=function() return state.busy or state.locked end
    api.lock=function(value) state.locked=value end
    api.menu=function(rows,opts)
        assert(#rows<=12 and rows[opts.highlight].enabled)
        state.rows,state.callback=rows,opts
        return true
    end
    api.stats=function()
        return {rank="Officer",xp=state.store.xp,nextXP=400,balance=150,rep=65,arrests=5,tickets=10}
    end
    api.shift=function() return {xp=50,pay=100,secs=90,citations=1} end
    return api,state
end
