local ADDON_NAME, NS = ...

local UI = NS.UI or {}
NS.UI = UI

local Config = NS.Config

local donateDialog = nil
local importDialog = nil
local badgeBtn = nil

local function SetBackdropFlat(frame, bgR, bgG, bgB, bgA, brR, brG, brB, brA, edgeSize)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        edgeSize = edgeSize or 1,
    })
    frame:SetBackdropColor(bgR, bgG, bgB, bgA)
    frame:SetBackdropBorderColor(brR, brG, brB, brA)
end
UI.SetBackdropFlat = SetBackdropFlat

-- Zero-template flat button
local function CreateFlatButton(parent, w, h, label, onClick, isAccent)
    local btn = CreateFrame("Button", nil, parent, "BackdropTemplate")
    btn:SetSize(w, h)
    local brR, brG, brB = 0.30, 0.38, 0.50
    local bgR, bgG, bgB = 0.12, 0.15, 0.21
    if isAccent then
        brR, brG, brB = 0.25, 0.65, 0.90
        bgR, bgG, bgB = 0.10, 0.28, 0.42
    end
    SetBackdropFlat(btn, bgR, bgG, bgB, 0.95, brR, brG, brB, 0.9, 1)

    local fs = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER", 0, 0)
    fs:SetText(label)
    btn.label = fs

    btn:SetScript("OnEnter", function(self)
        self:SetBackdropColor(math.min(1, bgR + 0.08), math.min(1, bgG + 0.08), math.min(1, bgB + 0.08), 1)
    end)
    btn:SetScript("OnLeave", function(self)
        self:SetBackdropColor(bgR, bgG, bgB, 0.95)
    end)
    if onClick then
        btn:SetScript("OnClick", onClick)
    end
    return btn
end
UI.CreateFlatButton = CreateFlatButton

-- Zero-template flat checkbox
local function CreateFlatCheckbox(parent, label, getter, setter, tooltip, syncList)
    local row = CreateFrame("Button", nil, parent)
    row:SetSize(250, 20)

    local box = CreateFrame("Frame", nil, row, "BackdropTemplate")
    box:SetSize(16, 16)
    box:SetPoint("LEFT", 0, 0)
    SetBackdropFlat(box, 0.07, 0.09, 0.13, 1, 0.38, 0.48, 0.62, 0.95, 1)

    local check = box:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    check:SetPoint("CENTER", 0, 0)
    check:SetText("|cff4fd1ffX|r")

    local fs = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("LEFT", box, "RIGHT", 6, 0)
    fs:SetJustifyH("LEFT")
    fs:SetText(label)

    local function Sync()
        if getter() then
            check:Show()
            box:SetBackdropBorderColor(0.30, 0.72, 0.95, 1)
        else
            check:Hide()
            box:SetBackdropBorderColor(0.38, 0.48, 0.62, 0.9)
        end
    end

    row:SetScript("OnClick", function()
        setter(not getter())
        Sync()
        if UI.Refresh then UI.Refresh() end
    end)
    if tooltip then
        row:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(label, 1, 1, 1)
            GameTooltip:AddLine(tooltip, 0.85, 0.85, 0.85, true)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end

    if syncList then
        table.insert(syncList, Sync)
    end
    row.sync = Sync
    Sync()
    return row
end
UI.CreateFlatCheckbox = CreateFlatCheckbox

-- Zero-template flat edit box
local function CreateFlatEditBox(parent, w, h, placeholder)
    local wrap = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    wrap:SetSize(w, h)
    SetBackdropFlat(wrap, 0.05, 0.07, 0.10, 0.98, 0.28, 0.38, 0.50, 0.95, 1)

    local eb = CreateFrame("EditBox", nil, wrap)
    eb:SetPoint("TOPLEFT", 6, -2)
    eb:SetPoint("BOTTOMRIGHT", -6, 2)
    eb:SetFontObject(ChatFontNormal)
    eb:SetAutoFocus(false)
    eb:SetTextInsets(0, 0, 0, 0)
    eb:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    local ph = wrap:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
    ph:SetPoint("LEFT", 6, 0)
    ph:SetText(placeholder or "")

    eb:SetScript("OnTextChanged", function(self)
        local txt = self:GetText() or ""
        ph:SetShown(txt == "")
    end)

    wrap.edit = eb
    wrap.placeholder = ph
    return wrap
