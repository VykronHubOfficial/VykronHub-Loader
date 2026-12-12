# Arise — Vykron Hub TEST206

Gauntlet and Island Rifts now use the compact black mode panel introduced for Blizzard. Both appear in the same position above automation, including responsive layouts. Gauntlet retains its native level/replay selectors and complete cards/pacts submenu; its overview has artwork, three stat tiles, Auto Max and short status. Rifts retains checkpoints, start/end targets, fixed/multiple-island selection and route progress, with compact controls and status. Existing handlers and saved mode settings remain authoritative.

Auto Max uses green for ON and red for OFF in Blizzard and Gauntlet, preserving those colors across themes. Blizzard buttons render only an explicit child caption; their button text stays empty so the angular skin cannot paint a second copy. The obsolete full-size emoji layer is removed from Gauntlet's cards button.

Blizzard progression accepts a genuine valid result advertising a higher NextLevel while Auto Dungeon and Auto Replay own the selected mode. The controller locates the armed native WinterResult NEXT callback by the replicated mode, valid result deadline and live NEXT level caption, and waits for the native two-second result opening period before activating the complete native button event, including its result-screen cleanup. Calling only the Reset callback was observed to repeat the previous level. Auto Gear Tomes holds new uses while inside Blizzard, retaining its enabled preference and settling existing receipts. This avoids changing equipped-item stats during the measured run. The Hub temporarily owns Blizzard repetition exclusively, journaling native AFK master OFF to prevent its previous-level repeat from winning the race. Invalid/lost runs can use the actual PLAY AGAIN result button without treating them as advancement. One activation is allowed per result; native Reseted clears it. Party leadership/readiness, panic, pause, mode ownership, expiration and invalid/Void results remain guards. The controller never invents an unlocked level or removes a native validity check.

## Repositories, build and manual update

- Private source: `VykronHubOfficial/vykron-script-modular`, branch `test/mode-panels-206`, worktree `work/modepanels206`. The modular `src/` tree is separate from historical `script.lua` archives.
- Public test distribution: `VykronHubOfficial/VykronHub-Loader`, branch `test-arise-166`. Generated `dist/script-ofuscado.lua` is copied exactly to `Arise.lua`, with manifest `RELEASE-2.0-TEST166.json`; the test entry is pinned to an immutable verified bundle.
- Build the licensed source with `python -X utf8 tools/build.py --compile <luau-compile.exe>`, then `python -X utf8 tools/protect-winter205.py <luau-compile.exe>`. The protector's historical filename is retained: it verifies evaluated source-literal equivalence and applies the existing Weak preset. Source destination is `dist/script.lua`; protected destination is `dist/script-ofuscado.lua`. Do not distribute an unlicensed `--teste` file.
- Verify with `python -X utf8 tools/verify-modepanels206.py --previous-proof <TEST205 TESTS.json> --output <TEST206 TESTS.json>`, plus public `tests/bootstrap166.py`, entry compilation and immutable byte/size/SHA256 checks. Exact commits and results are in `RELEASE206.json`.
- Close the prior Hub and execute the immutable loadstring in `Loadstring-Test206.txt`. Existing profiles remain in use. Select Gauntlet, Island Rifts or Blizzard under Dungeon; enable Auto Dungeon and Auto Replay for Blizzard advancement. A selected starting level remains a starting preference, independent of the current live level.
- Active Arise204, private source main, production loader, license validation and unrelated games are not changed by test publication. A later active promotion must use the exact verified test artifact and preserve concurrent updates.

## Validation and limits

Automated checks cover the compact panels, position, independent settings, selector actions, single caption layers, green/red Auto Max, native NEXT callback selection, guards and replay deduplication, previous Gauntlet/Rift behavior and prior regressions. Real game results distinguish an offered NextLevel, a sent activation and a confirmed new WinterLevel. Void results observed during investigation included `potions` and `equipped items`; these are native invalid-run decisions and must not be reported as successful advancement.

Physical mobile input, prolonged sessions and four-player coordinated Blizzard advancement require further live checks. Native NEXT activation requires executor support for signal activation; if unavailable or the native control is hidden/expired, it waits rather than firing an unrelated callback. Winter side-file preferences remain outside settings-share export. Exact completed live observations and remaining gaps are recorded in RELEASE206.json and accompanying LIVE files.

## Rollback

Previous verified TEST205 entry: `https://raw.githubusercontent.com/VykronHubOfficial/VykronHub-Loader/ab35d8e0dfff1650e234b26aea2cebb6466a2c16/loader-arise-166.lua`. Close the Hub while connected so native setting leases can restore, then run that immutable entry. Keep account-specific winter journal files until restoration finishes. To republish a rollback, use a new commit limited to Arise runtime/metadata and repin the test entry. Do not rewrite shared history or revert other games.

Live investigation confirmed full native-button advancement 5→6 and 21→26 in the same arena. The protected UI showed empty button text plus one explicit caption, no legacy cards emoji, green Auto Max and the Gear Tome hold message with the saved preference still ON. Final immutable-loader startup and new-runtime progression are verified after publication and recorded in RELEASE206.json.

The exclusive-repeat live check confirmed 39→40 and 40→45 with native AFK master OFF while Hub Auto Replay stayed ON. The mode preserves and restores the prior native preference through its journal.
