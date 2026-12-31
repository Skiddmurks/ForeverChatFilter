local ADDON_NAME, NS = ...

local UI = NS.UI or {}
NS.UI = UI

local Config = NS.Config
local Filter = NS.Filter

local SetBackdropFlat = UI.SetBackdropFlat
local CreateFlatButton = UI.CreateFlatButton
local CreateFlatCheckbox = UI.CreateFlatCheckbox
local CreateFlatEditBox = UI.CreateFlatEditBox

local mainFrame = nil
local activeTab = 1
local tabButtons = {}
local tabPanels = {}

local statusBtn = nil
local statsText = nil

-- Tab 1: Keywords state
local addWholeWord = false
local kwRows = {}
local kwOffset = 0
local kwCountText = nil
local wlRows = {}
local wlOffset = 0
local wlCountText = nil

-- Tab 2: Watchlist state
local addWatchWhole = false
local watchRows = {}
local watchOffset = 0
local watchCountText = nil
local watchLogRows = {}
local watchLogOffset = 0
local watchLogCountText = nil

-- Tab 3: Mutes state
local MUTE_DURATIONS = {
    { label = "Perm", minutes = 0 },
    { label = "30m",  minutes = 30 },
    { label = "2h",   minutes = 120 },
    { label = "24h",  minutes = 1440 },
}
local muteDurIdx = 1
local muteRows = {}
local muteOffset = 0
local muteCountText = nil

-- Tab 4: Settings state
local settingsSync = {}

-- Tab 5: Log state
local logRows = {}
local logOffset = 0
local logCountText = nil
local testResultText = nil

local function FormatRemainingMute(expiresAt)
    if not expiresAt or expiresAt == 0 then
        return "|cff99a8bbPermanent|r"
    end
    local now = time and time() or 0
    local left = expiresAt - now
    if left <= 0 then
        return "|cff8899aaExpired|r"
    end
    local mins = math.ceil(left / 60)
    if mins < 60 then
        return string.format("|cffffd100%dm left|r", mins)
    end
    local hrs = math.floor(mins / 60)
    local rem = mins % 60
    if rem == 0 then
        return string.format("|cffffd100%dh left|r", hrs)
    end
    return string.format("|cffffd100%dh %dm|r", hrs, rem)
end

local function UpdateHeader()
    if not mainFrame or not NS.db then
        return
    end
    if NS.db.enabled then
        statusBtn.label:SetText("|cff44ff66ACTIVE|r")
        statusBtn:SetBackdropBorderColor(0.25, 0.78, 0.38, 0.95)
    else
        statusBtn.label:SetText("|cffff6666PAUSED|r")
        statusBtn:SetBackdropBorderColor(0.85, 0.28, 0.28, 0.95)
    end
    statsText:SetText(string.format("Blocked: |cffffd100%d|r  Watch: |cff44ff66%d|r",
        NS.stats.blocked or 0, NS.stats.watchHits or 0))
end

