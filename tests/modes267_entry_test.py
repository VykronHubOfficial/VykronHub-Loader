from pathlib import Path
import subprocess,sys,tempfile

root=Path(__file__).resolve().parents[1]
entry=(root/'loader-modes267-test.lua').read_text(encoding='utf-8')
program=r'''
local entry=[==========[@@ENTRY@@]==========]
local n=0;local function check(v,m)assert(v,m);n+=1 end
local function scenario(options)
 local E,reads,runs,nested={},0,0,0
 local files={['VykronHub/12345.json']='PRODUCTION_SENTINEL'}
 local calls=0
 if not options.noLicense then E.__VykronHubLicense={isValid=function()calls+=1;return not options.expired and not(options.expireAfterDownload and calls>1)end}end
 local payload='-- STUDYHUB-LICENSED-1 VYKRON-ARISE-FORGE-TEST267-R15\n';payload..=string.rep(' ',5528781-#payload)
 if options.corrupt then payload='short'end
 local env={getgenv=function()return E end,
   game={GetService=function(_,name)if name=='Players'then return{LocalPlayer={UserId=12345}}end;return{JSONDecode=function()error('no active profile in entry fixture')end}end,GameId=options.otherGame and 1 or 7074860883,HttpGet=function()return 'LOADER-ACTIVE255 fixture official flow'end},
   makefolder=function()end,writefile=function(p,s)files[p]=s end,readfile=function(p)
    if p=='VykronHub/Modes267-test/Arise.lua'then reads+=1;return payload end
    return files[p]
   end,
   listfiles=function()return {'VykronHub/Modes267-test/item.txt'}end}
 env.loadstring=function(code)
  if code=='LOADER-ACTIVE255 fixture official flow'then
   return function()
    local official=getfenv()
    local run=assert(official.loadstring('-- VYKRON-ARISE-FORGE-ACTIVE265\n-- STUDYHUB-LICENSED-1 authorized production response',options.cached and 'VykronCache252'or'VykronHubLicensed'))
    run()
   end
  end
  if code=='nested'then return function()nested+=1;getfenv().writefile('VykronHub/nested.json','nested')end end
  return function()
   runs+=1;local scope=getfenv();scope.writefile('VykronHub/12345.json','TEST_PROFILE')
   local f=assert(scope.loadstring('nested'));f()
   check(scope.listfiles('VykronHub')[1]=='VykronHub/item.txt','filesystem listing remains relative to test scope')
  end
 end
 setmetatable(env,{__index=getfenv()})
 local f=assert(loadstring(entry));setfenv(f,env);local ok=pcall(f)
 return ok,reads,runs,nested,files,E
end
local ok,reads,runs,nested,files,E=scenario({})
check(ok and reads==1 and runs==1 and nested==1,'licensed local entry and nested compilation run')
check(files['VykronHub/12345.json']=='PRODUCTION_SENTINEL','production profile preserved')
check(files['VykronHub/Modes267-test/12345.json']=='TEST_PROFILE'and files['VykronHub/Modes267-test/nested.json']=='nested','writes remain inside test namespace')
check(files['VykronHub/Modes267-test/AutoExecute.luau']:find('test-modes267',1,true),'entry provisions the test continuity helper')
check(files['VykronHub/AutoExecute.luau']==nil,'test helper never overwrites production continuity')
for _,case in ipairs({{noLicense=true},{expired=true},{otherGame=true}})do
 ok,reads,runs=scenario(case);check(not ok and runs==0,'unauthorized or wrong-game entry never executes the local runtime')
end
ok,reads,runs=scenario({cached=true});check(ok and runs==1,'verified cache compiler name still selects isolated test runtime')
ok,reads,runs=scenario({corrupt=true});check(not ok and reads==1 and runs==0,'incomplete artifact blocked')
ok,reads,runs=scenario({expireAfterDownload=true});check(not ok and runs==0,'license rechecked after download')
local boot=files['VykronHub/Modes267-test/Hub.luau'];local stamp=100;local requests={};local resumed=0
local bootEnv=setmetatable({os={time=function()return stamp end},game={HttpGet=function(_,url)table.insert(requests,url);return'current entry'end},loadstring=function(raw)assert(raw=='current entry');return function()resumed+=1 end end},{__index=getfenv()})
local resume=assert(loadstring(boot));setfenv(resume,bootEnv);resume();stamp=101;resume()
check(resumed==2 and requests[1]~=requests[2]and requests[1]:find('loader-modes267-test.lua?resume=100',1,true),'saved resume uses stable current path and evaluates a fresh cache key each run')
print('PASS '..n..' Modes267 licensed entry and isolated filesystem checks')
'''.replace('@@ENTRY@@',entry)
with tempfile.TemporaryDirectory()as directory:
    path=Path(directory)/'entry.luau';path.write_text(program,encoding='utf-8')
    result=subprocess.run([sys.argv[1],str(path)],capture_output=True,text=True,encoding='utf-8',timeout=30)
    print(result.stdout+result.stderr);sys.exit(result.returncode)
