-- VsPchelka / Psych Engine 1.0.4

local CAMERA_ZOOM = 0.80
local INTRO_BLACK_TIME = 5000       -- 5 seconds
local END_SCREEN_START = 245060     -- 9 seconds before the 254.06-second song ends
local END_CARD_FADE_START = END_SCREEN_START -- show the end card as soon as final darkening begins
local FADE_DURATION = 1             -- transition duration in seconds
local END_CARD_FADE_DURATION = FADE_DURATION -- end card fades in together with the final darkening

local positionApplied = false
local introFadeStarted = false
local endFadeStarted = false
local endCardFadeStarted = false

-- Hide opponent and girlfriend
local function hideExtraCharacters()
    setProperty('dadGroup.visible', false)
    setProperty('dad.visible', false)

    setProperty('gfGroup.visible', false)
    setProperty('gf.visible', false)
end

-- Hide health bar, icons and opponent arrows
local function hideHUD()
    setProperty('healthBarBG.visible', false)
    setProperty('healthBar.visible', false)

    setProperty('iconP1.visible', false)
    setProperty('iconP2.visible', false)

    for i = 0, 3 do
        setPropertyFromGroup('strumLineNotes', i, 'alpha', 0)
    end
end

-- Center Player 1 arrows
local function centerPlayerArrows()
    local centerX = screenWidth / 2
    local arrowWidth = 112
    local firstX = centerX - (arrowWidth * 2)

    for i = 0, 3 do
        setPropertyFromGroup('strumLineNotes', i + 4, 'x', firstX + (i * arrowWidth))
    end
end

-- Focus camera on Pchelka
local function focusOnPchelka()
    local x = getMidpointX('boyfriend') - (getProperty('boyfriend.offset.x') or 0)
    local y = getMidpointY('boyfriend') - (getProperty('boyfriend.offset.y') or 0)
    setCameraFollowPoint(x, y)
end

-- Full-screen black overlay used for the intro and final fade to black.
local function createBlackScreen()
    makeLuaSprite('pchelkaBlackScreen', nil, 0, 0)
    makeGraphic('pchelkaBlackScreen', screenWidth, screenHeight, '000000')
    setObjectCamera('pchelkaBlackScreen', 'hud')
    addLuaSprite('pchelkaBlackScreen', true)
    setProperty('pchelkaBlackScreen.alpha', 1)
end

-- End card sits above the black overlay and fades in during the last 2 seconds.
local function createEndCard()
    makeLuaSprite('pchelkaEndCard', 'endcard', 0, 0)
    scaleObject('pchelkaEndCard', screenWidth / 1672, screenHeight / 941)
    setObjectCamera('pchelkaEndCard', 'hud')
    screenCenter('pchelkaEndCard', 'xy')
    setProperty('pchelkaEndCard.alpha', 0)
    addLuaSprite('pchelkaEndCard', true)
end

function onCreatePost()
    setProperty('defaultCamZoom', CAMERA_ZOOM)
    setProperty('camGame.zoom', CAMERA_ZOOM)

    if not positionApplied then
        local currentWidth = getProperty('boyfriend.width')
        local targetX = (screenWidth / CAMERA_ZOOM - currentWidth) / 2 - 150
        setProperty('boyfriend.x', targetX)
        positionApplied = true
    end

    hideExtraCharacters()
    hideHUD()
    centerPlayerArrows()
    focusOnPchelka()

    -- Add black first, then the end card above it.
    createBlackScreen()
    createEndCard()
end

function onMoveCamera(focus)
    focusOnPchelka()
end

function onUpdatePost(elapsed)
    hideExtraCharacters()
    hideHUD()
    centerPlayerArrows()
    focusOnPchelka()

    local songPos = getSongPosition()

    -- At 5 seconds, fade the opening black screen away to reveal gameplay.
    if not introFadeStarted and songPos >= INTRO_BLACK_TIME then
        doTweenAlpha('pchelkaIntroFade', 'pchelkaBlackScreen', 0, FADE_DURATION, 'linear')
        introFadeStarted = true
    end

    -- During the final 9 seconds, fade to black and keep the screen black.
    if not endFadeStarted and songPos >= END_SCREEN_START then
        doTweenAlpha('pchelkaEndFade', 'pchelkaBlackScreen', 1, FADE_DURATION, 'linear')
        endFadeStarted = true
    end

    -- Reveal the end card at the exact moment the final 9-second darkening begins.
    if not endCardFadeStarted and songPos >= END_CARD_FADE_START then
        doTweenAlpha('pchelkaEndCardFade', 'pchelkaEndCard', 1, END_CARD_FADE_DURATION, 'linear')
        endCardFadeStarted = true
    end
end
