"""Progress events describe received bytes; observers cannot bypass authorization."""
from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
module=(r/'cache147-client.luau').read_text(encoding='utf-8')
program='local create=(function()\n'+module+'\nend)()\n'+r'''
local payload='-- STUDYHUB-LICENSED-1\nreturn true';local sha=string.rep('a',64)
local active,denied=true,false;local files,index={},nil;local events={};local clock=0
local D={directory='test/',gameId=1,allowed=function()return active end,clock=function()return clock end,
 session=function()return{sessao='synthetic'}end,quote=function(s)return string.format('%q',s)end,
 readIndex=function()return index end,writeIndex=function(v)index=v end,
 read=function(p)return assert(files[p])end,write=function(p,v)files[p]=v end,
 sha256=function(s,expected,allowed,progress)progress(#s,#s);return s==payload and sha or string.rep('b',64)end,
 onProgress=function(stage,data)events[#events+1]={stage=stage,data=data}end}
D.post=function(route)
 if denied then return 403,{erro='ACESSO_BLOQUEADO'}end
 if route=='manifest'then return 200,{ok=true,version=2,encoding='base64',sha256=sha,bytes=#payload,
 chunkBytes=131072,chunks=1,deliveryId='vd_'..string.rep('a',32)..'.'..string.rep('b',16)}end
 clock+=2;return 200,payload
end
local n=0;local function check(v,m)assert(v,m);n+=1 end
local c=create(D);local first=c.open();local downloads={}
for _,event in ipairs(events)do if event.stage=='download'then downloads[#downloads+1]=event.data end end
check(#downloads==2 and downloads[1].bytes==0 and downloads[2].bytes==#payload,'one response reports zero then actual received bytes only')
check(downloads[2].elapsed==2,'download elapsed time is measured')
check(events[#events].stage=='complete'and not first.cacheHit,'completion is emitted only after verification')
events={};local second=c.open();local hasCache,hasDownload=false,false
for _,event in ipairs(events)do hasCache=hasCache or event.stage=='cache';hasDownload=hasDownload or event.stage=='download'end
check(second.cacheHit and second.downloadedBytes==0 and hasCache and not hasDownload,'warm cache emits cache verification without network progress')
events={};denied=true;check(not pcall(c.open)and #events==0,'denied manifest emits no successful transfer events')
denied=false;D.onProgress=function()error('observer failure')end
check(c.open().cacheHit,'broken visual observer cannot weaken verification or prevent valid authorized cache use')
active=false;check(not pcall(c.open),'observer failure never bypasses license validation')
print('PASS '..n..' truthful transfer progress and observer-isolation checks')
'''
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'cache250.luau';p.write_text(program,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=20)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