local function RefreshKeywordsTab()
    if not NS.db then
        return
    end
    local kws = NS.db.keywords or {}
    local maxOffset = math.max(0, #kws - #kwRows)
    if kwOffset > maxOffset then kwOffset = maxOffset end
    if kwOffset < 0 then kwOffset = 0 end

    if kwCountText then
        kwCountText:SetText(string.format("Keywords: %d  (tip: use + for combos, e.g. wts + boost)", #kws))
    end

    for i, row in ipairs(kwRows) do
        local idx = kwOffset + i
        local entry = kws[idx]
        if entry then
            row.idx = idx
            local isOn = (entry.enabled ~= false)
            if isOn then
                row.onBtn.label:SetText("|cff44ff66ON|r")
                row.onBtn:SetBackdropBorderColor(0.25, 0.72, 0.38, 0.95)
                row.text:SetText(entry.text or "")
            else
                row.onBtn.label:SetText("|cff8899aaOFF|r")
                row.onBtn:SetBackdropBorderColor(0.32, 0.36, 0.42, 0.85)
                row.text:SetText("|cff6f7b8a" .. (entry.text or "") .. "|r")
            end
            row.hits:SetText(string.format("|cff8899aa%dx|r", entry.hits or 0))
            if entry.wholeWord then
                row.wordBtn.label:SetText("|cff4fd1ffWORD|r")
                row.wordBtn:SetBackdropBorderColor(0.30, 0.72, 0.95, 1)
            else
                row.wordBtn.label:SetText("|cff99a8bbANY|r")
                row.wordBtn:SetBackdropBorderColor(0.30, 0.38, 0.50, 0.9)
            end
            row:Show()
        else
            row.idx = nil
            row:Hide()
        end
    end

    local wls = NS.db.whitelist or {}
    local maxWlOffset = math.max(0, #wls - #wlRows)
    if wlOffset > maxWlOffset then wlOffset = maxWlOffset end
    if wlOffset < 0 then wlOffset = 0 end

    if wlCountText then
        wlCountText:SetText(string.format("Whitelist: %d", #wls))
    end

    for i, row in ipairs(wlRows) do
        local idx = wlOffset + i
        local word = wls[idx]
        if word then
            row.idx = idx
            row.text:SetText("|cff77ee99" .. word .. "|r")
            row:Show()
        else
            row.idx = nil
            row:Hide()
        end
    end
end

local function RefreshWatchTab()
    if not NS.db then
        return
    end
    local items = NS.db.watchlist or {}
    local maxOffset = math.max(0, #items - #watchRows)
    if watchOffset > maxOffset then watchOffset = maxOffset end
    if watchOffset < 0 then watchOffset = 0 end

    if watchCountText then
        watchCountText:SetText(string.format("Watch rules: %d", #items))
    end

    for i, row in ipairs(watchRows) do
        local idx = watchOffset + i
        local entry = items[idx]
        if entry then
            row.idx = idx
            local isOn = (entry.enabled ~= false)
            if isOn then
                row.onBtn.label:SetText("|cff44ff66ON|r")
                row.onBtn:SetBackdropBorderColor(0.25, 0.72, 0.38, 0.95)
                row.text:SetText("|cff99ffbb" .. (entry.text or "") .. "|r")
            else
                row.onBtn.label:SetText("|cff8899aaOFF|r")
                row.onBtn:SetBackdropBorderColor(0.32, 0.36, 0.42, 0.85)
                row.text:SetText("|cff6f7b8a" .. (entry.text or "") .. "|r")
            end
            row.hits:SetText(string.format("|cff8899aa%dx|r", entry.hits or 0))
            if entry.wholeWord then
                row.wordBtn.label:SetText("|cff4fd1ffWORD|r")
                row.wordBtn:SetBackdropBorderColor(0.30, 0.72, 0.95, 1)
            else
                row.wordBtn.label:SetText("|cff99a8bbANY|r")
                row.wordBtn:SetBackdropBorderColor(0.30, 0.38, 0.50, 0.9)
            end
            row:Show()
        else
            row.idx = nil
            row:Hide()
        end
    end

    local logs = NS.watchLog or {}
    local maxLogOffset = math.max(0, #logs - #watchLogRows)
    if watchLogOffset > maxLogOffset then watchLogOffset = maxLogOffset end
    if watchLogOffset < 0 then watchLogOffset = 0 end

    if watchLogCountText then
        watchLogCountText:SetText(string.format("Recent alerts: %d / 30", #logs))
    end

    for i, row in ipairs(watchLogRows) do
        local entry = logs[watchLogOffset + i]
        if entry then
            local msg = entry.text or ""
            if #msg > 76 then
                msg = msg:sub(1, 73) .. "..."
            end
            row.top:SetText(string.format("|cff8899aa[%s] [%s]|r |cffffd100%s|r  |cff44ff66(%s)|r",
                entry.time or "?", entry.channel or "?", entry.sender or "?", entry.ruleText or "?"))
            row.bottom:SetText(msg)
            row:Show()
        else
            row:Hide()
        end
    end
end

local function RefreshMutesTab()
    if not NS.db then
        return
    end
    local mutes = Config.GetMutedList()
    local maxOffset = math.max(0, #mutes - #muteRows)
    if muteOffset > maxOffset then muteOffset = maxOffset end
    if muteOffset < 0 then muteOffset = 0 end

    if muteCountText then
        muteCountText:SetText(string.format("Soft-muted players: %d  (does not use Blizzard Ignore cap)", #mutes))
    end

    for i, row in ipairs(muteRows) do
        local entry = mutes[muteOffset + i]
        if entry then
            row.playerName = entry.name
            row.nameText:SetText("|cffffd100" .. (entry.name or "?") .. "|r")
            row.reasonText:SetText("|cff8899aa" .. (entry.reason or "Manual") .. "|r")
            row.timeText:SetText(FormatRemainingMute(entry.expiresAt))
            row:Show()
        else
            row.playerName = nil
            row:Hide()
        end
    end
end

local function RefreshLogTab()
    local logs = NS.blockedLog or {}
    local maxOffset = math.max(0, #logs - #logRows)
    if logOffset > maxOffset then logOffset = maxOffset end
    if logOffset < 0 then logOffset = 0 end

    if logCountText then
        logCountText:SetText(string.format("Logged: %d / 50  (Secret skipped: %d)", #logs, NS.stats.secretSkipped or 0))
    end

    for i, row in ipairs(logRows) do
        local entry = logs[logOffset + i]
        if entry then
            row.entry = entry
            local msg = entry.text or ""
            if #msg > 76 then
                msg = msg:sub(1, 73) .. "..."
            end
            row.top:SetText(string.format("|cff8899aa[%s] [%s]|r |cffffd100%s|r  |cffff7777(%s)|r",
                entry.time or "?", entry.channel or "?", entry.sender or "?", entry.reason or "?"))
            row.bottom:SetText(msg)
            if entry.ruleText and entry.ruleText ~= "" then
                row.offBtn:Show()
            else
                row.offBtn:Hide()
            end
            if entry.sender and entry.sender ~= "" and entry.sender ~= "?" then
                row.muteBtn:Show()
            else
                row.muteBtn:Hide()
            end
            row:Show()
        else
            row.entry = nil
            row:Hide()
        end
    end
end

local function SelectTab(idx)
    activeTab = idx
    for i, p in ipairs(tabPanels) do
        p:SetShown(i == idx)
    end
    for i, b in ipairs(tabButtons) do
        if i == idx then
            b:SetBackdropColor(0.14, 0.24, 0.36, 1)
            b:SetBackdropBorderColor(0.30, 0.72, 0.95, 1)
            b.label:SetTextColor(1, 1, 1)
        else
            b:SetBackdropColor(0.08, 0.10, 0.15, 0.95)
            b:SetBackdropBorderColor(0.24, 0.30, 0.40, 0.85)
            b.label:SetTextColor(0.72, 0.78, 0.86)
        end
    end
    UI.Refresh()
end

function UI.Refresh()
    if UI.UpdateBadge then
        UI.UpdateBadge()
    end
    if not mainFrame or not mainFrame:IsShown() then
        return
    end
    UpdateHeader()
    if activeTab == 1 then
        RefreshKeywordsTab()
    elseif activeTab == 2 then
        RefreshWatchTab()
    elseif activeTab == 3 then
        RefreshMutesTab()
    elseif activeTab == 4 then
        for _, fn in ipairs(settingsSync) do fn() end
    elseif activeTab == 5 then
        RefreshLogTab()
    end
end

function UI.OnBlockedUpdated()
    if UI.UpdateBadge then UI.UpdateBadge() end
    if mainFrame and mainFrame:IsShown() then
        UpdateHeader()
        if activeTab == 5 then
            RefreshLogTab()
        end
    end
end

function UI.OnWatchUpdated()
    if mainFrame and mainFrame:IsShown() then
        UpdateHeader()
        if activeTab == 2 then
            RefreshWatchTab()
        end
    end
end

function UI.OnMutedUpdated()
    if mainFrame and mainFrame:IsShown() and activeTab == 3 then
        RefreshMutesTab()
    end
end

local function BuildKeywordsTab(parent)
    -- Add bar (width 552)
    local kwWrap = CreateFlatEditBox(parent, 366, 24, "Keyword or combo (e.g. wts + boost)...")
    kwWrap:SetPoint("TOPLEFT", 0, 0)

    local wholeBtn = CreateFlatButton(parent, 90, 24, "|cff99a8bbMatch: ANY|r", nil, false)
    wholeBtn:SetPoint("LEFT", kwWrap, "RIGHT", 6, 0)
    wholeBtn:SetScript("OnClick", function(self)
        addWholeWord = not addWholeWord
        if addWholeWord then
            self.label:SetText("|cff4fd1ffMatch: WORD|r")
            self:SetBackdropBorderColor(0.30, 0.72, 0.95, 1)
        else
            self.label:SetText("|cff99a8bbMatch: ANY|r")
            self:SetBackdropBorderColor(0.30, 0.38, 0.50, 0.9)
        end
    end)

    local function DoAddKeyword()
        local txt = kwWrap.edit:GetText()
        local ok = Config.AddKeyword(txt, addWholeWord, true)
        if ok then
            kwWrap.edit:SetText("")
            kwOffset = math.max(0, #NS.db.keywords - 7)
            RefreshKeywordsTab()
        end
    end

    kwWrap.edit:SetScript("OnEnterPressed", function(self)
        DoAddKeyword()
        self:ClearFocus()
    end)

    local addBtn = CreateFlatButton(parent, 84, 24, "Add", DoAddKeyword, true)
    addBtn:SetPoint("LEFT", wholeBtn, "RIGHT", 6, 0)

    -- Preset rows (7 Forever-focused packs + Imp/Exp + Clear)
    local presetLbl = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    presetLbl:SetPoint("TOPLEFT", 2, -33)
    presetLbl:SetText("Presets:")

    local presetsRow1 = {
        { key = "boosts",   label = "+Boosts",   w = 66 },
        { key = "summons",  label = "+Summons",  w = 72 },
        { key = "rmt",      label = "+Gold/RMT", w = 74 },
        { key = "guild",    label = "+Guild",    w = 58 },
        { key = "gdkp",     label = "+GDKP",     w = 58 },
        { key = "layers",   label = "+Layers",   w = 62 },
        { key = "services", label = "+Services", w = 70 },
    }
    local px = 52
    for _, p in ipairs(presetsRow1) do
        local btn = CreateFlatButton(parent, p.w, 20, p.label, function()
            local added = Config.ApplyPreset(p.key)
            print(string.format("|cff4fd1ffForeverFilter:|r Added %d keyword(s) from %s preset.", added, p.key))
            RefreshKeywordsTab()
        end, false)
        btn:SetPoint("TOPLEFT", px, -29)
        px = px + p.w + 5
    end

    -- Utility bar
    local impBtn = CreateFlatButton(parent, 84, 19, "Imp / Exp", function()
        UI.ShowImportExportDialog("export")
    end, false)
    impBtn:SetPoint("TOPLEFT", 0, -53)

    local clearBtn = CreateFlatButton(parent, 70, 19, "|cffff8888Clear All|r", function()
        wipe(NS.db.keywords)
        kwOffset = 0
        RefreshKeywordsTab()
    end, false)
    clearBtn:SetPoint("LEFT", impBtn, "RIGHT", 6, 0)

    kwCountText = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    kwCountText:SetPoint("LEFT", clearBtn, "RIGHT", 10, 0)
    kwCountText:SetText("Keywords: 0")

    local kwDown = CreateFlatButton(parent, 44, 19, "Down", function()
        kwOffset = kwOffset + 3
        RefreshKeywordsTab()
    end, false)
    kwDown:SetPoint("TOPRIGHT", 0, -53)

    local kwUp = CreateFlatButton(parent, 38, 19, "Up", function()
        kwOffset = kwOffset - 3
        RefreshKeywordsTab()
    end, false)
    kwUp:SetPoint("RIGHT", kwDown, "LEFT", -4, 0)

    -- Keywords virtualized list (7 rows)
    local listFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    listFrame:SetSize(552, 180)
    listFrame:SetPoint("TOPLEFT", 0, -76)
    SetBackdropFlat(listFrame, 0.05, 0.07, 0.10, 0.92, 0.24, 0.32, 0.42, 0.9, 1)
    listFrame:EnableMouseWheel(true)
    listFrame:SetScript("OnMouseWheel", function(_, delta)
        kwOffset = kwOffset - delta
        RefreshKeywordsTab()
    end)

    for i = 1, 7 do
        local row = CreateFrame("Frame", nil, listFrame, "BackdropTemplate")
        row:SetSize(536, 22)
        row:SetPoint("TOPLEFT", 8, -7 - (i - 1) * 24)
        SetBackdropFlat(row, 0.09, 0.12, 0.17, 0.92, 0.20, 0.26, 0.35, 0.7, 1)

        local onBtn = CreateFlatButton(row, 38, 18, "|cff44ff66ON|r", function()
            if row.idx then
                Config.ToggleKeyword(row.idx)
                RefreshKeywordsTab()
            end
        end, false)
        onBtn:SetPoint("LEFT", 4, 0)
        row.onBtn = onBtn

        local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", onBtn, "RIGHT", 8, 0)
        fs:SetWidth(306)
        fs:SetJustifyH("LEFT")
        row.text = fs

        local hits = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        hits:SetPoint("RIGHT", -130, 0)
        hits:SetWidth(42)
        hits:SetJustifyH("RIGHT")
        row.hits = hits

        local wordBtn = CreateFlatButton(row, 54, 18, "|cff99a8bbANY|r", function()
            if row.idx and NS.db.keywords[row.idx] then
                NS.db.keywords[row.idx].wholeWord = not NS.db.keywords[row.idx].wholeWord
                RefreshKeywordsTab()
            end
        end, false)
        wordBtn:SetPoint("RIGHT", -68, 0)
        row.wordBtn = wordBtn

        local delBtn = CreateFlatButton(row, 60, 18, "|cffff8888Remove|r", function()
            if row.idx then
                Config.RemoveKeyword(row.idx)
                RefreshKeywordsTab()
            end
        end, false)
        delBtn:SetPoint("RIGHT", -4, 0)

        row:Hide()
        kwRows[i] = row
    end

    -- Whitelist strip
    local wlHeader = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    wlHeader:SetPoint("TOPLEFT", 2, -264)
    wlHeader:SetText("|cff77ee99Whitelist (overrides blocked keywords)|r")

    wlCountText = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    wlCountText:SetPoint("LEFT", wlHeader, "RIGHT", 12, 0)
    wlCountText:SetText("Whitelist: 0")

    local wlWrap = CreateFlatEditBox(parent, 438, 22, "Add word to always allow (e.g. barrow deeps)...")
    wlWrap:SetPoint("TOPLEFT", 0, -280)

    local function DoAddWhitelist()
        local ok = Config.AddWhitelist(wlWrap.edit:GetText())
        if ok then
            wlWrap.edit:SetText("")
            RefreshKeywordsTab()
        end
    end

    wlWrap.edit:SetScript("OnEnterPressed", function(self)
        DoAddWhitelist()
        self:ClearFocus()
    end)

    local wlAddBtn = CreateFlatButton(parent, 108, 22, "Add Whitelist", DoAddWhitelist, false)
    wlAddBtn:SetPoint("LEFT", wlWrap, "RIGHT", 6, 0)

    local wlFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    wlFrame:SetSize(552, 52)
    wlFrame:SetPoint("TOPLEFT", 0, -308)
    SetBackdropFlat(wlFrame, 0.05, 0.07, 0.10, 0.92, 0.22, 0.34, 0.28, 0.9, 1)
    wlFrame:EnableMouseWheel(true)
    wlFrame:SetScript("OnMouseWheel", function(_, delta)
        wlOffset = wlOffset - delta
        RefreshKeywordsTab()
    end)

    for i = 1, 2 do
        local row = CreateFrame("Frame", nil, wlFrame, "BackdropTemplate")
        row:SetSize(536, 20)
        row:SetPoint("TOPLEFT", 8, -5 - (i - 1) * 22)
        SetBackdropFlat(row, 0.08, 0.14, 0.11, 0.9, 0.20, 0.38, 0.26, 0.7, 1)

        local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", 8, 0)
        fs:SetWidth(470)
        fs:SetJustifyH("LEFT")
        row.text = fs

        local delBtn = CreateFlatButton(row, 28, 16, "X", function()
            if row.idx then
                Config.RemoveWhitelist(row.idx)
                RefreshKeywordsTab()
            end
        end, false)
        delBtn:SetPoint("RIGHT", -3, 0)

        row:Hide()
        wlRows[i] = row
    end
end

local function BuildWatchlistTab(parent)
    local desc = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    desc:SetPoint("TOPLEFT", 2, -2)
    desc:SetWidth(548)
    desc:SetJustifyH("LEFT")
    desc:SetText("Reverse filter: get alerted when allowed chat matches words or + combos (never blocks messages).")

    local wWrap = CreateFlatEditBox(parent, 360, 24, "Word or combo to watch (e.g. lfm + brd)...")
    wWrap:SetPoint("TOPLEFT", 0, -20)

    local wholeBtn = CreateFlatButton(parent, 90, 24, "|cff99a8bbMatch: ANY|r", nil, false)
    wholeBtn:SetPoint("LEFT", wWrap, "RIGHT", 6, 0)
    wholeBtn:SetScript("OnClick", function(self)
        addWatchWhole = not addWatchWhole
        if addWatchWhole then
            self.label:SetText("|cff4fd1ffMatch: WORD|r")
            self:SetBackdropBorderColor(0.30, 0.72, 0.95, 1)
        else
            self.label:SetText("|cff99a8bbMatch: ANY|r")
            self:SetBackdropBorderColor(0.30, 0.38, 0.50, 0.9)
        end
    end)

    local function DoAddWatch()
        local ok = Config.AddWatch(wWrap.edit:GetText(), addWatchWhole, true)
        if ok then
            wWrap.edit:SetText("")
            watchOffset = math.max(0, #NS.db.watchlist - 6)
            RefreshWatchTab()
        end
    end

    wWrap.edit:SetScript("OnEnterPressed", function(self)
        DoAddWatch()
        self:ClearFocus()
    end)

    local addBtn = CreateFlatButton(parent, 90, 24, "Add Watch", DoAddWatch, true)
    addBtn:SetPoint("LEFT", wholeBtn, "RIGHT", 6, 0)

    local cbSound = CreateFlatCheckbox(parent, "Play alert sound",
        function() return NS.db.watchSound end,
        function(v) NS.db.watchSound = v end,
        "Play a subtle tell sound when a watchlist keyword matches.", settingsSync)
    cbSound:SetPoint("TOPLEFT", 2, -50)
    cbSound:SetWidth(160)

    local cbPrint = CreateFlatCheckbox(parent, "Print highlighted chat alert",
        function() return NS.db.watchPrint end,
        function(v) NS.db.watchPrint = v end,
        "Print a green [Watch] notice into your chat frame when matched.", settingsSync)
    cbPrint:SetPoint("TOPLEFT", 168, -50)
    cbPrint:SetWidth(210)

    watchCountText = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    watchCountText:SetPoint("TOPRIGHT", -94, -55)
    watchCountText:SetText("Watch rules: 0")

    local wDown = CreateFlatButton(parent, 44, 18, "Down", function()
        watchOffset = watchOffset + 2
        RefreshWatchTab()
    end, false)
    wDown:SetPoint("TOPRIGHT", 0, -51)

    local wUp = CreateFlatButton(parent, 38, 18, "Up", function()
        watchOffset = watchOffset - 2
        RefreshWatchTab()
    end, false)
    wUp:SetPoint("RIGHT", wDown, "LEFT", -4, 0)

    -- 6-row Watchlist list
    local listFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    listFrame:SetSize(552, 156)
    listFrame:SetPoint("TOPLEFT", 0, -74)
    SetBackdropFlat(listFrame, 0.05, 0.07, 0.10, 0.92, 0.22, 0.38, 0.28, 0.9, 1)
    listFrame:EnableMouseWheel(true)
    listFrame:SetScript("OnMouseWheel", function(_, delta)
        watchOffset = watchOffset - delta
        RefreshWatchTab()
    end)

    for i = 1, 6 do
        local row = CreateFrame("Frame", nil, listFrame, "BackdropTemplate")
        row:SetSize(536, 22)
        row:SetPoint("TOPLEFT", 8, -7 - (i - 1) * 24)
        SetBackdropFlat(row, 0.08, 0.13, 0.11, 0.92, 0.20, 0.34, 0.26, 0.7, 1)

        local onBtn = CreateFlatButton(row, 38, 18, "|cff44ff66ON|r", function()
            if row.idx then
                Config.ToggleWatch(row.idx)
                RefreshWatchTab()
            end
        end, false)
        onBtn:SetPoint("LEFT", 4, 0)
        row.onBtn = onBtn

        local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("LEFT", onBtn, "RIGHT", 8, 0)
        fs:SetWidth(306)
        fs:SetJustifyH("LEFT")
        row.text = fs

        local hits = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        hits:SetPoint("RIGHT", -130, 0)
        hits:SetWidth(42)
        hits:SetJustifyH("RIGHT")
        row.hits = hits

        local wordBtn = CreateFlatButton(row, 54, 18, "|cff99a8bbANY|r", function()
            if row.idx and NS.db.watchlist[row.idx] then
                NS.db.watchlist[row.idx].wholeWord = not NS.db.watchlist[row.idx].wholeWord
                RefreshWatchTab()
            end
        end, false)
        wordBtn:SetPoint("RIGHT", -68, 0)
        row.wordBtn = wordBtn

        local delBtn = CreateFlatButton(row, 60, 18, "|cffff8888Remove|r", function()
            if row.idx then
                Config.RemoveWatch(row.idx)
                RefreshWatchTab()
            end
        end, false)
        delBtn:SetPoint("RIGHT", -4, 0)

        row:Hide()
        watchRows[i] = row
    end

    -- Recent alerts mini-log (3 rows)
    local alertLbl = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    alertLbl:SetPoint("TOPLEFT", 2, -238)
    alertLbl:SetText("|cff44ff66Recent Watch Alerts|r")

    watchLogCountText = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    watchLogCountText:SetPoint("LEFT", alertLbl, "RIGHT", 12, 0)
    watchLogCountText:SetText("Recent alerts: 0 / 30")

    local clearAlertsBtn = CreateFlatButton(parent, 86, 18, "Clear Alerts", function()
        Filter.ClearWatchLog()
        watchLogOffset = 0
        RefreshWatchTab()
    end, false)
    clearAlertsBtn:SetPoint("TOPRIGHT", 0, -236)

    local logFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    logFrame:SetSize(552, 114)
    logFrame:SetPoint("TOPLEFT", 0, -258)
    SetBackdropFlat(logFrame, 0.05, 0.07, 0.10, 0.92, 0.24, 0.32, 0.42, 0.9, 1)
    logFrame:EnableMouseWheel(true)
    logFrame:SetScript("OnMouseWheel", function(_, delta)
        watchLogOffset = watchLogOffset - delta
        RefreshWatchTab()
    end)

    for i = 1, 3 do
        local row = CreateFrame("Frame", nil, logFrame, "BackdropTemplate")
        row:SetSize(536, 32)
        row:SetPoint("TOPLEFT", 8, -7 - (i - 1) * 34)
        SetBackdropFlat(row, 0.08, 0.12, 0.12, 0.92, 0.20, 0.30, 0.28, 0.7, 1)

        local top = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        top:SetPoint("TOPLEFT", 6, -3)
        top:SetWidth(524)
        top:SetJustifyH("LEFT")
        row.top = top

        local bottom = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        bottom:SetPoint("TOPLEFT", 6, -16)
        bottom:SetWidth(524)
        bottom:SetJustifyH("LEFT")
        row.bottom = bottom

        row:Hide()
        watchLogRows[i] = row
    end
end

local function BuildMutesTab(parent)
    local desc = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    desc:SetPoint("TOPLEFT", 2, -2)
    desc:SetWidth(548)
    desc:SetJustifyH("LEFT")
    desc:SetText("Soft-mute spammers inside ForeverFilter without using up Blizzard's 50-slot Ignore cap.")

    local nameWrap = CreateFlatEditBox(parent, 366, 24, "Player name to mute...")
    nameWrap:SetPoint("TOPLEFT", 0, -20)

    local durBtn = CreateFlatButton(parent, 86, 24, "Dur: Perm", nil, false)
    durBtn:SetPoint("LEFT", nameWrap, "RIGHT", 6, 0)
    durBtn:SetScript("OnClick", function(self)
        muteDurIdx = muteDurIdx + 1
        if muteDurIdx > #MUTE_DURATIONS then
            muteDurIdx = 1
        end
        self.label:SetText("Dur: " .. MUTE_DURATIONS[muteDurIdx].label)
    end)

    local function DoMute()
        local dur = MUTE_DURATIONS[muteDurIdx]
        local ok, short = Config.MutePlayer(nameWrap.edit:GetText(), dur.minutes, "Manual")
        if ok then
            nameWrap.edit:SetText("")
            print(string.format("|cff4fd1ffForeverFilter:|r Soft-muted |cffffd100%s|r (%s).", short, dur.label))
            RefreshMutesTab()
        end
    end

    nameWrap.edit:SetScript("OnEnterPressed", function(self)
        DoMute()
        self:ClearFocus()
    end)

    local muteBtn = CreateFlatButton(parent, 88, 24, "Mute", DoMute, true)
    muteBtn:SetPoint("LEFT", durBtn, "RIGHT", 6, 0)

    local cbAuto = CreateFlatCheckbox(parent, "Auto-mute sender for 30 min after 3 blocked messages (5 min window)",
        function() return NS.db.autoMuteEnabled end,
        function(v) NS.db.autoMuteEnabled = v end,
        "Automatically adds repeat spammers to your soft-mute list so they stay quiet without filling Blizzard Ignore.",
        settingsSync)
    cbAuto:SetPoint("TOPLEFT", 2, -52)
    cbAuto:SetWidth(460)

    local listFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    listFrame:SetSize(552, 266)
    listFrame:SetPoint("TOPLEFT", 0, -80)
    SetBackdropFlat(listFrame, 0.05, 0.07, 0.10, 0.92, 0.24, 0.32, 0.42, 0.9, 1)
    listFrame:EnableMouseWheel(true)
    listFrame:SetScript("OnMouseWheel", function(_, delta)
        muteOffset = muteOffset - delta
        RefreshMutesTab()
    end)

    for i = 1, 8 do
        local row = CreateFrame("Frame", nil, listFrame, "BackdropTemplate")
        row:SetSize(536, 28)
        row:SetPoint("TOPLEFT", 8, -9 - (i - 1) * 31)
        SetBackdropFlat(row, 0.09, 0.11, 0.16, 0.92, 0.20, 0.26, 0.35, 0.7, 1)

        local nameText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        nameText:SetPoint("LEFT", 10, 0)
        nameText:SetWidth(180)
        nameText:SetJustifyH("LEFT")
        row.nameText = nameText

        local reasonText = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        reasonText:SetPoint("LEFT", nameText, "RIGHT", 8, 0)
        reasonText:SetWidth(140)
        reasonText:SetJustifyH("LEFT")
        row.reasonText = reasonText

        local timeText = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        timeText:SetPoint("RIGHT", -78, 0)
        timeText:SetWidth(110)
        timeText:SetJustifyH("RIGHT")
        row.timeText = timeText

        local unmuteBtn = CreateFlatButton(row, 64, 20, "Unmute", function()
            if row.playerName then
                Config.UnmutePlayer(row.playerName)
                RefreshMutesTab()
            end
        end, false)
        unmuteBtn:SetPoint("RIGHT", -6, 0)

        row:Hide()
        muteRows[i] = row
    end

    muteCountText = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    muteCountText:SetPoint("TOPLEFT", 2, -356)
    muteCountText:SetText("Soft-muted players: 0")

    local clearAllBtn = CreateFlatButton(parent, 78, 20, "|cffff8888Clear All|r", function()
        wipe(NS.db.mutedPlayers)
        muteOffset = 0
        RefreshMutesTab()
    end, false)
    clearAllBtn:SetPoint("TOPRIGHT", 0, -352)

    local downBtn = CreateFlatButton(parent, 44, 20, "Down", function()
        muteOffset = muteOffset + 3
        RefreshMutesTab()
    end, false)
    downBtn:SetPoint("RIGHT", clearAllBtn, "LEFT", -6, 0)

    local upBtn = CreateFlatButton(parent, 38, 20, "Up", function()
        muteOffset = muteOffset - 3
        RefreshMutesTab()
    end, false)
    upBtn:SetPoint("RIGHT", downBtn, "LEFT", -4, 0)
end

local function BuildSettingsTab(parent)
    local chTitle = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    chTitle:SetPoint("TOPLEFT", 4, -2)
    chTitle:SetText("|cff4fd1ffChannels to Filter|r")

    local cbPub = CreateFlatCheckbox(parent, "Public Channels (Trade, General, LFG)",
        function() return NS.db.channels.public end,
        function(v) NS.db.channels.public = v end, nil, settingsSync)
    cbPub:SetPoint("TOPLEFT", 8, -24)
    cbPub:SetWidth(270)

    local cbSay = CreateFlatCheckbox(parent, "Say & Yell",
        function() return NS.db.channels.sayYell end,
        function(v) NS.db.channels.sayYell = v end, nil, settingsSync)
    cbSay:SetPoint("TOPLEFT", 290, -24)
    cbSay:SetWidth(110)

    local cbWhisp = CreateFlatCheckbox(parent, "Whispers",
        function() return NS.db.channels.whisper end,
        function(v) NS.db.channels.whisper = v end, nil, settingsSync)
    cbWhisp:SetPoint("TOPLEFT", 404, -24)
    cbWhisp:SetWidth(84)

    local cbEmote = CreateFlatCheckbox(parent, "Emotes",
        function() return NS.db.channels.emote end,
        function(v) NS.db.channels.emote = v end, nil, settingsSync)
    cbEmote:SetPoint("TOPLEFT", 488, -24)
    cbEmote:SetWidth(64)

    -- Public channel targeting row
    local modeLabel = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    modeLabel:SetPoint("TOPLEFT", 8, -54)
    modeLabel:SetText("Public filter target:")

    local modeOrder = { "all", "only", "exclude" }
    local modeLabels = {
        all = "Mode: ALL",
        only = "|cff4fd1ffMode: ONLY|r",
        exclude = "|cffffbb66Mode: EXCLUDE|r",
    }

    local modeBtn = CreateFlatButton(parent, 110, 22, "Mode: ALL", function()
        local cur = NS.db.channels.channelMode or "all"
        local nextMode = "all"
        for i, m in ipairs(modeOrder) do
            if m == cur then
                nextMode = modeOrder[(i % #modeOrder) + 1]
                break
            end
        end
        NS.db.channels.channelMode = nextMode
        UI.Refresh()
    end, false)
    modeBtn:SetPoint("TOPLEFT", 108, -49)

    local chWrap = CreateFlatEditBox(parent, 266, 22, "trade, services, lfg, world")
    chWrap:SetPoint("LEFT", modeBtn, "RIGHT", 6, 0)

    local chSave = CreateFlatButton(parent, 54, 22, "Save", function()
        NS.db.channels.channelList = Config.Trim(chWrap.edit:GetText() or "")
        chWrap.edit:ClearFocus()
        print("|cff4fd1ffForeverFilter:|r Channel target list saved.")
    end, false)
    chSave:SetPoint("LEFT", chWrap, "RIGHT", 6, 0)

    chWrap.edit:SetScript("OnEnterPressed", function(self)
        NS.db.channels.channelList = Config.Trim(self:GetText() or "")
        self:ClearFocus()
    end)

    table.insert(settingsSync, function()
        local mode = (NS.db.channels and NS.db.channels.channelMode) or "all"
        modeBtn.label:SetText(modeLabels[mode] or "Mode: ALL")
        chWrap.edit:SetText((NS.db.channels and NS.db.channels.channelList) or "")
    end)

    -- 2-column protection & anti-spam grid
    local prTitle = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    prTitle:SetPoint("TOPLEFT", 4, -84)
    prTitle:SetText("|cff4fd1ffSmart Protection & Anti-Spam|r")

    local cbProtectFG = CreateFlatCheckbox(parent, "Protect Friends, BNet & Guild",
        function() return NS.db.protectFriendsGuild end,
        function(v) NS.db.protectFriendsGuild = v end,
        "Never block messages from yourself, guildmates, character friends, or Battle.net friends.",
        settingsSync)
    cbProtectFG:SetPoint("TOPLEFT", 8, -108)
    cbProtectFG:SetWidth(260)

    local cbProtectGrp = CreateFlatCheckbox(parent, "Protect Party & Raid",
        function() return NS.db.protectGroup end,
        function(v) NS.db.protectGroup = v end,
        "Never block messages from players in your current party or raid.",
        settingsSync)
    cbProtectGrp:SetPoint("TOPLEFT", 8, -132)
    cbProtectGrp:SetWidth(260)

    local cbObf = CreateFlatCheckbox(parent, "Anti-obfuscation (leet + repeats)",
        function() return NS.db.antiObfuscation end,
        function(v) NS.db.antiObfuscation = v end,
        "Catches b.o.o.s.t, b00st, g0ld, and booooost before matching keywords (length >= 4).",
        settingsSync)
    cbObf:SetPoint("TOPLEFT", 8, -156)
    cbObf:SetWidth(260)

    local cbDup = CreateFlatCheckbox(parent, "Block duplicate spam (60s)",
        function() return NS.db.blockDuplicates end,
        function(v) NS.db.blockDuplicates = v end,
        "Suppresses repeated messages from the same sender in public/say/yell channels.",
        settingsSync)
    cbDup:SetPoint("TOPLEFT", 8, -180)
    cbDup:SetWidth(260)

    local cbFuzzy = CreateFlatCheckbox(parent, "Fuzzy duplicates (ignore numbers)",
        function() return NS.db.fuzzyDuplicates end,
        function(v) NS.db.fuzzyDuplicates = v end,
        "Strips numbers and punctuation when comparing duplicates so spammers cannot evade with 1/2/3.",
        settingsSync)
    cbFuzzy:SetPoint("TOPLEFT", 8, -204)
    cbFuzzy:SetWidth(260)

    -- Right column
    local cbIcons = CreateFlatCheckbox(parent, "Block raid-icon spam (3+ icons)",
        function() return NS.db.blockRaidIcons end,
        function(v) NS.db.blockRaidIcons = v end,
        "Blocks messages with 3 or more raid target icons such as {star}, {skull}, or {rt1}.",
        settingsSync)
    cbIcons:SetPoint("TOPLEFT", 282, -108)
    cbIcons:SetWidth(262)

    local cbCaps = CreateFlatCheckbox(parent, "Block ALL-CAPS spam",
        function() return NS.db.blockAllCaps end,
        function(v) NS.db.blockAllCaps = v end,
        "Blocks messages with 18+ letters where at least 80% are uppercase.",
        settingsSync)
    cbCaps:SetPoint("TOPLEFT", 282, -132)
    cbCaps:SetWidth(262)

    local cbNotify = CreateFlatCheckbox(parent, "Print chat notice when blocked",
        function() return NS.db.notifyBlocked end,
        function(v) NS.db.notifyBlocked = v end,
        "Prints a short system line every time ForeverFilter suppresses a message.",
        settingsSync)
    cbNotify:SetPoint("TOPLEFT", 282, -156)
    cbNotify:SetWidth(262)

    local cbBadge = CreateFlatCheckbox(parent, "Show floating badge button",
        function() return NS.db.showBadge end,
        function(v)
            NS.db.showBadge = v
            if UI.UpdateBadge then UI.UpdateBadge() end
        end,
        "Shows a draggable on-screen button with live blocked count (left-click open, right-click pause).",
        settingsSync)
    cbBadge:SetPoint("TOPLEFT", 282, -180)
    cbBadge:SetWidth(262)

    -- Action row
    local ieBtn = CreateFlatButton(parent, 140, 24, "Import / Export", function()
        UI.ShowImportExportDialog("export")
    end, true)
    ieBtn:SetPoint("TOPLEFT", 8, -244)

    local resetBtn = CreateFlatButton(parent, 140, 24, "Reset Defaults", function()
        Config.ResetDefaults()
        print("|cff4fd1ffForeverFilter:|r Settings reset to defaults.")
        UI.Refresh()
    end, false)
    resetBtn:SetPoint("LEFT", ieBtn, "RIGHT", 10, 0)

    -- Support Box (opt-in Buy Me a Coffee)
    local supBox = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    supBox:SetSize(552, 74)
    supBox:SetPoint("TOPLEFT", 0, -296)
    SetBackdropFlat(supBox, 0.08, 0.09, 0.12, 0.95, 0.95, 0.78, 0.20, 0.65, 1)

    local supTitle = supBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    supTitle:SetPoint("TOPLEFT", 12, -10)
    supTitle:SetText("|cffffd100Support ForeverFilter (Optional)|r")

    local supSub = supBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    supSub:SetPoint("TOPLEFT", 12, -26)
    supSub:SetText("100% free & open-source. Copy the Buy Me a Coffee link (Ctrl+C):")

    local urlWrap = CreateFlatEditBox(supBox, 398, 22, "")
    urlWrap:SetPoint("TOPLEFT", 12, -44)
    urlWrap.edit:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            self:SetText((NS.INFO and NS.INFO.donateURL) or "")
            self:HighlightText()
        end
    end)
    urlWrap.edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    table.insert(settingsSync, function()
        urlWrap.edit:SetText((NS.INFO and NS.INFO.donateURL) or "")
    end)

    local popBtn = CreateFlatButton(supBox, 120, 22, "Copy Link Popup", function()
        UI.ShowDonateDialog()
    end, false)
    popBtn:SetPoint("LEFT", urlWrap, "RIGHT", 8, 0)
end

local function BuildLogTab(parent)
    local testWrap = CreateFlatEditBox(parent, 464, 24, "Paste a sample message to test against your rules...")
    testWrap:SetPoint("TOPLEFT", 0, 0)

    local function RunTest()
        local sample = testWrap.edit:GetText() or ""
        if sample == "" then
            testResultText:SetText("|cff8899aaEnter a sample message above to test.|r")
            return
        end
        local blocked, reason, _, watchRule = Filter.TestMessage(sample, "TestPlayer", "Test", false)
        if blocked then
            testResultText:SetText("|cffff6666BLOCKED|r — matched " .. tostring(reason))
        elseif watchRule then
            testResultText:SetText("|cff44ff66ALLOWED + WATCH ALERT|r — matched watch: " .. tostring(watchRule.text))
        else
            local extra = reason and (" (" .. reason .. ")") or ""
            testResultText:SetText("|cff44ff66ALLOWED|r" .. extra)
        end
    end

    testWrap.edit:SetScript("OnEnterPressed", function(self)
        RunTest()
        self:ClearFocus()
    end)

    local testBtn = CreateFlatButton(parent, 82, 24, "Test Msg", RunTest, true)
    testBtn:SetPoint("LEFT", testWrap, "RIGHT", 6, 0)

    testResultText = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    testResultText:SetPoint("TOPLEFT", 2, -29)
    testResultText:SetWidth(548)
    testResultText:SetJustifyH("LEFT")
    testResultText:SetText("|cff8899aaTest bar does not modify chat or add to your log.|r")

    local logFrame = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    logFrame:SetSize(552, 294)
    logFrame:SetPoint("TOPLEFT", 0, -48)
    SetBackdropFlat(logFrame, 0.05, 0.07, 0.10, 0.92, 0.24, 0.32, 0.42, 0.9, 1)
    logFrame:EnableMouseWheel(true)
    logFrame:SetScript("OnMouseWheel", function(_, delta)
        logOffset = logOffset - delta
        RefreshLogTab()
    end)

    for i = 1, 8 do
        local row = CreateFrame("Frame", nil, logFrame, "BackdropTemplate")
        row:SetSize(536, 33)
        row:SetPoint("TOPLEFT", 8, -7 - (i - 1) * 35)
        SetBackdropFlat(row, 0.09, 0.11, 0.16, 0.92, 0.20, 0.26, 0.35, 0.65, 1)
        row:EnableMouse(true)

        local top = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        top:SetPoint("TOPLEFT", 6, -3)
        top:SetWidth(426)
        top:SetJustifyH("LEFT")
        row.top = top

        local bottom = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        bottom:SetPoint("TOPLEFT", 6, -17)
        bottom:SetWidth(426)
        bottom:SetJustifyH("LEFT")
        row.bottom = bottom

        local muteBtn = CreateFlatButton(row, 44, 20, "Mute", function()
            if row.entry and row.entry.sender then
                local ok, short = Config.MutePlayer(row.entry.sender, 0, "From Log")
                if ok then
                    print("|cff4fd1ffForeverFilter:|r Soft-muted |cffffd100" .. short .. "|r (Permanent).")
                    if UI.OnMutedUpdated then UI.OnMutedUpdated() end
                end
            end
        end, false)
        muteBtn:SetPoint("RIGHT", -6, 0)
        row.muteBtn = muteBtn

        local offBtn = CreateFlatButton(row, 36, 20, "|cffffbb66Off|r", function()
            if row.entry and row.entry.ruleText then
                local state = Config.ToggleKeyword(row.entry.ruleText)
                if state ~= nil then
                    print(string.format("|cff4fd1ffForeverFilter:|r Rule '|cffffd100%s|r' is now %s.",
                        row.entry.ruleText, state and "|cff44ff66ON|r" or "|cff8899aaOFF|r"))
                    if UI.Refresh then UI.Refresh() end
                end
            end
        end, false)
        offBtn:SetPoint("RIGHT", muteBtn, "LEFT", -4, 0)
        row.offBtn = offBtn

        row:SetScript("OnEnter", function(self)
            local e = self.entry
            if not e then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(string.format("[%s] [%s] %s", e.time or "?", e.channel or "?", e.sender or "?"), 1, 0.85, 0.2)
            GameTooltip:AddLine("Reason: " .. tostring(e.reason or "?"), 1, 0.5, 0.5)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(tostring(e.text or ""), 0.92, 0.92, 0.92, true)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)

        row:Hide()
        logRows[i] = row
    end

    logCountText = parent:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    logCountText:SetPoint("TOPLEFT", 2, -352)
    logCountText:SetText("Logged: 0 / 50")

    local clearLogBtn = CreateFlatButton(parent, 78, 20, "Clear Log", function()
        Filter.ClearLog()
        logOffset = 0
        RefreshLogTab()
    end, false)
    clearLogBtn:SetPoint("TOPRIGHT", 0, -348)

    local downBtn = CreateFlatButton(parent, 44, 20, "Down", function()
        logOffset = logOffset + 3
        RefreshLogTab()
    end, false)
    downBtn:SetPoint("RIGHT", clearLogBtn, "LEFT", -6, 0)

    local upBtn = CreateFlatButton(parent, 38, 20, "Up", function()
        logOffset = logOffset - 3
        RefreshLogTab()
    end, false)
    upBtn:SetPoint("RIGHT", downBtn, "LEFT", -4, 0)
end

local function BuildMainWindow()
    if mainFrame then
        return
    end

    mainFrame = CreateFrame("Frame", "ForeverFilterFrame", UIParent, "BackdropTemplate")
    mainFrame:SetSize(580, 476)
    mainFrame:SetPoint("CENTER")
    mainFrame:SetFrameStrata("HIGH")
    mainFrame:SetMovable(true)
    mainFrame:SetClampedToScreen(true)
    mainFrame:EnableMouse(true)
    mainFrame:RegisterForDrag("LeftButton")
    mainFrame:SetScript("OnDragStart", mainFrame.StartMoving)
    mainFrame:SetScript("OnDragStop", mainFrame.StopMovingOrSizing)
    SetBackdropFlat(mainFrame, 0.06, 0.08, 0.12, 0.96, 0.30, 0.45, 0.62, 0.95, 2)

    if UISpecialFrames then
        table.insert(UISpecialFrames, "ForeverFilterFrame")
    end

    -- Header
    local title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 14, -12)
    title:SetText("|cff4fd1ffForeverFilter|r  |cff8899aav" .. ((NS.INFO and NS.INFO.version) or "1.1.0") .. "|r")

    statusBtn = CreateFlatButton(mainFrame, 72, 22, "|cff44ff66ACTIVE|r", function()
        NS.db.enabled = not NS.db.enabled
        UpdateHeader()
        if UI.UpdateBadge then UI.UpdateBadge() end
    end, false)
    statusBtn:SetPoint("TOPLEFT", 198, -10)

    statsText = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statsText:SetPoint("LEFT", statusBtn, "RIGHT", 10, 0)
    statsText:SetText("Blocked: |cffffd1000|r  Watch: |cff44ff660|r")

    local closeBtn = CreateFlatButton(mainFrame, 24, 22, "X", function()
        mainFrame:Hide()
    end, false)
    closeBtn:SetPoint("TOPRIGHT", -12, -10)

    local coffeeBtn = CreateFlatButton(mainFrame, 64, 22, "|cffffd100Coffee|r", function()
        UI.ShowDonateDialog()
    end, false)
    coffeeBtn:SetPoint("RIGHT", closeBtn, "LEFT", -6, 0)

    -- Divider
    local div = mainFrame:CreateTexture(nil, "ARTWORK")
    div:SetPoint("TOPLEFT", 12, -38)
    div:SetSize(556, 1)
    div:SetColorTexture(0.28, 0.40, 0.56, 0.55)

    -- 5 Tabs (104px each, 8px spacing => 552px)
    local tabNames = { "Keywords", "Watchlist", "Mutes", "Settings", "Blocked Log" }
    for i, name in ipairs(tabNames) do
        local tb = CreateFlatButton(mainFrame, 104, 24, name, function()
            SelectTab(i)
        end, false)
        tb:SetPoint("TOPLEFT", 14 + (i - 1) * 112, -46)
        tabButtons[i] = tb

        local panel = CreateFrame("Frame", nil, mainFrame)
        panel:SetSize(552, 388)
        panel:SetPoint("TOPLEFT", 14, -78)
        panel:Hide()
        tabPanels[i] = panel
    end

    BuildKeywordsTab(tabPanels[1])
    BuildWatchlistTab(tabPanels[2])
    BuildMutesTab(tabPanels[3])
    BuildSettingsTab(tabPanels[4])
    BuildLogTab(tabPanels[5])

    mainFrame:SetScript("OnShow", function()
        UI.Refresh()
    end)

    mainFrame:Hide()
    SelectTab(1)
end

local function RegisterSettingsStub()
    if not Settings or not Settings.RegisterCanvasLayoutCategory or not Settings.RegisterAddOnCategory then
        return
    end
    local stub = CreateFrame("Frame", "ForeverFilterSettingsStub")
    local title = stub:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cff4fd1ffForeverFilter|r  |cff8899aav" .. ((NS.INFO and NS.INFO.version) or "1.1.0") .. "|r")

    local sub = stub:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    sub:SetPoint("TOPLEFT", 16, -44)
    sub:SetText("Custom keyword chat spam filter, watchlist alerts & soft-mute list for WoW Forever (16001).")

    local openBtn = CreateFlatButton(stub, 210, 28, "Open ForeverFilter Window", function()
        UI.Open(1)
    end, true)
    openBtn:SetPoint("TOPLEFT", 16, -78)

    local coffeeBtn = CreateFlatButton(stub, 160, 28, "|cffffd100Buy Me a Coffee|r", function()
        UI.ShowDonateDialog()
    end, false)
    coffeeBtn:SetPoint("LEFT", openBtn, "RIGHT", 10, 0)

    local hint = stub:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    hint:SetPoint("TOPLEFT", 16, -118)
    hint:SetText("Slash command: /ff  (or /foreverfilter)")

    local category = Settings.RegisterCanvasLayoutCategory(stub, "ForeverFilter")
    Settings.RegisterAddOnCategory(category)
end

function UI.Init()
    local ok, err = pcall(BuildMainWindow)
    if not ok then
        NS.lastError = tostring(err)
        print("|cff4fd1ffForeverFilter:|r UI init error: " .. tostring(err))
    end
    pcall(UI.InitBadge)
    pcall(RegisterSettingsStub)
end

function UI.Open(tabIndex)
    if not mainFrame then
        UI.Init()
    end
    if not mainFrame then
        return
    end
    if tabIndex then
        SelectTab(tabIndex)
    end
    mainFrame:Show()
    UI.Refresh()
end

function UI.Toggle()
    if not mainFrame then
        UI.Init()
    end
    if not mainFrame then
        return
    end
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        mainFrame:Show()
        UI.Refresh()
    end
end
