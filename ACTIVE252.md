# ARISE — Vykron Hub ACTIVE252

## Release scope
- Split loader panel with PT/EN, visible key state, measured download progress and narrow-screen layout.
- Yellow notices for waits/retries; red for errors requiring action.
- Canonical runtime cache: every open still obtains online license/device authorization and a fresh delivery receipt. Cached source is checked by byte count and SHA-256.
- Full-source download first, authenticated chunk fallback on transient transfer failure. Other games retain their existing delivery flow.
- Cooperative initial UI work and final presentation readiness for both Arise layouts.
- Party251 ownership/recovery: preserve active teams/runs; reconcile only an acknowledged, own, sole-member old lobby when the selected destination is ready. Verified settings readback.

## Validation before publication
- Arise direct and protected-runtime fixtures: 859 checks passed.
- Loader: 127 checks passed; installer and embedded core compile with Luau.
- Backend: 11 Node test groups passed, including real HTTP session, receipt, device, revocation and activation persistence checks.
- Physical mobile input and a complete multi-account party handoff while the native schedule is open remain unverified.
- Startup checkpoint gaps improved in the staging observations; these do not establish an FPS or total-startup-time guarantee.
- Production cold/warm cache and official-loader checks are recorded separately after deployment.

## Manual update
Repositories / branch: VykronHubOfficial/vykron-script-modular, VykronHubOfficial/script.lua, VykronHubOfficial/VykronHub-Loader and VykronHubOfficial/key-server, branch main.
1. Source: src/ plus build/ordem.txt and existing licensed build/wrappers. Run python tools/build.py --compile <luau-compile.exe>, then python tools/protect-winter205.py <luau-compile.exe>.
2. Generated Arise: copy dist/script-ofuscado.lua to script.lua repository Arise.lua. Keep the current Weak protection and licensed wrapper.
3. Loader: python tools/build-active252.py creates loader.lua and dist/loader-active252-core.lua from the frozen official base and reviewed panel/cache modules. Compile both. Publish loader.lua only after backend/runtime validation.
4. Backend: cache-production252.cjs integrates the canonical protocol with the existing session/device/audit checks. Existing delivery endpoints remain available.
5. Verify protected runtime marker ACTIVE252, online valid license, final UI readiness, a cold download and a warm verified cache with downloadedBytes=0. Run the unchanged official loadstring.
6. Rollback via a new revert commit for the affected release, preserving later changes. Recorded pre-release main heads: source b6fdda78f1b4c1899199a6d1839b1db86be858d1; runtime e2bd7ee2d33060b75410d0d16b7b4cf45ebc5247; loader 093ee72c6694c1e407af17289a420f23865c5692; backend 0b5f12a97a61a93fd4edd507cfe21830e27c2be6.
