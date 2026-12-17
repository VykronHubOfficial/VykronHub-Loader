-- Luau · UI247-Preview.lua · licensed Arise local preview · Windows / Roblox executor
-- Requires the owner-operated CACHE147 loopback preview on this same PC.
local env=getgenv()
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
        if h~=previous and h and h.state and h.state.layoutManager216 and h.state.layoutManager216.ready then break end
        task.wait(0.25)
    end
    env.__VykronUIStartupTest247=nil
    env.__VykronForgeIsolated223=nil
end)
return assert(loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/loader-cache147/Cache147-Loader.lua",false)))()
