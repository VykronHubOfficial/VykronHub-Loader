# Arise TEST267 - Auto Execute continuity fix 2

The executor had a complete licensed R15 artifact5528781 bytes locally, but no running hub/session after teleport. Its saved Hub.luau still fetched a version-specific entry. An older queued/version-cached entry can compare that current artifact against an obsolete size/marker and throw Incomplete TEST267 download before authorization/startup.

## Change

- loader-modes267-test.lua remains the canonical entry and retains the exact R15 size/marker/license checks. Genuine official authorization/controller, preference isolation and private runtime remain unchanged.
- All17 historical versioned test URLs now forward once to the canonical test entry. Original18 entry snapshots and previous standalone helper are preserved under archive/Arise-Test267-Entries/pre-continuity2/.
- Saved Hub.luau points at the canonical entry and evaluates a timestamp query on each resume, rather than caching a version-specific URL. Native licensed boot cannot replace it with the production bootstrap.
- Both helper copies use test-modes267-autoexec2, replacing an older same-job continuity owner. Resume reads the saved Auto Execute switch, validates the user/game/job and deduplicates queued resumes. OFF does not resume.
- A genuinely mismatched private artifact remains blocked, now with an expected/local byte diagnostic. It is not executed and no alternate license path is used.

## Validation

Passed actual entry14, legacy compatibility68 across17 URLs, isolated queue/resume16, genuine protected entry boot21 and preference import13. Includes cache-key refresh on each saved-bootstrap execution, no direct stale artifact validation in aliases, no wrong-game fetch, invalid/expired license rejection, genuine incomplete-artifact rejection, production profile isolation and Auto Execute OFF behavior. Embedded and standalone helper text matched. Runtime artifact unchanged: VYKRON-ARISE-FORGE-TEST267-R15,5528781 bytes,SHA256 c760172f4e88a6590224970df0bab0a640443959666acbb25de178e2fc5bd53a. Live outcome follows in local audit; a physical automatic teleport cycle is separate from same-job re-entry.

## Manual update

Repository VykronHubOfficial/VykronHub-Loader, branch test/arise-modes267. Changed sources: canonical loader,17 compatibility aliases, autoexecute-modes267-test.luau and focused tests. No runtime rebuild or obfuscation change is required. Source repository37d4e105adf03b20b98793dec5f09876312c2055 and private runtime2b2ea7c6cb0b08c2e62410602b7218ca51b43d51 stay unchanged. Active main remains ACTIVE265 in all repositories.

Run tests/modes267_entry_test.py, modes267_continuity2_test.py, modes267_autoexecute_test.py, modes267_profile_import_test.py with luau.exe, and modes267_entry_boot_test.py <luau> <source-root>. Publish loader test branch only. Compare raw canonical and historical aliases against their committed blobs. Check main refs and private runtime SHA256. Run the canonical loader once on the client to replace its saved Hub.luau/AutoExecute.luau and same-job queue owner. Do not delete preferences or the valid runtime.

Stable entry:
```lua
-- Luau - isolated Arise test - genuine authorization required
loadstring(game:HttpGet("https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/test/arise-modes267/loader-modes267-test.lua?resume="..tostring(os.time()),false))()
```

Rollback loader fix by reverting its commit on the test branch; prior loader HEAD7a897bbdd9a12a40aa196ae20ab81eac9de59c30. Restore the pre-fix matching bootstrap/helper if reverting. For an older runtime rollback, revert the compatibility routing first and then use its matching original versioned entry and private payload; compatibility URLs now intentionally track the latest test runtime. No active deployment or history rewrite.