end
UI.CreateFlatEditBox = CreateFlatEditBox

function UI.ShowDonateDialog()
    if not donateDialog then
        donateDialog = CreateFrame("Frame", "ForeverFilterDonateDialog", UIParent, "BackdropTemplate")
        donateDialog:SetSize(410, 148)
        donateDialog:SetPoint("CENTER")
        donateDialog:SetFrameStrata("DIALOG")
        donateDialog:SetMovable(true)
        donateDialog:EnableMouse(true)
        donateDialog:RegisterForDrag("LeftButton")
        donateDialog:SetScript("OnDragStart", donateDialog.StartMoving)
        donateDialog:SetScript("OnDragStop", donateDialog.StopMovingOrSizing)
        SetBackdropFlat(donateDialog, 0.06, 0.08, 0.12, 0.97, 0.95, 0.78, 0.20, 0.95, 2)

        if UISpecialFrames then
            table.insert(UISpecialFrames, "ForeverFilterDonateDialog")
        end

        local header = donateDialog:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        header:SetPoint("TOP", 0, -14)
        header:SetText("|cffffd100Support ForeverFilter|r")

        local desc = donateDialog:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        desc:SetPoint("TOPLEFT", 20, -40)
        desc:SetPoint("TOPRIGHT", -20, -40)
        desc:SetJustifyH("CENTER")
        desc:SetText("ForeverFilter is 100% free and open-source.\nPress Ctrl+C to copy the Buy Me a Coffee link:")

        local urlWrap = CreateFlatEditBox(donateDialog, 356, 24, "")
        urlWrap:SetPoint("TOP", 0, -76)
        urlWrap.edit:SetScript("OnTextChanged", function(self, userInput)
            if userInput then
                self:SetText((NS.INFO and NS.INFO.donateURL) or "")
                self:HighlightText()
            end
        end)
        urlWrap.edit:SetScript("OnEditFocusGained", function(self)
            self:HighlightText()
        end)
        urlWrap.edit:SetScript("OnEscapePressed", function()
            donateDialog:Hide()
        end)
        donateDialog.urlEdit = urlWrap.edit

        local closeBtn = CreateFlatButton(donateDialog, 88, 22, "Close", function()
            donateDialog:Hide()
        end, false)
        closeBtn:SetPoint("BOTTOM", 0, 14)
    end

    donateDialog.urlEdit:SetText((NS.INFO and NS.INFO.donateURL) or "https://buymeacoffee.com/YOUR_USERNAME")
    donateDialog:Show()
    donateDialog.urlEdit:SetFocus()
    donateDialog.urlEdit:HighlightText()
end

