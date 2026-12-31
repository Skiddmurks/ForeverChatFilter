# Changelog

## 1.2.0 - 2026-12-31
- **Integrated Chat-Box Blocked Counter:** Compact `FF: X` pill anchored neatly next to the chat frame tabs (left-click opens **Blocked Log**, right-click pauses/resumes, toggle with Settings checkbox or `/ff counter`). Parented to `UIParent` for zero Blizzard chat frame taint.
- **Exclusion (`-`) Terms in Rules:** Combine `+` AND terms with whitespace-bounded ` - ` exclusions (e.g. `wts + boost - free`, `lfm + strat - live`), while keeping hyphenated words like `semi-hardcore` intact.
- **Watchlist Power-Ups:** Fade-out on-screen alert banner (with hover pause & one-click `Whisper`), `Whisper` button + full tooltips on Recent Watch Alerts rows, built-in alert sound picker (`Tell`, `Map Ping`, `Ready Check`, `Raid Warning`, `Auction`) with `Test` button, and optional dungeon/raid quiet mode.
- **Right-Click Chat Name Soft-Mute:** Uses WoW Forever (`16001`) `Menu.ModifyMenu` to add **ForeverFilter → Soft-Mute (30m) / Permanent / Unmute** on player names directly in chat.
- **Extra Anti-Spam Guards:** Optional sender burst rate-limiter (catches rotating macros), link-wall blocker (`4+` hyperlinks), and decorative symbol-wall blocker.
- **Search, Steppers & Top Stats:** Live search bars in **Keywords** and **Blocked Log**, one-click `Test` button on Blocked Log rows, tunable Settings steppers (`Dup`, `Icons`, `Burst`, `Mute`), and Top Rules / Top Spammers in hover tooltips.
- **Branding:** Configured author (`skiddmurks`), website (`https://skiddmurks.github.io/ForeverFilter/`), and Buy Me a Coffee (`https://buymeacoffee.com/foreverfilter`).

## 1.1.0 - 2026-12-30
- **AND / Combo Rules (`+`):** Match multiple required terms in one rule (e.g. `wts + stockades`, `lfm + brd`).
- **Per-Channel Targeting:** Filter `ALL` public channels, `ONLY` listed channels, or `EXCLUDE` listed channels (e.g. `trade, services, lookingforgroup, world`).
- **Watchlist Alerts (Reverse Filter):** Highlighted chat alert + optional sound when allowed chat matches words or `+` combos, with its own tab, hit counters, and recent alerts log.
- **Soft-Mute List & Auto-Mute:** Silence spammers without using Blizzard's 50-slot Ignore cap, with optional timed mutes (`Perm`, `30m`, `2h`, `24h`) and auto-mute after 3 blocked messages.
- **Smarter Anti-Spam:** Upgraded anti-obfuscation for leetspeak (`b00st`, `g0ld`) and stretched letters (`booooost`), fuzzy duplicate detection (ignores trailing numbers/punctuation), optional raid-icon spam filter (`3+` icons), and optional ALL-CAPS spam filter.
- **Expanded Sender Protection:** Protects Battle.net friends and Party/Raid members alongside yourself, character friends, and guildmates.
- **Rule Quality of Life:** Per-rule `ON/OFF` toggle, hit counters, quick `Mute` and `Off` buttons on Blocked Log rows, full-message hover tooltips, and 3 new Forever presets (`+GDKP`, `+Layers`, `+Services`).
- **Import / Export:** Copy/paste rules (merge or replace) via the new zero-XML-template scrollable dialog, `/ff export`, or `/ff import`.
- **Floating Badge Button:** Draggable live blocked-counter badge (left-click open, right-click pause/resume, toggle with `/ff badge`).

## 1.0.0 - 2026-12-29
- Initial release for **World of Warcraft: Forever** (`Interface: 16001`).
- Zero-XML-template custom keyword chat spam filter built for the modern 12.0/Camelot engine.
- Uses `ChatFrameUtil.AddMessageEventFilter` (with `ChatFrame_AddMessageEventFilter` fallback) and strict `canaccessvalue` / `issecretvalue` lockdown checks before touching chat strings.
- Standalone dark UI (`/ff`) with **Keywords**, **Settings**, and **Blocked Log** tabs.
- Supports substring and whole-word matching, whitelist overrides, anti-obfuscation (`b.o.o.s.t`), 60s duplicate flood blocking, and Friends/Guildmate protection.
- One-click keyword presets (`+Boosts`, `+Summons`, `+Gold/RMT`, `+Guild Spam`).
- Live message tester inside the UI and via `/ff test <message>`.
- Optional Buy Me a Coffee link inside Settings and via `/ff support`.
