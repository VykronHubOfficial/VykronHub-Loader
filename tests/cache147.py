from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
module=(r/'cache147-client.luau').read_text()
fixture='local create=(function()\n'+module+'\nend)()\n'+r'''
local payload="-- STUDYHUB-LICENSED-1\nreturn true";local sha=string.rep('a',64)
local files,index={},nil;local sourceCalls,manifests=0,0;local active=true;local denied=false
local D={directory='test/',gameId=1,clock=os.clock,allowed=function()return active end,session=function()return{sessao='synthetic'}end,
 readIndex=function()return index end,writeIndex=function(v)index=v end,read=function(p)return files[p]end,write=function(p,v)files[p]=v end,
 quote=function(v)return string.format('%q',v)end,sha256=function(v)return v==payload and sha or string.rep('f',64)end}
D.post=function(route)
 if denied then return 403,{erro='ACESSO_BLOQUEADO'}end
 if route=='manifest'then manifests+=1;return 200,{ok=true,version=2,encoding='base64',sha256=sha,bytes=#payload,chunkBytes=131072,chunks=1,
 deliveryId='vd_'..string.format('%032x',manifests)..'.'..string.rep('b',16)}end
 sourceCalls+=1;return 200,payload
end
local c=create(D);local a=c.open();assert(not a.cacheHit and sourceCalls==1)
local b=c.open();assert(b.cacheHit and b.downloadedBytes==0 and sourceCalls==1)
assert(a.deliveryId~=b.deliveryId and a.source~=b.source)
files['test/1-'..sha..'.lua']='corrupt';assert(not c.open().cacheHit and sourceCalls==2)
denied=true;assert(not pcall(c.open));assert(sourceCalls==2);denied=false
payload..='\n-- updated';sha=string.rep('c',64);assert(not c.open().cacheHit and sourceCalls==3)
active=false;assert(not pcall(c.open))
active=true;local original=D.post;D.post=function()return 200,{ok=true,version=2,encoding='base64',sha256=sha,bytes=#payload,chunkBytes=131072,chunks=1,deliveryId='arbitrary code'}end
assert(not pcall(c.open));D.post=original
print('PASS 9 cache147 cold/warm cache, tracing, corruption, updates and authorization checks')
'''
with tempfile.TemporaryDirectory()as d:
 p=Path(d)/'cache147.luau';p.write_text(fixture)
 subprocess.run([sys.argv[1],str(p)],check=True)
