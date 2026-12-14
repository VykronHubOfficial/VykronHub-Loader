from pathlib import Path
import subprocess,tempfile,sys
r=Path(__file__).resolve().parents[1];loader=(r/'loader.lua').read_text();module=(r/'key-store144.luau').read_text()
assert module.removesuffix('return newKeyStore144\n')in loader
assert loader.index('if not keyStore144.remember(')<loader.index('local function bindOriginal()')
assert loader.index('if code ~= 200 or type(reply)')<loader.index('if not keyStore144.remember(')
assert 'Policy.bindingEpoch(keyStore144.read()'in loader
assert 'local savedLicense144=keyStore144.read()'in loader and 'submit(true)'in loader
program='local makeStore=assert(loadstring([=============[\\n'.replace('\\n','\n')+module+']=============]))()\n'+r"""
local n=5;local function check(v,m)assert(v,m);n+=1 end
local A='ABCD-1234-EF01-5678';local B='FFFF-AAAA-1111-2222'
local function copy(x)if type(x)~='table'then return x end;local t={};for k,v in pairs(x)do t[k]=copy(v)end;return t end
local blobs,files={},{};local serial=0;local writes=0;local fail={};local silent={}
local function encode(x)serial+=1;local id='json'..serial;blobs[id]=copy(x);return id end
local function decode(x)assert(blobs[x],'Corrupt JSON');return copy(blobs[x])end
local function key(t)local k=type(t.byGame)=='table'and t.byGame['7']or t.lastKey or t.key;return type(k)=='string'and k:match('^%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x$')and k or nil end
local io={read=function(p)assert(files[p],'missing');return files[p]end,write=function(p,t)writes+=1;if fail[p]then error('write denied')end;if not silent[p]then files[p]=t end end,encode=encode,decode=decode,key=key}
local primary='VykronHub/license.json';local backup='VykronHub/license-backup.json';local legacy='AriseStudyHub/license.json'
local store=makeStore(io);check(next(store.read())==nil,'fresh executor has empty cache')
check(not store.remember(7,'invalid','arise')and writes==0,'invalid key never persisted')
check(store.remember(7,A,'arise',3),'valid key remembered before runtime loading')
check(files[primary]==files[backup],'primary and backup both verified')
local saved=store.read();check(saved.byGame['7']==A and saved.key==A and saved.lastKey==A,'legacy and game fields retained')
check(saved.bindingsByGame['7'].epoch==3,'authorized binding retained')
check(makeStore(io).read().byGame['7']==A,'fresh loader restores saved key after interrupted download')
files[primary]='corrupt';check(store.read().byGame['7']==A,'corrupt primary recovers backup')
files[primary]=nil;check(store.read().byGame['7']==A,'missing primary recovers backup')
check(store.update(function(c)c.byGame['8']=B;c.confirmedByGame={['7']=A}end),'readiness metadata update succeeds')
check(store.remember(7,B,'arise',4),'changing key succeeds')
saved=store.read();check(saved.byGame['7']==B and saved.byGame['8']==B,'other game keys preserved')
check(saved.confirmedByGame['7']==A and saved.confirmedByGame['7']~=saved.byGame['7'],'new key does not inherit old silent-ready confirmation')
local old=files[primary];silent[primary]=true
check(store.remember(7,A,'arise',5),'verified backup tolerates silently ignored primary write')
check(files[primary]==old and store.read().byGame['7']==A,'newer verified backup beats older valid primary')
silent[primary]=nil;fail[backup]=true
check(store.remember(7,B,'arise',6)and store.read().byGame['7']==B,'verified primary tolerates backup write failure')
fail[primary]=true;check(not store.remember(7,A,'arise',7),'both writes failing are reported')
check(store.read().byGame['7']==B,'failed write cannot replace last usable saved key')
fail={};silent[primary]=true;silent[backup]=true
check(not store.remember(7,A,'arise'),'silent no-op writes are detected by read-back')
silent={};files[primary]=nil;files[backup]=nil;files[legacy]=encode({key=A,byGame={['8']=B}})
check(store.read().key==A,'legacy key recovered even when old folder migration was skipped')
check(store.remember(7,A,'arise')and decode(files[primary]).byGame['8']==B,'migration preserves keys for other games')
check(decode(files[legacy]).byGame['7']==nil,'legacy file remains untouched')
print('PASS '..n..' verified key persistence, interrupted startup, backup and migration checks')
"""
with tempfile.NamedTemporaryFile('w',suffix='.luau',encoding='utf-8',delete=False)as f:f.write(program);p=Path(f.name)
try:
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8');print(q.stdout+q.stderr);sys.exit(q.returncode)
finally:p.unlink()
