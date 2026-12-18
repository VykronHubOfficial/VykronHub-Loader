# Arise — TEST261: Switch Teams owner scope

The user reported Switch Teams not changing on GuihDadesz. Read-only inspection confirmed ACTIVE259, Heavenly Castle floor 971, Switch Teams ON, floor-based A=1 / B=971 and keys One/Three. The Priorities master was OFF. A saved TicketFarm Portal journey still had phase=inside; refillTeams.owns() treated that saved job as a global reservation and the 100 ms A/B worker reset itself before reading the Castle floor. This is the reproduced cause for this account; it is separate from the deliberate existing Priorities A/B suspension.

The fix scopes the refill reservation away from a positively identified native Castle/endless-wave instance. It leaves the parked job, pending receipts, settings, return builds and quest progress intact. Real Trial/Portal ownership, outside returns and ambiguous native state retain the previous behavior. Both layouts share this controller and its blocked status. No changes to Priorities delegation, input transport, UI layout or user configuration.

## Observed live correction

A reversible function replacement was applied to Guih's existing session without a reload or settings writes. At floor 972 the A/B cycle resumed with side B and no error. At floor 974 the native equipped team label was **3 · DW**, matching configured key Three. The old Portal journey remained saved. This live replacement lasts only for the current session; the permanent code is in TEST261. ACTIVE260 production remains unchanged.

## Verification

- New fixture reproduced the original failure before the fix: parked Portal refill cannot reserve Castle team switching.
- 56 Teams240 checks, including 7 new owner-scope, preserved-job, Infernal, wave, ambiguous-state and Trial cases.
- 75 refill and 50 Kamish ownership/return checks, 73 Teams235 cycle checks, 35 finish260 and 112 priority-build checks passed.
- Protected profile, engine and entry checks are recorded in the release manifest.
- Legacy dungeon_utilities_test.py fails at its old 'starts collapsed' UI assertion on both unchanged ACTIVE260 and this candidate. It stops before its runtime checks. This pre-existing failure is not claimed as passing; the current Teams235/240 and engine UI checks pass.
- Physical phone, a complete subsequent replay/reset and prolonged unattended operation are not validated. The packaged TEST261 was not force-loaded over the active climb.

## Artifact, publication and manual update

Repositories: source `VykronHubOfficial/vykron-script-modular`, private runtime `VykronHubOfficial/script.lua`, public thin entry `VykronHubOfficial/VykronHub-Loader`. Branch **test/arise-teams261**. Owning source `src/farm/refill-teams.lua`; marker `src/core/panic-gate.lua`; regression `tests/teams240_test.py`. Generated `dist/script.lua` stays private. Publish only `dist/script-ofuscado.lua` as private branch `Arise.lua`, with manifest. Runtime 5,391,594 bytes, SHA-256 `7287d45f9c2f3db5139d6cc60391d1b6dc4c210d5d2856196d8bd7f599a715e5`.

Protection remains six Strong policies / Minify native core / Weak licensed adapters. No license, backend, public production loader or other-game change. No new anti-extraction guarantee.

```powershell
# PowerShell · source checkout · Windows · Python + Luau
$bin='C:/Users/guilh/Documents/Codex/2026-11-18/https-github-com-vykronhubofficial-vykronhub-loader/work/luau-tools/bin'
python tools/build.py --compile "$bin/luau-compile.exe" --ofuscar
python tests/teams240_test.py "$bin/luau.exe"
python tests/refill_teams_test.py "$bin/luau.exe"
python tests/kamish_teams_test.py "$bin/luau.exe"
python tests/strong259_test.py "$bin/luau.exe" --build VYKRON-ARISE-FORGE-TEST261
python tests/strong258_modules_test.py "$bin/luau.exe" --lite --finish260
python tests/strong258_boot_test.py "$bin/luau.exe" --lite --production
python tests/strong258_boot_test.py "$bin/luau.exe" --lite --production --mobile
Get-FileHash dist/script-ofuscado.lua -Algorithm SHA256
```

The public thin entry starts the pinned official loader with genuine authorization and privately provisioned executor file `VykronHub/Teams261-test/Arise.lua`. Runtime preferences are isolated under that folder; official key handling stays canonical. Guih's local workspace is provisioned. Other machines require private provisioning; the protected runtime is not publicly downloadable. No packaged live launch is claimed.

```lua
-- Luau · Arise TEST261 · real license and private local package required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-teams261/loader-teams261-test.lua",false))()
```

Verify remote artifact hash, public entry HTTP 200, absent public runtime and unchanged main refs. Rollback: close/reexecute the official production loader for ACTIVE260 (also removes the temporary live replacement); source pre-test main `bcd6e10` and runtime main `a7bffaf`. Do not change account preferences or rewrite history. No active promotion is included.
