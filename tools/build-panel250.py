"""Generate the opt-in split-panel loader from the licensed cache preview.

Authentication, key persistence, binding and runtime marker validation stay owned
by the preview controller. No production loader.lua changes are made.
"""
from pathlib import Path
import subprocess,sys
r=Path(__file__).resolve().parents[1]
subprocess.run([sys.executable,str(r/'tools/build-cache147-preview.py')],check=True)
source=(r/'Cache147-Loader.lua').read_text(encoding='utf-8')
locale=source[source.index('local function installLoaderLocale('):source.index('-- END LOADER LOCALE')]
locale=locale.replace('root, preferences, persist)','root, preferences, persist, extra)',1)
locale=locale.replace('    local function translate(value)','    local function translate(value)\n        if extra and extra[value] then return extra[value] end',1)
diagnostics=source[source.index('copyDiagnostic.Activated:Connect(function()')+len('copyDiagnostic.Activated:Connect(function()'):source.index('-- END LOADER UX 141')]
diagnostics=diagnostics.rsplit('end)',1)[0].replace('notice.Text','view.notice.Text').replace('LOADER-UX-141','LOADER-PANEL250').replace('CACHE147-AUTH148','PANEL250-TEST')
view=(r/'panel250-view.luau').read_text(encoding='utf-8')
ui='''local preferences=readJson("VykronHub/LoaderPanel250-test/ui.json")or{language="PT",hideKey=true}
pcall(makefolder,"VykronHub/LoaderPanel250-test")
local UX={mode="idle",running=false,errorCode=nil}
local function copyDiagnostics250(view)
'''+diagnostics+'''
end
local createPanel250=(function()
'''+view+'''
end)()
local panel250=createPanel250({gui=gui,RunService=RunService,GuiService=game:GetService("GuiService"),
    clock=os.clock,preferences=preferences,copy=setclipboard,diagnostics=copyDiagnostics250,
    persist=function(value)writefile("VykronHub/LoaderPanel250-test/ui.json",Http:JSONEncode(value))end,
    viewport=function()return workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize end})
local panel,input,button,status,notice=panel250.panel,panel250.input,panel250.button,panel250.status,panel250.notice
local cyan,muted=panel250.colors.cyan,panel250.colors.muted
local function loaderView(mode,message,fraction)
    UX.mode=mode;UX.running=mode~="error";UX.fraction=fraction
    panel250.setState(mode,message,fraction)
end
local function compatibilityNotice()
    notice.Text="A conexão está demorando. Tentando outra forma de download..."
end
'''+locale+'''
local locale=installLoaderLocale(gui,preferences,function(value)writefile("VykronHub/LoaderPanel250-test/ui.json",Http:JSONEncode(value))end,panel250.localePairs)
panel250.locale=locale;locale.onChange=panel250.languageChanged;panel250.languageChanged(locale.get())
env.__VykronHubLoaderLocale=locale;env.__VykronPanel250=panel250
'''
start=source.index('local cyan =');end=source.index('local function show(message)')
source=source[:start]+ui+'\n'+source[end:]
source=source.replace('sha256=function(text,expected,allowed)return transferVerifySHA256(text,expected,allowed)end,',
    'sha256=function(text,expected,allowed,progress)return transferVerifySHA256(text,expected,allowed,progress)end,\n  onProgress=panel250.progress,',1)
source=source.replace('loaderView("download","Teste de cache: validando a transferencia...")','loaderView("download","Preparando a transferência dos arquivos.")',1)
source=source.replace('loaderView("opening","Arquivo conferido. Abrindo a hub...")','loaderView("opening","Arquivo conferido. Preparando sua interface.")')
source=source.replace('if stage=="full-open"then env.__VykronCache147FullResult=result;',
    'if stage=="full-open"then self.presentationComplete250=true;panel250.setState("done",nil,1);gui.Enabled=false;env.__VykronCache147FullResult=result;',1)
source=source.replace('    self.ready = true\n    gui.Enabled = false','    self.ready = true\n    gui.Enabled = not self.presentationComplete250',1)
source=source.replace('if gui.Enabled and self.ready and self:isValid() and self.boundHub',
    'if gui.Enabled and self.presentationComplete250 and self:isValid() and self.boundHub',1)
source=source.replace('elseif c.ready and c:isValid() then gui.Enabled = false end',
    'elseif c.ready and c.presentationComplete250 and c:isValid() then gui.Enabled = false end',1)
source=source.replace('loaderRevision="CACHE147-AUTH148"','loaderRevision="PANEL250-TEST"')
assert 'onProgress=panel250.progress' in source
assert 'gui.Enabled = not self.presentationComplete250' in source
(r/'Panel250-Loader.lua').write_text('-- PANEL250 split-panel local preview.\n'+source,encoding='utf-8')
print('Generated Panel250-Loader.lua; official loader.lua unchanged')
