# Arise — TEST265: independent switches, ordered preemption and party preservation

Implements the user's clarified queue contract on top of TEST264. Priorities organizes activity selection; it does not enable original functions. Direct mode entry requires Auto Dungeon ON, and a queued activity requires its own original feature switch plus queue participation and native availability. Auto Dungeon OFF applies to quest/refill mode entry as well; island work can continue through its own enabled feature. A pending quest mode is skipped rather than occupying the queue while its required Auto Dungeon switch is OFF. Its saved job and original switch remain intact.

## Final behavior

- A running native mode is not forced out merely because its row/function is excluded, the queue is empty, a setting changes for the same activity, or a lower item is available. Only an available candidate with an earlier queue rank may create a preemption handoff. Unknown loading identity is held rather than guessed as lowest rank. Existing finish/interrupt policy still controls that valid higher handoff.
- Auto Dungeon OFF inside a run suppresses automatic replay and shared/Auto Leave exit requests, including quest-owned mode exit. It releases a stale autoLeaving marker without issuing LeaveDungeon. Native/manual player controls are not intercepted. Reenable Auto Dungeon to let automation continue its transition. An actual higher available queue handoff remains an explicit permitted transition.
- Turning Auto Dungeon OFF immediately invalidates this account's old party readiness/acknowledgement without changing party enabled state, saved leader, selected roster or native membership. Party entry/replay helpers no longer return a solo fallback when Auto Dungeon is OFF. Normal paired leader/follower entry/replay and explicit party transitions retain existing checks.
- Includes TEST264's ManorDoor identity, manual-intent/lease fixes, OFF rendering and startup presentation admission gate.

This does not claim that an already-dispatched game teleport can be cancelled or that a peer's already-sent request can be recalled. Real-party ownership still protects a group; the change does not force one member to leave alone for a priority. Native availability may change after a decision. No backend protocol or licensing change.

## Evidence and validation

Before the fix, the new queue test failed at 'lower available item cannot interrupt current run'; the new party test failed at 'OFF immediately invalidates old ready acknowledgements'. Corrected checks pass.

- 45 pure queue checks; 118 priority build/handoff checks.
- 20 full-hub original-switch/stop checks cover original OFF on Boss/Storm/LB/Quest/Farm/Manor, inside OFF, no shared exit, no replay, master OFF, quest-owned stop and preserved parked job when its mode cannot run.
- 8 party OFF checks cover roster/membership preservation, invalidated acknowledgement, cached Start rejection, no solo Join/Reset fallback and retained configuration on reenable.
- Existing party regressions: 41 automatic leader/follower + 36 transition + 16 priority/ownership + 55 native party + 14 gem/replay checks (162 total). Also 30 lobby-cleanup and 16 startup-UI checks pass.
- 618 tests through actual Strong factories, including Manor identity and real refill-controller sequencing. 27 compiler combinations, 21 standard + 85 simulated touch engine checks and 4 capture/literal/syntax checks pass.
- The legacy dungeon_utilities_test.py 'starts collapsed' UI assertion failure remains a known pre-existing failure and is not counted as passing.
- No accounts were connected for live two-account validation. Physical mobile, prolonged play and real game/server timing remain unvalidated. Passing fixtures does not certify every native party transition.

## Artifact and manual update

Source `VykronHubOfficial/vykron-script-modular`; private runtime `VykronHubOfficial/script.lua`; public thin entry `VykronHubOfficial/VykronHub-Loader`. Branch **test/arise-priority265**. Production main remains ACTIVE263. Inputs changed in this step: `src/politicas/priorities228.lua`, `src/farm/priorities228.lua`, `src/farm/recurring-quest-runtime.lua`, `src/dungeon/future-raid-entry.lua`, `src/dungeon/party-play.lua`, marker `src/core/panic-gate.lua`; inherited TEST264 inputs are documented in `docs/MANOR264-TEST.md`.

Generated `dist/script.lua` stays private. Publish only `dist/script-ofuscado.lua` as private branch `Arise.lua` with manifest. Artifact 5,390,487 bytes, SHA-256 `6a35f0b0807d8158411ee960ad4d95f54dda42a9d7b81156e95a53d39d876a9a`. Same six Strong modules / Minify native core / Weak licensed adapters, Native258 off, 8 MB budget; no new anti-extraction guarantee. Other games, keys, backend and production loader remain unchanged.

```powershell
# PowerShell · source checkout · Windows · Python + Luau
$bin='C:/Users/guilh/Documents/Codex/2026-11-18/https-github-com-vykronhubofficial-vykronhub-loader/work/luau-tools/bin'
python tools/build.py --compile "$bin/luau-compile.exe" --ofuscar
python tests/stopped_dungeon265_test.py "$bin/luau.exe"
python tests/party_off265_test.py "$bin/luau.exe"
python tests/party_auto237_test.py "$bin/luau.exe"
python tests/party_transitions251_test.py "$bin/luau.exe"
python tests/strong259_test.py "$bin/luau.exe" --build VYKRON-ARISE-FORGE-TEST265
python tests/strong258_modules_test.py "$bin/luau.exe" --lite --finish260 --return263 --manor264 --priority265
python tests/strong258_boot_test.py "$bin/luau.exe" --lite --production
python tests/strong258_boot_test.py "$bin/luau.exe" --lite --production --mobile
Get-FileHash dist/script-ofuscado.lua -Algorithm SHA256
```

The thin test entry opens the pinned genuine official authorization/session controller and uses privately provisioned executor file `VykronHub/Priority265-test/Arise.lua`. Runtime preferences are isolated below that folder; canonical key handling stays untouched. This PC's local Potassium workspace is provisioned. Another machine needs private provisioning; runtime is not publicly downloadable. No packaged native live startup is claimed.

```lua
-- Luau · Arise TEST265 · real license and private local package required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-priority265/loader-priority265-test.lua",false))()
```

Entry checks in loader checkout: `tests/priority265_entry_test.py <luau.exe>` and `tests/priority265_entry_boot_test.py <luau.exe> ../vykron-script-modular`. Verify private remote hash, public entry HTTP 200, absent public runtime and unchanged main refs.

Rollback: close the test and execute the official production loader for ACTIVE263; no active deployment needs reverting. Pre-test production source `aa19994`, runtime `74db51b`, official loader `8f21b1e0d2355a354b7bfdbfd5e6f952f561548f`. No active promotion, retention cleanup or history rewrite is included.
