# Arise — Vykron Hub Forge UI Test003

UI-test repository and isolated profile namespace are unchanged. This revision adds one white border to each visible button, keeping backgrounds and accents from the chosen Hub theme. Idle borders are1px at48% transparency; hover/selected borders are1.5px and brighter. Disabled borders are subdued. Native toggles retain green/red meaning. Invisible resize/touch targets do not get borders. Cloned buttons reuse their border rather than accumulating duplicates. Text, artwork and click handlers are unchanged.

Source: VykronHubOfficial/UI-test, main, src/ui/forge-buttons003.lua and src/ui/forge001.lua; module registered in build/ordem.txt. All Forge002 navigation, shops, opacity and rune presets remain.

Build: python tools/build.py --compile <luau-compile.exe>. Protect: python tools/protect-winter205.py <luau-compile.exe>, unchanged Weak license gate. Verify: python tools/verify-forge003.py. Generated dist/script.lua and dist/script-ofuscado.lua; only the latter is distributed as Arise.lua. Publisher tools/publish-forge003.py targets VykronHub-Loader/test/ui-forge-001, RELEASE-UI-TEST003.json and loader-ui-test.lua with immutable runtime pinning. It checks remote artifact bytes/SHA256 and verifies production main and regular test branch stay unchanged.

Delivery: outputs/Arise-Forge-UI-003, Arise.lua, RELEASE003.json, TESTS.json, Loadstring-UI-test.txt and ATUALIZACAO.md. Private modular src/ is separate from historical script.lua distribution. A real Arise key remains required. Settings and receipts remain under VykronHub/UI-test/.

Validation covers white color, border rather than text stroke, idle/hover/selected/disabled hierarchy, existing themes and opacity, native Index/Bank/rune buttons, preserved click handlers, full source/protected regressions and bootstrap. Live Supera readback follows publication. No item transaction or combat is needed for appearance QA. Screenshot fidelity, physical mobile input and extended use remain unverified.

Rollback UI002 immutable entry: https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/d3cc191a8e053517082dd2cd89baaad9050546a0/loader-ui-test.lua . Close the current test Hub, preserve pending receipts and run the previous test entry. Production needs no rollback.
