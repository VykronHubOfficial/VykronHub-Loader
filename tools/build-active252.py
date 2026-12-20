"""Build the production installer from the frozen licensed base and reviewed panel sources."""
from pathlib import Path
import re
r=Path(__file__).resolve().parents[1]
base=(r/'build/loader-base252.lua').read_text(encoding='utf-8')
# Upgrade both copies of the authenticated per-game teleport helper.
base=base.replace('local userId,resume,originGameId=...', '-- VYKRON-AUTOEXEC-255\nlocal userId,resume,originGameId=...')
base=base.replace('"multi-2"','"multi-255"')
base=base.replace('    return data.autoExecute==true or guildReturn or', '''    local route=data.raidTravel
    local raidReturn=originGameId=="7074860883"and type(route)=="table"and type(route.originWorld)=="number"
        and route.originWorld>=1 and route.originWorld<=3 and(route.phase=="going"or route.phase=="returning")
        and type(route.expiresAt)=="number"and route.expiresAt>workspace:GetServerTimeNow()
    return data.autoExecute==true or raidReturn or guildReturn or''')
match=re.search(r'local source=\[=====\[(.*?)\]=====\]',base,re.S);assert match
s=match.group(1)
panel=(r/'Panel250-Loader.lua').read_text(encoding='utf-8')
ui=panel[panel.index('local preferences=readJson("VykronHub/LoaderPanel250-test/ui.json")'):panel.index('local function show(message)')]
start=ui.index('local createPanel250=(function()');end=ui.index('local panel250=createPanel250(')
ui=ui[:start]+'local createPanel250=(function()\n'+(r/'panel250-view.luau').read_text(encoding='utf-8')+'\nend)()\n'+ui[end:]
ui=ui.replace('VykronHub/LoaderPanel250-test/ui.json','VykronHub/loader-ui.json').replace('pcall(makefolder,"VykronHub/LoaderPanel250-test")','')
ui=ui.replace('clock=os.clock,preferences=preferences,','clock=os.clock,preferences=preferences,gameName=game.GameId==7074860883 and "ARISE CROSSOVER"or "VYKRON HUB",')
ui=ui.replace('notice.Text="A conexão está demorando. Tentando outra forma de download..."','panel250.warning("A conexão está demorando. Tentando outra forma de download...")')
ui=ui.replace('PANEL250-TEST','LOADER-ACTIVE252')
s=s[:s.index('local cyan =')]+ui+'\n'+s[s.index('local function show(message)'):]
s=s.replace('    notice.Text="Se continuar, copie o diagnostico e envie para o suporte."','    panel250.warning("Se continuar, copie o diagnostico e envie para o suporte.")',1)
# Retain the original authenticated compatibility transfer as an online fallback.
start=s.index('-- RUNTIME DOWNLOAD POLICY 141');end=s.index('-- END RUNTIME DOWNLOAD POLICY 141')
legacy=s[start:end].replace('local function runtimeDownload(','local function legacyRuntimeDownload252(',1)
factory=(r/'cache252-client.luau').read_text(encoding='utf-8')
cache=r'''
local createCache252=(function()
'''+factory+r'''
end)()
local function runtimeDownload(body,canContinue)
    local began=os.clock()
    local function allowed()return loaderPresent()and(not canContinue or canContinue())end
    local root="VykronHub/RuntimeCache252/";pcall(makefolder,root:sub(1,-2))
    -- No remembered download transport: every new launch begins with the primary client.
    if preferences.downloadModes~=nil then preferences.downloadModes=nil;pcall(writefile,"VykronHub/loader-ui.json",Http:JSONEncode(preferences))end
    local client=createCache252({directory=root,gameId=game.GameId,clock=os.clock,allowed=allowed,
        session=function()return{sessao=body.sessao,dispositivo=body.dispositivo}end,
        post=function(route,packet)
            local code,reply,raw=identifyPost("/v1/cache-"..route,packet,allowed,{total=route=="source"and 12 or 16,perClient=route=="source"and 4 or 6})
            return code,route=="source"and code==200 and raw or reply
        end,
        quote=function(id)return Http:JSONEncode(id)end,decode=transferBase64,
        sha256=function(text,expected,continue,progress)return transferVerifySHA256(text,expected,continue,progress)end,
        onProgress=panel250.progress,read=readfile,write=writefile,
        readIndex=function()return Http:JSONDecode(readfile(root..tostring(game.GameId)..".json"))end,
        writeIndex=function(value)writefile(root..tostring(game.GameId)..".json",Http:JSONEncode(value))end})
    local ok,result=pcall(client.open)
    if not ok then
        local status=type(result)=="table"and result.status or 0
        local code=type(result)=="table"and result.code or "REDE_TRANSPORTE"
        if code=="SCRIPT_CHANGED"then return 503,{erro=code},nil,began end
        if status==404 then
            -- Older servers may only serve the legacy routes. That online path
            -- still authorizes every request and never executes an offline cache.
            return legacyRuntimeDownload252(body,canContinue)
        end
        return status,{erro=code},nil,began
    end
    env.__VykronRuntimeCache252={cacheHit=result.cacheHit,downloadedBytes=result.downloadedBytes,elapsedMs=result.elapsedMs,protocol="CACHE252"}
    networkNote("/startup/cache",result.cacheHit and"verified"or"downloaded","cache252",began,200)
    loaderView("opening","Arquivo conferido. Preparando sua interface.")
    return 200,nil,result.source,began
end
'''
s=s[:start]+legacy+cache+s[end:]
s=s.replace('code==200 and route~="/v1/script"and type(decoded)~="table"','code==200 and route~="/v1/script"and route~="/v1/cache-source"and type(decoded)~="table"',1)
s=s.replace('elseif route:find("/v1/script",1,true)then','elseif route:find("/v1/script",1,true)or route=="/v1/cache-source"then',1)
s=s.replace('if Policy.classify(code, reply) == "retry" then gui.Enabled = true end','if Policy.classify(code, reply) == "retry" then gui.Enabled = true;panel250.warning("A conexão está demorando. Tentando outra forma de download...")end',1)
# Arise activation itself resolves and authorizes the hub; other games keep discovery.
start=s.index('    local resolveCode, resolved = startupPost("/v1/jogo"')
end=s.index('    local code, reply, _, startedAt = startupPost("/v1/ativar"',start)
old=s[start:end]
s=s[:start]+'    local resolved\n    if game.GameId==7074860883 then resolved={hub={id="arise"}}else\n'+old.replace('local resolveCode, resolved =','local resolveCode;resolveCode, resolved =',1)+'    end\n'+s[end:]
s=s.replace('    -- Persist only after server authorization,','    panel250.setGame(reply.hub.name or(game.GameId==7074860883 and"ARISE CROSSOVER"or"VYKRON HUB"))\n    -- Persist only after server authorization,',1)
observer=(r/'readiness249.luau').read_text(encoding='utf-8')
s=s.replace('function Controller:attach(callback)','local observeReadiness252=(function()\n'+observer+'\nend)()\nfunction Controller:attach(callback)',1)
s=s.replace('    self.ready = true\n    gui.Enabled = false',r'''    self.ready = true
    if self.hubId~="arise"then
        self.presentationComplete252=true;panel250.setState("done",nil,1);gui.Enabled=false
    elseif not self.presentationObserver252 then
        self.presentationObserver252=true
        local began=os.clock();gui.Enabled=true
        observeReadiness252({started=began,executionStarted=began-180,clock=os.clock,spawn=task.spawn,wait=task.wait,
            hub=function()return env.__VykronHub end,current=function()return self:isValid()and env.__VykronHubLicense==self end,
            report=function(at)
                self.presentationComplete252=true;panel250.setState("done",nil,1);gui.Enabled=false
                env.__VykronLoaderReady252={build=env.__VykronHub and env.__VykronHub.state.build,readyAt=at,licenseValid=true}
            end,
            timeout=function()self:stop("A inicializacao demorou demais. Tente novamente com o jogo carregado.")end})
    end''',1)
