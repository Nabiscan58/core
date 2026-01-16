local ped = {
    pos = vector4(-2758.9790039062, 8073.1665039062, 43.482013702393, 10.770109176636),
    model = "a_m_y_roadcyc_01",
    label = "Billy",
    dstInteract = 3.0,
}

Citizen.CreateThread(function()
    exports.ox_target:addSphereZone({
        coords = vec3(ped.pos.x, ped.pos.y, ped.pos.z),
        radius = 2,
        debug = false,
        options = {
            {
                label = "Louer une Formula 50cc (5,000$)",
                icon = "fa-solid fa-car",
				distance = 2,
                onSelect = locateFormula
            },
            {
                label = "Louer une Formula 100cc (7,500$)",
                icon = "fa-solid fa-car",
				distance = 2,
                onSelect = locateFormula2
            },
            {
                label = "Louer une Openwheel 150cc (9,500$)",
                icon = "fa-solid fa-car",
				distance = 2,
                onSelect = locateOpenwheel
            },
            {
                label = "Louer une Openwheel 2 200cc (12,000$)",
                icon = "fa-solid fa-car",
				distance = 2,
                onSelect = locateOpenwheel2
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
    AddTextComponentString("Circuit & Location formule 1")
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
    formula50    = { coords = vector3(-2752.6535644531, 8079.02734375, 43.457641601562), heading = 263.6999206543, model = 'formula' },
    formula100   = { coords = vector3(-2752.6535644531, 8079.02734375, 43.457641601562), heading = 263.6999206543, model = 'formula2' },
    openwheel150 = { coords = vector3(-2752.6535644531, 8079.02734375, 43.457641601562), heading = 263.6999206543, model = 'openwheel1' },
    openwheel200 = { coords = vector3(-2752.6535644531, 8079.02734375, 43.457641601562), heading = 263.6999206543, model = 'openwheel2' }
}

local function rentKart(vehicleType)
    ESX.TriggerServerCallback('karting:rentVehicle', function(success, msg)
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
    end, vehicleType)
end

function locateFormula()
    rentKart('formula50')
end

function locateFormula2()
    rentKart('formula100')
end

function locateOpenwheel()
    rentKart('openwheel150')
end

function locateOpenwheel2()
    rentKart('openwheel200')
end