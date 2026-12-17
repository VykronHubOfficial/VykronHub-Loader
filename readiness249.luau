-- Preview-only timing observer. Never blocks Controller:attach or changes license state.
return function(D)
    local hub=D.hub()
    D.spawn(function()
        while D.clock()-D.started<90 do
            if not D.current()or D.hub()~=hub then return end
            local manager=hub and hub.state and hub.state.layoutManager216
            if manager and manager.ready and manager.presented then
                local stamp=manager.presentedAt248
                if type(stamp)~="number"or stamp>=D.executionStarted then
                    D.report(type(stamp)=="number"and stamp or D.clock(),type(stamp)=="number"and"presentation-stamp"or"poll-50ms")
                    return
                end
            end
            D.wait(0.05)
        end
        if D.timeout and D.current()and D.hub()==hub then D.timeout()end
    end)
end
