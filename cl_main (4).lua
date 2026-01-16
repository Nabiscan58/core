local blackoutPoints = {
    -- vector3(748.71618652344, -1975.4766845703, 29.190671920776),
    vector3(2811.7, 1500.55, 24.73),
}

local blackoutActive = false
local cooldown = 7200 -- 2 heures en secondes
local lastBlackout = 0
local triggerDistance = 2.0

-- Affiche un marker sur chaque point
Citizen.CreateThread(function()
    while true do
        local interval = 1000
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)
        for _, point in ipairs(blackoutPoints) do
            local dist = #(playerCoords - vector3(point.x, point.y, point.z))

            if dist < 20.0 then
                interval = 0
                DrawMarker(1, point.x, point.y, point.z - 1.0, 0, 0, 0, 0, 0, 0, 1.5, 1.5, 1.0, 0, 0, 0, 100, false, true, 2, false, nil, nil, false)
            end
            
            if dist < triggerDistance then
                ESX.ShowHelpNotification("Appuie sur ~INPUT_CONTEXT~ pour déclencher le blackout")
                if IsControlJustReleased(0, 38) then -- E
                    TriggerServerEvent("rg_core:tryBlackout")
                end
            end
        end

        Citizen.Wait(interval)
    end
end)

RegisterNetEvent("rg_core:doBlackout")
AddEventHandler("rg_core:doBlackout", function()
    blackoutActive = true
    SetArtificialLightsState(true)
    SetArtificialLightsStateAffectsVehicles(false)

    Citizen.SetTimeout(15 * 60 * 1000, function()
        if blackoutActive then
            blackoutActive = false
            SetArtificialLightsState(false)
            ESX.ShowNotification("~g~Le blackout est terminé")
        end
    end)
end)