# ForeverFilter

A lightweight, **custom keyword chat spam filter, watchlist alerter, and soft-mute manager** built specifically for **World of Warcraft: Forever** (`Interface: 16001`).

> **Zero Taint · Strict `SecretInChatMessagingLockdown` Safety · Zero Fragile XML Templates**

---

## Features

- **Custom Keywords & `+` Combo Rules:** Block any word, phrase, or AND-combo (e.g., `wts + stockades`). Toggle each rule between **ANY** (substring) and **WORD** (whole-word boundary, or `/ff add =wts`), pause individual rules with **ON/OFF**, and track **hit counts**.
- **Watchlist Alerts (Reverse Filter):** Add words or `+` combos you *want* to see (e.g., `lfm + brd`, `wcb`). Allowed matches trigger a highlighted chat alert, an optional sound, and appear in the **Watchlist** tab's recent alerts log.
- **Soft-Mute List & Auto-Mute:** Silence spammers inside ForeverFilter without touching Blizzard's 50-slot Ignore cap. Supports permanent and timed mutes (`30m`, `2h`, `24h`) plus optional **auto-mute after 3 blocked messages**.
- **Whitelist Overrides:** Always allow messages containing specific words (e.g., `barrow deeps`, `hyjal`), while still firing Watchlist alerts if matched.
- **Per-Channel Targeting:** Independently toggle Public Channels, Say & Yell, Whispers, and Emotes — and target **ALL**, **ONLY**, or **EXCLUDE** specific public channels (`trade, services, lookingforgroup, world`).
- **7 One-Click Forever Presets:** Instantly load **+Boosts**, **+Summons**, **+Gold/RMT**, **+Guild**, **+GDKP**, **+Layers**, and **+Services** — or start completely blank.
- **Smart Protection & Anti-Spam:**
  - Never blocks yourself, **Friends**, **Battle.net Friends**, **Guildmates**, or **Party/Raid** members.
  - **Anti-obfuscation:** Catches punctuation (`b.o.o.s.t`), leetspeak (`b00st`, `g0ld`), and stretched letters (`booooost`).
  - **Fuzzy duplicate blocker:** Suppresses repeated spam in a 60s window, ignoring trailing numbers/punctuation.
  - Optional **raid-icon spam filter** (`3+` icons) and **ALL-CAPS spam filter**.
- **Blocked Log, Quick Actions & Live Tester:** Review the last 50 blocked messages with full-message tooltips, one-click **Mute** / **Off** buttons, and a live **Test Msg** bar.
- **Import / Export & Floating Badge:** Shareable copy/paste rule lists (merge or replace) and a draggable live blocked-counter badge.
- **Built for WoW Forever (`16001`):**
  - Uses `ChatFrameUtil.AddMessageEventFilter` (with fallback).
  - Checks `canaccessvalue` / `issecretvalue` before inspecting any message, sender, or channel string.
  - Zero external library dependencies and zero deprecated XML templates.

---

## Slash Commands

| Command | Description |
|---|---|
| `/ff` or `/foreverfilter` | Open or close the ForeverFilter window |
| `/ff add <keyword>` | Add a keyword (`=` for whole word, `+` for combo) |
| `/ff remove <keyword>` | Remove a keyword |
| `/ff allow <word>` | Add a whitelist word |
| `/ff watch <keyword>` | Add a Watchlist alert rule |
| `/ff mute <player> [mins]` | Soft-mute a player (default permanent) |
| `/ff unmute <player>` | Remove a player from your soft-mute list |
| `/ff badge` | Show or hide the floating blocked-counter badge |
| `/ff export` / `/ff import` | Open the Import / Export dialog |
| `/ff list` | Print active keywords, whitelist, watch rules, and mutes |
| `/ff log` | Open the Blocked Log tab and print the last 5 blocked messages |
| `/ff test <message>` | Test a sample message against your rules |
| `/ff toggle` | Pause or resume filtering |
| `/ff debug` | Print client, API, and secret-skip diagnostics |
| `/ff support` | Open the optional Buy Me a Coffee copy-link popup |

---

## Installation

- **CurseForge App:** Select the **WoW Forever** game flavor (`_forever_`), search for **ForeverFilter**, and click **Install**.
- **Manual:** Extract the `ForeverFilter` folder into:
  ```text
  World of Warcraft\_forever_\Interface\AddOns\ForeverFilter\
  ```

---

## Support

ForeverFilter is 100% free and open-source (MIT License). If it keeps your Trade & LFG chat clean and you'd like to support development:

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/YOUR_USERNAME)

> *Note: Donations are completely optional and never unlock in-game features.*