function UI.ShowImportExportDialog(mode)
    if not importDialog then
        importDialog = CreateFrame("Frame", "ForeverFilterImportExportDialog", UIParent, "BackdropTemplate")
        importDialog:SetSize(468, 326)
        importDialog:SetPoint("CENTER")
        importDialog:SetFrameStrata("DIALOG")
        importDialog:SetMovable(true)
        importDialog:SetClampedToScreen(true)
        importDialog:EnableMouse(true)
        importDialog:RegisterForDrag("LeftButton")
        importDialog:SetScript("OnDragStart", importDialog.StartMoving)
        importDialog:SetScript("OnDragStop", importDialog.StopMovingOrSizing)
        SetBackdropFlat(importDialog, 0.06, 0.08, 0.12, 0.98, 0.30, 0.65, 0.90, 0.95, 2)

        if UISpecialFrames then
            table.insert(UISpecialFrames, "ForeverFilterImportExportDialog")
        end

        local header = importDialog:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        header:SetPoint("TOPLEFT", 14, -12)
        header:SetText("|cff4fd1ffImport / Export Lists|r")

        local sub = importDialog:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        sub:SetPoint("TOPLEFT", 14, -34)
        sub:SetWidth(440)
        sub:SetJustifyH("LEFT")
        sub:SetText("Supports ForeverFilter export tags (KW:, WL:, WATCH:) or plain keywords (one per line / comma).")

        -- Zero-XML-template scrollable multi-line EditBox
        local boxWrap = CreateFrame("Frame", nil, importDialog, "BackdropTemplate")
        boxWrap:SetSize(440, 196)
        boxWrap:SetPoint("TOPLEFT", 14, -52)
        SetBackdropFlat(boxWrap, 0.04, 0.05, 0.08, 0.98, 0.28, 0.38, 0.50, 0.95, 1)

        local scroll = CreateFrame("ScrollFrame", nil, boxWrap)
        scroll:SetPoint("TOPLEFT", 6, -6)
        scroll:SetPoint("BOTTOMRIGHT", -6, 6)
        scroll:EnableMouseWheel(true)
        scroll:SetScript("OnMouseWheel", function(self, delta)
            local cur = self:GetVerticalScroll() or 0
            local maxScroll = self:GetVerticalScrollRange() or 0
            local nextScroll = cur - (delta * 28)
            if nextScroll < 0 then nextScroll = 0 end
            if nextScroll > maxScroll then nextScroll = maxScroll end
            self:SetVerticalScroll(nextScroll)
        end)

        local eb = CreateFrame("EditBox", nil, scroll)
        eb:SetMultiLine(true)
        eb:SetAutoFocus(false)
        eb:SetMaxLetters(16000)
        eb:SetWidth(420)
        eb:SetFontObject(ChatFontNormal)
        eb:SetScript("OnEscapePressed", function(self)
            self:ClearFocus()
        end)
        eb:SetScript("OnCursorChanged", function(self, _, y, _, height)
            local cur = scroll:GetVerticalScroll() or 0
            local viewH = scroll:GetHeight() or 180
            local top = -y
            if top < cur then
                scroll:SetVerticalScroll(math.max(0, top))
            elseif top + (height or 14) > cur + viewH then
                scroll:SetVerticalScroll(math.max(0, top + (height or 14) - viewH))
            end
        end)
        scroll:SetScrollChild(eb)
        importDialog.edit = eb
        importDialog.scroll = scroll

        local status = importDialog:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        status:SetPoint("TOPLEFT", 14, -256)
        status:SetWidth(440)
        status:SetJustifyH("LEFT")
        status:SetText("|cff8899aaClick Load Export to copy your rules, or paste and click Import.|r")
        importDialog.status = status

        local loadBtn = CreateFlatButton(importDialog, 98, 24, "Load Export", function()
            local data = Config.ExportLists()
            eb:SetText(data)
            eb:SetFocus()
            eb:HighlightText()
            scroll:SetVerticalScroll(0)
            status:SetText("|cff4fd1ffLoaded current rules. Press Ctrl+C to copy.|r")
        end, false)
        loadBtn:SetPoint("BOTTOMLEFT", 14, 14)

        local mergeBtn = CreateFlatButton(importDialog, 114, 24, "Import (Merge)", function()
            local kw, wl, watch = Config.ImportLists(eb:GetText() or "", false)
            status:SetText(string.format("|cff44ff66Merged:|r +%d keyword(s), +%d whitelist, +%d watch.", kw, wl, watch))
            if UI.Refresh then UI.Refresh() end
            UI.UpdateBadge()
        end, true)
        mergeBtn:SetPoint("LEFT", loadBtn, "RIGHT", 8, 0)

        local replaceBtn = CreateFlatButton(importDialog, 122, 24, "|cffffbb66Import (Replace)|r", function()
            local kw, wl, watch = Config.ImportLists(eb:GetText() or "", true)
            status:SetText(string.format("|cffffd100Replaced:|r %d keyword(s), %d whitelist, %d watch.", kw, wl, watch))
            if UI.Refresh then UI.Refresh() end
            UI.UpdateBadge()
        end, false)
        replaceBtn:SetPoint("LEFT", mergeBtn, "RIGHT", 8, 0)

        local closeBtn = CreateFlatButton(importDialog, 82, 24, "Close", function()
            importDialog:Hide()
        end, false)
        closeBtn:SetPoint("BOTTOMRIGHT", -14, 14)
    end

    importDialog:Show()
    if mode == "export" then
        importDialog.edit:SetText(Config.ExportLists())
        importDialog.edit:SetFocus()
        importDialog.edit:HighlightText()
        importDialog.scroll:SetVerticalScroll(0)
        importDialog.status:SetText("|cff4fd1ffLoaded current rules. Press Ctrl+C to copy.|r")
    else
        importDialog.edit:SetFocus()
        importDialog.status:SetText("|cff8899aaPaste rules above and click Merge or Replace.|r")
    end
