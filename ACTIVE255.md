# ARISE — ACTIVE255: retire stale loader continuation

## Confirmed cause
The protected Arise adapter rewrote VykronHub/AutoExecute.luau with its own multi-raid-2 helper. That helper resumed VykronHub/Loader.luau, while the updated official loader saved its current core under VykronHub/Profiles/Loader_7074860883.luau. The legacy generic file therefore remained executable after teleport. On the licensed live client, both files existed: the generic core was old and the per-game core was current.

## Change
- The runtime now queues the per-game helper and resumes the per-game licensed loader. It never reads the old generic loader for continuation or factory reset.
- Resume claims bind to player instance, game, JobId and origin game; duplicate callbacks cannot start another loader. Failed/missing/obsolete canonical caches remain retryable without falling back to the archive.
- The official LOADER-ACTIVE255 installer preserves previous generic Loader/AutoExecute payloads byte-for-byte in local VykronHub/Archive/, then verifies replacement redirects to the current per-game entries. Existing queued generic paths remain compatible.
- Archived code is not executed. Archive and redirect writes are read back; failures are explicit. Repeated migration does not duplicate identical backups.
- The per-game helper retains raid departure/return continuation when Auto Execute is off, together with existing house/guild routes.
- Saved keys, profiles, license/device checks, session authorization and Weak runtime protection remain in force. No backend change is required.

## Validation
Loader: 160 checks covering archival/redirects, idempotence/write failures, obsolete or missing cores, account/game isolation, raid continuation, normal Auto Execute, keys, device evidence, activation, cache integrity, panel and readiness.
Arise: 393 checks covering the real continuation wrapper, both raid wrappers, reset/Fast Click, input, Buy, isolated test namespace and protected mobile presentation. Source literal equivalence and licensed/protected compilation pass.
The existing Fast Click fixture now explicitly selects Vertical before its portrait styling assertions; the factory-reset fixture supplies the current per-game loader path.
A licensed Guih candidate run confirmed two old files archived and the generic loader replaced by its redirect; final public-entry verification is recorded in PUBLICACAO-ACTIVE255.json.
Physical mobile and an actual cross-server teleport remain unverified; transition behavior is simulated using the actual saved helpers.

## Manual update
Repositories/branch: VykronHubOfficial/vykron-script-modular, VykronHubOfficial/script.lua, VykronHubOfficial/VykronHub-Loader — main.
Source: build/wrappers/sufixo0.txt and src/core/factory-reset.lua; marker in src/core/panic-gate.lua.
Build runtime: python tools/build.py --compile <luau-compile.exe>; python tools/protect-winter205.py <luau-compile.exe>. Publish dist/script-ofuscado.lua as runtime Arise.lua.
Build loader: python tools/build-active252.py (maintained generator name) creates the official loader.lua and stable test core path dist/loader-active252-core.lua, both with revision255. continuity255.luau owns archive/redirect migration.
Install once using the unchanged official loadstring. Verify LOADER-ACTIVE255, runtime ACTIVE255, a valid license, current per-game cache, archived old files and successful execution through the generic compatibility path.
Rollback via new revert commits, preserving later changes. Previous source main: 4f979be1faee39d782ad2bb5c52d72974c09a85d; runtime: ACTIVE254 publication (027bdb3); loader: bb5cee7f865300baa2d480eb0e80dc7713e4e30c. Keep redirect compatibility if rolling back only the hub; never execute an archived obsolete loader to bypass authorization.
