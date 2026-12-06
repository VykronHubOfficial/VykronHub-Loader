-- Local Craft TEST163; waits for the normal licensed loader after each teleport.
local E=getgenv()
local P=game:GetService("Players").LocalPlayer
local Http=game:GetService("HttpService")
local build="VYKRON-CASTLE-UTILITIES-2.0-TEST163-20261206"
local marker="VykronHub/Tests/QuestTest-TEST163-"..P.UserId..".json"
local valid,licensed=pcall(function() return E.__VykronHubLicense:isValid() end)
assert(valid and licensed,"Execute primeiro o loader normal com sua key valida.")
if type(E.VykronCraftTestStop)=="function" then E.VykronCraftTestStop() end
-- Retire prior test markers so an old queued continuation cannot replace this build.
for version=142,162 do
    local oldPath="VykronHub/Tests/QuestTest-TEST"..version.."-"..P.UserId..".json"
    local ok,previous=pcall(function()return Http:JSONDecode(readfile(oldPath))end)
    if ok and type(previous)=="table"and previous.userId==P.UserId and previous.armed==true then
        previous.armed=false;writefile(oldPath,Http:JSONEncode(previous))
    end
end
local h=E.__VykronHub
if not h or h.state.build~=build then
    assert(loadstring(readfile("VykronHub/Tests/Arise-2.0-test163.lua")))()
    h=assert(E.__VykronHub)
end
assert(h.state.build==build,"TEST163 nao carregada.")
-- Use the controller's supported registration API so renewal and revocation
-- stay attached to the test runtime, rather than its retired production handle.
local auth=E.__VykronHubLicense
assert(auth and auth:isValid(),"Autorizacao expirada durante a inicializacao do teste.")
if type(auth.attach)=="function" then
    auth:attach(function()if E.__VykronHub==h then h.destroy()end end)
end
local stopped=false
local expires=os.time()+7200
local lastSnapshot
local function checkpoint()
    if stopped or h.state.stopped then return end
    h.state.craftPersistenceStep()
    local encoded=Http:JSONEncode({userId=P.UserId,armed=true,expires=expires,
        utilitiesSettings=h.dungeon and h.dungeon.utilities,skillTreeSettings=h.state.skillTree.config,upgradesSettings=h.state.upgrades,collectionSettings=h.state.collection,spectralSettings=h.state.spectralForge,buySettings=h.autoBuy,autoBestKeys=h.dungeon and h.dungeon.autoBest,forgeSettings=h.state.craft.forge,partySettings=h.dungeon and h.dungeon.party,keyCraftBatch=h.state.craft.keyBatch,gateSigil=h.state.collectionProfile("gateSigil",h.state.gateSigil),kamishSummon=h.state.collectionProfile("kamishSummon",h.state.kamishSummon),arenaSummon=h.state.collectionProfile("arenaSummon",h.state.arenaSummon),gauntletSettings=h.dungeon and h.dungeon.gauntlet,halloweenKey=h.dungeon and h.dungeon.raidKeys and h.dungeon.raidKeys.halloween,speedSelectedMode=h.state.speedSelectedMode,riftSettings=h.dungeon and h.dungeon.rift,selectedMode=h.dungeon and h.state.collectionProfile("dungeon",h.dungeon).mode,riftEnabled=h.dungeon and h.state.collectionProfile("dungeon",h.dungeon).enabled,activeMode=h.state.craft.activeMode,activeUID=h.state.craft.activeUID,resetQuests=h.autoQuest.resetQuests,resetPending=h.autoQuest.resetPending,resetInterval=h.autoQuest.resetInterval,resetDue=h.autoQuest.resetDue,nativeAFK=h.autoQuest.nativeAFK,questSettings=h.state.collectionProfile("autoQuest",h.autoQuest)})
    if encoded~=lastSnapshot then writefile(marker,encoded);lastSnapshot=encoded end
end
checkpoint()
local connection=P.OnTeleport:Connect(function(phase)
    if phase==Enum.TeleportState.Started then pcall(checkpoint) end
end)
-- Executors can miss the Started callback during a fast native transfer.
-- Checkpoint changed preferences before that transfer, not only in its last frame.
local nextCheckpoint=os.clock()+1
local poll=game:GetService("RunService").Heartbeat:Connect(function()
    if stopped or h.state.stopped then return end
    local now=os.clock()
    if now>=nextCheckpoint then nextCheckpoint=now+1;pcall(checkpoint) end
end)
E.VykronCraftTestStop=function()
    stopped=true;connection:Disconnect();poll:Disconnect()
    pcall(writefile,marker,Http:JSONEncode({userId=P.UserId,armed=false}))
