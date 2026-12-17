# Generates an opt-in Arise loader preview without replacing the official saved installer.
from pathlib import Path
import re
r=Path(__file__).resolve().parents[1]
s=(r/'loader.lua').read_text(encoding='utf-8')
inner=re.search(r'local source=\[=====\[(.*?)\]=====\]',s,re.S).group(1)
benchmark=(r/'Cache147-Benchmark.lua').read_text(encoding='utf-8')
transport=benchmark[benchmark.index('local function post(route,body)'):benchmark.index('local client=create(')].replace('local function post(', 'local function previewPost(')
factory=(r/'cache147-client.luau').read_text(encoding='utf-8')
policy='-- RUNTIME DOWNLOAD POLICY 141 / CACHE147 PREVIEW\nlocal createCache147=(function()\n'+factory+'\nend)()\n'+transport+r"""
local function runtimeDownload(body,canContinue)
 local started=os.clock()
 local root="VykronHub/Cache147-test/"
 if type(makefolder)=="function"then pcall(makefolder,root:sub(1,-2))end
 local forceCold=env.__VykronCache147ForceCold==true;env.__VykronCache147ForceCold=nil
 local client=createCache147({directory=root,gameId=game.GameId,clock=os.clock,
  allowed=function()return loaderPresent()and(not canContinue or canContinue())end,
  session=function()return{sessao=body.sessao,dispositivo=body.dispositivo}end,
  post=previewPost,quote=function(id)return Http:JSONEncode(id)end,
  sha256=function(text,expected,allowed)return transferVerifySHA256(text,expected,allowed)end,
  readIndex=function()if forceCold then forceCold=false;return nil end;return Http:JSONDecode(readfile(root..tostring(game.GameId)..".json"))end,
  writeIndex=function(value)writefile(root..tostring(game.GameId)..".json",Http:JSONEncode(value))end,
  read=readfile,write=writefile})
 loaderView("download","Teste de cache: validando a transferencia...")
 local ok,result=pcall(client.open)
 if not ok then
  local message=tostring(result)
  for _,code in ipairs({"ACESSO_BLOQUEADO","KEY_REVOGADA","KEY_EXPIRADA","SESSAO_INVALIDA","DISPOSITIVO_INVALIDO","HUB_SEM_ACESSO"})do
   if message:find(code,1,true)then return 403,{erro=code},nil,started end
  end
  return 0,{erro="REDE_TRANSPORTE"},nil,started
 end
 env.__VykronCache147LastOpen={cacheHit=result.cacheHit,downloadedBytes=result.downloadedBytes,elapsedMs=result.elapsedMs}
 networkNote("/startup/cache",result.cacheHit and"verified"or"downloaded","cache147-preview",started,200)
 loaderView("opening","Arquivo conferido. Abrindo a hub...")
 return 200,nil,result.source,started
end
"""
start=inner.index('-- RUNTIME DOWNLOAD POLICY 141');end=inner.index('-- END RUNTIME DOWNLOAD POLICY 141')
inner=inner[:start]+policy+inner[end:]
inner=inner.replace('VykronHub/loader-error.json','VykronHub/Cache147-test/loader-error.json').replace('VykronHub/loader-network.json','VykronHub/Cache147-test/loader-network.json')
# Granular timing: values are durations only, never credentials or identifiers.
inner=inner.replace('    busy = true\n    gui.Enabled=true;', '    env.__VykronCache147Timings.initialUiMs=math.floor((os.clock()-env.__VykronCache147Started)*1000)\n    local setupAt147=os.clock()\n    busy = true\n    gui.Enabled=true;',1)
inner=inner.replace('    local device = setup\n    if not waitForGameReady()', '    local device = setup\n    env.__VykronCache147Timings.setupMs=math.floor((os.clock()-setupAt147)*1000)\n    local readyAt147=os.clock()\n    if not waitForGameReady()',1)
inner=inner.replace('    local bindingEpoch = Policy.bindingEpoch', '    env.__VykronCache147Timings.gameReadyMs=math.floor((os.clock()-readyAt147)*1000)\n    local discoveryAt147=os.clock()\n    local bindingEpoch = Policy.bindingEpoch',1)
inner=inner.replace('    if resolveCode ~= 200', '    env.__VykronCache147Timings.discoveryMs=math.floor((os.clock()-discoveryAt147)*1000)\n    if resolveCode ~= 200',1)
inner=inner.replace('    local code, reply, _, startedAt = startupPost("/v1/ativar",', '    local identityAt147=os.clock()\n    local deviceIdentity147=licenseIdentity()\n    env.__VykronCache147Timings.identityMs=math.floor((os.clock()-identityAt147)*1000)\n    local activationAt147=os.clock()\n    local code, reply, _, startedAt = startupPost("/v1/ativar",',1)
inner=inner.replace('identidade = licenseIdentity()', 'identidade = deviceIdentity147',1)
inner=inner.replace('    if not gui.Parent then busy = false return end\n    local c =', '    env.__VykronCache147Timings.activationMs=math.floor((os.clock()-activationAt147)*1000)\n    if not gui.Parent then busy = false return end\n    local c =',1)
inner=inner.replace('    local scriptCode, scriptReply, source = startupPost', '    env.__VykronCache147Timings.authMs=math.floor((os.clock()-env.__VykronCache147Started)*1000)\n    local scriptCode, scriptReply, source = startupPost',1)
inner=inner.replace('    c.launchThread = task.spawn(function()', '    env.__VykronCache147Timings.preExecuteMs=math.floor((os.clock()-env.__VykronCache147Started)*1000)\n    c.launchThread = task.spawn(function()',1)
# Arise-only preview: activation already resolves and authorizes the requested game.
pattern=r'    local resolveCode, resolved = startupPost\("/v1/jogo".*?\n    end\n'
inner,count=re.subn(pattern,'    local resolved={hub={id="arise"}}\n    env.__VykronCache147Timings.discoveryMs=0\n',inner,count=1,flags=re.S)
assert count==1,"Arise discovery preflight shape changed"
inner=inner.replace('loaderRevision="DEVICE-COMPAT-1"','loaderRevision="CACHE147-AUTH148"',1)
readiness=(r/'readiness249.luau').read_text(encoding='utf-8')
inner=inner.replace('    self.ready = true','    local observeReadiness249=(function()\n'+readiness+'\nend)()\n'+r'''    if not self.ready then
        local h=env.__VykronHub
        local started=env.__VykronCache147Started or os.clock()
        local phases=table.clone(env.__VykronCache147Timings)
        local transferData=env.__VykronCache147LastOpen and table.clone(env.__VykronCache147LastOpen)
        local function report(stage,finishedAt,precision)
            local result={stage=stage,elapsedMs=math.floor((finishedAt-started)*1000),transfer=transferData,build=h and h.state and h.state.build,licenseValid=self:isValid(),precision=precision}
            local transfer=transferData and transferData.elapsedMs or 0
            result.preparation=phases
            result.stages={authorizationMs=phases.authMs,transferMs=transfer,compileAndPrepareMs=(phases.preExecuteMs or 0)-(phases.authMs or 0)-transfer,initializeMs=result.elapsedMs-(phases.preExecuteMs or 0)}
            if stage=="full-open"then env.__VykronCache147FullResult=result;print("CACHE147_READY_TIMING",Http:JSONEncode(result))
            else env.__VykronCache147ControllerResult=result;env.__VykronCache147FullResult=nil;print("CACHE147_CONTROLLER_TIMING",Http:JSONEncode(result))end
        end
        report("controller-attached",os.clock(),"controller-callback")
        observeReadiness249({started=started,executionStarted=started+(phases.preExecuteMs or 0)/1000,
            clock=os.clock,spawn=task.spawn,wait=task.wait,hub=function()return env.__VykronHub end,
            current=function()return env.__VykronCache147Started==started end,
            report=function(at,precision)report("full-open",at,precision)end})
    end
    self.ready = true''',1)
header='-- CACHE147 Arise local preview. Requires the loopback preview server.\nassert(game.GameId==7074860883,"Preview exclusivo do Arise")\ngetgenv().__VykronCache147Started=os.clock()\ngetgenv().__VykronCache147Timings={}\n'
(r/'Cache147-Loader.lua').write_text(header+inner,encoding='utf-8')
print('Generated Cache147-Loader.lua; official loader.lua unchanged')
