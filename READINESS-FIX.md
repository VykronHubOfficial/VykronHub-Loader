# Dungeon Blade · Vykron Hub — loader readiness fix

The access window could remain visible at OPENING after Dungeon Blade had already registered, attached and obtained a valid ready session. A late visibility update could reopen the access GUI. Readiness now keeps that GUI hidden only while the same registered runtime and valid session remain active. Stopped/expired sessions may still show the normal access error.

Registration also selects the runtime slot for the current game: __VykronHub for Arise and __VykronHubRuntime for other library games, avoiding an unrelated stale Arise handle. The visibility listener is removed when the controller stops.

Source and destination: VykronHubOfficial/VykronHub-Loader main, loader.lua. Existing link, catalog, license checks, keys and game runtimes are unchanged. Arise.lua is not generated or modified. This loader is separate from Dungeon Blade src/ and vykron-script-modular src/.

Validation: tests/ready-visibility.py (nine checks), tests/autoexecute143.py (23 checks), tests/ux141.py (17 checks), tests/progress140.py (25 checks), and Luau compilation. Tests cover late reopen, repeated attach, stopped-session visibility, runtime replacement, stale Arise handles and both runtime slots. The fix was also applied to the existing live Ace session: a deliberate late re-enable was hidden while the license and running Hub remained valid.

Manual update: edit loader.lua, run the four Python tests with the Luau interpreter as their argument, compile with luau-compile --null loader.lua, and publish loader.lua with the test and release manifest. Preserve the tracked CRLF line endings; use git -c core.whitespace=cr-at-eol diff --check. The generated loader/Auto Execute cache is refreshed by executing the ordinary loader; cached clients should rerun the loader after updating.

Rollback: restore loader.lua from bb96ea1d76d8fcb49c37382a74ec815de371cd0b. Preserve license.json, profiles and keys. Full reconnection/mobile checks were not repeated for this GUI-only fix.
