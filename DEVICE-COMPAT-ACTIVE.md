# Official loader — DEVICE-COMPAT-1

Promotes the device-provider fallback validated in TEST166 to VykronHubOfficial/VykronHub-Loader/main. The official loader already sent device evidence; this change prevents a throwing/non-function gethwid stub from hiding another available provider. Executor/environment HWID getters are tried independently, followed by Roblox installation ID. Missing identification remains denied by the license server.

ATUALIZE_LOADER now explains executor identification compatibility. Copied diagnostics preserve LOADER-UX-141 and add loaderRevision=DEVICE-COMPAT-1 plus boolean deviceIdentity.hwid/clientId. Raw identifiers, keys, sessions and request bodies are not included.

Files: loader.lua and tests/device_access.py. The entry embeds the licensed runtime; deploy the entire loader.lua, no generated game artifact. The game runtime, Weak obfuscation, license server, device policy and saved user settings are unchanged.

Validation: python tests/device_access.py <luau.exe> (13 checks plus entry/runtime/fixture compilation); key_store144.py (27), official_entry233.py (6), ux141.py (6). Total 52 checks. Known values are synthetic. Physical mobile and executors lacking every compatible provider remain unverified/unsupported under strict identity policy.

Manual update: fetch main and reexecute the official public loader; this refreshes locally saved loader and Auto Execute files. The pinned TEST166 entry has its own separate correction on test-arise-166. Rollback only loader.lua to 123d347a61cf2ac0e96708437596766051324470 in a new commit, without changing keys, profiles or backend blocks. The older official collector can again miss valid alternative providers.
