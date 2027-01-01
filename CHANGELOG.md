# Changelog

## 1.0.1 - 2026-12-31
- **Critical Filter Fix:** Fixed corrupted API/module identifiers inside `Core\Filter.lua`, replaced a Lua 5.1 NUL-byte pattern in `RuleMatches` with pure plain-string splitting (`SplitPlain`) so keywords, `+` combos, and ` - ` exclusions match reliably, added `|cn...:` named color-code stripping, improved public channel name detection (`select(2, ...)` with fallback), and expanded `/fcf debug` counters (`Seen`, `Protected`, `Chan`, `Secret`).
- **Chat-Box Counter Layer Fix:** `FCF: X` now inherits `ChatFrame1`'s frame strata and sits just above it (`level + 2`), so it stays neatly on the chat layer instead of floating above the World Map or other UI panels.
- **Movable Counter (`Shift + Drag`):** Hold **Shift** and drag the `FCF: X` counter anywhere on screen (saved across reloads). **Shift + Right-Click** or `/fcf counter reset` snaps it back to the chat box.
- **Cleaner Settings:** Removed the redundant separate floating badge toggle now that the integrated `FCF: X` counter is movable.
- **Tidier Anti-Spam & Auto-Mute Controls:** Grouped Settings into **Protection & Display** and **Anti-Spam & Limits** with inline `-` / `+` steppers paired directly beside each option (dimmed when disabled) and moved Auto-Mute `After:` / `For:` steppers right next to the Auto-Mute toggle on the **Mutes** tab.
- **Quieter Auto-Mute:** Auto-mute chat messages are now silent by default and only print when **Print chat notice when blocked** is enabled.

## 1.0.0 - 2026-12-31
Initial release of **ForeverChatFilter** for **World of Warcraft: Forever** (`Interface: 16001`).

- **Zero-XML-Template Architecture:** Pure Lua UI (`BackdropTemplate` only) using `ChatFrameUtil.AddMessageEventFilter` (with fallback) and strict `canaccessvalue` / `issecretvalue` guards for zero taint and `SecretInChatMessagingLockdown` safety.
- **Custom Keywords, `+` Combos & `-` Exclusions:** Block words, phrases, AND-combos, and whitespace-bounded exclusions (e.g. `wts + boost - free`, keeping hyphenated words like `semi-hardcore` intact). Includes `ANY`/`WORD` matching, per-rule `ON/OFF` toggles, hit counters, and live search.
- **Whitelist Overrides:** Always allow messages matching whitelisted words (while still firing Watchlist alerts).
- **Watchlist Alerts & Banner:** Reverse filter for messages you *want* to see (e.g. `lfm + strat - live`). Features a fade-out on-screen banner with hover pause & one-click `Whisper`, `Whisper` buttons + full tooltips on recent alerts, selectable alert sounds (`Tell`, `Map Ping`, `Ready Check`, `Raid Warning`, `Auction`) with `Test` button, and dungeon/raid quiet mode.
- **Right-Click Soft-Mute & Auto-Mute:** Uses `Menu.ModifyMenu` to add **ForeverChatFilter → Soft-Mute (30m) / Permanent / Unmute** right on player names in chat without using Blizzard's 50-slot Ignore cap. Includes optional timed mutes (`Perm`, `30m`, `2h`, `24h`) and auto-mute after repeat blocks.
- **Chat-Box Blocked Counter:** Compact `FCF: X` pill on the chat layer (left-click **Blocked Log**, right-click pause/resume, **Shift + Drag** to move, **Shift + Right-Click** or `/fcf counter reset` to dock back). Includes **Top Rules** & **Top Spammers** tooltips.
- **Per-Channel Targeting:** Independently toggle Public Channels, Say & Yell, Whispers, and Emotes, and target `ALL`, `ONLY`, or `EXCLUDE` specific public channels.
- **7 One-Click Forever Presets:** `+Boosts`, `+Summons`, `+Gold/RMT`, `+Guild`, `+GDKP`, `+Layers`, and `+Services`.
- **Smart Anti-Spam & Steppers:** Leetspeak & stretched-letter anti-obfuscation (`b00st`, `booooost`), fuzzy duplicates, burst flood rate-limiter, raid-icon spam, ALL-CAPS, link-wall (`4+`), and symbol-wall filters — with tunable `-`/`+` steppers in Settings.
- **Expanded Sender Protection:** Never blocks yourself, guildmates, character friends, Battle.net friends, or party/raid members.
- **Blocked Log & Import/Export:** Searchable 50-entry Blocked Log with full-message tooltips and quick `Test`/`Off`/`Mute` buttons, plus shareable copy/paste rule lists (merge or replace).
- **Slash Commands:** `/fcf` (or `/foreverchatfilter`), including optional Buy Me a Coffee support link (`https://buymeacoffee.com/foreverchatfilter`) via Settings and `/fcf support`.
