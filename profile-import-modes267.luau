-- Copy this account's preferences once; production files are read-only.
return function(D)
    local id=string.format('%.0f',D.userId)
    local root='VykronHub/';local target=root..'Modes267-test/'
    local marker=target..'ActiveImport-'..id..'.json'
    local function read(p)local ok,v=pcall(D.read,p);return ok and type(v)=='string'and v or nil end
    local function decode(raw)local ok,v=pcall(D.decode,raw);return ok and type(v)=='table'and v or nil end
    local done=decode(read(marker));if done and done.version==1 and done.userId==D.userId then return 'already imported' end
    local main=decode(read(root..id..'.json'))
    if not main or main.userId~=D.userId then return 'active profile unavailable' end
    main.castleAFKOriginal=nil;main.keyAFKOriginal=nil;main.raidTravel=nil
    if type(main.autoQuest)=='table'then main.autoQuest.nativeAFK=nil;main.autoQuest.journey=nil end
    if type(main.guild)=='table'then main.guild.journey=nil end
    if type(main.houses)=='table'then main.houses.route=nil end
    if type(main.dungeon)=='table'and type(main.dungeon.rift)=='table'then main.dungeon.rift.nativeManaged=nil end
    local plan={{name=id..'.json',value=main}}
    for _,name in ipairs({'Theme','ForgeAppearance','Navigation','UPBar','Priorities','RunePresets','ModeAutomation','TargetPriority','FloorRules','BossRush','WinterModes','NewModes','FastClick','Upgrades','Collection','SpectralForge','SpectralForgeState','SmartGrind','SmartAchievements','CastleReplay'})do
        local file=name..'-'..id..'.json';local value=decode(read(root..file))
        if value and value.userId==D.userId then
            if name=='CastleReplay'then value.manual=nil end
            if name=='SmartGrind'then value.manual=nil end
            if name=='SmartAchievements'then value.current=nil;value.run=nil;value.claim=nil;value.deferred={} end
            plan[#plan+1]={name=file,value=value}
        end
    end
    local backup=target..'ProfileBackup-active-import-'..id..'/'
    D.mkdir(backup)
    for _,item in ipairs(plan)do
        item.previous=read(target..item.name);item.raw=D.encode(item.value)
        if item.previous then
            if not read(backup..item.name)then D.write(backup..item.name,item.previous)end
            assert(read(backup..item.name)==item.previous,'Test profile backup differs; import stopped')
        end
    end
    local applied={}
    local ok,problem=pcall(function()
        for _,item in ipairs(plan)do
            applied[#applied+1]=item;D.write(target..item.name,item.raw)
            assert(read(target..item.name)==item.raw,'Could not verify test preference import')
        end
        local raw=D.encode({version=1,userId=D.userId,files=#plan})
        D.write(marker,raw);assert(read(marker)==raw,'Could not verify import marker')
    end)
    if not ok then
        for i=#applied,1,-1 do local item=applied[i]
            if item.previous then pcall(D.write,target..item.name,item.previous)else pcall(D.remove,target..item.name)end
        end
        pcall(D.remove,marker);error(problem)
    end
    return 'imported '..#plan..' preference files'
end
