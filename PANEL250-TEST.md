# Arise / Vykron Hub — split-panel loader TEST250

Test-only implementation of the selected split-panel concept. The official loader.lua, production services, active runtime and main branches are unchanged.

## Presentation

The desktop view uses a black/navy panel, cyan V branding, a separate left artwork area, fine light borders, a masked key row, transfer card, four stages and footer actions. The artwork is lightweight native geometry; it does not fetch a large background image. Narrow/short viewports hide the branding column and retain readable controls in a scrollable body, instead of shrinking the entire window. Closing the loader preserves the existing controller's shutdown behavior.

Portuguese is the default test language. The top language button opens a Portuguese/English list. Static labels and dynamic stage/retry labels use the same localization adapter. New translation entries remain available after language installation, so late-created states do not stay in Portuguese when English is selected. TextBox.Text is never translated. Appearance preferences live only at VykronHub/LoaderPanel250-test/ui.json; key storage remains canonical and verified.

## Truthful progress

Validation, download, integrity checking and UI mounting are separate stages. Percentages come from actual received bytes or hash progress. The existing fastest single-response transport reports 0 and then the received byte count; the executor does not expose streaming chunks, so there is no invented smooth intermediate percentage. Average speed is measured from transfer bytes/time. A warm cache identifies a local file and does not claim network throughput. Unknown-duration work uses an indeterminate bar. The visual remains until the final presentation-ready stamp, not the earlier controller attach callback.

Optional progress observers are isolated with pcall. They cannot authorize access, skip a digest check or turn a rejected manifest into success. Production activation, session renewal, device evidence, permanent blocks, verified key persistence and licensed source markers remain owned by the original controller.

## Validation

104 checks passed: tests/panel250.py (26), tests/cache250_progress.py (7), tests/panel250_visibility.py (6), tests/auth148.py against Panel250-Loader.lua (7), tests/cache147.py (9), tests/readiness249.py (9), tests/key_store144.py (27), tests/device_access.py (13). The latter shared-core checks retain their existing original-loader fixtures. Generated Panel250-Loader.lua and Panel250-Preview.lua compile with luau-compile.exe. The UI test uses the source repository's existing native Instance fixture, with Text signal delivery enabled for labels/buttons as in Roblox.

Live GuihDadesz: full licensed cache-preview opening completed, locale PT, mode done, final presentationComplete250 true and key display masked. Switching PT → EN → PT changed Tudo pronto → Ready to go → Tudo pronto. The loader remained until presentation completion, then hid. The live run used an already-authorized warm file and downloaded zero source bytes. It does not validate cold transfer performance. Viewport shapes 390x844, 320x568 and 844x390 passed mocked geometry checks; physical touch, a full mobile session and pixel-perfect visual parity remain unverified. Screenshot inspection was limited by user activity/window capture, so no native screenshot is claimed as a completed visual check.

## Manual update

Repository: VykronHubOfficial/VykronHub-Loader. Branch: test/loader-panel250. Checkout: C:/Users/guilh/.codex/worktrees/loader-panel250/loader (Git-created checkout; desktop attachment tool returned Git is unavailable).

Sources: panel250-view.luau, cache147-client.luau, tools/build-panel250.py, plus inherited tools/build-cache147-preview.py and readiness249.luau. Entry: Panel250-Preview.lua. Run `python tools/build-panel250.py`; this regenerates the test-only Cache147-Loader.lua intermediate and the final Panel250-Loader.lua. Do not edit the generated loader by hand. Compile both final Lua files with `luau-compile.exe --null <file>`.

Run each Python test with luau.exe as the first argument. For panel250.py, supply the source checkout's tests/boot/ambiente.lua as argument two. For auth148.py, supply Panel250-Loader.lua as argument two. Test-only artifact/report copies are in C:/Users/guilh/Documents/ChatGPT/New project/outputs/Loader-Panel250-Test/.

## Loading and rollback

Public entry: https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/loader-panel250/Panel250-Preview.lua . The entry verifies loopback preview availability before retiring any existing Hub. This test currently requires the local CACHE147 service at 127.0.0.1:43147 on this PC, the real licensing API and the existing protected TEST247 runtime. It is not a public mobile rollout.

Hub preferences/continuity remain in the existing VykronHub/UIStartup247-test namespace, including the party leader already selected there. The real license key/device/session are never copied into that namespace or into a share code. Normal game-server effects are not isolated by the filesystem namespace. Ordinary teleport continuation still uses the official loader.

Rollback: run the existing UI247-Preview.lua entry on test/loader-cache147, or the unchanged official main loader. No active rollback is needed. The new appearance folder may remain for future test reuse. Source/runtime obfuscation stays Weak in the served licensed TEST247 artifact; this change does not replace or de-obfuscate it. Review this test before considering any active promotion.
