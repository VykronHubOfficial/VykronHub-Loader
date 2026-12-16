-- Vykron Hub / Arise: isolated Forge UI test. A real Arise license is required.
assert(game.GameId==7074860883,"UI-test is for Arise")
local E=getgenv();E.__VykronForgeTest=true;E.__VykronForgeIsolated223=true;E.__VykronPartyMenuTest244=true;E.__VykronPartyMenuTest244=true;E.__VykronPartyMenuTest244=true;E.__VykronPartyMenuTest244=true
E.__VykronForgeEntry="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/party-menu244/loader-ui-test.lua"
local Http=game:GetService("HttpService")
local base="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/f79cbca02c900f296477b028d9c5838b7bc300c5/"
local dir="VykronHub/PartyMenu244-test/Launcher/"
for _,p in ipairs({"VykronHub","VykronHub/PartyMenu244-test","VykronHub/PartyMenu244-test/Launcher"})do pcall(makefolder,p)end
local raw=game:HttpGet(base.."RELEASE-UI-TEST244.json");local meta=Http:JSONDecode(raw)
assert(meta.revision=="party-menu244"and meta.licensed==true,"Invalid UI-test manifest")
local runtime=game:HttpGet(base.."Arise.lua")
assert(#runtime==meta.bytes and runtime:find(meta.build,1,true)and runtime:find("-- STUDYHUB-LICENSED-1",1,true),"Incomplete UI-test runtime")
writefile(dir.."Arise-2.0-test166.lua",runtime);writefile(dir.."Release-arise-166.json",raw)
for remote,cache in pairs({["auth-ui-test.lua"]="Auth-arise-166.lua",["launch-ui-test.lua"]="Launch-arise-166.lua",["start-ui-test.lua"]="Iniciar-teste-2.0-test166.lua"})do
 local code=game:HttpGet(base..remote);assert(type(code)=="string"and #code>100,"Incomplete launcher");writefile(dir..cache,code)
end
E.__VykronForgeForce=true
assert(loadstring(readfile(dir.."Launch-arise-166.lua")))(false)
