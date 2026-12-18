# Arise TEST259 — Strong policies, no Native258

Test only; production main is unchanged. Six policy modules use Strong. The remaining core uses Minify, and licensed adapters retain Weak. The expensive Native258 layer is not used. The 5,390,136-byte package is 55.172% smaller than TEST258; no physical-phone performance claim is made.

The runtime package stays private. Privately provision `VykronHub/Strong259-test/Arise.lua` in the executor workspace before running this entry. Guih's local Potassium workspace is provisioned. Real key authorization, device checks, renewal and hub binding are handled by the pinned official loader. The test scopes runtime preferences to its own folder; official key handling is unchanged. Another machine needs private provisioning.

```lua
-- Luau · local Arise TEST259 · genuine official authorization required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-strong259/loader-strong259-test.lua",false))()
```

Rollback: close this test and execute the official loader to return to ACTIVE257. TEST258/audit history is retained. Captured VM packages can still be reused; this release removes overhead, not the fundamental ability to capture client-side code. Real mobile hardware, prolonged gameplay and teleport continuation remain unverified.

Validation: `tests/strong259_entry_test.py <luau.exe>` and `tests/strong259_entry_boot_test.py <luau.exe> ../vykron-script-modular`. Build documentation is in source `docs/PROTECTION259-TEST.md`.
