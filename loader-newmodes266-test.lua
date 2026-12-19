-- Luau · private local TEST266 · official authorization/session owner preserved
assert(game.GameId==7074860883,'This test is for Arise')
local E=getgenv()
local available,source=pcall(readfile,'VykronHub/NewModes266-test/Arise.lua')
assert(available and type(source)=='string','Teste privado: pacote local ausente / Private test: local package is missing')
assert(#source==5413211 and source:find('VYKRON-ARISE-FORGE-TEST266',1,true)
    and source:find('-- STUDYHUB-LICENSED-1',1,true),'Incomplete TEST266 download')

-- Lexical filesystem scope: keep this test's preferences outside production.
-- No executor-wide hooks, no alternate license objects, no production key writes.
local parent=getfenv();local prefix='VykronHub/NewModes266-test/'
local function path(value)
    if type(value)~='string'then return value end
    local normalized=value:gsub('\\','/')
    if normalized=='VykronHub'then return prefix:sub(1,-2)end
    if normalized:sub(1,#prefix)==prefix then return normalized end
    if normalized:sub(1,10)=='VykronHub/'then return prefix..normalized:sub(11)end
    return value
end
pcall(makefolder,'VykronHub');pcall(makefolder,prefix:sub(1,-2))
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
            E.__VykronForgeEntry='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-newmodes266/loader-newmodes266-test.lua'
            local runner=assert(scope.loadstring(source,'VykronNewModes266LicensedTest'))
            assert(license:isValid(),'Autorizacao expirada / Authorization expired')
            runner()
        end
    end
    local runner,problem=nativeLoad(value,name)
    if runner then setfenv(runner,officialScope)end
    return runner,problem
end
local runner=assert(nativeLoad(official,'VykronNewModes266OfficialSession'))
setfenv(runner,officialScope)
runner()
