local ADDON_NAME, NS = ...

local Filter = {}
NS.Filter = Filter

NS.blockedLog = {}
NS.watchLog = {}
NS.stats = {
    blocked = 0,
    watchHits = 0,
    secretSkipped = 0,
}

Filter.apiUsed = "none"
Filter.registered = false

local MAX_LOG = 50
local MAX_WATCH_LOG = 30
local AUTO_MUTE_STRIKE_WINDOW = 300
local WATCH_DEDUP_WINDOW = 15

local guildMembers = {}
local friendMembers = {}
local bnetMembers = {}
local groupMembers = {}
local recentMessages = {} -- [senderLower] = { key = dupKey, time = GetTime() }
local recentWatchAlerts = {} -- [senderLower .. "\0" .. clean] = GetTime()
local strikeTracker = {} -- [senderLower] = { t1, t2, ... }

-- Strict WoW 12.0 / Forever (16001) SecretInChatMessagingLockdown guard
local function IsAccessibleString(v)
    if v == nil then
        return false
    end
    if canaccessvalue then
        local ok, acc = pcall(canaccessvalue, v)
        if not ok or not acc then
            return false
        end
    end
    if issecretvalue then
        local ok, sec = pcall(issecretvalue, v)
        if ok and sec then
            return false
        end
    end
    return type(v) == "string"
end

local function StripRealm(name)
    if not name or name == "" then
        return ""
    end
    local short = name:match("^([^%-]+)")
    return short or name
end

local function EscapeLuaPattern(s)
    return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

local function StripEscapeCodesPreserveCase(raw)
    if not raw or raw == "" then
        return ""
    end
    local s = raw
    s = s:gsub("|c%x%x%x%x%x%x%x%x", "")
    s = s:gsub("|r", "")
    s = s:gsub("|H.-|h(.-)|h", "%1")
    s = s:gsub("|T.-|t", "")
    s = s:gsub("%s+", " ")
    s = s:gsub("^%s+", ""):gsub("%s+$", "")
    return s
end

local function CleanMessage(raw)
    local s = StripEscapeCodesPreserveCase(raw)
    if s == "" then
        return ""
    end
    return string.lower(s)
end

local LEET_MAP = {
    ["0"] = "o",
    ["1"] = "i",
    ["3"] = "e",
    ["4"] = "a",
    ["5"] = "s",
    ["7"] = "t",
    ["@"] = "a",
    ["$"] = "s",
    ["!"] = "i",
}

local function NormalizeObfuscation(cleanLower)
    if not cleanLower or cleanLower == "" then
        return ""
    end
    local s = cleanLower:gsub("[013457@$!]", LEET_MAP)
    s = s:gsub("[%._%-%*'~]+", "")
    s = s:gsub("(%a)%1+", "%1")
    s = s:gsub("%s+", " ")
    return s
end

local function MatchesWholeWord(cleanText, keywordLower)
    local escaped = EscapeLuaPattern(keywordLower)
    local padded = " " .. cleanText .. " "
    local pattern = "[^%w_]" .. escaped .. "[^%w_]"
    return padded:find(pattern) ~= nil
end

local function TermMatches(term, clean, deobf, wholeWord)
    if wholeWord then
        return MatchesWholeWord(clean, term)
    end
    if clean:find(term, 1, true) then
        return true
    end
    if deobf and #term >= 4 then
        local termNorm = NormalizeObfuscation(term)
        if termNorm ~= "" and deobf:find(termNorm, 1, true) then
            return true
        end
    end
    return false
end

-- Supports single keywords AND combo rules separated by '+' (e.g. "wts + stockades")
local function RuleMatches(rule, clean, deobf)
    if type(rule) ~= "table" or rule.enabled == false then
        return false
    end
    local raw = rule.text
    if type(raw) ~= "string" or raw == "" then
        return false
    end
    local lower = string.lower(raw)
    if not lower:find("+", 1, true) then
        return TermMatches(lower, clean, deobf, rule.wholeWord)
    end
    local foundAny = false
    for part in (lower .. "+"):gmatch("([^+]*)+") do
        local term = part:gsub("^%s+", ""):gsub("%s+$", "")
        if term ~= "" then
            foundAny = true
            if not TermMatches(term, clean, deobf, rule.wholeWord) then
                return false
            end
        end
    end
    return foundAny
end

local RAID_ICON_WORDS = {
    "rt1", "rt2", "rt3", "rt4", "rt5", "rt6", "rt7", "rt8",
    "star", "circle", "diamond", "triangle", "moon", "square", "cross", "skull", "x",
}

