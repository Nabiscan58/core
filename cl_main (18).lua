local marriageZone = {
    coords = vector3(-766.16088867188, -24.491117477417, 41.079021453857),
    radius = 2.0
}

CreateThread(function()
    local blip = AddBlipForCoord(marriageZone.coords.x, marriageZone.coords.y, marriageZone.coords.z)
    SetBlipSprite(blip, 621) -- Coeur
    SetBlipColour(blip, 6) -- Rose
    SetBlipScale(blip, 0.8)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Chapelle de mariage")
    EndTextCommandSetBlipName(blip)

    while true do
        local waitTime = 1000
        local ped = PlayerPedId()
        local coords = GetEntityCoords(ped)
        local dist = #(coords - marriageZone.coords)

        if dist <= 15.0 then
            waitTime = 0
            DrawMarker(1, marriageZone.coords.x, marriageZone.coords.y, marriageZone.coords.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.2, 1.2, 0.5, 255, 255, 255, 150, false, false, 2, false, nil, nil, false)
        end

        if dist <= marriageZone.radius then
            waitTime = 0
            ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour demander en mariage la personne la plus proche.")
            if IsControlJustReleased(0, 38) then
                local closestPlayer, closestDistance = ESX.Game.GetClosestPlayer()
                if closestPlayer ~= -1 and closestDistance <= 3.0 then
                    local targetServerId = GetPlayerServerId(closestPlayer)
                    TriggerServerEvent('marriage:start', targetServerId)
                else
                    ESX.ShowNotification("Aucun joueur à proximité.")
                end
            end
        end

        Wait(waitTime)
    end
end)

local activePrompt = false

RegisterNetEvent('marriage:prompt', function(proposalId, partnerName)
    if activePrompt then
        return
    end

    activePrompt = true

    ESX.ShowNotification("Voulez-vous bien vous marier avec " .. partnerName .. " ?\nAppuyez sur ~g~Y~s~ pour accepter, ~r~N~s~ pour refuser.")

    local decided = false
    local accepted = false

    while not decided do
        Wait(0)
        if IsControlJustReleased(0, 246) then
            accepted = true
            decided = true
        elseif IsControlJustReleased(0, 249) then
            accepted = false
            decided = true
        end
    end

    TriggerServerEvent('marriage:response', proposalId, accepted)

    if accepted then
        ESX.ShowNotification("Vous avez accepté la demande de mariage.")
    else
        ESX.ShowNotification("Vous avez refusé la demande de mariage.")
    end

    activePrompt = false
end)