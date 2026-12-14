from pathlib import Path
import subprocess,tempfile,sys
src=Path(__file__).resolve().parent.parent;out=src/'dist/test-ux141-policy';out.mkdir(parents=True,exist_ok=True)
s=(src/'loader.lua').read_text(encoding='utf-8');policy=s[s.index('-- RUNTIME DOWNLOAD POLICY 141'):s.index('-- END RUNTIME DOWNLOAD POLICY 141')]
ui=s[s.index('local UX='):s.index('-- END LOADER UX 141')]
program='local policy=[=============['+policy+']=============]\nlocal ui=[=============['+ui+']=============]\n'+r'''
local checks=0;local function check(v,m)assert(v,m);checks+=1 end
-- Transport/cache cases moved to tests/cache142.py; UI checks remain here.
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
