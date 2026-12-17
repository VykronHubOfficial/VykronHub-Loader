# TEST166 — device identity compatibility

The authentication helper pinned by loader-arise-166.lua did not send identidade in /v1/ativar. Production now requires device evidence, so even an executor with working gethwid and installation ID received HTTP 426 ATUALIZE_LOADER.

loader-auth-arise-166.lua now sends the same evidence contract as the official loader. It tries HWID providers independently, preserves the installation ID fallback and treats access-block/update errors as terminal. Diagnostics identify this auth revision as LOADER-TEST166-DEVICE1. An executor that supplies no compatible identifier remains denied; license validation and permaban enforcement are not relaxed.

The TEST166 entry must use the new auth helper revision while preserving the existing pinned game runtime and test launcher. Reexecute the public test entry to replace VykronHub/Tests/Auth-arise-166.lua; a previously saved launcher alone still reads its old cached auth file.

Validation: python tests/test166_device_identity.py <luau.exe> compiles the actual helper and tests nine provider, fallback, invalid-value and terminal-error cases. Real Guih provider availability was verified without printing identifiers. A complete mobile execution remains unverified.

This change targets VykronHubOfficial/VykronHub-Loader, test-arise-166 only. It does not modify main, production Arise.lua, user preferences or license data. For rollback restore only this helper/entry from the previous test-branch commit; that old helper will again be incompatible with strict device evidence.
