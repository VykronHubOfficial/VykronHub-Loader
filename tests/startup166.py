from pathlib import Path
import subprocess,sys,tempfile
s=(Path(__file__).resolve().parent.parent/'loader.lua').read_text(encoding='utf-8')
inner=s.split('local source=[=====[',1)[1].split(']=====]',1)[0]
policy=inner.split('local Policy = (function()',1)[1].split('return Policy',1)[0]+'return Policy'
code=r"""
local n=0;local function check(v,m)assert(v,m);n+=1 end
local f=assert(loadstring(policy));setfenv(f,setmetatable({Http={}}, {__index=getfenv()}));local p=f()
local key='1111-2222-3333-4444';local cache={key=key,confirmedByGame={['7074860883']=key}}
check(p.silentStartup(cache,7074860883),'confirmed same-game cache is quiet')
check(not p.silentStartup({key=key},7074860883),'first unconfirmed start remains visible')
local source='-- STUDYHUB-LICENSED-1\n-- TEST166\n'..string.rep('x',110)
local spec={userId=42,gameId=7074860883,hubId='arise',source=source,build='TEST166',bytes=#source,sha256=string.rep('a',64)}
check(p.testRuntime(spec,42,7074860883,'arise')==spec,'only server-authorized matching test scope accepted')
for _,args in ipairs({{41,7074860883,'arise'},{42,7074860884,'arise'},{42,7074860883,'other'}})do local result,err=p.testRuntime(spec,table.unpack(args));check(result==nil and err=='TEST_SCOPE_INVALID','scope mismatch rejected')end
local wrong=table.clone(spec);wrong.source='invalid';local result,err=p.testRuntime(wrong,42,7074860883,'arise');check(not result and err=='TEST_RUNTIME_INVALID','partial unlicensed source rejected')
check(p.testRuntime(nil,42,7074860883,'arise')==nil,'normal flow preserved without test context')
print('PASS '..n..' authenticated test scope and quiet startup checks')
"""
program='local policy=[==============['+policy+']==============]\n'+code
with tempfile.NamedTemporaryFile('w',suffix='.luau',encoding='utf-8',delete=False)as f:f.write(program);p=Path(f.name)
try:
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30);print(q.stdout+q.stderr);assert q.returncode==0
finally:p.unlink()
assert 'gui.Enabled=not quietStartup;notice.Text' in inner
assert 'if modes[key]=="parts"then' not in inner
assert inner.index('Policy.testRuntime(env.__VykronHubTestStartup')>inner.index('not c:accept(reply, startedAt)')
assert 'transferVerifySHA256(testRuntime.source,testRuntime.sha256,function()return c:isValid()end,progress)'in inner
print('PASS silent-stage guards, fast-first policy and post-authorization integrity placement')
