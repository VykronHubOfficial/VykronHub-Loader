from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
s=(r/'dist/loader-active252-core.lua').read_text(encoding='utf-8')
launch=s[s.index('local function launch(key, automatic)'):s.index('    local function bindOriginal()')]
fixture=r'''
local busy=false;local gui={Enabled=true,Parent=true};local notice={};local UX={};local status={};local muted={}
local env={};local game={GameId=7074860883};local player={UserId=1001};local bootstrap='bootstrap'
local keyStore144={read=function()return{}end};local saves,accepts,stops,requests,discoveries=0,0,0,0,0
local diskOK,acceptOK=true,true;keyStore144.remember=function()saves+=1;return diskOK end
local function loaderView()end;local function show()end;local panel250={setGame=function()end}
local function requestHttp()end;local function readfile()end;local function writefile()end
local function getDevice()return 'device'end;local function waitForGameReady()return true end
local function licenseIdentity()return{hwid='synthetic'}end
local Policy={bindingEpoch=function()return 1 end};local function problem()return 'failed'end
local Controller={};Controller.__index=Controller
function Controller:accept()accepts+=1;return acceptOK end
function Controller:stop()self.active=false;stops+=1 end
local code=200;local reply={ok=true,protocolo=2,hub={id='arise'}}
local function startupPost(route,body)
 if route=='/v1/jogo'then discoveries+=1;return 200,{ok=true,protocolo=2,hub={id='monster-hunters'}}end
 assert(route=='/v1/ativar'and body.identidade.hwid=='synthetic');requests+=1;return code,reply,nil,os.clock()
end
'''+launch+r'''
    return c
end
local n=0;local function check(v,m)assert(v,m);n+=1 end
local function reset()busy=false;saves=0;accepts=0;stops=0;requests=0;discoveries=0;diskOK=true;acceptOK=true end
reset();local c=launch('synthetic',true);check(c.hubId=='arise'and requests==1 and discoveries==0 and saves==1,'Arise skips duplicate discovery but still activates online')
for _,status in ipairs({403,426})do reset();code=status;check(launch('synthetic',true)==nil and accepts==0 and saves==0,'rejected activation cannot persist or execute')end
reset();code=200;reply.hub.id='other';check(launch('synthetic',true)==nil and accepts==0 and saves==0,'wrong game authorization is refused')
reset();reply.hub={id='arise'};diskOK=false;check(launch('synthetic',true)==nil and stops==1,'failed verified key persistence stops initialization')
reset();acceptOK=false;check(launch('synthetic',true)==nil and saves==0,'session acceptance cannot be bypassed by a 200 response')
reset();game.GameId=9483744964;reply.hub={id='monster-hunters'};c=launch('synthetic',true)
check(c and c.hubId=='monster-hunters'and discoveries==1 and requests==1 and saves==1,'other games retain native discovery and expected hub matching')
print('PASS '..n..' production activation and multigame compatibility checks')
'''
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'activation252.luau';p.write_text(fixture,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
