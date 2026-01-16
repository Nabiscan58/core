local peds = {}
local robbed = {}
local current = 0
local inGame = false

RegisterNetEvent('g4_shoprobbery:updateData', function(data)
    robbed = data
end)

Citizen.CreateThread(function()
    AddTextEntry("begin_robbery", ConfigShopRobberies.Translations.pressToBegin)
    --AddTextEntry("recently_robbed", ConfigShopRobberies.Translations.storeCooldown)

    for i,v in ipairs(ConfigShopRobberies.Cashiers) do
        RequestModel(v.ped)
        while not HasModelLoaded(v.ped)  do
            Wait(100)
        end
        
        local ped = CreatePed(1, v.ped, v.pos.x, v.pos.y, v.pos.z, v.pos.w, false, true)
        SetBlockingOfNonTemporaryEvents(ped, true)
        SetPedDiesWhenInjured(ped, false)
        SetPedCanPlayAmbientAnims(ped, true)
        SetPedCanRagdollFromPlayerImpact(ped, false)
        SetPedCanBeTargetted(ped, false)
        SetEntityInvincible(ped, true)
        FreezeEntityPosition(ped, true)

        table.insert(peds, ped)
    end
end)

Citizen.CreateThread(function()
    while true do
        local wait = 1000
        local player = PlayerId()
        local playerPed = PlayerPedId()
        local closest, distance = getClosest(playerPed)

        if closest and peds[closest] and DoesEntityExist(peds[closest]) and distance then
            if robbed[closest] then
                RequestAnimDict('switch@trevor@floyd_crying')
                while not HasAnimDictLoaded('switch@trevor@floyd_crying') do
                    Wait(0)
                end
                if not IsEntityPlayingAnim(peds[closest], "switch@trevor@floyd_crying", "console_end_loop_floyd", 3) then
                    TaskPlayAnim(peds[closest], "switch@trevor@floyd_crying", "console_end_loop_floyd", 8.0, 8.0, -1, 49, 0, 0, 0, 0 )
                end
            elseif not robbed[closest] and IsEntityPlayingAnim(peds[closest], "switch@trevor@floyd_crying", "console_end_loop_floyd", 3) then
                ClearPedTasks(peds[closest])
            end

            if distance <= 3.0 then 
                wait = 1
                if IsPedArmed(playerPed, 4) and IsPlayerFreeAimingAtEntity(player, peds[closest]) then
                    if not robbed[closest] then
                        inGame = true
                        RequestAnimDict('missminuteman_1ig_2')
                        while not HasAnimDictLoaded('missminuteman_1ig_2') do
                            Wait(0)
                        end
                        if not IsEntityPlayingAnim(peds[closest], "missminuteman_1ig_2", "handsup_base", 3) then
                            TaskPlayAnim(peds[closest], "missminuteman_1ig_2", "handsup_base", 8.0, 8.0, -1, 49, 0, 0, 0, 0 )
                        end
                        DisplayHelpTextThisFrame("begin_robbery", false)

                        if IsControlJustPressed(0, 38) then -- touche E
                            TriggerServerEvent('g4_shoprobbery:begin', closest)
                            current = closest
                        end
                        inGame = false
                    else
                        -- Si le ped a déjà été braqué et que le joueur appuie sur E en le visant
                        if IsControlJustPressed(0, 38) then
                            ESX.ShowNotification("Cette supérette vient d'être braquée !")
                        end
                    end
                elseif IsEntityPlayingAnim(peds[closest], "missminuteman_1ig_2", "handsup_base", 3) then
                    ClearPedTasks(peds[closest])
                end
            end
        end

        Citizen.Wait(wait)
    end
end)


RegisterNetEvent('g4_shoprobbery:startRobbery', function(id)
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local streetname = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))

    if GetDistanceBetweenCoords(GetEntityCoords(ped), 755.57, 4899.1, 0, true) <= 3000 then
        TriggerServerEvent("police:appel", coords, "Un braquage de supérette vient de commencer vers " ..streetname.. " !", "sheriff")
    else
        TriggerServerEvent("police:appel", coords, "Un braquage de supérette vient de commencer vers " ..streetname.. " !", "police")
    end
    TriggerEvent("core:drawBar", 10000, "⌛ Braquage en cours...")
    
    local startTime = GetGameTimer()
    local targetCoords = ConfigShopRobberies.Cashiers[id].pos
    local success = true

    while GetGameTimer() - startTime < 10000 do
        Wait(3000)
        local playerCoords = GetEntityCoords(PlayerPedId())
        local dist = #(playerCoords - vector3(targetCoords.x, targetCoords.y, targetCoords.z))

        if dist > 5.0 then
            TriggerEvent("api:stopUI")
            ESX.ShowNotification("Vous vous êtes trop éloigné, le braquage est annulé.")
            success = false
            break
        end
    end

    if success then
        TriggerServerEvent('g4_shoprobbery:gameEnded', id)
    end
