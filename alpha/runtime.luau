return function(api, modules)
    local s=modules.session(api,modules.config)
    modules.records(s)
    modules.terminal(s)
    modules.dispatch(s)
    modules.career(s)
    function s:tick(dt)
        self:observe(api.stop())
        self:dispatchTick(dt)
        self:display(dt)
        self:flush(dt)
    end
    function s:open()
        if not self.showing then self:go("home") end
    end
    return s
end
