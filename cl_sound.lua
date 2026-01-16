RegisterNetEvent('sound:play')
AddEventHandler('sound:play', function(soundFile, soundVolume)
    SendNUIMessage({
        transactionType     = 'playSound',
        transactionFile     = soundFile,
        transactionVolume   = soundVolume
    })
end)

RegisterNetEvent('sound:playwav')
AddEventHandler('sound:playwav', function(soundFile, soundVolume)
    SendNUIMessage({
        transactionType     = 'playSoundWav',
        transactionFile     = soundFile,
        transactionVolume   = soundVolume
    })
end)

RegisterNetEvent('sound:playmp3')
AddEventHandler('sound:playmp3', function(soundFile, soundVolume)
    SendNUIMessage({
        transactionType     = 'playSoundmp3',
        transactionFile     = soundFile,
        transactionVolume   = soundVolume
    })
end)