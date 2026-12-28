-- Luau · private local TEST287 · official authorization/session owner preserved
assert(game.GameId==7074860883,'This test is for Arise')
local E=getgenv()
local available,source=pcall(readfile,'VykronHub/Champion287-test/Arise.lua')
assert(available and type(source)=='string','Teste privado: pacote local ausente / Private test: local package is missing')
assert(#source==5606907 and source:find('VYKRON-ARISE-FORGE-TEST287-R7',1,true)
    and source:find('-- STUDYHUB-LICENSED-1',1,true),'TEST287 package mismatch: expected TEST287-R7 / 5606907 bytes; local '..tostring(#source)..' bytes. Update the private test package and use the current entry.')

-- Lexical filesystem scope: keep this test's preferences outside production.
-- No executor-wide hooks, no alternate license objects, no production key writes.
local parent=getfenv();local prefix='VykronHub/Champion287-test/'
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
local autoHelper=[====================[-- Luau · isolated Arise TEST287 continuity · genuine loader authorization on resume.
local function start(userId)
    local E=getgenv();local p=game:GetService('Players').LocalPlayer
    userId=tonumber(userId);assert(userId and userId==p.UserId,'Wrong test profile')
    local prefix='VykronHub/Champion287-test/'
    local old=E.__AriseAutoSession
    if old and old.version=='test-champion287-autoexec7'and old.jobId==game.JobId then old.arm();return old end
    if old and old.connection then old.connection:Disconnect()end
    local session={version='test-champion287-autoexec7',jobId=game.JobId,queued=false}
    local code=string.format([=[task.spawn(function()
        local deadline=os.clock()+90
        if not game:IsLoaded() then game.Loaded:Wait() end
        local players=game:GetService('Players')
        while (not players.LocalPlayer or game.GameId==0) and os.clock()<deadline do task.wait(0.25) end
        if game.GameId~=7074860883 or not players.LocalPlayer then
            warn('[Vykron TEST287] Auto Execute: Arise or player unavailable after teleport')
            return
        end
        if game.JobId==%q then return end
        if players.LocalPlayer.UserId~=%s then return end
        local E=getgenv()
        if E.__VykronChampion287ResumeJob==game.JobId then return end
        local profile
        repeat
            local ok,raw=pcall(readfile,%q)
            if ok then
                local valid,value=pcall(function()return game:GetService('HttpService'):JSONDecode(raw)end)
                if valid and type(value)=='table' then profile=value end
            end
            if profile then break end
            task.wait(0.5)
        until os.clock()>=deadline
        if not profile then warn('[Vykron TEST287] Auto Execute: test profile unavailable') return end
        if profile.autoExecute~=true then return end
        E.__VykronChampion287ResumeJob=game.JobId
        local success,problem=pcall(function()
            local source=readfile(%q)
            assert(type(source)=='string'and source:find('VykronHub-Loader/test/champion-target287/loader-champion287-r7-test.lua',1,true),'Test entry unavailable')
            assert(loadstring(source,'VykronChampion287Resume'))()
        end)
        if not success then E.__VykronChampion287ResumeJob=nil;warn('[Vykron TEST287] Auto Execute: '..tostring(problem))end
    end)]=],tostring(game.JobId),string.format('%.0f',userId),prefix..string.format('%.0f',userId)..'.json',prefix..'Hub.luau')
    function session.arm(force)
        if force then session.queued=false end
        if session.queued then return true end
        local queue=queue_on_teleport or queueonteleport or(syn and syn.queue_on_teleport)
        if type(queue)~='function'then session.problem='Executor has no teleport queue';return false end
        local ok,problem=pcall(queue,code);session.queued=ok;session.problem=not ok and tostring(problem)or nil;return ok
    end
    session.connection=p.OnTeleport:Connect(function(status)
        if session.beforeTeleport then pcall(session.beforeTeleport)end
        if status==Enum.TeleportState.Started or status==Enum.TeleportState.Failed then session.arm(true)end
    end)
    E.__AriseAutoSession=session;session.arm();return session
end
local userId=...
if userId~=nil then return start(userId)end
return start
]====================]
writefile(prefix..'AutoExecute.luau',autoHelper)
writefile(prefix..'Hub.luau',"loadstring(game:HttpGet('https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/champion-target287/loader-champion287-r7-test.lua'..'?resume='..tostring(os.time()),false))()")
local testBootstrap="loadstring(game:HttpGet('https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/champion-target287/loader-champion287-r7-test.lua'..'?resume='..tostring(os.time()),false))()"
local scope=setmetatable({},{__index=parent})
for _,name in ipairs({'readfile','writefile','isfile','isfolder','makefolder','delfile','delfolder'})do
    local native=parent[name]
    if type(native)=='function'then scope[name]=function(p,...)return native(path(p),...)end end
end
-- The licensed installer writes its standard bootstrap before UI startup.
-- Keep only these two test entrypoints local; authorization is unchanged.
scope.writefile=function(p,value,...)
    local destination=path(p)
    if destination==prefix..'AutoExecute.luau'then value=autoHelper
    elseif destination==prefix..'Hub.luau'then value=testBootstrap end
    return parent.writefile(destination,value,...)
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
local officialURL='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/4b371e848d537bee9672fef5a8e93b4f02c8b28b/loader.lua'
local official=game:HttpGet(officialURL,false)
assert(type(official)=='string'and official:find('LOADER-ACTIVE255',1,true),'Official loader unavailable')
local officialScope=setmetatable({},{__index=parent})
officialScope.loadstring=function(value,name)
    if type(value)=='string'and(value:match('^%-%- VYKRON%-ARISE%-FORGE%-[^\r\n]+\r?\n%-%- STUDYHUB%-LICENSED%-1')or name=='VykronHubLicensed'and value:find('-- STUDYHUB-LICENSED-1',1,true))then
        return function()
            local license=E.__VykronHubLicense
            assert(license and type(license.isValid)=='function'and license:isValid(),'Autorizacao expirada / Authorization expired')
            E.__VykronForgeTest=true;E.__VykronForgeIsolated223=nil
            E.__VykronForgeEntry='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/champion-target287/loader-champion287-r7-test.lua'
            local importProfile=(function()
-- Copy this account's preferences once; production files are read-only.
return function(D)
    local id=string.format('%.0f',D.userId)
    local root='VykronHub/';local target=root..'Champion287-test/'
    local marker=target..'ActiveImport-'..id..'.json'
    local function read(p)local ok,v=pcall(D.read,p);return ok and type(v)=='string'and v or nil end
    local function decode(raw)local ok,v=pcall(D.decode,raw);return ok and type(v)=='table'and v or nil end
    local done=decode(read(marker));if done and done.version==1 and done.userId==D.userId then return 'already imported' end
    local main=decode(read(root..id..'.json'))
    if not main or main.userId~=D.userId then return 'active profile unavailable' end
    main.castleAFKOriginal=nil;main.keyAFKOriginal=nil;main.raidTravel=nil
    if type(main.autoQuest)=='table'then main.autoQuest.nativeAFK=nil;main.autoQuest.journey=nil end
    if type(main.guild)=='table'then main.guild.journey=nil end
    if type(main.houses)=='table'then main.houses.route=nil end
    if type(main.dungeon)=='table'and type(main.dungeon.rift)=='table'then main.dungeon.rift.nativeManaged=nil end
    local plan={{name=id..'.json',value=main}}
    for _,name in ipairs({'Theme','ForgeAppearance','Navigation','UPBar','Priorities','RunePresets','ModeAutomation','TargetPriority','FloorRules','BossRush','WinterModes','NewModes','FastClick','Upgrades','Collection','SpectralForge','SpectralForgeState','SmartGrind','SmartAchievements','CastleReplay'})do
        local file=name..'-'..id..'.json';local value=decode(read(root..file))
        if value and value.userId==D.userId then
            if name=='CastleReplay'then value.manual=nil end
            if name=='SmartGrind'then value.manual=nil end
            if name=='SmartAchievements'then value.current=nil;value.run=nil;value.claim=nil;value.deferred={} end
            plan[#plan+1]={name=file,value=value}
        end
    end
    local backup=target..'ProfileBackup-active-import-'..id..'/'
    D.mkdir(backup)
    for _,item in ipairs(plan)do
        item.previous=read(target..item.name);item.raw=D.encode(item.value)
        if item.previous then
            if not read(backup..item.name)then D.write(backup..item.name,item.previous)end
            assert(read(backup..item.name)==item.previous,'Test profile backup differs; import stopped')
        end
    end
    local applied={}
    local ok,problem=pcall(function()
        for _,item in ipairs(plan)do
            applied[#applied+1]=item;D.write(target..item.name,item.raw)
            assert(read(target..item.name)==item.raw,'Could not verify test preference import')
        end
        local raw=D.encode({version=1,userId=D.userId,files=#plan})
        D.write(marker,raw);assert(read(marker)==raw,'Could not verify import marker')
    end)
    if not ok then
        for i=#applied,1,-1 do local item=applied[i]
            if item.previous then pcall(D.write,target..item.name,item.previous)else pcall(D.remove,target..item.name)end
        end
        pcall(D.remove,marker);error(problem)
    end
    return 'imported '..#plan..' preference files'
end

            end)()
            local http=game:GetService('HttpService')
            local result=importProfile({userId=game:GetService('Players').LocalPlayer.UserId,
                read=parent.readfile,write=parent.writefile,remove=parent.delfile,
                mkdir=function(p)pcall(parent.makefolder,p)end,
                decode=function(v)return http:JSONDecode(v)end,encode=function(v)return http:JSONEncode(v)end})
            print('[Vykron TEST287] Active preferences: '..result)
            local runner=assert(scope.loadstring(source,'VykronChampion287LicensedTest'))
            assert(license:isValid(),'Autorizacao expirada / Authorization expired')
            runner()
        end
    end
    local runner,problem=nativeLoad(value,name)
    if runner then setfenv(runner,officialScope)end
    return runner,problem
end
local runner=assert(nativeLoad(official,'VykronChampion287OfficialSession'))
setfenv(runner,officialScope)
runner()

