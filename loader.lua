-- VykronHub MultiJogos: carregamento autorizado pelo servidor.
-- The official entry uses production profiles even after an isolated UI test.
do
    local E=getgenv()
    E.__VykronForgeIsolated223=nil;E.__VykronForgeTest=nil
    E.__VykronForgeEntry=nil;E.__VykronForgeForce=nil
    E.__VykronUIStartupTest247=nil;E.__VykronPartyTest237=nil;E.__VykronPartyMenuTest244=nil;E.__VykronRefillTest241=nil;E.__VykronTeamsTest240=nil
end
assert(type(readfile)=="function" and type(writefile)=="function", "Executor sem arquivos locais")
if type(makefolder)=="function" then pcall(makefolder,"VykronHub") end
-- Migra a pasta antiga (AriseStudyHub -> VykronHub) uma unica vez, para ninguem perder
-- key salva, perfis ou preferencias so por causa da troca de nome.
pcall(function()
    if type(isfolder) ~= "function" or type(listfiles) ~= "function" then return end
    local okOld, temAntiga = pcall(isfolder, "AriseStudyHub")
    if not okOld or not temAntiga then return end
    local okNewList, novaLista = pcall(listfiles, "VykronHub")
    if okNewList and type(novaLista) == "table" and #novaLista > 0 then return end -- ja migrado (ou ja em uso)
    local function copiarArquivo(origem, destino)
        local okRead, conteudo = pcall(readfile, origem)
        if okRead then pcall(writefile, destino, conteudo) end
    end
    local okList, entradas = pcall(listfiles, "AriseStudyHub")
    if not okList or type(entradas) ~= "table" then return end
    for _, caminho in ipairs(entradas) do
        local nome = caminho:match("([^/\\]+)[/\\]?$")
        if nome then
            local okIsPasta, ehPasta = pcall(isfolder, caminho)
            if okIsPasta and ehPasta then
                pcall(makefolder, "VykronHub/" .. nome)
                local okSub, subEntradas = pcall(listfiles, caminho)
                if okSub and type(subEntradas) == "table" then
                    for _, subCaminho in ipairs(subEntradas) do
                        local subNome = subCaminho:match("([^/\\]+)$")
                        if subNome then copiarArquivo(subCaminho, "VykronHub/" .. nome .. "/" .. subNome) end
                    end
                end
            else
                copiarArquivo(caminho, "VykronHub/" .. nome)
            end
        end
    end
end)
local source=[=====[-- LOADER-QUIET273 · confirmed starts stay hidden; errors restore the panel
-- LOADER-ACTIVE255 · split panel and production canonical cache

-- Vykron Hub licensed loader. No Discord/GitHub/admin secrets belong in this file.
local resume = ...
if not game:IsLoaded() then game.Loaded:Wait() end
local Players = game:GetService("Players")
local Http = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
while not player do task.wait() player = Players.LocalPlayer end
local env = getgenv()
local BASE = "https://api.vykronhub.com"
local Policy = (function()
local Policy = {}
function Policy.accept(reply, startedAt, now)
    if type(reply) ~= "table" or reply.ok ~= true or type(reply.sessao) ~= "string"
        or #reply.sessao < 16 or #reply.sessao > 100 then return nil end
    local remaining = reply.sessaoRestanteMs
    if type(remaining) ~= "number" or remaining ~= remaining or remaining <= 0 or remaining > 180000 then return nil end
    local license = reply.licencaRestanteMs
    if license ~= nil then
        if type(license) ~= "number" or license ~= license or license <= 0 or license == math.huge then return nil end
        remaining = math.min(remaining, license)
    end
    -- Count from request dispatch, conservatively accounting for time spent in transit.
    local deadline = startedAt + remaining / 1000
    if deadline <= now then return nil end
    return {token = reply.sessao, deadline = deadline,
        licenseDeadline = license and (startedAt + license / 1000) or nil,
        licensePermanent = license == nil,
        renewAt = math.min(now + 60, deadline - 1)}
end
function Policy.classify(status, reply)
    local code = type(reply) == "table" and reply.erro or nil
    if code == "SESSAO_INVALIDA" then return "reauth" end
    if code == "ACESSO_BLOQUEADO" or code == "ATUALIZE_LOADER" or code == "KEY_INVALIDA" or code == "KEY_EXPIRADA" or code == "KEY_REVOGADA"
        or code == "DISPOSITIVO_INVALIDO" then return "stop" end
    if status == 200 then return "success" end
    if status == 0 or status == 429 or status >= 500 then return "retry" end
    return "stop"
end
function Policy.savedKey(cache, gameId)
    if type(cache) ~= "table" then return nil end
    local candidates = {}
    local function add(value) if type(value) == "string" then table.insert(candidates, value) end end
    if type(cache.byGame) == "table" then add(cache.byGame[tostring(gameId)]) end
    if tostring(gameId) == "7074860883" then add(cache.key) end
    add(cache.lastKey) add(cache.key)
    for _, value in ipairs(candidates) do
        local key = value:gsub("%s", ""):upper()
        if key:match("^%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x$") then return key end
    end
    return nil
end
function Policy.silentStartup(cache, gameId)
    local key = Policy.savedKey(cache, gameId)
    return key ~= nil and type(cache.confirmedByGame) == "table"
        and cache.confirmedByGame[tostring(gameId)] == key
end
function Policy.bindingEpoch(cache, gameId, key)
    local bindings = type(cache) == "table" and cache.bindingsByGame
    local binding = type(bindings) == "table" and bindings[tostring(gameId)]
    local epoch = type(binding) == "table" and binding.key == key and binding.epoch
    if type(epoch) == "number" and epoch == math.floor(epoch) and epoch >= 1 and epoch < math.huge then return epoch end
end
return Policy

end)()
local bootstrap = [====[
-- VYKRON-AUTOEXEC-255
local userId,resume,originGameId=...
if not game:IsLoaded()then game.Loaded:Wait()end
local player=game:GetService("Players").LocalPlayer
while not player do task.wait()player=game:GetService("Players").LocalPlayer end
if player.UserId~=userId then return nil end
originGameId=tostring(originGameId or game.GameId)
local env=getgenv()
local helperPath="VykronHub/Profiles/AutoExecute_"..originGameId..".luau"
local loaderPath="VykronHub/Profiles/Loader_"..originGameId..".luau"
local function enabled()
    local path=originGameId=="7074860883"and("VykronHub/"..userId..".json")or("VykronHub/Profiles/"..originGameId.."_"..userId..".json")
    local ok,data=pcall(function()return game:GetService("HttpService"):JSONDecode(readfile(path))end)
    if not ok or type(data)~="table"or data.userId~=userId then return false end
    local h=data.houses
    local journey=type(data.guild)=="table"and data.guild.journey or nil
    local guildReturn=originGameId=="7074860883"and type(journey)=="table"and journey.phase=="return"and type(journey.nextWorld)=="number"and journey.nextWorld>=1 and journey.nextWorld<=3
    local route=data.raidTravel
    local raidReturn=originGameId=="7074860883"and type(route)=="table"and type(route.originWorld)=="number"
        and route.originWorld>=1 and route.originWorld<=3 and(route.phase=="going"or route.phase=="returning")
        and type(route.expiresAt)=="number"and route.expiresAt>workspace:GetServerTimeNow()
    return data.autoExecute==true or raidReturn or guildReturn or(originGameId=="7074860883"and type(h)=="table"and h.enabled==true and type(h.route)=="table"and type(h.route.nextWorld)=="number"and h.route.nextWorld>=1 and h.route.nextWorld<=3)
end
if not enabled()then return nil end
env.__VykronAutoSessions=env.__VykronAutoSessions or {}
local key=originGameId..":"..userId
local old=env.__VykronAutoSessions[key]
local session
if old and old.version=="multi-255"and old.player==player and old.jobId==game.JobId and old.connection and old.connection.Connected then
    session=old
else
    if old and old.connection then old.connection:Disconnect()end
    local legacy=env.__AriseAutoSession
    if legacy and legacy.connection then legacy.connection:Disconnect()end
    session={version="multi-255",originGameId=originGameId,player=player,jobId=game.JobId,queued=false,helperPath=helperPath,loaderPath=loaderPath}
    env.__VykronAutoSessions[key]=session
    function session.arm()
        if session.queued then return true end
        if not enabled()then return false end
        local auth=env.__VykronHubLicense
        if auth and not auth:isValid()then return false end
        local queue=queue_on_teleport or queueonteleport or(syn and syn.queue_on_teleport)
        if type(queue)~="function"then session.problem="Executor has no teleport queue"return false end
        local code=string.format('assert(loadstring(readfile(%q)))(%s,true,%q)',helperPath,tostring(userId),originGameId)
        local ok,problem=pcall(queue,code)
        session.queued=ok session.problem=not ok and tostring(problem)or nil
        return ok
    end
    session.connection=player.OnTeleport:Connect(function(status)
        if status==Enum.TeleportState.Failed then session.queued=false session.arm()end
        if status==Enum.TeleportState.Started then
            if session.beforeTeleport then session.beforeTeleport()end
            session.arm()
        end
    end)
end
env.__AriseAutoSession=session
-- Resume identity survives controller replacement and duplicate queued callbacks.
local previousResume=env.__VykronHubResumeContext
if resume and previousResume and previousResume.player==player and previousResume.game==game and previousResume.jobId==game.JobId and previousResume.originGameId==originGameId and previousResume.claimed then session.resumed=true end
if resume and not session.resumed then
    local context={player=player,game=game,jobId=game.JobId,originGameId=originGameId,claimed=true}
    env.__VykronHubResumeContext=context
    session.resumed=true session.queued=false
    env.__VykronHubResumeJob=game.JobId
    local ok,problem=pcall(function()
        local source=readfile(loaderPath)
        assert(type(source)=="string"and #source>0,"Game loader cache is unavailable")
        assert(loadstring(source))(true)
    end)
    if not ok then
        context.claimed=false session.resumed=false session.resumeProblem=tostring(problem)
        warn("[VykronHub] Auto Execute: "..session.resumeProblem)
    end
end
session.arm()
return session
]====]
-- LOADER-NETWORK-TEST1: record only transport metadata, never payloads or replies.
local transports={}
local function addTransport(name,fn)
    if type(fn)~="function" then return end
    for _,entry in ipairs(transports) do if entry.fn==fn then return end end
    transports[#transports+1]={name=name,fn=fn}
end
addTransport("request",request);addTransport("http_request",http_request)
addTransport("syn.request",syn and syn.request);addTransport("http.request",http and http.request)
local requestHttp=transports[1] and transports[1].fn
local networkHistory={}
local function networkNote(route,result,transport,started,status,part)
    local safeRoute=type(route)=="string" and(route:match("^/v1/[%w/_-]+$")or route=="/startup/cache")and route or "other"
    networkHistory[#networkHistory+1]={stage=safeRoute,result=result,transport=transport or "none",
        elapsed=math.floor((os.clock()-started)*1000),status=tonumber(status) or 0,
        part=part or (env.__VykronHubLoaderStatus or {}).part,parts=(env.__VykronHubLoaderStatus or {}).parts}
    if #networkHistory>20 then table.remove(networkHistory,1) end
    local report={version="LOADER-ACTIVE255",utc=os.date("!%Y-%m-%dT%H:%M:%SZ"),requests=networkHistory}
    env.__VykronHubLoaderNetwork=report
    pcall(function() writefile("VykronHub/loader-network.json",Http:JSONEncode(report)) end)
end

local function readJson(path)
    local ok, value = pcall(function() return Http:JSONDecode(readfile(path)) end)
    return ok and type(value) == "table" and value or nil
end
-- KEY STORAGE 144
-- Verified key persistence, separate from runtime downloads and transport preferences.
local function newKeyStore144(io)
    local paths={"VykronHub/license.json","VykronHub/license-backup.json","AriseStudyHub/license.json"}
    local api={}
    local function revision(cache)
        local n=type(cache)=="table"and cache.storageRevision144
        return type(n)=="number"and n==n and n>=0 and n<1000000000000 and math.floor(n)or 0
    end
    function api.read()
        local best,fallback,bestRevision=nil,nil,-1
        for _,path in ipairs(paths)do
            local ok,cache=pcall(function()return io.decode(io.read(path))end)
            if ok and type(cache)=="table"then
                fallback=fallback or cache
                if io.key(cache)and revision(cache)>bestRevision then best=cache;bestRevision=revision(cache)end
            end
        end
        return best or fallback or{}
    end
    function api.update(change)
        local cache=api.read();change(cache)
        cache.storageRevision144=revision(cache)+1
        local ok,text=pcall(io.encode,cache)
        if not ok or type(text)~="string"then return false end
        if io.mkdir then pcall(io.mkdir,"VykronHub")end
        local saved=false
        -- Commit a verified backup before replacing the primary; either can recover.
        for _,path in ipairs({paths[2],paths[1]})do
            local written=pcall(function()
                io.write(path,text)
                assert(io.read(path)==text,"Key storage verification failed")
            end)
            if written then saved=true end
        end
        return saved
    end
    function api.remember(gameId,key,hubId,epoch)
        if io.key({lastKey=key})~=key then return false end
        return api.update(function(cache)
            cache.byGame=type(cache.byGame)=="table"and cache.byGame or{}
            cache.byGame[tostring(gameId)]=key;cache.lastKey=key
            if hubId=="arise"then cache.key=key end
            if epoch then
                cache.bindingsByGame=type(cache.bindingsByGame)=="table"and cache.bindingsByGame or{}
                cache.bindingsByGame[tostring(gameId)]={key=key,epoch=epoch}
            end
        end)
    end
    return api
end
local keyStore144=newKeyStore144({read=readfile,write=writefile,mkdir=makefolder,
    decode=function(text)return Http:JSONDecode(text)end,encode=function(value)return Http:JSONEncode(value)end,
    key=function(cache)return Policy.savedKey(cache,game.GameId)end})
-- END KEY STORAGE 144
local function validDevice(s)
    return type(s) == "string" and #s >= 32 and #s <= 128 and not s:find("[^%w_-]")
end
local function getDevice()
    local path = "VykronHub/device.txt"
    local ok, value = pcall(readfile, path)
    if ok and validDevice(value) then return value end
    -- Do not silently replace an existing invalid identifier: that would trigger a new binding.
    if ok then error("Arquivo de dispositivo invalido. Restaure o arquivo ou use /resethwid.") end
    local valueNew = (Http:GenerateGUID(false) .. Http:GenerateGUID(false)):gsub("-", "")
    assert(validDevice(valueNew), "Falha ao gerar identificador")
    writefile(path, valueNew)
    assert(readfile(path) == valueNew, "Nao foi possivel salvar o dispositivo")
    return valueNew
end
-- Device evidence is sent only to the license API; never stored or printed locally.
local function licenseIdentity()
    local result = {}
    local function capture(kind, fn)
        if result[kind] ~= nil or type(fn) ~= "function" then return end
        local ok, value = pcall(fn)
        if ok and type(value) == "string" and #value >= 8 and #value <= 512
            and not value:find("[%z\1-\31]") then result[kind] = value end
    end
    -- Try each supported provider independently: one throwing stub cannot hide another.
    capture("hwid", env.gethwid)
    capture("hwid", env.get_hwid)
    capture("hwid", gethwid)
    capture("hwid", get_hwid)
    capture("clientId", function() return game:GetService("RbxAnalyticsService"):GetClientId() end)
    env.__VykronDeviceCapabilities = {hwid=result.hwid~=nil,clientId=result.clientId~=nil}
    return result
end
local old = env.__VykronHubLicense
if old and type(old.stop) == "function" then old:stop(nil, true) end
local previousOther = env.__VykronHubRuntime
if previousOther and type(previousOther.destroy) == "function" then pcall(previousOther.destroy) end
local previous = env.__VykronHub
if previous and type(previous.destroy) == "function" then pcall(previous.destroy) end
local previousAuto = env.__AriseAutoSession
if previousAuto and previousAuto.connection then previousAuto.connection:Disconnect() end
env.__AriseAutoSession = nil
local oldUI = env.__VykronHubKeyGui
if oldUI then pcall(function() oldUI:Destroy() end) end

-- LOADER SILENT-1
local savedLicense144=keyStore144.read()
local quietStartup273=Policy.silentStartup(savedLicense144,game.GameId)
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.DisplayOrder = "VykronHubKey", false, 11000
-- Decide whether to show before parenting: saved-key checks must not flash on screen.
gui.Enabled = false
-- VYKRON-ATTACH-UI-FIX-1: ordinary player-owned GUI; no elevated capability required.
gui.Parent = player:WaitForChild("PlayerGui")
env.__VykronHubKeyGui = gui
local preferences=readJson("VykronHub/loader-ui.json")or{language="PT",hideKey=true}

local UX={mode="idle",running=false,errorCode=nil}
local function copyDiagnostics250(view)

    local rows={};local report=env.__VykronHubLoaderNetwork or{}
    local function word(v)return type(v)=="string"and v:match("^[%w_./%-]+$")and v:sub(1,80)or nil end
    for _,r in ipairs(type(report.requests)=="table"and report.requests or{})do
        if type(r)=="table"then rows[#rows+1]={stage=word(r.stage),result=word(r.result),transport=word(r.transport),status=tonumber(r.status),elapsed=tonumber(r.elapsed),part=tonumber(r.part),parts=tonumber(r.parts)}end
    end
    local device=env.__VykronDeviceCapabilities or{}
    local data=Http:JSONEncode({version="LOADER-ACTIVE255",loaderRevision="LOADER-ACTIVE255",deviceIdentity={hwid=device.hwid==true,clientId=device.clientId==true},gameId=tostring(game.GameId),utc=os.date("!%Y-%m-%dT%H:%M:%SZ"),errorCode=word(UX.errorCode),requests=rows})
    local saved=pcall(writefile,"VykronHub/loader-diagnostic.json",data)
    local copied=type(setclipboard)=="function"and pcall(setclipboard,data)
    view.notice.Text=copied and "Diagnostico copiado. Envie para o suporte."or saved and "Diagnostico salvo em VykronHub/loader-diagnostic.json."or"Nao foi possivel copiar ou salvar o diagnostico."

end
local createPanel250=(function()
-- Split-panel presentation only. The existing licensed controller owns all access.
return function(D)
    local gui,RunService=D.gui,D.RunService
    local C={bg=Color3.fromRGB(7,13,18),side=Color3.fromRGB(4,15,21),card=Color3.fromRGB(11,20,27),
        edge=Color3.fromRGB(128,148,157),cyan=Color3.fromRGB(0,222,232),text=Color3.fromRGB(240,245,248),
        muted=Color3.fromRGB(172,187,199),green=Color3.fromRGB(69,232,104),red=Color3.fromRGB(255,101,108),warning=Color3.fromRGB(255,199,75)}
    local v={mode='idle',preferences=D.preferences or{},localePairs={}}
    local function word(pt,en)v.localePairs[pt]=en;return pt end
    local function make(class,parent,p)
        local n=Instance.new(class);for k,value in pairs(p or{})do n[k]=value end;n.Parent=parent;return n
    end
    local function corner(n,r)make('UICorner',n,{CornerRadius=UDim.new(0,r)})end
    local function stroke(n,color,alpha)make('UIStroke',n,{Color=color or C.edge,Thickness=1,Transparency=alpha or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})end
    local function box(parent,name,color,r)
        local n=make('Frame',parent,{Name=name,BackgroundColor3=color or C.card,BorderSizePixel=0});corner(n,r or 9);return n
    end
    local function label(parent,name,text,size,color,bold)
        return make('TextLabel',parent,{Name=name,Text=text or'',TextSize=size or 14,TextColor3=color or C.text,
            Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,BackgroundTransparency=1,
            TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Center})
    end
    local function place(n,x,y,w,h)n.Position=UDim2.fromOffset(x,y);n.Size=UDim2.fromOffset(w,h)end
    local function button(parent,name,text)
        local n=make('TextButton',parent,{Name=name,Text=text or'',TextSize=13,Font=Enum.Font.GothamMedium,
            TextColor3=C.text,BackgroundColor3=C.card,BorderSizePixel=0,AutoButtonColor=false,Active=true});corner(n,7);return n
    end
    local function line(parent,x,y,w,h,rotation,color)
        local n=make('Frame',parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),Rotation=rotation or 0,
            BackgroundColor3=color or C.cyan,BorderSizePixel=0,Active=false});corner(n,2);return n
    end
    local function check(parent,x,y,color)
        local a=line(parent,x,y+9,9,3,45,color);local b=line(parent,x+5,y+5,16,3,-45,color);return{a,b}
    end
    local panel=box(gui,'Panel250',C.bg,12);stroke(panel,C.text,.12);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5)
    local side=box(panel,'BrandPanel',C.side,12);side.ClipsDescendants=true
    local divider=line(panel,280,0,1,600,0,C.cyan);divider.BackgroundTransparency=.55
    local brand=box(side,'BrandMark',Color3.fromRGB(14,23,29),24);stroke(brand,C.edge,.12);place(brand,86,44,108,108)
    local mark=label(brand,'V','V',78,C.cyan,true);place(mark,0,-2,108,108);mark.TextXAlignment=Enum.TextXAlignment.Center
    local brandName=label(side,'BrandName','VYKRON HUB',27,C.text,true);place(brandName,18,174,244,37);brandName.TextXAlignment=Enum.TextXAlignment.Center
    line(side,70,223,140,2,0,C.cyan)
    local gameName=label(side,'Game',D.gameName or'ARISE CROSSOVER',15,C.muted,true);place(gameName,16,240,248,25);gameName.TextXAlignment=Enum.TextXAlignment.Center
    local art=box(side,'CyanGeometry',C.side,0);place(art,-35,280,350,215);art.ClipsDescendants=true
    for _,shape in ipairs({{-35,30,230,9,35},{80,90,330,11,-28},{-40,177,245,14,-32},{188,130,200,7,-48},{50,193,275,6,-28}})do
        local shard=line(art,shape[1],shape[2],shape[3],shape[4],shape[5],C.cyan)
        make('UIGradient',shard,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.7,.15),NumberSequenceKeypoint.new(1,0)})})
    end
    local secure=box(side,'SecureConnection',C.side,17);stroke(secure,C.green,.2);place(secure,38,535,204,34)
    local secureText=label(secure,'Caption',word('Conexão protegida','Protected connection'),13,C.text,true);place(secureText,0,0,204,34);secureText.TextXAlignment=Enum.TextXAlignment.Center
    local header=box(panel,'Header',C.bg,0)
    local headerBrand=label(header,'Brand','VYKRON HUB',21,C.text,true)
    local headerGame=label(header,'Game',D.gameName or'ARISE CROSSOVER',12,C.muted,true)
    function v.setGame(name)gameName.Text=string.upper(tostring(name));headerGame.Text=gameName.Text end
    local localeButton=button(header,'Language','PT-BR');localeButton:SetAttribute('LoaderLanguageSelector',true);stroke(localeButton,C.edge,.25)
    local globe=box(localeButton,'Globe',C.card,12);globe.BackgroundTransparency=1;stroke(globe,C.text,.1);place(globe,10,12,18,18)
    line(globe,1,8,16,1,0,C.text);line(globe,8,1,1,16,0,C.text)
    local chevronA=line(localeButton,78,20,6,2,45,C.text);local chevronB=line(localeButton,82,20,6,2,-45,C.text)
    local close=button(header,'Close','');close.BackgroundTransparency=1
    line(close,11,20,23,2,45,C.text);line(close,11,20,23,2,-45,C.text)
    close.Activated:Connect(function()gui:Destroy()end)
    local headerRule=line(panel,280,63,680,1,0,C.edge);headerRule.BackgroundTransparency=.5
    local body=make('ScrollingFrame',panel,{Name='LoaderContent',BackgroundTransparency=1,BorderSizePixel=0,
        CanvasSize=UDim2.fromOffset(0,480),ScrollBarThickness=3,ScrollBarImageColor3=C.cyan,ScrollingDirection=Enum.ScrollingDirection.Y})
    local heading=label(body,'Heading',word('Conectando ao Vykron Hub','Connecting to Vykron Hub'),28,C.text,true)
    local status=label(body,'Status',word('Valide sua chave e prepare a interface do jogo.','Validate your key and prepare the game interface.'),14,C.muted);status.TextWrapped=true
    local keyRow=box(body,'KeyRow',C.card,9);stroke(keyRow,C.edge,.28)
    local keyTitle=label(keyRow,'Caption',word('Chave','Key'),13,C.text,true)
    local input=make('TextBox',keyRow,{Name='KeyInput',Text='',PlaceholderText=word('Cole sua chave','Paste your key'),
        TextColor3=C.text,PlaceholderColor3=C.muted,TextSize=14,Font=Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
        BackgroundTransparency=1,ClearTextOnFocus=false})
    local mask=label(keyRow,'KeyMask','',14,C.text);mask.Active=false;mask.ZIndex=input.ZIndex+1
    mask.TextTruncate=Enum.TextTruncate.AtEnd
    local eye=button(keyRow,'ToggleKey','');eye.BackgroundTransparency=1
    local eyeRing=box(eye,'Eye',C.card,10);eyeRing.BackgroundTransparency=1;stroke(eyeRing,C.text,.1);place(eyeRing,8,15,25,15)
    local eyePupil=box(eyeRing,'Pupil',C.text,5);place(eyePupil,10,5,5,5)
    local slash=line(eye,7,21,29,2,-40,C.cyan)
    local submit=button(keyRow,'ValidateKey',word('Validar chave','Validate key'));stroke(submit,C.cyan,.35)
    local hideKey=v.preferences.hideKey~=false
    local function updateMask()
        input.TextTransparency=hideKey and 1 or 0;mask.Visible=hideKey and #input.Text>0
        mask.Text=string.rep('•',math.min(#input.Text,24));slash.Visible=hideKey
    end
    input:GetPropertyChangedSignal('Text'):Connect(updateMask)
    eye.Activated:Connect(function()hideKey=not hideKey;v.preferences.hideKey=hideKey;updateMask();if D.persist then pcall(D.persist,v.preferences)end end)
    updateMask()
    local download=box(body,'DownloadCard',C.bg,10);stroke(download,C.edge,.15)
    local downloadIcon=box(download,'DownloadIcon',C.card,8);stroke(downloadIcon,C.cyan,.1);place(downloadIcon,16,17,43,43)
    line(downloadIcon,20,8,3,21,0,C.cyan);line(downloadIcon,12,24,13,3,45,C.cyan);line(downloadIcon,20,24,13,3,-45,C.cyan)
    line(downloadIcon,10,34,25,2,0,C.cyan)
    local downloadTitle=label(download,'Title',word('Aguardando validação','Waiting for validation'),23,C.text,true)
    local downloadCaption=label(download,'Caption',word('Sua chave será conferida antes do download.','Your key will be checked before downloading.'),13,C.muted);downloadCaption.TextWrapped=true
    local percent=label(download,'Percent','—',33,C.cyan,true);percent.TextXAlignment=Enum.TextXAlignment.Right
    local rail=box(download,'ProgressTrack',Color3.fromRGB(49,63,73),6);rail.ClipsDescendants=true
    local fill=box(rail,'ProgressFill',C.cyan,6);fill.Size=UDim2.fromScale(0,1)
    local bytes=label(download,'Bytes','— / —',13,C.text,true)
    local speed=label(download,'Speed','— MB/s',13,C.text,true);speed.TextXAlignment=Enum.TextXAlignment.Right
    local steps={};local names={{'Chave','Key','Validar chave','Validate key'},{'Download','Download','Baixar arquivos','Download files'},{'Verificação','Verification','Conferir arquivos','Verify files'},{'Interface','Interface','Abrir interface','Open interface'}}
    local pending=word('Pendente','Pending');local complete=word('Concluído','Completed');local active=word('Em andamento','In progress')
    for i,spec in ipairs(names)do
        local cell=make('Frame',body,{Name='Stage'..i,BackgroundTransparency=1,BorderSizePixel=0})
        local dot=box(cell,'Dot',C.bg,18);stroke(dot,C.edge,0);local digit=label(dot,'Digit',tostring(i),16,C.muted,true);place(digit,0,0,34,34);digit.TextXAlignment=Enum.TextXAlignment.Center
        local ticks=check(dot,7,6,C.green);for _,n in ipairs(ticks)do n.Visible=false end
        local title=label(cell,'Title',word(spec[1],spec[2]),14,C.text,true);title.TextXAlignment=Enum.TextXAlignment.Center
        local description=label(cell,'Description',word(spec[3],spec[4]),12,C.muted);description.TextXAlignment=Enum.TextXAlignment.Center
        local state=label(cell,'State',pending,12,C.muted);state.TextXAlignment=Enum.TextXAlignment.Center
        local connector=line(body,0,0,1,2,0,C.edge)
        steps[i]={frame=cell,dot=dot,digit=digit,ticks=ticks,title=title,description=description,state=state,connector=connector}
    end
    local notice=label(body,'Notice','',12,C.muted);notice.TextWrapped=true
    function v.warning(message)notice.Text=message;notice.TextColor3=C.warning end
    local footer=box(panel,'Footer',C.bg,0);local footerRule=line(footer,20,0,100,1,0,C.edge);footerRule.BackgroundTransparency=.5
    local discord=button(footer,'Discord','Discord');discord.BackgroundTransparency=1;discord.TextColor3=C.cyan
    local getKey=button(footer,'GetKey',word('Obter chave','Get key'));getKey.BackgroundTransparency=1;getKey.TextColor3=C.cyan
    local help=button(footer,'Help',word('Ajuda','Help'));help.BackgroundTransparency=1;help.TextColor3=C.cyan
    local diagnostics=button(footer,'CopyDiagnostic',word('Copiar diagnóstico','Copy diagnostics'));diagnostics.Visible=false;diagnostics.TextColor3=C.cyan
    local invite='https://discord.gg/g8bEFs2Pee'
    local function openDiscord()
        local ok=pcall(function()D.GuiService:OpenBrowserWindow(invite)end)
        if not ok and D.copy then ok=pcall(D.copy,invite)end
        notice.Text=ok and word('Convite do Discord aberto ou copiado.','Discord invite opened or copied.')or word('Abra o Discord para obter sua chave.','Open Discord to get your key.')
    end
    discord.Activated:Connect(openDiscord);getKey.Activated:Connect(openDiscord)
    help.Activated:Connect(function()notice.Text=word('Aguarde a etapa atual. Se falhar, tente novamente ou copie o diagnóstico.','Wait for the current stage. If it fails, retry or copy diagnostics.');diagnostics.Visible=true;v.fit(true)end)
    diagnostics.Activated:Connect(function()if D.diagnostics then D.diagnostics(v)end end)
    local languageMenu=box(panel,'LanguageMenu',C.card,8);languageMenu.Visible=false;languageMenu.ZIndex=20;stroke(languageMenu,C.edge,.1)
    local pt=button(languageMenu,'Portuguese','Português (Brasil)');local en=button(languageMenu,'English','English');pt.ZIndex=21;en.ZIndex=21
    pt:SetAttribute('LoaderLanguageSelector',true);en:SetAttribute('LoaderLanguageSelector',true)
    place(pt,4,4,176,40);place(en,4,48,176,40)
    localeButton.Activated:Connect(function()languageMenu.Visible=not languageMenu.Visible end)
    pt.Activated:Connect(function()languageMenu.Visible=false;if v.locale then v.locale.set('PT')end end)
    en.Activated:Connect(function()languageMenu.Visible=false;if v.locale then v.locale.set('EN')end end)
    function v.languageChanged(language)localeButton.Text=language=='PT'and'     PT-BR' or'     EN';languageMenu.Visible=false end
    local lastW,lastH
    function v.fit(force)
        local viewport=D.viewport();if not viewport then return end
        local wide=viewport.X>=960 and viewport.Y>=500
        local w=math.min(wide and 960 or 680,math.max(280,viewport.X-24));local h=math.min(600,math.max(230,viewport.Y-24))
        local left=wide and 280 or 0;local bw=w-left;local pad=wide and 24 or 18;local inner=bw-pad*2
        if not force and lastW==w and lastH==h and v.wide==wide then return end;lastW,lastH=w,h;v.wide=wide
        v.geometry={width=w,height=h,bodyWidth=inner,wide=wide};panel.Size=UDim2.fromOffset(w,h);side.Visible=wide;divider.Visible=wide
        place(side,0,0,280,h);place(divider,280,0,1,h);place(secure,38,h-62,204,34)
        place(header,left,0,bw,64);place(headerBrand,pad,10,wide and 192 or math.max(110,bw-195),27);place(headerGame,pad+(wide and 202 or 0),wide and 14 or 37,175,18)
        headerBrand.TextSize=wide and 21 or 18;headerGame.TextSize=wide and 12 or 10
        place(localeButton,bw-153,11,96,42);place(close,bw-49,10,44,44)
        place(headerRule,left,63,bw,1);place(languageMenu,w-208,59,184,92)
        place(body,left,64,bw,h-118);place(footer,left,h-54,bw,54);place(footerRule,pad,0,inner,1)
        place(heading,pad,12,inner,38);heading.TextSize=wide and 28 or inner<400 and 20 or 25
        place(status,pad,52,inner,36);status.TextSize=wide and 14 or 12
        place(keyRow,pad,100,inner,48);keyTitle.Visible=inner>=460;place(keyTitle,14,0,62,48)
        local ix=keyTitle.Visible and 76 or 12;local actionWidth=inner<360 and 112 or 138
        place(input,ix,0,math.max(38,inner-ix-actionWidth-56),48);mask.Position=input.Position;mask.Size=input.Size
        place(eye,inner-actionWidth-48,2,44,44);place(submit,inner-actionWidth-6,5,actionWidth,38);submit.TextSize=inner<360 and 11 or 12
        place(download,pad,164,inner,160);place(downloadTitle,wide and 74 or 16,16,inner-(wide and 172 or 104),35)
        downloadTitle.TextSize=wide and 23 or 18;downloadIcon.Visible=wide
        place(percent,inner-92,16,76,40);percent.TextSize=wide and 33 or 27
        place(downloadCaption,wide and 74 or 16,52,inner-(wide and 94 or 32),30);downloadCaption.TextSize=wide and 13 or 11
        place(rail,16,96,inner-32,12);place(bytes,16,118,inner-122,27);place(speed,inner-110,118,94,27)
        bytes.TextSize=inner<360 and 11 or 13;speed.TextSize=inner<360 and 11 or 13
        local sw=inner/4
        for i,step in ipairs(steps)do
            place(step.frame,pad+(i-1)*sw,340,sw,107);place(step.dot,sw/2-17,0,34,34)
            place(step.title,0,43,sw,22);place(step.description,0,66,sw,18);place(step.state,0,85,sw,18)
            step.title.TextSize=wide and 14 or 11;step.description.Visible=inner>=460;step.state.TextSize=wide and 12 or 10
            if inner<460 then place(step.state,0,68,sw,22)end
            step.connector.Visible=i<4;place(step.connector,pad+(i-.5)*sw+20,356,sw-40,2)
        end
        place(notice,pad,449,inner,29)
        local y=8;place(discord,pad,y,76,40);place(getKey,pad+90,y,108,40);place(help,pad+210,y,60,40)
        place(diagnostics,math.max(pad,bw-178),y,160,40)
        if inner<460 and diagnostics.Visible then discord.Visible=false;getKey.Visible=false;help.Visible=false
        else discord.Visible=true;getKey.Visible=true;help.Visible=true end
    end
    local phaseIndex={idle=0,checking=1,download=2,integrity=3,opening=4,done=5}
    word('Preparando a transferência dos arquivos.','Preparing the file transfer.')
    word('Arquivo conferido. Preparando sua interface.','File verified. Preparing your interface.')
    word('A conexão está demorando. Tentando outra forma de download...','The connection is taking longer. Trying another download method...')
    local titles={idle=word('Aguardando validação','Waiting for validation'),checking=word('Validando sua chave','Validating your key'),download=word('Baixando arquivos','Downloading files'),integrity=word('Conferindo arquivos','Verifying files'),opening=word('Montando interface','Building interface'),done=word('Tudo pronto','Ready to go'),error=word('Não foi possível continuar','Unable to continue')}
    local descriptions={idle=word('Sua chave será conferida antes do download.','Your key will be checked before downloading.'),checking=word('Consultando o servidor de licenças.','Contacting the license server.'),download=word('Obtendo os arquivos necessários da hub.','Getting the required hub files.'),integrity=word('Verificando a integridade dos arquivos.','Checking file integrity.'),opening=word('Preparando os painéis e controles da hub.','Preparing the hub panels and controls.'),done=word('Interface carregada com sucesso.','Interface loaded successfully.'),error=word('Confira a mensagem acima e tente novamente.','Check the message above and try again.')}
    local animationPosition=0
    function v.setState(mode,message,fraction)
        v.mode=mode;v.fraction=fraction
        v.stage=phaseIndex[mode]or v.stage or 0
        downloadTitle.Text=titles[mode]or titles.checking;downloadCaption.Text=descriptions[mode]or descriptions.checking
        if message then status.Text=message end
        status.TextColor3=mode=='error'and C.red or C.muted;diagnostics.Visible=mode=='error'
        submit.Active=mode=='idle'or mode=='error';submit.AutoButtonColor=submit.Active
        if mode=='idle'then submit.Text=word('Validar chave','Validate key');submit.TextColor3=C.cyan
        elseif mode=='error'then submit.Text=word('Tentar novamente','Try again');submit.TextColor3=C.red
        elseif mode=='checking'then submit.Text=word('Validando...','Validating...');submit.TextColor3=C.muted
        else submit.Text=word('Chave validada','Key validated');submit.TextColor3=C.green end
        percent.Text=fraction and tostring(math.floor(math.clamp(fraction,0,1)*100))..'%'or'—'
        rail.Visible=mode~='error'
        if fraction then fill.Position=UDim2.fromScale(0,0);fill.Size=UDim2.fromScale(math.clamp(fraction,0,1),1)
        elseif mode=='idle'then fill.Size=UDim2.fromScale(0,1)end
        for i,step in ipairs(steps)do
            local done=v.stage>i;local current=v.stage==i and mode~='error'
            step.state.Text=done and complete or current and active or pending
            step.state.TextColor3=done and C.green or current and C.cyan or C.muted
            step.dot.UIStroke.Color=done and C.green or current and C.cyan or C.edge
            step.digit.Visible=not done;step.digit.TextColor3=current and C.cyan or C.muted
            for _,tick in ipairs(step.ticks)do tick.Visible=done end
            step.connector.BackgroundColor3=done and C.green or C.edge
        end
        lastW=nil;v.fit()
    end
    local function formatBytes(value)
        if type(value)~='number'then return'—'end
        return value>=1000000 and string.format('%.2f MB',value/1000000)or value>=1000 and string.format('%.1f KB',value/1000)or tostring(math.floor(value))..' B'
    end
    function v.progress(event,data)
        data=data or{}
        if event=='manifest'then v.startedAt=D.clock();v.setState('download',word('Preparando a transferência dos arquivos.','Preparing the file transfer.'))
        elseif event=='download'then
            local known=type(data.bytes)=='number'and type(data.total)=='number'and data.total>0
            v.setState('download',nil,known and data.bytes/data.total or nil)
            bytes.Text=formatBytes(data.bytes)..' / '..formatBytes(data.total)
            local elapsed=data.elapsed
            speed.Text=known and elapsed and elapsed>0 and formatBytes(data.bytes/elapsed)..'/s'or'— MB/s'
        elseif event=='integrity'then v.setState('integrity',nil,data.bytes and data.total and data.bytes/data.total or nil)
        elseif event=='cache'then
            v.setState('integrity',word('Arquivo em cache. Conferindo a versão autorizada.','Cached file. Verifying the authorized version.'))
            bytes.Text=word('Arquivo local','Local file')..' · '..formatBytes(data.total);speed.Text='— MB/s'
        elseif event=='complete'then v.setState('opening',word('Arquivo conferido. Preparando sua interface.','File verified. Preparing your interface.'))end
    end
    local heartbeat=RunService.Heartbeat:Connect(function(dt)
        if not gui.Parent or not gui.Enabled then return end
        v.fit()
        if v.fraction==nil and v.mode~='idle'and v.mode~='error'and v.mode~='done'then
            animationPosition=(animationPosition+(tonumber(dt)or .016)*.6)%1
            fill.Size=UDim2.fromScale(.24,1);fill.Position=UDim2.fromScale(animationPosition*1.24-.24,0)
        end
    end)
    gui.Destroying:Connect(function()heartbeat:Disconnect()end)
    v.panel=panel;v.side=side;v.input=input;v.mask=mask;v.eye=eye;v.button=submit;v.status=status;v.notice=notice;v.percent=percent
    v.bytes=bytes;v.speed=speed;v.track=rail;v.fill=fill;v.steps=steps;v.languageButton=localeButton;v.languageMenu=languageMenu;v.portuguese=pt;v.english=en;v.diagnostics=diagnostics;v.colors=C
    v.setState('idle');return v
end

end)()
local panel250=createPanel250({gui=gui,RunService=RunService,GuiService=game:GetService("GuiService"),
    clock=os.clock,preferences=preferences,gameName=game.GameId==7074860883 and "ARISE CROSSOVER"or "VYKRON HUB",copy=setclipboard,diagnostics=copyDiagnostics250,
    persist=function(value)writefile("VykronHub/loader-ui.json",Http:JSONEncode(value))end,
    viewport=function()return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize end})
local panel,input,button,status,notice=panel250.panel,panel250.input,panel250.button,panel250.status,panel250.notice
local cyan,muted=panel250.colors.cyan,panel250.colors.muted
local function loaderView(mode,message,fraction)
    UX.mode=mode;UX.running=mode~="error";UX.fraction=fraction
    panel250.setState(mode,message,fraction)
end
local function compatibilityNotice()
    panel250.warning("A conexão está demorando. Tentando outra forma de download...")
end
local function installLoaderLocale(root, preferences, persist, extra)
    local english={
        ["A C E S S O"]="A C C E S S",["Bem-vindo à Vykron Hub"]="Welcome to Vykron Hub",
        ["Valide sua key para acessar a hub."]="Validate your key to access the hub.",
        ["Cole sua key"]="Paste your key",["VALIDAR E ENTRAR"]="VALIDATE AND ENTER",["VALIDANDO..."]="VALIDATING...",
        ["O prazo começa no primeiro uso da key."]="Your key duration starts on its first use.",
        ["Sua key salva será validada automaticamente."]="Your saved key will be validated automatically.",
        ["Discord · Obter key"]="Discord · Get key",["Obter key"]="Get key",
        ["Preferência aplicada nesta sessão; não foi possível salvar."]="Preference applied for this session; it could not be saved.",
        ["Convite do Discord aberto."]="Discord invite opened.",
        ["Convite copiado. Cole no navegador ou no Discord."]="Invite copied. Paste it in your browser or Discord.",
        ["Key invalida."]="Invalid key.",["Key revogada."]="Key revoked.",["Sua key expirou."]="Your key has expired.",
        ["Sessao invalidada ou servidor reiniciado. Valide a key novamente."]="Session invalidated or server restarted. Validate your key again.",
        ["Dispositivo ou vinculo alterado. Valide manualmente; para trocar de aparelho, use /resethwid no Discord."]="Device or binding changed. Validate manually; to switch devices, use /resethwid in Discord.",
        ["Muitas tentativas. Aguarde um minuto."]="Too many attempts. Wait one minute.",
        ["Este jogo ainda nao tem uma hub cadastrada e ativa."]="This game does not have an active supported hub yet.",
        ["Sua key nao inclui acesso a esta hub. Consulte a equipe no Discord."]="Your key does not include this hub. Contact the team in Discord.",
        ["O servidor nao conseguiu salvar. Tente novamente em instantes."]="The server could not save. Try again shortly.",
        ["O servidor demorou para responder. Tente validar novamente."]="The connection timed out. Please try validating again.",
        ["A conexao expirou. Tente validar novamente."]="The connection timed out. Please try validating again.",
        ["Requisicao cancelada."]="Request canceled.",
        ["Resposta temporariamente invalida do servidor. Tente novamente."]="Temporarily invalid server response. Please try again.",
        ["A confirmacao da sessao venceu ou mudou. Valide manualmente para continuar."]="Session confirmation expired or changed. Validate manually to continue.",
        ["Clique em Validar e entrar uma vez para confirmar o vinculo deste loader atualizado."]="Click Validate and enter once to confirm the binding for this updated loader.",
        ["Conectando ao servidor de licencas..."]="Connecting to the license server...",
        ["Aguardando o jogo e o personagem carregarem..."]="Waiting for the game and character to load...",
        ["O jogo ainda nao terminou de carregar. Tente validar novamente."]="The game has not finished loading. Please try validating again.",
        ["Licenca validada. Carregando a hub..."]="License validated. Loading the hub...",
        ["Key salva encontrada. Validando automaticamente..."]="Saved key found. Validating automatically...",
        ["Nao foi possivel ler uma key salva. Cole a key para continuar."]="Could not read a saved key. Paste your key to continue.",
        ["Cole a key completa no formato XXXX-XXXX-XXXX-XXXX."]="Paste the complete key in XXXX-XXXX-XXXX-XXXX format.",
        ["Sessao encerrada. Valide a key novamente."]="Session ended. Validate your key again.",
        ["Autorizacao vencida sem renovacao. Valide sua key novamente."]="Authorization expired without renewal. Validate your key again.",
        ["Falha ao carregar. Confira os arquivos locais e o servidor."]="Loading failed. Check local files and the server.",
        ["Nao foi possivel validar. Verifique o servidor e tente novamente."]="Could not validate. Check the connection and try again.",
        ["Nao foi possivel baixar a hub. Verifique a conexao e tente novamente."]="Could not download the hub. Check your connection and try again.",
        ["Atualize o servidor para a versao MultiJogos ou tente novamente."]="Update the server to the MultiGames version or try again.",
        ["Publique o runtime licenciado no servidor. O codigo atual ainda nao e compativel."]="Publish the licensed runtime on the server. The current code is not compatible yet.",
        ["Resposta recebida nao e um runtime licenciado. Confira a publicacao no servidor."]="The received response is not a licensed runtime. Check the server publication.",
        ["A inicializacao demorou demais. Tente novamente com o jogo carregado."]="Initialization timed out. Try again once the game has loaded.",
        ["Nao foi possivel salvar a key para continuidade por teleporte."]="Could not save the key for teleport continuity.",
        ["Falha ao baixar novamente a hub. Confira a conexao."]="Could not download the hub again. Check your connection.",
        ["A hub recebida continua com erro de compilacao apos 3 tentativas. Detalhes: VykronHub/loader-error.json."]="The hub still fails to compile after 3 attempts. Details: VykronHub/loader-error.json.",
        ["Falha na validacao da sessao. Valide sua key novamente."]="Session validation failed. Validate your key again.",
        ["Nao foi possivel recuperar a sessao. Valide manualmente."]="Could not recover the session. Validate manually.",
        ["Nao foi possivel recuperar a sessao por falha de conexao. Tente novamente."]="Could not recover the session due to a connection failure. Try again.",
        ["Atualize o servidor de keys e valide manualmente uma vez para habilitar a recuperacao automatica."]="Update the key server and validate manually once to enable automatic recovery.",
        ["Atualize o servidor de keys para habilitar a recuperacao automatica."]="Update the key server to enable automatic recovery.",
        ["Executor sem suporte a requisicoes POST."]="This executor does not support POST requests.",
        ["Executor sem arquivos locais."]="This executor does not support local files.",
        ["Arquivo de dispositivo invalido. Restaure o arquivo ou use /resethwid."]="Invalid device file. Restore it or use /resethwid.",
        ["Falha ao gerar identificador"]="Could not generate a device identifier",
        ["Nao foi possivel salvar o dispositivo"]="Could not save the device identifier",
    }
    english["O executor nao forneceu identificacao compativel. Atualize o executor e reexecute o loader oficial."]="The executor did not provide compatible device identification. Update the executor and run the official loader again."
    english["O GitHub demorou para entregar a hub. Tente novamente em instantes."]="GitHub took too long to deliver the hub. Try again shortly."
    english["Falha ao baixar a hub do GitHub. Tente novamente em instantes."]="Could not download the hub from GitHub. Try again shortly."
    english["O arquivo da hub esta temporariamente indisponivel."]="The hub file is temporarily unavailable."
    english["O GitHub retornou um arquivo da hub invalido."]="GitHub returned an invalid hub file."
    english["A hub foi atualizada durante o download. Tente novamente."]="The hub changed during download. Try again."
    english["Uma parte do download da hub veio invalida. Tente novamente."]="A hub download part was invalid. Try again."
    english["O download da hub veio incompleto ou alterado. Tente novamente."]="The hub download was incomplete or changed. Try again."
    english["A conferencia do arquivo demorou demais. Tente novamente."]="File verification took too long. Please try again."
    english["Etapa 3/3 · Arquivo conferido. Abrindo a hub..."]="Step 3/3 · File verified. Opening the hub..."
    local added={
      ["TENTAR NOVAMENTE"]="TRY AGAIN",["BAIXANDO..."]="DOWNLOADING...",["CONFERINDO..."]="VERIFYING...",["ABRINDO..."]="OPENING...",["Copiar diagnostico"]="Copy diagnostics",
      ["Verificando sua key..."]="Checking your key...",["Baixando a hub..."]="Downloading the hub...",["Preparando o download..."]="Preparing the download...",["Arquivo conferido. Abrindo a hub..."]="File verified. Opening the hub...",
      ["A conexao esta demorando. Tentando outra forma de download..."]="The connection is taking longer. Trying another download method...",
      ["Usando o modo de compatibilidade que funcionou neste aparelho."]="Using the compatibility mode that worked on this device.",
      ["Se continuar, copie o diagnostico e envie para o suporte."]="If this continues, copy diagnostics and send them to support.",
      ["Diagnostico copiado. Envie para o suporte."]="Diagnostics copied. Send them to support.",
      ["Diagnostico salvo em VykronHub/loader-diagnostic.json."]="Diagnostics saved to VykronHub/loader-diagnostic.json.",
      ["Nao foi possivel copiar ou salvar o diagnostico."]="Could not copy or save diagnostics."
    };for original,translated in pairs(added)do english[original]=translated end
    local fragments={
      {"Download concluido. Conferindo arquivo","Download complete. Verifying file"},{"Baixando: ","Downloading: "},{"Baixando a hub... · ","Downloading the hub... · "},{"Verificando o jogo... · ","Checking the game... · "},
        {"Etapa 1/3 · Baixando: ","Step 1/3 · Downloading: "},{"Etapa 2/3 · Conferindo arquivo","Step 2/3 · Verifying file"},{" · metodo rapido"," · fast method"},
        {"Baixando a hub · parte ","Downloading the hub · part "},{"Conferindo integridade da hub...","Verifying hub integrity..."},{" · transporte "," · transport "},{"O executor nao conseguiu executar a conexao HTTP.","The executor could not perform the HTTP connection."},{"Falha ao carregar: ","Loading failed: "},{"Identificando o jogo","Identifying the game"},{"Validando a key","Validating your key"},
        {"Carregando a hub","Loading the hub"},{"Conectando","Connecting"},{" · tentativa "," · attempt "},
        {"Conexao temporariamente indisponivel. Nova tentativa em ","Connection temporarily unavailable. Retrying in "},
        {"Falha ao compilar a hub. Baixando novamente · tentativa ","Hub compilation failed. Downloading again · attempt "},
        {"Erro ao iniciar: ","Startup error: "},{" | Detalhes: "," | Details: "},
    }
    local function translate(value)
        if extra and extra[value] then return extra[value] end
        local percent,done,total,seconds=value:match("^Baixando: (%d+)%% · (%d+) de (%d+) partes · (%d+) s$")
        if percent then return "Downloading: "..percent.."% · "..done.." of "..total.." parts · "..seconds.." s"end
        if english[value] then return english[value] end
        local first,tail=value:match("^([^\n]+)(\n.*)$")
        if first and english[first] then return english[first]..tail end
        for _,pair in ipairs(fragments) do
            local escaped=pair[1]:gsub("(%W)","%%%1")
            value=value:gsub(escaped,function() return pair[2] end)
        end
        return value
    end
    local language=preferences.language=="PT" and "PT" or "EN"
    local originals=setmetatable({},{__mode="k"})
    local writing=false
    local api={translate=translate}
    local function render(node)
        local record=originals[node];if not record then return end
        writing=true
        record.rendered=language=="EN" and translate(record.original) or record.original
        node[record.property]=record.rendered
        writing=false
    end
    local function bind(node)
        if originals[node] then return end
        local property=node:IsA("TextBox") and "PlaceholderText" or (node:IsA("TextLabel") or node:IsA("TextButton")) and "Text"
        if not property or node:GetAttribute("LoaderLanguageSelector") then return end
        originals[node]={property=property,original=node[property]}
        node:GetPropertyChangedSignal(property):Connect(function()
            if writing or node[property]==originals[node].rendered then return end
            originals[node].original=node[property];render(node)
        end)
        render(node)
    end
    function api.set(value)
        language=value=="PT" and "PT" or "EN";preferences.language=language
        for node in pairs(originals) do render(node) end
        if api.onChange then api.onChange(language) end
        if persist then pcall(persist,preferences) end
    end
    function api.get() return language end
    for _,node in ipairs(root:GetDescendants()) do bind(node) end
    root.DescendantAdded:Connect(bind)
    return api
end

local locale=installLoaderLocale(gui,preferences,function(value)writefile("VykronHub/loader-ui.json",Http:JSONEncode(value))end,panel250.localePairs)
panel250.locale=locale;locale.onChange=panel250.languageChanged;panel250.languageChanged(locale.get())
env.__VykronHubLoaderLocale=locale;env.__VykronPanel250=panel250


local function show(message)
    if not gui.Parent then return end
    quietStartup273=false
    gui.Enabled = true
    status.Text = message
    status.TextColor3=Color3.fromRGB(255,94,94)
    loaderView("error",message)
    panel250.warning("Se continuar, copie o diagnostico e envie para o suporte.")
end

local busy = false
local Controller = {}
Controller.__index = Controller
function Controller:isValid()
    return self.active and env.__VykronHubLicense == self and os.clock() < self.deadline
end
local observeReadiness252=(function()
-- Preview-only timing observer. Never blocks Controller:attach or changes license state.
return function(D)
    local hub=D.hub()
    D.spawn(function()
        while D.clock()-D.started<90 do
            if not D.current()or D.hub()~=hub then return end
            local manager=hub and hub.state and hub.state.layoutManager216
            if manager and manager.ready and manager.presented then
                local stamp=manager.presentedAt248
                if type(stamp)~="number"or stamp>=D.executionStarted then
                    D.report(type(stamp)=="number"and stamp or D.clock(),type(stamp)=="number"and"presentation-stamp"or"poll-50ms")
                    return
                end
            end
            D.wait(0.05)
        end
        if D.timeout and D.current()and D.hub()==hub then D.timeout()end
    end)
end

end)()
function Controller:attach(callback)
    assert(self:isValid(), "Licenca sem sessao valida")
    assert(type(callback) == "function", "Runtime sem encerramento valido")
    self.destroyHub = callback
    -- Attach the newly registered runtime, not the retired monolithic handle.
    local runtimeSlot = self.hubId and self.hubId ~= "arise" and "__VykronHubRuntime" or "__VykronHub"
    local registeredHub = env[runtimeSlot]
    if type(registeredHub) == "table" and type(registeredHub.destroy) == "function" then
        self.boundHub, self.hubSlot = registeredHub, runtimeSlot
    end
    -- A runtime may keep running after registering its UI and cleanup handle.
    -- Readiness is independent from the return of the downloaded main function.
    if not self.ready then
        -- Only a runtime that actually registered may enable quiet future starts.
        -- This local preference never grants a license; every start still calls the server.
        pcall(function()
            keyStore144.update(function(cache)
                if Policy.savedKey(cache,game.GameId)~=self.key then return end
                cache.confirmedByGame=type(cache.confirmedByGame)=="table"and cache.confirmedByGame or{}
                cache.confirmedByGame[tostring(game.GameId)]=self.key
            end)
        end)
    end
    self.ready = true
    if self.hubId~="arise"then
        self.presentationComplete252=true;panel250.setState("done",nil,1);gui.Enabled=false
    elseif not self.presentationObserver252 then
        self.presentationObserver252=true
        local began=os.clock();gui.Enabled=not quietStartup273
        observeReadiness252({started=began,executionStarted=began-180,clock=os.clock,spawn=task.spawn,wait=task.wait,
            hub=function()return env.__VykronHub end,current=function()return self:isValid()and env.__VykronHubLicense==self end,
            report=function(at)
                self.presentationComplete252=true;panel250.setState("done",nil,1);gui.Enabled=false
                env.__VykronLoaderReady252={build=env.__VykronHub and env.__VykronHub.state.build,readyAt=at,licenseValid=true}
            end,
            timeout=function()self:stop("A inicializacao demorou demais. Tente novamente com o jogo carregado.")end})
    end
    -- Late progress/retry callbacks must not reopen access after a valid Hub is ready.
    if not self.readyVisibility then
        self.readyVisibility = gui:GetPropertyChangedSignal("Enabled"):Connect(function()
            if gui.Enabled and self.presentationComplete252 and self:isValid() and self.boundHub
                and env[self.hubSlot] == self.boundHub then gui.Enabled = false end
        end)
    end
end
function Controller:hubClosed()
    self:stop(nil, true)
end
function Controller:stop(message, silent)
    if not self.active then return end
    self.active = false
    busy = false
    if self.watch then self.watch:Disconnect() end
    if self.readyVisibility then self.readyVisibility:Disconnect();self.readyVisibility = nil end
    local session = env.__AriseAutoSession
    if session and session.connection then session.connection:Disconnect() end
    env.__AriseAutoSession = nil
    if self.launchThread and self.launchThread ~= coroutine.running() then pcall(task.cancel, self.launchThread) end
    local callback = self.destroyHub
    self.destroyHub = nil
    if callback then pcall(callback) end
    if env.__VykronHubLicense == self then env.__VykronHubLicense = nil end
    -- Keep profile settings unchanged; expire only the current execution.
    if not silent then show(message or "Sessao encerrada. Valide a key novamente.") end
end
function Controller:accept(reply, startedAt)
    if not self.active or env.__VykronHubLicense ~= self then return false end
    local timing = Policy.accept(reply, startedAt, os.clock())
    if not timing then return false end
    self.token, self.deadline, self.renewAt = timing.token, timing.deadline, timing.renewAt
    self.licenseDeadline, self.licensePermanent = timing.licenseDeadline, timing.licensePermanent
    if type(reply.recuperacao) == "string" and #reply.recuperacao >= 64 and #reply.recuperacao <= 2048
        and reply.recuperacao:match("^R1%.") then self.recoveryProof = reply.recuperacao end
    if type(reply.vinculo) == "number" and reply.vinculo >= 1 and reply.vinculo < math.huge
        and reply.vinculo == math.floor(reply.vinculo) then self.bindingEpoch = reply.vinculo end
    return true
end
function Controller:getLicenseRemaining()
    if not self:isValid() then return 0, "expired" end
    if self.licensePermanent then return nil, "permanent" end
    if type(self.licenseDeadline) == "number" then
        return math.max(0, self.licenseDeadline - os.clock()), "timed"
    end
    return nil, "unknown"
end
-- LOADER TRANSPORT: bounded waits, discarded late replies, no credentials in diagnostics.
local function loaderPresent()
    return gui.Parent ~= nil and env.__VykronHubKeyGui == gui
end
function Controller:setAutoExecute(enabled)
    if self.hubId == "arise" then error("Use a opcao Misc da hub Arise") end
    assert(self:isValid(), "Sessao encerrada")
    assert(type(enabled) == "boolean", "Opcao invalida")
    if type(makefolder) == "function" then pcall(makefolder, "VykronHub/Profiles") end
    local path = "VykronHub/Profiles/" .. self.gameId .. "_" .. player.UserId .. ".json"
    local profile = readJson(path) or {}
    profile.userId, profile.autoExecute = player.UserId, enabled
    writefile(path, Http:JSONEncode(profile))
    if enabled then
        local autoPath="VykronHub/Profiles/AutoExecute_"..self.gameId..".luau"
        local session=assert(loadstring(readfile(autoPath)))(player.UserId,false,self.gameId)
        assert(session and session.queued,session and session.problem or "Auto Execute could not be armed")
        return session
    end
    local oldSession = env.__AriseAutoSession
    if oldSession and oldSession.connection then oldSession.connection:Disconnect() end
    env.__AriseAutoSession = nil
end
-- LOADER-MOBILE-135: bounded read-only failover; task wait duration survives a frozen executor clock.
local function loaderSeconds()
    if type(time)=="function"then local ok,n=pcall(time);if ok and type(n)=="number"and n==n then return n end end
    return os.clock()
end
local function transferProgress(stage)
    local elapsed=math.max(0,math.floor(loaderSeconds()-(stage.transferStarted or loaderSeconds())))
    local percent=stage.totalBytes and math.floor((stage.completedBytes or 0)/stage.totalBytes*100)or 0
    status.Text="Baixando: "..percent.."% · "..tostring(stage.completedParts or 0).." de "..tostring(stage.parts or "?").." partes · "..elapsed.." s"
    if type(loaderView)=="function"then loaderView("download",nil,percent/100)end
end
local function identifyPost(route,body,canContinue,options)
    local started=os.clock()
    local part=route=="/v1/script-chunk"and type(body.index)=="number"and(body.index+1)or nil
    local function allowed()return loaderPresent() and (not canContinue or canContinue())end
    local lastError="REDE_TIMEOUT";local elapsedTotal=0
    local choices={};for i,entry in ipairs(transports)do if(not options or not options.primaryOnly or i==1)and(not options or not options.skipPrimary or i>1)then choices[#choices+1]=entry end end
    for _,entry in ipairs(choices)do
        if not allowed()then return 0,{erro="REDE_CANCELADA"},nil,started end
        local remaining=(options and options.total or 40)-elapsedTotal
        if remaining<=0 then break end
        local budget=math.min(options and options.perClient or 12,remaining)
        local began=os.clock();local elapsed=0;local done,abandoned,ok,response=false,false,false,nil
        local stage=env.__VykronHubLoaderStatus or {};stage.transport=entry.name;stage.elapsed=0;env.__VykronHubLoaderStatus=stage
        networkNote(route,"pending",entry.name,began,0,part)
        local worker=task.spawn(function()
            local success,value=pcall(entry.fn,{
                Url=BASE..route,Method="POST",Timeout=budget,
                Headers={["Content-Type"]="application/json",Accept="application/json, text/plain",["Accept-Encoding"]="identity"},
                Body=Http:JSONEncode(body),
            })
            if not abandoned then ok,response,done=success,value,true end
        end)
        local shown=-1
        while not done and elapsed<budget and allowed()do
            local seconds=math.floor(elapsed)
            if seconds~=shown then
                shown=seconds
                local stage=env.__VykronHubLoaderStatus or {}
                stage.transport=entry.name;stage.elapsed=seconds
                env.__VykronHubLoaderStatus=stage
                if route=="/v1/script-chunk"then transferProgress(stage)
                elseif route:find("/v1/script",1,true)or route=="/v1/cache-source"then status.Text="Baixando a hub... · "..seconds.." s"
                else status.Text="Verificando o jogo... · "..seconds.." s"end
            end
            local dt=task.wait(0.1);elapsed+=type(dt)=="number"and dt==dt and math.max(0.1,dt)or 0.1
        end
        elapsedTotal+=elapsed
        if not done then
            abandoned=true;pcall(task.cancel,worker)
            local canceled=not allowed()
            networkNote(route,canceled and "canceled" or "timeout",entry.name,began,0,part)
            if canceled then return 0,{erro="REDE_CANCELADA"},nil,started end
            lastError="REDE_TIMEOUT"
        elseif not ok or type(response)~="table"then
            networkNote(route,"transport-failed",entry.name,began,0,part)
            lastError="REDE_TRANSPORTE"
        else
            local code=tonumber(response.StatusCode or response.Status)or 0
            local raw=response.Body;local decoded
            if type(raw)=="string"then
                local parsed,value=pcall(function()return Http:JSONDecode(raw)end)
                if parsed and type(value)=="table"then decoded=value end
            end
            if code==200 and route~="/v1/script"and route~="/v1/cache-source"and type(decoded)~="table"then
                networkNote(route,"invalid-response",entry.name,began,code,part)
                return 0,{erro="RESPOSTA_INVALIDA"},nil,started
            end
            networkNote(route,"response",entry.name,began,code,part)
            -- Do not continue after any HTTP response, including access denial.
            -- Prefer the working client for activation, renewal and runtime download.
            if code==200 then
                for i,p in ipairs(transports)do
                    if p==entry then table.remove(transports,i);table.insert(transports,1,entry);break end
                end
            end
            local headers=response.Headers or {}
            return code,decoded,raw,started,tonumber(headers["Retry-After"]or headers["retry-after"])
        end
    end
    return 0,{erro=lastError},nil,started
end

-- LICENSED CHUNKS 139: reconstruct exact bytes before existing license-marker/compile checks.
local function transferSHA256(data,allowed,progress)
    local band,bxor,bnot,rshift,rr=bit32.band,bit32.bxor,bit32.bnot,bit32.rshift,bit32.rrotate
    local K={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}
    local H={0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
    local function bytes(n)return string.char(rshift(n,24),band(rshift(n,16),255),band(rshift(n,8),255),band(n,255))end
    local length=#data
    data=data.."\128"..string.rep("\0",(55-length)%64)..bytes(math.floor(length/536870912))..bytes((length*8)%4294967296)
    local W={}
    for offset=1,#data,64 do
        if (offset-1)%16384==0 then
            if allowed and not allowed()then return nil end
            if progress and progress(math.min(length,offset-1),length,"portable")==false then return nil end
            if allowed then task.wait()end
        end
        for i=1,16 do local a,b,c,d=string.byte(data,offset+(i-1)*4,offset+(i-1)*4+3);W[i]=a*16777216+b*65536+c*256+d end
        for i=17,64 do local x,y=W[i-15],W[i-2];W[i]=(W[i-16]+bxor(rr(x,7),rr(x,18),rshift(x,3))+W[i-7]+bxor(rr(y,17),rr(y,19),rshift(y,10)))%4294967296 end
        local a,b,c,d,e,f,g,h=unpack(H)
        for i=1,64 do
            local t1=(h+bxor(rr(e,6),rr(e,11),rr(e,25))+bxor(band(e,f),band(bnot(e),g))+K[i]+W[i])%4294967296
            local t2=(bxor(rr(a,2),rr(a,13),rr(a,22))+bxor(band(a,b),band(a,c),band(b,c)))%4294967296
            h,g,f,e,d,c,b,a=g,f,e,(d+t1)%4294967296,c,b,a,(t1+t2)%4294967296
        end
        local values={a,b,c,d,e,f,g,h};for i=1,8 do H[i]=(H[i]+values[i])%4294967296 end
    end
    if progress and progress(length,length,"portable")==false then return nil end
    local hex={};for i=1,8 do hex[i]=string.format("%08x",H[i])end;return table.concat(hex)
end
local function transferVerifySHA256(data,expected,allowed,progress)
    local providers={};local function add(fn)if type(fn)=="function"then providers[#providers+1]=fn end end
    add(crypt and crypt.hash);add(syn and syn.crypt and syn.crypt.hash)
    if type(task.spawn)=="function"then
        for _,fn in ipairs(providers)do
            if not allowed()then return nil end
            local done,abandoned,digest=false,false,nil
            if progress and progress(nil,#data,"native")==false then return nil end
            local worker=task.spawn(function()
                local ok,vector=pcall(fn,"abc","sha256")
                local value
                if ok and type(vector)=="string"and vector:lower()=="ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"then
                    local success,result=pcall(fn,data,"sha256");if success and type(result)=="string"and #result==64 then value=result:lower()end
                end
                if not abandoned then digest,done=value,true end
            end)
            local waited=0
            while not done and waited<8 and allowed()do
                if progress and progress(nil,#data,"native")==false then break end
                local dt=task.wait(0.1);waited+=type(dt)=="number"and math.max(0.1,dt)or 0.1
            end
            if not done then abandoned=true;pcall(task.cancel,worker)end
            if not allowed()then return nil end
            if done and digest==expected then if progress then progress(#data,#data,"native")end;return digest end
        end
    end
    return transferSHA256(data,allowed,progress)
end
local function transferBase64(data)
    if type(data)~="string"or #data%4~=0 or #data>174764 then return nil end
    local decoder=crypt and crypt.base64 and crypt.base64.decode or crypt and crypt.base64decode or base64_decode
    if type(decoder)=="function"then
        local ok,vector=pcall(decoder,"YWJj")
        if ok and vector=="abc"then local decoded,value=pcall(decoder,data);if decoded and type(value)=="string"then return value end end
    end
    local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";local map={}
    for i=1,#alphabet do map[string.byte(alphabet,i)]=i-1 end
    local output={}
    for i=1,#data,4 do
        local a,b,c,d=string.byte(data,i,i+3)
        if not map[a]or not map[b]or(c~=61 and not map[c])or(d~=61 and not map[d])or(c==61 and d~=61)or((c==61 or d==61)and i+3~=#data)then return nil end
        local n=map[a]*262144+map[b]*4096+(map[c]or 0)*64+(map[d]or 0)
        output[#output+1]=string.char(math.floor(n/65536)%256)
        if c~=61 then output[#output+1]=string.char(math.floor(n/256)%256)end
        if d~=61 then output[#output+1]=string.char(n%256)end
    end
    return table.concat(output)
end
local function downloadParts(body,canContinue,restarted)
    local started=os.clock()
    if type(loaderView)=="function"then loaderView("download","Preparando o download...")end
    local function allowed()return loaderPresent()and(not canContinue or canContinue())end
    local function fail(code)return 409,{erro=code},nil,started end
    gui.Enabled=not quietStartup273
    local stage=env.__VykronHubLoaderStatus or {};stage.part=nil;stage.parts=nil;env.__VykronHubLoaderStatus=stage
    local code,manifest=identifyPost("/v1/script-manifest",body,allowed)
    if code~=200 then return code,manifest,nil,started end
    if type(manifest)~="table"or manifest.ok~=true or manifest.version~=1 or manifest.encoding~="base64"
        or type(manifest.sha256)~="string"or #manifest.sha256~=64 or not manifest.sha256:match("^[a-f0-9]+$")
        or type(manifest.bytes)~="number"or manifest.bytes%1~=0 or manifest.bytes<1 or manifest.bytes>16000000
        or manifest.chunkBytes~=131072 or manifest.chunks~=math.ceil(manifest.bytes/131072)then return fail("SCRIPT_TRANSFER_INVALID")end
    local parts={};local stopped=false;local failureCode,failureReply;local nextIndex,completed,finished=0,0,0
    stage.phase="download";stage.transferStarted=loaderSeconds();stage.parts=manifest.chunks;stage.totalBytes=manifest.bytes;stage.completedBytes=0;stage.completedParts=0
    local function running()return not stopped and allowed()end
    local function stop(code,reply)if not stopped then stopped=true;failureCode,failureReply=code,reply end end
    local function pull()
        while running()and nextIndex<manifest.chunks do
            local index=nextIndex;nextIndex+=1
            stage.part=index+1;transferProgress(stage)
            local code,reply=identifyPost("/v1/script-chunk",{sessao=body.sessao,dispositivo=body.dispositivo,sha256=manifest.sha256,index=index},running)
            if not running()then return end
            if code~=200 then stop(code,reply);return end
            local size=math.min(131072,manifest.bytes-index*131072)
            if type(reply)~="table"or reply.ok~=true or reply.sha256~=manifest.sha256 or reply.index~=index or reply.offset~=index*131072
                or reply.bytes~=size or reply.totalBytes~=manifest.bytes then stop(409,{erro="SCRIPT_TRANSFER_INVALID"});return end
            local decoded=transferBase64(reply.data)
            if not decoded or #decoded~=size then stop(409,{erro="SCRIPT_TRANSFER_INVALID"});return end
            parts[index+1]=decoded;completed+=1;stage.completedParts=completed;stage.completedBytes+=size;transferProgress(stage)
        end
    end
    if type(task.spawn)=="function"then
        local workers={};local count=math.min(4,manifest.chunks)
        for i=1,count do workers[i]=task.spawn(function()
            local ok=pcall(pull);if not ok then stop(409,{erro="SCRIPT_TRANSFER_INVALID"})end;finished+=1
        end)end
        local cleanupWait=0
        while finished<count do
            if not allowed()then stop(409,{erro="REDE_CANCELADA"})end
            if stopped then cleanupWait+=0.1;if cleanupWait>=1 then break end end
            task.wait(0.1)
        end
        if finished<count then stopped=true;for _,worker in ipairs(workers)do pcall(task.cancel,worker)end end
    else pull()end
    if not allowed()then return fail("REDE_CANCELADA")end
    if stopped then
        if failureCode==409 and type(failureReply)=="table"and failureReply.erro=="SCRIPT_CHANGED"and not restarted then return downloadParts(body,canContinue,true)end
        return failureCode or 409,failureReply or{erro="SCRIPT_TRANSFER_INVALID"},nil,started
    end
    if completed~=manifest.chunks then return fail("SCRIPT_TRANSFER_INVALID")end
    local source=table.concat(parts);parts=nil
    stage.phase="integrity";stage.stage="/startup/integrity";local integrityStarted=loaderSeconds();local timedOut=false
    local function progress(bytes,total,method)
        local elapsed=math.max(0,math.floor(loaderSeconds()-integrityStarted));stage.hashMethod=method;stage.elapsed=elapsed
        stage.progress=bytes and math.floor(bytes/total*100)or nil
        status.Text="Download concluido. Conferindo arquivo"..(bytes and ": "..stage.progress.."%"or "...").." · "..elapsed.." s"
        if type(loaderView)=="function"then loaderView("integrity",nil,bytes and bytes/total or nil)end
        if elapsed>=120 then timedOut=true;return false end
        return allowed()
    end
    progress(0,#source,"portable");networkNote("/startup/integrity","pending","integrity",os.clock(),0)
    local digest=#source==manifest.bytes and transferVerifySHA256(source,manifest.sha256,allowed,progress)or nil
    if digest~=manifest.sha256 then
        networkNote("/startup/integrity",timedOut and "timeout"or"failed",stage.hashMethod,os.clock(),0)
        return fail(not allowed()and "REDE_CANCELADA"or timedOut and "SCRIPT_VERIFY_TIMEOUT"or"SCRIPT_INTEGRITY")
    end
    stage.phase="opening";stage.stage="/startup/open";stage.openingStarted=loaderSeconds();status.Text="Arquivo conferido. Abrindo a hub..."
    if type(loaderView)=="function"then loaderView("opening",status.Text)end
    networkNote("/startup/integrity","verified",stage.hashMethod,os.clock(),200)
    return 200,nil,source,started,manifest
end
-- END LICENSED CHUNKS 139

-- RUNTIME DOWNLOAD POLICY 141 / CACHE142
local cacheRoot142="VykronHub/RuntimeCache142/"
local function validManifest142(m)
    return type(m)=="table"and m.ok==true and m.version==1 and m.encoding=="base64"
        and type(m.sha256)=="string"and #m.sha256==64 and m.sha256:match("^[a-f0-9]+$")
        and type(m.bytes)=="number"and m.bytes%1==0 and m.bytes>0 and m.bytes<=16000000
        and m.chunkBytes==131072 and m.chunks==math.ceil(m.bytes/131072)
end
local function cachePath142(hash)return cacheRoot142..tostring(game.GameId).."-"..hash..".lua"end
local function legacyRuntimeDownload252(body,canContinue)
    local started=os.clock()
    local function allowed()return loaderPresent()and(not canContinue or canContinue())end
    local function canceled()return 0,{erro="REDE_CANCELADA"},nil,started end
    -- Only the obsolete transfer preference is removed. Keys, language and mask remain.
    if preferences.downloadModes~=nil then
        preferences.downloadModes=nil
        pcall(function()writefile("VykronHub/loader-ui.json",Http:JSONEncode(preferences))end)
    end
    local manifest,manifestTried
    local function getManifest()
        if manifestTried then return manifest end
        manifestTried=true
        local code,reply=identifyPost("/v1/script-manifest",body,allowed,{total=4,perClient=4,primaryOnly=true})
        if code==200 and validManifest142(reply)then manifest=reply;return manifest end
        if code==401 or code==403 or code==429 then return nil,code,reply end
        -- Older/unavailable manifest service never grants cache access.
        return nil
    end
    local function verify(text,m)
        if not allowed()or type(text)~="string"or #text~=m.bytes or not text:find("-- STUDYHUB-LICENSED-1",1,true)then return false end
        loaderView("integrity","Conferindo arquivo...")
        return transferVerifySHA256(text,m.sha256,allowed,function(bytes,total,method)
            local stage=env.__VykronHubLoaderStatus or{};stage.hashMethod=method;env.__VykronHubLoaderStatus=stage
            if not allowed()then return false end
            return true
        end)==m.sha256 and allowed()
    end
    local function store(text,m)
        if not validManifest142(m)or not allowed()or type(writefile)~="function"then return end
        local key=cacheRoot142..tostring(game.GameId)..".json"
        pcall(function()
            if type(makefolder)=="function"then pcall(makefolder,"VykronHub");pcall(makefolder,cacheRoot142:sub(1,-2))end
            local path=cachePath142(m.sha256)
            writefile(path,text);assert(readfile(path)==text,"Runtime cache write failed")
            if not allowed()then return end
            local previous=readJson(key)
            writefile(key,Http:JSONEncode({version=1,gameId=tostring(game.GameId),sha256=m.sha256,bytes=m.bytes}))
            -- Keep one completed protected version; never touch profiles or license files.
            if type(previous)=="table"and type(previous.sha256)=="string"and #previous.sha256==64 and previous.sha256:match("^[a-f0-9]+$")and previous.sha256~=m.sha256 and type(delfile)=="function"then pcall(delfile,cachePath142(previous.sha256))end
        end)
    end
    local index=readJson(cacheRoot142..tostring(game.GameId)..".json")
    if type(index)=="table"and index.version==1 and index.gameId==tostring(game.GameId)then
        local m,code,reply=getManifest()
        if code then return code,reply,nil,started end
        if m and index.sha256==m.sha256 and index.bytes==m.bytes then
            local ok,text=pcall(readfile,cachePath142(m.sha256))
            if ok and verify(text,m)then
                networkNote("/startup/cache","verified","local",started,200)
                loaderView("opening","Arquivo conferido. Abrindo a hub...")
                return 200,nil,text,started
            end
        end
    end
    if not allowed()then return canceled()end
    loaderView("download","Baixando a hub...")
    -- Every cache miss starts fast, including devices which previously needed parts.
    local code,reply,source,at=identifyPost("/v1/script",body,allowed,{total=8,perClient=8,primaryOnly=true})
    local function valid(text)return type(text)=="string"and text:find("-- STUDYHUB-LICENSED-1",1,true)end
    if not allowed()then return canceled()end
    local function accepted(c,r,text,t)
        if c~=200 or not valid(text)then return nil end
        local m,mc,mr=getManifest()
        if mc then return {mc,mr,nil,t}end
        if not allowed()then return {canceled()}end
        if m then
            if not verify(text,m)then return nil end
            store(text,m)
        end
        if not allowed()then return {canceled()}end
        loaderView("opening","Arquivo conferido. Abrindo a hub...")
        return {200,nil,text,t}
    end
    local result=accepted(code,reply,source,at)
    if result then return table.unpack(result,1,4)end
    if not allowed()then return canceled()end
    if code==401 or code==403 or code==429 or Policy.classify(code,reply)~="retry"and code~=200 then return code,reply,source,at end
    -- A different HTTP client is tried before chunk reconstruction, within a bounded budget.
    code,reply,source,at=identifyPost("/v1/script",body,allowed,{total=8,perClient=8,skipPrimary=true})
    if not allowed()then return canceled()end
    result=accepted(code,reply,source,at)
    if result then return table.unpack(result,1,4)end
    if not allowed()then return canceled()end
    if code==401 or code==403 or code==429 or Policy.classify(code,reply)~="retry"and code~=200 then return code,reply,source,at end
    compatibilityNotice(false)
    local m
    code,reply,source,at,m=downloadParts(body,allowed)
    if code==200 and valid(source)and allowed()then
        if validManifest142(m)then store(source,m)end
        return code,reply,source,at
    end
    if not allowed()then return canceled()end
    return code,reply,source,at
end

local createCache252=(function()
-- Stable canonical cache with fresh server authorization and execution receipt per open.
return function(D)
    local function fail(code,status)error({code=code,status=status or 0},0)end
    local function allowed()if not D.allowed()then fail('REDE_CANCELADA')end end
    local function progress(stage,data)if D.onProgress then pcall(D.onProgress,stage,data or{})end end
    local function post(route,extra)
        allowed();local body=D.session();for k,v in pairs(extra or{})do body[k]=v end
        local status,value=D.post(route,body);allowed()
        if status~=200 then fail(type(value)=='table'and value.erro or'TRANSFER_FAILED',status)end
        return value
    end
    local function valid(m)
        return type(m)=='table'and m.ok==true and m.version==2 and m.encoding=='base64'
            and type(m.sha256)=='string'and #m.sha256==64 and m.sha256:match('^[a-f0-9]+$')
            and type(m.bytes)=='number'and m.bytes%1==0 and m.bytes>0 and m.bytes<=16000000
            and m.chunkBytes==131072 and m.chunks==math.ceil(m.bytes/131072)
            and type(m.deliveryId)=='string'and #m.deliveryId==52 and m.deliveryId:match('^vd_[a-f0-9]+%.[a-f0-9]+$')and m.deliveryId:sub(36,36)=='.'
    end
    local function verify(source,m)
        if type(source)~='string'or #source~=m.bytes or not source:find('-- STUDYHUB-LICENSED-1',1,true)then return false end
        progress('integrity',{total=m.bytes})
        return D.sha256(source,m.sha256,D.allowed,function(bytes,total)
            progress('integrity',{bytes=bytes,total=total});return D.allowed()
        end)==m.sha256 and D.allowed()
    end
    return {open=function()
        local started=D.clock();local m=post('manifest');if not valid(m)then fail('INVALID_CACHE_MANIFEST')end
        progress('manifest',{total=m.bytes})
        local source,hit;local cachePath=D.directory..tostring(D.gameId)..'-'..m.sha256..'.lua'
        local ok,index=pcall(D.readIndex)
        if ok and type(index)=='table'and index.sha256==m.sha256 and index.bytes==m.bytes then
            local read,text=pcall(D.read,cachePath)
            if read then progress('cache',{total=m.bytes});if verify(text,m)then source=text;hit=true end end
        end
        if not source then
            local at=D.clock();progress('download',{bytes=0,total=m.bytes})
            local got,result=pcall(post,'source',{deliveryId=m.deliveryId,sha256=m.sha256})
            if got then source=result
            else
                local status=type(result)=='table'and result.status or 0
                if status~=0 and status<500 then error(result,0)end
                -- The same authorized receipt binds every part. No transport fallback
                -- may turn an authentication denial into a cached/offline execution.
                local parts,received={},0
                for index=0,m.chunks-1 do
                    local packet=post('chunk',{deliveryId=m.deliveryId,sha256=m.sha256,index=index})
                    local size=math.min(m.chunkBytes,m.bytes-index*m.chunkBytes)
                    if type(packet)~='table'or packet.ok~=true or packet.index~=index or packet.offset~=index*m.chunkBytes
                        or packet.sha256~=m.sha256 or packet.bytes~=size or packet.totalBytes~=m.bytes then fail('SCRIPT_TRANSFER_INVALID')end
                    local decoded=D.decode(packet.data)
                    if type(decoded)~='string'or #decoded~=size then fail('SCRIPT_TRANSFER_INVALID')end
                    parts[#parts+1]=decoded;received+=size
                    progress('download',{bytes=received,total=m.bytes,elapsed=D.clock()-at})
                end
                source=table.concat(parts)
            end
            progress('download',{bytes=type(source)=='string'and #source or 0,total=m.bytes,elapsed=D.clock()-at})
            if not verify(source,m)then fail('SCRIPT_INTEGRITY')end
            allowed();pcall(function()D.write(cachePath,source);assert(D.read(cachePath)==source);D.writeIndex({sha256=m.sha256,bytes=m.bytes})end)
        end
        allowed();progress('complete',{total=m.bytes,cacheHit=hit==true})
        local prefix='-- VYKRON-DELIVERY-1 '..m.deliveryId..'\ndo local e=(getgenv and getgenv())or _G;e.__VykronDelivery='..D.quote(m.deliveryId)..' end\n'
        return{source=prefix..source,cacheHit=hit==true,downloadedBytes=hit and 0 or m.bytes,elapsedMs=math.floor((D.clock()-started)*1000),deliveryId=m.deliveryId}
    end}
end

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
-- END RUNTIME DOWNLOAD POLICY 141

local function post(route, body, canContinue)
    if route=="/v1/script"and game.GameId==7074860883 then return runtimeDownload(body,canContinue)end
    if route=="/v1/jogo"or route=="/v1/script"then return identifyPost(route,body,canContinue)end
    local elapsed=0
    local startedAt = os.clock()
    local done, abandoned, ok, response = false, false, nil, nil
    local activeTransport
    local worker = task.spawn(function()
        local success,value=false,nil
        for _,entry in ipairs(transports) do
            if abandoned then return end
            activeTransport=entry.name
            success,value=pcall(entry.fn,{Url=BASE..route,Method="POST",
                Timeout=40,Headers={["Content-Type"]="application/json",Accept="application/json, text/plain",["Accept-Encoding"]="identity"},Body=Http:JSONEncode(body)})
            if success and type(value)=="table" then break end
            -- Only unsupported/throwing transports fall back. HTTP auth errors never do.
        end
        if not abandoned then ok,response,done=success,value,true end
    end)
    while not done and elapsed<40 and loaderPresent()and(not canContinue or canContinue())do
        local dt=task.wait(0.1);elapsed+=type(dt)=="number"and dt==dt and math.max(0.1,dt)or 0.1
        local stage=env.__VykronHubLoaderStatus or {};stage.transport=activeTransport;stage.elapsed=math.floor(elapsed);env.__VykronHubLoaderStatus=stage
    end
    if not done then
        abandoned = true
        pcall(task.cancel, worker)
        local canceled=not loaderPresent() or canContinue and not canContinue()
        networkNote(route,canceled and "canceled" or "timeout",activeTransport,startedAt,0)
        return 0,{erro=canceled and "REDE_CANCELADA" or "REDE_TIMEOUT"},nil,startedAt
    end
    if not ok or type(response) ~= "table" then networkNote(route,"transport-failed",activeTransport,startedAt,0);return 0,nil,nil,startedAt end
    local code = tonumber(response.StatusCode or response.Status) or 0
    local raw = response.Body
    local decoded
    if type(raw) == "string" then
        local parsed, value = pcall(function() return Http:JSONDecode(raw) end)
        if parsed and type(value) == "table" then decoded = value end
    end
    if code == 200 and route ~= "/v1/script" and type(decoded) ~= "table" then
        networkNote(route,"invalid-response",activeTransport,startedAt,code)
        return 0, {erro = "RESPOSTA_INVALIDA"}, nil, startedAt
    end
    local headers = response.Headers or {}
    local retryAfter = tonumber(headers["Retry-After"] or headers["retry-after"])
    networkNote(route,"response",activeTransport,startedAt,code)
    return code, decoded, raw, startedAt, retryAfter
end
-- END LOADER TRANSPORT
local messages = {
    SCRIPT_VERIFY_TIMEOUT="A conferencia do arquivo demorou demais. Tente novamente.",
    SCRIPT_CHANGED="A hub foi atualizada durante o download. Tente novamente.",
    SCRIPT_TRANSFER_INVALID="Uma parte do download da hub veio invalida. Tente novamente.",
    SCRIPT_INTEGRITY="O download da hub veio incompleto ou alterado. Tente novamente.",
    ACESSO_BLOQUEADO = "Acesso bloqueado permanentemente. Entre em contato com o suporte.",
    ATUALIZE_LOADER = "O executor nao forneceu identificacao compativel. Atualize o executor e reexecute o loader oficial.",
    KEY_INVALIDA = "Key invalida.", KEY_REVOGADA = "Key revogada.", KEY_EXPIRADA = "Sua key expirou.",
    DISPOSITIVO_INVALIDO = "Dispositivo ou vinculo alterado. Valide manualmente; para trocar de aparelho, use /resethwid no Discord.",
    SESSAO_INVALIDA = "Sessao invalidada ou servidor reiniciado. Valide a key novamente.",
    MUITAS_TENTATIVAS = "Muitas tentativas. Aguarde um minuto.",
    JOGO_NAO_SUPORTADO = "Este jogo ainda nao tem uma hub cadastrada e ativa.",
    HUB_SEM_ACESSO = "Sua key nao inclui acesso a esta hub. Consulte a equipe no Discord.",
    FALHA_AO_SALVAR = "O servidor nao conseguiu salvar. Tente novamente em instantes.",
    SCRIPT_UPSTREAM_TIMEOUT = "O GitHub demorou para entregar a hub. Tente novamente em instantes.",
    SCRIPT_UPSTREAM_FAILED = "Falha ao baixar a hub do GitHub. Tente novamente em instantes.",
    SCRIPT_UNAVAILABLE = "O arquivo da hub esta temporariamente indisponivel.",
    SCRIPT_INVALID_RESPONSE = "O GitHub retornou um arquivo da hub invalido.",
    REDE_TIMEOUT = "A conexao expirou. Tente validar novamente.",
    REDE_CANCELADA = "Requisicao cancelada.",
    REDE_TRANSPORTE = "O executor nao conseguiu executar a conexao HTTP.",
    RESPOSTA_INVALIDA = "Resposta temporariamente invalida do servidor. Tente novamente.",
    RECUPERACAO_INVALIDA = "A confirmacao da sessao venceu ou mudou. Valide manualmente para continuar.",
    VALIDACAO_MANUAL = "Clique em Validar e entrar uma vez para confirmar o vinculo deste loader atualizado.",
}
local function problem(reply,fallback)
    local stage=env.__VykronHubLoaderStatus or {}
    local errorCode=type(reply)=="table"and reply.erro or "CONNECTION_FAILED"
    if type(errorCode)~="string"or #errorCode>64 or not errorCode:match("^[A-Z0-9_]+$")then errorCode="CONNECTION_FAILED"end
    local message=type(reply)=="table"and messages[errorCode]or fallback
    UX.errorCode=errorCode
    return message or fallback
end
-- LOADER STARTUP: retry only transient failures, never expiry/revocation/device changes.
local function startupPost(route, body, canContinue)
    local began=os.clock()
    local totalWait=0
    local stages = {["/v1/jogo"] = "Identificando o jogo", ["/v1/ativar"] = "Validando a key", ["/v1/script"] = "Carregando a hub"}
    local lastCode, lastReply, lastRaw, lastStart = 0, nil, nil, began
    local function allowed() return loaderPresent() and (not canContinue or canContinue()) end
    for attempt = 1, 3 do
        if not allowed() then break end
        env.__VykronHubLoaderStatus = {stage = route, attempt = attempt}
        if route=="/v1/script"then loaderView("download","Baixando a hub...")else loaderView("checking","Verificando sua key...")end
        local code, reply, raw, started, retryAfter = post(route, body, allowed)
        lastCode, lastReply, lastRaw, lastStart = code, reply, raw, started
        if not allowed() then break end
        env.__VykronHubLoaderStatus.status = code
        if Policy.classify(code, reply) == "retry" then gui.Enabled = not quietStartup273;panel250.warning("A conexão está demorando. Tentando outra forma de download...")end
        if Policy.classify(code, reply) ~= "retry" or attempt == 3 then return code, reply, raw, started end
        local pause = code == 429 and math.max(60, retryAfter or 60) or attempt * 3
        if totalWait+pause>=150 then break end
        local waited=0
        while allowed()and waited<pause do
            status.Text = "Conexao temporariamente indisponivel. Nova tentativa em " .. math.ceil(pause-waited) .. " s..."
            local dt=task.wait(0.25);local step=type(dt)=="number"and dt==dt and math.max(0.25,dt)or 0.25;waited+=step;totalWait+=step
        end
    end
    return lastCode, lastReply, lastRaw, lastStart
end
local function waitForGameReady()
    if game.GameId ~= 7074860883 then return true end
    local elapsed=0
    while loaderPresent()and elapsed<90 do
        local storage = game:GetService("ReplicatedStorage")
        local modules = storage:FindFirstChild("SharedModules")
        local indexer = storage:FindFirstChild("Indexer")
        local scripts = player:FindFirstChild("PlayerScripts")
        local ui = scripts and scripts:FindFirstChild("NewUI", true)
        local character = player.Character
        local enemies = modules and modules:FindFirstChild("Enemies")
        local ready = modules and modules:FindFirstChild("WeaponsModule") and modules:FindFirstChild("ClientData")
            and enemies and enemies:FindFirstChild("EnemyLocal") and storage:FindFirstChild("BridgeNet2")
            and indexer and indexer:FindFirstChild("StatsInfo") and indexer:FindFirstChild("BalanceInfo")
            and ui and ui:FindFirstChild("Screens") and character and character:FindFirstChild("HumanoidRootPart")
            and player:GetAttribute("Loaded") ~= false and not player.GameplayPaused
        if ready then return true end
        status.Text = "Aguardando o jogo e o personagem carregarem..."
        local dt=task.wait(0.5);elapsed+=type(dt)=="number"and dt==dt and math.max(0.5,dt)or 0.5
    end
    return false
end
-- END LOADER STARTUP
-- LOADER SESSION RECOVERY: never fall back to device-binding activation.
local function recoverSession(c)
    if type(c.recoveryProof) ~= "string" then
        c:stop("Atualize o servidor de keys e valide manualmente uma vez para habilitar a recuperacao automatica.")
        return false
    end
    for attempt = 1, 3 do
        if not c:isValid() then return false end
        local code, reply, _, began = post("/v1/recuperar", {key = c.key, userId = tostring(player.UserId),
            dispositivo = c.device, gameId = tostring(game.GameId), recuperacao = c.recoveryProof}, function() return c:isValid() end)
        if not c:isValid() then return false end
        if code == 200 and type(reply) == "table" and reply.protocolo == 2 and type(reply.hub) == "table"
            and reply.hub.id == (c.hubId or "arise") and c:accept(reply, began) then
            if c.ready then gui.Enabled = false end
            return true
        end
        if code == 404 then c:stop("Atualize o servidor de keys para habilitar a recuperacao automatica.") return false end
        if Policy.classify(code, reply) ~= "retry" then
            c:stop(problem(reply, "Nao foi possivel recuperar a sessao. Valide manualmente.")) return false
        end
        if attempt == 3 then break end
        local untilAt = os.clock() + (code == 429 and 60 or attempt * 3)
        while c:isValid() and os.clock() < untilAt do task.wait(0.25) end
    end
    if c:isValid() then c:stop("Nao foi possivel recuperar a sessao por falha de conexao. Tente novamente.") end
    return false
end
-- END LOADER SESSION RECOVERY

-- Install inside the existing licensed loader, after recoverSession and before launch.
-- Optional methods: existing /v1/script behavior is unchanged.
do
    local function modulePost(self,route,body)
        assert(self:isValid(),"Sessao encerrada")
        body.sessao,body.dispositivo=self.token,self.device
        local code,reply=startupPost(route,body,function()return self:isValid()end)
        if self:isValid() and Policy.classify(code,reply)=="reauth" and recoverSession(self) then
            body.sessao=self.token
            code,reply=startupPost(route,body,function()return self:isValid()end)
        end
        assert(self:isValid(),"Sessao encerrada")
        if code~=200 or type(reply)~="table" or reply.ok~=true or reply.protocolo~=2 then
            if Policy.classify(code,reply)=="stop" and type(reply)=="table"
                and (reply.erro=="ACESSO_BLOQUEADO" or reply.erro=="ATUALIZE_LOADER" or reply.erro=="KEY_EXPIRADA" or reply.erro=="KEY_REVOGADA" or reply.erro=="DISPOSITIVO_INVALIDO") then
                self:stop(problem(reply,"Acesso encerrado"))
            end
            error(type(reply)=="table" and tostring(reply.erro or "MODULE_REQUEST_FAILED") or "MODULE_REQUEST_FAILED",0)
        end
        return reply
    end
    function Controller:moduleManifest(releaseId)
        local requested=self.moduleRelease or releaseId
        local reply=modulePost(self,"/v1/manifest",{releaseId=requested})
        assert(type(reply.manifest)=="table" and (not requested or reply.manifest.releaseId==requested),"Manifest de outra versao")
        self.moduleRelease=reply.manifest.releaseId
        -- VYKRON-MODULE-PROGRESS-1: keep first startup visible until attach succeeds.
        self.moduleDownloadSeen=self.moduleDownloadSeen or {}
        self.moduleDownloadCount=self.moduleDownloadCount or 0
        self.moduleDownloadTotal=#reply.manifest.modules
        if not self.ready then
            gui.Enabled=not quietStartup273
            status.Text="Carregando modulos: "..self.moduleDownloadCount.."/"..self.moduleDownloadTotal.."..."
        end
        return reply.manifest
    end
    function Controller:moduleSource(moduleId,releaseId)
        assert(type(moduleId)=="string" and releaseId==self.moduleRelease,"Manifest deve ser fixado primeiro")
        -- No source disk cache: every module request is authorized by the server.
        local ok,reply=pcall(modulePost,self,"/v1/module",{moduleId=moduleId,releaseId=releaseId})
        if not ok and reply=="MANIFEST_NECESSARIO" then
            self:moduleManifest(releaseId)
            reply=modulePost(self,"/v1/module",{moduleId=moduleId,releaseId=releaseId})
        elseif not ok then error(reply,0)end
        assert(reply.moduleId==moduleId and reply.releaseId==releaseId,"Resposta de modulo incompatível")
        if not self.ready then
            self.moduleDownloadSeen=self.moduleDownloadSeen or {}
            if not self.moduleDownloadSeen[moduleId]then
                self.moduleDownloadSeen[moduleId]=true
                self.moduleDownloadCount=(self.moduleDownloadCount or 0)+1
            end
            gui.Enabled=not quietStartup273
            status.Text="Carregando modulos: "..tostring(self.moduleDownloadCount or 0).."/"..tostring(self.moduleDownloadTotal or "?").."..."
        end
        return reply
    end
end

local function launch(key, automatic)
    if busy then return end
    busy = true
    gui.Enabled=not quietStartup273;notice.Text="";UX.errorCode=nil;loaderView("checking","Verificando sua key...")
    status.TextColor3=muted
    status.Text = "Conectando ao servidor de licencas..."
    local setupOK, setup = pcall(function()
        assert(type(requestHttp) == "function", "Executor sem suporte a requisicoes POST.")
        assert(type(readfile) == "function" and type(writefile) == "function", "Executor sem arquivos locais.")
        if type(makefolder) == "function" then pcall(makefolder, "VykronHub") end
        if type(makefolder)=="function"then pcall(makefolder,"VykronHub/Profiles")end
        writefile("VykronHub/Profiles/AutoExecute_"..tostring(game.GameId)..".luau",bootstrap)
        local oldAuto = env.__AriseAutoSession
        if oldAuto and oldAuto.connection then oldAuto.connection:Disconnect() end
        env.__AriseAutoSession = nil
        return getDevice()
    end)
    if not setupOK then busy = false show(tostring(setup)) return end
    local device = setup
    if not waitForGameReady() then busy = false show("O jogo ainda nao terminou de carregar. Tente validar novamente.") return end
    local bindingEpoch = Policy.bindingEpoch(keyStore144.read(), game.GameId, key)
    local resolved
    if game.GameId==7074860883 then resolved={hub={id="arise"}}else
    local resolveCode;resolveCode, resolved = startupPost("/v1/jogo", {gameId = tostring(game.GameId)})
    if resolveCode ~= 200 or type(resolved) ~= "table" or resolved.protocolo ~= 2 or type(resolved.hub) ~= "table" then
        busy = false
        show(problem(resolved, "Atualize o servidor para a versao MultiJogos ou tente novamente."))
        return
    end
    end
    local code, reply, _, startedAt = startupPost("/v1/ativar", {key = key, userId = tostring(player.UserId), dispositivo = device, gameId = tostring(game.GameId), automatico = automatic == true, vinculoEsperado = bindingEpoch, identidade = licenseIdentity()})
    if not gui.Parent then busy = false return end
    local c = setmetatable({active = true, deadline = 0, renewAt = 0, device = device,
        gameId = tostring(game.GameId), hubId = resolved.hub.id}, Controller)
    env.__VykronHubLicense = c
    c.key = key
    if code ~= 200 or type(reply) ~= "table" or reply.protocolo ~= 2 or type(reply.hub) ~= "table"
        or reply.hub.id ~= c.hubId or not c:accept(reply, startedAt) then
        c:stop(problem(reply, "Nao foi possivel validar. Verifique o servidor e tente novamente."))
        busy = false return
    end
    panel250.setGame(reply.hub.name or(game.GameId==7074860883 and"ARISE CROSSOVER"or"VYKRON HUB"))
    -- Persist only after server authorization, before any runtime download can fail.
    if not keyStore144.remember(game.GameId,key,c.hubId,c.bindingEpoch)then
        c:stop("Nao foi possivel gravar a key. Confira o acesso a arquivos do executor.")
        busy=false;return
    end
    local function bindOriginal()
        local slot = c.hubId == "arise" and "__VykronHub" or "__VykronHubRuntime"
        local hub = env[slot]
        if hub and type(hub.destroy) == "function" and not c.boundHub then
            c.boundHub, c.hubSlot = hub, slot
            c:attach(function() hub.destroy() end)
        end
    end
    c.watch = RunService.Heartbeat:Connect(function()
        if c.boundHub and env[c.hubSlot] ~= c.boundHub then c:stop(nil, true) return end
        if c:isValid() then bindOriginal() end
        if not c:isValid() then c:stop("Autorizacao vencida sem renovacao. Valide sua key novamente.") end
    end)
    -- Network renewal runs separately; a blocked request cannot block the deadline watchdog.
    task.spawn(function()
        while c.active do
            task.wait(0.25)
            if not c:isValid() then break end
            if os.clock() >= c.renewAt then
                local httpCode, data, _, began = post("/v1/renovar", {sessao = c.token, dispositivo = device}, function() return c:isValid() end)
                if not c:isValid() then break end
                local result = Policy.classify(httpCode, data)
                if result == "success" and c:accept(data, began) then
                    -- Updated only by a confirmed response.
                elseif result == "retry" then c.renewAt = os.clock() + (httpCode == 429 and 60 or 10)
                elseif result == "reauth" then recoverSession(c)
                else c:stop(problem(data, "Falha na validacao da sessao. Valide sua key novamente.")) end
            end
        end
    end)
    status.Text = "Licenca validada. Carregando a hub..."
    local scriptCode, scriptReply, source = startupPost("/v1/script", {sessao = c.token, dispositivo = device}, function() return c:isValid() end)
    if c:isValid() and Policy.classify(scriptCode, scriptReply) == "reauth" and recoverSession(c) then
        scriptCode, scriptReply, source = startupPost("/v1/script", {sessao = c.token, dispositivo = device}, function() return c:isValid() end)
    end
    if not c:isValid() then busy = false return end
    if scriptCode ~= 200 then
        c:stop(problem(scriptReply, "Nao foi possivel baixar a hub. Verifique a conexao e tente novamente."))
        busy = false return
    end
    if type(source) ~= "string" or not source:find("-- STUDYHUB-LICENSED-1", 1, true) then
        c:stop("Publique o runtime licenciado no servidor. O codigo atual ainda nao e compativel.")
        busy = false return
    end
    -- Compile before executing. A failed download is retried, never executed partially.
    -- Some executors reject one call form (or the first call) of loadstring with a vague error such as
    -- "Argument 1 missing or nil". Try the equivalent forms right away instead of waiting for a new download.
    local function compileRuntime(text)
        local forms, notes = {}, {}
        local function add(label, f, withName)
            if type(f) == "function" then forms[#forms + 1] = {label, f, withName} end
        end
        add("loadstring+name", loadstring, true)
        add("loadstring", loadstring, false)
        local okGlobal, globalEnv = pcall(getgenv)
        local alt = okGlobal and type(globalEnv) == "table" and rawget(globalEnv, "loadstring") or nil
        if alt ~= loadstring then add("getgenv+name", alt, true) add("getgenv", alt, false) end
        for index, form in ipairs(forms) do
            local ok, result, diagnostic
            if form[3] then ok, result, diagnostic = pcall(form[2], text, "VykronHubLicensed")
            else ok, result, diagnostic = pcall(form[2], text) end
            if ok and type(result) == "function" then return result, form[1], notes end
            notes[#notes + 1] = form[1] .. ": " .. tostring(ok and diagnostic or result):sub(1, 160)
            if index < #forms then task.wait(0.2) end
        end
        -- Last resort: a fresh thread (some executors only accept the call from their own thread context).
        local holder
        pcall(task.spawn, function() holder = table.pack(pcall(loadstring, text)) end)
        if holder and holder[1] and type(holder[2]) == "function" then return holder[2], "thread", notes end
        notes[#notes + 1] = "thread: " .. tostring(holder and (holder[1] and holder[3] or holder[2]) or "sem resposta"):sub(1, 160)
        return nil, nil, notes
    end
    local function executorName()
        local ok, name = pcall(function()
            if identifyexecutor then return table.concat({identifyexecutor()}, " ") end
            return "unknown"
        end)
        return ok and tostring(name):sub(1, 60) or "?"
    end
    loaderView("opening","Arquivo conferido. Abrindo a hub...")
    local fn, compileProblem, compileForm, compileNotes, compileTries
    for compileAttempt = 1, 3 do
        if not c:isValid() then busy = false return end
        local result, how, notes = compileRuntime(source)
        if result then fn, compileForm, compileNotes, compileTries = result, how, notes, compileAttempt break end
        compileProblem = table.concat(notes, " | "):sub(1, 1200)
        warn("[VykronHub] Runtime compile attempt " .. compileAttempt .. ": " .. compileProblem)
        pcall(function()
            writefile("VykronHub/loader-error.json", Http:JSONEncode({stage = "compile", attempt = compileAttempt,
                placeId = game.PlaceId, gameId = game.GameId, utc = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                executor = executorName(), bytes = #source, message = compileProblem}))
        end)
        if compileAttempt >= 3 then break end
        local untilAt = os.clock() + compileAttempt * 5
        status.Text = "Falha ao compilar a hub. Baixando novamente · tentativa " .. (compileAttempt + 1) .. "/3…"
        while c:isValid() and os.clock() < untilAt do task.wait(0.25) end
        if not c:isValid() then busy = false return end
        scriptCode, scriptReply, source = startupPost("/v1/script", {sessao = c.token, dispositivo = device}, function() return c:isValid() end)
        if c:isValid() and Policy.classify(scriptCode, scriptReply) == "reauth" and recoverSession(c) then
            scriptCode, scriptReply, source = startupPost("/v1/script", {sessao = c.token, dispositivo = device}, function() return c:isValid() end)
        end
        if not c:isValid() then busy = false return end
        if scriptCode ~= 200 then c:stop(problem(scriptReply, "Falha ao baixar novamente a hub. Confira a conexao.")) busy = false return end
        if type(source) ~= "string" or not source:find("-- STUDYHUB-LICENSED-1", 1, true) then
            c:stop("Resposta recebida nao e um runtime licenciado. Confira a publicacao no servidor.") busy = false return
        end
    end
    if not fn then
        c:stop("A hub recebida continua com erro de compilacao apos 3 tentativas. Detalhes: VykronHub/loader-error.json.")
        busy = false return
    end
    -- A stale error file from an earlier failed attempt would look like a current failure: remove it,
    -- or keep a clearly labelled note when the hub only compiled through a fallback.
    pcall(function()
        if compileTries > 1 or compileForm ~= "loadstring+name" then
            writefile("VykronHub/loader-error.json", Http:JSONEncode({stage = "compile-recovered", form = compileForm,
                attempt = compileTries, executor = executorName(), utc = os.date("!%Y-%m-%dT%H:%M:%SZ"),
                bytes = #source, message = table.concat(compileNotes, " | "):sub(1, 600),
                earlier = compileProblem and compileProblem:sub(1, 600) or nil}))
        elseif type(isfile) == "function" and type(delfile) == "function" and isfile("VykronHub/loader-error.json") then
            delfile("VykronHub/loader-error.json")
        end
    end)
    -- Only needed by the hub's existing capability check. Never store the downloaded runtime locally.
    writefile("VykronHub/Hub.luau", '-- Runtime servido exclusivamente pelo loader.\nerror("Use VykronHub_Loader.luau")')
    c.launchThread = task.spawn(function()
        -- VYKRON-RUNTIME-DIAGNOSTIC-1: do not discard the startup error.
        local ok, runtimeProblem = xpcall(fn, function(value)
            local message = tostring(value)
            if debug and type(debug.traceback) == "function" then
                local traced, result = pcall(debug.traceback, message, 2)
                if traced and type(result) == "string" then return result end
            end
            return message
        end)
        local diagnostic
        if not ok then
            diagnostic = tostring(runtimeProblem)
            for _, secret in pairs({key, device, c.token, c.device}) do
                if type(secret) == "string" and #secret > 0 then
                    local pattern = secret:gsub("(%W)", "%%%1")
                    diagnostic = diagnostic:gsub(pattern, function() return "[REDACTED]" end)
                end
            end
            diagnostic = diagnostic:gsub("%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x", "[KEY REDACTED]"):sub(1, 4000)
            warn("[Vykron] Runtime initialization failed: " .. diagnostic)
            pcall(function()
                writefile("VykronHub/loader-error.json", Http:JSONEncode({
                    stage = "runtime", version = "VYKRON-RUNTIME-DIAGNOSTIC-1",
                    placeId = game.PlaceId, gameId = game.GameId,
                    releaseId = c.moduleRelease, bytes = #source,
                    utc = os.date("!%Y-%m-%dT%H:%M:%SZ"), message = diagnostic
                }))
            end)
        end
        if not c.active then return end
        if c:isValid() then bindOriginal() end
        if not ok then
            local firstLine = diagnostic:match("^[^\r\n]+") or "Unknown runtime error"
            c:stop("Erro ao iniciar: " .. firstLine:sub(1, 180) .. " | Detalhes: VykronHub/loader-error.json")
        elseif c.ready and c.presentationComplete252 and c:isValid() then gui.Enabled = false end
        if c.ready or not c.active then busy = false end
    end)
    task.delay(120, function()
        if c.active and not c.ready then c:stop("A inicializacao demorou demais. Tente novamente com o jogo carregado.") end
    end)
end
local function submit(automatic)
    local key = input.Text:gsub("%s", ""):upper()
    if not key:match("^%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x$") then
        show("Cole a key completa no formato XXXX-XXXX-XXXX-XXXX.") return
    end
    local ok,detail=pcall(launch,key,automatic==true)
    if not ok then
        local text=tostring(detail):gsub("%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x","[REDACTED]")
        for _,secret in pairs({key,env.__VykronHubLicense and env.__VykronHubLicense.token,env.__VykronHubLicense and env.__VykronHubLicense.device})do
            if type(secret)=="string"and #secret>0 then text=text:gsub(secret:gsub("(%W)","%%%1"),"[REDACTED]")end
        end
        local first=text:match("^[^\r\n]+")or "Unknown error"
        local message="Falha ao carregar: "..first:sub(1,160)
        pcall(function()writefile("VykronHub/loader-error.json",Http:JSONEncode({version="LOADER-ACTIVE255",stage=(env.__VykronHubLoaderStatus or {}).stage or "startup",message=first:sub(1,500)}))end)
        busy = false
        local c = env.__VykronHubLicense
        if c then c:stop(message)else show(message)end
    end
end
button.Activated:Connect(function() submit(false) end)
input.FocusLost:Connect(function(enter) if enter then submit() end end)
gui.Destroying:Connect(function()
    local c = env.__VykronHubLicense
    if c then c:stop(nil, true) end
end)

local cachedKey=Policy.savedKey(savedLicense144,game.GameId)
gui.Enabled=not quietStartup273
if cachedKey then
    input.Text = cachedKey
    status.Text = "Key salva encontrada. Validando automaticamente..."
    task.defer(function() submit(true) end)
elseif resume == true then
    status.Text = "Nao foi possivel ler uma key salva. Cole a key para continuar."
end
]=====]
local gameCacheId=tostring(game.GameId)
if type(makefolder)=="function"then pcall(makefolder,"VykronHub/Profiles")end
local loaderCache="VykronHub/Profiles/Loader_"..gameCacheId..".luau"
local autoCache="VykronHub/Profiles/AutoExecute_"..gameCacheId..".luau"
writefile(loaderCache,source)
writefile(autoCache,[====[
-- VYKRON-AUTOEXEC-255
local userId,resume,originGameId=...
if not game:IsLoaded()then game.Loaded:Wait()end
local player=game:GetService("Players").LocalPlayer
while not player do task.wait()player=game:GetService("Players").LocalPlayer end
if player.UserId~=userId then return nil end
originGameId=tostring(originGameId or game.GameId)
local env=getgenv()
local helperPath="VykronHub/Profiles/AutoExecute_"..originGameId..".luau"
local loaderPath="VykronHub/Profiles/Loader_"..originGameId..".luau"
local function enabled()
    local path=originGameId=="7074860883"and("VykronHub/"..userId..".json")or("VykronHub/Profiles/"..originGameId.."_"..userId..".json")
    local ok,data=pcall(function()return game:GetService("HttpService"):JSONDecode(readfile(path))end)
    if not ok or type(data)~="table"or data.userId~=userId then return false end
    local h=data.houses
    local journey=type(data.guild)=="table"and data.guild.journey or nil
    local guildReturn=originGameId=="7074860883"and type(journey)=="table"and journey.phase=="return"and type(journey.nextWorld)=="number"and journey.nextWorld>=1 and journey.nextWorld<=3
    local route=data.raidTravel
    local raidReturn=originGameId=="7074860883"and type(route)=="table"and type(route.originWorld)=="number"
        and route.originWorld>=1 and route.originWorld<=3 and(route.phase=="going"or route.phase=="returning")
        and type(route.expiresAt)=="number"and route.expiresAt>workspace:GetServerTimeNow()
    return data.autoExecute==true or raidReturn or guildReturn or(originGameId=="7074860883"and type(h)=="table"and h.enabled==true and type(h.route)=="table"and type(h.route.nextWorld)=="number"and h.route.nextWorld>=1 and h.route.nextWorld<=3)
end
if not enabled()then return nil end
env.__VykronAutoSessions=env.__VykronAutoSessions or {}
local key=originGameId..":"..userId
local old=env.__VykronAutoSessions[key]
local session
if old and old.version=="multi-255"and old.player==player and old.jobId==game.JobId and old.connection and old.connection.Connected then
    session=old
else
    if old and old.connection then old.connection:Disconnect()end
    local legacy=env.__AriseAutoSession
    if legacy and legacy.connection then legacy.connection:Disconnect()end
    session={version="multi-255",originGameId=originGameId,player=player,jobId=game.JobId,queued=false,helperPath=helperPath,loaderPath=loaderPath}
    env.__VykronAutoSessions[key]=session
    function session.arm()
        if session.queued then return true end
        if not enabled()then return false end
        local auth=env.__VykronHubLicense
        if auth and not auth:isValid()then return false end
        local queue=queue_on_teleport or queueonteleport or(syn and syn.queue_on_teleport)
        if type(queue)~="function"then session.problem="Executor has no teleport queue"return false end
        local code=string.format('assert(loadstring(readfile(%q)))(%s,true,%q)',helperPath,tostring(userId),originGameId)
        local ok,problem=pcall(queue,code)
        session.queued=ok session.problem=not ok and tostring(problem)or nil
        return ok
    end
    session.connection=player.OnTeleport:Connect(function(status)
        if status==Enum.TeleportState.Failed then session.queued=false session.arm()end
        if status==Enum.TeleportState.Started then
            if session.beforeTeleport then session.beforeTeleport()end
            session.arm()
        end
    end)
end
env.__AriseAutoSession=session
-- Resume identity survives controller replacement and duplicate queued callbacks.
local previousResume=env.__VykronHubResumeContext
if resume and previousResume and previousResume.player==player and previousResume.game==game and previousResume.jobId==game.JobId and previousResume.originGameId==originGameId and previousResume.claimed then session.resumed=true end
if resume and not session.resumed then
    local context={player=player,game=game,jobId=game.JobId,originGameId=originGameId,claimed=true}
    env.__VykronHubResumeContext=context
    session.resumed=true session.queued=false
    env.__VykronHubResumeJob=game.JobId
    local ok,problem=pcall(function()
        local source=readfile(loaderPath)
        assert(type(source)=="string"and #source>0,"Game loader cache is unavailable")
        assert(loadstring(source))(true)
    end)
    if not ok then
        context.claimed=false session.resumed=false session.resumeProblem=tostring(problem)
        warn("[VykronHub] Auto Execute: "..session.resumeProblem)
    end
end
session.arm()
return session
]====])

assert(readfile(loaderCache)==source,"Falha ao salvar loader")
assert(readfile(autoCache):find("VYKRON-AUTOEXEC-255",1,true),"Falha ao salvar Auto Execute")
local retireLegacy255=(function()
-- Retire only the two owned Arise legacy entry files; keep their contents locally.
return function(D)
    if tostring(D.gameId)~='7074860883'then return{skipped=true}end
    local core='VykronHub/Profiles/Loader_7074860883.luau'
    local helper='VykronHub/Profiles/AutoExecute_7074860883.luau'
    local function revision(text,pattern)
        return type(text)=='string'and tonumber(text:match(pattern))or 0
    end
    assert(revision(D.read(core),'LOADER%-ACTIVE(%d+)')>=255,'Reexecute o loader oficial atualizado.')
    assert(revision(D.read(helper),'VYKRON%-AUTOEXEC%-(%d+)')>=255,'Auto Execute atual nao foi salvo.')
    local aliases={
        {name='Loader',path='VykronHub/Loader.luau',source=[==[
-- VYKRON-LEGACY-REDIRECT255: compatibility path; never run an archived loader.
local source=readfile('VykronHub/Profiles/Loader_7074860883.luau')
local revision=type(source)=='string'and tonumber(source:match('LOADER%-ACTIVE(%d+)'))
assert(revision and revision>=255,'Reexecute o loader oficial atualizado.')
return assert(loadstring(source))(...)
]==]},
        {name='AutoExecute',path='VykronHub/AutoExecute.luau',source=[==[
-- VYKRON-LEGACY-REDIRECT255: already queued legacy callbacks reach the current helper.
local source=readfile('VykronHub/Profiles/AutoExecute_7074860883.luau')
local revision=type(source)=='string'and tonumber(source:match('VYKRON%-AUTOEXEC%-(%d+)'))
assert(revision and revision>=255,'Reexecute o loader oficial atualizado.')
return assert(loadstring(source))(...)
]==]},
    }
    if type(D.mkdir)=='function'then pcall(D.mkdir,'VykronHub/Archive')end
    local archived,redirected=0,0
    for _,entry in ipairs(aliases)do
        local found,old=pcall(D.read,entry.path)
        if found and old~=entry.source then
            local preserved=false
            for index=1,100 do
                local backup='VykronHub/Archive/'..entry.name..'-before255-'..index..'.luau'
                local exists,previous=pcall(D.read,backup)
                if exists and previous==old then preserved=true;break end
                if not exists then
                    D.write(backup,old);assert(D.read(backup)==old,'Falha ao arquivar loader anterior.')
                    archived+=1;preserved=true;break
                end
            end
            assert(preserved,'Arquivo de loaders anteriores cheio; atualizacao interrompida.')
        end
        if not found or old~=entry.source then
            D.write(entry.path,entry.source)
            assert(D.read(entry.path)==entry.source,'Falha ao atualizar continuidade; reexecute o loader oficial.')
            redirected+=1
        end
    end
    return{revision=255,archived=archived,redirected=redirected}
end

end)()
getgenv().__VykronContinuityMigration255=retireLegacy255({gameId=gameCacheId,read=readfile,write=writefile,mkdir=makefolder})
assert(loadstring(source))(false)
