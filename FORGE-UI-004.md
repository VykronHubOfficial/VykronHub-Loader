# Arise — Vykron Hub Forge UI004

Isolated UI-test/main source; production and regular test are preserved. Source additions: src/ui/forge-layout004.lua (geometry), Forge-only integration in forge001/forge002, dungeon-look203 and dungeon/utilidades. Rune clear uses dungeon/rune-presets002.lua.

Gachas, Upgraders and Ascension show responsive asset tiles (four columns wide, three medium, two small, one narrow), with ON/OFF state and an expandable original configuration panel. No duplicate purchase/upgrade handlers. Redundant Back to Upgrades bars are hidden. Auto Claim and Misc fill available width, arranging native quick rows in up to three columns. Dungeon shows mode/configuration, controls and expanded Teams on one scrollable page, two columns desktop and one narrow. Captured legacy utility callbacks finish with the same Forge layout, preventing the collapsed/expanded geometry from alternating.

Unequip all clears all nine current configured rune slots, saves the selection and cancels pending rune equip work. It preserves the three saved presets and Auto Equip state. Save explicitly to replace a stored preset. Save failures restore prior selection. No server-side rune transaction is issued by this button.

Build: python tools/build.py --compile <luau-compile.exe>. Protect: python tools/protect-winter205.py <luau-compile.exe>. Verify: python tools/verify-forge004.py. Publish: python tools/publish-forge004.py. dist/script.lua is generated source; dist/script-ofuscado.lua is the licensed Weak artifact distributed as Arise.lua. Historical script.lua distribution is separate from modular src/.

Publication: VykronHubOfficial/UI-test main (private source); VykronHubOfficial/VykronHub-Loader test/ui-forge-001 (isolated public runtime). Manifest RELEASE-UI-TEST004.json and immutable loader-ui-test.lua. Output: outputs/Arise-Forge-UI-004/Arise.lua, RELEASE004.json, TESTS.json, Loadstring-UI-test.txt, ATUALIZACAO.md. Publisher verifies remote bytes/hash and checks production/regular-test refs unchanged. Real key validation and VykronHub/UI-test profile isolation remain.

Automated coverage: real-engine layouts, stable Teams across captured callbacks, compact claims/Misc, catalog selection of original machine controls, three saved rune presets, current selection clearing and persistence rollback. Live licensed verification follows publication. Physical mobile/touch, screenshot fidelity, extended gameplay and item spending remain unverified.

Rollback: close test Hub, retain pending transaction receipts and execute the stable UI003 loader at https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/3182ec0064a335bfe313917185ca4bd486bb0ce4/loader-ui-test.lua . Production requires no rollback.