end
local continuation=[====[
task.spawn(function()
    local E=getgenv()
    local P=game:GetService("Players").LocalPlayer
    local Http=game:GetService("HttpService")
    local deadline=os.clock()+60
    local ready=false
    repeat
        local ok,valid=pcall(function() return E.__VykronHubLicense:isValid() end)
        ready=ok and valid and E.__VykronHub and E.__VykronHub.state and E.__VykronHub.state.newHub
            and (type(E.__VykronHubLicense.attach)~="function" or E.__VykronHubLicense.ready==true)
        if not ready then task.wait(0.5) end
    until ready or os.clock()>=deadline
    if not ready then return end
    local ok,m=pcall(function() return Http:JSONDecode(readfile("VykronHub/Tests/QuestTest-TEST163-"..P.UserId..".json")) end)
    if not ok or type(m)~="table" or m.userId~=P.UserId or m.armed~=true or type(m.expires)~="number" or m.expires<os.time() then return end
    -- Preserve the test-owned Craft and quest intent across the normal bootstrap. Restore
    -- these fields across its normal bootstrap; retain all other live preferences.
    local path="VykronHub/"..P.UserId..".json"
    local profile=Http:JSONDecode(readfile(path))
    assert(profile.userId==P.UserId and type(profile.craft)=="table","Perfil Craft indisponivel")
    if type(m.utilitiesSettings)=="table"then profile.dungeon=profile.dungeon or {};profile.dungeon.utilities=m.utilitiesSettings end
    if type(m.skillTreeSettings)=="table"then profile.skillTree=m.skillTreeSettings end
    if type(m.buySettings)=="table"then profile.autoBuy=m.buySettings end
    if type(m.upgradesSettings)=="table"then profile.upgrades=m.upgradesSettings;writefile("VykronHub/Upgrades-"..P.UserId..".json",Http:JSONEncode({userId=P.UserId,version=1,config=m.upgradesSettings}))end
    if type(m.collectionSettings)=="table"then profile.collection=m.collectionSettings;writefile("VykronHub/Collection-"..P.UserId..".json",Http:JSONEncode({version=1,userId=P.UserId,config=m.collectionSettings}))end
    if type(m.spectralSettings)=="table"then profile.spectralForge=m.spectralSettings;writefile("VykronHub/SpectralForgeState-"..P.UserId..".json",Http:JSONEncode({version=2,userId=P.UserId,config=m.spectralSettings}));writefile("VykronHub/SpectralForge-"..P.UserId..".json",Http:JSONEncode({version=1,userId=P.UserId,config=m.spectralSettings}))end
    profile.craft.keyBatch=m.keyCraftBatch=="MAX" and "MAX" or "1x"
    profile.craft.activeMode=(m.activeMode=="rank" or m.activeMode=="reroll" or m.activeMode=="infusion") and m.activeMode or nil
    profile.craft.activeUID=type(m.activeUID)=="string" and #m.activeUID<=150 and m.activeUID or nil
    if type(m.questSettings)=="table" then profile.autoQuest=m.questSettings end
    if type(m.arenaSummon)=="table" then profile.arenaSummon=m.arenaSummon end
    if type(m.kamishSummon)=="table" then profile.kamishSummon=m.kamishSummon end
    if type(m.gateSigil)=="table" then profile.gateSigil=m.gateSigil end
    if type(m.forgeSettings)=="table" then profile.craft.forge=m.forgeSettings end
    if type(m.autoBestKeys)=="table"then profile.dungeon=profile.dungeon or{};profile.dungeon.autoBest=m.autoBestKeys end
    if type(m.partySettings)=="table" then profile.dungeon=profile.dungeon or {};profile.dungeon.party=m.partySettings end
    if type(m.gauntletSettings)=="table" then
        profile.dungeon=profile.dungeon or {};profile.dungeon.gauntlet=m.gauntletSettings
        if m.selectedMode=="gauntlet" then profile.dungeon.mode="gauntlet";profile.dungeon.enabled=m.riftEnabled==true end
    end
    if m.selectedMode=="halloween" and (m.halloweenKey=="HLKeyRaid" or m.halloweenKey=="HLKeyRaidHard" or m.halloweenKey=="HLKeyRaidNightmare") then
        profile.dungeon=profile.dungeon or {};profile.dungeon.mode="halloween";profile.dungeon.enabled=m.riftEnabled==true
        profile.dungeon.key=m.halloweenKey;profile.dungeon.raidKeys=profile.dungeon.raidKeys or {};profile.dungeon.raidKeys.halloween=m.halloweenKey
    end
    if type(m.speedSelectedMode)=="string" then profile.speedSelectedMode=m.speedSelectedMode end
    if m.selectedMode=="rift" and type(m.riftSettings)=="table" then profile.dungeon=profile.dungeon or {};profile.dungeon.mode="rift";profile.dungeon.rift=m.riftSettings;profile.dungeon.enabled=m.riftEnabled==true end
    if type(profile.autoQuest)=="table" then profile.autoQuest.resetQuests=m.resetQuests==true;profile.autoQuest.resetPending=m.resetPending;profile.autoQuest.resetInterval=m.resetInterval;profile.autoQuest.resetDue=m.resetDue;profile.autoQuest.nativeAFK=m.nativeAFK end
    writefile(path,Http:JSONEncode(profile))
    assert(loadstring(readfile("VykronHub/Tests/Iniciar-teste-2.0-test163.lua")))()
end)
]====]
local queue=queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
if E.__VykronCraftTestQueued~=build and type(queue)=="function" then
    local ok=pcall(queue,continuation)
    if ok then E.__VykronCraftTestQueued=build end
end
print("[VykronHub] TEST163: Header restored above internal bars; mobile purchase touch repair; saved native drop route preview. Auto Execute preserves test continuity.")
