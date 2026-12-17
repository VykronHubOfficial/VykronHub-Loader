"""Actual Arise preview activation prefix: no discovery request, no weaker authorization."""
from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
s=(r/(sys.argv[2]if len(sys.argv)>2 else 'Cache147-Loader.lua')).read_text(encoding='utf-8')
launch=s[s.index('local function launch(key, automatic)'):s.index('    local function bindOriginal()')]
assert 'startupPost("/v1/jogo"' not in launch
assert 'identidade = deviceIdentity147' in launch
fixture=r'''
local busy=false;local gui={Enabled=true,Parent=true};local notice={};local UX={};local status={};local muted={}
local env={__VykronCache147Started=os.clock(),__VykronCache147Timings={}}
local game={GameId=7074860883};local player={UserId=1001};local bootstrap='official bootstrap'
local keyStore144={read=function()return{}end};local saves,accepts,stops,requests=0,0,0,0
local diskOK,acceptOK=true,true
keyStore144.remember=function()saves+=1;return diskOK end
local function loaderView()end;local function show()end
local function requestHttp()end;local function readfile()end;local function writefile()end
local function getDevice()return 'synthetic-device'end;local function waitForGameReady()return true end
local function licenseIdentity()return{hwid='synthetic-hwid'}end
local Policy={bindingEpoch=function()return 1 end};local function problem()return 'failed'end
local Controller={};Controller.__index=Controller
function Controller:accept()accepts+=1;return acceptOK end
function Controller:stop()self.active=false;stops+=1 end
local code=200;local reply={ok=true,protocolo=2,hub={id='arise'}}
local function startupPost(route,body)
 assert(route=='/v1/ativar');assert(body.gameId=='7074860883'and body.identidade.hwid=='synthetic-hwid')
 requests+=1;return code,reply,nil,os.clock()
end
'''+launch+'''
    return c
end
local function reset()busy=false;saves=0;accepts=0;stops=0;requests=0;diskOK=true;acceptOK=true end
reset();local c=launch('synthetic-key',true);assert(c and c.hubId=='arise'and saves==1 and requests==1 and accepts==1)
reset();code=403;assert(launch('synthetic-key',true)==nil and accepts==0 and saves==0 and stops==1)
reset();code=426;assert(launch('synthetic-key',true)==nil and accepts==0 and saves==0)
reset();code=200;reply.hub.id='other';assert(launch('synthetic-key',true)==nil and accepts==0 and saves==0)
reset();reply={ok=true,protocolo=2};assert(launch('synthetic-key',true)==nil and accepts==0 and saves==0)
reset();reply.hub={id='arise'};acceptOK=false;assert(launch('synthetic-key',true)==nil and saves==0)
reset();diskOK=false;assert(launch('synthetic-key',true)==nil and accepts==1 and stops==1)
print('PASS 7 auth148 authoritative activation and failed-authorization persistence checks')
'''
with tempfile.TemporaryDirectory()as d:
 p=Path(d)/'auth148.luau';p.write_text(fixture,encoding='utf-8')
 subprocess.run([sys.argv[1],str(p)],check=True)
