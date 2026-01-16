local ped = {
    pos = vector4(849.41040039062, 2383.4155273438, 54.161815643311, 219.59173583984),
    model = "a_m_y_roadcyc_01",
    label = "Jordy",
    dstInteract = 3.0,
}

Citizen.CreateThread(function()
    exports.ox_target:addSphereZone({
        coords = vec3(ped.pos.x, ped.pos.y, ped.pos.z),
        radius = 2,
        debug = false,
        options = {
            {
                label = "Louer une Moto-cross (10,000$)",
                icon = "fa-solid fa-motorcycle",
				distance = 2,
                onSelect = locateMoto
            },
            {
                label = "Louer une Dirt bike (30,000$)",
                icon = "fa-solid fa-motorcycle",
				distance = 2,
                onSelect = locateDirt
            },
        }
    })

    local blip = AddBlipForCoord(ped.pos.x, ped.pos.y, ped.pos.z)
    SetBlipSprite(blip, 348)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.9)
    SetBlipColour(blip, 5)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Circuit & Location motocross")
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

                ped.entity = CreatePed(1, GetHashKey(ped.model), ped.pos.x, ped.pos.y, ped.pos.z - 1.0, ped.pos.a, false, false)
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
    moto    = { coords = vector3(858.82904052734, 2381.0329589844, 54.27184677124), heading = 186.8563079834, model = 'sanchez' },
    dirt    = { coords = vector3(858.82904052734, 2381.0329589844, 54.27184677124), heading = 186.8563079834, model = 'dirtbike' },
}

local function rentMoto(vehicleType)
    ESX.TriggerServerCallback('motocross:rentVehicle', function(success, msg)
        if not success then
            ESX.ShowNotification("~r~Location impossible : " .. (msg or "Erreur"))
            return
        end

        local spawnInfo = spawnPoints[vehicleType]
        if not spawnInfo then
            ESX.ShowNotification("~r~Erreur de spawn")
            return
        end

        ESX.Game.SpawnVehicle(spawnInfo.model, spawnInfo.coords, spawnInfo.heading, function(veh)
            SetVehicleNumberPlateText(veh, "CROSS "..math.random(100,999))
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
    end, vehicleType)
end

function locateMoto()
    rentMoto('moto')
end

function locateDirt()
    rentMoto('dirt')
end