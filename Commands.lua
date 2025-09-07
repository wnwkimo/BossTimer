-- Commands.lua - 斜線指令處理模組
local ADDON_NAME = "BossTimer"

BossTimer.Commands = {}
local Commands = BossTimer.Commands

-- 指令定義
local commandList = {
    [""] = "toggle",           -- 空指令顯示 UI
    ["show"] = "toggle",       -- 顯示 UI
    ["hide"] = "hide",         -- 隱藏 UI
    ["toggle"] = "toggle",     -- 切換 UI
    ["test"] = "addtest",      -- 添加測試資料
    ["testmode"] = "testmode", -- 切換測試模式
    ["export"] = "export",     -- 匯出資料
    ["stats"] = "stats",       -- 顯示統計頁面
    ["clear"] = "clear",       -- 清除資料
    ["help"] = "help",         -- 顯示幫助
    ["?"] = "help"             -- 顯示幫助
}

function Commands:Initialize()
    self:RegisterSlashCommands()
end

function Commands:RegisterSlashCommands()
    SLASH_BOSSTIMER1 = "/bosstimer"
    SLASH_BOSSTIMER2 = "/bt"
    
    SlashCmdList["BOSSTIMER"] = function(msg)
        self:HandleCommand(msg)
    end
end

function Commands:HandleCommand(input)
    local command = string.lower(string.trim(input or ""))
    local action = commandList[command]
    
    if not action then
        self:ShowUnknownCommand(command)
        return
    end
    
    if action == "toggle" then
        self:ToggleUI()
    elseif action == "hide" then
        self:HideUI()
    elseif action == "addtest" then
        self:AddTestData()
    elseif action == "testmode" then
        self:ToggleTestMode()
    elseif action == "export" then
        self:ExportData()
    elseif action == "stats" then
        self:ShowStats()
    elseif action == "clear" then
        self:ClearData()
    elseif action == "help" then
        self:ShowHelp()
    end
end

function Commands:ToggleUI()
    if BossTimer.UI then
        BossTimer.UI:Toggle()
    else
        print("BossTimer: UI 模組未載入")
    end
end

function Commands:HideUI()
    if BossTimer.UI then
        BossTimer.UI:Hide()
    end
end

function Commands:AddTestData()
    if BossTimer.Database then
        BossTimer.Database:AddTestData()
    else
        print("BossTimer: Database 模組未載入")
    end
end

function Commands:ToggleTestMode()
    BossTimer:ToggleTestMode()
end

function Commands:ExportData()
    if BossTimer.UI then
        BossTimer.UI:ShowExportWindow()
    else
        print("BossTimer: UI 模組未載入")
    end
end

function Commands:ShowStats()
    if BossTimer.UI then
        BossTimer.UI:Show()
        BossTimer.UI:SwitchTab(2)
    else
        print("BossTimer: UI 模組未載入")
    end
end

function Commands:ClearData()
    if BossTimer.Database then
        BossTimer.Database:ClearAllRecords()
        print("已清除所有記錄")
        if BossTimer.UI and BossTimer.UI.RefreshCurrentView then
            BossTimer.UI:RefreshCurrentView()
        end
    else
        print("BossTimer: Database 模組未載入")
    end
end

function Commands:ShowHelp()
    print("=== BossTimer 指令幫助 ===")
    print("/bt 或 /bosstimer - 開啟/關閉主介面")
    print("/bt show - 顯示主介面")
    print("/bt hide - 隱藏主介面")
    print("/bt testmode - 切換測試模式")
    print("/bt test - 添加測試資料（需先開啟測試模式）")
    print("/bt export - 匯出資料為 JSON 格式")
    print("/bt stats - 顯示統計頁面")
    print("/bt clear - 清除所有記錄")
    print("/bt help - 顯示此幫助資訊")
end

function Commands:ShowUnknownCommand(command)
    print("BossTimer: 未知指令 '" .. command .. "'")
    print("輸入 '/bt help' 查看可用指令")
end