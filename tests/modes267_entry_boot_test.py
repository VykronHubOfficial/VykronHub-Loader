"""Run the actual test entry and protected artifact in the real engine fixture."""
from pathlib import Path
import subprocess,sys,tempfile,time

loader=Path(__file__).resolve().parents[1]
root=Path(sys.argv[2]).resolve()
base=(root/'tests/forge001_test.py').read_text(encoding='utf-8')
base=base.replace("r/'dist/script-ofuscado.lua'","r/'dist/strong259-selective/licensed-strong.lua'",1)
base=base.replace('r=Path(__file__).resolve().parent.parent','r=Path('+repr(str(root))+')',1)
entry=(loader/'loader-modes267-test.lua').read_text(encoding='utf-8')
needle='local f=assert(loadstring(source));setfenv(f,a);f()'
assert needle in base
replacement='''local fallback=getmetatable(a).__index
setmetatable(a,{__index=function(t,k)if k=="languageHooks"then return nil end;return fallback(t,k)end})
local productionProfile=a.game:GetService('HttpService'):JSONEncode({userId=12345,autoExecute=true,ui={layout='Horizontal'}})
H.arquivos["VykronHub/12345.json"]=productionProfile
a.queue_on_teleport=function(code)H.testQueued267=code end
H.arquivos["VykronHub/Modes267-test/Arise.lua"]=source
a.game.HttpGet=function()return [=========[-- LOADER-ACTIVE255 session fixture
local E=getgenv()
assert(E.__VykronHubLicense:isValid())
local runtime=assert(loadstring('-- STUDYHUB-LICENSED-1 authorized fixture response','VykronHubLicensed'))
runtime()
assert(E.__VykronHubLicense:isValid(),'test startup invalidated the session')
]=========]end
source=[==========['''+entry+''']==========]
local f=assert(loadstring(source));setfenv(f,a);f()
assert(H.arquivos["VykronHub/12345.json"]==productionProfile,"test entry changed production profile")
assert(H.arquivos["VykronHub/Modes267-test/12345.json"]~=nil,"test profile was not isolated")
assert(H.arquivos['VykronHub/Modes267-test/AutoExecute.luau']:find('test-modes267-autoexec2',1,true),'licensed installer replaced isolated test helper')
assert(H.arquivos['VykronHub/Modes267-test/Hub.luau']:find('loader-modes267-test.lua',1,true),'licensed installer replaced isolated test entry')
assert(H.genv.__VykronHub.state.autoExecuteReady and H.genv.__AriseAutoSession.version:find('test-modes267-autoexec2',1,true),'Auto Execute ON did not arm test session during actual protected startup')
assert(type(H.testQueued267)=='string'and H.testQueued267:find('Modes267-test/Hub.luau',1,true),'protected startup queued wrong entry')
'''
base=base.replace(needle,replacement,1)
with tempfile.TemporaryDirectory()as directory:
    path=Path(directory)/'entry-boot.py';path.write_text(base,encoding='utf-8')
    began=time.perf_counter()
    result=subprocess.run([sys.executable,str(path),sys.argv[1],'--protected'],capture_output=True,text=True,encoding='utf-8',timeout=70)
    print(result.stdout+result.stderr)
    print('Actual entry boot seconds: '+str(round(time.perf_counter()-began,3)))
    sys.exit(result.returncode)
