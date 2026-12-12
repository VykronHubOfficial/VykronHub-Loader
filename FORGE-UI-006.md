# Arise — Vykron Hub Forge UI006

Fixes: duplicate-cleanup toggles now expose Enabled semantic state before painting, preserving green ON / red OFF through Forge themes and opacity. Native saved state, worker rules and SS unlock limit remain unchanged. Navigation cards now receive full-size transparent click targets above decorative layers, routed through the original guarded UI handlers. No duplicate border on input targets. Parent buttons are above their container background.

Private source VykronHubOfficial/UI-test main. Public isolated runtime VykronHubOfficial/VykronHub-Loader test/ui-forge-001. Source: ui/duplicate-cleanup.lua, ui/forge-input006.lua, ui/forge001.lua, ui/forge-buttons003.lua, build/ordem.txt. Preserve license, Weak protection, UI-test namespace. No active/regular-test change.

Build: python tools/build.py --compile <luau-compile.exe>; protect: python tools/protect-winter205.py <luau-compile.exe>; tests: python tools/verify-forge006.py; publish: python tools/publish-forge006.py. dist/script.lua and dist/script-ofuscado.lua are generated; the latter becomes Arise.lua. Historical script.lua distribution is separate from modular src/.

Output outputs/Arise-Forge-UI-006 contains Arise.lua, RELEASE006.json, TESTS.json, Loadstring-UI-test.txt and ATUALIZACAO.md. Publisher checks exact remote bytes/hash, authorization bootstrap and unchanged protected production refs. Tests cover direct activation and persistence, green/red under all themes, hit-target routing and original regressions. Native verification follows publication. No item deletion is required for UI validation. Physical touch, long use and screenshot fidelity remain unverified.

An enabled cleanup may correctly remove zero copies when all copies are protected. Unlock duplicates <= SS is an independent existing option, not automatically enabled by this appearance/input fix.

Rollback: close test and load UI005 immutable entry https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/fc6b487d2d18377b5c549ea967744810eb90ca9f/loader-ui-test.lua . Preserve pending receipts. Production requires no rollback.
