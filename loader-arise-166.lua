-- ARISE CROSSOVER TEST166: separate test link; never downloads/starts production Arise first.
if game.GameId~=7074860883 then assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/main/loader.lua")))();return end
local E=getgenv();local Http=game:GetService("HttpService")
local base="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/a26270e88ef302dd4efd8f865c52282a471ac476/"
local dir="VykronHub/Tests/"
for _,p in ipairs({"VykronHub","VykronHub/Tests"})do pcall(makefolder,p)end
local metaText=game:HttpGet(base.."RELEASE-2.0-TEST166.json")
local meta=Http:JSONDecode(metaText)
assert(meta.build=="VYKRON-STARTUP-GRIND-2.0-TEST166-20261206","Manifest de teste incorreto")
local runtime=game:HttpGet(base.."Arise.lua")
assert(#runtime==meta.bytes and runtime:find(meta.build,1,true)and runtime:find("-- STUDYHUB-LICENSED-1",1,true),"Download incompleto do teste")
writefile(dir.."Arise-2.0-test166.lua",runtime)
writefile(dir.."Release-arise-166.json",metaText)
for remote,localName in pairs({["loader-auth-arise-166.lua"]="Auth-arise-166.lua",["Iniciar-teste.lua"]="Iniciar-teste-2.0-test166.lua",["Launch-arise-166.lua"]="Launch-arise-166.lua"})do
 local source=game:HttpGet(base..remote);assert(type(source)=="string"and #source>100,"Arquivo de teste incompleto");writefile(dir..localName,source)
end
E.__VykronTest166Force=true
assert(loadstring(readfile(dir.."Launch-arise-166.lua")))(false)
