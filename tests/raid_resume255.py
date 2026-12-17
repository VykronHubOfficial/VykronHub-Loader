"""The actual per-game queued helper preserves raid travel without Auto Execute."""
from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
entry=(r/'loader.lua').read_text(encoding='utf-8')
boot=entry.split('local bootstrap = [====[',1)[1].split(']====]',1)[0]
program='local source=[============= ['.replace(' [','[')+boot+']=============]\n'+r'''
local n=0;local function check(v,m)assert(v,m);n+=1 end
local profile={userId=17,autoExecute=false,raidTravel={originWorld=2,phase='going',expiresAt=1000}}
local env,queued,loaded={},0,0;local valid=true
env.__VykronHubLicense={isValid=function()return valid end}
local player={UserId=17,OnTeleport={Connect=function()local c={Connected=true};function c:Disconnect()self.Connected=false end;return c end}}
local game={GameId=7074860883,JobId='job1',IsLoaded=function()return true end}
function game:GetService(name)if name=='Players'then return{LocalPlayer=player}else return{JSONDecode=function()return profile end}end end
local scope={game=game,getgenv=function()return env end,workspace={GetServerTimeNow=function()return 100 end},
 Enum={TeleportState={Started='started',Failed='failed'}},warn=function()end,
 readfile=function(path)if path=='VykronHub/17.json'then return'profile'end;check(path=='VykronHub/Profiles/Loader_7074860883.luau','resume never reads generic loader');return'CURRENT'end,
 queue_on_teleport=function(code)check(code:find('Profiles/AutoExecute_7074860883.luau',1,true)~=nil,'queue targets per-game helper');queued+=1 end,
 loadstring=function(text)check(text=='CURRENT','current source only');return function(resume)check(resume==true,'resume flag retained');loaded+=1 end end}
setmetatable(scope,{__index=getfenv()});local f=assert(loadstring(source));setfenv(f,scope)
check(f(17,false,'7074860883').queued,'departure arms with Auto Execute off')
f(17,true,'7074860883');f(17,true,'7074860883');check(loaded==1,'duplicate callbacks execute current loader once')
profile.raidTravel.phase='returning';game.JobId='job2';check(f(17,true,'7074860883').queued and loaded==2,'return resumes in the next job')
profile.raidTravel.phase='arrived';check(f(17,true,'7074860883')==nil,'stationary raid does not keep continuation enabled')
profile.raidTravel.phase='going';profile.raidTravel.expiresAt=99;check(f(17,true,'7074860883')==nil,'expired route does not resume')
profile.raidTravel.expiresAt=1000;valid=false;game.JobId='job3';local before=queued;f(17,false,'7074860883');check(queued==before,'invalid license cannot arm')
print('PASS '..n..' actual per-game raid continuation checks')
'''
with tempfile.TemporaryDirectory()as directory:
 p=Path(directory)/'raid255.luau';p.write_text(program,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
