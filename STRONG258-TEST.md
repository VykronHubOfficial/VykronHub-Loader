# Arise TEST258 — private local package entry

Test only. Open the official loader with a valid key first. The owner must privately provision the licensed TEST258 artifact at executor path `VykronHub/Strong258-test/Arise.lua` (12,113,920 bytes). This repository contains only the entry and fixtures, not the runtime package.

```lua
-- Luau · Arise TEST258 · existing official license and local package required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-strong258/loader-strong258-test.lua", false))()
```

The entry preserves real license validation and scopes test preferences below `VykronHub/Strong258-test/`. It is not a public download loader. Teleport continuation and physical-phone performance are unverified. Close the test and execute the official loader to return to production. Main and the licensing backend are unchanged.

The mixed profile uses Strong for selected policy modules, Native258 for the inner core and Weak for adapters. It is not whole-program Strong and does not guarantee prevention of copying.

Validation from this checkout:

```powershell
# PowerShell · Windows · Python + Luau; source checkout contains generated artifact
$luau = 'C:/Users/guilh/Documents/Codex/2026-11-18/https-github-com-vykronhubofficial-vykronhub-loader/work/luau-tools/bin/luau.exe'
python tests/strong258_entry_test.py $luau
python tests/strong258_entry_boot_test.py $luau ../vykron-script-modular
```
