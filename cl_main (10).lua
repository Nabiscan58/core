local function loadAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        RequestAnimDict(dict)
        Wait(10)
    end
end

local function loadModel(model)
    if not HasModelLoaded(model) then
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(10)
        end
    end
end

local function getVehicleDirtLevelSafe(vehicle)
    if not DoesEntityExist(vehicle) then
        return 0.0
    end
    local lvl = GetVehicleDirtLevel(vehicle)
    if not lvl then lvl = 0.0 end
    return lvl
end

CreateThread(function()
    exports.ox_target:addGlobalVehicle({
        {
            name = 'kxClean_wash_vehicle_sponge',
            icon = 'fa-solid fa-soap',
            label = 'Nettoyer le véhicule',
            distance = 3.0,
            canInteract = function(entity, distance, coords, name, bone)
                if distance > 3.0 then return false end
                if not DoesEntityExist(entity) then return false end
                local dirt = getVehicleDirtLevelSafe(entity)
                return dirt and dirt >= 2.0
            end,
            onSelect = function(data)
                local entity = data.entity
                if not DoesEntityExist(entity) then return end
                local netId = NetworkGetNetworkIdFromEntity(entity)
                TriggerServerEvent('kxClean:tryWashVehicle', netId)
            end
        }
    })
end)

RegisterNetEvent('kxClean:washVehicle', function(netId)
    local veh = NetToVeh(netId)
    if veh == 0 or not DoesEntityExist(veh) then return end

    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then return end

    TaskTurnPedToFaceEntity(ped, veh, 1000)
    Wait(500)

    local dict = 'amb@world_human_maid_clean@'
    local anim = 'base'
    loadAnimDict(dict)

    local model = `prop_sponge_01`
    loadModel(model)

    local pedCoords = GetEntityCoords(ped)
    local prop = CreateObject(model, pedCoords.x, pedCoords.y, pedCoords.z + 0.2, true, true, false)
    AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, 28422), 0.09, 0.02, -0.02, 80.0, 0.0, 90.0, true, true, false, true, 1, true)

    TaskPlayAnim(ped, dict, anim, 8.0, -8.0, 8000, 49, 0.0, false, false, false)
    ESX.ShowNotification("Tu nettoies le ~y~véhicule~s~...")

    local t = GetGameTimer() + 6000
    while GetGameTimer() < t do
        if not IsEntityPlayingAnim(ped, dict, anim, 3) then
            TaskPlayAnim(ped, dict, anim, 8.0, -8.0, 8000, 49, 0.0, false, false, false)
        end
        Wait(250)
    end

    ClearPedTasks(ped)
    if DoesEntityExist(prop) then
        DeleteObject(prop)
    end

    if DoesEntityExist(veh) then
        SetVehicleDirtLevel(veh, 0.0)
        WashDecalsFromVehicle(veh, 1.0)
    end

    ESX.ShowNotification("Le véhicule est maintenant ~g~propre~s~")
end)