from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
s=(r/'dist/loader-active252-core.lua').read_text(encoding='utf-8')
attach=s[s.index('local observeReadiness252='):s.index('function Controller:hubClosed(')]
base=(r/'tests/panel250_visibility.py').read_text(encoding='utf-8')
# Reuse the intentionally synthetic fixture, but execute the actual production attach.
import ast
tree=ast.parse(base)
assignment=next(n for n in tree.body if isinstance(n,ast.Assign)and any(isinstance(t,ast.Name)and t.id=='fixture'for t in n.targets))
namespace={'attach':attach};fixture=eval(compile(ast.Expression(assignment.value),str(r/'tests/panel250_visibility.py'),'eval'),namespace)
fixture=fixture.replace('presentationComplete250','presentationComplete252')
fixture=fixture.replace("getfenv().print('PASS '",r'''
local other=setmetatable({active=true,hubId='monster-hunters'},Controller)
env.__VykronHubLicense=other;env.__VykronHubRuntime={destroy=function()end};gui.Enabled=true
other:attach(function()end)
check(other.presentationComplete252 and not gui.Enabled,'other games retain attach readiness without waiting for an Arise layout manager')
getfenv().print('PASS '
'''.strip())
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'visibility252.luau';p.write_text(fixture,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