end)

RegisterNetEvent('g4_shoprobbery:notify', function(msg)
    notify(msg)
end)

RegisterNetEvent('g4_shoprobbery:policeBlip', function(id)
    if ConfigShopRobberies.Cashiers[id] then 
        local blip = AddBlipForCoord(ConfigShopRobberies.Cashiers[id].pos.x, ConfigShopRobberies.Cashiers[id].pos.y, ConfigShopRobberies.Cashiers[id].pos.z)
        SetBlipSprite(blip, ConfigShopRobberies.PoliceBlip.id)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, ConfigShopRobberies.PoliceBlip.scale)
        SetBlipColour(blip, ConfigShopRobberies.PoliceBlip.color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(ConfigShopRobberies.PoliceBlip.name)
        EndTextCommandSetBlipName(blip)
        Wait(ConfigShopRobberies.PoliceBlip.activeTime * 1000)
        RemoveBlip(blip)
    end
end)

function getClosest(playerPed)
    local player_coords = GetEntityCoords(playerPed)
    local closest_distance = 15.0
    local closest = nil
    
    for i,v in ipairs(peds) do
        local ped_coords = GetEntityCoords(v)
        local distance = #(ped_coords-player_coords)

        if distance <= closest_distance then
            closest_distance = distance
            closest = i
        end
    end

    return closest, closest_distance
end

AddEventHandler('onResourceStop', function(resourceName)
    if (GetCurrentResourceName() ~= resourceName) then
      return
    end
    for i,v in ipairs(peds) do
        DeletePed(v)
    end
end)


local smoking = false
local cigProp = nil
local helpShown = false

local function loadAnimDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
    end
end

local function attachCig()
    local ped = PlayerPedId()
    if DoesEntityExist(cigProp) then
        DeleteObject(cigProp)
        cigProp = nil
    end
    local model = GetHashKey('prop_cs_ciggy_01')
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
    end
    cigProp = CreateObject(model, 0.0, 0.0, 0.0, true, true, false)
    AttachEntityToEntity(cigProp, ped, GetPedBoneIndex(ped, 28422), 0.02, 0.02, 0.0, 90.0, 0.0, -20.0, true, true, false, true, 1, true)
    SetModelAsNoLongerNeeded(model)
end

local function startSmoke()
    local ped = PlayerPedId()
    if smoking then return end
    smoking = true
    attachCig()
    loadAnimDict('amb@world_human_aa_smoke@male@idle_a')
    TaskPlayAnim(ped, 'amb@world_human_aa_smoke@male@idle_a', 'idle_c', 8.0, -8.0, -1, 49, 0.0, false, false, false)
    helpShown = true
    BeginTextCommandDisplayHelp('STRING')
    AddTextComponentSubstringPlayerName('~INPUT_CONTEXT~ pour arrêter de fumer')
    EndTextCommandDisplayHelp(0, false, true, -1)
    CreateThread(function()
        while smoking do
            if IsControlJustReleased(0, 38) then
                TriggerEvent('cigarettes:stop')
            end
            if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) or IsPedRagdoll(ped) then
                TriggerEvent('cigarettes:stop')
            end
            Wait(0)
        end
    end)
end

local function stopSmoke()
    local ped = PlayerPedId()
    smoking = false
    ClearPedTasks(ped)
    if DoesEntityExist(cigProp) then
        DeleteObject(cigProp)
        cigProp = nil
    end
    if helpShown then
        ClearAllHelpMessages()
        helpShown = false
    end
end

RegisterNetEvent('cigarettes:start', function()
    startSmoke()
end)

RegisterNetEvent('cigarettes:stop', function()
    stopSmoke()
end)

RegisterNetEvent('cigarettes:notify', function(msg)
    TriggerEvent('esx:showNotification', msg)
end)

RegisterNetEvent('cigarettes:left', function(n)
    if n and n > 0 then
        TriggerEvent('esx:showNotification', ('~b~Il reste %s clopes dans le paquet.'):format(n))
    end
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if smoking then stopSmoke() end
end)