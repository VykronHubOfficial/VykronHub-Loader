from pathlib import Path
import subprocess,sys
root=Path(__file__).resolve().parents[1]
s=(root/'loader.lua').read_text(encoding='utf-8')
a=s.index('local bootstrap = [====[')+len('local bootstrap = [====[');b=s.index(']====]',a);boot=s[a:b]
out=root/'dist/test-autoexecute143';out.mkdir(parents=True,exist_ok=True)
program='local bootstrap=[=============['+boot+']=============]\n'+r'''
local checks=0
local function check(value,message)assert(value,message)checks+=1 end
local env,files={},{}
local queued,loaded,wrong=0,0,0
local function signal()
 local x={connections={}}
 function x:Connect(fn)local c={Connected=true,fn=fn};function c:Disconnect()self.Connected=false end;table.insert(self.connections,c)return c end
 function x:Fire(v)for _,c in ipairs(self.connections)do if c.Connected then c.fn(v)end end end
 return x
end
local function player(id)return {UserId=id,OnTeleport=signal()}end
local Players={LocalPlayer=player(17)}
local Http={}function Http:JSONDecode(value)return value end
local game={GameId=10782485632,JobId='same-server'}
function game:IsLoaded()return true end
function game:GetService(name)if name=='Players'then return Players elseif name=='HttpService'then return Http end end
local p='VykronHub/Profiles/10782485632_17.json'
local cached='VykronHub/Profiles/Loader_10782485632.luau'
files[p]={userId=17,autoExecute=true};files[cached]='SKY_LOADER'
files['VykronHub/Loader.luau']='WRONG_ARISE'
files['VykronHub/AutoExecute.luau']='WRONG_ARISE'
local realLoad=loadstring
local scope={game=game,getgenv=function()return env end,Enum={TeleportState={Started='started',Failed='failed'}},warn=function()end,
 readfile=function(path)assert(files[path],'Missing cache: '..path)return files[path]end,
 queue_on_teleport=function(code)queued+=1;check(code:find('Profiles/AutoExecute_10782485632.luau',1,true)~=nil,'Queue uses isolated game cache')end,
 loadstring=function(text)if text=='SKY_LOADER'then return function(resume)check(resume==true,'Resume flag reaches authenticated loader');loaded+=1 end elseif text=='WRONG_ARISE'then wrong+=1;error('Cross-game file used')else return realLoad(text)end end}
setmetatable(scope,{__index=getfenv()})
local fn=assert(realLoad(bootstrap));setfenv(fn,scope)
local one=fn(17,false,'10782485632')
check(one.queued and queued==1,'Enable arms continuation')
check(fn(17,false,'10782485632')==one and queued==1,'Repeated enable does not duplicate queue')
local resumed=fn(17,true,'10782485632')
check(resumed==one and loaded==1,'Existing session must not suppress resume')
fn(17,true,'10782485632');check(loaded==1,'Duplicate resume does not launch twice')
one.connection:Disconnect()
fn(17,true,'10782485632');check(loaded==1,'Controller replacement does not duplicate a queued resume')
Players.LocalPlayer=player(17)
local two=fn(17,true,'10782485632')
check(two~=one and loaded==2,'Same JobId with a new player resumes again')
check(not one.connection.Connected,'Old player connection retired')
check(wrong==0,'Shared legacy Arise files are never executed')
files[p].autoExecute=false;local before=queued
check(fn(17,true,'10782485632')==nil and queued==before,'Disabled preference prevents resume')
files[p].autoExecute=true
check(fn(99,true,'10782485632')==nil,'Other account cannot resume this profile')
Players.LocalPlayer=player(17);files[cached]=nil
local failed=fn(17,true,'10782485632')
check(failed.resumed==false and failed.resumeProblem~=nil,'Missing loader permits a retry')
files[cached]='SKY_LOADER';fn(17,true,'10782485632')
check(loaded==3,'Loader cache recovery retries in the same context')
Players.LocalPlayer=player(17)
scope.queue_on_teleport=function()error('queue unavailable')end
local bad=fn(17,false,'10782485632')
check(not bad.queued and bad.problem:find('queue unavailable',1,true),'Queue failures are explicit')
Players.LocalPlayer=player(17);scope.queue_on_teleport=nil;scope.queueonteleport=function()queued+=1 end
check(fn(17,false,'10782485632').queued,'Alternate queueonteleport spelling supported')
print('PASS '..checks..' Auto Execute context and cache checks')
'''
p=out/'autoexecute.luau';p.write_text(program,encoding='utf-8')
r=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True)
print(r.stdout+r.stderr)
assert r.returncode==0
