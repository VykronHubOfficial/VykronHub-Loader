from pathlib import Path
import subprocess,sys,tempfile
root=Path(__file__).resolve().parents[1]
paths=list(root.glob('loader-modes267-*-test.lua'))
assert paths
program="local aliases={\n"+''.join('['+repr(p.name)+']=[==========['+p.read_text(encoding='utf-8')+']==========],\n'for p in paths)+"}\n"
program+=r'''
local n=0;local function check(v,m)assert(v,m);n+=1 end
for name,source in pairs(aliases)do
 local downloaded,started=0,0
 local env=setmetatable({os={time=function()return 12345 end},game={GameId=7074860883,HttpGet=function(_,url,cache)
  check(url=='https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes267/loader-modes267-test.lua?resume=12345'and cache==false,'old path resolves fresh stable test entry: '..name)
  downloaded+=1;return'canonical official authorization entry'
 end},readfile=function()error('old path must not inspect a newer private payload')end,
 loadstring=function(code)check(code=='canonical official authorization entry','existing authorization pipeline is delegated');return function()started+=1 end end},{__index=getfenv()})
 local run=assert(loadstring(source));setfenv(run,env);run()
 check(downloaded==1 and started==1,'one compatibility hop: '..name)
 env.game.GameId=1;check(not pcall(run)and downloaded==1,'foreign game never fetches or starts Arise')
end
print('PASS '..n..' stable-entry compatibility and stale queued-version checks')
'''
with tempfile.TemporaryDirectory()as d:
 p=Path(d)/'test.luau';p.write_text(program,encoding='utf-8');q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True);print(q.stdout+q.stderr);raise SystemExit(q.returncode)
