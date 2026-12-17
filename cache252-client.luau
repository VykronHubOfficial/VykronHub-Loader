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
