-- RUNTIME DOWNLOAD POLICY 141 / CACHE142
local cacheRoot142="VykronHub/RuntimeCache142/"
local function validManifest142(m)
    return type(m)=="table"and m.ok==true and m.version==1 and m.encoding=="base64"
        and type(m.sha256)=="string"and #m.sha256==64 and m.sha256:match("^[a-f0-9]+$")
        and type(m.bytes)=="number"and m.bytes%1==0 and m.bytes>0 and m.bytes<=16000000
        and m.chunkBytes==131072 and m.chunks==math.ceil(m.bytes/131072)
end
local function cachePath142(hash)return cacheRoot142..tostring(game.GameId).."-"..hash..".lua"end
local function runtimeDownload(body,canContinue)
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
-- END RUNTIME DOWNLOAD POLICY 141