local RAID_ICON_LOOKUP = {}
for _, w in ipairs(RAID_ICON_WORDS) do
    RAID_ICON_LOOKUP[w] = true
end

local function CountRaidIcons(raw)
    if not raw or raw == "" then
        return 0
    end
    local count = 0
    for token in raw:gmatch("{([%a%d]+)}") do
        if RAID_ICON_LOOKUP[string.lower(token)] then
            count = count + 1
        end
    end
    for _ in raw:gmatch("|TInterface\\TargetingFrame\\UI%-RaidTargetingIcon_%d.-|t") do
        count = count + 1
    end
    return count
end

local function IsAllCapsSpam(raw)
    local plain = StripEscapeCodesPreserveCase(raw)
    if #plain < 18 then
        return false
    end
    local totalLetters = 0
    local upperLetters = 0
    for ch in plain:gmatch("%a") do
        totalLetters = totalLetters + 1
        if ch:match("%u") then
            upperLetters = upperLetters + 1
        end
    end
    if totalLetters >= 18 and (upperLetters / totalLetters) >= 0.80 then
        return true
    end
    return false
end

local function ShouldFilterPublicChannel(chanName)
    local db = NS.db
    if not db or not db.channels then
        return true
    end
    local mode = db.channels.channelMode or "all"
    if mode == "all" then
        return true
    end
    local listStr = db.channels.channelList or ""
    local tokens = {}
    for part in (listStr .. ","):gmatch("([^,]*),") do
        local t = string.lower(part:gsub("^%s+", ""):gsub("%s+$", ""))
        if t ~= "" then
            table.insert(tokens, t)
        end
    end
    if #tokens == 0 then
        return mode == "exclude"
    end
    if not IsAccessibleString(chanName) or chanName == "" then
        return mode == "exclude"
    end
    local chanLower = string.lower(chanName)
    local matched = false
    for _, tok in ipairs(tokens) do
        if tok:match("^%d+$") then
            if chanLower == tok or chanLower:match("^" .. tok .. "%.") or chanLower:match("^" .. tok .. " ") then
                matched = true
                break
            end
        elseif chanLower:find(tok, 1, true) then
            matched = true
            break
        end
    end
    if mode == "only" then
        return matched
    end
    return not matched
end

function Filter.RebuildGuildCache()
    wipe(guildMembers)
    if not IsInGuild or not IsInGuild() then
        return
    end
    if not GetNumGuildMembers or not GetGuildRosterInfo then
        return
    end
    local okNum, total = pcall(GetNumGuildMembers)
    if not okNum or type(total) ~= "number" then
        return
    end
    for i = 1, total do
        local okInfo, name = pcall(GetGuildRosterInfo, i)
        if okInfo and IsAccessibleString(name) then
            local short = string.lower(StripRealm(name))
            if short ~= "" then
                guildMembers[short] = true
            end
        end
    end
end

function Filter.RebuildFriendCache()
    wipe(friendMembers)
    if C_FriendList and C_FriendList.GetNumFriends and C_FriendList.GetFriendInfoByIndex then
        local okNum, numFriends = pcall(C_FriendList.GetNumFriends)
        if okNum and type(numFriends) == "number" then
            for i = 1, numFriends do
                local okInfo, info = pcall(C_FriendList.GetFriendInfoByIndex, i)
                if okInfo and type(info) == "table" and IsAccessibleString(info.name) then
                    local short = string.lower(StripRealm(info.name))
                    if short ~= "" then
                        friendMembers[short] = true
                    end
                end
            end
        end
    end
end

function Filter.RebuildBNetCache()
    wipe(bnetMembers)
    if not BNGetNumFriends or not C_BattleNet or not C_BattleNet.GetFriendNumGameAccounts or not C_BattleNet.GetFriendGameAccountInfo then
        return
    end
    local okNum, numBNet = pcall(BNGetNumFriends)
    if not okNum or type(numBNet) ~= "number" then
        return
    end
    for i = 1, numBNet do
        local okGA, numGA = pcall(C_BattleNet.GetFriendNumGameAccounts, i)
        if okGA and type(numGA) == "number" then
            for j = 1, numGA do
                local okInfo, info = pcall(C_BattleNet.GetFriendGameAccountInfo, i, j)
                if okInfo and type(info) == "table" and IsAccessibleString(info.characterName) then
                    local short = string.lower(StripRealm(info.characterName))
                    if short ~= "" then
                        bnetMembers[short] = true
                    end
                end
            end
        end
    end
end

