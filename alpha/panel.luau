-- Optional supplementary readout for the native list. The native list owns input.
return function(s)
    local ink={12,25,42,0.96}
    local muted={163,193,213,1}
    local accent={79,224,201,1}
    local white={238,245,251,1}
    local rule={42,68,88,1}
    local function paint(draw,rows)
        local width=math.min(520,draw.width()*0.43)
        local x=draw.width()-width-40
        local y=70
        local function text(value,top,size,color,face)
            draw.text(value,x+24,top,{size=draw.cap_size(size,face),face=face,capline=true,
                max_width=width-48,color=color})
        end
        local n=math.min(#rows,8)
        draw.round_rect(x,y,width,96+(n-1)*38,10,ink)
        draw.rect(x+24,y+17,32,3,accent)
        text(rows[1].text,y+32,20,white,"condensed")
        for i=2,n do
            if draw.count()>270 then break end
            local top=y+70+(i-2)*38
            draw.rect(x+24,top,width-48,1,rule)
            text(rows[i].text,top+10,15,if rows[i].enabled then accent else muted,"plain")
        end
    end
    function s:panel(draw)
        if not self.showing or not self.readout or self.panelFailed or self.disabled then return false end
        local ok,err=pcall(paint,draw,self.readout)
        if not ok then
            self.panelFailed=true
            self:log("Panel fallback: "..tostring(err))
        end
        return ok
    end
end
