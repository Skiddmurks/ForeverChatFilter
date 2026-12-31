# CurseForge Publishing Guide — ForeverChatFilter

Everything is pre-built and ready for upload. Follow these steps to publish **ForeverChatFilter v1.0.0** to CurseForge.

---

## 1. Files You Will Need
- **Addon Release Zip:** `dist\ForeverChatFilter-1.0.0.zip` *(do NOT zip the folder manually — this zip already has the required single root `ForeverChatFilter/` folder and forward-slash paths).*
- **Addon Icon (`1024×1024`):** `assets\bmc-profile.png`
- **Project Description:** Copy/paste everything from `CURSEFORGE_DESCRIPTION.md`
- **Changelog:** Copy/paste the `1.0.0` section from `CHANGELOG.md`
- **Website URL:** `https://skiddmurks.github.io/ForeverChatFilter/`
- **Donate URL:** `https://buymeacoffee.com/foreverchatfilter`
- **Source / Issues URL:** `https://github.com/Skiddmurks/ForeverChatFilter`

---

## 2. Create the Project on CurseForge
1. Go to [authors.curseforge.com](https://authors.curseforge.com/) and sign in.
2. Click **Create a Project** (select **World of Warcraft**).
3. Fill in:
   - **Name:** `ForeverChatFilter`
   - **Summary:** `Custom keyword chat spam filter with + combos, - exclusions, Watchlist alerts, right-click soft-mute & chat-box counter for WoW Forever.`
   - **Description:** Paste from `CURSEFORGE_DESCRIPTION.md` (switch editor to **Markdown**).
   - **Primary Category:** `Chat & Communication`
   - **License:** `MIT License`
   - **Project Logo / Icon:** Upload `assets\bmc-profile.png`
   - **Links:**
     - **Source Code:** `https://github.com/Skiddmurks/ForeverChatFilter`
     - **Website:** `https://skiddmurks.github.io/ForeverChatFilter/`
     - **Issues:** `https://github.com/Skiddmurks/ForeverChatFilter/issues`
     - **Donation:** `https://buymeacoffee.com/foreverchatfilter` *(optional, allowed by Blizzard policy since nothing is paywalled)*
4. Click **Start Project**.

---

## 3. Upload Your First Release (`v1.0.0`)
1. On your project dashboard, go to **Files** → **Upload File**.
2. Drag and drop: `dist\ForeverChatFilter-1.0.0.zip`
3. Set:
   - **Display Name:** `ForeverChatFilter v1.0.0`
   - **Release Type:** `Release`
   - **Changelog:** Paste the `1.0.0` notes from `CHANGELOG.md` (Markdown)
   - **Supported Game Versions:** Select **WoW Forever** / **`16001`** *(important: do not tag Retail or Classic Era unless tested there).*
4. Click **Submit File**.

CurseForge moderators usually review new projects within 24–72 hours. Once approved, it appears in the CurseForge App under the **Forever** game flavor.

---

## 4. (Optional) Add Screenshots & Update Project ID
- Capture 2–3 in-game screenshots (`/fcf` Keywords tab, Watchlist banner, and the `FCF: X` chat-box counter) and add them under **Images** on your CurseForge page — projects with screenshots get significantly more downloads.
- Once approved, copy your numeric **Project ID** from CurseForge into `ForeverChatFilter.toc` (`## X-Curse-Project-ID: <id>`).

---

## 5. (Optional) Automatic Packaging from GitHub
Your repo already includes `.pkgmeta`, which excludes `docs/`, `assets/`, dev scripts, and guides. In CurseForge **Settings → Repositories**, you can connect `https://github.com/Skiddmurks/ForeverChatFilter` so pushing a Git tag like `v1.0.1` automatically builds and publishes a new CurseForge release.
