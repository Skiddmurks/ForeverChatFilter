# ForeverFilter

A lightweight, **custom keyword chat spam filter, watchlist alerter, and soft-mute manager** built specifically for **World of Warcraft: Forever** (`Interface: 16001`).

> **Zero Taint · Strict `SecretInChatMessagingLockdown` Safety · Zero Fragile XML Templates**

- **Live Website & Filter Simulator:** https://skiddmurks.github.io/ForeverFilter/
- **Source Code:** https://github.com/skiddmurks/ForeverFilter

---

## Features

- **Keywords, `+` Combos & `-` Exclusions:** Block any word, phrase, AND-combo, or exclusion (e.g., `wts + boost - free`, `lfm + strat - live`). Toggle **ANY** vs **WORD** matching, pause individual rules with **ON/OFF**, search your list, and track **hit counts**.
- **Watchlist Banner & One-Click Whisper:** Add rules for messages you *want* to see. Matches show a fade-out on-screen banner with a **Whisper** button, a highlighted chat line, selectable alert sounds (`Tell`, `Map Ping`, `Ready Check`, `Raid Warning`, `Auction`), and optional dungeon/raid quiet mode.
- **Right-Click Chat Name Soft-Mute & Auto-Mute:** Right-click any spammer's name directly in chat to soft-mute for `30m` or permanently without touching Blizzard's 50-slot Ignore cap. Includes optional auto-mute after repeat blocks.
- **Integrated Chat-Box Counter & Floating Badge:** Sleek `FF: X` pill tucked next to your chat frame tabs (left-click **Blocked Log**, right-click pause/resume, `/ff counter` to toggle), plus an optional draggable badge with **Top Rules** & **Top Spammers** tooltips.
- **Whitelist Overrides:** Always allow messages containing specific words (e.g., `barrow deeps`, `hyjal`), while still firing Watchlist alerts if matched.
- **Per-Channel Targeting:** Toggle Public Channels, Say & Yell, Whispers, and Emotes — and target **ALL**, **ONLY**, or **EXCLUDE** specific public channels (`trade, services, lookingforgroup, world`).
- **7 One-Click Forever Presets:** Instantly load **+Boosts**, **+Summons**, **+Gold/RMT**, **+Guild**, **+GDKP**, **+Layers**, and **+Services** — or start completely blank.
- **Smart Protection & Tunable Anti-Spam:**
  - Never blocks yourself, **Friends**, **Battle.net Friends**, **Guildmates**, or **Party/Raid** members.
  - **Anti-obfuscation:** Catches punctuation (`b.o.o.s.t`), leetspeak (`b00st`, `g0ld`), and stretched letters (`booooost`).
  - **Fuzzy duplicate blocker & burst guard:** Stops repeated or rapidly rotating macro spam.
  - Optional **raid-icon**, **ALL-CAPS**, **link-wall (`4+`)**, and **symbol-wall** filters, with tunable `-` / `+` steppers in Settings.
- **Blocked Log, Quick Actions & Live Tester:** Searchable 50-entry log with full-message tooltips, one-click **Test** / **Off** / **Mute** buttons, and a live **Test Msg** bar.
- **Import / Export:** Shareable copy/paste rule lists (merge or replace).
- **Built for WoW Forever (`16001`):**
  - Uses `ChatFrameUtil.AddMessageEventFilter` (with fallback) and `Menu.ModifyMenu`.
  - Checks `canaccessvalue` / `issecretvalue` before inspecting any message, sender, or channel string.
  - Zero external library dependencies and zero deprecated XML templates.

---

## Slash Commands

| Command | Description |
|---|---|
| `/ff` or `/foreverfilter` | Open or close the ForeverFilter window |
| `/ff add <keyword>` | Add a keyword (`=` whole word, `+` combo, `-` exclude) |
| `/ff remove <keyword>` | Remove a keyword |
| `/ff allow <word>` | Add a whitelist word |
| `/ff watch <keyword>` | Add a Watchlist alert rule |
| `/ff mute <player> [mins]` | Soft-mute a player (default permanent) |
| `/ff unmute <player>` | Remove a player from your soft-mute list |
| `/ff counter` | Show or hide the chat-box blocked counter |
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

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-FFDD00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/foreverfilter)

> *Note: Donations are completely optional and never unlock in-game features.*
