-- Database.lua - 資料管理模組
local ADDON_NAME = "BossTimer"

BossTimer.Database = {}
local Database = BossTimer.Database

-- 資料儲存
Database.records = {}        -- 連結到 SavedVariables
Database.testData = {}       -- 測試模式用（記憶體）
Database.settings = {}       -- 設定

-- 副本名稱對照表
local INSTANCE_NAMES = {
    [996] = "恐懼之心", [1008] = "永春台", [1009] = "龍魂",
    [1136] = "魔古山宮殿", [1175] = "魔古山寶庫", [1098] = "雷電王座",
    [1094] = "圍攻奧格瑪", [930] = "祖爾格拉布", [644] = "影牙城堡"
}

function Database:Initialize()
    -- 初始化 SavedVariables
    BossTimerDB = BossTimerDB or {}
    BossTimerDB.records = BossTimerDB.records or {}
    BossTimerDB.settings = BossTimerDB.settings or {
        autoRecord = true,
        recordMembers = true,
        showNotifications = true
    }
    
    -- 連結資料
    self.records = BossTimerDB.records
    self.settings = BossTimerDB.settings
    
    -- 如果沒有資料，初始化示範資料
    if #self.records == 0 then
        self:InitSampleData()
    end
end

function Database:InitSampleData()
    local sampleData = {
        {
            time = date("%Y-%m-%d %H:%M:%S", time() - 3600),
            bossName = "石頭守衛",
            instanceName = "恐懼之心", 
            success = true,
            raidMembers = {
                {name = "示範戰士", class = "WARRIOR", level = 85, talent = "武器"},
                {name = "示範法師", class = "MAGE", level = 85, talent = "火焰"},
                {name = "示範牧師", class = "PRIEST", level = 85, talent = "神聖"},
            },
            instanceID = 996
        },
        {
            time = date("%Y-%m-%d %H:%M:%S", time() - 7200),
            bossName = "威爾‧奧茲",
            instanceName = "永春台",
            success = false,
            raidMembers = {
                {name = "示範盜賊", class = "ROGUE", level = 85, talent = "刺殺"},
                {name = "示範德魯伊", class = "DRUID", level = 85, talent = "野性"},
            },
            instanceID = 1008
        }
    }
    
    for _, data in ipairs(sampleData) do
        table.insert(self.records, data)
    end
    
    print("已初始化示範資料")
end

function Database:AddRecord(record)
    if BossTimer.testMode then
        table.insert(self.testData, 1, record)
    else
        table.insert(self.records, 1, record)
    end
end

function Database:RemoveRecord(record)
    local targetList = BossTimer.testMode and self.testData or self.records
    for i, rec in ipairs(targetList) do
        if rec == record then
            table.remove(targetList, i)
            return true
        end
    end
    return false
end

function Database:ClearAllRecords()
    if BossTimer.testMode then
        wipe(self.testData)
    else
        wipe(self.records)
    end
end

function Database:GetRecords(filterText)
    local source = BossTimer.testMode and self.testData or self.records
    
    if not filterText or filterText == "" then
        return source
    end
    
    local filtered = {}
    filterText = filterText:lower()
    
    for _, data in ipairs(source) do
        if string.find((data.bossName or ""):lower(), filterText) or
           string.find((data.instanceName or ""):lower(), filterText) then
            table.insert(filtered, data)
        end
    end
    
    return filtered
end

function Database:AddTestData()
    if not BossTimer.testMode then
        print("請先輸入 /bt testmode 開啟測試模式")
        return
    end

    local testBosses = { "石頭守衛", "威爾‧奧茲", "雷神", "雙子皇帝", "拉札維斯" }
    local testInstances = { "奧朵爾", "冰冠堡壘", "雷電王座", "火焰之地", "巨龍之魂" }
    local success = math.random() > 0.3
    local simulatedTime = date("%Y-%m-%d %H:%M:%S", time() - math.random(0, 86400 * 7))

    local record = {
        time = simulatedTime,
        bossName = testBosses[math.random(#testBosses)],
        instanceName = testInstances[math.random(#testInstances)],
        success = success,
        raidMembers = {
            {name = "測試戰士", class = "WARRIOR", level = 85, talent = "武器"},
            {name = "測試法師", class = "MAGE", level = 85, talent = "火焰"},
            {name = "測試牧師", class = "PRIEST", level = 85, talent = "神聖"},
        },
        instanceID = math.random(1000, 2000)
    }

    self:AddRecord(record)
    
    if BossTimer.UI and BossTimer.UI.RefreshCurrentView then
        BossTimer.UI:RefreshCurrentView()
    end

    print("已添加測試資料: " .. record.bossName .. " - " .. (success and "通過" or "失敗"))
end

function Database:GetStatistics()
    local source = BossTimer.testMode and self.testData or self.records
    local total, success = #source, 0
    local instanceStats, bossStats, recentKills = {}, {}, {}

    for _, data in ipairs(source) do
        if data.success then success = success + 1 end

        local instance = data.instanceName or "未知副本"
        instanceStats[instance] = instanceStats[instance] or {total = 0, success = 0}
        instanceStats[instance].total = instanceStats[instance].total + 1
        if data.success then instanceStats[instance].success = instanceStats[instance].success + 1 end

        local boss = data.bossName or "未知首領"
        bossStats[boss] = bossStats[boss] or {total = 0, success = 0}
        bossStats[boss].total = bossStats[boss].total + 1
        if data.success then bossStats[boss].success = bossStats[boss].success + 1 end

        if data.success then table.insert(recentKills, data) end
    end

    table.sort(recentKills, function(a, b) return (a.time or "") > (b.time or "") end)

    return {
        total = total,
        success = success,
        instanceStats = instanceStats,
        bossStats = bossStats,
        recentKills = recentKills
    }
end

function Database:GetInstanceName(instanceID)
    return INSTANCE_NAMES[instanceID]
end

function Database:GetSetting(key)
    return self.settings[key]
end

function Database:SetSetting(key, value)
    self.settings[key] = value
end