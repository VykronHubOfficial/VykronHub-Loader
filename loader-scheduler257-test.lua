-- Luau · loader-scheduler257-test.lua · Arise licensed test · Roblox executor
assert(game.GameId==7074860883,"This test is for Arise")
local E=getgenv()
local license=E.__VykronHubLicense
assert(license and type(license.isValid)=="function"and license:isValid(),
    "Abra o loader oficial com sua chave antes de executar este teste / Open the official loader with your key before this test")
local base="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/78d5fce7e2fdc5fbd3d6f60526a68b473312794a/"
local source=game:HttpGet(base.."Arise-Scheduler257.lua",false)
assert(type(source)=="string"and #source==3694833 and source:find("VYKRON-ARISE-FORGE-TEST257",1,true)
    and source:find("-- STUDYHUB-LICENSED-1",1,true),"Incomplete TEST257 download")
assert(license:isValid(),"Autorizacao expirada / Authorization expired")
local run=assert(loadstring(source,"VykronScheduler257LicensedTest"))
E.__VykronForgeTest=true;E.__VykronForgeIsolated223=true;E.__VykronSchedulerTest257=true
E.__VykronForgeEntry="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-scheduler257/loader-scheduler257-test.lua"
local ok,problem=pcall(run)
E.__VykronSchedulerTest257=nil
assert(ok,problem)
