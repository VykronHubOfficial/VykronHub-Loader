-- Luau · isolated Arise TEST267 continuity · genuine loader authorization on resume.
local function start(userId)
    local E=getgenv();local p=game:GetService('Players').LocalPlayer
    userId=tonumber(userId);assert(userId and userId==p.UserId,'Wrong test profile')
    local prefix='VykronHub/Modes267-test/'
    local old=E.__AriseAutoSession
    if old and old.version=='test-modes267-autoexec2'and old.jobId==game.JobId then old.arm();return old end
    if old and old.connection then old.connection:Disconnect()end
    local session={version='test-modes267-autoexec2',jobId=game.JobId,queued=false}
    local code=string.format([=[task.spawn(function()
        if game.GameId~=7074860883 then return end
        if game.JobId==%q then return end
        local E=getgenv()
        if E.__VykronModes267ResumeJob==game.JobId then return end
        local ok,raw=pcall(readfile,%q)
        if not ok then return end
        local valid,profile=pcall(function()return game:GetService('HttpService'):JSONDecode(raw)end)
        if not valid or type(profile)~='table'or profile.autoExecute~=true then return end
        E.__VykronModes267ResumeJob=game.JobId
        local success,problem=pcall(function()
            local source=readfile(%q)
            assert(type(source)=='string'and source:find('VykronHub-Loader/test/arise-modes267/loader-modes267-',1,true),'Test entry unavailable')
            assert(loadstring(source,'VykronModes267Resume'))()
        end)
        if not success then E.__VykronModes267ResumeJob=nil;warn('Vykron TEST267 Auto Execute: '..tostring(problem))end
    end)]=],tostring(game.JobId),prefix..string.format('%.0f',userId)..'.json',prefix..'Hub.luau')
    function session.arm()
        if session.queued then return true end
        local queue=queue_on_teleport or queueonteleport or(syn and syn.queue_on_teleport)
        if type(queue)~='function'then session.problem='Executor has no teleport queue';return false end
        local ok,problem=pcall(queue,code);session.queued=ok;session.problem=not ok and tostring(problem)or nil;return ok
    end
    session.connection=p.OnTeleport:Connect(function(status)
        if session.beforeTeleport then pcall(session.beforeTeleport)end
        if status==Enum.TeleportState.Failed then session.queued=false end
        session.arm()
    end)
    E.__AriseAutoSession=session;session.arm();return session
end
local userId=...
if userId~=nil then return start(userId)end
return start
