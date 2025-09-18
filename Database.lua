-- Database.lua - 資料管理模組
local ADDON_NAME = "BossTimer"

BossTimer.Database = {}
local Database = BossTimer.Database

-- 資料儲存
Database.records = {}        -- 連結到 SavedVariables
Database.testData = {}       -- 測試模式用（記憶體）
Database.settings = {}       -- 設定

-- 副本名稱對照表（根據 WoWPedia InstanceID 修正）
local INSTANCE_NAMES = {
    -- 經典副本
    [33] = "影牙城堡",
    [34] = "暴風城監獄", 
    [36] = "死亡礦坑",
    [43] = "哀嚎洞穴",
    [47] = "剃刀沼澤",
    [48] = "黑暗深淵",
    [70] = "奧達曼",
    [90] = "諾莫瑞根",
    [109] = "沉沒的神廟",
    [129] = "剃刀高地", 
    [189] = "血色修道院",
    [209] = "祖爾法拉克",
    [229] = "黑石塔下層",
    [230] = "黑石塔下層", 
    [249] = "奧妮克西亞的巢穴",
    [289] = "通靈學院",
    [309] = "祖爾格拉布",
    [329] = "厄運之槌",
    [349] = "瑪拉頓", 
    [389] = "怒焰裂谷",
    [409] = "熔火之心",
    [429] = "厄運之槌",
    [469] = "黑翼之巢",
    [509] = "安其拉廢墟",
    [531] = "安其拉神廟",
    
    -- 燃燒的遠征副本
    [532] = "卡拉贊",
    [534] = "海加爾山之戰",
    [540] = "破碎大廳", 
    [542] = "鮮血熔爐",
    [543] = "地獄火壁壘",
    [544] = "瑪瑟里頓的巢穴",
    [545] = "蒸汽地窟",
    [546] = "毒蛇神殿",
    [547] = "奴隸監獄",
    [548] = "盤牙水庫",
    [550] = "風暴要塞",
    [552] = "禁魔監獄",
    [553] = "生態船",
    [554] = "能源艦",
    [555] = "暗影迷宮",
    [556] = "塞司克大廳",
    [557] = "法力陵墓",
    [558] = "奧金尼地穴",
    [564] = "黑色神廟",
    [565] = "格魯爾的巢穴",
    [568] = "祖阿曼",
    [580] = "太陽井高地",
    [585] = "魔導師平台",
    
    -- 北裂境之王副本  
    [574] = "烏特加德城堡",
    [575] = "烏特加德之巔",
    [576] = "魔環",
    [578] = "魔眼",
    [595] = "時光之穴：斯坦索姆的抉擇",
    [599] = "石之大廳",
    [600] = "達克薩隆要塞",
    [601] = "艾卓-尼魯布",
    [602] = "雷光大廳",
    [603] = "奧杜爾",
    [604] = "古達克",
    [608] = "紫羅蘭城堡",
    [615] = "黑曜石聖殿",
    [616] = "永恆之眼",
    [619] = "阿茲歐-奈幽布",
    [624] = "阿卡馮的寶庫",
    [631] = "冰冠堡壘",
    [632] = "靈魂熔爐",
    [649] = "十字軍的試煉",
    [650] = "冠軍的試煉",
    [658] = "薩隆礦坑",
    [668] = "倒影大廳",
    [724] = "紅玉聖殿",
    
    -- 浩劫與重生副本
    [643] = "潮汐王座",
    [644] = "起源大廳",
    [645] = "黑石洞穴",
    [657] = "旋渦尖塔",
    [669] = "黑翼血環",
    [670] = "格林巴托",
    [671] = "暮光堡壘",
    [720] = "火源之界", 
    [725] = "巨石之核",
    [754] = "四風王座",
    [755] = "托維爾失落之城",
    [757] = "巴拉丁監獄",
    [859] = "祖爾格拉布",
    [938] = "終焉之刻",
    [939] = "永恆之井",
    [940] = "暮光之時",
    [967] = "巨龍之魂",
    
    -- 潘達利亞之謎副本
    [959] = "影蹤禪院",
    [960] = "玉蛇神殿", 
    [961] = "風暴烈酒酒廠",
    [962] = "殘陽關",
    [994] = "魔古山宮殿",
    [996] = "恐懼之心",
    [1001] = "血色大廳",
    [1004] = "血色修道院", 
    [1007] = "通靈學院",
    [1008] = "魔古山寶庫",
    [1009] = "恐懼之心",
    [1011] = "圍攻砮皂寺",
    [1098] = "雷電王座",
    [1136] = "圍攻奧格瑪",
    
    -- 德拉諾之霸副本
    [1175] = "血槌爐渣礦井",
    [1176] = "影月墓地", 
    [1182] = "奧金頓",
    [1195] = "鋼鐵碼頭",
    [1205] = "黑石鑄造廠",
    [1208] = "恐軌車站",
    [1209] = "通天峰",
    
    -- 軍團再臨副本
    [1456] = "英靈殿",
    [1458] = "暗心叢林",
    [1466] = "突襲紫羅蘭城堡", 
    [1477] = "奈薩里烏斯的巢穴",
    [1492] = "守望者地窟",
    [1493] = "魔法迴廊",
    [1501] = "黑鴉堡壘",
    [1516] = "薩格拉斯之墓",
    [1520] = "翡翠夢魘", 
    [1530] = "暗夜要塞",
    [1544] = "破碎群島",
    [1571] = "薩格拉斯之墓",
    
    -- 爭霸艾澤拉斯副本
    [1651] = "王座",
    [1677] = "暴風雪山",
    [1763] = "阿塔達薩",
    [1771] = "神廟",
    [1862] = "風暴神殿",
    [1864] = "國王的安息",
    [1877] = "自由鎮",
    [1841] = "圍攻伯拉勒斯",
    [1594] = "暴富礦區",
    [1822] = "神廟",
    [1762] = "國王的安息",
    [2070] = "奧迪爾",
    [2096] = "風暴熔爐",
    [2164] = "永恆宮殿",
    [2217] = "尼奧羅薩",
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
            instanceName = "魔古山寶庫",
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
    local testInstances = { "奧杜爾", "冰冠堡壘", "雷電王座", "火源之界", "巨龍之魂" }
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