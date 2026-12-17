"""Actual generated attach: loader stays visible until final presentation readiness."""
from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
s=(r/'Panel250-Loader.lua').read_text(encoding='utf-8')
attach=s[s.index('function Controller:attach('):s.index('function Controller:hubClosed(')]
fixture=r'''
local now=1;local os={clock=function()return now end}
local env={__VykronCache147Started=0,__VykronCache147Timings={preExecuteMs=500,authMs=300}}
local Controller={};Controller.__index=Controller
function Controller:isValid()return self.active and env.__VykronHubLicense==self end
local callbacks={};local enabled=true
local gui=setmetatable({GetPropertyChangedSignal=function()return{Connect=function(_,f)callbacks[#callbacks+1]=f;return{Disconnect=function()end}end}end},{
 __index=function(_,k)if k=='Enabled'then return enabled end end,
 __newindex=function(_,k,v)if k=='Enabled'then local changed=enabled~=v;enabled=v;if changed then for _,f in ipairs(callbacks)do f()end end end end})
local keyStore144={update=function()end};local Policy={savedKey=function()return nil end}
local game={GameId=7074860883};local Http={JSONEncode=function()return'{}'end}
local completed=0;local panel250={setState=function(mode)assert(mode=='done');completed+=1 end}
local thread;local task={spawn=function(f)thread=coroutine.create(f);assert(coroutine.resume(thread))end,wait=function()coroutine.yield()end}
local function print()end
local manager={};local hub={state={layoutManager216=manager},destroy=function()end};env.__VykronHub=hub
'''+attach+r'''
local n=0;local function check(v,m)assert(v,m);n+=1 end
local c=setmetatable({active=true,hubId='arise'},Controller);env.__VykronHubLicense=c
c:attach(function()end)
check(c.ready and gui.Enabled,'early controller attachment does not hide the loader')
check(completed==0 and env.__VykronCache147FullResult==nil,'early attachment is never labeled completed presentation')
manager.ready=true;assert(coroutine.resume(thread));check(gui.Enabled,'mapped but not presented UI keeps loader visible')
manager.presented=true;manager.presentedAt248=2;now=2.05;assert(coroutine.resume(thread))
check(c.presentationComplete250 and not gui.Enabled and completed==1,'final presentation stamp completes visual progress and hides loader')
gui.Enabled=true;check(not gui.Enabled,'late UI callbacks cannot reopen a completed valid loader')
c.active=false;gui.Enabled=true;check(gui.Enabled,'invalid/closed license can still display an error instead of silently hiding it')
getfenv().print('PASS '..n..' generated split-panel readiness and late-visibility checks')
'''
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'visibility250.luau';p.write_text(fixture,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=20)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
