---@type Zenitha.Scene
local scene = {}

local initialized = false
local t1, t2

function scene.load()
    t1, t2 = .26, .42
    love.keyboard.setKeyRepeat(false)
    TEXTS.load:set(SCN.args[1] and "Welcome Back." or "LOAD")
end

scene.keyDown = TRUE

function scene.update(dt)
    dt = math.min(dt, 1 / 26)
    if TASK.lock('init') then
    elseif t1 > 0 then
        t1 = t1 - dt
        if t1 <= 0 then
            for i = 1, #Cards do
                local f10 = Floors[9].top
                local id = Cards[i].id
                local rid = 'r' .. id
                if BEST.highScore[rid] >= f10 then
                   GAME.completion[id] = 2
                else
                for setStr, h in next, BEST.highScore do
                if h >= f10 and setStr:find(rid) then
                    GAME.completion[id] = 2
                    break
                end
            end
        end
        if GAME.completion[id] ~= 2 then
            if BEST.highScore[id] >= f10 then
                GAME.completion[id] = 1
            else
                for setStr, h in next, BEST.highScore do
                    if h >= f10 and (setStr:gsub('^u', ''):gsub('r', ''):find(id) or 0) % 2 == 1 then
                        GAME.completion[id] = 1
                        break
                    end
                end
            end
        end
    end
            if SCN.args[1] then
                GAME.bgH, GAME.height = 0, 0
                GAME.prevPB = -2600
                 GAME.finishTera = false
                for k in next, GAME.completion do
                    GAME.completion[k] = 0
                    GAME.mod[k] = 0
                    if Cards[k].active then
                        Cards[k]:setActive(true)
                    end
                end
                for i = 1, #PieceData - 1 do
                    GAME[PieceData[i].id] = false
                end
                InitProfile()
                LoadSave()
                URM = false
                GAME.pieceEffectID = 0
                GAME.floor = 0
                Initialize(true)
                GAME.clearResultStat()
            end
            if not initialized then
                BGM.setMaxSources(42)
                BGM.load(FILE.load('data/bgm.lua', '-luaon'))
                SFX.load('assets/sfx.ogg', FILE.load('data/sfx.lua', '-luaon'))
                for i = 1, 9 do
                SFX.load('garbagewindup_'..i, 'assets/windup_'..i..'.ogg')
            end
            SFX.load('assets/card_tone_easy.ogg', 
                    {
                        card_tone_expert_easy = { 0, 1.12 },
                        card_tone_nohold_easy = { 1.12, 1.13 },
                        card_tone_messy_easy = { 2.24, 1.13 },
                        card_tone_gravity_easy = { 3.37, 1.12 },
                        card_tone_volatile_easy = { 4.49, 1.13 },
                        card_tone_doublehole_easy = { 5.62, 1.12 },
                        card_tone_invisible_easy = { 6.74, 1.13 },
                        card_tone_allspin_easy = { 7.87, 1.13 },
                        card_tone_duo_easy = { 9, 1 },
                    }
                )
                TASK.new(Daemon_Slow)
                TASK.new(Daemon_Fast)
                TEXTS.load:set("LOAD OK")

                ---@diagnostic disable-next-line
                local _, _, _, _ = TEXTURE.panel.glass_a, TEXTURE.panel.glass_b, TEXTURE.panel.throb_a, TEXTURE.panel.throb_b
                for i = 2, 9 do
                    TEXTURE.towerBG[i]:setWrap('mirroredrepeat', 'mirroredrepeat')
                TEXTURE.towerBGrev[i]:setWrap('mirroredrepeat', 'mirroredrepeat')
                end
                TEXTURE.towerBG[1]:setWrap('mirroredrepeat', 'clampzero')
                TEXTURE.towerBG[10]:setWrap('mirroredrepeat', 'clampzero')
                TEXTURE.towerBGrev[1]:setWrap('mirroredrepeat', 'clampzero')
                TEXTURE.towerBGrev[10]:setWrap('mirroredrepeat', 'clampzero')
                _, _ = TEXTURE.moon, TEXTURE.stars
                for i = 1, #STAT.badge do
                TEXTURE.load(TEXTURE.stat.badges[STAT.badge[i]])
                GC.mDraw(TEXTURE.stat.badges[STAT.badge[i]], 800, 500, 0, 1.6, 2)
                end
                initialized = true
            end
        end
    elseif t2 > 0 then
        t2 = t2 - dt
        if t2 <= 0 then
            PlayBGM('f0')
            SCN.swapTo('tower')
        end
    end
end

function scene.draw()
    GC.setColor(.2, .2, .2)
    GC.strokeDraw('full', 5, TEXTS.load, 800, 500, 0, 1.6, 2, TEXTS.load:getWidth() / 2, TEXTS.load:getHeight() / 2)
    GC.setColor(.4, .4, .4)
    GC.strokeDraw('full', 3, TEXTS.load, 800, 500, 0, 1.6, 2, TEXTS.load:getWidth() / 2, TEXTS.load:getHeight() / 2)
    GC.setColor(.6, .6, .6)
    GC.strokeDraw('full', 1, TEXTS.load, 800, 500, 0, 1.6, 2, TEXTS.load:getWidth() / 2, TEXTS.load:getHeight() / 2)
    GC.setColor(.9, .9, .9)
    GC.mDraw(TEXTS.load, 800, 500, 0, 1.6, 2)
end

return scene
