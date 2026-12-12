# Arise — Vykron Hub Forge UI Test 001

Private experiment repository: `VykronHubOfficial/UI-test`, branch `main`. Engine snapshot: active Arise210 source `9c6bf188cbd6311e7e697b15e4c2a3c4f3323b94`. This repository is separate from both `vykron-script-modular/main` and the historical `script.lua` distribution.

Forge adds a charcoal/orange horizontal shell, a top navigation bar, context shortcuts, a native owned-item browser, an item inspector and a Gear Tome footer. It reads actual account data and assets. It never inserts mock items or mock balances. The original mode, Farm, quest, goals, craft, upgrade, shop and Bank pages remain reachable with their existing controllers and confirmation flows. Teams opens the original mode utility controls. The Buy and Bank pages retain their full existing native item cards and transfer controls.

Index Destroy/Lock and duplicate cleanup remain the native-confirmed engines. Relic optional unlock cap remains SS; SS+, favorites, equipment, keep count and reservations retain their protections. The new item browser groups copies for display only and never sends a sale/lock request. Actions underneath are the original controls, not a new unverified individual-item action protocol.

## Isolated state and license

The entry sets `__VykronForgeTest`. A lexical environment maps Hub reads/writes to `VykronHub/UI-test/`, including profiles and local transaction receipts. Nested compiled scripts inherit the mapping without replacing executor-wide filesystem functions. Previously unconfigured test profiles start with automations off. The live Arise license and key validation are still performed by the established authentication loader; no authorization is fabricated or skipped.

Queued test continuation returns to the Forge test entry. The test's launcher cache and continuation marker are under `VykronHub/UI-test/Launcher/`. Production files, repository main branches, the normal loader, and the standard test branch are not publication targets.

## Build and publication

1. Source: `src/ui/forge-policy001.lua`, `src/ui/forge001.lua`, `src/ui/abas/responsivo.lua`, `build/forge-sandbox.luau`, `build/wrappers/prefixo0.txt`, `build/ordem.txt`.
2. Build `python tools/build.py --compile <luau-compile.exe>`.
3. Protect the full licensed build with `python tools/protect-winter205.py <luau-compile.exe>`. Keep Weak. Generated destinations: `dist/script.lua` and `dist/script-ofuscado.lua`.
4. Run `python tools/verify-forge001.py`, including existing regressions, source/protected Forge checks, namespace and continuation tests. The browser concept has separate simulation interaction checks; it is not a substitute for Roblox checks.
5. Private source push: this repository only. Public protected runtime: `VykronHubOfficial/VykronHub-Loader`, branch `test/ui-forge-001`, `Arise.lua`, `RELEASE-UI-TEST001.json`, `FORGE-UI-001.md`, `loader-ui-test.lua`, and its test-specific cached authentication/launch files. Pin the entry to a verified immutable runtime commit; compare remote bytes/SHA256 and compile every launcher.
6. Release records and the exact `Arise.lua` are saved in `outputs/Arise-Forge-UI-001/` of the working workspace. The private repository also includes the previous chat concept under `prototype/` and the Forge reference under `design/`.

## Validation and remaining checks

Meaningful checks cover actual native inventory grouping, equipment/lock metadata, source-backed artwork, empty categories, reusable item cards, responsive geometry, navigation to existing pages, native Index and duplicate controls, Gear Tome quantity ownership, isolated filesystem state and test continuation. Live startup and geometry/data readback are recorded after publication. No purchase, destruction, unlock, transfer or combat is performed just to validate the UI. Screenshot fidelity, physical mobile input and extended play remain separate checks; do not imply they passed without an observed result.

## Manual install and rollback

Use only the separate Forge test loadstring supplied in the release. Close the old Hub before changing versions. Test account settings are independent; importing active profiles is deliberately not automatic. To leave the experiment, close the Forge Hub and run the usual production loader. Keep pending test transaction receipts; stop relevant automation and let acknowledgements settle before switching. Runtime rollback uses the prior immutable UI-test entry through a new commit on the UI-test distribution branch; no force pushes and no production rollback are needed.

Roblox UI references used: https://create.roblox.com/docs/ui/position-and-size and https://create.roblox.com/docs/ui/size-modifiers .

## Protected-runtime namespace correction

The namespace is constructed as the explicit environment inherited by the existing licensed original-source adapter, before nested Hub compilation. It is not applied by changing the obfuscator wrapper environment. The Weak runtime test asserts that the test profile exists and the production account profile is never created/overwritten. The engine build ID is VYKRON-ARISE-FORGE-UI-TEST001, so the launcher cannot confuse an active210 window with Forge. The Forge authentication copy requires a scoped test runtime and stores its continuation files separately; authorization and key storage remain normal.
