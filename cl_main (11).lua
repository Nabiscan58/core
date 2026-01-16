Citizen.CreateThread(function()
    local polyZones = {
        {
            poly = {
                vector2(-364.34, -856.67),
                vector2(-349.37, -860.71),
                vector2(-327.87, -864.38),
                vector2(-295.53, -870.61),
                vector2(-277.98, -876.02),
                vector2(-265.86, -880.55),
                vector2(-282.24, -925.26),
                vector2(-296.81, -932.67),
                vector2(-317.08, -987.23),
                vector2(-364.39, -970.16),
            },
        },
    }

    for k,v in pairs(polyZones) do
        v.zonePoly = PolyZone:Create(v.poly, {
            name = k,
            minZ = 0.0,
            maxZ = 150.0,
            -- debugPoly = true,
        })
    end

    while true do
        local interval = 0

        if IsPedInAnyVehicle(PlayerPedId(), false) then
            local inPoly = false
            for k,v in pairs(polyZones) do
                if v.zonePoly:isPointInside(GetEntityCoords(PlayerPedId())) then
                    inPoly = true
                end
            end

            if inPoly then
                local aaa = ESX.Math.Round(50, 1)/3.6
                SetEntityMaxSpeed(GetVehiclePedIsIn(PlayerPedId(), false), aaa)
            else
                local bbb = ESX.Math.Round(320, 1)/3.6
                SetEntityMaxSpeed(GetVehiclePedIsIn(PlayerPedId(), false), bbb)
            end
        end

        Citizen.Wait(interval)
    end
end)