---@type Zenitha.Scene
local scene = {}

local maskAlpha, cardShow
local card = GC.newCanvas(2250, 1440)
local totalBadges = 50
local wreaths = 0
local aCR = 0
local floor = math.floor
local badgeList = 0
local baseColor = { .2, 0, .4 }
local areaColor = { .1, .0, .3 }
local titleColor = { COLOR.HEX("808080") }
local textColor = { COLOR.HEX("8080FF") }
local scoreColor = { COLOR.HEX("C080FF") }
local transColor = { COLOR.HEX("000000A0") }
local setup = { stencil = true, card }
local scroll, scroll1 = 0, 0
local maxScroll = 90000
local level = 0
local refreshed = false
local y = 0
local bpage = 1
local mLvMax = 18
local crProgress = {
    f10 = 0,
    sr = 0,
    achvGet = 0,
    achvAll = 0,
}

local function getF10Completion()
    local s = 0
    for i = 1, #ModData.deck do
        local id = ModData.deck[i].id
        if BEST.highScore[id] >= Floors[9].top then s = s + 1 end
        if BEST.highScore['r' .. id] >= Floors[9].top then s = s + 1 end
    end
    return s
end
local function getSpeedrunCompletion()
    local s = 0
    for i = 1, #ModData.deck do
        local id = ModData.deck[i].id
        if BEST.speedrun[id] < 1e26 then s = s + 1 end
        if BEST.speedrun['r' .. id] < 1e26 then s = s + 1 end
    end
    return s
end
local function getAchvCompletion()
    local p, P = 0, 0
    for i = 1, #Achievements do
        local A = Achievements[i]
        if A.type == 'competitive' then
            P = P + 5
            if ACHV[A.id] then
                local rank = floor(A.rank(ACHV[A.id]))
                p = p + rank
            end
        end
    end
    return p, P
