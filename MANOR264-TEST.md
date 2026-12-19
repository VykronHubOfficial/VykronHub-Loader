# Arise — TEST264: Manor identity and admission conflicts

User reported Bloodmoon Manor entering under Priorities while the UI still loaded, leaving before completion and repeatedly entering again. They also reported mode entry without enabling Auto Dungeon. The selected handoff policy and running version were unknown. No game clients were connected during this investigation, so this is an isolated reproduction/correction, not confirmation of every cause in the user's live incident. No video was supplied yet.

## Findings and changes

- Native ManorDoor already makes insideDungeon true, but the priority identity resolver omitted that marker. Before DungeonMap replication it fell back to Portal. The new regression failed against ACTIVE263 at 'ManorDoor identifies native mode before map replication: interrupt'. Both finish and interrupt policies now recognize Manor from its native door marker; room progression/late map replication retains one run. Auto Leave uses the same Manor marker.
- Direct mode rows in the queue used participation flags but did not require the original Auto Dungeon ON state. Direct queue admission now requires that switch. Limit Breaker/Auto Quest's separately enabled job entry and explicit party admission keep their own control paths; this change does not globally disable independent systems.
- Queue leases did not expose saved manual dungeon intent or update their original values when the user changed a switch. Manual getter/setter now honor the lease baseline and update it on user changes. OFF stays OFF on the next queue tick and after releasing the queue; saved profiles retain the manual values. Boolean false no longer falls through to a temporary runtime true in Auto Dungeon/Replay UI rendering/toggles.
- Queue admission and the shared native mode-entry permission wait for the actual hub presentation to mount. This addresses starting a queued entry during UI construction; it does not claim to remove all download/loading screens or prove the exact video's loading state.

## Validation and limits

- 18 new integration checks: native Manor identity with missing/late map, both handoff policies, repeated rooms without an exit/reentry handoff, Auto Dungeon OFF/ON, OFF while leased, saved false Replay intent, profile values, master release and presentation readiness.
- 117 priority build/handoff and 35 finish-policy regressions, 56 floor-team, 16 startup-budget, 14 navigation persistence and 26 window/compact restart checks pass.
- 582 checks through actual Strong factories, including the new Manor integration plus 40 real refill return-controller checks. 27 compiler combinations, 21 standard + 85 simulated touch engine checks and 4 capture/literal/syntax checks pass.
- No connected live account, physical phone, actual Manor victory/replay or packaged native executor startup was validated. The known old dungeon_utilities_test.py 'starts collapsed' UI assertion failure is not counted as passing. Stale terminal signals or a separate native game mechanic may require further evidence; do not describe this as proving all reported conflicts resolved.

## Artifact and manual update

Test branch **test/arise-manor264** in source `VykronHubOfficial/vykron-script-modular`, private runtime `VykronHubOfficial/script.lua`, public thin entry `VykronHubOfficial/VykronHub-Loader`. Production main remains ACTIVE263. Owners: `src/farm/priorities228.lua`, `src/dungeon/auto-leave.lua`, `src/dungeon/entry-pacing.lua`, `src/ui/antiga/dungeon.lua`; marker `src/core/panic-gate.lua`. Tests include `tests/manor_priority264_test.py`. Existing test adapters were updated for the extended availability callback and explicit native switch intent.

Generated `dist/script.lua` stays private. Publish only `dist/script-ofuscado.lua` as private test branch `Arise.lua`, plus manifest. Package 5,394,616 bytes, SHA-256 `7adca5849875aa8bb3cc2a12f179d06f6134b56295afa8f8c0c6335985a62fb0`. Same six Strong policies / Minify native core / Weak licensed wrappers, Native258 off, 8 MB cap. No backend/license/public production loader or other-game change. No new protection guarantee.

```powershell
# PowerShell · source checkout · Windows · Python + Luau
$bin='C:/Users/guilh/Documents/Codex/2026-11-18/https-github-com-vykronhubofficial-vykronhub-loader/work/luau-tools/bin'
python tools/build.py --compile "$bin/luau-compile.exe" --ofuscar
python tests/manor_priority264_test.py "$bin/luau.exe"
python tests/strong259_test.py "$bin/luau.exe" --build VYKRON-ARISE-FORGE-TEST264
python tests/strong258_modules_test.py "$bin/luau.exe" --lite --finish260 --return263 --manor264
python tests/strong258_boot_test.py "$bin/luau.exe" --lite --production
python tests/strong258_boot_test.py "$bin/luau.exe" --lite --production --mobile
Get-FileHash dist/script-ofuscado.lua -Algorithm SHA256
```

The thin entry uses the pinned genuine official loader/session and a privately provisioned executor file `VykronHub/Manor264-test/Arise.lua`. Runtime preferences are isolated in that folder; canonical key handling remains. This PC's Potassium workspace is provisioned; another machine requires private provisioning. There is no public runtime download.

```lua
-- Luau · Arise TEST264 · real license and private local package required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-manor264/loader-manor264-test.lua",false))()
```

Verify remote private hash, public thin entry HTTP 200, absent public runtime and unchanged production main refs. Test entry checks: `tests/manor264_entry_test.py <luau.exe>` and `tests/manor264_entry_boot_test.py <luau.exe> ../vykron-script-modular`.

Rollback: close the test and reexecute the official production loader (ACTIVE263). No production rollback is needed. Pre-test source main `aa19994`, runtime main `74db51b`, loader main `8f21b1e0d2355a354b7bfdbfd5e6f952f561548f`. No active promotion, retention cleanup or repository/history deletion is included.
