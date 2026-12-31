local ADDON_NAME, NS = ...

local Config = {}
NS.Config = Config

NS.INFO = {
    version = "1.1.0",
    donateURL = "https://buymeacoffee.com/YOUR_USERNAME",
}

NS.DEFAULTS = {
    enabled = true,
    keywords = {}, -- array of { text = "wts + boost", wholeWord = false, enabled = true, hits = 0 }
    whitelist = {}, -- array of strings
    watchlist = {}, -- array of { text = "lfm + brd", wholeWord = false, enabled = true, hits = 0 }
    mutedPlayers = {}, -- [lowerShortName] = { name = shortName, expiresAt = 0, reason = "Manual" }
    channels = {
        public = true,
        sayYell = true,
        whisper = false,
        emote = false,
        channelMode = "all", -- "all" | "only" | "exclude"
        channelList = "trade, services, lookingforgroup, world",
    },
    protectFriendsGuild = true,
    protectGroup = true,
    antiObfuscation = true,
    blockDuplicates = true,
    fuzzyDuplicates = true,
    duplicateWindow = 60,
    blockRaidIcons = false,
    raidIconLimit = 3,
    blockAllCaps = false,
    autoMuteEnabled = false,
    autoMuteThreshold = 3,
    autoMuteMinutes = 30,
    watchSound = true,
    watchPrint = true,
    notifyBlocked = false,
    showBadge = true,
    badgePos = nil,
}

NS.PRESETS = {
    boosts = {
        "wts boost",
        "selling boost",
        "carry run",
        "mara boost",
        "sm boost",
        "zg boost",
        "afk xp",
        "per run",
        "wts + stockades",
        "wts + strath",
    },
    summons = {
        "wts summon",
        "selling summon",
        "clickers ready",
        "summon to",
        "portals to",
        "wts + portal",
    },
    rmt = {
        "cheap gold",
        "buy gold",
        "www.",
        ".com",
        "discord.gg/",
        "twitch.tv/",
    },
    guild = {
        "is recruiting",
        "recruiting all",
        "semi-hardcore",
        "raid times",
    },
    gdkp = {
        "gdkp",
        "gbids",
        "split run",
        "min bid",
        "buyer + run",
        "carry + pot",
    },
    layers = {
        "layer pls",
        "layer please",
        "inv layer",
        "need layer",
        "layer hop",
    },
    services = {
        "wts + enchant",
        "wts + port",
        "wts + water",
        "wts + lockbox",
        "wts + dmt",
        "dm tribute + buff",
    },
}

local function Trim(s)
    if type(s) ~= "string" then
        return ""
    end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end
Config.Trim = Trim

local function StripRealm(name)
    if type(name) ~= "string" or name == "" then
        return ""
    end
    local short = name:match("^([^%-]+)")
    return short or name
end
Config.StripRealm = StripRealm

