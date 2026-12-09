from pathlib import Path
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parent.parent
source = (root / 'loader.lua').read_text(encoding='utf-8')
policy = source[source.index('-- RUNTIME DOWNLOAD POLICY 141'):source.index('-- END RUNTIME DOWNLOAD POLICY 141')]
post = source[source.index('local function post(route, body, canContinue)'):source.index('\nlocal messages', source.index('local function post(route, body, canContinue)'))]
# Run the real dispatch and download policy with dummy bytes and an offline transport.
program = 'local implementation=[=============[' + policy + '\n' + post + '\nreturn post]=============]\n' + r'''
local checks=0
local function check(value,message)assert(value,message);checks+=1 end
local function scenario(gameId,kind,presets)
    local calls={};local saves=0;local parts=0;local seenBody;local allowed=true
    local prefs={language='PT',hideKey=true,downloadModes=presets or {}}
    local body={sessao='DUMMY_SESSION',dispositivo='DUMMY_DEVICE'}
    local scope={game={GameId=gameId},preferences=prefs,Policy={classify=function(code,reply)
        if code==401 then return 'reauth' end
        if code==403 then return 'stop' end
        if code==200 then return 'success' end
        return 'retry'
    end},loaderPresent=function()return true end,loaderView=function()end,
    compatibilityNotice=function()end,networkNote=function()end,
    Http={JSONEncode=function(_,value)return 'DUMMY' end},writefile=function()saves+=1 end,
    identifyPost=function(route,request,canContinue,options)
        calls[#calls+1]={route=route,options=options};seenBody=request
        if route=='/v1/jogo' then return 200,{ok=true},nil,0 end
        if kind=='success' then return 200,nil,'-- STUDYHUB-LICENSED-1\nDUMMY',0 end
        if kind=='denied' then return 403,{erro='KEY_REVOGADA'},nil,0 end
        if kind=='reauth' then return 401,{erro='SESSAO_INVALIDA'},nil,0 end
        if kind=='rate' then return 429,{erro='MUITAS_TENTATIVAS'},nil,0 end
        if kind=='invalid' then return 200,nil,'HTML',0 end
        if kind=='cancel' then allowed=false end
        return 0,{erro='REDE_TIMEOUT'},nil,0
    end,
    downloadParts=function(request,canContinue)
        parts+=1;seenBody=request
        check(canContinue(),'parts require active authorization')
        if kind=='parts-failed' then return 0,{erro='REDE_TIMEOUT'},nil,0 end
        return 200,nil,'-- STUDYHUB-LICENSED-1\nDUMMY',0
    end}
    setmetatable(scope,{__index=getfenv()})
    local factory=assert(loadstring(implementation));setfenv(factory,scope)
    local dispatch=factory()
    local code,reply,bytes=dispatch('/v1/script',body,function()return allowed end)
    return {code=code,reply=reply,bytes=bytes,calls=calls,parts=parts,saves=saves,prefs=prefs,body=seenBody,original=body,dispatch=dispatch}
end
for _,gameId in ipairs({7074860883,9483744964,123456789})do
    local r=scenario(gameId,'timeout')
    check(r.code==200 and r.parts==1 and #r.calls==1,'every licensed game recovers after one direct timeout')
    check(r.calls[1].options.total==8 and r.calls[1].options.primaryOnly,'direct attempt remains bounded')
    check(r.body==r.original,'session and device are passed unchanged')
    check(r.saves==1 and r.prefs.downloadModes[tostring(gameId)]=='parts','successful compatibility choice saved per game')
    check(r.prefs.language=='PT' and r.prefs.hideKey,'unrelated preferences preserved')
    r=scenario(gameId,'success')
    check(r.code==200 and r.parts==0 and r.saves==0,'healthy direct downloads remain unchanged')
    for _,kind in ipairs({'denied','reauth','rate','cancel'})do
        r=scenario(gameId,kind)
        check(r.parts==0 and r.saves==0,'no recovery bypass for '..kind)
    end
    r=scenario(gameId,'invalid')
    check(r.parts==1 and r.bytes=='-- STUDYHUB-LICENSED-1\nDUMMY','invalid direct bytes are replaced by verified transfer result')
    r=scenario(gameId,'parts-failed')
    check(r.code==0 and r.saves==0,'failed transfer does not persist compatibility success')
    r=scenario(gameId,'timeout',{[tostring(gameId)]='parts',other='preserved'})
    check(r.code==200 and #r.calls==1 and r.parts==1,'fast direct attempt precedes remembered compatibility')
    check(r.prefs.downloadModes.other=='preserved','other games compatibility preferences preserved')
    local recovered=scenario(gameId,'success',{[tostring(gameId)]='parts'})
    check(#recovered.calls==1 and recovered.parts==0 and recovered.saves==0,'recovered networks immediately return to fast direct transfer')
    local code=r.dispatch('/v1/jogo',{},function()return true end)
    check(code==200 and r.calls[#r.calls].route=='/v1/jogo','game identification retains its original route')
end
local r=scenario(9483744964,'success',{['7074860883']='parts'})
check(#r.calls==1 and r.parts==0,'Arise compatibility preference does not leak into Monster Hunters')
print('PASS '..checks..' multigame dispatch, recovery, authorization and preference checks')
'''
with tempfile.TemporaryDirectory(prefix='vykron-loader-test-') as tmp:
    test = Path(tmp) / 'multigame.luau'
    test.write_text(program, encoding='utf-8')
    result = subprocess.run([sys.argv[1], str(test)], capture_output=True, text=True, encoding='utf-8', timeout=30)
    print(result.stdout + result.stderr)
    if result.returncode:
        raise SystemExit(result.returncode)
