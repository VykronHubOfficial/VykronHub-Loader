# Vykron Hub — quiet loader startup

After a successful registered startup for a saved key and game, later executions keep the access panel hidden throughout online activation, download/cache validation, module loading and final interface presentation. Previously only the initial visibility honored the confirmed-key preference; later launch, download and attach callbacks reopened the panel.

First startup without a confirmed saved key stays visible. A missing/different key or different game does not inherit another game's confirmation. A terminal error displays the panel, reason, retry and diagnostics; progress remains visible while retrying after that error. Temporary background transport retries do not flash the panel. The feature changes presentation only; every startup still validates with the server and follows the existing session, device, cache integrity and continuation rules.

## Manual update

Repository: `VykronHubOfficial/VykronHub-Loader`. Branch `release/loader-active273`, promoted to `main`. Edit `tools/build-active252.py`; generate official `loader.lua` and the local `dist/loader-active252-core.lua` with `python tools/build-active252.py`. The presentation marker is `LOADER-QUIET273`; the existing protocol/version marker `LOADER-ACTIVE255` remains unchanged for interoperability.

Validation: reproducible generation, official installer and inner core compiled at optimization levels 0/1/2, 139 checks across quiet/error/retry behavior, online activation, readiness, continuity, raid resume, saved keys, cache progress and device-access handling. Exact commands/results and output hash are in the owner's local `outputs/Loader-Quiet273/TESTS.json` and `MANIFEST.json`.

Artifact: `loader.lua`, 125,873 bytes with canonical LF newlines, SHA256 `360565dfb7987e8d8a95e325ef9a8877021c05ddbfd38cde52f2084e94d06f59`. The generator writes LF explicitly so local and GitHub bytes agree. Use the official main entry; it updates the canonical per-game loader/Auto Execute files and retains the existing verified redirects for legacy paths. No production runtime or key data is published in this repository.

Verification: execute the official loader with an already confirmed key and inspect that no enabled access-panel transition occurs before the protected runtime is presented. First-run and terminal-error visibility are exercised against the generated source in `tests/quiet273.py`. Reexecuting after a terminal error keeps retry visible. No real license/network failure was deliberately forced on the live account.

Rollback: restore `loader.lua` from source commit `8f21b1e0d2355a354b7bfdbfd5e6f952f561548f` (local `Rollback-Loader-ACTIVE255.lua`), and revert the generator change in a normal commit. Reexecute the official entry to update the canonical local core. Do not delete saved keys or profiles. Retain current production notes QUIET273/ACTIVE255/ACTIVE252; test notes are separate documentation.

Gaps: physical Android/iOS and prolonged teleport/reconnect coverage remain unverified. The successful startup confirmation is a local display preference, never an authorization grant.
