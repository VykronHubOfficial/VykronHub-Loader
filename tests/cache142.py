from pathlib import Path
import subprocess,tempfile,sys
r=Path(__file__).resolve().parent.parent
s=(r/'loader.lua').read_text(encoding='utf-8');policy=s[s.index('-- RUNTIME DOWNLOAD POLICY 141'):s.index('-- END RUNTIME DOWNLOAD POLICY 141')]
test=r"""
local count=0;local function check(v,m)assert(v,m);count+=1 end
local source="-- STUDYHUB-LICENSED-1\nreturn true"
local hash=string.rep("a",64)
local files,encoded={},{};local serial=0
local function manifest()return {ok=true,version=1,encoding="base64",sha256=hash,bytes=#source,chunkBytes=131072,chunks=math.ceil(#source/131072)}end
local function run(mode,preset)
 local prefs={language="PT",hideKey=true,keyLabel="unchanged",downloadModes=preset and {old="parts"}or nil}
 local calls={primary=0,alternative=0,parts=0,manifest=0,hash=0};local allowed=true
 local scope={preferences=prefs,env={},game={GameId=7074860883},loaderPresent=function()return allowed end,
 loaderView=function()end,compatibilityNotice=function()end,networkNote=function()end,
 Policy={classify=function(code)return(code==200 and"success"or code==401 and"reauth"or(code==403 or code==404)and"stop"or"retry")end},
 Http={JSONEncode=function(_,v)serial+=1;local key="JSON"..serial;encoded[key]=v;return key end},
 readfile=function(p)assert(files[p],"missing");return files[p]end,
 readJson=function(p)return encoded[files[p]]end,
 writefile=function(p,v)if mode=="diskfail"then error("disk failed")end;files[p]=v end,
 makefolder=function()end,delfile=function(p)files[p]=nil end,
 transferVerifySHA256=function(text,expected,can)calls.hash+=1;if mode=="cancelhash"then allowed=false end;return text==source and hash or string.rep("f",64)end,
 identifyPost=function(route,body,can,opts)
  check(can(),"network requires active online session")
  if route=="/v1/script-manifest"then calls.manifest+=1;if mode=="manifestdenied"then return 403,{erro="KEY_REVOGADA"}end;if mode=="manifest429"then return 429,{}end;if mode=="manifestdown"then return 0,{}end;return 200,manifest()end
  if opts.primaryOnly then calls.primary+=1;if mode=="denied"then return 403,{}end;if mode=="rate"then return 429,{}end
   if mode=="fallback"or mode=="parts"or mode=="allfailed"then return 0,{}end
   if mode=="invalid"then return 200,nil,"HTML",0 end
  else calls.alternative+=1;check(opts.skipPrimary,"alternate excludes already-failed primary")
   if mode=="parts"or mode=="allfailed"or mode=="invalid"then return 0,{}end
  end
  return 200,nil,source,0
 end,
 downloadParts=function()calls.parts+=1;if mode=="allfailed"then return 0,{}end;return 200,nil,source,0,manifest()end}
 setmetatable(scope,{__index=getfenv()})
 local f=assert(loadstring(policy.."\nreturn runtimeDownload"));setfenv(f,scope)
 local code,reply,text=f()({sessao="online-session",dispositivo="device"},function()return allowed end)
 return code,text,calls,prefs
end
local function reset()files={};encoded={};serial=0 end
reset();local code,text,calls,prefs=run("ok",true)
check(code==200 and text==source and calls.primary==1 and calls.parts==0,"cold startup is always direct even with old saved preference")
check(prefs.downloadModes==nil and prefs.language=="PT"and prefs.hideKey and prefs.keyLabel=="unchanged","only transfer preference removed")
check(files["VykronHub/RuntimeCache142/7074860883-"..hash..".lua"]==source,"verified protected runtime saved")
code,text,calls=run("ok");check(code==200 and calls.manifest==1 and calls.hash==1 and calls.primary==0,"warm startup revalidates online manifest and local digest without downloading runtime")
code,text,calls=run("manifestdenied");check(code==403 and text==nil and calls.primary==0,"revoked license cannot execute cached bytes")
code,text,calls=run("manifest429");check(code==429 and text==nil and calls.primary==0,"rate limit is not bypassed by cache")
files["VykronHub/RuntimeCache142/7074860883-"..hash..".lua"]="corrupted"
code,text,calls=run("ok");check(code==200 and calls.primary==1,"corrupted local blob downloads a fresh protected runtime")
source="-- STUDYHUB-LICENSED-1\nreturn 'new'";hash=string.rep("b",64)
code,text,calls=run("ok");check(code==200 and text==source and calls.primary==1,"changed manifest always downloads updated version")
check(files["VykronHub/RuntimeCache142/7074860883-"..string.rep("a",64)..".lua"]==nil,"only previous own cache blob removed after complete new write")
code,text,calls=run("cancelhash");check(code==0 and text==nil and calls.primary==0,"expiry during local integrity check cannot execute cache")
for _,mode in ipairs({"fallback","parts","allfailed","denied","rate","invalid","diskfail","manifestdown"})do
 reset();code,text,calls=run(mode,true)
 if mode=="fallback"then check(code==200 and calls.primary==1 and calls.alternative==1 and calls.parts==0,"fast then alternate direct")
 elseif mode=="parts"or mode=="invalid"then check(code==200 and calls.primary==1 and calls.alternative==1 and calls.parts==1,"parts are last fallback")
 elseif mode=="allfailed"then check(code==0 and text==nil,"failed transfers execute nothing")
 elseif mode=="denied"or mode=="rate"then check((code==403 or code==429)and calls.alternative==0 and calls.parts==0,"no alternatives after access denial or throttling")
 else check(code==200 and text==source,"disk or optional manifest outage does not reject an already-authorized full download")end
 check(files["VykronHub/license.json"]==nil,"cache never overwrites licensing")
end
print("PASS "..count.." cache142 version integrity authorization cancellation transport order and preference checks")
"""
program='local policy=[==============['+policy+']==============]\n'+test
with tempfile.NamedTemporaryFile('w',suffix='.luau',encoding='utf-8',delete=False)as f:f.write(program);p=Path(f.name)
try:
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=60);print(q.stdout+q.stderr);raise SystemExit(q.returncode)
finally:p.unlink()
