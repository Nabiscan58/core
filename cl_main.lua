local ESX = exports["es_extended"]:getSharedObject()
local trackerBlip = nil
local installing = false

local function startInstall(veh)
    if installing then return false end
    installing = true
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, true)
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_VEHICLE_MECHANIC", 0, true)
    local start = GetGameTimer()
    local duration = 5000
    CreateThread(function()
        while installing do
            DisableControlAction(0, 21, true)
            DisableControlAction(0, 22, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 30, true)
            DisableControlAction(0, 31, true)
            DisableControlAction(0, 32, true)
            DisableControlAction(0, 33, true)
            DisableControlAction(0, 34, true)
            DisableControlAction(0, 35, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 257, true)
            DisableControlAction(0, 263, true)
            DisableControlAction(0, 264, true)
            Wait(0)
        end
    end)
    while GetGameTimer() - start < duration do
        if not DoesEntityExist(veh) then installing = false break end
        if #(GetEntityCoords(ped) - GetEntityCoords(veh)) > 8.0 then installing = false break end
        if IsEntityDead(ped) then installing = false break end
        Wait(50)
    end
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, false)
    local ok = installing
    installing = false
    return ok
end

CreateThread(function()
    TriggerServerEvent("core:tracker:register")
end)

RegisterNetEvent("esx:playerLoaded", function()
    TriggerServerEvent("core:tracker:register")
end)

RegisterNetEvent("core:tracker:useItem", function()
    if installing then return end
    local ped = PlayerPedId()
    local p = GetEntityCoords(ped)
    local veh = GetClosestVehicle(p.x, p.y, p.z, 7.0, 0, 70)
    if veh ~= 0 and veh ~= nil then
        local d = #(GetEntityCoords(veh) - p)
        if d <= 7.0 then
            if not startInstall(veh) then
                ESX.ShowNotification("Installation annulée.")
                return
            end
            if not NetworkGetEntityIsNetworked(veh) then
                NetworkRegisterEntityAsNetworked(veh)
            end
            local netId = VehToNet(veh)
            TriggerServerEvent("core:tracker:install", netId)
        else
            ESX.ShowNotification("Aucun véhicule assez proche.")
        end
    else
        ESX.ShowNotification("Aucun véhicule trouvé.")
    end
end)

RegisterNetEvent("core:tracker:update", function(x, y, z)
    if trackerBlip == nil or trackerBlip == 0 then
        trackerBlip = AddBlipForCoord(x + 0.0, y + 0.0, z + 0.0)
        SetBlipSprite(trackerBlip, 1)
        SetBlipScale(trackerBlip, 0.8)
        SetBlipColour(trackerBlip, 1)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Traqueur véhicule")
        EndTextCommandSetBlipName(trackerBlip)
    else
        SetBlipCoords(trackerBlip, x + 0.0, y + 0.0, z + 0.0)
    end
end)

RegisterNetEvent("core:tracker:clear", function()
    if trackerBlip and trackerBlip ~= 0 then
        RemoveBlip(trackerBlip)
        trackerBlip = nil
    end
end)

RegisterNetEvent("core:tracker:notify", function(msg)
    ESX.ShowNotification(msg)
end)