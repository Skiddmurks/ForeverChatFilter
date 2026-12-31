# CurseForge Publishing Guide — ForeverFilter

Everything is pre-built and ready for upload. Follow these steps to publish **ForeverFilter v1.2.0** to CurseForge.

---

## 1. Files You Will Need
- **Addon Release Zip:** `dist\ForeverFilter-1.2.0.zip` *(do NOT zip the folder manually — this zip already has the required single root `ForeverFilter/` folder and forward-slash paths).*
- **Addon Icon (`1024×1024`):** `assets\bmc-profile.png`
- **Project Description:** Copy/paste everything from `CURSEFORGE_DESCRIPTION.md`
- **Changelog:** Copy/paste the `1.2.0` section from `CHANGELOG.md`
- **Website URL:** `https://skiddmurks.github.io/ForeverFilter/`
- **Donate URL:** `https://buymeacoffee.com/foreverfilter`
- **Source / Issues URL:** `https://github.com/skiddmurks/ForeverFilter`

---

## 2. Create the Project on CurseForge
1. Go to [authors.curseforge.com](https://authors.curseforge.com/) and sign in.
2. Click **Create a Project** (select **World of Warcraft**).
3. Fill in:
   - **Name:** `ForeverFilter`
   - **Summary:** `Custom keyword chat spam filter with + combos, - exclusions, Watchlist alerts, right-click soft-mute & chat-box counter for WoW Forever.`
   - **Description:** Paste from `CURSEFORGE_DESCRIPTION.md` (switch editor to **Markdown**).
   - **Primary Category:** `Chat & Communication`
   - **License:** `MIT License`
   - **Project Logo / Icon:** Upload `assets\bmc-profile.png`
   - **Links:**
     - **Source Code:** `https://github.com/skiddmurks/ForeverFilter`
     - **Website:** `https://skiddmurks.github.io/ForeverFilter/`
     - **Issues:** `https://github.com/skiddmurks/ForeverFilter/issues`
     - **Donation:** `https://buymeacoffee.com/foreverfilter` *(optional, allowed by Blizzard policy since nothing is paywalled)*
4. Click **Start Project**.

---

## 3. Upload Your First Release (`v1.2.0`)
1. On your project dashboard, go to **Files** → **Upload File**.
2. Drag and drop: `dist\ForeverFilter-1.2.0.zip`
3. Set:
   - **Display Name:** `ForeverFilter v1.2.0`
   - **Release Type:** `Release`
   - **Changelog:** Paste the `1.2.0` notes from `CHANGELOG.md` (Markdown)
   - **Supported Game Versions:** Select **WoW Forever** / **`16001`** *(important: do not tag Retail or Classic Era unless tested there).*
4. Click **Submit File**.

CurseForge moderators usually review new projects within 24–72 hours. Once approved, it appears in the CurseForge App under the **Forever** game flavor.

---

## 4. (Optional) Add Screenshots & Update Project ID
- Capture 2–3 in-game screenshots (`/ff` Keywords tab, Watchlist banner, and the `FF: X` chat-box counter) and add them under **Images** on your CurseForge page — projects with screenshots get significantly more downloads.
- Once approved, copy your numeric **Project ID** from CurseForge into `ForeverFilter.toc` (`## X-Curse-Project-ID: <id>`).

---

## 5. (Optional) Automatic Packaging from GitHub
Your repo already includes `.pkgmeta`, which excludes `docs/`, `assets/`, dev scripts, and guides. In CurseForge **Settings → Repositories**, you can connect `https://github.com/skiddmurks/ForeverFilter` so pushing a Git tag like `v1.2.1` automatically builds and publishes a new CurseForge release.
