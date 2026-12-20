from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
helper=(r/'profile-import-modes267.luau').read_text()
entry=(r/'loader-modes267-test.lua').read_text()
assert helper in entry, 'Packaged profile importer differs from tested source'
program=r'''
local start=assert(loadstring([==========[@@HELPER@@]==========]))()
local n=0;local function check(v,m)assert(v,m);n+=1 end
local function copy(t)if type(t)~='table'then return t end;local r={};for k,v in pairs(t)do r[k]=copy(v)end;return r end
local function scenario(failure)
 local objects={};local serial=0;local files={};local target='VykronHub/Modes267-test/'
 local function encode(t)serial+=1;local text='JSON'..serial;objects[text]=copy(t);return text end
 local function decode(s)assert(objects[s],'Invalid JSON');return copy(objects[s])end
 local main={userId=7,autoExecute=true,dungeon={enabled=true,mode='heavenly',checkpoint=1000,runes={'Token'}},ui={layout='Horizontal',width=900,language='PT'},castleAFKOriginal={AfkCastle=false},autoQuest={enabled=true,journey={mode='trial'},nativeAFK={AfkCastle=false}},houses={route={nextWorld=2}},autoBuy={pending={key='existing transaction receipt'}}}
 files['VykronHub/7.json']=encode(main);local production=files['VykronHub/7.json']
 files['VykronHub/Theme-7.json']=encode({version=1,userId=7,theme='mono'})
 files['VykronHub/Priorities-7.json']=encode({version=1,userId=7,config={enabled=true,order={'mode:heavenly','limitbreaker'},builds={limitbreaker=3}}})
 files['VykronHub/RunePresets-7.json']=encode({version=1,userId=7,selected=2,presets={}})
 files['VykronHub/Theme-8.json']='OTHER ACCOUNT'
 files['VykronHub/Keys.json']='SECRET';files['VykronHub/PortalRooms-7.json']='LIVE LEASE'
 files[target..'7.json']=encode({userId=7,ui={language='EN'}});local oldTest=files[target..'7.json']
 local failed=false
 local D={userId=7,read=function(p)assert(files[p],'missing');return files[p]end,decode=decode,encode=encode,mkdir=function()end,remove=function(p)files[p]=nil end,
  write=function(p,v)if failure and not failed and p==target..'Theme-7.json'then failed=true;error('disk failure')end;files[p]=v end}
 local ok,result=pcall(start,D)
 check(files['VykronHub/7.json']==production and files['VykronHub/Keys.json']=='SECRET','production profile and credentials never written')
 check(files[target..'Keys.json']==nil and files[target..'Theme-8.json']==nil and files[target..'PortalRooms-7.json']==nil,'only explicit account preferences copied')
 if failure then
  check(not ok and files[target..'7.json']==oldTest and files[target..'ActiveImport-7.json']==nil,'failed import restores existing test and leaves retry possible')
  check(files[target..'Theme-7.json']==nil,'failed import removes newly created partial preference')
  return
 end
 check(ok and result=='imported 4 preference files','all available allowed preference files imported')
 local saved=decode(files[target..'7.json'])
 check(saved.autoExecute and saved.dungeon.enabled and saved.dungeon.checkpoint==1000 and saved.ui.language=='PT','Auto Execute, switches, checkpoint and UI preferences retained')
 check(not saved.castleAFKOriginal and not saved.autoQuest.nativeAFK and not saved.autoQuest.journey and not saved.houses.route,'temporary native leases and in-flight mode routes omitted')
 check(saved.autoBuy.pending.key=='existing transaction receipt','unresolved transaction receipt retained to prevent duplicate spending')
 check(decode(files[target..'Theme-7.json']).theme=='mono'and decode(files[target..'Priorities-7.json']).config.builds.limitbreaker==3,'theme and priority builds retained')
 check(files[target..'ProfileBackup-active-import-7/7.json']==oldTest,'previous test profile backed up before replacement')
 local edited=encode({userId=7,ui={language='ES'}});files[target..'7.json']=edited
 check(start(D)=='already imported'and files[target..'7.json']==edited,'reexecution and teleport preserve later test edits')
end
scenario(false);scenario(true)
print('PASS '..n..' active-to-test preference import, isolation, backup, rollback and repeat-launch checks')
'''.replace('@@HELPER@@',helper)
with tempfile.TemporaryDirectory()as d:
 p=Path(d)/'test.luau';p.write_text(program,encoding='utf-8');q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8');print(q.stdout+q.stderr);raise SystemExit(q.returncode)
