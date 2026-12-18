# Arise TEST258 — private local package entry

Test only. The owner must privately provision the licensed TEST258 artifact at executor path `VykronHub/Strong258-test/Arise.lua` (12,024,164 bytes). This repository contains only the entry and fixtures, not the runtime package. The entry starts the pinned official loader itself; use your real official key as usual.

```lua
-- Luau · Arise TEST258 · official authorization and local package required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-strong258/loader-strong258-test.lua", false))()
```

The entry preserves official activation, device checks, authorized server download, renewal and new-hub controller binding. Only runtime source selection and its filesystem are scoped to the local package/test preferences below `VykronHub/Strong258-test/`; there are no process-wide hooks. The package is never downloaded from this public branch. Teleport continuation and physical-phone performance are unverified. Close the test and execute the official loader to return to production. Main and the licensing backend are unchanged.

The initial package failed executor -O0 compilation due to register exhaustion; helper frames are now separated and every generated layer compiles at -O0/-O1/-O2. The corrected entry also fixes invalidation caused by replacing a hub under an already-bound session. Live Guih startup confirmed TEST258 presented, real license valid and controller bound to the new hub.

The mixed profile uses Strong for selected policy modules, Native258 for the inner core and Weak for adapters. It is not whole-program Strong and does not guarantee prevention of copying.

Validation from this checkout:

```powershell
# PowerShell · Windows · Python + Luau; source checkout contains generated artifact
$luau = 'C:/Users/guilh/Documents/Codex/2026-11-18/https-github-com-vykronhubofficial-vykronhub-loader/work/luau-tools/bin/luau.exe'
python tests/strong258_entry_test.py $luau
python tests/strong258_entry_boot_test.py $luau ../vykron-script-modular
```
