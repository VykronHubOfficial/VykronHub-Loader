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
return newKeyStore144
