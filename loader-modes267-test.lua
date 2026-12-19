-- Luau · private local TEST267 · official authorization/session owner preserved
assert(game.GameId==7074860883,'This test is for Arise')
local E=getgenv()
local available,source=pcall(readfile,'VykronHub/Modes267-test/Arise.lua')
assert(available and type(source)=='string','Teste privado: pacote local ausente / Private test: local package is missing')
assert(#source==5459323 and source:find('VYKRON-ARISE-FORGE-TEST267-R2',1,true)
    and source:find('-- STUDYHUB-LICENSED-1',1,true),'Incomplete TEST267 download')

-- Lexical filesystem scope: keep this test's preferences outside production.
-- No executor-wide hooks, no alternate license objects, no production key writes.
local parent=getfenv();local prefix='VykronHub/Modes267-test/'
local function path(value)
    if type(value)~='string'then return value end
    local normalized=value:gsub('\\','/')
    if normalized=='VykronHub'then return prefix:sub(1,-2)end
    if normalized:sub(1,#prefix)==prefix then return normalized end
    if normalized:sub(1,10)=='VykronHub/'then return prefix..normalized:sub(11)end
    return value
end
pcall(makefolder,'VykronHub');pcall(makefolder,prefix:sub(1,-2))
-- Test continuity is provisioned beside the isolated runtime preferences.
local autoHelper=[====================[-- Luau · isolated Arise TEST267 continuity · genuine loader authorization on resume.
return function(userId)
    local E=getgenv();local p=game:GetService('Players').LocalPlayer
    userId=tonumber(userId);assert(userId and userId==p.UserId,'Wrong test profile')
    local prefix='VykronHub/Modes267-test/'
    local entry='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes267/loader-modes267-r2-test.lua'
    local old=E.__AriseAutoSession
    if old and old.version=='test-modes267'and old.jobId==game.JobId then old.arm();return old end
    if old and old.connection then old.connection:Disconnect()end
    local session={version='test-modes267',jobId=game.JobId,queued=false}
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
            local source=game:HttpGet(%q,false)
            assert(type(source)=='string'and #source>100,'Test entry unavailable')
            assert(loadstring(source,'VykronModes267Resume'))()
        end)
        if not success then E.__VykronModes267ResumeJob=nil;warn('Vykron TEST267 Auto Execute: '..tostring(problem))end
    end)]=],tostring(game.JobId),prefix..string.format('%.0f',userId)..'.json',entry)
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
]====================]
writefile(prefix..'AutoExecute.luau',autoHelper)
writefile(prefix..'Hub.luau',"loadstring(game:HttpGet('https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes267/loader-modes267-r2-test.lua',false))()")
local scope=setmetatable({},{__index=parent})
for _,name in ipairs({'readfile','writefile','isfile','isfolder','makefolder','delfile','delfolder'})do
    local native=parent[name]
    if type(native)=='function'then scope[name]=function(p,...)return native(path(p),...)end end
end
if type(parent.listfiles)=='function'then scope.listfiles=function(p)
    local values=parent.listfiles(path(p));local out={}
    for i,value in ipairs(values)do
        local normalized=tostring(value):gsub('\\','/')
        out[i]=normalized:sub(1,#prefix)==prefix and('VykronHub/'..normalized:sub(#prefix+1))or value
    end
    return out
end end
local nativeLoad=parent.loadstring
scope.loadstring=function(value,name)
    local runner,problem=nativeLoad(value,name)
    if runner then setfenv(runner,scope)end
    return runner,problem
end
-- Start through the official controller so its watchdog binds the new hub.
-- Replacing a hub under an already-bound controller invalidates that session.
-- The original loader still performs real activation, device checks, download
-- authorization and renewal. Source selection is lexical and test-only.
local officialURL='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/c8a83b0cebab1004a1e8b6f06bd078f3e757dfee/loader.lua'
local official=game:HttpGet(officialURL,false)
assert(type(official)=='string'and official:find('LOADER-ACTIVE255',1,true),'Official loader unavailable')
local officialScope=setmetatable({},{__index=parent})
officialScope.loadstring=function(value,name)
    if name=='VykronHubLicensed'and type(value)=='string'and value:find('-- STUDYHUB-LICENSED-1',1,true)then
        return function()
            local license=E.__VykronHubLicense
            assert(license and type(license.isValid)=='function'and license:isValid(),'Autorizacao expirada / Authorization expired')
            E.__VykronForgeTest=true;E.__VykronForgeIsolated223=nil
            E.__VykronForgeEntry='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes267/loader-modes267-r2-test.lua'
            local runner=assert(scope.loadstring(source,'VykronModes267LicensedTest'))
            assert(license:isValid(),'Autorizacao expirada / Authorization expired')
            runner()
        end
    end
    local runner,problem=nativeLoad(value,name)
    if runner then setfenv(runner,officialScope)end
    return runner,problem
end
local runner=assert(nativeLoad(official,'VykronModes267OfficialSession'))
setfenv(runner,officialScope)
runner()
