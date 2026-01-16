local isIdlePlaying = false
local lastActionTime, idleTimeout = 0, 30000
local idleAnimDict <const> = "move_m@generic_idles@std"
local idleAnimName <const> = "idle"

Citizen.CreateThread(function()
    RequestAnimDict(idleAnimDict)
    while not HasAnimDictLoaded(idleAnimDict) do
        Wait(100)
    end
end)

Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local playerPed = PlayerPedId()

        if DoesEntityExist(playerPed) and not IsEntityDead(playerPed) then
            local isMoving = IsPedWalking(playerPed) or IsPedRunning(playerPed) or IsPedSprinting(playerPed)
            local isUsingVehicle = IsPedInAnyVehicle(playerPed, false)

            if isMoving or isUsingVehicle then
                lastActionTime = GetGameTimer()

                if isIdlePlaying then
                    ClearPedTasks(playerPed)
                    isIdlePlaying = false
                end
                wait = 500
            else
                if GetGameTimer() - lastActionTime > idleTimeout then
                    if not isIdlePlaying and not IsPedUsingAnyScenario(playerPed) then
                        TaskPlayAnim(playerPed, idleAnimDict, idleAnimName, 8.0, -8, -1, 49, 0, false, false, false)
                        isIdlePlaying = true
                    end
                    wait = 2000
                end
            end
        end

        Citizen.Wait(wait)
    end
end)