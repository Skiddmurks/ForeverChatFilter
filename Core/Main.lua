local ADDON_NAME, NS = ...

local Config = NS.Config
local Filter = NS.Filter
local UI = NS.UI

local function Print(msg)
    print("|cff4fd1ffForeverFilter:|r " .. tostring(msg))
end

local eventFrame = CreateFrame("Frame", "ForeverFilterEventFrame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("GUILD_ROSTER_UPDATE")
eventFrame:RegisterEvent("FRIENDLIST_UPDATE")
eventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")
pcall(eventFrame.RegisterEvent, eventFrame, "BN_FRIEND_INFO_CHANGED")

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON_NAME then
            Config.Init()
            Filter.Register()
            UI.Init()
        end
        return
    end

    if event == "PLAYER_LOGIN" then
        Filter.Register()
        Filter.RebuildGuildCache()
        Filter.RebuildFriendCache()
        Filter.RebuildBNetCache()
        Filter.RebuildGroupCache()
        if C_GuildInfo and C_GuildInfo.GuildRoster then
            pcall(C_GuildInfo.GuildRoster)
        elseif GuildRoster then
            pcall(GuildRoster)
        end
        Print(string.format("Loaded v%s (Interface 16001) — %d keyword(s), %d watch, %d muted. Type /ff to open.",
            (NS.INFO and NS.INFO.version) or "1.1.0",
            #(NS.db and NS.db.keywords or {}),
            #(NS.db and NS.db.watchlist or {}),
            Config.CountMuted()))
        return
    end

    if event == "GUILD_ROSTER_UPDATE" then
        Filter.RebuildGuildCache()
        return
    end

    if event == "FRIENDLIST_UPDATE" then
        Filter.RebuildFriendCache()
        return
    end

    if event == "GROUP_ROSTER_UPDATE" then
        Filter.RebuildGroupCache()
        return
    end

    if event == "BN_FRIEND_INFO_CHANGED" then
        Filter.RebuildBNetCache()
        return
    end
end)

-- Slash commands: /ff and /foreverfilter
SLASH_FOREVERFILTER1 = "/ff"
SLASH_FOREVERFILTER2 = "/foreverfilter"