s=s.replace('if gui.Enabled and self.ready and self:isValid() and self.boundHub','if gui.Enabled and self.presentationComplete252 and self:isValid() and self.boundHub',1)
s=s.replace('elseif c.ready and c:isValid() then gui.Enabled = false end','elseif c.ready and c.presentationComplete252 and c:isValid() then gui.Enabled = false end',1)
s='-- LOADER-ACTIVE252 · split panel and production canonical cache\n'+s
s=s.replace('version="LOADER-PANEL250"','version="LOADER-ACTIVE252"').replace('version="LOADER-UX-141"','version="LOADER-ACTIVE252"')
s=s.replace('LOADER-ACTIVE252','LOADER-ACTIVE255')
s=s.replace('VykronHub/Cache147-test/','VykronHub/')
# QUIET273 is presentation only. The existing confirmed-key preference never
# skips activation, session renewal or authenticated cache verification.
saved='local savedLicense144=keyStore144.read()'
assert s.count(saved)==1
s=s.replace(saved,'',1)
needle='local gui = Instance.new("ScreenGui")'
assert s.count(needle)==1
s=s.replace(needle,saved+'\nlocal quietStartup273=Policy.silentStartup(savedLicense144,game.GameId)\n'+needle,1)
# Progress during activation, chunks, modules and readiness remains hidden.
# A terminal error restores retry, diagnostics, language and key entry.
s=s.replace('gui.Enabled = true','gui.Enabled = not quietStartup273')
s=s.replace('gui.Enabled=true','gui.Enabled=not quietStartup273')
needle='    gui.Enabled = not quietStartup273\n    status.Text = message'
assert s.count(needle)==1
s=s.replace(needle,'    quietStartup273=false\n    gui.Enabled = true\n    status.Text = message',1)
s=s.replace('gui.Enabled=not Policy.silentStartup(savedLicense144,game.GameId)','gui.Enabled=not quietStartup273',1)
s='-- LOADER-QUIET273 · confirmed starts stay hidden; errors restore the panel\n'+s

