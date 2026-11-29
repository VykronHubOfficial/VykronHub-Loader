-- Licensed TEST95 bootstrap; preserves the normal key flow and installs local test continuity.
local env=getgenv()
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
local base="https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/fa4cdd2b6fb730ba4cbf017e1ebc3a3cd6e2782f/"
local runtime=game:HttpGet(base.."Arise.lua?v=2.0-test68")
assert(runtime:find("VYKRON-TRADE-MATERIAL-GRIDS-2.0-TEST95-20261128",1,true),"Runtime de teste ainda nao atualizado; tente novamente.")
local starter=game:HttpGet(base.."Iniciar-teste.lua?v=2.0-test68")
assert(starter:find("TEST95",1,true),"Starter de teste ainda nao atualizado.")
writefile("VykronHub/Tests/Arise-2.0-test68.lua",runtime)
writefile("VykronHub/Tests/Iniciar-teste-2.0-test68.lua",starter)
assert(loadstring(starter))()
print("[VykronHub TEST95] Monarch Gauntlet: entrada, cartas e pactos separados da Trial, replay nativo. Mantenha Auto Execute ligado para continuar o teste apos teleportes.")
