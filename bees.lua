-- SETTINGS
local beeCount = 10 -- How many bees fly on screen
local bees = {}

function onCreate()
    for i = 1, beeCount do
        local startX = math.random(0, 1200)
        local startY = math.random(50, 650)
        local dir = (math.random(0, 1) == 0) and 1 or -1
        
        bees[i] = {
            x = startX,
            baseY = startY,
            dir = dir,
            speed = math.random(2, 5),
            waveSpeed = math.random(2, 5),
            waveHeight = math.random(25, 60),
            spinSpeed = math.random(90, 240) * dir, -- Rotation speed in degrees per second
            angle = math.random(0, 360),
            offset = math.random(0, 100)
        }

        local prefix = 'bee_' .. i .. '_'
        
        -- Back Wing
        makeLuaSprite(prefix .. 'wing2', '', startX, startY)
        makeGraphic(prefix .. 'wing2', 28, 24, '87CEEB')
        setProperty(prefix .. 'wing2.alpha', 0.65)
        setObjectCamera(prefix .. 'wing2', 'other')
        addLuaSprite(prefix .. 'wing2', true)

        -- Front Wing
        makeLuaSprite(prefix .. 'wing1', '', startX, startY)
        makeGraphic(prefix .. 'wing1', 32, 26, 'E0FFFF')
        setProperty(prefix .. 'wing1.alpha', 0.8)
        setObjectCamera(prefix .. 'wing1', 'other')
        addLuaSprite(prefix .. 'wing1', true)

        -- Stinger (black tip at the back)
        makeLuaSprite(prefix .. 'stinger', '', startX, startY)
        makeGraphic(prefix .. 'stinger', 16, 12, '1A1A1A')
        setObjectCamera(prefix .. 'stinger', 'other')
        addLuaSprite(prefix .. 'stinger', true)

        -- Big Yellow Body
        makeLuaSprite(prefix .. 'body', '', startX, startY)
        makeGraphic(prefix .. 'body', 68, 46, 'FFD700')
        setObjectCamera(prefix .. 'body', 'other')
        addLuaSprite(prefix .. 'body', true)

        -- Black Stripes (2 thick stripes)
        makeLuaSprite(prefix .. 'stripe1', '', startX, startY)
        makeGraphic(prefix .. 'stripe1', 12, 46, '1A1A1A')
        setObjectCamera(prefix .. 'stripe1', 'other')
        addLuaSprite(prefix .. 'stripe1', true)

        makeLuaSprite(prefix .. 'stripe2', '', startX, startY)
        makeGraphic(prefix .. 'stripe2', 12, 46, '1A1A1A')
        setObjectCamera(prefix .. 'stripe2', 'other')
        addLuaSprite(prefix .. 'stripe2', true)

        -- Eye (white square)
        makeLuaSprite(prefix .. 'eye', '', startX, startY)
        makeGraphic(prefix .. 'eye', 12, 12, 'FFFFFF')
        setObjectCamera(prefix .. 'eye', 'other')
        addLuaSprite(prefix .. 'eye', true)

        -- Pupil (black dot inside eye)
        makeLuaSprite(prefix .. 'pupil', '', startX, startY)
        makeGraphic(prefix .. 'pupil', 6, 6, '000000')
        setObjectCamera(prefix .. 'pupil', 'other')
        addLuaSprite(prefix .. 'pupil', true)
    end
end

function onUpdate(elapsed)
    local songPos = getSongPosition() / 1000
    
    for i = 1, beeCount do
        local b = bees[i]
        local prefix = 'bee_' .. i .. '_'
        
        -- Move horizontally and wave up and down
        b.x = b.x + (b.speed * b.dir * (elapsed * 60))
        local currentY = b.baseY + math.sin((songPos * b.waveSpeed) + b.offset) * b.waveHeight
        
        -- Spin continuously
        b.angle = (b.angle + b.spinSpeed * elapsed) % 360
        local rad = math.rad(b.angle)
        local cosA = math.cos(rad)
        local sinA = math.sin(rad)

        -- Wrap around screen edges
        if b.dir == 1 and b.x > 1360 then
            b.x = -100
            b.baseY = math.random(50, 650)
        elseif b.dir == -1 and b.x < -100 then
            b.x = 1360
            b.baseY = math.random(50, 650)
        end

        -- Fast wing flap offset
        local wingFlap = math.sin(songPos * 40 + i) * 8

        -- Helper to rotate every part around the bee's center
        local function updatePart(partName, offsetX, offsetY, extraAngle)
            local rotX = offsetX * cosA - offsetY * sinA
            local rotY = offsetX * sinA + offsetY * cosA
            setProperty(prefix .. partName .. '.x', b.x + rotX)
            setProperty(prefix .. partName .. '.y', currentY + rotY)
            setProperty(prefix .. partName .. '.angle', b.angle + (extraAngle or 0))
        end

        -- Update all parts with rotation
        updatePart('body', 0, 0, 0)
        updatePart('wing1', 18, -26 + wingFlap, -15)
        updatePart('wing2', 8, -22 - wingFlap, -25)
        updatePart('stripe1', 14, 0, 0)
        updatePart('stripe2', 38, 0, 0)

        if b.dir == 1 then
            updatePart('stinger', -12, 17, 0)
            updatePart('eye', 50, 10, 0)
            updatePart('pupil', 54, 13, 0)
        else
            updatePart('stinger', 64, 17, 0)
            updatePart('eye', 6, 10, 0)
            updatePart('pupil', 8, 13, 0)
        end
    end
end
