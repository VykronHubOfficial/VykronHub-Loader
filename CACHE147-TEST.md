# Arise Cache147 — test first

Branch `test/loader-cache147`; official `loader.lua` and production main are unchanged.

`cache147-client.luau` receives a new authorized manifest for every opening, verifies a stable canonical payload hash and reuses matching protected source. It validates the unique delivery ID's format and builds the same tracing prefix before returning the source. The cache contains no execution-specific delivery ID. Corruption or an update causes a new download; a denied license stops before cache access can grant execution.

## Run on the test PC

Start the companion key-server repository's loopback preview first. It validates sessions against the actual license service. Then execute:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/loader-cache147/Cache147-Loader.lua",false))()
```

The preview opens the currently selected protected ACTIVE246 artifact, keeps the existing canonical device/key and uses `VykronHub/Cache147-test/` for runtime cache and diagnostics. It executes only the inner loader, so it does not replace the official saved `Profiles/Loader_<game>.luau` installer. Normal subsequent launches/teleports continue through the official loader. Existing hub settings are preserved; this is a loader experiment, not a new gameplay build.

For a download/integrity benchmark with an already valid hub, without executing or replacing it:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/loader-cache147/Cache147-Benchmark.lua",false))()
```

Optional `getgenv().__VykronCache147ForceCold=true` forces the next preview opening to skip its cache index once. It does not delete profiles, keys or cache files.

## Rebuild and test

```sh
python tools/build-cache147-preview.py
python tests/cache147.py /path/to/luau.exe
luau-compile --null Cache147-Loader.lua Cache147-Benchmark.lua
```

Generated files are the two preview Lua entries; `cache147-client.luau` is the shared client policy. The generator embeds the current licensed loader's session/controller logic. Benchmark SHA256 helpers are retained from the official loader, including known-vector verification for native crypto and the portable fallback. No game runtime or obfuscation preset is changed.

The first local transfer/integrity benchmark on Guih measured 397 ms cold (3662423 bytes) and 103 ms warm (zero source bytes), with a fresh trace. These are loopback preview measurements, not a production or mobile speed guarantee. Timing correction: Controller:attach is an early connection callback, not completed UI readiness. The preview now records controller-attached separately and waits for final presentation readiness. Further results are recorded in the local release report.

Rollback: stop the temporary preview process and reexecute the official main loader. No key reset or profile migration is needed. Physical Android/iOS, remote preview routing, production fallback compatibility and prolonged gameplay remain unverified.

## Auth148 follow-up

The generated Arise-only preview now activates directly instead of requesting game discovery first. The requested universe is still sent to the licensing service, and only a valid protocol-2 Arise activation response can proceed. Rejection, wrong hub, missing hub, failed acceptance and failed saved-key persistence remain terminal. The official multi-game loader is unchanged.

New granular timing splits initial UI, device setup, native readiness, discovery, device identity, activation, transfer, compilation and runtime initialization. Tests: `python tests/auth148.py <luau.exe>` adds seven checks over the actual generated activation prefix.

The historical controller-attach baseline measured 4,928 ms, including discovery 219 ms and activation 1,798 ms. The direct-activation preview measured 4,650 ms to that early callback, discovery zero and activation 1,753 ms; both used the production authorization service and a warm loopback payload cache. These historical figures exclude remaining presentation work and are not full-opening times or a controlled speed guarantee. The staged backend persistence optimization remains fixture-tested and has not been deployed; its benefit is not included in those live numbers.

## Final presentation readiness / cooperative UI refinement

The test runtime now stamps presentedAt248 after both layouts are built, the requested layout is applied and the visible UI is refreshed. readiness249.luau is embedded by tools/build-cache147-preview.py; it observes that stamp without blocking attachment. Another launch, a replaced Hub or timeout cancels the measurement. Older builds without the stamp use explicit poll-50ms precision. Nine observer checks supplement the existing seven activation and nine cache checks. No authentication, key-storage or device-block checks were removed.

UI247-Preview.lua is the public opt-in entry on this branch. It still requires the existing loopback preview on this PC and a valid real license. The runtime repository is private; its raw entry URL must not be given as a public loadstring. Source and runtime test branches remain test/ui-startup247. The corresponding source report is docs/UI-STARTUP247-TEST.md in VykronHubOfficial/vykron-script-modular.

Final-stamp samples measured 7761 ms (5067 ms runtime), 9016 ms (5728 ms runtime) and 7382 ms (4769 ms runtime). A separate original TEST247 comparison using the corrected observer measured 7160 ms / 4691 ms runtime with poll-50ms precision. These sparse, variable samples do not establish total startup acceleration; the cooperative change targets shorter blocking intervals. Tests on a physical phone and longer sessions remain open. All main branches and production services remain unchanged.
