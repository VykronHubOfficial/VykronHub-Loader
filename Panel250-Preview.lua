-- Luau · split-panel loader test · Arise · existing loopback preview required
local env=getgenv()
local transport=type(request)=="function"and request or type(http_request)=="function"and http_request
    or type(syn)=="table"and syn.request or type(http)=="table"and http.request
local available,response=pcall(function()
    assert(type(transport)=="function","HTTP indisponível")
    return transport({Url="http://127.0.0.1:43147/health",Method="GET",Timeout=3})
end)
if not available or type(response)~="table"or tonumber(response.StatusCode or response.Status)~=200 then
    warn("[Vykron Hub] Este teste precisa do serviço local aberto neste PC. A hub atual foi preservada.")
    return
end
local preview=env.__Panel250VisualPreview
if preview and preview.gui then preview.gui:Destroy();env.__Panel250VisualPreview=nil end
env.__VykronUIStartupTest247=true
env.__VykronForgeIsolated223=true
local root="VykronHub/UIStartup247-test/"
pcall(makefolder,root:sub(1,-2))
local account=tostring(game:GetService("Players").LocalPlayer.UserId)..".json"
if not isfile(root..account)and isfile("VykronHub/"..account)then
    writefile(root..account,readfile("VykronHub/"..account))
end
local previous=env.__VykronHub
task.spawn(function()
    local started=os.clock()
    while os.clock()-started<120 do
        local h=env.__VykronHub
        local m=h~=previous and h and h.state and h.state.layoutManager216
        if m and m.presented then break end
        task.wait(0.1)
    end
    env.__VykronUIStartupTest247=nil
    env.__VykronForgeIsolated223=nil
end)
return assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/loader-panel250/Panel250-Loader.lua",false)))()
