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
inner=inner.replace('    local scriptCode, scriptReply, source = startupPost', '    env.__VykronCache147Timings.authMs=math.floor((os.clock()-env.__VykronCache147Started)*1000)\n    local scriptCode, scriptReply, source = startupPost',1)
inner=inner.replace('    c.launchThread = task.spawn(function()', '    env.__VykronCache147Timings.preExecuteMs=math.floor((os.clock()-env.__VykronCache147Started)*1000)\n    c.launchThread = task.spawn(function()',1)
inner=inner.replace('    self.ready = true',r'''    if not self.ready then
        local h=env.__VykronHub
        local result={stage="full-open",elapsedMs=math.floor((os.clock()-(env.__VykronCache147Started or os.clock()))*1000),transfer=env.__VykronCache147LastOpen,build=h and h.state and h.state.build,licenseValid=self:isValid()}
        local phases=env.__VykronCache147Timings
        local transfer=result.transfer and result.transfer.elapsedMs or 0
        result.stages={authorizationMs=phases.authMs,transferMs=transfer,compileAndPrepareMs=(phases.preExecuteMs or 0)-(phases.authMs or 0)-transfer,initializeMs=result.elapsedMs-(phases.preExecuteMs or 0)}
        env.__VykronCache147FullResult=result
        print("CACHE147_READY_TIMING",Http:JSONEncode(result))
    end
    self.ready = true''',1)
header='-- CACHE147 Arise local preview. Requires the loopback preview server.\nassert(game.GameId==7074860883,"Preview exclusivo do Arise")\ngetgenv().__VykronCache147Started=os.clock()\ngetgenv().__VykronCache147Timings={}\n'
(r/'Cache147-Loader.lua').write_text(header+inner,encoding='utf-8')
print('Generated Cache147-Loader.lua; official loader.lua unchanged')
