-- Utils.lua - 工具函數模組
local ADDON_NAME = "BossTimer"

BossTimer.Utils = {}
local Utils = BossTimer.Utils

-- Backdrop 相容工具
function Utils:CreateBackdropFrame(frameType, name, parent, inherits)
    local useTemplate = (BackdropTemplateMixin ~= nil) and "BackdropTemplate" or inherits
    local f = CreateFrame(frameType, name, parent, useTemplate)
    if BackdropTemplateMixin and not f.SetBackdrop then
        Mixin(f, BackdropTemplateMixin)
    end
    return f
end

function Utils:SafeSetBackdrop(frame, backdrop, r, g, b, a)
    if frame and frame.SetBackdrop then
        frame:SetBackdrop(backdrop)
        if frame.SetBackdropColor and r then
            frame:SetBackdropColor(r, g, b, a or 1)
        end
    end
end

-- 獲取團隊成員資訊
function Utils:GetRaidMembers()
    local members = {}
    
    if IsInRaid and IsInRaid() then
        for i = 1, GetNumGroupMembers() do
            local name, rank, subgroup, level, class = GetRaidRosterInfo(i)
            if name then
                table.insert(members, { 
                    name = name, 
                    class = class or "?", 
                    level = level or 0, 
                    talent = "未知" 
                })
            end
        end
    elseif IsInGroup and IsInGroup() then
        for i = 1, GetNumSubgroupMembers() do
            local unit = "party"..i
            if UnitExists(unit) then
                table.insert(members, { 
                    name = UnitName(unit), 
                    class = select(2, UnitClass(unit)) or "?", 
                    level = UnitLevel(unit) or 0, 
                    talent = "未知" 
                })
            end
        end
        -- 加上玩家自己
        table.insert(members, { 
            name = UnitName("player"), 
            class = select(2, UnitClass("player")) or "?", 
            level = UnitLevel("player") or 0, 
            talent = "未知" 
        })
    else
        -- 單人時也記錄玩家自己
        table.insert(members, { 
            name = UnitName("player"), 
            class = select(2, UnitClass("player")) or "?", 
            level = UnitLevel("player") or 0, 
            talent = "未知" 
        })
    end
    
    return members
end

-- JSON 匯出相關工具
function Utils:EscapeString(s)
    s = tostring(s or "")
    s = s:gsub("\\", "\\\\")
    s = s:gsub("\"", "\\\"")
    s = s:gsub("\n", "\\n")
    s = s:gsub("\r", "\\r")
    return s
end

function Utils:MemberToJson(member)
    local parts = {}
    table.insert(parts, string.format('{"name":"%s"', self:EscapeString(member.name)))
    table.insert(parts, string.format(',"class":"%s"', self:EscapeString(member.class)))
    table.insert(parts, string.format(',"level":%d', tonumber(member.level) or 0))
    table.insert(parts, string.format(',"talent":"%s"}', self:EscapeString(member.talent or "未知")))
    return table.concat(parts)
end

function Utils:ExportToJson(records)
    if not records or #records == 0 then
        return nil
    end

    local out = {}
    table.insert(out, "[")
    
    for i, record in ipairs(records) do
        local parts = {}
        table.insert(parts, "  {")
        table.insert(parts, string.format('    "time":"%s",', self:EscapeString(record.time)))
        table.insert(parts, string.format('    "bossName":"%s",', self:EscapeString(record.bossName)))
        table.insert(parts, string.format('    "instanceID":%d,', tonumber(record.instanceID) or 0))
        table.insert(parts, string.format('    "instanceName":"%s",', self:EscapeString(record.instanceName)))
        
        local success = (record.success == nil) and "null" or (record.success and "true" or "false")
        table.insert(parts, string.format('    "success":%s,', success))
        
        -- raidMembers
        table.insert(parts, '    "raidMembers": [')
        for j, member in ipairs(record.raidMembers or {}) do
            local comma = (j < #(record.raidMembers or {})) and "," or ""
            table.insert(parts, "      " .. self:MemberToJson(member) .. comma)
        end
        table.insert(parts, "    ]")
        
        local comma = (i < #records) and "," or ""
        table.insert(parts, "  }" .. comma)
        
        table.insert(out, table.concat(parts, "\n"))
    end
    
    table.insert(out, "]")
    return table.concat(out, "\n")
end

-- 統計文字生成
function Utils:GenerateStatisticsText(stats)
    local lines = {}
    
    table.insert(lines, "=== 總體統計 ===")
    table.insert(lines, string.format("總記錄數: %d", stats.total))
    table.insert(lines, string.format("成功次數: %d", stats.success))
    table.insert(lines, string.format("失敗次數: %d", stats.total - stats.success))
    
    if stats.total > 0 then
        table.insert(lines, string.format("成功率: %.1f%%", (stats.success / stats.total) * 100))
    end
    
    table.insert(lines, "")
    table.insert(lines, "=== 副本統計 ===")
    
    for instance, instanceStats in pairs(stats.instanceStats) do
        local rate = instanceStats.total > 0 and (instanceStats.success / instanceStats.total * 100) or 0
        table.insert(lines, string.format("%s: %d/%d (%.1f%%)", 
            instance, instanceStats.success, instanceStats.total, rate))
    end
    
    table.insert(lines, "")
    table.insert(lines, "=== 首領統計 ===")
    
    for boss, bossStats in pairs(stats.bossStats) do
        local rate = bossStats.total > 0 and (bossStats.success / bossStats.total * 100) or 0
        table.insert(lines, string.format("%s: %d/%d (%.1f%%)", 
            boss, bossStats.success, bossStats.total, rate))
    end
    
    if #stats.recentKills > 0 then
        table.insert(lines, "")
        table.insert(lines, "=== 最近擊殺 ===")
        
        for i = 1, math.min(5, #stats.recentKills) do
            local kill = stats.recentKills[i]
            table.insert(lines, string.format("%s - %s (%s)", 
                kill.time or "", 
                kill.bossName or "?", 
                kill.instanceName or "未知副本"))
        end
    end
    
    return table.concat(lines, "\n")
end

-- 顏色工具
Utils.Colors = {
    Success = {0, 1, 0, 1},      -- 綠色
    Failure = {1, 0, 0, 1},      -- 紅色
    InProgress = {1, 0.9, 0.2, 1}, -- 黃色
    Normal = {1, 1, 1, 1},       -- 白色
    Gray = {0.8, 0.8, 0.8, 1},   -- 灰色
    LightGray = {0.85, 0.85, 0.85, 1},
    LightBlue = {0.7, 0.8, 1, 1}
}

function Utils:SetTextColor(fontString, colorKey)
    if not fontString or not self.Colors[colorKey] then return end
    local color = self.Colors[colorKey]
    fontString:SetTextColor(color[1], color[2], color[3], color[4])
end

-- 時間格式化
function Utils:FormatTimestamp(timestamp)
    if not timestamp then return "" end
    -- 可以在這裡添加更多時間格式化邏輯
    return timestamp
end

-- 安全調用函數
function Utils:SafeCall(func, ...)
    if type(func) == "function" then
        local ok, result = pcall(func, ...)
        if not ok then
            print("BossTimer: 錯誤 - " .. tostring(result))
        end
        return ok, result
    end
    return false, "不是有效的函數"
end