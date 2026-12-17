"""Readiness timing follows presentation completion, without blocking attach."""
from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
module=(r/'readiness249.luau').read_text(encoding='utf-8')
fixture='local observe=(function()\n'+module+'\nend)()\n'+r'''
local n=0;local function check(v,m)assert(v,m);n+=1 end
local now,current,hub,thread,reports=1,true,{state={layoutManager216={}}},nil,{}
local D={started=0,executionStarted=0.5,clock=function()return now end,
 hub=function()return hub end,current=function()return current end,
 spawn=function(fn)thread=coroutine.create(fn);assert(coroutine.resume(thread))end,
 wait=function()coroutine.yield()end,report=function(at,precision)reports[#reports+1]={at,precision}end}
observe(D);check(#reports==0 and coroutine.status(thread)=='suspended','attach returns before presentation is ready')
hub.state.layoutManager216.ready=true;assert(coroutine.resume(thread))
check(#reports==0,'mapped but hidden presentation is not ready')
hub.state.layoutManager216.presented=true;hub.state.layoutManager216.presentedAt248=2;now=2.04
assert(coroutine.resume(thread));check(#reports==1 and reports[1][1]==2 and reports[1][2]=='presentation-stamp','readiness uses final stamp without poll-delay inflation')
reports={};hub={state={layoutManager216={}}};observe(D);hub={state={layoutManager216={ready=true,presented=true,presentedAt248=3}}}
assert(coroutine.resume(thread));check(#reports==0 and coroutine.status(thread)=='dead','replaced hub cancels old observer')
reports={};hub={state={layoutManager216={}}};observe(D);current=false
assert(coroutine.resume(thread));check(#reports==0,'new loader session cancels old observer')
current=true;now=4;reports={};hub={state={layoutManager216={}}};observe(D);now=91
assert(coroutine.resume(thread));check(#reports==0 and coroutine.status(thread)=='dead','timeout never reports a false success')
now=1;reports={};hub={state={layoutManager216={ready=true,presented=true,presentedAt248=0.1}}};observe(D)
check(#reports==0,'stamp older than this execution is ignored')
hub.state.layoutManager216.presentedAt248=1.2;now=1.3;assert(coroutine.resume(thread))
check(#reports==1 and reports[1][1]==1.2,'fresh presentation stamp completes stale-stamp wait')
reports={};hub={state={layoutManager216={ready=true,presented=true}}};observe(D)
check(#reports==1 and reports[1][2]=='poll-50ms','older builds explicitly identify approximate polling precision')
print('PASS '..n..' presentation readiness observer checks')
'''
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'readiness249.luau';p.write_text(fixture,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=20)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
