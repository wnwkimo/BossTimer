-- UI/Core.lua - UI 核心模組
local ADDON_NAME = "BossTimer"

BossTimer.UI = {}
local UI = BossTimer.UI

-- UI 狀態
UI.mainFrame = nil
UI.isVisible = false
UI.currentTab = 1

-- 子模組
UI.RecordTab = nil
UI.StatisticsTab = nil
UI.SettingsTab = nil
UI.MemberPopup = nil
UI.ExportWindow = nil

function UI:Initialize()
    self:CreateMainFrame()
    self:CreateTabs()
end

function UI:CreateMainFrame()
    if self.mainFrame then return end
    
    local frame = BossTimer.Utils:CreateBackdropFrame("Frame", "BossTimerMainFrame", UIParent)
    frame:SetSize(640, 480)
    frame:SetPoint("CENTER")
    
    BossTimer.Utils:SafeSetBackdrop(frame, {
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 }
    }, 0, 0, 0, 0.8)
    
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    frame:Hide()
    
    -- 標題
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -15)
    title:SetText(string.format("首領戰記錄器 v%s", BossTimer.VERSION or "2.3"))
    
    -- 關閉按鈕
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    closeBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -5, -5)
    closeBtn:SetScript("OnClick", function()
        UI:Hide()
    end)
    
    self.mainFrame = frame
    self:CreateTabButtons()
end

function UI:CreateTabButtons()
    local tabs = {}
    local tabNames = {"記錄", "統計", "設定"}
    
    for i = 1, 3 do
        local tab = CreateFrame("Button", "BossTimerTab"..i, self.mainFrame, "CharacterFrameTabButtonTemplate")
        tab:SetPoint("BOTTOMLEFT", self.mainFrame, "TOPLEFT", 40 + (i-1) * 80, -30)
        tab:SetText(tabNames[i])
        tab:SetID(i)
        tab:SetScript("OnClick", function(self)
            UI:SwitchTab(self:GetID())
        end)
        tabs[i] = tab
    end
    
    self.tabs = tabs
end

function UI:CreateTabs()
    -- 延遲創建子模組，確保它們存在
    if BossTimer.UI.RecordTab then
        BossTimer.UI.RecordTab:Create(self.mainFrame)
    end
    if BossTimer.UI.StatisticsTab then
        BossTimer.UI.StatisticsTab:Create(self.mainFrame)
    end
    if BossTimer.UI.SettingsTab then
        BossTimer.UI.SettingsTab:Create(self.mainFrame)
    end
    if BossTimer.UI.MemberPopup then
        BossTimer.UI.MemberPopup:Create()
    end
end

function UI:Show()
    if not self.mainFrame then
        self:Initialize()
    end
    
    self.mainFrame:Show()
    self.isVisible = true
    self:RefreshCurrentView()
end

function UI:Hide()
    if self.mainFrame then
        self.mainFrame:Hide()
    end
    self.isVisible = false
end

function UI:Toggle()
    if self.isVisible then
        self:Hide()
    else
        self:Show()
    end
end

function UI:SwitchTab(tabIndex)
    self.currentTab = tabIndex
    
    -- 更新標籤按鈕狀態
    for i = 1, 3 do
        if self.tabs and self.tabs[i] then
            if PanelTemplates_SelectTab then
                if i == tabIndex then
                    PanelTemplates_SelectTab(self.tabs[i])
                else
                    PanelTemplates_DeselectTab(self.tabs[i])
                end
            end
        end
    end
    
    -- 顯示/隱藏對應的標籤內容
    if self.RecordTab and self.RecordTab.frame then
        self.RecordTab.frame:SetShown(tabIndex == 1)
    end
    if self.StatisticsTab and self.StatisticsTab.frame then
        self.StatisticsTab.frame:SetShown(tabIndex == 2)
    end
    if self.SettingsTab and self.SettingsTab.frame then
        self.SettingsTab.frame:SetShown(tabIndex == 3)
    end
    
    self:RefreshCurrentView()
end

function UI:RefreshCurrentView()
    if not self.isVisible then return end
    
    if self.currentTab == 1 and self.RecordTab then
        self.RecordTab:Refresh()
    elseif self.currentTab == 2 and self.StatisticsTab then
        self.StatisticsTab:Refresh()
    elseif self.currentTab == 3 and self.SettingsTab then
        self.SettingsTab:Refresh()
    end
end

function UI:ShowExportWindow()
    local records = BossTimer:GetCurrentDataSource()
    local jsonData = BossTimer.Utils:ExportToJson(records)
    
    if not jsonData then
        print("沒有資料可以匯出")
        return
    end
    
    if self.ExportWindow then
        self.ExportWindow:Show(jsonData)
    else
        self:CreateExportWindow(jsonData)
    end
end

function UI:CreateExportWindow(data)
    local frame = BossTimer.Utils:CreateBackdropFrame("Frame", "BossTimerExportFrame", UIParent)
    frame:SetSize(640, 480)
    frame:SetPoint("CENTER")
    
    BossTimer.Utils:SafeSetBackdrop(frame, {
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 }
    }, 0, 0, 0, 0.95)
    
    frame:EnableMouse(true)

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -12)
    title:SetText("匯出 JSON")

    local scrollFrame = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -40)
    scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, 40)

    local editBox = CreateFrame("EditBox", nil, scrollFrame)
    editBox:SetMultiLine(true)
    editBox:SetFontObject(GameFontNormal)
    editBox:SetText(data)
    editBox:SetSize(580, 760)
    editBox:HighlightText(0, string.len(data))
    editBox:SetAutoFocus(true)
    scrollFrame:SetScrollChild(editBox)

    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    closeBtn:SetSize(100, 25)
    closeBtn:SetPoint("BOTTOM", frame, "BOTTOM", 0, 10)
    closeBtn:SetText("關閉")
    closeBtn:SetScript("OnClick", function() frame:Hide() end)

    frame:Show()
    
    -- 創建簡單的 ExportWindow 物件來管理
    self.ExportWindow = {
        frame = frame,
        editBox = editBox,
        Show = function(self, newData)
            if newData then
                editBox:SetText(newData)
                editBox:HighlightText(0, string.len(newData))
            end
            frame:Show()
        end
    }
end