function Filter.RebuildGroupCache()
    wipe(groupMembers)
    if not UnitName then
        return
    end
    if IsInRaid and IsInRaid() then
        local maxMembers = (GetNumGroupMembers and GetNumGroupMembers()) or 40
        for i = 1, maxMembers do
            local okName, name = pcall(UnitName, "raid" .. i)
            if okName and IsAccessibleString(name) then
                local short = string.lower(StripRealm(name))
                if short ~= "" then
                    groupMembers[short] = true
                end
            end
        end
    elseif IsInGroup and IsInGroup() then
        for i = 1, 4 do
            local okName, name = pcall(UnitName, "party" .. i)
            if okName and IsAccessibleString(name) then
                local short = string.lower(StripRealm(name))
                if short ~= "" then
                    groupMembers[short] = true
                end
            end
        end
    end
end

local function IsSelfSender(senderShort)
    if not senderShort or senderShort == "" then
        return false
    end
    local playerName = UnitName and UnitName("player")
    if IsAccessibleString(playerName) then
        return string.lower(senderShort) == string.lower(StripRealm(playerName))
    end
    return false
end

local function IsProtectedSender(senderShort)
    if not senderShort or senderShort == "" then
        return false
    end
    if IsSelfSender(senderShort) then
        return true
    end
    if not NS.db then
        return false
    end
    local lower = string.lower(senderShort)
    if NS.db.protectFriendsGuild then
        if guildMembers[lower] or friendMembers[lower] or bnetMembers[lower] then
            return true
        end
    end
    if NS.db.protectGroup and groupMembers[lower] then
        return true
    end
    return false
end

function Filter.IsMutedSender(senderShort)
    if not NS.db or type(NS.db.mutedPlayers) ~= "table" or not senderShort or senderShort == "" then
        return false, nil
    end
    local key = string.lower(StripRealm(senderShort))
    local info = NS.db.mutedPlayers[key]
    if not info then
        return false, nil
    end
    local now = time and time() or 0
    if type(info.expiresAt) == "number" and info.expiresAt > 0 and now >= info.expiresAt then
        NS.db.mutedPlayers[key] = nil
        return false, nil
    end
    return true, info.reason or "Manual"
end

local function TrackAutoMute(senderShort)
    local db = NS.db
    if not db or not db.autoMuteEnabled or not senderShort or senderShort == "" then
        return
    end
    local key = string.lower(senderShort)
    local now = GetTime and GetTime() or 0
    local list = strikeTracker[key]
    if not list then
        list = {}
        strikeTracker[key] = list
    end
    table.insert(list, now)
    for i = #list, 1, -1 do
        if (now - list[i]) > AUTO_MUTE_STRIKE_WINDOW then
            table.remove(list, i)
        end
    end
    local threshold = db.autoMuteThreshold or 3
    if #list >= threshold then
        local mins = db.autoMuteMinutes or 30
        if NS.Config and NS.Config.MutePlayer then
            local ok = NS.Config.MutePlayer(senderShort, mins, "Auto-mute")
            if ok then
                print(string.format("|cff4fd1ffForeverFilter:|r Auto-muted |cffffd100%s|r for %dm (%d blocked msgs).", senderShort, mins, threshold))
                if NS.UI and NS.UI.OnMutedUpdated then
                    NS.UI.OnMutedUpdated()
                end
            end
        end
        strikeTracker[key] = nil
    end
end

local function RecordBlocked(channelLabel, senderShort, rawText, reason, ruleText)
    NS.stats.blocked = (NS.stats.blocked or 0) + 1
    local timeStr = date and date("%H:%M") or "--:--"
    table.insert(NS.blockedLog, 1, {
        time = timeStr,
        channel = channelLabel or "Chat",
        sender = senderShort ~= "" and senderShort or "?",
        text = rawText or "",
        reason = reason or "Matched",
        ruleText = ruleText,
    })
    while #NS.blockedLog > MAX_LOG do
        table.remove(NS.blockedLog)
    end
    if NS.db and NS.db.notifyBlocked then
        print(string.format("|cff4fd1ffForeverFilter:|r Blocked [%s] %s (%s)", channelLabel or "Chat", senderShort ~= "" and senderShort or "?", reason or "?"))
    end
    if NS.UI and NS.UI.OnBlockedUpdated then
        NS.UI.OnBlockedUpdated()
    end
end

