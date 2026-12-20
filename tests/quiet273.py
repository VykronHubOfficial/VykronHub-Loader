"""Generated loader keeps confirmed starts quiet and reveals native error/retry UI."""
from pathlib import Path
import ast, re, subprocess, sys, tempfile

r=Path(__file__).resolve().parents[1]
s=(r/'dist/loader-active252-core.lua').read_text(encoding='utf-8')
official=(r/'loader.lua').read_text(encoding='utf-8')
assert '-- LOADER-QUIET273' in official
show=s[s.index('local function show(message)'):s.index('local busy = false')]
assert re.findall(r'gui\.Enabled\s*=\s*true',s)==['gui.Enabled = true']
assert 'quietStartup273=false' in show
assert s.index('local quietStartup273=')<s.index('local gui =')
policy=s[s.index('local Policy = (function()'):s.index('local Policy = (function()')+s[s.index('local Policy = (function()'):].index('end)()')+7]
program=policy+r'''
local n=0;local function check(v,m)assert(v,m);n+=1 end
local key='AAAA-BBBB-CCCC-DDDD';local cache={byGame={['7074860883']=key}}
check(not Policy.silentStartup(cache,7074860883),'first key without registered successful runtime remains visible')
cache.confirmedByGame={['7074860883']=key}
check(Policy.silentStartup(cache,7074860883),'confirmed same-game key enables quiet future executions')
check(not Policy.silentStartup(cache,99),'another game cannot inherit quiet confirmation')
cache.byGame['7074860883']='1111-2222-3333-4444'
check(not Policy.silentStartup(cache,7074860883),'changed key requires a visible first run')
cache.byGame['7074860883']='invalid'
check(not Policy.silentStartup(cache,7074860883),'missing valid saved key stays visible for input')
local quietStartup273=true;local gui={Parent=true,Enabled=false};local status={};local modes={};local warning
local Color3={fromRGB=function(...)return{...}end}
local function loaderView(mode,message)modes[#modes+1]={mode,message}end
local panel250={warning=function(message)warning=message end}
@@SHOW@@
show('Synthetic connection failure')
check(gui.Enabled and not quietStartup273,'terminal error reveals panel and cancels quiet mode')
check(status.Text=='Synthetic connection failure'and modes[1][1]=='error'and warning,'error reason and support diagnostics remain available')
gui.Enabled=not quietStartup273
check(gui.Enabled,'user retry stays visible after an error')
gui.Parent=nil;gui.Enabled=false;show('Closed')
check(not gui.Enabled,'destroyed loader cannot be reopened by late errors')
print('PASS '..n..' quiet confirmation and error/retry checks')
'''.replace('@@SHOW@@',show)
launch=s[s.index('local function launch(key, automatic)'):s.index('    local function bindOriginal()')]
tree=ast.parse((r/'tests/activation252.py').read_text())
expression=next(n.value for n in tree.body if isinstance(n,ast.Assign)and any(isinstance(t,ast.Name)and t.id=='fixture'for t in n.targets))
activation=eval(compile(ast.Expression(expression),str(r/'tests/activation252.py'),'eval'),{'launch':launch})
activation=activation.replace('local busy=false;','local quietStartup273=true;local busy=false;',1)
activation=activation.replace("print('PASS '","check(not gui.Enabled,'quiet launch still performs online activation without displaying progress');print('PASS '",1)
attach=s[s.index('local observeReadiness252='):s.index('function Controller:hubClosed(')]
tree=ast.parse((r/'tests/panel250_visibility.py').read_text())
expression=next(n.value for n in tree.body if isinstance(n,ast.Assign)and any(isinstance(t,ast.Name)and t.id=='fixture'for t in n.targets))
visibility=eval(compile(ast.Expression(expression),str(r/'tests/panel250_visibility.py'),'eval'),{'attach':attach})
visibility=visibility.replace('presentationComplete250','presentationComplete252')
visibility=visibility.replace('local now=1;','local quietStartup273=true;local now=1;',1)
visibility=visibility.replace('c:attach(function()end)','gui.Enabled=false;c:attach(function()end)',1)
visibility=visibility.replace("c.ready and gui.Enabled,'early controller attachment does not hide the loader'","c.ready and not gui.Enabled,'quiet attach does not flash the panel'")
visibility=visibility.replace("check(gui.Enabled,'mapped but not presented UI keeps loader visible')","check(not gui.Enabled,'quiet mapped UI remains hidden until final presentation')")
with tempfile.TemporaryDirectory()as d:
    for name,source in [('policy-errors',program),('online-activation',activation),('native-readiness',visibility)]:
        p=Path(d)/(name+'.luau');p.write_text(source,encoding='utf-8')
        q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30)
        print(q.stdout+q.stderr)
        if q.returncode:raise SystemExit(q.returncode)
