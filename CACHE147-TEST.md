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

The first local transfer/integrity benchmark on Guih measured 397 ms cold (3662423 bytes) and 103 ms warm (zero source bytes), with a fresh trace. These are loopback preview measurements, not a production or mobile speed guarantee. Full-opening timing is recorded inside the controller's readiness transition, rather than inferred from a later poll. Further results are recorded in the local release report.

Rollback: stop the temporary preview process and reexecute the official main loader. No key reset or profile migration is needed. Physical Android/iOS, remote preview routing, production fallback compatibility and prolonged gameplay remain unverified.
