# UI-test TEST285 — activation compatibility fix

The reported network trace reached /v1/jogo with HTTP 200, then /v1/ativar returned HTTP 426 / ATUALIZE_LOADER. The legacy UI-test authenticator lacked the identidade activation field already present in the current official loader.

auth-ui-test.lua now uses the same native licenseIdentity function as VykronHub-Loader/main at 4b371e848d537bee9672fef5a8e93b4f02c8b28b. Supported native providers are tried independently and values are validated before submission to the existing license API. Missing evidence is not fabricated. The original device.txt binding is unchanged. Raw native identity is not written to files or included in diagnostic logs. The diagnostic version is LOADER-UI-TEST285-AUTH1.

ATUALIZE_LOADER and ACESSO_BLOQUEADO have clear PT/EN messages and remain terminal server rejections. License validation, key binding rules, recovery proofs, deadlines and authorization checks are not disabled. No server or active loader changes are included. Arise.lua remains the exact same licensed TEST285 visual-catalog artifact.

Validation: tests/ui-auth285.py passed 23 offline native-provider, fallback, input validation and terminal-rejection checks. tests/bootstrap-forge001.py passed 19 start/resume/authentication checks. auth-ui-test.lua compiled. No real key, HWID or client ID was used in those fixtures. Actual successful activation on the affected executor has not been observed.

Reexecute the original test loader to refresh cached Auth-arise-166.lua and launch files. Its entry pins the immutable package containing this fix. No key reset or file deletion is needed. If the executor exposes no supported native identity, the server can still reject it; the updated message explains the compatibility requirement.

Repository: VykronHubOfficial/VykronHub-Loader, branch test/ui-forge-001. Changed owners: auth-ui-test.lua, RELEASE-UI-TEST285.json, loader-ui-test.lua, this document and tests/ui-auth285.py. Rollback: restore these files from b298fa060c0d557bf421567fa330fa120a61db61 by a normal commit to the test branch. That rollback reinstates the legacy incompatibility. Main, the regular test branch, other games and the key server are unchanged.
