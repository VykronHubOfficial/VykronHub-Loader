"""Offline compatibility checks for native license identification; no real identifiers or requests."""
from pathlib import Path
import subprocess,sys,tempfile,re
root=Path(__file__).resolve().parents[1]
source=(root/'auth-ui-test.lua').read_text(encoding='utf-8')
start=source.index('local function licenseIdentity()')
end=source.index('local old = env.__VykronHubLicense',start)
identity=source[start:end]
classify=re.search(r'function Policy.classify\(status, reply\).*?\nend',source,re.S).group()
assert source.count('identidade = licenseIdentity()')==1
activation=next(line for line in source.splitlines()if 'local code, reply, _, startedAt = startupPost("/v1/ativar"'in line)
assert 'vinculoEsperado = bindingEpoch, identidade = licenseIdentity()'in activation
assert 'LOADER-TEST166'not in source and 'LOADER-UI-TEST285-AUTH1'in source
for forbidden in ('GenerateGUID','writefile','readfile','print(','warn('):
    assert forbidden not in identity,forbidden
program='local identitySource=[========['+identity+'\nreturn licenseIdentity]========]\nlocal Policy={}\n'+classify+'\n'+r'''
local count=0
local function check(v,m)assert(v,m);count+=1 end
local function sample(env,globalHwid,globalAlternate,client)
    local scope={env=env,gethwid=globalHwid,get_hwid=globalAlternate,
        game={GetService=function(_,name)
            check(name=="RbxAnalyticsService","native analytics provider only")
            return{GetClientId=function()if type(client)=="function"then return client()end;return client end}
        end}}
    setmetatable(scope,{__index=getfenv()})
    local factory=assert(loadstring(identitySource));setfenv(factory,scope)
    return factory()()
end
local e={gethwid=function()return"native-hwid-mock-123"end}
local result=sample(e,nil,nil,"native-client-mock-456")
check(result.hwid=="native-hwid-mock-123"and result.clientId=="native-client-mock-456","native values forwarded unchanged")
check(e.__VykronDeviceCapabilities.hwid and e.__VykronDeviceCapabilities.clientId,"capabilities are booleans")
check(e.hwid==nil and e.clientId==nil,"no raw identifiers stored on global environment")
e={gethwid=function()error("unavailable")end,get_hwid=function()return"alternate-native-mock"end}
result=sample(e,nil,nil,"client-only-mock")
check(result.hwid=="alternate-native-mock","throwing provider does not block supported alternate")
result=sample({gethwid=function()return"short"end},function()return"global-native-mock"end,nil,"client-only-mock")
check(result.hwid=="global-native-mock","invalid stub falls through to a native global provider")
result=sample({},nil,nil,"client-only-mock")
check(result.hwid==nil and result.clientId=="client-only-mock","client ID works when no HWID provider exists")
e={};result=sample(e,nil,nil,function()error("not exposed")end)
check(next(result)==nil,"missing native evidence is not fabricated")
check(e.__VykronDeviceCapabilities.hwid==false and e.__VykronDeviceCapabilities.clientId==false,"unsupported capability state explicit")
result=sample({gethwid=function()return"invalid\ncontrol"end},nil,nil,string.rep("x",513))
check(next(result)==nil,"control characters and excessive lengths rejected")
result=sample({gethwid=function()return string.rep("x",512)end},nil,nil,"native-client-mock")
check(#result.hwid==512,"valid upper boundary preserved")
check(Policy.classify(426,{erro="ATUALIZE_LOADER"})=="stop","426 stays a terminal server rejection")
check(Policy.classify(200,{erro="ATUALIZE_LOADER"})=="stop","error body cannot turn into successful authorization")
check(Policy.classify(200,{erro="ACESSO_BLOQUEADO"})=="stop","access block remains terminal")
check(Policy.classify(401,{erro="KEY_INVALIDA"})=="stop","invalid key cannot start a session")
check(Policy.classify(401,{erro="SESSAO_INVALIDA"})=="reauth","session recovery classification preserved")
check(Policy.classify(500,{})=="retry","temporary server retry preserved")
print("PASS "..count.." native identity and terminal license rejection checks")
'''
with tempfile.TemporaryDirectory()as temp:
    path=Path(temp)/'auth.luau';path.write_text(program,encoding='utf-8')
    q=subprocess.run([sys.argv[1],str(path)],text=True,encoding='utf-8',capture_output=True,timeout=30)
    print(q.stdout+q.stderr,end='');raise SystemExit(q.returncode)
