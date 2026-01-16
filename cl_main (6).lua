-- local currentBag = -1

-- CreateThread(function()
--     while true do
--         local ped = PlayerPedId()
--         if ped ~= 0 then
--             local bag = GetPedDrawableVariation(ped, 5)
--             if bag ~= currentBag then
--                 currentBag = bag
--                 TriggerServerEvent('prime_bag:onBagChanged', bag)
--             end
--         end
--         Wait(3000)
--     end
-- end)

-- old bags ↑↑↑

local heavySet = {}
local lastWeapon = 0

CreateThread(function()
    for i = 1, #cfg_bagWeights.HeavyWeapons do
        heavySet[GetHashKey(cfg_bagWeights.HeavyWeapons[i])] = true
    end
end)

local function hasRequiredBag(ped)
    local drawable = GetPedDrawableVariation(ped, cfg_bagWeights.RequiredBagComponent)
    return cfg_bagWeights.Bags[drawable] ~= nil and drawable ~= 0
end

local function disarm(ped)
    SetCurrentPedWeapon(ped, GetHashKey("WEAPON_UNARMED"), true)
end

local function isAllowedVehicleModel(model)
    -- if not cfg_bagWeights.AllowedVehicles then
    --     return false
    -- end
    -- local h = model
    -- if type(model) == "string" then
    --     h = GetHashKey(model)
    -- end
    -- for i = 1, #cfg_bagWeights.AllowedVehicles do
    --     if GetHashKey(cfg_bagWeights.AllowedVehicles[i]) == h then
    --         return true
    --     end
    -- end
    return true
end

local function nearAllowedVehicle(ped)
    local radius = tonumber(cfg_bagWeights.AllowedVehicleRadius) or 5.0
    local pc = GetEntityCoords(ped)

    local veh = GetClosestVehicle(pc.x, pc.y, pc.z, radius, 0, 71)
    if veh == 0 or not DoesEntityExist(veh) then
        return false
    end

    local model = GetEntityModel(veh)
    return isAllowedVehicleModel(model)
end

CreateThread(function()
    while true do
        Wait(150)

        local ped = PlayerPedId()
        if not DoesEntityExist(ped) then
            goto continue
        end

        local weapon = GetSelectedPedWeapon(ped)
        if weapon ~= lastWeapon then
            lastWeapon = weapon

            if heavySet[weapon] then
                if not hasRequiredBag(ped) then
                    ESX.PlayerData = ESX.GetPlayerData()
                    if not nearAllowedVehicle(ped) then
                        if ESX.PlayerData.job.name ~= "police" and ESX.PlayerData.job.name ~= "sheriff" and ESX.PlayerData.job.name ~= "marshall" then
                            disarm(ped)
                            ESX.ShowNotification("~r~Tu dois porter un sac ou être près d’un véhicule autorisé pour sortir une arme lourde")
                        end
                    end
                end
            end
        end

        ::continue::
    end
end)