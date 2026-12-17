"""Compile the actual TEST166 auth and exercise its strict device evidence contract."""
from pathlib import Path
import re,subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
s=(r/'loader-auth-arise-166.lua').read_text(encoding='utf-8')
assert 'identidade = licenseIdentity()' in s
assert 'LOADER-TEST166-DEVICE1' in s
identity=re.search(r'local function licenseIdentity\(\).*?(?=local old = env\.__VykronHubLicense)',s,re.S).group(0)
classify=re.search(r'function Policy.classify\(status, reply\).*?(?=function Policy.savedKey)',s,re.S).group(0)
fixture='''local env = {};local Policy = {}
local game={GetService=function()return {GetClientId=function()return "synthetic-client-id"end}end}
'''+identity+classify+'''
env.gethwid=function()return "synthetic-hwid-primary"end
assert(licenseIdentity().hwid=="synthetic-hwid-primary")
env.gethwid=function()error("unsupported")end
env.get_hwid=function()return "synthetic-hwid-fallback"end
assert(licenseIdentity().hwid=="synthetic-hwid-fallback")
env.gethwid="not a function"
assert(licenseIdentity().hwid=="synthetic-hwid-fallback")
env.get_hwid=nil
assert(licenseIdentity().clientId=="synthetic-client-id")
env.gethwid=function()return string.rep("x",513)end
assert(licenseIdentity().hwid==nil)
env.gethwid=function()return "invalid"..string.char(1).."device"end
assert(licenseIdentity().hwid==nil)
game.GetService=function()error("restricted")end
assert(next(licenseIdentity())==nil)
assert(Policy.classify(426,{erro="ATUALIZE_LOADER"})=="stop")
assert(Policy.classify(403,{erro="ACESSO_BLOQUEADO"})=="stop")
print("PASS 9 TEST166 device identity and terminal access checks")
'''
luau=Path(sys.argv[1]);compiler=luau.with_name('luau-compile.exe')
with tempfile.TemporaryDirectory()as d:
    for name,text in [('auth.luau',s),('fixture.luau',fixture)]:
        p=Path(d)/name;p.write_text(text,encoding='utf-8')
        subprocess.run([str(compiler),'--null',str(p)],check=True)
    subprocess.run([str(luau),str(Path(d)/'fixture.luau')],check=True)
