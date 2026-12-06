-- Licensed TEST160 bootstrap; preserves the normal key flow and installs local test continuity.
if game.GameId~=7074860883 then
    assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/a72570840d96a12190441d3aadffc9229cffd304/loader-library-test.lua")))()
    return
end
local env=getgenv()
if type(env.VykronCraftTestStop)=="function"then env.VykronCraftTestStop()end
local uid=game:GetService("Players").LocalPlayer.UserId
local codec=game:GetService("HttpService")
for version=142,159 do
    local path="VykronHub/Tests/QuestTest-TEST"..version.."-"..uid..".json"
    local ok,previous=pcall(function()return codec:JSONDecode(readfile(path))end)
    if ok and type(previous)=="table"and previous.userId==uid and previous.armed==true then previous.armed=false;writefile(path,codec:JSONEncode(previous))end
end
local function licensed()
    local ok,result=pcall(function() return env.__VykronHubLicense and env.__VykronHubLicense:isValid() end)
    return ok and result==true
end
if not licensed() then
    assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/main/loader.lua")))()
end
local function ready()
    local h=env.__VykronHub
    local auth=env.__VykronHubLicense
    return licensed() and h and h.state and h.state.newHub
        and (type(auth.attach)~="function" or auth.ready==true)
end
local deadline=os.clock()+180
repeat task.wait(0.25) until ready() or os.clock()>=deadline
assert(ready(),"Aguarde a inicializacao do loader normal e valide sua key para abrir o teste.")
assert(type(writefile)=="function" and type(readfile)=="function" and type(makefolder)=="function","O executor precisa suportar arquivos para continuar o teste apos teleportes.")
for _,path in ipairs({"VykronHub","VykronHub/Tests"}) do pcall(makefolder,path) end
local base="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/faeda05f3bd287ff895ac3fa4e0900b8fb20bec8/"
local runtime=game:HttpGet(base.."Arise.lua?v=2.0-test160")
assert(runtime:find("VYKRON-GOALS-HEADER-2.0-TEST160-20261206",1,true),"Runtime de teste ainda nao atualizado; tente novamente.")
local starter=game:HttpGet(base.."Iniciar-teste.lua?v=2.0-test160")
assert(starter:find("TEST160",1,true),"Starter de teste ainda nao atualizado.")
writefile("VykronHub/Tests/Arise-2.0-test160.lua",runtime)
writefile("VykronHub/Tests/Iniciar-teste-2.0-test160.lua",starter)
assert(loadstring(starter))()
print("[VykronHub TEST160] Original header restored above internal bars; mobile touch fix included. Goals stage1: native drop catalog and route preparation. Smart Grind execution is not enabled. Keep Auto Execute enabled for test continuity.")
