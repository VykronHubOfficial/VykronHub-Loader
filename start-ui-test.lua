-- TEST166: arms the already-authenticated new runtime. Never starts the old Hub.
local E=getgenv()
local P=game:GetService("Players").LocalPlayer
local Http=game:GetService("HttpService")
local build="VYKRON-ARISE-FORGE-TEST228"
local marker="VykronHub/Priorities228-test/Launcher/QuestTest-TEST166-"..P.UserId..".json"
assert(E.__VykronHubLicense and E.__VykronHubLicense:isValid(),"Valide a licença pelo loader de teste.")
local h=assert(E.__VykronHub)
assert(h.state.build==build,"A versão nova precisa iniciar diretamente pelo loader de teste.")
if type(E.VykronForgeTestStop)=="function"then E.VykronForgeTestStop()end
for version=142,165 do
 local path="VykronHub/Priorities228-test/Launcher/QuestTest-TEST"..version.."-"..P.UserId..".json"
 local ok,v=pcall(function()return Http:JSONDecode(readfile(path))end)
 if ok and type(v)=="table"and v.userId==P.UserId and v.armed==true then v.armed=false;writefile(path,Http:JSONEncode(v))end
end
local auth=E.__VykronHubLicense
auth:attach(function()if E.__VykronHub==h then h.destroy()end end)
local stopped=false;local expires=os.time()+7200
local function checkpoint()
 if stopped or h.state.stopped then return end
 h.state.craftPersistenceStep()
 if h.state.smartGrind then h.state.smartGrind.save()end
 writefile(marker,Http:JSONEncode({userId=P.UserId,armed=true,expires=expires,build=build}))
end
checkpoint()
local normalAuto
pcall(function()normalAuto=readfile("VykronHub/Priorities228-test/AutoExecute.luau")end)
local auto=[====[
-- VYKRON-AUTO-TEST166: the normal queued file now dispatches straight to the new authenticated Hub.
assert(loadstring(readfile("VykronHub/Priorities228-test/Launcher/Launch-arise-166.lua")))(true)
]====]
writefile("VykronHub/Priorities228-test/AutoExecute.luau",auto)
local conn=P.OnTeleport:Connect(function(phase)if phase==Enum.TeleportState.Started then pcall(checkpoint)end end)
E.VykronForgeTestStop=function()
 stopped=true;conn:Disconnect()
 pcall(writefile,marker,Http:JSONEncode({userId=P.UserId,armed=false,build=build}))
 pcall(function()
  local current=readfile("VykronHub/Priorities228-test/AutoExecute.luau")
  if normalAuto and current:find("VYKRON%-AUTO%-TEST166")then writefile("VykronHub/Priorities228-test/AutoExecute.luau",normalAuto)end
 end)
end
local queue=queue_on_teleport or queueonteleport or(syn and syn.queue_on_teleport)
if type(queue)=="function"and E.__VykronForgeQueued~=build then
 local ok=pcall(queue,auto);if ok then E.__VykronForgeQueued=build end
end
print("[VykronHub TEST166] New Hub started directly; licensed quiet teleport continuation armed.")
