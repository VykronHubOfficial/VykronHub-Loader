-- LOADER-EN-PT-TEST1. Never localize TextBox.Text: it may contain a license key.
local function installLoaderLocale(root, preferences, persist)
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
    local fragments={
        {" · transporte "," · transport "},{"O executor nao conseguiu executar a conexao HTTP.","The executor could not perform the HTTP connection."},{"Falha ao carregar: ","Loading failed: "},{"Identificando o jogo","Identifying the game"},{"Validando a key","Validating your key"},
        {"Carregando a hub","Loading the hub"},{"Conectando","Connecting"},{" · tentativa "," · attempt "},
        {"Conexao temporariamente indisponivel. Nova tentativa em ","Connection temporarily unavailable. Retrying in "},
        {"Falha ao compilar a hub. Baixando novamente · tentativa ","Hub compilation failed. Downloading again · attempt "},
        {"Erro ao iniciar: ","Startup error: "},{" | Detalhes: "," | Details: "},
    }
    local function translate(value)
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
-- END LOADER LOCALE


local helper=[=============[-- LOADER-MOBILE-135: bounded read-only failover; task wait duration survives a frozen executor clock.
local function identifyPost(route,body,canContinue)
    local started=os.clock()
    local function allowed()return loaderPresent() and (not canContinue or canContinue())end
    local lastError="REDE_TIMEOUT";local elapsedTotal=0
    for _,entry in ipairs(transports)do
        if not allowed()then return 0,{erro="REDE_CANCELADA"},nil,started end
        local remaining=40-elapsedTotal
        if remaining<=0 then break end
        local budget=math.min(12,remaining)
        local began=os.clock();local elapsed=0;local done,abandoned,ok,response=false,false,false,nil
        local stage=env.__VykronHubLoaderStatus or {};stage.transport=entry.name;stage.elapsed=0;env.__VykronHubLoaderStatus=stage
        networkNote(route,"pending",entry.name,began,0)
        local worker=task.spawn(function()
            local success,value=pcall(entry.fn,{
                Url=BASE..route,Method="POST",Timeout=budget,
                Headers={["Content-Type"]="application/json",Accept="application/json, text/plain"},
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
                status.Text="Identificando o jogo · transporte "..entry.name.." · "..seconds.." s"
            end
            local dt=task.wait(0.1);elapsed+=type(dt)=="number"and dt==dt and math.max(0.1,dt)or 0.1
        end
        elapsedTotal+=elapsed
        if not done then
            abandoned=true;pcall(task.cancel,worker)
            local canceled=not allowed()
            networkNote(route,canceled and "canceled" or "timeout",entry.name,began,0)
            if canceled then return 0,{erro="REDE_CANCELADA"},nil,started end
            lastError="REDE_TIMEOUT"
        elseif not ok or type(response)~="table"then
            networkNote(route,"transport-failed",entry.name,began,0)
            lastError="REDE_TRANSPORTE"
        else
            local code=tonumber(response.StatusCode or response.Status)or 0
            local raw=response.Body;local decoded
            if type(raw)=="string"then
                local parsed,value=pcall(function()return Http:JSONDecode(raw)end)
                if parsed and type(value)=="table"then decoded=value end
            end
            if code==200 and type(decoded)~="table"then
                networkNote(route,"invalid-response",entry.name,began,code)
                return 0,{erro="RESPOSTA_INVALIDA"},nil,started
            end
            networkNote(route,"response",entry.name,began,code)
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

]=============]
local oldPost=[=============[local function post(route, body, canContinue)
    if route=="/v1/jogo"then return identifyPost(route,body,canContinue)end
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
                Timeout=40,Headers={["Content-Type"]="application/json",Accept="application/json, text/plain"},Body=Http:JSONEncode(body)})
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
]=============]

local checks=0;local function check(value,why) assert(value,why);checks+=1 end
local deferred=false;local pending={}
local function flush()
 for n=1,20 do if #pending==0 then return end;local list=pending;pending={};for _,fn in ipairs(list)do fn()end end
 error("deferred signal recursion")
end
local function node(kind,text)
 local p={Text=text,PlaceholderText="Cole sua key"};local changed={}
 local n={}
 function n:IsA(k) return k==kind end
 function n:GetAttribute()return nil end
 function n:GetPropertyChangedSignal(k) return {Connect=function(_,fn)changed[k]=fn end} end
 return setmetatable(n,{__index=p,__newindex=function(_,k,v) p[k]=v;if changed[k] then if deferred then pending[#pending+1]=changed[k]else changed[k]()end end end})
end
local title=node("TextLabel","Bem-vindo à Vykron Hub");local status=node("TextLabel","O servidor demorou para responder. Tente validar novamente.")
local input=node("TextBox","1234-FAKE-TEST-ONLY");local children={title,status,input}
local root={GetDescendants=function()return children end,DescendantAdded={Connect=function()end}}
local preferences={hideKey=true};local saved
local locale=installLoaderLocale(root,preferences,function(value)saved=table.clone(value)end)
check(locale.get()=="EN" and title.Text=="Welcome to Vykron Hub","fresh loader defaults to English")
check(status.Text=="The connection timed out. Please try validating again.","timeout does not assert a server cause")
check(input.Text=="1234-FAKE-TEST-ONLY" and input.PlaceholderText=="Paste your key","key value untouched; only placeholder translated")
locale.set("PT");check(title.Text=="Bem-vindo à Vykron Hub" and input.PlaceholderText=="Cole sua key","Portuguese choice restores original strings")
check(saved.language=="PT" and saved.hideKey,"language saves without losing key masking")
locale.set("EN");status.Text="Validando a key · tentativa 2/3...";check(status.Text=="Validating your key · attempt 2/3...","dynamic status translated")
locale.set("PT");check(status.Text=="Validando a key · tentativa 2/3...","dynamic status reversible")
deferred=true;locale.set("EN");flush();locale.set("PT");flush()
check(title.Text=="Bem-vindo à Vykron Hub","deferred property events preserve Portuguese originals")
locale.set("EN");status.Text="Licenca validada. Carregando a hub...";flush()
check(status.Text=="License validated. Loading the hub...","deferred dynamic statuses translate without recursion")
deferred=false
local other=installLoaderLocale(root,{language="PT"},nil);check(other.get()=="PT","saved Portuguese honored")
check(locale.translate("Erro ao iniciar: X | Detalhes: Y")=="Startup error: X | Details: Y","dynamic runtime diagnostics translated")

check(locale.translate("Identificando o jogo · transporte request · 4 s")=="Identifying the game · transport request · 4 s","transport progress localized")
local function setup(kinds,frozen)
 local clock=0;local present=true;local calls={};local workers={};local rows={};local cancellations=0
 local scope={BASE="https://example.invalid",env={},status={},transports={},loaderPresent=function()return present end,
 Http={JSONEncode=function(_,body)return "PAYLOAD"end,JSONDecode=function(_,raw)if raw=="OK"then return {ok=true}end;error("bad JSON")end},
 os={clock=function()return frozen and 0 or clock end},networkNote=function(route,result,name,started,code)rows[#rows+1]={route=route,result=result,transport=name,status=code}end}
 scope.task={spawn=function(fn)local co=coroutine.create(fn);workers[#workers+1]=co;assert(coroutine.resume(co));return co end,
 wait=function(dt)clock+=dt;return dt end,cancel=function()cancellations+=1 end}
 for i,kind in ipairs(kinds)do
  scope.transports[i]={name="client"..i,fn=function(args)
   calls[#calls+1]={name="client"..i,route=args.Url,timeout=args.Timeout}
   if kind=="throw"then error("unavailable")end
   if kind=="block"then coroutine.yield()end
   if kind=="badtype"then return 1 end
   return {StatusCode=kind=="deny"and 403 or kind=="rate"and 429 or 200,Body=kind=="html"and "HTML"or "OK",Headers={["Retry-After"]="60"}}
  end}
 end
 setmetatable(scope,{__index=getfenv()})
 local f=assert(loadstring(helper.."\n"..oldPost.."\nreturn post"));setfenv(f,scope)
 return f(),scope,function()return calls,clock,rows,cancellations,workers end,function()present=false end
end
local call,s,counts=setup({"block","ok"});local code,reply=call("/v1/jogo",{key="NOT_RECORDED"})
local calls,elapsed,rows,canceled,workers=counts()
check(code==200 and reply.ok and #calls==2,"stalled read-only identification falls back successfully")
check(elapsed>=12 and elapsed<13 and canceled==1,"each identification transport bounded to 12 seconds")
check(calls[1].timeout==12 and calls[2].timeout==12,"native timeout supplied as well")
check(rows[1].result=="pending" and rows[2].result=="timeout" and rows[#rows].result=="response","diagnostic records pending, timeout and success")
check(s.status.Text:find("client1",1,true) and s.env.__VykronHubLoaderStatus.transport=="client2","visible progress updates while waiting")
check(s.transports[1].name=="client2","working client preferred for later requests")
code=call("/v1/ativar",{});calls=counts();check(code==200 and calls[#calls].name=="client2","activation uses successful client")
local nr=#rows;assert(coroutine.resume(workers[1]));check(#rows==nr,"late abandoned response cannot replace outcome")
call,s,counts=setup({"deny","ok"});code=call("/v1/jogo",{});check(code==403 and #select(1,counts())==1,"HTTP denial never triggers alternate transport")
call,s,counts=setup({"rate","ok"});local retry;code,reply,_,_,retry=call("/v1/jogo",{});check(code==429 and retry==60 and #select(1,counts())==1,"rate limit preserved without failover")
call,s,counts=setup({"throw","ok"});code=call("/v1/jogo",{});check(code==200 and #select(1,counts())==2,"throwing transport falls back")
call,s,counts=setup({"badtype","ok"});code=call("/v1/jogo",{});check(code==200,"malformed native return falls back")
call,s,counts=setup({"html","ok"});code,reply=call("/v1/jogo",{});check(code==0 and reply.erro=="RESPOSTA_INVALIDA" and #select(1,counts())==1,"invalid server response reported distinctly")
call,s,counts=setup({"block","block","block","block"});code,reply=call("/v1/jogo",{});calls,elapsed=counts();check(code==0 and reply.erro=="REDE_TIMEOUT" and elapsed>=40 and elapsed<40.2,"overall identification budget bounded to 40 seconds")
local close;call,s,counts,close=setup({"block","ok"});code,reply=call("/v1/jogo",{},function()local _,t=counts();if t>.2 then close()end;return t<=.2 end)
check(code==0 and reply.erro=="REDE_CANCELADA" and #select(1,counts())==1,"cancel stops fallback immediately")
call,s,counts=setup({"block","ok"});code,reply=call("/v1/ativar",{});calls,elapsed=counts();check(code==0 and reply.erro=="REDE_TIMEOUT" and #calls==1 and elapsed>=40,"activation timeout never launches another concurrent activation")
call,s,counts=setup({"throw","throw"});code,reply=call("/v1/jogo",{});check(code==0 and reply.erro=="REDE_TRANSPORTE","executor failures distinct from network timeout")
call,s,counts=setup({});code,reply=call("/v1/jogo",{});check(code==0,"no transport exits without endless wait")
call,s,counts=setup({"block","ok"},true);code=call("/v1/jogo",{});check(code==200,"frozen executor clock still permits identification failover")
call,s,counts=setup({"block","block","block","block"},true);code,reply=call("/v1/jogo",{});check(code==0 and reply.erro=="REDE_TIMEOUT","frozen executor clock cannot hang identification")
call,s,counts=setup({"block","ok"},true);code,reply=call("/v1/ativar",{});check(code==0 and reply.erro=="REDE_TIMEOUT" and #select(1,counts())==1,"frozen clock activation remains bounded and isolated")
check(locale.translate("A conexao expirou. Tente validar novamente.\n[REDE_TIMEOUT] /v1/jogo")=="The connection timed out. Please try validating again.\n[REDE_TIMEOUT] /v1/jogo","diagnostic suffix preserves English error translation")
print("PASS "..checks.." loader locale, bounded identification and authentication isolation checks")