local function RecordWatchHit(channelLabel, senderShort, rawText, watchRule, clean)
    local now = GetTime and GetTime() or 0
    local dedupKey = string.lower(senderShort or "") .. "\0" .. (clean or "")
    local prevTime = recentWatchAlerts[dedupKey]
    if prevTime and (now - prevTime) <= WATCH_DEDUP_WINDOW then
        return
    end
    recentWatchAlerts[dedupKey] = now

    watchRule.hits = (watchRule.hits or 0) + 1
    NS.stats.watchHits = (NS.stats.watchHits or 0) + 1

    local timeStr = date and date("%H:%M") or "--:--"
    table.insert(NS.watchLog, 1, {
        time = timeStr,
        channel = channelLabel or "Chat",
        sender = senderShort ~= "" and senderShort or "?",
        text = rawText or "",
        ruleText = watchRule.text or "?",
    })
    while #NS.watchLog > MAX_WATCH_LOG do
        table.remove(NS.watchLog)
    end

    local db = NS.db
    if db and db.watchPrint then
        print(string.format("|cff44ff66ForeverFilter [Watch: %s]|r |cff8899aa[%s]|r |cffffd100%s|r: %s",
            watchRule.text or "?", channelLabel or "Chat", senderShort ~= "" and senderShort or "?", rawText or ""))
    end
    if db and db.watchSound and PlaySound then
        local soundID = (SOUNDKIT and SOUNDKIT.TELL_MESSAGE) or 3081
        pcall(PlaySound, soundID, "Master")
    end
    if NS.UI and NS.UI.OnWatchUpdated then
        NS.UI.OnWatchUpdated()
    end
end

local function FindWatchMatch(clean, deobf)
    local db = NS.db
    if not db or type(db.watchlist) ~= "table" then
        return nil
    end
    for _, rule in ipairs(db.watchlist) do
        if RuleMatches(rule, clean, deobf) then
            return rule
        end
    end
    return nil
end

