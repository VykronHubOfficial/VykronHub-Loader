from pathlib import Path
import subprocess, sys, tempfile

root=Path(__file__).resolve().parents[1]
entry=(root/'loader-scheduler257-test.lua').read_text(encoding='utf-8')
test=r'''
local code=[======[@@ENTRY@@]======]
local checks=0
local function check(value,message)assert(value,message);checks+=1 end
local function scenario(options)
 local environment={};local E={};local reads,runs,validations=0,0,0
 if options.license~=false then E.__VykronHubLicense={isValid=function()validations+=1;return not options.expired and not(options.expireDuringDownload and validations>1)end}end
 local payload='-- STUDYHUB-LICENSED-1 VYKRON-ARISE-FORGE-TEST257\n'
 payload..=string.rep(' ',3694833-#payload)
 if options.short then payload='short'end
 environment.getgenv=function()return E end
 environment.game={GameId=options.otherGame and 1 or 7074860883,HttpGet=function(_,url,cached)
  reads+=1;check(url:find('/78d5fce7e2fdc5fbd3d6f60526a68b473312794a/Arise-Scheduler257.lua',1,true)~=nil and cached==false,'artifact uses pinned revision without remembered transport');return payload
 end}
 environment.loadstring=function(_,name)return function()
  runs+=1;check(E.__VykronForgeIsolated223 and E.__VykronSchedulerTest257,'test enters isolated profile namespace')
  if options.runtimeError then error('native test failure')end
 end end
 setmetatable(environment,{__index=getfenv()})
 local run=assert(loadstring(code));setfenv(run,environment)
 local ok=pcall(run)
 return ok,reads,runs,E
end
local ok,reads,runs,E=scenario({});check(ok and reads==1 and runs==1 and E.__VykronSchedulerTest257==nil,'licensed entry downloads and clears one-shot namespace flag')
for _,case in ipairs({{license=false},{expired=true},{otherGame=true}})do
 ok,reads,runs=scenario(case);check(not ok and reads==0 and runs==0,'wrong game or missing/expired authorization never downloads test')
end
ok,reads,runs=scenario({short=true});check(not ok and reads==1 and runs==0,'incomplete download cannot execute')
ok,reads,runs=scenario({expireDuringDownload=true});check(not ok and runs==0,'authorization is checked again after download')
ok,reads,runs,E=scenario({runtimeError=true});check(not ok and runs==1 and E.__VykronSchedulerTest257==nil,'failed runtime does not leave one-shot namespace selection')
print('PASS '..checks..' scheduler257 licensed entry, pinned download and namespace checks')
'''.replace('@@ENTRY@@',entry)
with tempfile.TemporaryDirectory()as directory:
 path=Path(directory)/'entry.luau';path.write_text(test,encoding='utf-8')
 result=subprocess.run([sys.argv[1],str(path)],capture_output=True,text=True,encoding='utf-8',timeout=30)
 print(result.stdout+result.stderr);sys.exit(result.returncode)
