# Arise TEST260 — finish current run

Private local test for priority finish behavior. Fixes premature Trial/wave exits caused by stale finite-dungeon completion, protects the shared exit path during a pending finish-policy handoff and keeps native castle advancement running until completion. Interrupted handoffs, normal finite completion and existing key protections remain separate.

The protected licensed package stays private: 5,375,824 bytes, SHA-256 `163e64230c19ab4b651837c59fdefe1c29d1aee16c956cdebc2aa7549f40e090`. Privately provision executor path `VykronHub/Finish260-test/Arise.lua`; Guih's local Potassium workspace is provisioned. The entry runs official authorization/session/device checks and isolates test runtime preferences. Another machine requires private provisioning.

```lua
-- Luau · Arise TEST260 · genuine official license and local package required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-finish260/loader-priority-finish260-test.lua",false))()
```

Tests: `tests/finish260_entry_test.py <luau.exe>` and `tests/finish260_entry_boot_test.py <luau.exe> ../vykron-script-modular`. Source details: `docs/PRIORITY-FINISH260-TEST.md`. The exact live interruption scenario and physical mobile have not been validated. Production main remains ACTIVE259. Close this test and execute the official loader to return to production.
