"""Build the standalone Lua demo and a clean shareable source ZIP. Standard library only."""
from pathlib import Path
import zipfile,hashlib
root=Path(__file__).resolve().parent
parts=['-- INTERFACE SHELL — independent generic interface demo; no game automation.\n']
for name in ('Settings','UI'):
    parts.append(f'local {name} = (function()\n'+(root/'src'/f'{name}.lua').read_text(encoding='utf-8')+'\nend)()\n')
parts.append((root/'demo.lua').read_text(encoding='utf-8'))
artifact=root/'InterfaceShell.lua';artifact.write_text('\n'.join(parts),encoding='utf-8')
with zipfile.ZipFile(root/'Casca-Interface-Fontes.zip','w',zipfile.ZIP_DEFLATED) as archive:
    for name in ['src/Settings.lua','src/UI.lua','demo.lua','build.py','LEIA-ME.txt','InterfaceShell.lua']:
        archive.write(root/name,name)
print('Standalone bytes:',artifact.stat().st_size)
print('SHA256:',hashlib.sha256(artifact.read_bytes()).hexdigest())
