from pathlib import Path
import hashlib,subprocess,sys,tempfile
r=Path(__file__).resolve().parent.parent
s=(r/'loader.lua').read_text(encoding='utf-8')
inner=s.split('local source=[=====[',1)[1].split(']=====]',1)[0]
helper=inner[inner.index('local function transferSHA256('):inner.index('local function transferBase64(')]
data='fast174-'*8192;expected=hashlib.sha256(data.encode()).hexdigest()
program=r'''
local n=0;local function check(v,m)assert(v,m);n+=1 end
local crypt,syn;local workers={};local canceled={};local inside=0;local ticks=0
local function resume(co)if not canceled[co]and coroutine.status(co)~='dead'then inside+=1;local ok,e=coroutine.resume(co);inside-=1;assert(ok,e)end end
local task={spawn=function(fn)local co=coroutine.create(fn);workers[#workers+1]=co;resume(co);return co end,
 wait=function(dt)ticks+=1;if inside>0 then coroutine.yield()else for _,co in ipairs(workers)do resume(co)end end;return dt or .01 end,
 cancel=function(co)canceled[co]=true end}
''' +helper+f'\nlocal data={data!r};local expected={expected!r}\n'+r'''
local abc='ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad'
local methods={};local function progress(_,_,method)methods[#methods+1]=method;return true end
local calls={};local function good(value)calls[#calls+1]='fast';return value=='abc'and abc or expected end
crypt={hash=good};syn={crypt={hash=good}}
check(transferVerifySHA256(data,expected,function()return true end,progress)==expected and #calls==2,'fast native provider validates and hashes without portable fallback')
check(methods[#methods]=='native','fast success keeps native verification method')
crypt.hash=function(v)calls[#calls+1]='bad';return v=='abc'and abc or string.rep('0',64)end
calls={};check(transferVerifySHA256(data,expected,function()return true end,progress)==expected and calls[1]=='bad'and calls[3]=='fast','second native provider is tried only after first fails')
local stalledCalls=0;local function stalled()stalledCalls+=1;while true do coroutine.yield()end end
crypt={hash=stalled};syn={crypt={hash=stalled}};ticks=0;methods={}
check(transferVerifySHA256(data,expected,function()return true end,progress)==expected,'stalled native provider falls back to portable integrity')
check(stalledCalls==1 and ticks<30,'duplicate native aliases are tried once with a bounded two-second wait')
check(methods[#methods]=='portable','portable method only used after native failure')
crypt={hash=good};syn=nil;calls={};methods={}
check(transferVerifySHA256(data,expected,function()return true end,progress)==expected and #calls==2 and methods[#methods]=='native','next opening returns to fast native path after a prior portable fallback')
crypt=nil;syn=nil;check(transferVerifySHA256(data,expected,function()return true end,progress)==expected,'executors without native hash retain portable verification')
check(transferVerifySHA256(data,expected,function()return false end,progress)==nil,'canceled authorization never completes verification')
crypt={hash=function(v)if v=='abc'then return abc end;return string.rep('0',64)end}
check(transferVerifySHA256(data,string.rep('1',64),function()return true end,progress)~=string.rep('1',64),'no fallback accepts a mismatching payload')
print('PASS '..n..' fast-first, fallback, deduplication, deadlines and integrity checks')
'''
with tempfile.NamedTemporaryFile('w',suffix='.luau',encoding='utf-8',delete=False)as f:f.write(program);p=Path(f.name)
try:
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=45);print(q.stdout+q.stderr);assert q.returncode==0
finally:p.unlink()
