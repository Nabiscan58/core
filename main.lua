QUEST = {}
QUEST.Cache = {}

RegisterNetEvent("quest:client:allQuest", function (quest)
    QUEST.Cache = quest
    for key, value in pairs(QUEST.Cache) do
        CFG_QUEST[tonumber(key)].validate = true
        print("[QUEST] : Quetes "..key.." validé")
    end
end)

RegisterNetEvent("quests:complete", function (id)
    QUEST.Cache[id] = true
    ShowQuestCompletedScaleform("QUÊTE TERMINÉE", "Quête "..CFG_QUEST[id].name.." terminée", 5)
end)

CreateThread(function ()
    TriggerServerEvent("quest:server:loadQuest")
end)

exports("AllQuest", function ()
    return QUEST.Cache
end)

function ShowQuestCompletedScaleform(title, msg, sec)
    sec = sec or 5.0
    local scaleform = ESX.Scaleform.Utils.RequestScaleformMovie('MP_BIG_MESSAGE_FREEMODE')

    BeginScaleformMovieMethod(scaleform, 'SHOW_SHARD_WASTED_MP_MESSAGE')
    PushScaleformMovieMethodParameterString(title)
    PushScaleformMovieMethodParameterString(msg)
    EndScaleformMovieMethod()

    PlaySoundFrontend(-1, "Mission_Pass_Notify", "DLC_HEISTS_GENERAL_FRONTEND_SOUNDS", true)

    local startTime = GetGameTimer()
    local duration = sec * 1000

    while GetGameTimer() - startTime < duration do
        Wait(0)
        DrawScaleformMovieFullscreen(scaleform, 255, 255, 255, 255)
    end

    SetScaleformMovieAsNoLongerNeeded(scaleform)
end