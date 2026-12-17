"""Real presentation module: responsive geometry, honest progress and locale switching.

Pass a path to the existing shared native-UI mock fixture as argument 2.
"""
from pathlib import Path
import subprocess,sys,tempfile
r=Path(__file__).resolve().parents[1]
source=(r/'panel250-view.luau').read_text(encoding='utf-8')
generated=(r/(sys.argv[3]if len(sys.argv)>3 else 'Panel250-Loader.lua')).read_text(encoding='utf-8')
locale=generated[generated.index('local function installLoaderLocale('):generated.index('-- END LOADER LOCALE')if '-- END LOADER LOCALE'in generated else generated.index('local locale=installLoaderLocale(gui,preferences')]
env=Path(sys.argv[2]).read_text(encoding='utf-8')
# The shared Hub fixture emits only the properties needed by its original tests.
# Localization subscribes to Text on labels/buttons too, as real Instances do.
original='if k=="CanvasPosition"or k=="ScrollingEnabled"or k=="Interactable"or k=="TextEditable"or k=="Text"and o:IsA("TextBox")then emit216(o,k)'
assert original in env
env=env.replace(original,'if true then emit216(o,k)',1)
test=r'''
local a=H.ambiente
local factory=assert(loadstring(viewSource));setfenv(factory,a);local create=factory()
local root=a.Instance.new('ScreenGui');root.Parent=a.game:GetService('Players').LocalPlayer.PlayerGui;root.Enabled=true
local width,height=1200,800;local saved=0;local prefs={language='PT',hideKey=true}
local view=create({gui=root,RunService=a.game:GetService('RunService'),GuiService={},clock=os.clock,preferences=prefs,
 viewport=function()return{X=width,Y=height}end,persist=function()saved+=1 end})
local n=0;local function check(v,m)assert(v,m);n+=1 end
check(view.geometry.wide and view.geometry.width==960 and view.side.Visible,'desktop uses split brand and functional panels')
for _,size in ipairs({{390,844},{320,568},{844,390}})do
 width,height=size[1],size[2];view.fit()
 check(not view.side.Visible and view.geometry.width<=width-24 and view.geometry.height<=height-24,'narrow or short screen fits without shrinking controls')
 check(view.geometry.bodyWidth>=236,'mobile body retains usable width')
end
width,height=1200,800;view.fit();check(view.side.Visible,'restoring desktop restores split presentation')
view.input.Text='SYNTHETIC-KEY';check(view.input.TextTransparency==1 and view.mask.Visible,'secret key is display-masked')
check(view.input.Text=='SYNTHETIC-KEY','mask never alters the actual authentication input')
view.setState('checking');check(view.button.Text=='Validando...'and not view.button.Active,'checking prevents duplicate submission')
view.progress('download',{bytes=0,total=3650000});check(view.percent.Text=='0%','known starting byte count is zero, not fabricated progress')
view.progress('download',{bytes=2482000,total=3650000,elapsed=2});check(view.percent.Text=='68%','percentage derives from actual delivered bytes')
check(view.bytes.Text=='2.48 MB / 3.65 MB'and view.speed.Text=='1.24 MB/s','size and average speed derive from real counters')
view.setState('integrity',nil,nil);check(view.percent.Text=='—'and view.fraction==nil,'unknown native verification stays indeterminate')
view.progress('cache',{total=3650000});check(view.bytes.Text=='Arquivo local · 3.65 MB'and view.speed.Text=='— MB/s','cache never claims network download speed')
view.setState('error');check(view.button.Active and view.diagnostics.Visible and not view.track.Visible,'error exposes retry and diagnostic without false completion')
view.setState('opening');check(view.steps[3].state.Text=='Concluído'and view.steps[4].state.Text=='Em andamento','interface stage follows verification')
view.setState('done',nil,1);check(view.steps[4].state.Text=='Concluído','last stage completes only on explicit presentation completion')
local makeLocale=assert(loadstring(localeSource..'\nreturn installLoaderLocale'));setfenv(makeLocale,a)
local locale=makeLocale()(root,prefs,function()saved+=1 end,view.localePairs);view.locale=locale;locale.onChange=view.languageChanged
view.setState('download');locale.set('EN')
check(view.panel.LoaderContent.DownloadCard.Title.Text=='Downloading files','download title translates: '..tostring(view.panel.LoaderContent.DownloadCard.Title.Text))
check(view.button.Text=='Key validated','key status translates')
view.setState('integrity');check(view.panel.LoaderContent.DownloadCard.Title.Text=='Verifying files','dynamic transitions translate after language selection')
view.setState('error');check(view.button.Text=='Try again','late-added retry copy translates without rebuilding dictionary')
locale.set('PT');check(view.button.Text=='Tentar novamente','switching back restores Portuguese')
check(view.input.Text=='SYNTHETIC-KEY','neither language ever translates the secret key')
check(saved==2,'language changes persist preferences')
view.warning('Aviso');check(view.notice.TextColor3==view.colors.warning,'recoverable warning uses yellow')
view.setState('error');check(view.status.TextColor3==view.colors.red,'blocking failure uses red')
print('PASS '..n..' panel250 presentation, progress, responsive and locale checks')
'''
program='local H=(function()\n'+env+'\nend)()\nlocal viewSource=[==============['+source+']==============]\nlocal localeSource=[==============['+locale+']==============]\n'+test
with tempfile.TemporaryDirectory() as directory:
 p=Path(directory)/'panel250.luau';p.write_text(program,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
