Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:setJob')
AddEventHandler('esx:setJob', function(job)
    ESX.PlayerData.job = job
end)

TERRITORIES = {
    ["showMap"] = false,
    ["whiteZones"] = {
        vector3(1348.1, 3563.74, 35.0),
        vector3(1678.51, 4798.83, 41.86),
        vector3(-140.62, 6323.61, 31.6),
    },
}

Citizen.CreateThread(function()
    for k,v in pairs(cfg_territorys["allTerritorys"]) do
        v.zone = PolyZone:Create(v.poly, {
            name = v.name,
            minZ = 0.0,
            maxZ = 1500.0,
            -- debugPoly = true,
        })
    end
end)

TERRITORIES.isInCoords = function(coords)
    local inPoint = false
    for k,v in pairs(cfg_territorys["allTerritorys"]) do
        if v.zone:isPointInside(coords) then
            inPoint = v
        end
    end

    for k,v in pairs(TERRITORIES["whiteZones"]) do
        if #(coords - v) < 150.0 then
            inPoint = {
                name = "white",
            }
        end
    end

    return inPoint
end

TERRITORIES.isIn = function()
    local inPoint = false
    for k,v in pairs(cfg_territorys["allTerritorys"]) do
        if v.zone:isPointInside(GetEntityCoords(PlayerPedId())) then
            inPoint = v
        end
    end

    for k,v in pairs(TERRITORIES["whiteZones"]) do
        if #(GetEntityCoords(PlayerPedId()) - v) < 150.0 then
            inPoint = {
                name = "white",
            }
        end
    end

    return inPoint
end

TERRITORIES.toggleMap = function(toggle)
    if toggle then
        for k,v in pairs(cfg_territorys["allTerritorys"]) do
            if DoesBlipExist(v.blip) then
                RemoveBlip(v.blip)
            end

            v.color = tonumber(v.color)

            v.blip = AddBlipForArea(v.location, v.width, v.height)
            SetBlipColour(v.blip, (v.color or 1))
            SetBlipAlpha (v.blip, (alpha or 125))
            SetBlipHighDetail(v.blip, (highDetail or true))
            SetBlipRotation(v.blip, (v.heading or 0.0))
            SetBlipDisplay(v.blip, (display or 4))
            SetBlipAsShortRange(v.blip, true)
        end
    
        TriggerServerEvent("territories:getMap")
    else
        for k,v in pairs(cfg_territorys["allTerritorys"]) do
            if DoesBlipExist(v.blip) then
                RemoveBlip(v.blip)
            end
        end
    end
end

RegisterNetEvent("territories:updateMap")
AddEventHandler("territories:updateMap", function(data)
    -- if not TERRITORIES["showMap"] then print("not showing map") return end

    for k,v in pairs(cfg_territorys["allTerritorys"]) do
        if DoesBlipExist(v.blip) then
            RemoveBlip(v.blip)
        end


        if data[v.name] and data[v.name].owner ~= nil and data[v.name].owner ~= false then
            data[v.name].color = tonumber(data[v.name].color)

            AddTextEntry('BBBB'..k, 'Territoire de '..data[v.name].owner)

            if DoesBlipExist(v.blipFirst) then
                RemoveBlip(v.blipFirst)
            end

            v.blipFirst = AddBlipForCoord(v.location)
            SetBlipSprite(v.blipFirst, 630)
            SetBlipDisplay(v.blipFirst, 3)
            SetBlipColour(v.blipFirst, data[v.name] ~= nil and data[v.name].color or 39)
            SetBlipScale(v.blipFirst, 0.75)
            SetBlipAsShortRange(v.blipFirst, true)
        
            BeginTextCommandSetBlipName('BBBB'..k)
            EndTextCommandSetBlipName(v.blipFirst)
        end

        v.blip = AddBlipForArea(v.location, v.width, v.height)
        SetBlipColour(v.blip, data[v.name] ~= nil and data[v.name].color or 39)
        SetBlipAlpha(v.blip, 175)
        SetBlipHighDetail(v.blip, true)
        SetBlipRotation(v.blip, (v.heading or 0.0))
        SetBlipDisplay(v.blip, 3)
        SetBlipAsShortRange(v.blip, true)
    end
end)

TERRITORIES.isIllegalPlayer = function()
    if GetResourceState("orgsystem") == "missing" or GetResourceState("orgsystem") == "stopped" or GetResourceState("orgsystem") == "stopping" or GetResourceState("orgsystem") == "uninitialized" or GetResourceState("orgsystem") == "unknown" or GetResourceState("orgsystem") == "starting" then return false end

    local gangName = exports['orgsystem']:getGangName()
    if not gangName then return false end

    if exports['orgsystem']:getGangName() ~= nil then return true end
    return false
end

TERRITORIES.PopupTime = function(text, time)
    time = time or 2500
	ClearPrints()
	AddTextEntry("NOTIFICATION_POPUP_TIME", text)
	AddTextComponentString("NOTIFICATION_POPUP_TIME")
	BeginTextCommandPrint("NOTIFICATION_POPUP_TIME")
	EndTextCommandPrint(time, 1)
end

exports("SetTerritorieMap", function(toggle)
    TERRITORIES.toggleMap(toggle)
end)

Citizen.CreateThread(function()
    local currentZone = nil

    while true do
        local interval = 30000

        if TERRITORIES.isIllegalPlayer() then
            for k,v in pairs(cfg_territorys["allTerritorys"]) do
                if v.zone:isPointInside(GetEntityCoords(PlayerPedId())) and currentZone ~= v.name then
                    currentZone = v.name

                    ESX.TriggerServerCallback("territories:getData", function(rep)
                        if v.name and rep[v.name] and rep[v.name].owner then
                            TERRITORIES.PopupTime("~r~Vous êtes dans le territoire de '~s~"..rep[v.name].owner.."~r~'", 5 * 1000)
                        end
                    end)
                end
            end
        end

        Citizen.Wait(interval)
    end
end)