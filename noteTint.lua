function onCreatePost()
    -- Slightly darken static strumline arrows
    for i = 0, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'color', getColorFromHex('B0B0B0'))
    end

    -- Tint all incoming flying notes slightly red-orange
    for i = 0, getProperty('unspawnNotes.length') - 1 do
        setPropertyFromGroup('unspawnNotes', i, 'color', getColorFromHex('FF8A65'))
    end
end

function onSpawnNote(id, noteData, noteType, isSustainNote)
    -- Ensure dynamically spawned notes also get the red-orange tint
    setPropertyFromGroup('notes', id, 'color', getColorFromHex('FF8A65'))
end
