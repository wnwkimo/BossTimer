-- UI/RecordTab.lua - 記錄標籤模組
local ADDON_NAME = "BossTimer"

BossTimer.UI.RecordTab = {}
local RecordTab = BossTimer.UI.RecordTab

-- UI 元素
RecordTab.frame = nil
RecordTab.scrollFrame = nil
RecordTab.contentFrame = nil
RecordTab.filterBox = nil
RecordTab.recordItems = {}

function RecordTab:Create(parent)
    if self.frame then return end
    
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    local scrollFrame = CreateFrame("ScrollFrame", "BossTimerScrollFrame", tab, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", tab, "TOPLEFT", 10, -50)
    scrollFrame:SetPoint("BOTTOMRIGHT", tab, "BOTTOMRIGHT", -30, 80)

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(580, 1)
    scrollFrame:SetScrollChild(content)

    self:CreateButtonFrame(tab)
    
    self.frame = tab
    self.scrollFrame = scrollFrame
    self.contentFrame = content
    self.recordItems = {}

    tab:Hide()
end

function RecordTab:CreateButtonFrame(parent)
    local buttonFrame = CreateFrame("Frame", nil, parent)
    buttonFrame:SetSize(600, 60)
    buttonFrame:SetPoint("BOTTOM", parent, "BOTTOM", 0, 10)

    -- 清除全部按鈕
    local clearAllBtn = CreateFrame("Button", nil, buttonFrame, "UIPanelButtonTemplate")
    clearAllBtn:SetSize(100, 25)
    clearAllBtn:SetPoint("LEFT", buttonFrame, "LEFT", 10, 20)
    clearAllBtn:SetText("清除全部")
    clearAllBtn:SetScript("OnClick", function()
        BossTimer.Database:ClearAllRecords()
        self:Refresh()
        print("已清除所有記錄")
    end)

    -- 匯出 JSON 按鈕
    local exportBtn = CreateFrame("Button", nil, buttonFrame, "UIPanelButtonTemplate")
    exportBtn:SetSize(100, 25)
    exportBtn:SetPoint("LEFT", clearAllBtn, "RIGHT", 10, 0)
    exportBtn:SetText("匯出 JSON")
    exportBtn:SetScript("OnClick", function()
        BossTimer.UI:ShowExportWindow()
    end)

    -- 測試模式按鈕
    local testBtn = CreateFrame("Button", nil, buttonFrame, "UIPanelButtonTemplate")
    testBtn:SetSize(100, 25)
    testBtn:SetPoint("LEFT", exportBtn, "RIGHT", 10, 0)
    testBtn:SetText("測試模式")
    testBtn:SetScript("OnClick", function()
        BossTimer:ToggleTestMode()
        self:Refresh()
    end)

    -- 重新整理按鈕
    local refreshBtn = CreateFrame("Button", nil, buttonFrame, "UIPanelButtonTemplate")
    refreshBtn:SetSize(100, 25)
    refreshBtn:SetPoint("RIGHT", buttonFrame, "RIGHT", -10, 20)
    refreshBtn:SetText("重新整理")
    refreshBtn:SetScript("OnClick", function()
        self:Refresh()
    end)

    -- 篩選標籤和輸入框
    local filterLabel = buttonFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    filterLabel:SetPoint("LEFT", buttonFrame, "LEFT", 10, -10)
    filterLabel:SetText("篩選:")

    local filterBox = CreateFrame("EditBox", nil, buttonFrame, "InputBoxTemplate")
    filterBox:SetSize(170, 25)
    filterBox:SetPoint("LEFT", filterLabel, "RIGHT", 5, 0)
    filterBox:SetAutoFocus(false)
    filterBox:SetScript("OnTextChanged", function()
        self:Refresh()
    end)
    
    self.filterBox = filterBox
end

function RecordTab:Refresh()
    if not self.contentFrame then return end
    
    -- 清除現有項目
    for _, item in ipairs(self.recordItems) do
        item:Hide()
    end
    wipe(self.recordItems)

    -- 獲取篩選後的記錄
    local filterText = self.filterBox and self.filterBox:GetText() or ""
    local records = BossTimer.Database:GetRecords(filterText)

    -- 創建記錄項目
    for i, record in ipairs(records) do
        local item = self:CreateRecordItem(i, record)
        table.insert(self.recordItems, item)
    end

    -- 調整內容高度
    local contentHeight = math.max(#records * 50, 1)
    self.contentFrame:SetHeight(contentHeight)
end

function RecordTab:CreateRecordItem(index, data)
    local item = CreateFrame("Frame", nil, self.contentFrame)
    item:SetSize(600, 48)
    item:SetPoint("TOPLEFT", self.contentFrame, "TOPLEFT", 0, -(index-1) * 50)
    item:EnableMouse(true)

    -- 背景
    local bg = item:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, (index % 2 == 0) and 0.35 or 0.22)

    -- 鼠標懸停提示
    item:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("點擊查看團隊成員名單", 1, 1, 1)
        GameTooltip:Show()
    end)
    item:SetScript("OnLeave", function() 
        GameTooltip:Hide() 
    end)
    item:SetScript("OnMouseUp", function()
        if BossTimer.UI.MemberPopup then
            BossTimer.UI.MemberPopup:ShowForRecord(data)
        end
    end)

    -- 時間標籤
    local timeLabel = item:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    timeLabel:SetPoint("TOPLEFT", item, "TOPLEFT", 6, -4)
    timeLabel:SetText(data.time or "")
    BossTimer.Utils:SetTextColor(timeLabel, "LightGray")

    -- 副本標籤
    local instanceLabel = item:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    instanceLabel:SetPoint("TOPLEFT", timeLabel, "BOTTOMLEFT", 0, -1)
    instanceLabel:SetText("副本: " .. (data.instanceName or "未知"))
    BossTimer.Utils:SetTextColor(instanceLabel, "LightBlue")

    -- 首領名稱
    local bossLabel = item:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    bossLabel:SetPoint("LEFT", item, "LEFT", 200, 5)
    bossLabel:SetText(data.bossName or "未知首領")
    BossTimer.Utils:SetTextColor(bossLabel, "Normal")

    -- 狀態標籤
    local statusLabel = item:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    statusLabel:SetPoint("LEFT", bossLabel, "RIGHT", 18, 0)
    
    if data.success == nil then
        statusLabel:SetText("進行中")
        BossTimer.Utils:SetTextColor(statusLabel, "InProgress")
    elseif data.success then
        statusLabel:SetText("✓ 通過")
        BossTimer.Utils:SetTextColor(statusLabel, "Success")
    else
        statusLabel:SetText("✗ 失敗")
        BossTimer.Utils:SetTextColor(statusLabel, "Failure")
    end

    -- 成員數量標籤
    local count = (data.raidMembers and #data.raidMembers) or 0
    local memberLabel = item:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    memberLabel:SetPoint("LEFT", item, "LEFT", 200, -12)
    memberLabel:SetText("成員: " .. count .. " 人（點擊查看）")
    BossTimer.Utils:SetTextColor(memberLabel, "Gray")

    -- 刪除按鈕
    local deleteBtn = CreateFrame("Button", nil, item, "UIPanelButtonTemplate")
    deleteBtn:SetSize(50, 20)
    deleteBtn:SetPoint("RIGHT", item, "RIGHT", -6, 0)
    deleteBtn:SetText("刪除")
    deleteBtn:SetScript("OnClick", function()
        if BossTimer.Database:RemoveRecord(data) then
            self:Refresh()
            print("已刪除記錄: " .. (data.bossName or "未知首領"))
        end
    end)

    return item
end