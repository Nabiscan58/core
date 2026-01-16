-- local infected = false
-- local infectedStart = nil

-- local function playCough()
--     RequestAnimDict('timetable@gardener@smoking_joint')
--     while not HasAnimDictLoaded('timetable@gardener@smoking_joint') do Wait(0) end
--     TaskPlayAnim(PlayerPedId(), 'timetable@gardener@smoking_joint', 'idle_cough', 4.0, -4.0, 2000, 49, 0, false, false, false)
-- end

-- local function playSneeze()
--     RequestAnimDict('missfam4')
--     while not HasAnimDictLoaded('missfam4') do Wait(0) end
--     TaskPlayAnim(PlayerPedId(), 'missfam4', 'base', 4.0, -4.0, 1500, 49, 0, false, false, false)
-- end

-- local function setDrunk(on)
--     local ped = PlayerPedId()
--     if on then
--         StartScreenEffect('DrugsMichaelAliensFightIn', 0, true)
--         ShakeGameplayCam('DRUNK_SHAKE', 1.0)
--         SetPedMotionBlur(ped, true)
--         SetTimecycleModifier('Drunk')
--         SetPedMovementClipset(ped, 'move_m@drunk@verydrunk', 1.0)
--     else
--         StopScreenEffect('DrugsMichaelAliensFightIn')
--         ShakeGameplayCam('DRUNK_SHAKE', 0.0)
--         SetPedMotionBlur(ped, false)
--         ClearTimecycleModifier()
--         ResetPedMovementClipset(ped, 0.0)
--     end
-- end

-- local function setWobble(on)
--     local ped = PlayerPedId()
--     if on then
--         SetPedMovementClipset(ped, 'move_m@drunk@slightlydrunk', 1.0)
--     else
--         ResetPedMovementClipset(ped, 0.0)
--     end
-- end

-- CreateThread(function()
--     local enabled = false
--     while true do
--         Wait(1000)

--         if infected and infectedStart then
--             local elapsed = (GetGameTimer() - infectedStart) / 1000

--             if elapsed >= Contagion.STAGES[1] then
--                 if math.random() < 0.05 then playCough() end
--             end

--             if elapsed >= Contagion.STAGES[2] then
--                 setWobble(true)
--             end

--             if elapsed >= Contagion.STAGES[3] then
--                 if math.random() < 0.05 then playSneeze() end
--                 SetRunSprintMultiplierForPlayer(PlayerId(), 0.9)
--                 SetPedMoveRateOverride(PlayerPedId(), 0.85)
--             end

--             if elapsed >= Contagion.STAGES[4] then
--                 if not enabled then
--                     setDrunk(true)
--                 end
--                 if math.random() < 0.1 then
--                     local hp = GetEntityHealth(PlayerPedId())
--                     SetEntityHealth(PlayerPedId(), math.max(100, hp - Contagion.HP_LOSS_AMOUNT))
--                     playCough()
--                 end
--             end
--         end
--     end
-- end)

-- RegisterNetEvent('contagion:sync', function(on)
--     infected = on
--     if not on then
--         infectedStart = nil
--         setWobble(false)
--         setDrunk(false)
--         SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
--         SetPedMoveRateOverride(PlayerPedId(), 1.0)
--         ESX.ShowNotification("~g~Vous êtes guéri")
--     else
--         ESX.TriggerServerCallback('contagion:server:getStatus', function(data)
--             if data.infected == 1 then
--                 infectedStart = GetGameTimer() - (data.elapsed * 1000)
--             end
--         end)
--         ESX.ShowNotification("~r~Vous avez été contaminé")
--     end
-- end)

-- CreateThread(function()
--     Wait(2500)

--     exports.ox_target:addGlobalPlayer({
--         {
--             name = 'contagion_test',
--             label = 'Faire un test virus',
--             icon = 'fa-solid fa-vial',
--             onSelect = function(data)
--                 TriggerServerEvent('contagion:useTest', data.entity)
--             end
--         },
--         {
--             name = 'contagion_vaccin',
--             label = 'Administrer un vaccin',
--             icon = 'fa-solid fa-syringe',
--             onSelect = function(data)
--                 TriggerServerEvent('contagion:useSyringe', data.entity)
--             end
--         }
--     })

--     setWobble(false)
--     setDrunk(false)
--     SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
--     SetPedMoveRateOverride(PlayerPedId(), 1.0)
--     ESX.TriggerServerCallback('contagion:server:getStatus', function(data)
--         print(json.encode(data))
--         if data and (data.infected == 1 or data.infected == true) then
--             infected = true
--             infectedStart = GetGameTimer() - data.elapsedMs
--             ESX.ShowNotification("~r~Vous avez été contaminé")
--         else
--             infected = false
--             infectedStart = nil
--         end
--     end)
-- end)