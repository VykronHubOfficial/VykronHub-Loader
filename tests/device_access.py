# Python 3 · compile entry/runtime and exercise device evidence without a real player.
from pathlib import Path
import re
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
luau = Path(sys.argv[1])
compiler = luau.with_name('luau-compile.exe' if luau.suffix == '.exe' else 'luau-compile')
entry = (root / 'loader.lua').read_text(encoding='utf-8')
runtime = re.search(r'local source=\[=====\[(.*?)\]=====\]', entry, re.S).group(1)
identity = re.search(r'local function licenseIdentity\(\).*?(?=local old = env\.__VykronHubLicense)', runtime, re.S).group(0)
classify = re.search(r'function Policy.classify\(status, reply\).*?(?=function Policy.savedKey)', runtime, re.S).group(0)
fixture = '''local env = {gethwid=function() return "synthetic-hardware-id" end}
local game = {GetService=function() return {GetClientId=function() return "synthetic-client-id" end} end}
local Policy = {}
''' + identity + classify + '''
assert(licenseIdentity().hwid=="synthetic-hardware-id")
assert(licenseIdentity().clientId=="synthetic-client-id")
env.gethwid=function() error("unsupported") end
assert(licenseIdentity().hwid==nil)
assert(licenseIdentity().clientId=="synthetic-client-id")
env.gethwid=function() return string.rep("x",513) end
assert(licenseIdentity().hwid==nil)
assert(Policy.classify(403,{erro="ACESSO_BLOQUEADO"})=="stop")
assert(Policy.classify(426,{erro="ATUALIZE_LOADER"})=="stop")
assert(Policy.classify(401,{erro="SESSAO_INVALIDA"})=="reauth")
env.gethwid=function() error("unsupported") end
env.get_hwid=function() return "synthetic-secondary-hwid" end
assert(licenseIdentity().hwid=="synthetic-secondary-hwid")
env.gethwid="stub"
assert(licenseIdentity().hwid=="synthetic-secondary-hwid")
env.get_hwid=nil
get_hwid=function()return "synthetic-global-hwid"end
assert(licenseIdentity().hwid=="synthetic-global-hwid")
get_hwid=nil
game.GetService=function() error("restricted") end
assert(next(licenseIdentity())==nil)
assert(env.__VykronDeviceCapabilities.hwid==false and env.__VykronDeviceCapabilities.clientId==false)
print("PASS 13 device identity, fallback providers and terminal access checks")
'''
with tempfile.TemporaryDirectory(prefix='vykron-device-test-') as directory:
    for name, text in [('entry.luau',entry),('runtime.luau',runtime),('fixture.luau',fixture)]:
        path=Path(directory)/name
        path.write_text(text,encoding='utf-8')
        subprocess.run([str(compiler),'--null',str(path)],check=True)
    subprocess.run([str(luau),str(Path(directory)/'fixture.luau')],check=True)
