getgenv().__VykronForgeIsolated223=true
getgenv().__VykronForgeTest=true
getgenv().__VykronForgeEntry="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/priorities228/loader-ui-test.lua"
-- TEST166 cached launcher: cache never grants authorization; the server validates every new session.
local resume=...==true
if not game:IsLoaded()then game.Loaded:Wait()end
local E=getgenv();local Players=game:GetService("Players");local P=Players.LocalPlayer
while not P do task.wait();P=Players.LocalPlayer end
local Http=game:GetService("HttpService")
local dir="VykronHub/Priorities228-test/Launcher/"
local build="VYKRON-ARISE-FORGE-TEST228"
local function readJson(path)local ok,v=pcall(function()return Http:JSONDecode(readfile(path))end);return ok and type(v)=="table"and v or nil end
if resume then
 local profile=readJson("VykronHub/Priorities228-test/"..P.UserId..".json")
 if not profile or profile.autoExecute~=true then return end
 local m=readJson(dir.."QuestTest-TEST166-"..P.UserId..".json")
 if game.GameId~=7074860883 or not m or m.userId~=P.UserId or not m.armed or type(m.expiresAt or m.expires)~="number"or(m.expiresAt or m.expires)<os.time()then
  E.__VykronForgeStartup=nil
  assert(loadstring(readfile("VykronHub/Loader.luau")))(true);return
 end
end
if E.__VykronForgeLaunching==game.JobId then return end
E.__VykronForgeLaunching=game.JobId
local ok,problem=pcall(function()
 local force=E.__VykronForgeForce;E.__VykronForgeForce=nil
 local auth=E.__VykronHubLicense;local h=E.__VykronHub
 local valid=not force and auth and auth:isValid()and h and h.state and h.state.build==build
 if not valid then
  local meta=assert(readJson(dir.."Release-arise-166.json"),"Manifest do teste ausente")
  local runtime=readfile(dir.."Arise-2.0-test166.lua")
  assert(meta.build==build and meta.bytes==#runtime and runtime:find(build,1,true),"Runtime do teste incompleto")
  E.__VykronForgeStartup={userId=P.UserId,gameId=7074860883,hubId="arise",build=build,source=runtime,sha256=meta.sha256,bytes=meta.bytes}
  assert(loadstring(readfile(dir.."Auth-arise-166.lua")))(resume)
  local deadline=os.clock()+180
  repeat
   task.wait(.25);auth=E.__VykronHubLicense;h=E.__VykronHub
   valid=auth and auth:isValid()and auth.ready==true and h and h.state and h.state.build==build
   if auth and auth.active==false then break end
  until valid or os.clock()>=deadline
  assert(valid,"A nova Hub não iniciou. Confira o erro exibido pelo loader.")
 end
 E.__VykronForgeStartup=nil
 assert(loadstring(readfile(dir.."Iniciar-teste-2.0-test166.lua")))()
end)
E.__VykronForgeStartup=nil;E.__VykronForgeLaunching=nil
if not ok then
 local msg=tostring(problem):sub(1,220)
 pcall(function()game:GetService("StarterGui"):SetCore("SendNotification",{Title="Vykron TEST228",Text=msg,Duration=10})end)
 error(msg,0)
end
