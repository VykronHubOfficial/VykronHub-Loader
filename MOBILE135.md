# LOADER-MOBILE-135

Test candidate based on main a88d6d5. Loader only; no runtime, license policy or server changes.

Identification tries each distinct HTTP function for up to 12 seconds, with a 40-second attempt budget. Only read-only /v1/jogo may fail over after a stalled call. Activation never starts a concurrent replacement after timeout. HTTP denials stop failover. Wait budgets use task.wait duration even if os.clock freezes. Native calls also receive Timeout.

Errors restore the retry button and show a red message with error code, route, transport and HTTP status. English is default, Portuguese remains selectable. Diagnostics exclude request payloads; unexpected launch errors redact key/session/device.

Validation: outer and embedded loader compiled; 34 mocked locale/network checks passed, including frozen clock, blocked client, alternate success, cancellation, stale reply, denial, rate limit and malformed response. Authentication Policy and Controller remain byte-equivalent to the base. Regression snapshot: luau tests/loader-mobile135.luau.

Pending: affected physical Android/Delta device. Cannot recover if an executor freezes the entire Lua scheduler. No claim of reproducing the screenshot failure.

Publication: copy loader.lua as loader-mobile-test.lua on test-quests. Do not replace main until approval. No Arise.lua build or obfuscation necessary. This loader installs local VykronHub/Loader.luau and AutoExecute.luau normally and loads the currently licensed runtime. Rollback: execute the normal main loader again; do not delete user profiles/license files.
