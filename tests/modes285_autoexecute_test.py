"""Run the test continuation through a teleport that starts before GameId is ready."""
from pathlib import Path
import argparse
import subprocess
import tempfile

parser = argparse.ArgumentParser()
parser.add_argument("--luau", required=True)
args = parser.parse_args()
source = (Path(__file__).resolve().parents[1] / "loader-modes285-r6-test.lua").read_text(encoding="utf-8")
helper = source.split("local autoHelper=[====================[", 1)[1].split("]====================]", 1)[0]
program = r'''
local E,files,queued={}, {}, {}
local userId=4466249468
local player={UserId=userId}
player.OnTeleport={Connect=function(_,callback)
    player.teleportCallback=callback
    return {Disconnect=function()end}
end}
local players={LocalPlayer=player}
local game={GameId=7074860883,JobId="origin"}
game.Loaded={Wait=function()
    game.GameId=7074860883
    game.JobId="destination"
end}
function game:IsLoaded()return self.GameId~=0 end
function game:GetService(name)
    if name=="Players"then return players end
    if name=="HttpService"then return {JSONDecode=function(_,raw)
        assert(raw=="enabled")
        return {autoExecute=true,userId=userId}
    end}end
    error(name)
end
local task={spawn=function(f)f()end,wait=function()end}
local Enum={TeleportState={Started="Started",Failed="Failed"}}
local a={game=game,task=task,Enum=Enum,getgenv=function()return E end,
    readfile=function(path)return assert(files[path],path)end,
    queue_on_teleport=function(code)queued[#queued+1]=code end,
    warn=function(message)error(message)end}
setmetatable(a,{__index=_G})
local helper=assert(loadstring([==========[__HELPER__]==========]))
setfenv(helper,a)
local start=helper()
local session=start(userId)
assert(session.queued and #queued==1)
player.teleportCallback(Enum.TeleportState.Started)
assert(#queued==2,"teleport start must refresh the queued script")
files["VykronHub/Modes285-test/"..userId..".json"]="enabled"
files["VykronHub/Modes285-test/Hub.luau"]="VykronHub-Loader/test/arise-modes285/loader-modes285-r6-test.lua"
local launches=0
a.loadstring=function(value)
    assert(value==files["VykronHub/Modes285-test/Hub.luau"])
    return function()launches+=1 end
end
game.GameId=0
local continuation=assert(loadstring(queued[#queued]))
setfenv(continuation,a)
continuation()
assert(launches==1 and E.__VykronModes285ResumeJob=="destination","resume did not launch")
print("MODES285_AUTOEXECUTE_PASS")
'''.replace("__HELPER__", helper)
with tempfile.TemporaryDirectory() as temp:
    path = Path(temp) / "test.luau"
    path.write_text(program, encoding="utf-8")
    subprocess.run([args.luau, str(path)], check=True)
