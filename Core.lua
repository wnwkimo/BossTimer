-- Core.lua - 核心模組
local ADDON_NAME = "BossTimer"

-- 創建命名空間
BossTimer = LibStub and LibStub("AceAddon-3.0"):NewAddon(ADDON_NAME) or {}
BossTimer.frame = CreateFrame("Frame", ADDON_NAME, UIParent)

-- 版本信息
BossTimer.VERSION = "2.3"
BossTimer.AUTHOR = "ChatGPT + 王偉安"

-- 核心狀態
BossTimer.isInitialized = false
BossTimer.currentEncounter = nil
BossTimer.testMode = false

-- 子模組引用
BossTimer.Database = nil
BossTimer.UI = nil
BossTimer.Events = nil
BossTimer.Utils = nil
BossTimer.Inspect = nil

-- 初始化函數
function BossTimer:Initialize()
    if self.isInitialized then return end
    
    print(string.format("首領戰記錄器 v%s 已載入!", self.VERSION))
    print("指令: /bosstimer 或 /bt - 開啟介面")
    print("      /bt testmode - 切換測試模式, /bt test - 產生測試資料")
    print("      /bt export - 匯出, /bt stats - 統計頁")
    
    self.isInitialized = true
end

-- 獲取當前資料來源
function BossTimer:GetCurrentDataSource()
    return self.testMode and self.Database.testData or self.Database.records
end

-- 切換測試模式
function BossTimer:ToggleTestMode()
    self.testMode = not self.testMode
    if self.testMode then
        print("測試模式已開啟 - 輸入 /bt test 添加測試資料")
    else
        print("測試模式已關閉")
    end
    
    if self.UI and self.UI.RefreshCurrentView then
        self.UI:RefreshCurrentView()
    end
end

-- 事件註冊
BossTimer.frame:RegisterEvent("ADDON_LOADED")
BossTimer.frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" and ... == ADDON_NAME then
        BossTimer:Initialize()
        
        -- 初始化子模組
        if BossTimer.Database then BossTimer.Database:Initialize() end
        if BossTimer.Events then BossTimer.Events:Initialize() end
        if BossTimer.Commands then BossTimer.Commands:Initialize() end
        
        -- 創建斜線指令（如果Commands模組未處理）
        if not BossTimer.Commands then
            SLASH_BOSSTIMER1 = "/bosstimer"
            SLASH_BOSSTIMER2 = "/bt"
            SlashCmdList["BOSSTIMER"] = function(msg)
                BossTimer:HandleSlashCommand(msg)
            end
        end
    end
end)

-- 簡單的斜線指令處理（如果沒有Commands模組）
function BossTimer:HandleSlashCommand(msg)
    msg = (msg or ""):lower()
    if msg == "test" then
        if self.Database then self.Database:AddTestData() end
    elseif msg == "testmode" then
        self:ToggleTestMode()
    elseif msg == "export" then
        if self.UI then self.UI:ShowExportWindow() end
    elseif msg == "stats" then
        if self.UI then 
            self.UI:Show()
            self.UI:SwitchTab(2)
        end
    else
        if self.UI then self.UI:Toggle() end
    end
end