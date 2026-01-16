local ped = {
    pos = vector4(5590.693359375, 13734.424804688, 8.4994163513184, 221.84515380859),
    model = "a_f_m_prolhost_01",
    label = "Luna",
    dstInteract = 3.0,
}

Citizen.CreateThread(function()
    exports.ox_target:addSphereZone({
        coords = vec3(ped.pos.x, ped.pos.y, ped.pos.z),
        radius = 2,
        debug = false,
        options = {
            {
                label = "Louer un SCARAB (0$)",
                icon = "fa-solid fa-car",
				distance = 2,
                onSelect = locateScarab
            },
            {
                label = "Louer une Snowbike (0$)",
                icon = "fa-solid fa-car",
				distance = 2,
                onSelect = locateSnowbike
            },
        }
    })

    local blip = AddBlipForCoord(ped.pos.x, ped.pos.y, ped.pos.z)
    SetBlipSprite(blip, 315)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.9)
    SetBlipColour(blip, 5)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Location de véhicules d'hiver")
    EndTextCommandSetBlipName(blip)

    while true do
        local interval = 1000
        local dst = #(vector3(ped.pos.x, ped.pos.y, ped.pos.z) - GetEntityCoords(PlayerPedId()))

        if dst < 30.0 then
            interval = 0
            ESX.Game.Utils.DrawText3D(vector3(ped.pos.x, ped.pos.y, ped.pos.z + 0.95), "~y~"..ped.label, 0.8, 1)

            if not DoesEntityExist(ped.entity) then
                if not HasModelLoaded(GetHashKey(ped.model)) then
                    RequestModel(GetHashKey(ped.model))
                    while not HasModelLoaded(GetHashKey(ped.model)) do
                        Citizen.Wait(1000)
                    end
                end

                ped.entity = CreatePed(1, GetHashKey(ped.model), ped.pos.x, ped.pos.y, ped.pos.z - 1.0, ped.pos.a or 0.0, false, false)
                SetEntityHeading(ped.entity, ped.pos.a)
                SetEntityInvincible(ped.entity, true)
                SetBlockingOfNonTemporaryEvents(ped.entity, true)
                Citizen.Wait(250)
                FreezeEntityPosition(ped.entity, true)
            end
        else
            if DoesEntityExist(ped.entity) then
                DeleteEntity(ped.entity)
                ped.entity = nil
            end
        end

        Citizen.Wait(interval)
    end
end)

local spawnPoints = {
    scarab    = { coords = vector3(5594.6831054688, 13727.984375, 8.4994049072266), heading = 130.37, model = 'scarab' },
    snowbike = { coords = vector3(5594.6831054688, 13727.984375, 8.4994049072266), heading = 130.37, model = 'snowbike' }
}

local function rentHiver(vehicleType)
    local spawnInfo = spawnPoints[vehicleType]
    if not spawnInfo then
        ESX.ShowNotification("~r~Erreur de spawn")
        return
    end

    ESX.Game.SpawnVehicle(spawnInfo.model, spawnInfo.coords, spawnInfo.heading, function(veh)
        SetVehicleNumberPlateText(veh, "KART "..math.random(100,999))
        TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
        ESX.ShowNotification(("~g~%s louée avec succès"):format(spawnInfo.model))
        local startPos = spawnInfo.coords
        CreateThread(function()
            while DoesEntityExist(veh) do
                Wait(5000)
                local currentPos = GetEntityCoords(veh)
                local dist = #(currentPos - startPos)
                if dist > 1000.0 then
                    ESX.ShowNotification("~r~Vous êtes trop loin, le véhicule est repris")
                    DeleteEntity(veh)
                    break
                end
            end
        end)
    end)
end

function locateScarab()
    rentHiver('scarab')
end

function locateSnowbike()
    rentHiver('snowbike')
end