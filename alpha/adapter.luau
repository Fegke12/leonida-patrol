-- Bind only APIs and queue fields observed in the recovery snapshot.
return function(context,modules)
    local V=context.V
    local game=context.ui
    local host=context.vise
    local api={
        review=V.i18n and V.i18n.review,
        storage=host.storage, log=context.log, ru=V.i18n~=nil, constants=context.C,
        text=if V.i18n then V.i18n.text else function(text) return text end,
        stop=context.stop, duty=context.duty, stats=context.stats,
        offered=context.offered, travel=context.travel, cite=context.cite,
        menu=game.menu, menuOpen=game.is_menu_open, shift=function() return V.shift end,
        scene=function() return V.scene~=nil end,
        notify=function(text) context.hint("VCPDFR",text,4) end,
        busy=function()
            return V.talk_open or V.ui_busy or V.menu_next or V.panel or V.bk or V.show or game.is_menu_open()
        end,
        lock=function(on) V.talk_open=on end,
        request=function(role)
            if role=="assist" then
                if V.want_unit then return false end
                V.want_unit=role
            elseif role=="ems" or role=="tow" then
                if V.want_service then return false end
                V.want_service=role
            else
                return false
            end
            return true
        end,
    }
    return modules.runtime(api,modules)
end
