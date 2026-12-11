# Auto Execute 143 · isolated game caches and resume contexts

The shared VykronHub/AutoExecute.luau file could be replaced by an unrelated game's local test launcher. Anime Sky then queued that launcher, so its hub did not resume. The multi-1 bootstrap also returned an existing session before processing resume, and used JobId alone to deduplicate launches, which did not cover rejoining the same server with a new player object.

The public link remains loader.lua. It now saves authenticated loader and Auto Execute helpers under VykronHub/Profiles/Loader_<universe>.luau and AutoExecute_<universe>.luau. Queue entries reference the isolated game helper. Legacy shared loader/helper files are left intact. Normal runtime licensing and the server catalog continue to control game resolution and delivery.

multi-2 sessions identify the player object and JobId, process resume even when reusing a session, deduplicate repeated resumes, and retry missing loader caches. Queue errors are explicit; Controller:setAutoExecute no longer reports success for an unarmed queue. Account and profile checks remain; each resume runs the authenticated loader.

Validation: 23 Auto Execute context/cache checks; 17 runtime download and UI checks; 25 chunk integrity checks; outer and inner loader compilation. Live preview opened licensed Anime Sky TEST007 in English, queued the isolated helper and retained the unrelated legacy 176-byte Arise test helper unchanged.

Update: edit loader.lua; run tests/autoexecute143.py, tests/ux141.py and tests/progress140.py with the Luau executable path. Publish a test branch, validate the authenticated flow, then main. No script obfuscation or license guard is removed. Rollback by reverting the loader correction; keep license records and per-game profiles. Old bootstrap cache files can remain.

A live place teleport resumed licensed Anime Sky TEST007, English, 500x820, V size 52, with no sampled runtime errors. The next teleport queue was armed, the session used the current player object, and the unrelated shared Arise helper remained 176 bytes. The final context regression also checks deduplication after controller replacement.
