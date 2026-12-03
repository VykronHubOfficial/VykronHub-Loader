-- LICENSED CHUNKS 139: reconstruct exact bytes before existing license-marker/compile checks.
local function transferSHA256(data,allowed)
    local band,bxor,bnot,rshift,rr=bit32.band,bit32.bxor,bit32.bnot,bit32.rshift,bit32.rrotate
    local K={0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2}
    local H={0x6a09e667,0xbb67ae85,0x3c6ef372,0xa54ff53a,0x510e527f,0x9b05688c,0x1f83d9ab,0x5be0cd19}
    local function bytes(n)return string.char(rshift(n,24),band(rshift(n,16),255),band(rshift(n,8),255),band(n,255))end
    local length=#data
    data=data.."\128"..string.rep("\0",(55-length)%64)..bytes(math.floor(length/536870912))..bytes((length*8)%4294967296)
    local W={}
    for offset=1,#data,64 do
        if allowed and (offset-1)%16384==0 then if not allowed()then return nil end;task.wait()end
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
    local hex={};for i=1,8 do hex[i]=string.format("%08x",H[i])end;return table.concat(hex)
end
local function transferBase64(data)
    if type(data)~="string"or #data%4~=0 or #data>174764 then return nil end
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
    local function allowed()return loaderPresent()and(not canContinue or canContinue())end
    local function fail(code)return 409,{erro=code},nil,started end
    gui.Enabled=true
    local stage=env.__VykronHubLoaderStatus or {};stage.part=nil;stage.parts=nil;env.__VykronHubLoaderStatus=stage
    local code,manifest=identifyPost("/v1/script-manifest",body,allowed)
    if code~=200 then return code,manifest,nil,started end
    if type(manifest)~="table"or manifest.ok~=true or manifest.version~=1 or manifest.encoding~="base64"
        or type(manifest.sha256)~="string"or #manifest.sha256~=64 or not manifest.sha256:match("^[a-f0-9]+$")
        or type(manifest.bytes)~="number"or manifest.bytes%1~=0 or manifest.bytes<1 or manifest.bytes>16000000
        or manifest.chunkBytes~=131072 or manifest.chunks~=math.ceil(manifest.bytes/131072)then return fail("SCRIPT_TRANSFER_INVALID")end
    local parts={}
    for index=0,manifest.chunks-1 do
        if not allowed()then return fail("REDE_CANCELADA")end
        stage=env.__VykronHubLoaderStatus or {};stage.part=index+1;stage.parts=manifest.chunks;env.__VykronHubLoaderStatus=stage
        status.Text="Baixando a hub · parte "..(index+1).."/"..manifest.chunks
        local reply
        code,reply=identifyPost("/v1/script-chunk",{sessao=body.sessao,dispositivo=body.dispositivo,sha256=manifest.sha256,index=index},allowed)
        if code~=200 then
            if code==409 and type(reply)=="table"and reply.erro=="SCRIPT_CHANGED"and not restarted and allowed()then return downloadParts(body,canContinue,true)end
            return code,reply,nil,started
        end
        local size=math.min(131072,manifest.bytes-index*131072)
        if type(reply)~="table"or reply.ok~=true or reply.sha256~=manifest.sha256 or reply.index~=index or reply.offset~=index*131072
            or reply.bytes~=size or reply.totalBytes~=manifest.bytes then return fail("SCRIPT_TRANSFER_INVALID")end
        local decoded=transferBase64(reply.data)
        if not decoded or #decoded~=size then return fail("SCRIPT_TRANSFER_INVALID")end
        parts[index+1]=decoded
    end
    if not allowed()then return fail("REDE_CANCELADA")end
    local source=table.concat(parts);parts=nil
    status.Text="Conferindo integridade da hub..."
    if #source~=manifest.bytes or transferSHA256(source,allowed)~=manifest.sha256 then return fail(allowed()and "SCRIPT_INTEGRITY"or "REDE_CANCELADA")end
    return 200,nil,source,started
end
-- END LICENSED CHUNKS 139

assert(transferSHA256("abc")=="ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
assert(transferBase64("AAHDqQ==")==string.char(0,1,195,169))
print("PASS chunk crypto vectors")
