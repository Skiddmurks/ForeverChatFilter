# ForeverChatFilter

A lightweight **custom keyword chat spam filter, watchlist alerter, and soft-mute manager** for **World of Warcraft: Forever** (`## Interface: 16001`).

- **Website:** https://skiddmurks.github.io/ForeverChatFilter/
- **Support:** https://buymeacoffee.com/foreverchatfilter

## Features

- **Keywords, `+` Combos & `-` Exclusions:** Block words, phrases, AND-combos, or exclusions (`wts + boost - free`) with **ANY**/**WORD** matching, per-rule `ON/OFF`, live search, and hit counters.
- **Whitelist Overrides:** Always allow messages containing whitelisted words (still triggers Watchlist alerts).
- **Watchlist Alerts & Banner:** Highlighted chat alert, fade-out on-screen banner with one-click **Whisper**, selectable built-in sounds, and dungeon/raid quiet mode.
- **Right-Click Soft-Mute & Auto-Mute:** Right-click any player name in chat to soft-mute (`30m` or Permanent) without using Blizzard's 50-slot Ignore cap, plus optional auto-mute after repeat blocks.
- **Integrated Chat-Box Counter:** Compact `FCF: X` pill anchored beside the chat frame tabs (left-click **Blocked Log**, right-click pause/resume, `/fcf counter` to toggle), plus optional draggable floating badge.
- **Per-Channel Targeting:** Filter `ALL`, `ONLY`, or `EXCLUDE` specific public channels (`trade, services, lookingforgroup, world`).
- **7 One-Click Presets:** `+Boosts`, `+Summons`, `+Gold/RMT`, `+Guild`, `+GDKP`, `+Layers`, `+Services`.
- **Smart Anti-Spam:** Leetspeak & stretched-letter anti-obfuscation (`b00st`, `booooost`), fuzzy duplicates, burst flood limit, raid icons, ALL-CAPS, link walls (`4+`), and symbol walls — all with tunable Settings steppers.
- **Sender Protection:** Never blocks yourself, guildmates, character friends, Battle.net friends, or party/raid members.
- **Import / Export & Blocked Log:** Copy/paste rule lists (merge or replace), searchable 50-entry Blocked Log with quick `Test` / `Off` / `Mute` buttons, and Top Rules / Top Spammers tooltips.
- Built for `16001` with `ChatFrameUtil.AddMessageEventFilter`, `canaccessvalue`/`issecretvalue` guards, and zero fragile XML templates.

## Installation

Copy `ForeverChatFilter` into:

```text
World of Warcraft\_forever_\Interface\AddOns\ForeverChatFilter\
```

## Slash Commands

| Command | Action |
|---|---|
| `/fcf` | Open/close ForeverChatFilter window |
| `/fcf add <keyword>` | Add keyword (`=` whole word, `+` combo, `-` exclude) |
| `/fcf remove <keyword>` | Remove keyword |
| `/fcf allow <word>` | Add whitelist word |
| `/fcf watch <keyword>` | Add Watchlist alert rule |
| `/fcf mute <player> [mins]` | Soft-mute player (default permanent) |
| `/fcf unmute <player>` | Remove soft-mute |
| `/fcf counter` | Show/hide chat-box blocked counter |
| `/fcf badge` | Show/hide floating counter badge |
| `/fcf export` / `/fcf import` | Open Import/Export dialog |
| `/fcf list` | Print keywords, whitelist, watch & mutes |
| `/fcf log` | Open Blocked Log tab |
| `/fcf test <msg>` | Test a sample message |
| `/fcf toggle` | Pause/resume filtering |
| `/fcf debug` | Print diagnostics |
| `/fcf support` | Copy Buy Me a Coffee link |

## Support

- **Buy Me a Coffee:** https://buymeacoffee.com/foreverchatfilter

## Packaging for CurseForge

```powershell
powershell -ExecutionPolicy Bypass -File .\package.ps1
```

Upload `dist\ForeverChatFilter-1.0.0.zip` to CurseForge tagged for **WoW Forever** (`16001`). See `CURSEFORGE_PUBLISH_GUIDE.md` for full upload steps.
