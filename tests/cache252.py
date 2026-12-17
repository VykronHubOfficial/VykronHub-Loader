"""Production client: authoritative cache, fast source first and authenticated fallback."""
from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
module=(r/'cache252-client.luau').read_text(encoding='utf-8')
program='local create=(function()\n'+module+'\nend)()\n'+r'''
local payload='-- STUDYHUB-LICENSED-1\nreturn true';local digest=string.rep('a',64)
local active,files,index=true,{},nil;local manifests,sources,chunks=0,0,0;local mode='normal';local history={}
local D={directory='cache/',gameId=1,allowed=function()return active end,clock=os.clock,
 session=function()return{sessao='synthetic',dispositivo='synthetic'}end,quote=function(v)return string.format('%q',v)end,
 readIndex=function()return index end,writeIndex=function(v)index=v end,read=function(p)return assert(files[p])end,write=function(p,v)files[p]=v end,
 decode=function(v)return v end,sha256=function(text)return text==payload and digest or string.rep('f',64)end,
 onProgress=function(stage,data)history[#history+1]={stage=stage,data=data}end}
D.post=function(route,b)
 if route=='manifest'then manifests+=1
  if mode=='expired'then return 403,{erro='KEY_EXPIRADA'}end
  if mode=='unavailable'then return 503,{erro='SCRIPT_UNAVAILABLE'}end
  return 200,{ok=true,version=2,encoding='base64',sha256=digest,bytes=#payload,chunkBytes=131072,chunks=1,deliveryId='vd_'..string.format('%032x',manifests)..'.'..string.rep('a',16)}
 elseif route=='source'then sources+=1
  if mode=='fallback'then return 0,{erro='REDE_TIMEOUT'}end
  if mode=='denied'then return 403,{erro='ACESSO_BLOQUEADO'}end
  if mode=='changed'then return 409,{erro='SCRIPT_CHANGED'}end
  return 200,mode=='corrupt'and string.rep('x',#payload)or payload
 elseif route=='chunk'then chunks+=1;return 200,{ok=true,index=b.index,offset=0,sha256=digest,bytes=#payload,totalBytes=#payload,data=payload}end
end
local n=0;local function check(v,m)assert(v,m);n+=1 end
local c=create(D);local first=c.open();local second=c.open()
check(not first.cacheHit and second.cacheHit and second.downloadedBytes==0 and sources==1,'warm payload avoids source request')
check(manifests==2 and first.deliveryId~=second.deliveryId,'every cache hit gets fresh authorization and trace')
check(first.source~=second.source and not files['cache/1-'..digest..'.lua']:find('VYKRON-DELIVERY',1,true),'cache contains canonical source only')
files['cache/1-'..digest..'.lua']='bad';c.open();check(sources==2,'corrupt local cache is redownloaded')
files={};index=nil;mode='fallback';local f=c.open();check(not f.cacheHit and chunks==1,'timed-out fastest source falls back to authenticated chunks')
check(f.source:find('-- STUDYHUB-LICENSED-1',1,true)~=nil,'fallback verifies and returns complete licensed payload')
files={};index=nil;mode='denied';local before=chunks;local ok,err=pcall(c.open)
check(not ok and err.status==403 and chunks==before,'authorization denial never tries alternate transfer')
mode='changed';ok,err=pcall(c.open);check(not ok and err.code=='SCRIPT_CHANGED','release changes require a new manifest')
mode='normal';c.open();mode='expired';before=sources;ok,err=pcall(c.open)
check(not ok and err.code=='KEY_EXPIRADA'and sources==before,'expired license cannot execute a valid warm file')
mode='unavailable';check(not pcall(c.open),'offline/unavailable manifest never permits warm execution')
mode='corrupt';files={};index=nil;check(not pcall(c.open)and index==nil,'bad network source is neither cached nor returned')
mode='normal';D.write=function()error('disk unavailable')end;check(c.open().source:find('-- STUDYHUB-LICENSED-1',1,true)~=nil,'cache-write failure still allows this verified online execution')
active=false;check(not pcall(c.open),'local cancellation stops all execution')
print('PASS '..n..' production cache authorization, integrity and failover checks')
'''
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'cache252.luau';p.write_text(program,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
