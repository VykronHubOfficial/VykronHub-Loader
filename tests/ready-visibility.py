from pathlib import Path
import subprocess,sys
root=Path(__file__).resolve().parents[1]
source=(root/'loader.lua').read_text(encoding='utf-8')
attach=source[source.index('function Controller:attach('):source.index('function Controller:hubClosed(')]
program=r'''
local env,Controller={},{}
Controller.__index=Controller
function Controller:isValid()return self.active and env.__VykronHubLicense==self end
local state={enabled=true,listeners={}}
local signal={Connect=function(_,fn)
 local entry={fn=fn,Connected=true};state.listeners[#state.listeners+1]=entry
 function entry:Disconnect()self.Connected=false end
 return entry
end}
local gui=setmetatable({GetPropertyChangedSignal=function()return signal end},{
 __index=function(_,key)if key=='Enabled'then return state.enabled end end,
 __newindex=function(_,key,value)
  if key=='Enabled'then local changed=state.enabled~=value;state.enabled=value
   if changed then for _,entry in ipairs(state.listeners)do if entry.Connected then entry.fn()end end end
  end
 end})
local function readJson()return nil end
local checks=0;local function check(value,message)assert(value,message);checks+=1 end
'''+attach+r'''
local arise={destroy=function()end};local dungeon={destroy=function()end}
env.__VykronHub=arise;env.__VykronHubRuntime=dungeon
local c=setmetatable({hubId='dungeon-blade',active=true},Controller);env.__VykronHubLicense=c
c:attach(function()end)
check(c.ready and not gui.Enabled,'Ready runtime closes access')
check(c.boundHub==dungeon and c.hubSlot=='__VykronHubRuntime','Dungeon must bind its own runtime, not stale Arise')
gui.Enabled=true;check(not gui.Enabled,'Late progress cannot reopen access')
c:attach(function()end);check(#state.listeners==1,'Repeated attach does not duplicate visibility listener')
c.active=false;gui.Enabled=true;check(gui.Enabled,'Expired/stopped session may show its access error')
c.active=true;env.__VykronHubRuntime={destroy=function()end};gui.Enabled=false;gui.Enabled=true
check(gui.Enabled,'Retired runtime must not hide new access flow')
c.readyVisibility:Disconnect()
local a=setmetatable({hubId='arise',active=true},Controller);env.__VykronHubLicense=a
a:attach(function()end)
check(a.boundHub==arise and a.hubSlot=='__VykronHub','Arise registration preserved')
gui.Enabled=true;check(not gui.Enabled,'Arise ready visibility protected')
a.readyVisibility:Disconnect()
local b=setmetatable({hubId='monster-hunters',active=true},Controller);env.__VykronHubLicense=b
b:attach(function()end)
check(b.boundHub==env.__VykronHubRuntime,'Other library games retain their own slot')
print('PASS',checks,'runtime readiness and access visibility checks')
'''
out=root/'dist';out.mkdir(exist_ok=True)
path=out/'ready-visibility.luau';path.write_text(program,encoding='utf-8')
subprocess.run([sys.argv[1],str(path)],check=True)
