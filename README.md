# ForeverFilter

A lightweight **custom keyword chat spam filter, watchlist alerter, and soft-mute manager** for **World of Warcraft: Forever** (`## Interface: 16001`).

## Features

- **Keywords & `+` Combos:** Block words, phrases, or required combos (`wts + stockades`) with **ANY** or **WORD** matching, per-rule `ON/OFF` toggles, and hit counters.
- **Whitelist Overrides:** Always allow messages containing whitelisted words (still triggers Watchlist alerts).
- **Watchlist Alerts (Reverse Filter):** Get a subtle sound and highlighted chat alert for allowed messages matching words or `+` combos (e.g. `lfm + brd`).
- **Soft-Mute List & Auto-Mute:** Silence spammers without using Blizzard's 50-slot Ignore cap (`Perm`, `30m`, `2h`, `24h`), plus optional auto-mute after 3 blocked messages.
- **Per-Channel Targeting:** Filter `ALL`, `ONLY`, or `EXCLUDE` specific public channels (`trade, services, lookingforgroup, world`).
- **7 One-Click Presets:** `+Boosts`, `+Summons`, `+Gold/RMT`, `+Guild`, `+GDKP`, `+Layers`, `+Services`.
- **Smart Anti-Spam:** Leetspeak & stretched-letter anti-obfuscation (`b00st`, `booooost`), fuzzy 60s duplicate blocker, optional raid-icon spam (`3+` icons), and optional ALL-CAPS filter.
- **Sender Protection:** Never blocks yourself, guildmates, character friends, Battle.net friends, or party/raid members.
- **Import / Export & Floating Badge:** Shareable copy/paste rule lists (merge or replace) and a draggable live blocked-counter badge.
- **Blocked Log & Tester:** Last 50 blocked messages with full-message tooltips, quick `Mute` / `Off` buttons, and a live `Test Msg` bar.
- Built for `16001` with `ChatFrameUtil.AddMessageEventFilter`, `canaccessvalue`/`issecretvalue` guards, and zero fragile XML templates.

## Installation

Copy `ForeverFilter` into:

```text
World of Warcraft\_forever_\Interface\AddOns\ForeverFilter\
```

## Slash Commands

| Command | Action |
|---|---|
| `/ff` | Open/close ForeverFilter window |
| `/ff add <keyword>` | Add keyword (`=` for whole word, `+` for combo) |
| `/ff remove <keyword>` | Remove keyword |
| `/ff allow <word>` | Add whitelist word |
| `/ff watch <keyword>` | Add Watchlist alert rule |
| `/ff mute <player> [mins]` | Soft-mute player (default permanent) |
| `/ff unmute <player>` | Remove soft-mute |
| `/ff badge` | Show/hide floating counter badge |
| `/ff export` / `/ff import` | Open Import/Export dialog |
| `/ff list` | Print keywords, whitelist, watch & mutes |
| `/ff log` | Open Blocked Log tab |
| `/ff test <msg>` | Test a sample message |
| `/ff toggle` | Pause/resume filtering |
| `/ff debug` | Print diagnostics |
| `/ff support` | Copy Buy Me a Coffee link |

## Support

- **Buy Me a Coffee:** https://buymeacoffee.com/YOUR_USERNAME

## Packaging for CurseForge

1. Replace `YOUR_USERNAME` in `ForeverFilter.toc`, `Core\Config.lua`, `LICENSE`, `README.md`, and `CURSEFORGE_DESCRIPTION.md`.
2. Run:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\package.ps1
   ```
3. Upload `dist\ForeverFilter-1.1.0.zip` to CurseForge tagged for **WoW Forever** (`16001`).
