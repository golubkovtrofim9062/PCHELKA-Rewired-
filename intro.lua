local playedIntro = false
function onStartCountdown()
    if not playedIntro and isStoryMode and not seenCutscene then
        runTimer('startIntro', 0)
        return Function_Stop
    end
    runTimer('closeScript', 0)
    return Function_Continue
end
function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'startIntro' then
        playedIntro = true
        charPlayAnim('dad', 'intro', true)
        playSound('introSong-boyfriend', 0.1, 'introSong')
        runHaxeCode('FlxG.camera.zoom = 0.95;')
        setCameraZoom(0.95)
        runTimer('waitToPlayIntroSound', 0.6)
        runTimer('zoomOut', 2)
        runTimer('startSong', 3)
    end
    if tag == 'waitToPlayIntroSound' then
        playSound('hi_cutie', 1, 'intro')
    end
    if tag == 'zoomOut' then
        tweenCameraZoom(1, 4, 'smoothStepInOut')
    end
    if tag == 'startSong' then
        startCountdown()
        runHaxeCode([[
            import flixel.tweens.FlxEase;
            import flixel.tweens.FlxTween;

            var targetAlpha = 1;
            if(!ClientPrefs.data.opponentStrums) targetAlpha = 0;
            else if(ClientPrefs.data.middleScroll) targetAlpha = 0.35;
            
            for (i in 0...4) {
                var babyArrow = game.opponentStrums.members[i];
                babyArrow.alpha = 0;
                babyArrow.y -= 10;
                FlxTween.tween(babyArrow, {y: babyArrow.y + 10, alpha: targetAlpha}, 1, {ease: FlxEase.circOut, startDelay: 0.5 + (0.2 * i)});

                babyArrow = game.playerStrums.members[i];
                babyArrow.alpha = 0;
                babyArrow.y -= 10;
                FlxTween.tween(babyArrow, {y: babyArrow.y + 10, alpha: 1}, 1, {ease: FlxEase.circOut, startDelay: 0.5 + (0.2 * i)});
            }
        ]])
    end
    if tag == 'closeScript' then
        close()
    end
end