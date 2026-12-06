from pathlib import Path
import subprocess,json,base64,hashlib,sys
src=Path(__file__).resolve().parent.parent;out=src/'dist/test-quiet166-integrity';out.mkdir(parents=True,exist_ok=True)
loader=(src/'loader.lua').read_text(encoding='utf-8');inner=loader.split('local source=[=====[',1)[1].split(']=====]',1)[0]
(out/'loader-inner.luau').write_text(inner,encoding='utf-8')
luau=Path(sys.argv[1]).resolve();compiler=luau.with_name('luau-compile.exe')
for path in [src/'loader.lua',out/'loader-inner.luau']:
 q=subprocess.run([str(compiler),'--null',str(path)],capture_output=True,text=True);assert q.returncode==0,q.stderr
helper=inner[inner.index('-- LICENSED CHUNKS 139:'):inner.index('-- END LICENSED CHUNKS 139')]
payload=('return true -- é\n'*160000).encode()
sha=hashlib.sha256(payload).hexdigest();size=131072;chunks=[base64.b64encode(payload[i:i+size]).decode()for i in range(0,len(payload),size)]
program='local quietStartup=true\nlocal encoded={'+','.join(json.dumps(x) for x in chunks)+'}\n'+f'local expectedHash="{sha}";local totalBytes={len(payload)}\n'+r'''
local checks=0;local function check(v,m)assert(v,m);checks+=1 end
local mode="ok";local calls=0;local restartCount=0
local env={};local status={};local gui={Enabled=false}
local workers={};local inside=0;local canceled={};local active,peak=0,0
local function resume(co)if not canceled[co]and coroutine.status(co)~="dead"then inside+=1;local ok,err=coroutine.resume(co);inside-=1;assert(ok,err)end end
local task={spawn=function(fn)local co=coroutine.create(fn);workers[#workers+1]=co;resume(co);return co end,
 wait=function(dt)if inside>0 then coroutine.yield()else for _,co in ipairs(workers)do resume(co)end end;return dt or 0.01 end,
 cancel=function(co)canceled[co]=true end}
local function loaderPresent()return true end
local function loaderSeconds()return os.clock()end
local function transferProgress(stage)status.Text="Downloading "..stage.completedParts end
local function networkNote()end
local function identifyPost(route,body,allowed)
 calls+=1
 if route=="/v1/script-manifest"then
  restartCount+=1
  return 200,{ok=true,version=1,encoding="base64",sha256=expectedHash,bytes=totalBytes,chunkBytes=131072,chunks=#encoded}
 end
 if mode=="denied"then return 403,{erro="KEY_REVOGADA"}end
 if mode=="changed"and restartCount==1 then return 409,{erro="SCRIPT_CHANGED"}end
 if mode=="alwayschanged"then return 409,{erro="SCRIPT_CHANGED"}end
 active+=1;peak=math.max(peak,active);task.wait();if body.index%4==0 then task.wait()end;active-=1
 local n=body.index;local bytes=math.min(131072,totalBytes-n*131072)
 local row={ok=true,sha256=expectedHash,index=n,offset=n*131072,bytes=bytes,totalBytes=totalBytes,data=encoded[n+1]}
 if mode=="index"then row.index=n+1 elseif mode=="offset"then row.offset=1 elseif mode=="hash"then row.sha256=string.rep("a",64)
 elseif mode=="bytes"then row.bytes=1 elseif mode=="bad64"then row.data="!!!!" elseif mode=="tamper"and n==0 then row.data="A"..row.data:sub(2)end
 return 200,row
end
''' +helper+r'''
check(transferSHA256("")=="e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855","SHA256 empty vector")
check(transferSHA256("abc")=="ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad","SHA256 abc vector")
check(transferSHA256("abc",function()return false end)==nil,"SHA verification respects cancellation")
check(transferBase64("AAHDqQ==")==string.char(0,1,195,169),"base64 preserves zero and UTF8 bytes")
check(transferBase64("!!!!")==nil and transferBase64("A===")==nil,"invalid base64 refused")
local code,reply,source=downloadParts({sessao="SYNTHETIC",dispositivo="SYNTHETIC"},function()return true end)
check(code==200 and #source==totalBytes and transferSHA256(source)==expectedHash,"full-sized transfer rebuilt with exact SHA256")
check(not gui.Enabled and calls==#encoded+1,"progress visible and each part fetched once")
check(status.Text=="Step 3"or status.Text:find("Arquivo conferido",1,true)~=nil,"successful verification explicitly moves to opening stage")
for _,bad in ipairs({"index","offset","hash","bytes","bad64"})do
 mode=bad;code,reply=downloadParts({},function()return true end)
 check(code==409 and reply.erro=="SCRIPT_TRANSFER_INVALID","invalid part refused: "..bad)
end
mode="tamper";code,reply=downloadParts({},function()return true end)
check(code==409 and reply.erro=="SCRIPT_INTEGRITY","same-length altered payload cannot pass digest")
mode="denied";code,reply=downloadParts({},function()return true end)
check(code==403 and reply.erro=="KEY_REVOGADA","license denial propagated without assembly")
mode="changed";restartCount=0;code=downloadParts({},function()return true end)
check(code==200 and restartCount==2,"one release change restarts with fresh manifest")
mode="alwayschanged";restartCount=0;code,reply=downloadParts({},function()return true end)
check(code==409 and reply.erro=="SCRIPT_CHANGED" and restartCount==2,"repeated release change cannot loop forever")
mode="ok";local before=calls;code,reply=downloadParts({},function()return false end)
check(code==409 and reply.erro=="REDE_CANCELADA" and calls==before+1,"cancel never starts part download")
check(peak==4,"actual scheduler limits in-flight download to four parts")
mode="ok";local nativeCalls=0
crypt={hash=function(data,algorithm)nativeCalls+=1;if data=="abc"then return "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"end;return expectedHash end}
code,reply=downloadParts({},function()return true end)
check(code==200 and nativeCalls==2 and env.__VykronHubLoaderStatus.hashMethod=="native","validated native hash accelerates full transfer")
crypt.hash=function(data)if data=="abc"then return "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"end;return string.rep("0",64)end
code=downloadParts({},function()return true end)
check(code==200 and env.__VykronHubLoaderStatus.hashMethod=="portable","wrong native digest falls back to verified portable SHA")
crypt.hash=function()while true do coroutine.yield()end end
code=downloadParts({},function()return true end)
check(code==200 and env.__VykronHubLoaderStatus.hashMethod=="portable","stalled native hash is bounded and falls back")
crypt=nil
local previous=-1;local reports=0
local hash=transferSHA256("abc",function()return true end,function(bytes,total)check(bytes>=previous and bytes<=total,"portable integrity progress monotonic");previous=bytes;reports+=1;return true end)
check(hash=="ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"and reports>=2,"portable SHA reports progress through completion")
print("PASS "..checks.." chunked loader integrity checks")
'''
(out/'regression.luau').write_text(program,encoding='utf-8')
q=subprocess.run([str(luau),str(out/'regression.luau')],capture_output=True,text=True,encoding='utf-8',timeout=100);(out/'tests.log').write_text(q.stdout+q.stderr,encoding='utf-8');print(q.stdout+q.stderr);assert q.returncode==0
(out/'VALIDACAO.json').write_text(json.dumps({'compiledOuterAndInner':True,'tests':q.stdout.strip(),'payloadBytes':len(payload),'sha256':hashlib.sha256((src/'loader.lua').read_bytes()).hexdigest()},indent=2),encoding='utf-8')
