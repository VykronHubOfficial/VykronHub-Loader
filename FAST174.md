# Arise Crossover — Loader Fast174 (test only)

The authenticated test runtime now uses the same native-first SHA256 verifier as chunk delivery. Previously test startup always called the portable Lua verifier, adding4.14s on Supera for2959249bytes while the native provider took0.0017s. Downloads measured1.23s and compilation0.018s in that account; these isolated measurements do not represent a universal total startup time.

Each opening tries the available native hash providers first, validating their known SHA256 vector and the full expected digest. A failed/incorrect/stalled provider gives way to the next; duplicate function aliases are tried once, each native attempt is bounded to2s, then portable verification remains the final fallback. A prior portable fallback never forces the next opening onto the slow path.

Existing network policy stays direct-first with a bounded request, then authenticated chunk delivery after eligible transport failure. License rejection, cancellation and rate limiting do not become alternate authorization routes. License validation/renewal and the protected Arise.lua are unchanged.

New /startup/test-integrity diagnostics report actual hash method and elapsed time. Verification completes before compilation/execution, and a mismatching digest remains rejected.

Source: VykronHubOfficial/VykronHub-Loader, branch test/loader-fast-174, loader.lua. Publication: only loader-auth-arise-166.lua and metadata on test-arise-166; loader-arise-166.lua pins the verified bundle. Active main and key server remain untouched. No runtime protection rebuild is needed: Arise.lua keeps TEST173's bytes/hash.

Validation: fast17410,startup1668 plus static guards,ux14117,quiet integrity25 checks; visible integrity and bootstrap checks included at delivery. Both outer/inner loader compile. Test covers native success, next provider after failure, stalled/duplicate aliases, portable fallback, cancellation, mismatching payload and returning to fast mode after a prior fallback.

Manual check: open the stable test entry; confirm license success and /startup/test-integrity verified via native method; confirm the same protected runtime starts. Portable providers must remain available on executors without native hashing. Physical Android/Delta remains a validation gap.

Rollback: restore loader-auth-arise-166.lua from verified TEST173 bundle3b0786fbc7c24059ebbb3fc9d9f62e03fc4e11b9 and repin via new commits, preserving account settings.
