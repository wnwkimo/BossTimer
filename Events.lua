-- Events.lua - 事件處理模組
local ADDON_NAME = "BossTimer"

BossTimer.Events = {}
local Events = BossTimer.Events

-- 事件處理器框架
Events.frame = CreateFrame("Frame", ADDON_NAME .. "Events", UIParent)

function Events:Initialize()
    self.frame:RegisterEvent("ENCOUNTER_START")
    self.frame:RegisterEvent("ENCOUNTER_END")
    
    self.frame:SetScript("OnEvent", function(frame, event, ...)
        self:HandleEvent(event, ...)
    end)
end

function Events:HandleEvent(event, ...)
    if event == "ENCOUNTER_START" then
        self:OnEncounterStart(...)
    elseif event == "ENCOUNTER_END" then
        self:OnEncounterEnd(...)
    end
end

function Events:OnEncounterStart(encounterID, encounterName)
    -- 檢查是否啟用自動記錄
    if not BossTimer.Database:GetSetting("autoRecord") then 
        return 
    end
    
    local instanceID = select(8, GetInstanceInfo())
    
    if BossTimer.Database:GetSetting("showNotifications") then
        print("首領戰開始: " .. (encounterName or "未知"))
    end
    
    self:StartEncounter(encounterName, instanceID)
end

function Events:OnEncounterEnd(encounterID, encounterName, _, _, endStatus)
    self:FinishEncounter(encounterName, endStatus)
end

function Events:StartEncounter(encounterName, instanceID)
    local instName = select(1, GetInstanceInfo())
    local instanceName = BossTimer.Database:GetInstanceName(instanceID) or instName or "未知副本"
    
    local recordMembers = BossTimer.Database:GetSetting("recordMembers") and 
                         BossTimer.Utils:GetRaidMembers() or 
                         BossTimer.Utils:GetRaidMembers()
    
    BossTimer.currentEncounter = {
        time = date("%Y-%m-%d %H:%M:%S"),
        bossName = encounterName or "未知首領",
        instanceName = instanceName,
        success = nil,
        raidMembers = recordMembers,
        instanceID = instanceID
    }
end

function Events:FinishEncounter(encounterName, endStatus)
    if not BossTimer.currentEncounter then return end
    
    BossTimer.currentEncounter.success = (endStatus == 1)
    
    -- 添加記錄到資料庫
    BossTimer.Database:AddRecord(BossTimer.currentEncounter)
    
    -- 更新 UI 顯示
    if BossTimer.UI and BossTimer.UI.isVisible and BossTimer.UI.currentTab == 1 then
        BossTimer.UI:RefreshCurrentView()
    end
    
    -- 顯示通知
    if BossTimer.Database:GetSetting("showNotifications") then
        print(string.format("首領戰結束: %s - %s",
            encounterName or BossTimer.currentEncounter.bossName or "未知首領",
            (endStatus == 1) and "通過" or "失敗"))
    end
    
    -- 嘗試檢視成員天賦
    if BossTimer.Inspect then
        BossTimer.Inspect:ScheduleForRecord(BossTimer.currentEncounter)
    end
    
    BossTimer.currentEncounter = nil
end