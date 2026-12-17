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
    local function progress(stage,data)if type(D.onProgress)=="function"then pcall(D.onProgress,stage,data or{})end end
    local function path(sha)return D.directory..tostring(D.gameId).."-"..sha..".lua"end
    local function post(route,extra)
        allowed();local body=D.session();for k,v in pairs(extra or{})do body[k]=v end
        local status,result=D.post(route,body);assert(status==200,type(result)=="table"and result.erro or"TRANSFER_FAILED")
        allowed();return result
    end
    local function verify(source,m)
        if type(source)~="string"or #source~=m.bytes or not source:find("-- STUDYHUB-LICENSED-1",1,true)then return false end
        progress('integrity',{total=m.bytes})
        return D.sha256(source,m.sha256,D.allowed,function(bytes,total)
            progress('integrity',{bytes=bytes,total=total});return D.allowed()
        end)==m.sha256 and D.allowed()
    end
    return {open=function()
        local started=D.clock();local m=post("manifest");assert(valid(m),"INVALID_CACHE_MANIFEST")
        progress('manifest',{total=m.bytes})
        local source,hit;local ok,index=pcall(D.readIndex)
        if ok and type(index)=="table"and index.sha256==m.sha256 and index.bytes==m.bytes then
            local read,text=pcall(D.read,path(m.sha256));if read then progress('cache',{total=m.bytes});if verify(text,m)then source=text;hit=true end end
        end
        if not source then
            local downloadAt=D.clock();progress('download',{bytes=0,total=m.bytes})
            source=post("source",{deliveryId=m.deliveryId,sha256=m.sha256})
            progress('download',{bytes=type(source)=='string'and #source or 0,total=m.bytes,elapsed=D.clock()-downloadAt})
            assert(verify(source,m),"SCRIPT_INTEGRITY")
            allowed();pcall(function()D.write(path(m.sha256),source);assert(D.read(path(m.sha256))==source,"CACHE_WRITE_FAILED");D.writeIndex({sha256=m.sha256,bytes=m.bytes})end)
        end
        allowed()
        progress('complete',{total=m.bytes,cacheHit=hit==true})
        local prefix="-- VYKRON-DELIVERY-1 "..m.deliveryId.."\ndo local e=(getgenv and getgenv()) or _G; e.__VykronDelivery="..D.quote(m.deliveryId).." end\n"
        return {source=prefix..source,cacheHit=hit==true,downloadedBytes=hit and 0 or m.bytes,
            elapsedMs=math.floor((D.clock()-started)*1000),deliveryId=m.deliveryId}
    end}
end
