-- UI/StatisticsTab.lua - 統計標籤模組
local ADDON_NAME = "BossTimer"

BossTimer.UI.StatisticsTab = {}
local StatisticsTab = BossTimer.UI.StatisticsTab

-- UI 元素
StatisticsTab.frame = nil
StatisticsTab.statsText = nil

function StatisticsTab:Create(parent)
    if self.frame then return end
    
    local tab = CreateFrame("Frame", nil, parent)
    tab:SetAllPoints()

    local statsFrame = BossTimer.Utils:CreateBackdropFrame("Frame", nil, tab)
    statsFrame:SetSize(600, 400)
    statsFrame:SetPoint("TOP", tab, "TOP", 0, -50)
    
    BossTimer.Utils:SafeSetBackdrop(statsFrame, {
        bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true, tileSize = 16, edgeSize = 16,
        insets = { left = 4, right = 4, top = 4, bottom = 4 }
    }, 0.1, 0.1, 0.2, 0.8)

    local statsText = statsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    statsText:SetPoint("TOPLEFT", statsFrame, "TOPLEFT", 10, -10)
    statsText:SetJustifyH("LEFT")

    self.frame = tab
    self.statsText = statsText

    tab:Hide()
end

function StatisticsTab:Refresh()
    if not self.statsText then return end
    
    local stats = BossTimer.Database:GetStatistics()
    local statsText = BossTimer.Utils:GenerateStatisticsText(stats)
    self.statsText:SetText(statsText)
end