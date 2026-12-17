"""Archive legacy entries and execute their redirects without using their payloads."""
from pathlib import Path
import subprocess, sys, tempfile
r=Path(__file__).resolve().parents[1]
module=(r/'continuity255.luau').read_text(encoding='utf-8')
program='local migrate=(function()\n'+module+'\nend)()\n'+r'''
local n=0;local function check(v,m)assert(v,m);n+=1 end
local core='VykronHub/Profiles/Loader_7074860883.luau';local helper='VykronHub/Profiles/AutoExecute_7074860883.luau'
local files={[core]='-- LOADER-ACTIVE255\nCURRENT_CORE',[helper]='-- VYKRON-AUTOEXEC-255\nCURRENT_HELPER',
 ['VykronHub/Loader.luau']='OLD_LOADER_NEVER_RUN',['VykronHub/AutoExecute.luau']='OLD_HELPER_NEVER_RUN',
 ['VykronHub/key.json']='KEEP_KEY',['VykronHub/17.json']='KEEP_PREFERENCES'}
local writes=0;local failBackup,failRedirect=false,false
local function read(path)assert(files[path]~=nil,'Missing '..path);return files[path]end
local function write(path,text)
 if failBackup and path:find('/Archive/',1,true)then error('disk')end
 if failRedirect and path=='VykronHub/Loader.luau'then return end
 files[path]=text;writes+=1
end
local D={gameId='7074860883',read=read,write=write,mkdir=function()end}
local result=migrate(D)
check(result.archived==2 and result.redirected==2,'both legacy payloads archived and retired')
check(files['VykronHub/Archive/Loader-before255-1.luau']=='OLD_LOADER_NEVER_RUN','old loader preserved byte for byte')
check(files['VykronHub/Archive/AutoExecute-before255-1.luau']=='OLD_HELPER_NEVER_RUN','old helper preserved byte for byte')
check(files['VykronHub/key.json']=='KEEP_KEY'and files['VykronHub/17.json']=='KEEP_PREFERENCES','keys and preferences unchanged')
local realLoad=loadstring;local loaded,resumed=0,0
local scope={readfile=read,loadstring=function(text)
 if text==files[core]and text:find('CURRENT_CORE',1,true)then return function(flag)check(flag==true,'resume reaches current loader');loaded+=1 end end
 if text==files[helper]and text:find('CURRENT_HELPER',1,true)then return function(userId,flag,id)check(userId==17 and flag==true and id=='7074860883','legacy queued arguments preserved');resumed+=1 end end
 error('An old or unknown loader was executed')
end};setmetatable(scope,{__index=getfenv()})
local function run(path,...)local f=assert(realLoad(read(path)));setfenv(f,scope);return f(...)end
run('VykronHub/Loader.luau',true);run('VykronHub/AutoExecute.luau',17,true,'7074860883')
check(loaded==1 and resumed==1,'old queue paths reach only current entries')
local before=writes;result=migrate(D);check(result.archived==0 and result.redirected==0 and writes==before,'migration is idempotent')
files['VykronHub/Loader.luau']='ANOTHER_OLD_COPY';result=migrate(D)
check(files['VykronHub/Archive/Loader-before255-2.luau']=='ANOTHER_OLD_COPY','another stale writer is archived separately')
files['VykronHub/Loader.luau']='ANOTHER_OLD_COPY';result=migrate(D);check(result.archived==0,'identical archived payload is not duplicated')
files[core]='-- LOADER-ACTIVE141';check(not pcall(run,'VykronHub/Loader.luau',true),'redirect refuses an obsolete canonical loader')
check(not pcall(migrate,D),'migration refuses obsolete canonical loader before writes')
files[core]='-- LOADER-ACTIVE256\nCURRENT_CORE';run('VykronHub/Loader.luau',true);check(loaded==2,'newer compatible loader revisions are accepted')
local saved=files[core];files[core]=nil;check(not pcall(run,'VykronHub/Loader.luau',true),'missing current loader never falls back to archive');files[core]=saved
files['VykronHub/Loader.luau']='UNARCHIVED';failBackup=true;check(not pcall(migrate,D)and files['VykronHub/Loader.luau']=='UNARCHIVED','archive failure preserves original');failBackup=false
failRedirect=true;check(not pcall(migrate,D),'failed redirect readback is explicit');failRedirect=false;migrate(D)
local other={gameId='9483744964',read=function()error('other game files touched')end};check(migrate(other).skipped,'other game legacy caches untouched')
print('PASS '..n..' legacy archive, redirect, migration and fail-closed continuity checks')
'''
with tempfile.TemporaryDirectory()as directory:
 p=Path(directory)/'continuity255.luau';p.write_text(program,encoding='utf-8')
 q=subprocess.run([sys.argv[1],str(p)],capture_output=True,text=True,encoding='utf-8',timeout=30)
 print(q.stdout+q.stderr);sys.exit(q.returncode)
