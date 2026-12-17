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