-- Shared evaluator used by BOTH live chat filtering and /ff test / UI Test Bar
-- Returns: blocked, reason, matchedRule, matchedWatchRule
function Filter.TestMessage(rawText, senderName, channelLabel, isLive)
    local db = NS.db
    if not db then
        return false, nil, nil, nil
    end

    local clean = CleanMessage(rawText)
    if clean == "" then
        return false, nil, nil, nil
    end

    local senderShort = StripRealm(senderName or "")
    local deobf = nil
    if db.antiObfuscation then
        deobf = NormalizeObfuscation(clean)
    end

    -- 1. Soft-muted sender check
    local muted, muteReason = Filter.IsMutedSender(senderShort)
    if muted then
        return true, "muted (" .. tostring(muteReason or "Manual") .. ")", nil, nil
    end

    -- 2. Whitelist always prevents blocking (still checks Watchlist!)
    for _, w in ipairs(db.whitelist or {}) do
        if type(w) == "string" and w ~= "" then
            local wl = string.lower(w)
            if clean:find(wl, 1, true) then
                local wRule = FindWatchMatch(clean, deobf)
                return false, "Whitelisted: " .. wl, nil, wRule
            end
        end
    end

    -- 3. Custom keyword rules (supports AND combos with '+')
    for _, rule in ipairs(db.keywords or {}) do
        if RuleMatches(rule, clean, deobf) then
            local label = rule.wholeWord and ("word: " .. rule.text) or ("keyword: " .. rule.text)
            return true, label, rule, nil
        end
    end

    -- 4. Raid-icon spam heuristic
    if db.blockRaidIcons then
        local limit = db.raidIconLimit or 3
        local count = CountRaidIcons(rawText)
        if count >= limit then
            return true, "raid icons (" .. count .. ")", nil, nil
        end
    end

    -- 5. ALL-CAPS spam heuristic
    if db.blockAllCaps and IsAllCapsSpam(rawText) then
        return true, "ALL CAPS", nil, nil
    end

    -- 6. Duplicate flood protection (live public/say/yell only)
    if isLive and db.blockDuplicates and senderShort ~= "" then
        local senderKey = string.lower(senderShort)
        local now = GetTime and GetTime() or 0
        local window = db.duplicateWindow or 60
        local dupKey = clean
        if db.fuzzyDuplicates then
            dupKey = clean:gsub("[%d%p]+", ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
            if #dupKey < 6 then
                dupKey = clean
            end
        end
        local prev = recentMessages[senderKey]
        if prev and prev.key == dupKey and (now - prev.time) <= window then
            prev.time = now
            return true, (db.fuzzyDuplicates and "fuzzy dup (" or "duplicate (") .. window .. "s)", nil, nil
        end
        recentMessages[senderKey] = { key = dupKey, time = now }
    end

    -- 7. Watchlist (non-blocking alert check)
    local watchRule = FindWatchMatch(clean, deobf)
    return false, nil, nil, watchRule
end

local EVENT_TO_CHANNEL_GROUP = {
    CHAT_MSG_CHANNEL = "public",
    CHAT_MSG_SAY = "sayYell",
    CHAT_MSG_YELL = "sayYell",
    CHAT_MSG_WHISPER = "whisper",
    CHAT_MSG_EMOTE = "emote",
    CHAT_MSG_TEXT_EMOTE = "emote",
}

local EVENT_SHORT_LABELS = {
    CHAT_MSG_CHANNEL = "Chan",
    CHAT_MSG_SAY = "Say",
    CHAT_MSG_YELL = "Yell",
    CHAT_MSG_WHISPER = "Whisp",
    CHAT_MSG_EMOTE = "Emote",
    CHAT_MSG_TEXT_EMOTE = "Emote",
}

local function ChatFilterCallback(self, event, msg, author, ...)
    if not NS.db or not NS.db.enabled then
        return false
    end

    local group = EVENT_TO_CHANNEL_GROUP[event]
    if not group or not NS.db.channels or not NS.db.channels[group] then
        return false
    end

    -- Strict SecretInChatMessagingLockdown check BEFORE touching strings
    if not IsAccessibleString(msg) then
        NS.stats.secretSkipped = (NS.stats.secretSkipped or 0) + 1
        return false
    end

    local safeAuthor = IsAccessibleString(author) and author or ""
    local senderShort = StripRealm(safeAuthor)

    local channelLabel = EVENT_SHORT_LABELS[event] or "Chat"
    if event == "CHAT_MSG_CHANNEL" then
        local chanName = select(7, ...)
        if not ShouldFilterPublicChannel(chanName) then
            return false
        end
        if IsAccessibleString(chanName) and chanName ~= "" then
            local num = chanName:match("^(%d+)")
            channelLabel = num and ("#" .. num) or chanName:sub(1, 8)
        end
    end

    -- Never block self, friends, BNet, guild, or groupmates; still check Watchlist for non-self
    if IsProtectedSender(senderShort) then
        if not IsSelfSender(senderShort) and NS.db.watchlist and #NS.db.watchlist > 0 then
            local clean = CleanMessage(msg)
            if clean ~= "" then
                local deobf = NS.db.antiObfuscation and NormalizeObfuscation(clean) or nil
                local watchRule = FindWatchMatch(clean, deobf)
                if watchRule then
                    RecordWatchHit(channelLabel, senderShort, msg, watchRule, clean)
                end
            end
        end
        return false
    end

    local allowDupCheck = (group == "public" or group == "sayYell")
    local blocked, reason, matchedRule, watchRule = Filter.TestMessage(msg, safeAuthor, channelLabel, allowDupCheck)
    if blocked then
        if matchedRule then
            matchedRule.hits = (matchedRule.hits or 0) + 1
        end
        RecordBlocked(channelLabel, senderShort, msg, reason, matchedRule and matchedRule.text or nil)
        if not (type(reason) == "string" and reason:sub(1, 5) == "muted") then
            TrackAutoMute(senderShort)
        end
        return true -- Return strictly true to suppress message with zero taint
    end

    if watchRule and not IsSelfSender(senderShort) then
        RecordWatchHit(channelLabel, senderShort, msg, watchRule, CleanMessage(msg))
    end

    return false
end

function Filter.Register()
    if Filter.registered then
        return
    end

    local addFn = nil
    if ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter then
        addFn = ChatFrameUtil.AddMessageEventFilter
        Filter.apiUsed = "ChatFrameUtil.AddMessageEventFilter"
    elseif ChatFrame_AddMessageEventFilter then
        addFn = ChatFrame_AddMessageEventFilter
        Filter.apiUsed = "ChatFrame_AddMessageEventFilter"
    else
        Filter.apiUsed = "UNAVAILABLE"
        return
    end

    for event in pairs(EVENT_TO_CHANNEL_GROUP) do
        addFn(event, ChatFilterCallback)
    end
    Filter.registered = true
end

function Filter.ClearLog()
    wipe(NS.blockedLog)
    if NS.UI and NS.UI.OnBlockedUpdated then
        NS.UI.OnBlockedUpdated()
    end
end

function Filter.ClearWatchLog()
    wipe(NS.watchLog)
    if NS.UI and NS.UI.OnWatchUpdated then
        NS.UI.OnWatchUpdated()
    end
end
