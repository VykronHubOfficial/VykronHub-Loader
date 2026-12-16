# Device access block support

Review branch: `test/access-block-v1` in `VykronHubOfficial/VykronHub-Loader`.
The companion licensing changes are on the same branch in `VykronHubOfficial/key-server`.

`loader.lua` now sends available executor HWID and Roblox installation client ID in the existing HTTPS activation request. The random local device file, saved key behavior and license binding epoch remain intact. Raw device evidence is not written or logged by this change. The licensing service stores only HMACs.

`ACESSO_BLOQUEADO` and `ATUALIZE_LOADER` are terminal errors: stop instead of repeatedly reauthenticating. The existing controller shuts down the licensed runtime on a terminal renewal result.

The entry file embeds the runtime source, so deploy the whole `loader.lua`. There is no additional generated Lua destination or change to game-runtime obfuscation.

## Validation

```sh
python tests/device_access.py /path/to/luau
python tests/key_store144.py /path/to/luau
python tests/official_entry233.py /path/to/luau
```

The first check compiles the entry, embedded runtime and synthetic fixture; it checks available/unavailable evidence, oversized values and terminal error handling. The other checks cover saved keys and the production namespace.

For staging, use the test branch's loader URL. It still points at the existing licensing API; publishing this branch alone does not install Discord commands or enable server-side device enforcement.

Roll out the companion server first in compatibility mode, then this official loader, verify PC/mobile evidence, then enable `LICENSE_REQUIRE_DEVICE_EVIDENCE=true` on the service. Legacy or unsupported clients will receive an update-required error after enforcement is enabled. Client-controlled identifiers can be spoofed: this is durable access control, not unforgeable hardware attestation.

Keep the previous entry commit for rollback. Preserve license data and `DEVICE_PEPPER`. The server repository's `ACCESS-BLOCKS.md` documents command authorization, migration, auditing and rollback consequences. Live command registration, physical mobile support and production deployment remain unverified in this delivery.