official=base[:match.start(1)]+s+base[match.end(1):]
official=official.replace('    E.__VykronForgeEntry=nil;E.__VykronForgeForce=nil','    E.__VykronForgeEntry=nil;E.__VykronForgeForce=nil\n    E.__VykronUIStartupTest247=nil;E.__VykronPartyTest237=nil;E.__VykronPartyMenuTest244=nil;E.__VykronRefillTest241=nil;E.__VykronTeamsTest240=nil',1)
retire=(r/'continuity255.luau').read_text(encoding='utf-8')
needle='assert(readfile(loaderCache)==source,"Falha ao salvar loader")'
assert official.count(needle)==1
official=official.replace(needle, needle+'\nassert(readfile(autoCache):find("VYKRON-AUTOEXEC-255",1,true),"Falha ao salvar Auto Execute")\nlocal retireLegacy255=(function()\n'+retire+'\nend)()\ngetgenv().__VykronContinuityMigration255=retireLegacy255({gameId=gameCacheId,read=readfile,write=writefile,mkdir=makefolder})',1)
for forbidden in ('127.0.0.1:43147','Cache147-test/','UIStartup247-test/'):
    assert forbidden not in s,forbidden
(r/'loader.lua').write_text(official,encoding='utf-8',newline='\n')
(r/'dist').mkdir(exist_ok=True)
(r/'dist/loader-active252-core.lua').write_text(s,encoding='utf-8',newline='\n')
print('Generated production loader.lua and compiled-core source; no loopback/test namespaces')
