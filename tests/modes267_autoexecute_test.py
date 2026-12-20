from pathlib import Path
import subprocess,tempfile,sys
r=Path(__file__).resolve().parents[1]
helper=(r/'autoexecute-modes267-test.luau').read_text()
program=r'''
local helper=[==========[@@HELPER@@]==========]
local n=0;local function check(v,m)assert(v,m);n+=1 end
local E={};local queued={};local callback;local disconnected=0
local player={UserId=7,OnTeleport={Connect=function(_,fn)callback=fn;return{Disconnect=function()disconnected+=1 end}end}}
local env=setmetatable({getgenv=function()return E end,game={JobId='old',GetService=function()return{LocalPlayer=player}end},Enum={TeleportState={Failed='failed'}},queue_on_teleport=function(code)queued[#queued+1]=code end},{__index=getfenv()})
local run=assert(loadstring(helper));setfenv(run,env);local start=run();local session=start(7)
check(session.queued and #queued==1,'test helper arms an actual teleport queue')
session.arm();check(#queued==1,'repeated arming cannot queue duplicate entries')
local saved=0;session.beforeTeleport=function()saved+=1 end;callback('failed');check(saved==1 and #queued==2,'failed teleport saves and rearms')
check(start(7)==session and #queued==2,'same job reuses its armed test session')
local direct=assert(loadstring(helper));setfenv(direct,env)
check(direct(7,false)==session,'actual core chunk(userId,false) calling convention returns a session')
local ok=pcall(start,8);check(not ok,'another user profile cannot be queued')
local function resume(profile,gameId,jobId,twice)
 local globals={};local fetched=0;local started=0
 local current="loadstring(game:HttpGet('https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes267/loader-modes267-test.lua',false))()"
 local a={getgenv=function()return globals end,task={spawn=function(f)f()end},readfile=function(path)
  if path=='VykronHub/Modes267-test/Hub.luau'then fetched+=1;return current end
  check(path=='VykronHub/Modes267-test/7.json','resume reads isolated test preferences');return'profile'end}
 a.game={GameId=gameId or 7074860883,JobId=jobId or'new',GetService=function()return{JSONDecode=function()if profile=='broken'then error('bad profile')end;return profile end}end,HttpGet=function(_,url)
 check(url=='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes267/loader-modes267-r2-test.lua','resume calls test entry rather than production');fetched+=1;return string.rep('entry',30)
 end}
 a.loadstring=function(source)check(source==current,'queued resume loads latest local test entry after revision changes');return function()started+=1 end end;setmetatable(a,{__index=getfenv()})
 local f=assert(loadstring(queued[1]));setfenv(f,a);f();if twice then f()end
 return fetched,started
end
local fetched,started=resume({autoExecute=true},nil,nil,true);check(fetched==1 and started==1,'enabled test resumes once through its authorized entry')
fetched,started=resume({autoExecute=false});check(fetched==0 and started==0,'OFF test preference prevents resume')
fetched=resume('broken');check(fetched==0,'broken preferences do not trigger production fallback')
fetched=resume({autoExecute=true},1);check(fetched==0,'other games cannot run this Arise-only test')
fetched=resume({autoExecute=true},nil,'old');check(fetched==0,'queue never reruns the old job')
local before=#queued;local disconnectedOld=false
E.__AriseAutoSession={version='test-modes267',jobId='old',connection={Disconnect=function()disconnectedOld=true end}}
local upgraded=start(7)
check(disconnectedOld and upgraded.version=='test-modes267-autoexec2'and #queued==before+1,'revision upgrade replaces stale same-job queue owner')
print('PASS '..n..' isolated test Auto Execute queue and teleport resume checks')
'''.replace('@@HELPER@@',helper)
with tempfile.TemporaryDirectory()as d:
 p=Path(d)/'test.luau';p.write_text(program,encoding='utf-8');q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8');print(q.stdout+q.stderr);raise SystemExit(q.returncode)