end
local function norm(x, k) return 1 + (x - 1) / (k * x + 1) end
local function calculateRating()
    local cap = 999999999999999
    local cr = 0
    local maxi = 0

    -- Best height (5K)
    cr = cr + 6000 * norm(MATH.icLerp(50, 6200, STAT.maxHeight), 6.2)
    ABOUT.CEheight = (6000 * norm(MATH.icLerp(50, 6200, STAT.maxHeight), 6.2))
    -- Best time (5K)
    cr = cr + 6000 * norm(MATH.icLerp(420, 76.2, STAT.minTime), -.5)

    -- Mod completion (3K)
    cr = cr + 3600 * norm(MATH.icLerp(0, #ModData.deck * 2, crProgress.f10), .62)

    -- Mod speedrun (2K)
    cr = cr + 2400 * norm(MATH.icLerp(0, #ModData.deck * 2, crProgress.sr), .62)

    -- Zenith point (3K)
    cr = cr + 3600 * norm(MATH.icLerp(0, 26e4, STAT.peakZP), 4.2)

    -- Daily challenge (2K)
    cr = cr + 2400 * norm(MATH.icLerp(0, 67009019, STAT.peakZP), 2.6)

    -- Achievement (5K)
    cr = cr + (7500 * norm(MATH.icLerp(0, crProgress.achvAll, crProgress.achvGet), 2.6))
    STAT.achv = floor(crProgress.achvGet)
    cr = cr + crProgress.achvGet * 5

    cr = cr + ((crProgress.achvGet * crProgress.achvGet)/(20+(crProgress.achvGet/100)))

    cr = cr + (343*STAT.badges)

    cr = cr + MATH.floor(STAT.totalGiga * 0.2)
    cr = cr + MATH.floor(STAT.totalTera * 0.3)
    cr = cr + MATH.floor(STAT.totalPeta * 0.4)
    cr = cr + MATH.floor(STAT.totalExa * 0.5)
    cr = cr + MATH.floor(STAT.totalZeta * 0.6)
    cr = cr + MATH.floor(STAT.totalYotta * 0.7)
    cr = cr + MATH.floor(STAT.totalRonna * 0.8)
    cr = cr + MATH.floor(STAT.totalQuetta * 0.9)
    cr = cr + MATH.floor(STAT.totalDeka)
    cr = cr + MATH.floor(STAT.totalTermina)
    cr = cr + MATH.floor(STAT.totalLumina)
    cr = cr + MATH.floor(STAT.totalSingula) + MATH.floor(STAT.totalUniva) + MATH.floor(STAT.totalMultiva) + STAT.totalExista + STAT.totalChroma
    y = (.55-MATH.max(0,((level-2e5)/5e7)))
    level = MATH.floor((STAT.peakZP/500)^0.55+(STAT.peakZP/(5000+(MATH.max(0,(STAT.peakZP-4e6))/5000)))+1)
    STAT.level = level
    STAT.ZP = STAT.PeakZP
    cr = cr + MATH.floor(level)
    cr = cr + STAT.totalGame
    cr = cr + MATH.floor(STAT.totalQuest / 50)
    cr = cr + MATH.floor(STAT.totalFlip / 100)
    cr = cr + MATH.floor(STAT.totalPerfect / 50)
    cr = cr + MATH.floor(MATH.min(STAT.totalHeight / 2000,10000))
    cr = cr + MATH.floor(MATH.min(STAT.totalBonus / 1000,10000))
    cr = cr + MATH.floor(STAT.totalFloor / 5)
    cr = cr + MATH.floor(STAT.totalAttack / 200)
    cr = cr + MATH.min(MATH.floor(STAT.maxHeight / 10),93999)
    cr = cr + MATH.floor(STAT.maxFloor * 100)
    local asCR = 0
    local Mid = {[0]="","EX","NH","MS","GV","VL","DH","IN","AS","DP"}
    local crBoost = {
        [0]=0,10000,9000,8190,7534,7081,6726,6456,6262,6136,6074,
        6019,5970,5928,5892,5862,5838,5814,5802,
    }
    for i = 1, 9 do
        for j = 1, mLvMax do
            if STAT.heaven[Mid[i]] >= j*100 then 
                aCR = aCR + crBoost[j]
                asCR = asCR + crBoost[j]
                cr = cr + crBoost[j]
            end
        end
    end
    aCR = asCR
    -- ACHV Wreath (competitive achievement count)
    for i = 1, #Achievements do
        local A = Achievements[i]
        if A.type == 'competitive' then
            cap = cap + 1
            local r = A.rank(ACHV[A.id] or A.noScore or 0)
            if r == 5.9999 then
                cr = cr + 37
                maxi = maxi + 1
            end
        end
    end

    if cr >= 25000 then IssueSecret('champion', true) end
    if cr >= 40000 then IssueSecret('ascendant', true) end
    if cr >= 50000 then IssueSecret('ascension', true) end
    if cr >= 60000 then IssueSecret('ascension2', true) end
    if cr >= 70000 then IssueSecret('ascension3', true) end
    if cr >= 80000 then IssueSecret('ascension4', true) end
    if cr >= 90000 then IssueSecret('ascension5', true) end
    if cr >= 100e3 then IssueSecret('transcend', true) end
    if cr >= 150e3 then IssueSecret('transcend2', true) end
    if cr >= 200e3 then IssueSecret('transcend4', true) end
    if cr >= 250e3 then IssueSecret('transcend5', true) end
    if cr >= 300e3 then IssueSecret('transcend6', true) end
    if cr >= 350e3 then IssueSecret('transcend7', true) end
    if cr >= 400e3 then IssueSecret('transcend8', true) end
    if cr >= 450e3 then IssueSecret('transcend9', true) end
    if cr >= 500e3 then IssueSecret('finity', true) end
    if cr >= 550e3 then IssueSecret('finity_02', true) end
    if cr >= 600e3 then IssueSecret('finity_03', true) end
    if cr >= 650e3 then IssueSecret('finity_04', true) end
    if cr >= 700e3 then IssueSecret('finity_05', true) end
    if cr >= 750e3 then IssueSecret('finity_06', true) end
    if cr >= 800e3 then IssueSecret('finity_07', true) end
    if cr >= 850e3 then IssueSecret('finity_08', true) end
    if cr >= 900e3 then IssueSecret('finity_09', true) end
    if cr >= 950e3 then IssueSecret('finity_10', true) end
    if cr >= 1000e3 then IssueSecret('infinity', true) end
    if cr >= 1050e3 then IssueSecret('infinity_02', true) end
    if cr >= 1100e3 then IssueSecret('infinity_03', true) end
    if cr >= 1150e3 then IssueSecret('infinity_04', true) end
    if cr >= 1200e3 then IssueSecret('infinity_05', true) end
    if cr >= 1250e3 then IssueSecret('infinity_06', true) end
    if cr >= 1300e3 then IssueSecret('infinity_07', true) end
    if cr >= 1350e3 then IssueSecret('infinity_08', true) end
    if cr >= 1400e3 then IssueSecret('infinity_09', true) end
    if cr >= 1450e3 then IssueSecret('infinity_10', true) end
    if cr >= 1500e3 then IssueSecret('infinity_11', true) end
    if cr >= 1550e3 then IssueSecret('infinity_12', true) end
    if cr >= 1600e3 then IssueSecret('infinity_13', true) end
    if cr >= 1650e3 then IssueSecret('infinity_14', true) end
    if cr >= 1700e3 then IssueSecret('infinity_15', true) end
    if cr >= 1750e3 then IssueSecret('infinity_16', true) end
    if cr >= 1800e3 then IssueSecret('infinity_17', true) end
    if cr >= 1850e3 then IssueSecret('infinity_18', true) end
    if cr >= 1900e3 then IssueSecret('infinity_19', true) end
    if cr >= 1950e3 then IssueSecret('infinity_20', true) end
    if cr >= 2000e3 then IssueSecret('eternity', true) end
    if cr >= 2050e3 then IssueSecret('eternity_02', true) end
    if cr >= 2100e3 then IssueSecret('eternity_03', true) end

    for eter = 2, 7 do
        if cr >= ((eter*50000)+1950e3) then IssueSecret(eter<10 and ('eternity_0'..(eter)) or ('eternity_'..(eter)), true) end
    end

    for lev = 1, 100 do
        if level >= (lev*5000) then IssueSecret('Lv'..(lev*5000), true) end
    end

    for lev2 = 1, 6 do
        if level >= ((lev2*20000)+500e3) then IssueSecret('Lv'..((lev2*20)+500)..'k', true) end
    end

    if crProgress.achvGet >= 1e3 then IssueSecret('achv', true) end
    if crProgress.achvGet >= 1.5e3 then IssueSecret('achv300', true) end
    if crProgress.achvGet >= 2e3 then IssueSecret('achv400', true) end
    if crProgress.achvGet >= 2.5e3 then IssueSecret('achv500', true) end
    if crProgress.achvGet >= 3e3 then IssueSecret('achv600', true) end
    if crProgress.achvGet >= 3.5e3 then IssueSecret('achv700', true) end
    wreaths = maxi

    return MATH.round(cr), cap
end

local sawMap = {
    { 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0 },
    { 1, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0, 1, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 1, 1, 0 },
    { 1, 1, 0, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0 },
}
local saw = { w = 30, h = 3 }
for y = 1, 3 do
    for x = 1, 30 do
        if sawMap[y][x] == 1 then
            table.insert(saw, { 'fRect', x - 1, y - 1, 1, 1 })
        end
    end
end
saw = GC.load(saw)
saw:setFilter('nearest', 'nearest')
saw:setWrap('repeat', 'repeat')

local sawQuad = GC.newQuad(0, 0, 180, 3, saw)
local bannerQuad = GC.newQuad(0, 220, 512, 256, TEXTURE.logo)
local function dblMidDraw(obj, x, y)
    GC.mDraw(obj, x, y)
    GC.setAlpha(.626)
    GC.mDraw(obj, x, y + 2.6)
end
local t30, t50
function RefreshProfile()
    if t30 then
        t30:release()
        t50:release()
    end
    t30 = GC.newText(FONT.get(30))
    t50 = GC.newText(FONT.get(50))

    ---@diagnostic disable
    local pnlColor = TABLE.copy(baseColor)
    local boxColor = STAT.MouseGirl and TABLE.copy(transColor) or TABLE.copy(areaColor)
    local lblColor = TABLE.copy(titleColor)
    local textColor = TABLE.copy(textColor)
    local scoreColor = TABLE.copy(scoreColor)
    ---@diagnostic enable

    if GAME.anyRev then
        pnlColor[1], pnlColor[2] = pnlColor[2], pnlColor[1]
        boxColor[1], boxColor[2] = boxColor[2], boxColor[1]
        lblColor[1], lblColor[2] = lblColor[2], lblColor[1]
        textColor[1], textColor[2] = textColor[2], textColor[1]
        scoreColor[1], scoreColor[2] = scoreColor[2], scoreColor[1]
    end

    GC.setCanvas(setup)
    GC.origin()
    GC.clear(pnlColor[1], pnlColor[2], pnlColor[3], 0)

    -- Banner
    GC.setColor(.42, .42, .42)
    --GC.draw(TEXTURE.logo, bannerQuad, 0, 10, 0, 2800 / 512, 150 / 256)

    -- Main panel & frame
    GC.setColor(pnlColor)
    -- base
    GC.rectangle('fill', 0, 0, 2250, 1440)
    -- deco
    GC.draw(saw, sawQuad, 0, 1440 - 560, 0, 7.2, 7.2, 0, 3)
    -- top ribbon (badges)
    GC.setColor(boxColor)
    GC.rectangle('fill', 00, 210, 2250, 60)
    -- bottom ribbon
    GC.rectangle('fill', 0, 1440, 1800, -90)
    -- github link
    FONT.set(50)
    GC.setColor(scoreColor)
    GC.printf("↗  MOUSE CHANNEL", 0, 1370, 1200, 'center')
    -- bottom dark
    GC.setColor(0, 0, 0, .3)
    --GC.rectangle('fill', 0, 720, 1200, -3)
    -- right dark
    GC.setColor(0, 0, 0, .15)
    --GC.rectangle('fill', 1200, 720, -3, -560)
    --GC.draw(TEXTURE.transition, 1200, 720 - 560, -1.5708, .626, -3)
    -- left light
    GC.setColor(1, 1, 1, .15)
    --GC.rectangle('fill', 0, 720, 3, -560)
    --GC.draw(TEXTURE.transition, 0, 720 - 560, -1.5708, .626, 3)

    -- X
    FONT.set(30)
    GC.setColor(COLOR.DL)
    GC.print("CLOSE", 1068 - 10, 45 - 3, 0, 1.2)

    -- PFP
    local avatar = AVATAR or TEXTURE.stat.avatar
    GC.setColor(1, 1, 1)
    GC.stc_setComp()
    if not STAT.MouseGirl then
    GC.stc_rect(2650-1440, 300, 4000, 4000, 0)
    GC.draw(avatar, 2650-1440, 300, 0, 1040 / math.min(avatar:getDimensions()))
    else
        GC.stc_rect(0, 0, 3000, 3000, 0)
        GC.draw(avatar, -150, 0, 0, 0.5)
    end
    GC.stc_stop()

    -- ID
    FONT.set(30)
    GC.print(("Joined on " .. STAT.joinDate):upper(), 30, 96, 0, .7)
    FONT.set(50)
    GC.setColor(COLOR.L)
    GC.print(STAT.uid .. " Lv" .. STAT.level, 30, 18, 0, 1.2)
    

    -- Time
    GC.ucs_move(1065, 165)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, 110, 40, 5)
    GC.setColor(1, 1, 1)
    FONT.set(30)
    GC.mStr(STAT.totalTime <= 60000 and
        { scoreColor, floor(STAT.totalTime / 60), textColor, "min" }
        or { scoreColor, floor(STAT.totalTime / 3600), textColor, "H" },
        55, 0)
    GC.ucs_back()

    -- Small badges
    local badgeCount = 0
    local badgeScroll = 0
    badgeList = badgeCount
    local badges = TABLE.sort(TABLE.getKeys(STAT.badge), function(a, b)
        return (BadgeData[a] or BadgeData[0]).prio < (BadgeData[b] or BadgeData[0]).prio
    end)
    for i = 1, #badges do
        local id = badges[i]
        
            if TEXTURE.stat.badges[id] then
                badgeCount = badgeCount + 1
                if i > (scroll*50) and i <= 50+(scroll*50) then
                GC.mDraw(TEXTURE.stat.badges[id], (6 + 44 * badgeCount) - (scroll*2200), 242, 0, 50 / math.max(TEXTURE.stat.badges[id]:getDimensions()))
                end
                local bd = BadgeData[id] or BadgeData[0]
                bpage = floor(badgeCount/50)
            end
    end
    STAT.badges = badgeCount

    -- Clicker Badge
    if STAT.clicker then
        GC.setColor(1, 1, 1)
        GC.mDraw(TEXTURE.stat.clicker, 970, 182, 0, .626)
        local rating, cap = calculateRating()
        local clickerLV = 0
        if STAT.totalTime >= 3600 * 26 then clickerLV = clickerLV + 1 end
        if STAT.maxHeight >= 10000 and STAT.minTime <= 42 then clickerLV = clickerLV + 1 end
        if MATH.sumAll(GAME.completion) == 18 then clickerLV = clickerLV + 1 end
        for i = 1, MATH.floor((rating-30000)/10000) do clickerLV = clickerLV + 1 end
        if rating >= 25000 then clickerLV = clickerLV + 1 end
        if clickerLV < 20 then
        for i = 0, (clickerLV - 1) or 25 do
            GC.mDraw(TEXTURE.stat.clicker_star, 879 - i * 34, 182, 0, .626)
        end
    else
        for i = 0, 24 do
            GC.mDraw(TEXTURE.stat.clicker_star, 879 - i * 34, 182, 0, .626)
        end
    end
        if clickerLV > 25 then clickerLV = 25 end
    end

    -- Introduction
    GC.ucs_move(25, 280)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, 1150, 80)
    FONT.set(70)
    GC.setColor(lblColor)
    --GC.print("ABOUT  ME", 7, 2, 0, .8)
    GC.setColor(COLOR.Y)
    GC.print((scroll + 1) .. "/" .. (bpage + 1), 480, -17, 0, 1.2)
    GC.print("←", 0, -22, 0, 1.2)
    GC.print("→", 1068, -22, 0, 1.2)
    GC.ucs_back()

    GC.setLineWidth(2)

    local bw, bh = 370, 120

    -- Rating
    local rating, cap = calculateRating()
    GC.ucs_move(25, 370)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, bw, bh)
    FONT.set(30)
    GC.setColor(rating <= 25000 and lblColor or textColor)
    GC.line(7, bh - 30, bw - 7, bh - 30)
    GC.setColor(lblColor)
    GC.print("CHAKRA ESCENCE", 7, 2, 0, .8)
    -- Number
    t30:set(
        rating >= 2e6 and "ETERNITY" or
        rating >= 1e6 and "INFINITY" or
        rating >= 500000 and "FINITY" or
        rating >= 100000 and "TRANSCENSION" or
        rating >= 90000 and "ASCENDED, PHASE 5" or
        rating >= 80000 and "ASCENDED, PHASE 4" or
        rating >= 70000 and "ASCENDED, PHASE 3" or
        rating >= 60000 and "ASCENDED, PHASE 2" or
        rating >= 50000 and "ASCENDED" or
        rating >= 40500 and "ASCENSION READY" or
        rating >= 40000 and "THE VERY BEST!" or
        rating >= 37000 and "ALMOST THERE!" or
        rating >= 34000 and "YOU ARE GETTING THERE!" or
        rating >= 30000 and "YOU'RE NOT FAR OFF." or
        "CALCULATED FROM CAREER"
    )
    GC.mDraw(t30, bw / 2, 105, 0, .7)
    t50:set(tostring(rating))
    GC.setColor(scoreColor)
    dblMidDraw(t50, bw / 2, bh / 2 - 4)
    -- CR
    t30:set("CE")
    GC.setColor(scoreColor)
    dblMidDraw(t30, bw / 2 + t50:getWidth() / 2 + t30:getWidth() / 2, bh / 2 + 4)
    -- Rank
    local rank =
        MATH.clamp(math.ceil(rating / 2000), 1, 75)
    local rankIcon = TEXTURE.stat.rank[rank]
    if rating >= 120000 then 
        rank=MATH.clamp((math.ceil(rating / 10000)-12), 1, 218)
        rankIcon = TEXTURE.stat.upperRank[rank]
     end
    GC.setColor(1, 1, 1)
    --GC.mDraw(rankIcon, bw / 2 - t50:getWidth() / 2 - 26, bh / 2, 0, 62 / rankIcon:getWidth())
    GC.draw(rankIcon, 700, 550,0, 400 / rankIcon:getWidth())
    if rank > 0 then
        -- Progress Bar
        GC.setColor(rating <= rating and textColor or scoreColor)
        GC.line(7, bh - 30,
            MATH.lerp(7, bw - 7,
                rank <= rank and rating % 2000 / 2000 or
                rating <= 999999999 and MATH.iLerp(23800, 999999999, rating) or
                MATH.iLerp(999999999, cap, rating)),
            bh - 30
        )
    STAT.rating=rating
    end
    GC.ucs_back()

    -- Height
    GC.ucs_move(412.5, 370)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, bw, bh)
    FONT.set(30)
    GC.setColor(lblColor)
    GC.print("BEST ASCENSION", 7, 2, 0, .8)
    GC.line(7, bh - 30, bw - 7, bh - 30)
    GC.setColor(textColor)
    t30:set(STAT.heightDate)
    GC.mDraw(t30, bw / 2, 105, 0, .75)
    GC.setColor(scoreColor)
    t50:set(STAT.maxHeight <= 0 and "---" or tostring(STAT.maxHeight))
    dblMidDraw(t50, bw / 2, bh / 2 - 4)
    GC.setColor(textColor)
    t30:set(STAT.maxHeight <= 0 and "" or "M")
    dblMidDraw(t30, bw / 2 + t50:getWidth() / 2 + t30:getWidth() / 2, bh / 2 + 4)
    GC.ucs_back()

    -- Speedrun
    GC.ucs_move(800, 370)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, bw, bh)
    FONT.set(30)
    GC.setColor(lblColor)
    GC.print("FASTEST EXPLORATION", 7, 2, 0, .8)
    GC.line(7, bh - 30, bw - 7, bh - 30)
    GC.setColor(textColor)
    t30:set(STAT.timeDate)
    GC.mDraw(t30, bw / 2, 105, 0, .75)
    GC.setColor(scoreColor)
    t50:set(STAT.minTime >= 1560 and "---" or tostring(STAT.minTime))
    dblMidDraw(t50, bw / 2, bh / 2 - 4)
    GC.setColor(textColor)
    t30:set(STAT.minTime >= 1560 and "" or "S")
    dblMidDraw(t30, bw / 2 + t50:getWidth() / 2 + t30:getWidth() / 2, bh / 2 + 4)
    GC.ucs_back()

    -- Career
    GC.ucs_move(25, 500)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, 570, bh)
    FONT.set(30)
    GC.setColor(lblColor)
    GC.print("CAREER", 7, 2, 0, .8)
    GC.setColor(1, 1, 1)
    local maxComp = TABLE.countAll(GAME.completion, 0) == 9 and 9 or 18
    for _, l in next, {
        { t = { textColor, "1Mod Ascent" },                                                      x = 26,  y = 33 },
        { t = { textColor, "1-Mod Ascent" },                                                      x = 16,  y = 33 },
        { t = { textColor, "1-Mod Speedrun" },                                                    x = 16,  y = 58 },
        { t = { textColor, "Achievements" },                                                      x = 16,  y = 83 },
        { t = { scoreColor, crProgress.f10 .. " / " .. maxComp },                                 x = 190, y = 33 },
        { t = { scoreColor, crProgress.sr .. " / " .. maxComp },                                  x = 190, y = 58 },
        { t = { scoreColor, crProgress.achvGet .. " AP"},                  x = 190, y = 83 },
        { t = { textColor, "Best Ascension" },                                                     x = 300, y = 8 },
        { t = { textColor, "Fastest Explore" },                                                     x = 300, y = 33 },
        { t = { textColor, "Total ZP" },                                                     x = 300, y = 58 },
        { t = { textColor, "Zenith Level" },                                                   x = 300, y = 83 },
        { t = { scoreColor, STAT.maxHeight <= 0 and "---" or MATH.round(STAT.maxHeight) .. "m" }, x = 470, y = 8 },
        { t = { scoreColor, STAT.minTime >= 1560 and "---" or MATH.round(STAT.minTime) .. "s" },  x = 470, y = 33 },
        { t = { scoreColor, CONF.shortScale and (STAT.peakZP > 1e13 and MATH.floor(STAT.peakZP/1e12)..'T' or STAT.peakZP > 1e10 and MATH.floor(STAT.peakZP/1e9)..'B' or STAT.peakZP > 1e7 and MATH.floor(STAT.peakZP/1e6)..'M' or STAT.peakZP > 1e5 and MATH.floor(STAT.peakZP/1e3)..'k' or MATH.round(STAT.peakZP)) or MATH.floor(STAT.peakZP), textColor, "" },                      x = 430, y = 58 },
        { t = { scoreColor, STAT.level, textColor, "" },                             x = 430, y = 83 },
    } do GC.print(l.t, l.x, l.y, 0, .75) end
    -- GC.rectangle('fill', 0, 0, bw, bh)
    GC.setColor(lblColor)
    GC.rectangle('fill', 315, 121, 254, 18)
    GC.setColor(scoreColor)
    GC.rectangle('fill', 315, 120, ((((STAT.peakZP/500)^.55+(STAT.peakZP/(5000+(MATH.max(0,(STAT.peakZP-4e6))/5000)))+1) % 1)*254), 20)
    GC.ucs_back()
    scene.widgetList.peakZP.floatText = "" .. MATH.round((((STAT.peakZP/500)^.55+(STAT.peakZP/(5000+(MATH.max(0,(STAT.peakZP-4e6))/5000)))+1) % 1)*100) .. "% towards Level " .. MATH.round(level + 1)
    scene.widgetList.peakZP:reset()
    scene.widgetList.achbonus.floatText = "AP from achievements increases starting Speed Level by " .. (MATH.floor(STAT.achv/50)) .. ". \nThis bonus is currently INACTIVE. You can toggle it in config."
    if STAT.ExtraSpeed then scene.widgetList.achbonus.floatText = "AP from achievements increases starting Speed Level by " .. (MATH.floor(STAT.achv/50)) .. ". \nThis bonus is currently ACTIVE. You can toggle it in config." end
    scene.widgetList.achbonus:reset()
    scene.widgetList.masterhint.floatText = "After mastering the upright version of a mod,\ncontinue reaching F10 with that mod active to progress the mastery!\nEvery 100 Master Points on a mod will increase your mastery level,\nwhich will give you a good amount of extra CE.\nYou can view your current mastery levels on the main screen.\nReverse materies share their levels with upright if you have them.\nReaching F10 with the mod upright gives 1 Mastery Point.\n If it's active in reverse, you'll get 2, and if it's ultra, you'll get 4.\nEasy mods don't count for mastery points.\nCurrent maximal mastery level is "..mLvMax.."."
    scene.widgetList.masterhint:reset()

    -- Full stats
    GC.ucs_move(635, 500)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, 570, bh)
    FONT.set(30)
    for _, l in next, {
                { k = "Game",    v = { scoreColor, STAT.totalGame },                                   x = 26,  y = 08, d = 80 },
        { k = "Ascent",  v = { scoreColor, STAT.totalF10 },                                    x = 26,  y = 33, d = 80 },
        { k = "Giga",    v = { scoreColor, STAT.totalGiga },                                   x = 26,  y = 58, d = 80 },
        { k = "Floor",   v = { scoreColor, STAT.totalFloor },                                  x = 26,  y = 83, d = 80 },
        { k = "Flip",    v = { scoreColor, STAT.totalFlip },                                   x = 194, y = 08, d = 82 },
        { k = "Quest",   v = { scoreColor, STAT.totalQuest },                                  x = 194, y = 33, d = 82 },
        { k = "Perfect", v = { scoreColor, STAT.totalPerfect },                                x = 194, y = 58, d = 82 },
        { k = "Attack",  v = { scoreColor, STAT.totalAttack },                                 x = 194, y = 83, d = 82 },
        { k = "Height",  v = { scoreColor, floor(STAT.totalHeight * .001), textColor, " km" }, x = 380, y = 08, d = 82 },
        { k = "Weight",   v = { scoreColor, floor(STAT.totalBonus * .001), textColor, " kg" },  x = 380, y = 33, d = 82 },
        { k = "KOs",     v = { scoreColor, STAT.totalKO },                                     x = 380, y = 58, d = 82 },
        { k = "Revives", v = { scoreColor, STAT.totalRevive },                                 x = 380, y = 83, d = 82 },
    } do
        GC.setColor(textColor)
        GC.print(l.k, l.x, l.y, 0, .75)
        GC.setColor(1, 1, 1)
        GC.print(l.v, l.x + l.d, l.y, 0, .75)
    end
    GC.ucs_back()
    GC.ucs_move(25, 640)
    FONT.set(30)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, 300, 480)
    GC.setColor(lblColor)
    GC.print("CE BREAKDOWN", 7, 2, 0, .8)
    for _, l in next, {
        { k = "Maximal Height",    v = { scoreColor, MATH.floor(6000 * norm(MATH.icLerp(50, 6200, STAT.maxHeight), 6.2))+MATH.min(MATH.floor(STAT.maxHeight / 10),93999) }, x = 26,  y = 33, d = 200 },
        { k = "Fastest Time",  v = { scoreColor, MATH.floor(6000 * norm(MATH.icLerp(420, 76.2, STAT.minTime), -.5)) },  x = 26,  y = 58, d = 200 },
        { k = "Single Mod Ascent",    v = { scoreColor, MATH.floor(3600 * norm(MATH.icLerp(0, #ModData.deck * 2, crProgress.f10), .62)) },  x = 26,  y = 83, d = 200 },
        { k = "Single Mod Speed",    v = { scoreColor, MATH.floor(2400 * norm(MATH.icLerp(0, #ModData.deck * 2, crProgress.sr), .62)) },  x = 26, y = 108, d = 200 },
        { k = "Zenith Points",   v = { scoreColor,MATH.floor(3600 * norm(MATH.icLerp(0, 26e4, STAT.zp), 4.2)) + MATH.floor(2400 * norm(MATH.icLerp(0, 67009019, STAT.zp), 2.6)) },    x = 26, y = 133, d = 200 },
        { k = "Zenith Level",  v = { scoreColor,(level)}, x = 26, y = 158, d = 200},
        { k = "Achievements", v = { scoreColor, MATH.floor((7500 * norm(MATH.icLerp(0, crProgress.achvAll, crProgress.achvGet), 2.6)))+(crProgress.achvGet * 5)+MATH.floor(((crProgress.achvGet * crProgress.achvGet)/(20+(crProgress.achvGet/100)))+(wreaths * 37)) }, x = 26, y = 183, d = 200 },
        { k = "Badges",  v = { scoreColor, (343*STAT.badges) },                                                     x = 26, y = 208, d = 200 },
        { k = "Speed Entries",    v = { scoreColor, MATH.floor((STAT.totalGiga * 0.2) + (STAT.totalTera * 0.3)+ (STAT.totalPeta * 0.4)+ (STAT.totalExa * 0.5) + (STAT.totalZeta * 0.6) + (STAT.totalYotta * 0.7) + (STAT.totalRonna * 0.8) + (STAT.totalQuetta * 0.9) + (STAT.totalDeka) + (STAT.totalTermina) + (STAT.totalLumina) + (STAT.totalSingula) + (STAT.totalUniva) + (STAT.totalMultiva) + (STAT.totalExista) + (STAT.totalChroma)) }, x = 26, y = 233, d = 200 },
        { k = "Total Quests",  v = { scoreColor, floor(STAT.totalQuest / 50) },                     x = 26, y = 258, d = 200 },
        { k = "Total Flips",   v = { scoreColor, MATH.floor(STAT.totalFlip / 100) },                      x = 26, y = 283, d = 200 },
        { k = "Total Perfects",   v = { scoreColor, MATH.floor(STAT.totalPerfect / 50) },                      x = 26, y = 308, d = 200 },
        { k = "Total Height",   v = { scoreColor, MATH.floor(MATH.min(STAT.totalHeight / 2000,10000)) },                      x = 26, y = 333, d = 200 },
        { k = "Total Bonus",    v = { scoreColor, MATH.floor(MATH.min(STAT.totalBonus / 1000,10000)) },                      x = 26, y = 358, d = 200 },
        { k = "Total Floors",    v = { scoreColor, MATH.floor(STAT.totalFloor / 5) },                      x = 26, y = 383, d = 200 },
        { k = "Total Attack",    v = { scoreColor, MATH.floor(STAT.totalAttack / 200) },                      x = 26, y = 408, d = 200 },
        { k = "Maximal Floor",    v = { scoreColor, MATH.floor(STAT.maxFloor * 100) },                      x = 26, y = 433, d = 200 },
        { k = aCR>0 and "Master Level" or "",    v = { scoreColor, aCR>0 and aCR or "" },                      x = 26, y = 458, d = 200 },
    } do
        GC.setColor(textColor)
        GC.print(l.k, l.x, l.y, 0, .75)
        GC.setColor(1, 1, 1)
        GC.print(l.v, l.x + l.d, l.y, 0, .75)
    end
    GC.ucs_back()
    GC.ucs_move(340, 640)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, 254, 420)
    FONT.set(30)
    GC.setColor(lblColor)
    GC.print("SPEED ENTRIES", 7, 2, 0, .8)
    for _, l in next, {
        { k = "Teraspeed",    v = { scoreColor, STAT.totalTera }, x = 26,  y = 33, d = 160 },
        { k = "Petaspeed",  v = { scoreColor, STAT.totalPeta },  x = 26,  y = 58, d = 160 },
        { k = "Exaspeed",    v = { scoreColor, STAT.totalExa         },  x = 26,  y = 83, d = 160 },
        { k = "Zetaspeed",    v = { scoreColor, STAT.totalZeta },  x = 26, y = 108, d = 160 },
        { k = "Yottaspeed",   v = { scoreColor, STAT.totalYotta },    x = 26, y = 133, d = 160 },
        { k = "Ronnaspeed", v = { scoreColor, STAT.totalRonna }, x = 26, y = 158, d = 160 },
        { k = "Quettaspeed",  v = { scoreColor, STAT.totalQuetta }, x = 26, y = 183, d = 160 },
        { k = "Dekaspeed",  v = { scoreColor, STAT.totalDeka }, x = 26, y = 208, d = 160 },
        { k = "Terminaspeed",  v = { scoreColor, STAT.totalTermina }, x = 26, y = 233, d = 160 },
        { k = "Luminaspeed",  v = { scoreColor, STAT.totalLumina }, x = 26, y = 258, d = 160 },
        { k = "Singulaspeed",  v = { scoreColor, STAT.totalSingula }, x = 26, y = 283, d = 160 },
        { k = "Univaspeed",  v = { scoreColor, STAT.totalUniva }, x = 26, y = 308, d = 160 },
        { k = "Multivaspeed",  v = { scoreColor, STAT.totalMultiva }, x = 26, y = 333, d = 160 },
        { k = "Existaspeed",  v = { scoreColor, STAT.totalExista }, x = 26, y = 358, d = 160 },
        { k = "Chromaspeed",  v = { scoreColor, STAT.totalChroma }, x = 26, y = 383, d = 160 },
    } do
        GC.setColor(textColor)
        GC.print(l.k, l.x, l.y, 0, .75)
        GC.setColor(1, 1, 1)
        GC.print(l.v, l.x + l.d, l.y, 0, .75)
    end
    GC.ucs_back()
    GC.ucs_move(600, 640)
    GC.setColor(boxColor)
    GC.rectangle('fill', 0, 0, 280, 260)
    GC.setColor(COLOR.D)
    GC.rectangle('fill', 240, 35, 280, 25*9)
    GC.setColor(COLOR.lD)
    GC.rectangle('fill', 520, 35, 40, 25*9)
    GC.setColor(STAT.heaven["EX"]<(mLvMax*100) and COLOR.dY or COLOR.L)
    GC.rectangle('fill', 240, 35,STAT.heaven["EX"]<(mLvMax*100) and ((STAT.heaven["EX"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["NH"]<(mLvMax*100) and COLOR.M or COLOR.L)
    GC.rectangle('fill', 240, 60, STAT.heaven["NH"]<(mLvMax*100) and ((STAT.heaven["NH"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["MS"]<(mLvMax*100) and COLOR.O or COLOR.L)
    GC.rectangle('fill', 240, 85, STAT.heaven["MS"]<(mLvMax*100) and ((STAT.heaven["MS"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["GV"]<(mLvMax*100) and COLOR.Y or COLOR.L)
    GC.rectangle('fill', 240, 110, STAT.heaven["GV"]<(mLvMax*100) and ((STAT.heaven["GV"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["VL"]<(mLvMax*100) and COLOR.R or COLOR.L)
    GC.rectangle('fill', 240, 135, STAT.heaven["VL"]<(mLvMax*100) and ((STAT.heaven["VL"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["DH"]<(mLvMax*100) and COLOR.S or COLOR.L)
    GC.rectangle('fill', 240, 160, STAT.heaven["DH"]<(mLvMax*100) and ((STAT.heaven["DH"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["IN"]<(mLvMax*100) and COLOR.P or COLOR.L)
    GC.rectangle('fill', 240, 185, STAT.heaven["IN"]<(mLvMax*100) and ((STAT.heaven["IN"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["AS"]<(mLvMax*100) and COLOR.G or COLOR.L)
    GC.rectangle('fill', 240, 210, STAT.heaven["AS"]<(mLvMax*100) and ((STAT.heaven["AS"] % 100) *2.8) or 280, 25)
    GC.setColor(STAT.heaven["DP"]<(mLvMax*100) and COLOR.W or COLOR.L)
    GC.rectangle('fill', 240, 235, STAT.heaven["DP"]<(mLvMax*100) and ((STAT.heaven["DP"] % 100) *2.8) or 280, 25)
GC.setColor(COLOR.L)
    GC.rectangle('fill', 240+(28*1), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*2), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*3), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*4), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*5), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*6), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*7), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*8), 35, 1, 25*9)
    GC.rectangle('fill', 240+(28*9), 35, 1, 25*9)
    GC.rectangle('fill', 240, 35+(25*1), 280, 1)
    GC.rectangle('fill', 240, 35+(25*2), 280, 1)
    GC.rectangle('fill', 240, 35+(25*3), 280, 1)
    GC.rectangle('fill', 240, 35+(25*4), 280, 1)
    GC.rectangle('fill', 240, 35+(25*5), 280, 1)
    GC.rectangle('fill', 240, 35+(25*6), 280, 1)
    GC.rectangle('fill', 240, 35+(25*7), 280, 1)
    GC.rectangle('fill', 240, 35+(25*8), 280, 1)
    FONT.set(30)
    GC.setColor(lblColor)
    GC.print("MOD MASTERY (1Lv/100)", 7, 2, 0, .8)
    for _, l in next, {
        { k = "Expert",    v = { scoreColor, STAT.heaven["EX"] }, x = 26,  y = 33, d = 130 },
        { k = "No Hold",  v = { scoreColor, STAT.heaven["NH"] },  x = 26,  y = 58, d = 130 },
        { k = "Messiness",    v = { scoreColor, STAT.heaven["MS"]         },  x = 26,  y = 83, d = 130 },
        { k = "Gravity",    v = { scoreColor, STAT.heaven["GV"] },  x = 26, y = 108, d = 130 },
        { k = "Volatile",   v = { scoreColor, STAT.heaven["VL"] },    x = 26, y = 133, d = 130 },
        { k = "Double Hole", v = { scoreColor, STAT.heaven["DH"] }, x = 26, y = 158, d = 130 },
        { k = "Invisible",  v = { scoreColor, STAT.heaven["IN"] }, x = 26, y = 183, d = 130 },
        { k = "All-Spin",  v = { scoreColor, STAT.heaven["AS"] }, x = 26, y = 208, d = 130 },
        { k = "Duo",  v = { scoreColor, STAT.heaven["DP"] }, x = 26, y = 233, d = 130 },
    } do
        GC.setColor(textColor)
        GC.print(l.k, l.x, l.y, 0, .75)
        GC.setColor(1, 1, 1)
        GC.print(l.v, l.x + l.d, l.y, 0, .75)
    end
    for _, l in next, {
        { k = "",    v = { COLOR.lO, STAT.heaven["EX"] < (mLvMax*100) and math.floor(STAT.heaven["EX"]/100) or mLvMax }, x = 26,  y = 33, d = 500 },
        { k = "",  v = { COLOR.lM, STAT.heaven["NH"] < (mLvMax*100) and math.floor(STAT.heaven["NH"]/100) or mLvMax },  x = 26,  y = 58, d = 500 },
        { k = "",    v = { COLOR.O, STAT.heaven["MS"] < (mLvMax*100) and math.floor(STAT.heaven["MS"]/100) or mLvMax         },  x = 26,  y = 83, d = 500 },
        { k = "",    v = { COLOR.lY, STAT.heaven["GV"] < (mLvMax*100) and math.floor(STAT.heaven["GV"]/100) or mLvMax },  x = 26, y = 108, d = 500 },
        { k = "",   v = { COLOR.lR, STAT.heaven["VL"] < (mLvMax*100) and math.floor(STAT.heaven["VL"]/100) or mLvMax },    x = 26, y = 133, d = 500 },
        { k = "", v = { COLOR.lS, STAT.heaven["DH"] < (mLvMax*100) and math.floor(STAT.heaven["DH"]/100) or mLvMax }, x = 26, y = 158, d = 500 },
        { k = "",  v = { COLOR.lP, STAT.heaven["IN"] < (mLvMax*100) and math.floor(STAT.heaven["IN"]/100) or mLvMax }, x = 26, y = 183, d = 500 },
        { k = "",  v = { COLOR.lG, STAT.heaven["AS"] < (mLvMax*100) and math.floor(STAT.heaven["AS"]/100) or mLvMax }, x = 26, y = 208, d = 500 },
        { k = "",  v = { COLOR.lW, STAT.heaven["DP"] < (mLvMax*100) and math.floor(STAT.heaven["DP"]/100) or mLvMax }, x = 26, y = 233, d = 500 },
    } do
        GC.setColor(textColor)
        --GC.print(l.k, l.x, l.y, 0, .75)
        GC.setColor(1, 1, 1)
        GC.print(l.v, l.x + l.d, l.y-6, 0, 1)
    end
    GC.ucs_back()

    -- Watermark
    if TestMode then
        GC.ucs_move(600, 360)
        GC.setColor(1, 1, 1, .26)
        GC.mDraw(TEXTS.test, 0, 0, -.26, 10)
    end

    GC.setCanvas()
end

function scene.load()
    SetMouseVisible(true)
    maskAlpha, cardShow = 0, 0
    TWEEN.new(function(t)
        maskAlpha = t
    end):setDuration(.26):run():setOnFinish(function()
        TWEEN.new(function(t) cardShow = t end):setDuration(.1):run()
    end)

    crProgress.f10 = getF10Completion()
    crProgress.sr = getSpeedrunCompletion()
    crProgress.achvGet, crProgress.achvAll = getAchvCompletion()
    STAT.level = level
    refreshed = false

    RefreshProfile()
end

function scene.keyDown(key, isRep)
    if isRep then return true end
    if (key == 'escape' or key == '`') and cardShow == 1 then
        SFX.play('menuclick')
        TWEEN.new(function(t)
            cardShow = 1 - t
        end):setDuration(.26):run():setOnFinish(function()
            TWEEN.new(function(t)
                maskAlpha = 1 - t
            end):setDuration(.26):run():setOnFinish(function()
                SCN.back('none')
            end)
        end)
    end
    ZENITHA._cursor.active = true
    return true
end

function scene.update(dt)
    SCN.scenes.tower.update(dt)
    STAT.ZP = STAT.PeakZP
    for _, W in next, SCN.scenes.tower.widgetList do
        W:update(dt)
    end
    if not refreshed then
        RefreshProfile()
        refreshed = true
    end
end

function scene.draw()
    if scroll < 0 then scroll = 0 end
    if scroll > bpage then scroll = bpage end
    SCN.scenes.tower.draw()
    GC.replaceTransform(SCR.xOy)
    WIDGET.draw(SCN.scenes.tower.widgetList)
    SCN.scenes.tower.overDraw()
    GC.origin()
    GC.setColor(0, 0, 0, maskAlpha * .8)
    GC.rectangle('fill', 0, 0, SCR.w, SCR.h)

    if cardShow > 0 then
        GC.replaceTransform(SCR.xOy_m)
        GC.setColor(1, 1, 1, cardShow)
        local k = .9 + cardShow * .1
        GC.mDraw(card, 0, 0, 0, k * .67, k ^ 26 * .67)
    end
end

scene.widgetList = {
    WIDGET.new {
        name = 'peakZP', type = 'hint',
        pos = { .5, .5 }, x = -450, y = -90, w = 180, h = 35,
        color = COLOR.X,
        labelPos = 'topRight',
        labelDist = 2,
        floatFontSize = 30,
        floatText = "", -- Dynamic text
    },
    WIDGET.new {
        name = 'achbonus', type = 'hint',
        pos = { .5, .5 }, x = -640, y = 300, w = 160, h = 35,
        color = COLOR.Y,
        labelPos = 'topRight',
        labelDist = 2,
        text = "AP Bonus",
        floatFontSize = 30,
        floatText = "", -- Dynamic text
    },
    WIDGET.new {
        name = 'masterhint', type = 'hint',
        pos = { .5, .5 }, x = -640, y = 340, w = 160, h = 35,
        color = COLOR.LI,
        labelPos = 'topRight',
        labelDist = 2,
        text = "Mod Mastery",
        floatFontSize = 30,
        floatText = "", -- Dynamic text
    },
    WIDGET.new {
        name = 'full', type = 'button_invis',
        pos = { .5, .5 }, x = -340, y = 450, w = 800, h = 60,
        onPress = function()
            if cardShow == 1 then
                SFX.play('menuconfirm')
                SCN.swapTo('chnl', 'none')
            end
        end,
    },
    -- CLOSE button
    WIDGET.new {
        name = 'close', type = 'button_invis',
        pos = { .5, .5 }, x = -34, y = -436, w = 100, h = 50,
        onClick = function() love.keypressed('escape') end,
    },
    WIDGET.new {
        name = 'left', type = 'button_invis',
        pos = { .5, .5 }, x = -710, y = -267.5, w = 50, h = 50,
        color = COLOR.V,
        onClick = function() love.keypressed('a') end,
    },
    WIDGET.new {
        name = 'right', type = 'button_invis',
        pos = { .5, .5 }, x = 15, y = -267.5, w = 50, h = 50,
        color = COLOR.V,
        onClick = function() love.keypressed('d') end,
    },
    -- BADGES button
    --WIDGET.new {
    --    name = 'BADGES', type = 'button',
    --    fontSize = 30, textColor = COLOR.L, text = "BADGES",
    --    pos = { .5, .5 }, x = -274, y = -436, w = 150, h = 50,
    --    onClick = function() SCN.swapTo('badge', 'none') end,
    --    color = COLOR.B,
    --},
    -- Inside the profile card
    WIDGET.new {
        name = 'protect', type = 'button_invis',
        pos = { .5, .5 }, w = 1380, h = 960,
    },
    -- Outside the profile card
    WIDGET.new {
        type = 'button_invis',
        pos = { .5, .5 }, w = 3500, h = 2600,
        onClick = function() love.keypressed('escape') end,
    },
}



function scene.keyDown(key, isRep)
    local timer = 30
    if isRep then return true end
    if key == 'a' and scroll > 0 then
            scroll = scroll - 1
            --scene.widgetList.link:resetPos()
            RefreshProfile()
    end
    if key == 'd' and scroll < bpage then
            scroll = scroll + 1
            --scene.widgetList.link:resetPos()
            RefreshProfile()
    end
    if key == 'escape' or key == 'f2' then
        SFX.play('menuclick')
        SCN.back('none')
    end
    if scroll < 0 then scroll = 0 end
    if scroll > bpage then scroll = bpage end
    ZENITHA._cursor.active = true
    return true
end
--for i = 1, totalBadges do
--    table.insert(scene.widgetList, (i+(scroll*50)), WIDGET.new {
--        name = 'link', type = 'hint',
--        text = "",
--        pos = { .5, .5 }, x = (-850 + 33.5 * (i - 1)), y = -32000, w = 35,
--        color = COLOR.X,
--        labelPos = 'topRight',
--        floatFontSize = 30,
--        floatText = "", -- Dynamic text
--
--    })
--end

return scene
