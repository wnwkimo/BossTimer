-- UI/SettingsTab.lua - 設定標籤模組
local ADDON_NAME = "BossTimer"

BossTimer.UI.SettingsTab = {}
local SettingsTab = BossTimer.UI.SettingsTab

-- UI 元素
SettingsTab.frame = nil
SettingsTab.settings = {}

function SettingsTab:Create(parent)
    if self.frame then return end
    
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    self:CreateSettingCheckboxes(tab)
    
    self.frame = tab
    tab:Hide()
end

function SettingsTab:CreateSettingCheckboxes(parent)
    local y = -60
    
    local function CreateSettingCheckbox(label, settingKey, defaultValue)
        local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
        cb:SetPoint("TOPLEFT", parent, "TOPLEFT", 20, y)
        
        -- 文字標籤
        cb.text = cb:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        cb.text:SetPoint("LEFT", cb, "RIGHT", 5, 0)
        cb.text:SetText(label)
        
        -- 設定初始值
        local currentValue = BossTimer.Database:GetSetting(settingKey)
        if currentValue == nil then
            currentValue = defaultValue
        end
        cb:SetChecked(currentValue)
        
        -- 點擊事件
        cb:SetScript("OnClick", function(self)
            local checked = self:GetChecked()
            BossTimer.Database:SetSetting(settingKey, checked)
            
            -- 同步其他相同設定的 UI 元素
            for _, otherCb in pairs(SettingsTab.settings) do
                if otherCb ~= self and otherCb.settingKey == settingKey then
                    otherCb:SetChecked(checked)
                end
            end
        end)
        
        cb.settingKey = settingKey
        y = y - 40
        return cb
    end

    -- 創建設定選項
    local autoRecord = CreateSettingCheckbox("自動記錄首領戰", "autoRecord", true)
    local recordMembers = CreateSettingCheckbox("記錄團隊成員", "recordMembers", true)
    local showNotifications = CreateSettingCheckbox("顯示聊天室提示", "showNotifications", true)

    self.settings = {
        autoRecord = autoRecord,
        recordMembers = recordMembers,
        showNotifications = showNotifications
    }
end

function SettingsTab:Refresh()
    -- 刷新設定值
    for key, checkbox in pairs(self.settings) do
        local currentValue = BossTimer.Database:GetSetting(key)
        if currentValue ~= nil then
            checkbox:SetChecked(currentValue)
        end
    end
end