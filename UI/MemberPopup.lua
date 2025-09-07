-- UI/MemberPopup.lua - 成員彈窗模組
local ADDON_NAME = "BossTimer"

BossTimer.UI.MemberPopup = {}
local MemberPopup = BossTimer.UI.MemberPopup

-- UI 元素
MemberPopup.frame = nil
MemberPopup.content = nil
MemberPopup.memberItemPool = {}

function MemberPopup:Create()
    if self.frame then return end

    local frame = BossTimer.Utils:CreateBackdropFrame("Frame", "BossTimerMemberPopup", UIParent)
    frame:SetSize(420, 360)
    frame:SetPoint("CENTER")
    
    BossTimer.Utils:SafeSetBackdrop(frame, {
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true, tileSize = 32, edgeSize = 32,
        insets = { left = 8, right = 8, top = 8, bottom = 8 }
    }, 0, 0, 0, 1.0)  -- 完全不透明
    
    -- 設置更高的層級，確保在主介面之上
    frame:SetFrameStrata("DIALOG")
    frame:SetFrameLevel(100)
    
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
    frame:Hide()

    -- 標題
    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", frame, "TOP", 0, -15)
    title:SetText("團隊成員名單")

    -- 滾動框架
    local scrollFrame = CreateFrame("ScrollFrame", "BossTimerMemberScroll", frame, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", frame, "TOPLEFT", 12, -42)
    scrollFrame:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -30, 45)

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(360, 1)
    scrollFrame:SetScrollChild(content)

    -- 關閉按鈕
    local closeBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    closeBtn:SetSize(100, 24)
    closeBtn:SetPoint("BOTTOM", frame, "BOTTOM", 0, 12)
    closeBtn:SetText("關閉")
    closeBtn:SetScript("OnClick", function() frame:Hide() end)

    self.frame = frame
    self.content = content
    self.memberItemPool = {}
end

function MemberPopup:ShowForRecord(record)
    if not record or not record.raidMembers or #record.raidMembers == 0 then
        print("此筆記錄沒有成員名單。")
        return
    end

    -- 清除現有列
    for _, row in ipairs(self.memberItemPool) do
        row:Hide()
    end
    wipe(self.memberItemPool)

    -- 建立列
    local members = record.raidMembers
    for i, member in ipairs(members) do
        local row = self:CreateMemberRow(i, member)
        table.insert(self.memberItemPool, row)
    end
    
    self.content:SetHeight(#members * 24)
    self.frame:Show()
end

function MemberPopup:CreateMemberRow(index, member)
    local row = CreateFrame("Frame", nil, self.content)
    row:SetSize(350, 22)
    row:SetPoint("TOPLEFT", self.content, "TOPLEFT", 0, -(index-1)*24)

    -- 背景
    local bg = row:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, (index % 2 == 0) and 0.3 or 0.15)

    -- 名稱
    local nameFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    nameFS:SetPoint("LEFT", row, "LEFT", 6, 0)
    nameFS:SetText(member.name or "?")

    -- 職業
    local classFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    classFS:SetPoint("LEFT", nameFS, "RIGHT", 12, 0)
    classFS:SetText("(" .. (member.class or "?") .. ")")

    -- 天賦
    local talentFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    talentFS:SetPoint("LEFT", classFS, "RIGHT", 12, 0)
    talentFS:SetText("[" .. (member.talent or "未知") .. "]")

    -- 等級
    local levelFS = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    levelFS:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    levelFS:SetText(member.level and ("Lv."..member.level) or "")

    return row
end