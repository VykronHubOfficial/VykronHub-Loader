-- CACHE147 local preview benchmark. Does not execute a Hub runtime or change saved preferences.
task.spawn(function()
local function run()
local env=getgenv();local Http=game:GetService("HttpService")
local license=assert(env.__VykronHubLicense,"Abra a hub licenciada antes do teste.")
assert(license:isValid(),"A licenca precisa estar valida para testar.")
local forceCold=env.__VykronCache147ForceCold==true;env.__VykronCache147ForceCold=nil
local root="VykronHub/Cache147-test/"
if type(makefolder)=="function"then pcall(makefolder,"VykronHub");pcall(makefolder,root:sub(1,-2))end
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

local create=(function()
-- TEST ONLY: canonical payload cache; every open requires a fresh authorized manifest.
return function(D)
    local function hash(v)return type(v)=="string"and #v==64 and v:match("^[a-f0-9]+$")end
    local function valid(m)
        return type(m)=="table"and m.ok==true and m.version==2 and m.encoding=="base64"
            and hash(m.sha256)and type(m.bytes)=="number"and m.bytes%1==0 and m.bytes>0 and m.bytes<=16000000
            and m.chunkBytes==131072 and m.chunks==math.ceil(m.bytes/131072)
            and type(m.deliveryId)=="string"and #m.deliveryId==52
            and m.deliveryId:match("^vd_[a-f0-9]+%.[a-f0-9]+$")and m.deliveryId:sub(36,36)=="."
    end
    local function allowed()assert(D.allowed(),"LICENSE_NOT_VALID")end
    local function path(sha)return D.directory..tostring(D.gameId).."-"..sha..".lua"end
    local function post(route,extra)
        allowed();local body=D.session();for k,v in pairs(extra or{})do body[k]=v end
        local status,result=D.post(route,body);assert(status==200,type(result)=="table"and result.erro or"TRANSFER_FAILED")
        allowed();return result
    end
    local function verify(source,m)
        if type(source)~="string"or #source~=m.bytes or not source:find("-- STUDYHUB-LICENSED-1",1,true)then return false end
        return D.sha256(source,m.sha256,D.allowed)==m.sha256 and D.allowed()
    end
    return {open=function()
        local started=D.clock();local m=post("manifest");assert(valid(m),"INVALID_CACHE_MANIFEST")
        local source,hit;local ok,index=pcall(D.readIndex)
        if ok and type(index)=="table"and index.sha256==m.sha256 and index.bytes==m.bytes then
            local read,text=pcall(D.read,path(m.sha256));if read and verify(text,m)then source=text;hit=true end
        end
        if not source then
            source=post("source",{deliveryId=m.deliveryId,sha256=m.sha256});assert(verify(source,m),"SCRIPT_INTEGRITY")
            allowed();pcall(function()D.write(path(m.sha256),source);assert(D.read(path(m.sha256))==source,"CACHE_WRITE_FAILED");D.writeIndex({sha256=m.sha256,bytes=m.bytes})end)
        end
        allowed()
        local prefix="-- VYKRON-DELIVERY-1 "..m.deliveryId.."\ndo local e=(getgenv and getgenv()) or _G; e.__VykronDelivery="..D.quote(m.deliveryId).." end\n"
        return {source=prefix..source,cacheHit=hit==true,downloadedBytes=hit and 0 or m.bytes,
            elapsedMs=math.floor((D.clock()-started)*1000),deliveryId=m.deliveryId}
    end}
end

end)()
local function post(route,body)
 local methods={};local function add(fn)if type(fn)=="function"then methods[#methods+1]=fn end end
 add(request);add(http_request);add(syn and syn.request)
 for _,fn in ipairs(methods)do
  local ok,r=pcall(fn,{Url="http://127.0.0.1:43147/"..route,Method="POST",Headers={["Content-Type"]="application/json"},Body=Http:JSONEncode(body),Timeout=20})
  if ok and type(r)=="table"and tonumber(r.StatusCode)and r.StatusCode>0 then
   if route=="source"and r.StatusCode==200 then return 200,r.Body end
   local good,j=pcall(function()return Http:JSONDecode(r.Body or "")end)
   return r.StatusCode,good and j or{erro="INVALID_PREVIEW_RESPONSE"}
  end
 end
 return 0,{erro="LOCAL_PREVIEW_UNAVAILABLE"}
end
local client=create({directory=root,gameId=game.GameId,clock=os.clock,
 allowed=function()return license:isValid()end,
 session=function()return{sessao=license.token,dispositivo=license.device}end,
 post=post,quote=function(s)return Http:JSONEncode(s)end,
 sha256=function(text,expected,allowed)return transferVerifySHA256(text,expected,allowed)end,
 readIndex=function()if forceCold then forceCold=false;return nil end;return Http:JSONDecode(readfile(root..tostring(game.GameId)..".json"))end,
 writeIndex=function(t)writefile(root..tostring(game.GameId)..".json",Http:JSONEncode(t))end,
 read=readfile,write=writefile})
local first=client.open();first.source=nil
local second=client.open();second.source=nil
local result={version="CACHE147-PREVIEW",gameId=tostring(game.GameId),first={cacheHit=first.cacheHit,downloadedBytes=first.downloadedBytes,elapsedMs=first.elapsedMs},second={cacheHit=second.cacheHit,downloadedBytes=second.downloadedBytes,elapsedMs=second.elapsedMs},freshTrace=first.deliveryId~=second.deliveryId,hubExecuted=false}
env.__VykronCache147Benchmark=result
writefile(root.."benchmark.json",Http:JSONEncode(result))
print("CACHE147_BENCHMARK",Http:JSONEncode(result))
end
local ok=pcall(run);if not ok then print("CACHE147_BENCHMARK_FAILED: confira a licenca e o preview local.")end
end)