local function CopyDefaults(dst, src)
    if type(dst) ~= "table" then
        dst = {}
    end
    for k, v in pairs(src) do
        if type(v) == "table" then
            dst[k] = CopyDefaults(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
    return dst
end

local function NormalizeRuleList(list)
    if type(list) ~= "table" then
        return {}
    end
    for i = #list, 1, -1 do
        local entry = list[i]
        if type(entry) ~= "table" or type(entry.text) ~= "string" or Trim(entry.text) == "" then
            table.remove(list, i)
        else
            entry.text = string.lower(Trim(entry.text))
            entry.wholeWord = entry.wholeWord and true or false
            if entry.enabled == nil then
                entry.enabled = true
            else
                entry.enabled = entry.enabled and true or false
            end
            if type(entry.hits) ~= "number" then
                entry.hits = 0
            end
        end
    end
    return list
end

local function NowUnix()
    if time then
        return time()
    end
    return 0
end

function Config.Init()
    ForeverFilterDB = CopyDefaults(ForeverFilterDB, NS.DEFAULTS)
    ForeverFilterDB.keywords = NormalizeRuleList(ForeverFilterDB.keywords)
    ForeverFilterDB.watchlist = NormalizeRuleList(ForeverFilterDB.watchlist)
    if type(ForeverFilterDB.whitelist) ~= "table" then
        ForeverFilterDB.whitelist = {}
    end
    if type(ForeverFilterDB.mutedPlayers) ~= "table" then
        ForeverFilterDB.mutedPlayers = {}
    end
    if type(ForeverFilterDB.channels) ~= "table" then
        ForeverFilterDB.channels = CopyDefaults({}, NS.DEFAULTS.channels)
    end
    local mode = ForeverFilterDB.channels.channelMode
    if mode ~= "all" and mode ~= "only" and mode ~= "exclude" then
        ForeverFilterDB.channels.channelMode = "all"
    end
    NS.db = ForeverFilterDB
    Config.PruneExpiredMutes()
end

local function AddRule(list, rawText, wholeWord, isEnabled)
    if type(list) ~= "table" then
        return false, "DB not ready"
    end
    local text = string.lower(Trim(rawText))
    if text == "" then
        return false, "Empty rule"
    end
    for _, entry in ipairs(list) do
        if string.lower(entry.text or "") == text then
            if wholeWord ~= nil then
                entry.wholeWord = wholeWord and true or false
            end
            if isEnabled ~= nil then
                entry.enabled = isEnabled and true or false
            end
            return false, "Already exists"
        end
    end
    table.insert(list, {
        text = text,
        wholeWord = wholeWord and true or false,
        enabled = (isEnabled ~= false),
        hits = 0,
    })
    return true, text
end

local function RemoveRule(list, textOrIndex)
    if type(list) ~= "table" then
        return false
    end
    if type(textOrIndex) == "number" then
        if list[textOrIndex] then
            table.remove(list, textOrIndex)
            return true
        end
        return false
    end
    local target = string.lower(Trim(textOrIndex))
    if target == "" then
        return false
    end
    for i = #list, 1, -1 do
        if string.lower(list[i].text or "") == target then
            table.remove(list, i)
            return true
        end
    end
    return false
end

local function ToggleRule(list, textOrIndex)
    if type(list) ~= "table" then
        return nil
    end
    if type(textOrIndex) == "number" then
        local entry = list[textOrIndex]
        if entry then
            entry.enabled = not (entry.enabled ~= false)
            return entry.enabled
        end
        return nil
    end
    local target = string.lower(Trim(textOrIndex))
    if target == "" then
        return nil
    end
    for _, entry in ipairs(list) do
        if string.lower(entry.text or "") == target then
            entry.enabled = not (entry.enabled ~= false)
            return entry.enabled
        end
    end
    return nil
end

function Config.AddKeyword(rawText, wholeWord, isEnabled)
    if not NS.db then
        return false, "DB not ready"
    end
    return AddRule(NS.db.keywords, rawText, wholeWord, isEnabled)
end

function Config.RemoveKeyword(textOrIndex)
    if not NS.db then
        return false
    end
    return RemoveRule(NS.db.keywords, textOrIndex)
end

function Config.ToggleKeyword(textOrIndex)
    if not NS.db then
        return nil
    end
    return ToggleRule(NS.db.keywords, textOrIndex)
end

function Config.AddWatch(rawText, wholeWord, isEnabled)
    if not NS.db then
        return false, "DB not ready"
    end
    return AddRule(NS.db.watchlist, rawText, wholeWord, isEnabled)
end

function Config.RemoveWatch(textOrIndex)
    if not NS.db then
        return false
    end
    return RemoveRule(NS.db.watchlist, textOrIndex)
end

function Config.ToggleWatch(textOrIndex)
    if not NS.db then
        return nil
    end
    return ToggleRule(NS.db.watchlist, textOrIndex)
end

function Config.AddWhitelist(rawText)
    if not NS.db then
        return false, "DB not ready"
    end
    local text = string.lower(Trim(rawText))
    if text == "" then
        return false, "Empty word"
    end
    for _, existing in ipairs(NS.db.whitelist) do
        if string.lower(existing) == text then
            return false, "Already exists"
        end
    end
    table.insert(NS.db.whitelist, text)
    return true, text
end

function Config.RemoveWhitelist(textOrIndex)
    if not NS.db then
        return false
    end
    if type(textOrIndex) == "number" then
        if NS.db.whitelist[textOrIndex] then
            table.remove(NS.db.whitelist, textOrIndex)
            return true
        end
        return false
    end
    local target = string.lower(Trim(textOrIndex))
    if target == "" then
        return false
    end
    for i = #NS.db.whitelist, 1, -1 do
        if string.lower(NS.db.whitelist[i]) == target then
            table.remove(NS.db.whitelist, i)
            return true
        end
    end
    return false
end

function Config.MutePlayer(rawName, minutes, reason)
    if not NS.db then
        return false, "DB not ready"
    end
    local short = Trim(StripRealm(rawName))
    if short == "" or short == "?" then
        return false, "Invalid player name"
    end
    local key = string.lower(short)
    local expiresAt = 0
    if type(minutes) == "number" and minutes > 0 then
        expiresAt = NowUnix() + math.floor(minutes * 60)
    end
    NS.db.mutedPlayers[key] = {
        name = short,
        expiresAt = expiresAt,
        reason = (type(reason) == "string" and reason ~= "") and reason or "Manual",
    }
    return true, short, expiresAt
end

function Config.UnmutePlayer(rawName)
    if not NS.db then
        return false
    end
    local key = string.lower(Trim(StripRealm(rawName)))
    if key == "" then
        return false
    end
    if NS.db.mutedPlayers[key] then
        NS.db.mutedPlayers[key] = nil
        return true
    end
    return false
end

function Config.PruneExpiredMutes()
    if not NS.db or type(NS.db.mutedPlayers) ~= "table" then
        return 0
    end
    local now = NowUnix()
    local removed = 0
    for key, info in pairs(NS.db.mutedPlayers) do
        if type(info) ~= "table" then
            NS.db.mutedPlayers[key] = nil
            removed = removed + 1
        elseif type(info.expiresAt) == "number" and info.expiresAt > 0 and now >= info.expiresAt then
            NS.db.mutedPlayers[key] = nil
            removed = removed + 1
        end
    end
    return removed
end

function Config.GetMutedList()
    Config.PruneExpiredMutes()
    local list = {}
    if not NS.db or type(NS.db.mutedPlayers) ~= "table" then
        return list
    end
    for key, info in pairs(NS.db.mutedPlayers) do
        table.insert(list, {
            key = key,
            name = info.name or key,
            expiresAt = info.expiresAt or 0,
            reason = info.reason or "Manual",
        })
    end
    table.sort(list, function(a, b)
        return string.lower(a.name or "") < string.lower(b.name or "")
    end)
    return list
end

function Config.CountMuted()
    Config.PruneExpiredMutes()
    local count = 0
    if NS.db and type(NS.db.mutedPlayers) == "table" then
        for _ in pairs(NS.db.mutedPlayers) do
            count = count + 1
        end
    end
    return count
end

function Config.ApplyPreset(presetKey)
    local words = NS.PRESETS[presetKey]
    if not words or not NS.db then
        return 0
    end
    local added = 0
    for _, w in ipairs(words) do
        local ok = Config.AddKeyword(w, false, true)
        if ok then
            added = added + 1
        end
    end
    return added
end

function Config.ExportLists()
    if not NS.db then
        return ""
    end
    local lines = { "# ForeverFilter Export v1" }
    for _, entry in ipairs(NS.db.keywords or {}) do
        local tag = "KW:"
        if entry.wholeWord and entry.enabled == false then
            tag = "KW_WORD_OFF:"
        elseif entry.wholeWord then
            tag = "KW_WORD:"
        elseif entry.enabled == false then
            tag = "KW_OFF:"
        end
        table.insert(lines, tag .. (entry.text or ""))
    end
    for _, word in ipairs(NS.db.whitelist or {}) do
        table.insert(lines, "WL:" .. word)
    end
    for _, entry in ipairs(NS.db.watchlist or {}) do
        local tag = "WATCH:"
        if entry.wholeWord and entry.enabled == false then
            tag = "WATCH_WORD_OFF:"
        elseif entry.wholeWord then
            tag = "WATCH_WORD:"
        elseif entry.enabled == false then
            tag = "WATCH_OFF:"
        end
        table.insert(lines, tag .. (entry.text or ""))
    end
    return table.concat(lines, "\n")
end

function Config.ImportLists(rawText, replaceExisting)
    if not NS.db then
        return 0, 0, 0
    end
    if replaceExisting then
        wipe(NS.db.keywords)
        wipe(NS.db.whitelist)
        wipe(NS.db.watchlist)
    end
    local addedKw, addedWl, addedWatch = 0, 0, 0
    local text = (rawText or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    for rawLine in (text .. "\n"):gmatch("([^\n]*)\n") do
        local line = Trim(rawLine)
        if line ~= "" and line:sub(1, 1) ~= "#" then
            if line:sub(1, 12) == "KW_WORD_OFF:" then
                if Config.AddKeyword(line:sub(13), true, false) then addedKw = addedKw + 1 end
            elseif line:sub(1, 8) == "KW_WORD:" then
                if Config.AddKeyword(line:sub(9), true, true) then addedKw = addedKw + 1 end
            elseif line:sub(1, 7) == "KW_OFF:" then
                if Config.AddKeyword(line:sub(8), false, false) then addedKw = addedKw + 1 end
            elseif line:sub(1, 3) == "KW:" then
                if Config.AddKeyword(line:sub(4), false, true) then addedKw = addedKw + 1 end
            elseif line:sub(1, 3) == "WL:" then
                if Config.AddWhitelist(line:sub(4)) then addedWl = addedWl + 1 end
            elseif line:sub(1, 15) == "WATCH_WORD_OFF:" then
                if Config.AddWatch(line:sub(16), true, false) then addedWatch = addedWatch + 1 end
            elseif line:sub(1, 11) == "WATCH_WORD:" then
                if Config.AddWatch(line:sub(12), true, true) then addedWatch = addedWatch + 1 end
            elseif line:sub(1, 10) == "WATCH_OFF:" then
                if Config.AddWatch(line:sub(11), false, false) then addedWatch = addedWatch + 1 end
            elseif line:sub(1, 6) == "WATCH:" then
                if Config.AddWatch(line:sub(7), false, true) then addedWatch = addedWatch + 1 end
            else
                -- Plain unprefixed line: support comma-separated or single keyword
                for part in (line .. ","):gmatch("([^,]*),") do
                    local kw = Trim(part)
                    if kw ~= "" then
                        if Config.AddKeyword(kw, false, true) then
                            addedKw = addedKw + 1
                        end
                    end
                end
            end
        end
    end
    return addedKw, addedWl, addedWatch
end

function Config.ResetDefaults()
    local savedBadgePos = NS.db and NS.db.badgePos or nil
    ForeverFilterDB = CopyDefaults({}, NS.DEFAULTS)
    ForeverFilterDB.badgePos = savedBadgePos
    NS.db = ForeverFilterDB
end
