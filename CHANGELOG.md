# Changelog

## 1.0.0 - 2026-12-31
Initial release of **ForeverChatFilter** for **World of Warcraft: Forever** (`Interface: 16001`).

- **Zero-XML-Template Architecture:** Pure Lua UI (`BackdropTemplate` only) using `ChatFrameUtil.AddMessageEventFilter` (with fallback) and strict `canaccessvalue` / `issecretvalue` guards for zero taint and `SecretInChatMessagingLockdown` safety.
- **Custom Keywords, `+` Combos & `-` Exclusions:** Block words, phrases, AND-combos, and whitespace-bounded exclusions (e.g. `wts + boost - free`, keeping hyphenated words like `semi-hardcore` intact). Includes `ANY`/`WORD` matching, per-rule `ON/OFF` toggles, hit counters, and live search.
- **Whitelist Overrides:** Always allow messages matching whitelisted words (while still firing Watchlist alerts).
- **Watchlist Alerts & Banner:** Reverse filter for messages you *want* to see (e.g. `lfm + strat - live`). Features a fade-out on-screen banner with hover pause & one-click `Whisper`, `Whisper` buttons + full tooltips on recent alerts, selectable alert sounds (`Tell`, `Map Ping`, `Ready Check`, `Raid Warning`, `Auction`) with `Test` button, and dungeon/raid quiet mode.
- **Right-Click Soft-Mute & Auto-Mute:** Uses `Menu.ModifyMenu` to add **ForeverChatFilter → Soft-Mute (30m) / Permanent / Unmute** right on player names in chat without using Blizzard's 50-slot Ignore cap. Includes optional timed mutes (`Perm`, `30m`, `2h`, `24h`) and auto-mute after repeat blocks.
- **Integrated Chat-Box Blocked Counter & Floating Badge:** Compact `FCF: X` pill anchored beside the chat frame tabs (left-click **Blocked Log**, right-click pause/resume, `/fcf counter`) plus an optional draggable floating badge with **Top Rules** & **Top Spammers** tooltips.
- **Per-Channel Targeting:** Independently toggle Public Channels, Say & Yell, Whispers, and Emotes, and target `ALL`, `ONLY`, or `EXCLUDE` specific public channels.
- **7 One-Click Forever Presets:** `+Boosts`, `+Summons`, `+Gold/RMT`, `+Guild`, `+GDKP`, `+Layers`, and `+Services`.
- **Smart Anti-Spam & Steppers:** Leetspeak & stretched-letter anti-obfuscation (`b00st`, `booooost`), fuzzy duplicates, burst flood rate-limiter, raid-icon spam, ALL-CAPS, link-wall (`4+`), and symbol-wall filters — with tunable `-`/`+` steppers in Settings.
- **Expanded Sender Protection:** Never blocks yourself, guildmates, character friends, Battle.net friends, or party/raid members.
- **Blocked Log & Import/Export:** Searchable 50-entry Blocked Log with full-message tooltips and quick `Test`/`Off`/`Mute` buttons, plus shareable copy/paste rule lists (merge or replace).
- **Slash Commands:** `/fcf` (or `/foreverchatfilter`), including optional Buy Me a Coffee support link (`https://buymeacoffee.com/foreverchatfilter`) via Settings and `/fcf support`.
