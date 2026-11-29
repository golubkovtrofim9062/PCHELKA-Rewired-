local canEndSong = false
function onCreatePost()
    addCharacterToList('qtCutscene', 'dad')
    precacheImage('TrashAlley/lightFocus')
end
function makeCutsceneSprite(tag, image, x, y, order, graphic, width, height, color)
    makeLuaSprite(tag, image, x, y)
    if graphic then
        makeGraphic(tag, width, height, color)
    end
    setProperty(tag..'.alpha', 0)
    addLuaSprite(tag)
    setObjectOrder(tag, order)
end
function changeCharacter()
    runHaxeCode([[
        game.dad.changeCharacter('qtCutscene');
        game.dad.x = game.dadMap.get('qtCutscene').x;
        game.dad.y = game.dadMap.get('qtCutscene').y;
    ]])
end
function onEndSong()
    if not canEndSong and isStoryMode then
        setObjectOrder('dadGroup', 400)
        triggerVSliceEvent('FocusCamera', {ease = 'INSTANT', char = 2, x = -30, y = 100})
        changeCharacter()
        playAnim('dad', 'idle', true)
        runTimer('playSounding', 22/24)
        runTimer('spotlightAppears', 2.26)
        runTimer('redBlack', 12)
        runTimer('fadeTransistion', 13)
        runTimer('seemlessTrans', 15.7)
        runTimer('endTheSong', 18)
        doTweenAlpha('sfsdf', 'camHUD', 0, 1)
        canEndSong = true
        return Function_Stop
    end
    return Function_Continue
end
function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'playSounding' then
        playSound('qtsfx')
    end
    if tag == 'spotlightAppears' then
        makeCutsceneSprite('blackScreen', '', -360, -220, getObjectOrder('dadGroup'), true, 2500, 2000, '000000')
        setScrollFactor('blackScreen', 0.99, 0.99)
        makeCutsceneSprite('spotLight', 'TrashAlley/lightFocus', -32, -367, getObjectOrder('dadGroup'))
        doTweenAlpha('fsjknf', 'blackScreen', 1, 1.1)
        doTweenAlpha('lkfdskfn', 'spotLight', 1, 1.1)
    end
    if tag == 'redBlack' then
        makeCutsceneSprite('redScreen', '', -360, -220, getObjectOrder('dadGroup'), true, 2500, 2000, 'b81404')
        setScrollFactor('redkScreen', 0.99, 0.99)
        doTweenAlpha('jkfdnskjdsfn', 'redScreen', 1, 0.7)
        doTweenAlpha('dsfjnsjkfn', 'spotLight', 0, 0.7)
    end
    if tag == 'fadeTransistion' then
        makeCutsceneSprite('cameraFadeWhite', '', -360, -220, 999, true, 3000, 3000, 'FFFFFF')
        doTweenAlpha('fadingWhite', 'cameraFadeWhite', 1, 2)
        setProperty('dadGroup.zIndex', 200)
    end
    if tag == 'seemlessTrans' then
        setProperty('camGame.visible', false)
        setProperty('camHUD.visible', false)
        setProperty('cameraFadeWhite.visible', false)
    end
    if tag == 'endTheSong' then
        endSong()
    end
end
function onTweenCompleted(tag)
    if tag == 'fadingWhite' then
        setProperty('blackScreen.alpha', 0)
        setProperty('spotLight.alpha', 0)
    end
end
function onUpdatePost(elapsed)
    if keyJustPressed('back') and canEndSong then
        endSong()
    end
end