SlashCmdList["FOREVERFILTER"] = function(rawMsg)
    local msg = Config.Trim(rawMsg or "")
    local cmd, rest = msg:match("^(%S+)%s*(.*)$")
    cmd = string.lower(cmd or "")
    rest = Config.Trim(rest or "")

    if cmd == "" or cmd == "open" or cmd == "config" or cmd == "ui" then
        UI.Toggle()
    elseif cmd == "add" then
        if rest == "" then
            Print("Usage: /ff add <keyword>  (use = for whole word, + for combo)")
            return
        end
        local whole = false
        if rest:sub(1, 1) == "=" then
            whole = true
            rest = Config.Trim(rest:sub(2))
        end
        local ok, info = Config.AddKeyword(rest, whole, true)
        if ok then
            Print("Added keyword: |cffffd100" .. info .. "|r" .. (whole and " (whole word)" or ""))
            UI.Refresh()
        else
            Print("Could not add: " .. tostring(info))
        end
    elseif cmd == "remove" or cmd == "rm" or cmd == "del" then
        if rest == "" then
            Print("Usage: /ff remove <keyword>")
            return
        end
        if Config.RemoveKeyword(rest) then
            Print("Removed keyword: |cffffd100" .. rest .. "|r")
            UI.Refresh()
        else
            Print("Keyword not found: " .. rest)
        end
    elseif cmd == "allow" or cmd == "whitelist" or cmd == "wl" then
        if rest == "" then
            Print("Usage: /ff allow <word>")
            return
        end
        local ok, info = Config.AddWhitelist(rest)
        if ok then
            Print("Added to whitelist: |cff77ee99" .. info .. "|r")
            UI.Refresh()
        else
            Print("Could not whitelist: " .. tostring(info))
        end
    elseif cmd == "watch" then
        if rest == "" then
            UI.Open(2)
            Print("Usage: /ff watch <keyword>  (use = for whole word, + for combo)")
            return
        end
        local whole = false
        if rest:sub(1, 1) == "=" then
            whole = true
            rest = Config.Trim(rest:sub(2))
        end
        local ok, info = Config.AddWatch(rest, whole, true)
        if ok then
            Print("Added watch rule: |cff44ff66" .. info .. "|r" .. (whole and " (whole word)" or ""))
            UI.Refresh()
        else
            Print("Could not add watch rule: " .. tostring(info))
        end
    elseif cmd == "mute" then
        if rest == "" then
            UI.Open(3)
            Print("Usage: /ff mute <player> [minutes]")
            return
        end
        local target, minsStr = rest:match("^(%S+)%s*(%d*)$")
        local mins = tonumber(minsStr) or 0
        local ok, short = Config.MutePlayer(target or rest, mins, "Manual")
        if ok then
            local durLabel = (mins > 0) and (mins .. "m") or "Permanent"
            Print(string.format("Soft-muted |cffffd100%s|r (%s).", short, durLabel))
            UI.Refresh()
        else
            Print("Could not mute: " .. tostring(short))
        end
    elseif cmd == "unmute" then
        if rest == "" then
            Print("Usage: /ff unmute <player>")
            return
        end
        if Config.UnmutePlayer(rest) then
            Print("Unmuted: |cffffd100" .. rest .. "|r")
            UI.Refresh()
        else
            Print("Player not found in soft-mute list: " .. rest)
        end
    elseif cmd == "badge" then
        if NS.db then
            NS.db.showBadge = not NS.db.showBadge
            Print("Floating badge " .. (NS.db.showBadge and "|cff44ff66SHOWN|r" or "|cffff6666HIDDEN|r"))
            if UI.UpdateBadge then UI.UpdateBadge() end
            UI.Refresh()
        end
    elseif cmd == "export" then
        UI.ShowImportExportDialog("export")
    elseif cmd == "import" then
        UI.ShowImportExportDialog("import")
    elseif cmd == "list" then
        local kws = NS.db and NS.db.keywords or {}
        local wls = NS.db and NS.db.whitelist or {}
        local watches = NS.db and NS.db.watchlist or {}
        local mutes = Config.GetMutedList()
        Print(string.format("Keywords (%d):", #kws))
        for i, entry in ipairs(kws) do
            print(string.format("  %d. %s%s%s (%dx)", i, entry.text or "?", entry.wholeWord and " [WORD]" or "", entry.enabled == false and " [OFF]" or "", entry.hits or 0))
        end
        if #wls > 0 then
            print("  Whitelist: " .. table.concat(wls, ", "))
        end
        if #watches > 0 then
            print(string.format("  Watchlist (%d):", #watches))
            for i, entry in ipairs(watches) do
                print(string.format("    %d. %s%s (%dx)", i, entry.text or "?", entry.enabled == false and " [OFF]" or "", entry.hits or 0))
            end
        end
        if #mutes > 0 then
            local names = {}
            for _, m in ipairs(mutes) do
                table.insert(names, m.name)
            end
            print("  Muted: " .. table.concat(names, ", "))
        end
    elseif cmd == "log" then
        UI.Open(5)
        local logs = NS.blockedLog or {}
        Print("Last blocked messages (" .. #logs .. " logged):")
        for i = 1, math.min(5, #logs) do
            local e = logs[i]
            print(string.format("  [%s][%s] %s (%s): %s", e.time or "?", e.channel or "?", e.sender or "?", e.reason or "?", e.text or ""))
        end
    elseif cmd == "test" then
        if rest == "" then
            Print("Usage: /ff test <sample message>")
            return
        end
        local blocked, reason, _, watchRule = Filter.TestMessage(rest, "TestPlayer", "Test", false)
        if blocked then
            Print("|cffff6666BLOCKED|r — matched " .. tostring(reason))
        elseif watchRule then
            Print("|cff44ff66ALLOWED + WATCH ALERT|r — matched watch: " .. tostring(watchRule.text))
        else
            Print("|cff44ff66ALLOWED|r" .. (reason and (" (" .. reason .. ")") or ""))
        end
    elseif cmd == "toggle" then
        NS.db.enabled = not NS.db.enabled
        Print("Filter " .. (NS.db.enabled and "|cff44ff66ACTIVE|r" or "|cffff6666PAUSED|r"))
        UI.Refresh()
    elseif cmd == "support" or cmd == "donate" or cmd == "coffee" then
        local url = (NS.INFO and NS.INFO.donateURL) or "https://buymeacoffee.com/YOUR_USERNAME"
        Print("Buy Me a Coffee: " .. url)
        UI.ShowDonateDialog()
    elseif cmd == "debug" then
        local ver, build, _, iface = "?", "?", "?", "?"
        if GetBuildInfo then
            ver, build, _, iface = GetBuildInfo()
        end
        Print("Debug Diagnostics:")
        print(string.format("  Client: %s (%s) | Interface: %s", tostring(ver), tostring(build), tostring(iface)))
        print(string.format("  Filter API: %s | Registered: %s", tostring(Filter.apiUsed), tostring(Filter.registered)))
        print(string.format("  Enabled: %s | Keywords: %d | Watch: %d | Whitelist: %d | Muted: %d",
            tostring(NS.db.enabled), #NS.db.keywords, #NS.db.watchlist, #NS.db.whitelist, Config.CountMuted()))
        print(string.format("  Blocked: %d | Watch hits: %d | Logged: %d | Secret skipped: %d",
            NS.stats.blocked or 0, NS.stats.watchHits or 0, #NS.blockedLog, NS.stats.secretSkipped or 0))
        print(string.format("  Last error: %s", tostring(NS.lastError or "none")))
    else
        Print("Commands:")
        print("  /ff - Open/close ForeverFilter window")
        print("  /ff add <keyword> - Block keyword (= whole word, + combo)")
        print("  /ff remove <keyword> - Remove keyword")
        print("  /ff allow <word> - Add whitelist word")
        print("  /ff watch <keyword> - Add Watchlist alert rule")
        print("  /ff mute <player> [mins] - Soft-mute player")
        print("  /ff unmute <player> - Remove soft-mute")
        print("  /ff badge - Show/hide floating counter badge")
        print("  /ff export | /ff import - Open Import/Export dialog")
        print("  /ff list - List keywords, whitelist, watch & mutes")
        print("  /ff log - Open Blocked Log tab")
        print("  /ff test <msg> - Test a sample message")
        print("  /ff toggle - Pause/resume filtering")
        print("  /ff debug - Print diagnostics")
        print("  /ff support - Copy Buy Me a Coffee link")
    end
end