end

function UI.UpdateBadge()
    if not badgeBtn or not NS.db then
        return
    end
    if not NS.db.showBadge then
        badgeBtn:Hide()
        return
    end
    local blocked = NS.stats.blocked or 0
    if NS.db.enabled then
        badgeBtn.label:SetText(string.format("|cff44ff66FF|r %d", blocked))
        badgeBtn:SetBackdropBorderColor(0.25, 0.78, 0.38, 0.9)
    else
        badgeBtn.label:SetText(string.format("|cffff6666FF|r %d", blocked))
        badgeBtn:SetBackdropBorderColor(0.85, 0.28, 0.28, 0.9)
    end
    badgeBtn:Show()
end

function UI.InitBadge()
    if badgeBtn then
        UI.UpdateBadge()
        return
    end

    badgeBtn = CreateFrame("Button", "ForeverFilterBadge", UIParent, "BackdropTemplate")
    badgeBtn:SetSize(66, 22)
    badgeBtn:SetFrameStrata("HIGH")
    badgeBtn:SetMovable(true)
    badgeBtn:SetClampedToScreen(true)
    badgeBtn:EnableMouse(true)
    badgeBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    badgeBtn:RegisterForDrag("LeftButton")
    SetBackdropFlat(badgeBtn, 0.06, 0.08, 0.12, 0.92, 0.25, 0.78, 0.38, 0.9, 1)

    local pos = NS.db and NS.db.badgePos
    if type(pos) == "table" and pos.point and pos.relPoint then
        badgeBtn:SetPoint(pos.point, UIParent, pos.relPoint, pos.x or -180, pos.y or -160)
    else
        badgeBtn:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -180, -160)
    end

    local fs = badgeBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    fs:SetPoint("CENTER", 0, 0)
    fs:SetText("|cff44ff66FF|r 0")
    badgeBtn.label = fs

    badgeBtn:SetScript("OnDragStart", function(self)
        self:StartMoving()
    end)
    badgeBtn:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if NS.db then
            local point, _, relPoint, x, y = self:GetPoint(1)
            NS.db.badgePos = { point = point, relPoint = relPoint, x = x, y = y }
        end
    end)
    badgeBtn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            if NS.db then
                NS.db.enabled = not NS.db.enabled
                print("|cff4fd1ffForeverFilter:|r Filter " .. (NS.db.enabled and "|cff44ff66ACTIVE|r" or "|cffff6666PAUSED|r"))
                UI.UpdateBadge()
                if UI.Refresh then UI.Refresh() end
            end
        else
            if UI.Toggle then UI.Toggle() end
        end
    end)
    badgeBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cff4fd1ffForeverFilter|r", 1, 1, 1)
        if NS.db then
            GameTooltip:AddLine("Status: " .. (NS.db.enabled and "|cff44ff66ACTIVE|r" or "|cffff6666PAUSED|r"), 0.9, 0.9, 0.9)
            GameTooltip:AddLine(string.format("Blocked: %d  |  Watch hits: %d", NS.stats.blocked or 0, NS.stats.watchHits or 0), 0.9, 0.9, 0.9)
            GameTooltip:AddLine(string.format("Keywords: %d  |  Muted: %d", #(NS.db.keywords or {}), Config.CountMuted()), 0.8, 0.8, 0.8)
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Left-click: Open window", 0.65, 0.85, 1)
        GameTooltip:AddLine("Right-click: Pause / resume", 0.65, 0.85, 1)
        GameTooltip:AddLine("Drag: Move badge", 0.65, 0.85, 1)
        GameTooltip:Show()
    end)
    badgeBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    UI.UpdateBadge()
end
