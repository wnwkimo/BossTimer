-- Inspect.lua - 天賦檢視模組
local ADDON_NAME = "BossTimer"

BossTimer.Inspect = {}
local Inspect = BossTimer.Inspect

-- 狀態追蹤
Inspect.queue = {}
Inspect.isInspecting = false
Inspect.currentTarget = nil

-- 事件框架
Inspect.frame = CreateFrame("Frame", ADDON_NAME .. "Inspect", UIParent)

function Inspect:Initialize()
    self.frame:RegisterEvent("INSPECT_READY")
    self.frame:SetScript("OnEvent", function(frame, event, ...)
        self:HandleEvent(event, ...)
    end)
end

function Inspect:HandleEvent(event, ...)
    if event == "INSPECT_READY" then
        self:OnInspectReady(...)
    end
end

function Inspect:ScheduleForRecord(record)
    if not record or not record.raidMembers or #record.raidMembers == 0 then 
        return 
    end
    
    -- 戰鬥中不進行檢視
    if InCombatLockdown() then 
        return 
    end
    
    -- 建立檢視隊列
    wipe(self.queue)
    self:BuildInspectQueue(record)
    
    -- 開始檢視流程
    self:ProcessNextInspect()
end

function Inspect:BuildInspectQueue(record)
    if IsInRaid and IsInRaid() then
        self:AddRaidMembersToQueue(record)
    elseif IsInGroup and IsInGroup() then
        self:AddPartyMembersToQueue(record)
    else
        self:AddPlayerToQueue(record)
    end
end

function Inspect:AddRaidMembersToQueue(record)
    for i = 1, GetNumGroupMembers() do
        local unit = "raid" .. i
        if UnitExists(unit) then
            local name = UnitName(unit)
            local memberRef = self:FindMemberByName(record.raidMembers, name)
            if memberRef then
                table.insert(self.queue, {
                    unit = unit,
                    name = name,
                    record = record,
                    memberRef = memberRef
                })
            end
        end
    end
end

function Inspect:AddPartyMembersToQueue(record)
    -- 小隊成員
    for i = 1, GetNumSubgroupMembers() do
        local unit = "party" .. i
        if UnitExists(unit) then
            local name = UnitName(unit)
            local memberRef = self:FindMemberByName(record.raidMembers, name)
            if memberRef then
                table.insert(self.queue, {
                    unit = unit,
                    name = name,
                    record = record,
                    memberRef = memberRef
                })
            end
        end
    end
    
    -- 玩家自己
    self:AddPlayerToQueue(record)
end

function Inspect:AddPlayerToQueue(record)
    local playerName = UnitName("player")
    local memberRef = self:FindMemberByName(record.raidMembers, playerName)
    if memberRef then
        table.insert(self.queue, {
            unit = "player",
            name = playerName,
            record = record,
            memberRef = memberRef
        })
    end
end

function Inspect:FindMemberByName(members, name)
    for _, member in ipairs(members) do
        if member.name == name then
            return member
        end
    end
    return nil
end

function Inspect:ProcessNextInspect()
    if self.isInspecting then return end
    
    local nextTarget = table.remove(self.queue, 1)
    if not nextTarget then
        self.isInspecting = false
        return
    end
    
    -- 安全檢查：戰鬥中放棄
    if InCombatLockdown() then
        wipe(self.queue)
        self.isInspecting = false
        return
    end
    
    self.isInspecting = true
    self.currentTarget = nextTarget
    
    if UnitExists(nextTarget.unit) then
        NotifyInspect(nextTarget.unit)
        self:SetInspectTimeout()
    else
        -- 單位不存在，直接處理下一個
        self:ResetInspectState()
        self:ProcessNextInspect()
    end
end

function Inspect:SetInspectTimeout()
    if C_Timer and C_Timer.After then
        C_Timer.After(1.5, function()
            if BossTimer.Inspect.isInspecting and BossTimer.Inspect.currentTarget then
                BossTimer.Inspect:ResetInspectState()
                BossTimer.Inspect:ProcessNextInspect()
            end
        end)
    else
        -- 沒有 C_Timer 支援，直接重置
        self:ResetInspectState()
        self:ProcessNextInspect()
    end
end

function Inspect:ResetInspectState()
    self.isInspecting = false
    self.currentTarget = nil
end

function Inspect:OnInspectReady(guid)
    local target = self.currentTarget
    if not target or not UnitExists(target.unit) or UnitGUID(target.unit) ~= guid then
        return
    end
    
    -- 獲取天賦信息
    local specName = self:GetInspectedSpecialization(target.unit)
    if specName and specName ~= "" then
        target.memberRef.talent = specName
    else
        target.memberRef.talent = "未知"
    end
    
    -- 清理檢視
    ClearInspectPlayer()
    
    -- 刷新UI
    if BossTimer.UI and BossTimer.UI.isVisible and BossTimer.UI.currentTab == 1 then
        BossTimer.UI:RefreshCurrentView()
    end
    
    -- 繼續下一個
    self:ResetInspectState()
    self:ProcessNextInspect()
end

function Inspect:GetInspectedSpecialization(unit)
    if not GetInspectSpecialization then
        return nil
    end
    
    local ok, specID = pcall(GetInspectSpecialization, unit)
    if not ok or not specID or specID <= 0 then
        return nil
    end
    
    if GetSpecializationInfoByID then
        local ok2, specName = pcall(GetSpecializationInfoByID, specID)
        if ok2 and specName then
            return specName
        end
    end
    
    return nil
end