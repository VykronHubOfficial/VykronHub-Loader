-- Luau · Diagnostico-Delta-Rede.lua · Roblox Android · Delta
-- Consulta pública de identificação do jogo; não lê keys nem perfis.
local Http=game:GetService("HttpService")
local report={version="DELTA-NETWORK-DIAGNOSTIC-1",results={}}
local path="VykronHub/delta-network-diagnostic.json"
local providers={}
local function add(name,fn)
    if type(fn)~="function"then return end
    for _,p in ipairs(providers)do if p.fn==fn then return end end
    providers[#providers+1]={name=name,fn=fn}
end
add("request",request);add("http_request",http_request)
add("syn.request",type(syn)=="table" and syn.request)
add("http.request",type(http)=="table" and http.request)
local function save()
    if type(writefile)~="function"then return false end
    if type(makefolder)=="function"then pcall(makefolder,"VykronHub")end
    return pcall(writefile,path,Http:JSONEncode(report))
end
local function clean(errorText)
    return tostring(errorText):gsub("https?://%S+","[endpoint]"):sub(1,240)
end
save()
if #providers==0 then
    report.problem="No supported HTTP function";save()
    warn("[Delta diagnostic] No supported HTTP function; "..path)
    return
end
local running=0
for _,provider in ipairs(providers)do
    local row={transport=provider.name,state="pending"}
    report.results[#report.results+1]=row;save()
    local started=os.clock();running+=1
    task.delay(20,function()
        if row.state~="pending"then return end
        row.state="timeout";row.elapsedMs=math.floor((os.clock()-started)*1000)
        save();warn("[Delta diagnostic] "..provider.name..": timeout (20s)")
    end)
    task.spawn(function()
        local ok,response=pcall(provider.fn,{
            Url="https://api.vykronhub.com/v1/jogo",Method="POST",
            Headers={["Content-Type"]="application/json",Accept="application/json"},
            Body=Http:JSONEncode({gameId=tostring(game.GameId)}),Timeout=15,
        })
        running-=1
        if row.state~="pending"then
            row.returnedLate=true;save();return
        end
        row.elapsedMs=math.floor((os.clock()-started)*1000)
        if not ok then row.state="transport-error";row.error=clean(response)
        elseif type(response)~="table"then row.state="invalid-response"
        else
            row.state="response";row.status=tonumber(response.StatusCode or response.Status)or 0
            row.bodyBytes=type(response.Body)=="string" and #response.Body or 0
            -- Não salva corpo, headers, credenciais ou informações pessoais.
        end
        save();warn("[Delta diagnostic] "..provider.name..": "..row.state.." / HTTP "..tostring(row.status or 0))
    end)
end
task.delay(22,function()
    report.completed=true
    local saved=save()
    warn("[Delta diagnostic] "..(saved and ("Report: "..path)or "Could not save report"))
    print(Http:JSONEncode(report))
end)
warn("[Delta diagnostic] Wait 22 seconds. Report: "..path)
