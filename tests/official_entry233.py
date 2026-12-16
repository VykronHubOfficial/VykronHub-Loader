from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
prefix=(r/'loader.lua').read_text(encoding='utf-8').split('assert(type(readfile)',1)[0]
program='''local license={token="fixture-session"};local preferences={saved=true}
local E={__VykronForgeIsolated223=true,__VykronForgeTest=true,__VykronForgeEntry="fixture-test",__VykronForgeForce=true,__VykronHubLicense=license,preferences=preferences}
local function getgenv()return E end
'''+prefix+'''
assert(E.__VykronForgeIsolated223==nil)
assert(E.__VykronForgeTest==nil)
assert(E.__VykronForgeEntry==nil)
assert(E.__VykronForgeForce==nil)
assert(E.__VykronHubLicense==license and license.token=="fixture-session")
assert(E.preferences==preferences and preferences.saved)
print("PASS 6 official entry clears test-only flags while preserving authorization and preferences")
'''
with tempfile.TemporaryDirectory()as d:
 p=Path(d)/'official-entry.luau';p.write_text(program,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True);print(q.stdout+q.stderr);raise SystemExit(q.returncode)
