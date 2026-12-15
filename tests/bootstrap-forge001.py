from pathlib import Path
import subprocess,sys,tempfile
root=Path(__file__).resolve().parent.parent
launcher=(root/'launch-ui-test.lua').read_text(encoding='utf-8')
code=r"""
local n=0;local function check(v,m)assert(v,m);n+=1 end
local build='VYKRON-ARISE-FORGE-TEST228'
local function case(kind,resume)
 local E={};local calls={auth=0,starter=0,normal=0};local texts={};local profile={autoExecute=kind~='disabled'};local marker={userId=42,armed=kind~='stopped',expires=1000};local meta={build=build,bytes=200,sha256=string.rep('a',64)}
 local clock=0;local player={UserId=42};local count=0;local keyGui={Enabled=false}
 local function good()return true end
 if kind=='force'then E.__VykronForgeForce=true end
 if kind=='already'or kind=='force'then E.__VykronHubLicense={isValid=good};E.__VykronHub={state={build=build}}end
 if kind=='duplicate'then E.__VykronForgeLaunching='JOB'end
 local Players={LocalPlayer=kind=='early'and nil or player}
 local scope={getgenv=function()return E end,
 game={GameId=7074860883,JobId='JOB',IsLoaded=function()return true end,GetService=function(_,name)if name=='Players'then return Players elseif name=='HttpService'then return {JSONDecode=function(_,x)return texts[x]end}else return {SetCore=function()end}end end},
 os={time=function()return 10 end,clock=function()return clock end},task={wait=function()clock+=.25;Players.LocalPlayer=player end},
 readfile=function(path)if path:find('QuestTest',1,true)then texts[path]=marker elseif path:find('/42.json',1,true)then texts[path]=profile elseif path:find('Release-',1,true)then texts[path]=meta end;return path end,
 loadstring=function(path)
  if path:find('Auth-',1,true)then return function()
   calls.auth+=1
   if kind=='denied'then E.__VykronHubLicense={active=false,isValid=function()return false end};keyGui.Enabled=true;return end
   check(E.__VykronForgeStartup.hubId=='arise','test scoped before authentication')
   E.__VykronHubLicense={active=true,ready=true,isValid=good};E.__VykronHub={state={build=build}}
  end elseif path:find('Iniciar-',1,true)then return function()calls.starter+=1;check(E.__VykronHubLicense:isValid(),'starter requires a valid session')end
  elseif path:find('/Loader.luau',1,true)then return function()calls.normal+=1 end end
  return function()error('unexpected executable '..path)end
 end}
 -- Runtime content is fetched from the cache, without synthesizing authorization.
 local read=scope.readfile;scope.readfile=function(path)if path:find('Arise-2.0-',1,true)then return string.rep('x',100)..build..string.rep('x',200-100-#build)end;return read(path)end
 setmetatable(scope,{__index=getfenv()});local f=assert(loadstring(launcher));setfenv(f,scope);local ok=pcall(f,resume)
 return calls,E,ok,keyGui
end
for _,kind in ipairs({'first','early','force'})do local c,e,ok=case(kind,true);check(ok and c.auth==1 and c.starter==1 and c.normal==0,'direct authenticated resume never starts production Hub: '..kind);check(e.__VykronForgeStartup==nil and e.__VykronForgeLaunching==nil,'startup context cleaned after success')end
local c,e,ok=case('already',false);check(ok and c.auth==0 and c.starter==1,'same current licensed build only rearms, without a second Hub')
c,e,ok=case('disabled',true);check(ok and c.auth==0 and c.starter==0,'Auto Execute OFF respected')
c,e,ok=case('stopped',true);check(ok and c.auth==0 and c.normal==1,'disarmed test returns to ordinary authenticated loader')
c,e,ok=case('duplicate',true);check(ok and c.auth==0 and c.starter==0,'duplicate queued starts coalesce')
c,e,ok,gui=case('denied',true);check(not ok and c.starter==0 and gui.Enabled,'license rejection never starts test and keeps error visible');check(e.__VykronForgeStartup==nil and e.__VykronForgeLaunching==nil,'failed start can be retried cleanly')
print('PASS '..n..' direct-start, early-player, quiet-resume and license gating checks')
"""
program='local launcher=[==============['+launcher+']==============]\n'+code
with tempfile.NamedTemporaryFile('w',suffix='.luau',encoding='utf-8',delete=False)as f:f.write(program);p=Path(f.name)
try:
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30);print(q.stdout+q.stderr);sys.exit(q.returncode)
finally:p.unlink()
