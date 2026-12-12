# Arise — Vykron Hub Forge UI005

Private source: VykronHubOfficial/UI-test main. Runtime: VykronHubOfficial/VykronHub-Loader branch test/ui-forge-001. Production and regular test preserved. A valid Arise license remains required, with existing Weak protection and separate VykronHub/UI-test profiles.

Sell removes the owned-item cards, search, selected-item summary and duplicate sidebar. Native inline category controls, sale/rank/Index/duplicate-cleanup settings remain. Bank keeps its actual copy-selection UI and Buy keeps its shop sidebar. Gear Tome footer is hidden on every page; the dedicated Farm/Gear Tome panel stays functional. Farm sections use full width. Dungeon loses duplicate sidebar, uses wider content, puts Teams below the mode preview and Party with automation. Rune presets/clear selection remain intact.

Navigation uses larger assets, rounded 8px corners, 42px buttons and one white active underline. Visible panels have subtle white outlines; existing theme and state semantics remain. Button hover/selected border hierarchy from UI003 remains, with no self-observing paint loops.

Source: src/ui/forge-presentation005.lua, forge001.lua, forge-layout004.lua, build/ordem.txt. Build: python tools/build.py --compile <luau-compile.exe>. Protect: python tools/protect-winter205.py <luau-compile.exe>. Verify: python tools/verify-forge005.py. Publish: python tools/publish-forge005.py. Generated dist/script.lua and licensed dist/script-ofuscado.lua; latter distributed as Arise.lua. Modular src/ is separate from historical script.lua distribution.

Delivery outputs/Arise-Forge-UI-005: Arise.lua, RELEASE005.json, TESTS.json, Loadstring-UI-test.txt and ATUALIZACAO.md. Publisher verifies exact remote bytes/hash, launcher/license gating and unchanged production refs. Manifest records immutable commits and hashes.

Checks cover real-engine navigation, Sell/native controls, useful Buy sidebar, no duplicate Dungeon sidebar, footer removal, full-width selected Farm content, white navigation marker/panel borders and regression coverage for prior functions. Native live verification follows publication. Touch, screenshot fidelity, extended gameplay and item spending remain unverified.

Rollback: close the test Hub and run UI004 immutable loader: https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/8a6f3c3ad4b93955389c26491b83603c838e0278/loader-ui-test.lua . Preserve pending transaction receipts. Production needs no rollback.
