from pathlib import Path
import subprocess,tempfile,sys
src=Path(__file__).resolve().parent.parent;out=src/'dist/test-ux141-policy';out.mkdir(parents=True,exist_ok=True)
s=(src/'loader.lua').read_text(encoding='utf-8');policy=s[s.index('-- RUNTIME DOWNLOAD POLICY 141'):s.index('-- END RUNTIME DOWNLOAD POLICY 141')]
ui=s[s.index('local UX='):s.index('-- END LOADER UX 141')]
program='local policy=[=============['+policy+']=============]\nlocal ui=[=============['+ui+']=============]\n'+r'''
local checks=0;local function check(v,m)assert(v,m);checks+=1 end
local function policyCase(kind,preset)
 local prefs={language="PT",hideKey=true,downloadModes=preset and {["7074860883"]="parts"}or nil}
 local normal,parts,saved,warning=0,0,nil,nil;local options;local present=true;local allowed=true
 local scope={preferences=prefs,game={GameId=7074860883},Policy={classify=function(code,reply)if code==403 then return "stop"elseif code==401 then return "reauth"elseif code==200 then return "success"else return "retry"end end},
 loaderPresent=function()return present end,loaderView=function()end,compatibilityNotice=function(v)warning=v end,networkNote=function()end,
 Http={JSONEncode=function(_,v)saved=v;return "ENCODED"end},writefile=function()end,
 identifyPost=function(_,_,_,opts)normal+=1;options=opts;if kind=="normal"then return 200,nil,"-- STUDYHUB-LICENSED-1\nOK",0 end
 if kind=="denied"then return 403,{erro="KEY_REVOGADA"}elseif kind=="session"then return 401,{erro="SESSAO_INVALIDA"}elseif kind=="rate"then return 429,{erro="MUITAS_TENTATIVAS"}elseif kind=="invalid"then return 200,nil,"HTML",0 end
 if kind=="cancel"then allowed=false end;return 0,{erro="REDE_TIMEOUT"},nil,0 end,
 downloadParts=function()parts+=1;if kind=="partsfailed"then return 0,{erro="REDE_TIMEOUT"}end;return 200,nil,"-- STUDYHUB-LICENSED-1\nOK",0 end}
 setmetatable(scope,{__index=getfenv()});local fn=assert(loadstring(policy.."\nreturn runtimeDownload"));setfenv(fn,scope)
 local code,reply=fn()({},function()return allowed end)
 return code,reply,normal,parts,saved,warning,options,prefs
end
local code,reply,n,p,saved,warn,opts=policyCase("normal")
check(code==200 and n==1 and p==0 and saved.downloadModes["7074860883"]=="normal","normal path stays fast and clears stale parts preference")
check(opts.total==8 and opts.primaryOnly,"normal attempt bounded to one client and eight seconds")
code,reply,n,p,saved,warn=policyCase("timeout")
check(code==200 and p==1 and warn==false,"timeout switches with visible compatibility notice")
check(saved.language=="PT"and saved.hideKey and saved.downloadModes["7074860883"]=="parts","only successful fallback saves mode and preserves preferences")
code,reply,n,p,saved,warn=policyCase("timeout",true)
check(code==200 and n==1 and p==1 and warn==false,"remembered fallback still tries fast route first")
code,reply,n,p,saved=policyCase("partsfailed")
check(code==0 and not saved,"failed compatibility mode is never persisted")
for _,kind in ipairs({"denied","session","rate","cancel"})do code,reply,n,p=policyCase(kind);check(p==0,"no fallback around auth, rate limit or cancellation: "..kind)end
code,reply,n,p=policyCase("invalid");check(code==200 and p==1,"malformed successful body uses licensed parts")
-- Execute the actual UI implementation against observable GUI nodes.
local nodes={};local captured;local files={};local clipboard;local heartbeat
local function node(props)props=props or{};props.Activated={Connect=function(_,f)props.click=f end};return props end
local scope={status=node({Text=""}),button=node(),panel={},gui={Parent=true,Enabled=true,Destroying={Connect=function()end}},muted="MUTED",cyan="CYAN",
 env={__VykronHubLoaderNetwork={requests={{stage="/v1/script",result="timeout",transport="request",status=0,elapsed=8000,sessao="SECRET",key="SECRET",Body="SECRET"}}}},
 game={GameId=7074860883},Http={JSONEncode=function(_,value)captured=value;return "SAFE_JSON"end},
 UDim2={fromOffset=function(x,y)return {X=x,Y=y}end,fromScale=function(x,y)return {X=x,Y=y}end},Color3={fromRGB=function(...)return {...}end},Enum={Font={GothamMedium="FONT"}},
 RunService={Heartbeat={Connect=function(_,f)heartbeat=f;return {Disconnect=function()end}end}},
 create=function(class,parent,props)local n=node(props);nodes[props.Name or tostring(#nodes+1)]=n;return n end,
 label=function(parent,text,x,y,w,h,size,color)local n=node({Text=text,x=x,y=y,w=w,h=h});nodes[#nodes+1]=n;return n end,round=function()end,
 writefile=function(path,data)files[path]=data end,setclipboard=function(data)clipboard=data end}
setmetatable(scope,{__index=getfenv()});local fn=assert(loadstring(ui.."\nreturn UX,loaderView,compatibilityNotice"));setfenv(fn,scope);local ux,view,notice=fn()
view("download","TEST",0.5)
check(nodes.LoadProgress.Visible and nodes.Fill.Size.X==0.5 and scope.button.Text=="BAIXANDO...","real progress uses actual fraction and matching button")
view("integrity","TEST",nil);heartbeat(.5)
check(nodes.Fill.Size.X==0.25 and scope.button.Text=="CONFERINDO...","unknown-duration stages animate without false percentage")
view("error","FAIL")
check(scope.button.Active and scope.button.Text=="TENTAR NOVAMENTE"and nodes.CopyDiagnostic.Visible and not nodes.LoadProgress.Visible,"failure exposes retry and diagnostics")
ux.errorCode="REDE_TIMEOUT";nodes.CopyDiagnostic.click()
check(clipboard=="SAFE_JSON" and files["VykronHub/loader-diagnostic.json"]=="SAFE_JSON","diagnostic can be copied and saved")
check(captured.requests[1].sessao==nil and captured.requests[1].key==nil and captured.requests[1].Body==nil and captured.errorCode=="REDE_TIMEOUT","diagnostic includes only whitelisted metadata")
view("opening","Opening",nil);check(not nodes.CopyDiagnostic.Visible and scope.button.Text=="ABRINDO...","opening is distinct from verification")
print("PASS "..checks.." runtime download policy and loader UI checks")
'''
p=out/'policy-ui.luau';p.write_text(program,encoding='utf-8');q=subprocess.run([str(Path(sys.argv[1]).resolve()),str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30);(out/'policy-ui.log').write_text(q.stdout+q.stderr,encoding='utf-8');print(q.stdout+q.stderr);assert q.returncode==0
