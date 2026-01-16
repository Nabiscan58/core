local population, blips, inRob = {}, {}, false
local takedBox = false
local CambrioMenu = false

Citizen.CreateThread(function()
    while true do
        local interval = 500

        for k,v in pairs(cfg_cambriolage["allHouses"]) do
            if GetDistanceBetweenCoords(v.pos, GetEntityCoords(PlayerPedId()), false) < 5.0 then
                interval = 0
                DrawMarker(6, v.pos.x, v.pos.y, v.pos.z - 1.0, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
            end

            if GetDistanceBetweenCoords(v.pos, GetEntityCoords(PlayerPedId()), false) < 2.0 then
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour cambrioler")

                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent("cambriolage:ask", k)
                end
            else
                v.called = false
            end
        end

        Citizen.Wait(interval)
    end
end)

RegisterNetEvent("cambriolage:start")
AddEventHandler("cambriolage:start", function(houseId)
    inRob = true
    playerIsRobbing = true
    Citizen.CreateThread(function()
        while inRob do
            for k, v in pairs(population) do
                if DoesEntityExist(v) and not IsPedDeadOrDying(v, 1) then
                    PlayAmbientSpeech1(v, "GENERIC_INSULT_HIGH", "SPEECH_PARAMS_FORCE_NORMAL_CLEAR", 0)
                end
            end
            if IsPedDeadOrDying(PlayerPedId(), 1) then
                inRob = false
                TriggerServerEvent("cambriolage:leaveDeath", houseId)
            end
            Wait(4500)
        end
    end)

    Citizen.CreateThread(function()
        while inRob do
            local interval = 500

            if GetDistanceBetweenCoords(cfg_cambriolage["allHouses"][houseId].backCoords, GetEntityCoords(PlayerPedId()), false) < 35.0 then
                interval = 0
                DrawMarker(6, cfg_cambriolage["allHouses"][houseId].backCoords.x, cfg_cambriolage["allHouses"][houseId].backCoords.y, cfg_cambriolage["allHouses"][houseId].backCoords.z - 1.0, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
            end

            if GetDistanceBetweenCoords(cfg_cambriolage["allHouses"][houseId].backCoords, GetEntityCoords(PlayerPedId()), false) < 2.0 then
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour sortir")

                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent("cambriolage:leave", houseId)
                end
            else
                cfg_cambriolage["allHouses"][houseId].calledLeave = false
            end

            Citizen.Wait(inteval)
        end
    end)

    Citizen.CreateThread(function()
        while inRob do

            for k,v in pairs(cfg_cambriolage["allHouses"][houseId].items) do
                if not v.taked then
                    DrawMarker(6, v.pos.x, v.pos.y, v.pos.z - 1.0, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)

                    if GetDistanceBetweenCoords(v.pos, GetEntityCoords(PlayerPedId()), false) <= 2.0 then
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour prendre l'objet")

                        if IsControlJustReleased(0, 38) then
                            if not v.busy and not takedBox then
                                v.busy = true
                                TaskStartScenarioInPlace(PlayerPedId(), "CODE_HUMAN_MEDIC_TEND_TO_DEAD", -1, true)

                                local rand = math.random(5, 8) * 1000
                                local timeout = GetGameTimer() + rand

                                TriggerEvent("core:drawBar", rand, "⌛ Cambriolage en cours...")

                                while timeout > GetGameTimer() do
                                    FreezeEntityPosition(PlayerPedId(), true)
                                    Citizen.Wait(0)
                                end

                                FreezeEntityPosition(PlayerPedId(), false)
                                ClearPedTasksImmediately(PlayerPedId())

                                v.taked = true

                                TakeItemFromProperty(houseId, k)

                                v.busy = false
                            end
                        end
                    else
                        v.called = false
                    end
                end
            end

            Wait(0)
        end
    end)

    for id, v in pairs(cfg_cambriolage["allHouses"][houseId].possibleOponents) do
        local model = GetHashKey(v[1])

        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(1)
        end

        local ped = CreatePed(9, model, v[2], v[3], false, false)
        if v[4] ~= nil then
            TaskStartScenarioInPlace(ped, v[4], -1, false)
        end

        if v[5] ~= nil then
            GiveWeaponToPed(ped, GetHashKey(v[5]), 1000, false, true)
        end

        if v[6] then
            SetPedArmour(ped, v[6])
        end

        SetPedSuffersCriticalHits(ped, false)
        population[id] = ped
    end

    local group = AddRelationshipGroup("FAMILY")
    SetRelationshipBetweenGroups(5, GetHashKey("PLAYERS"), group)
    SetRelationshipBetweenGroups(5, group, GetHashKey("PLAYERS"))
    SetRelationshipBetweenGroups(5, GetHashKey("PLAYER"), group)
    SetRelationshipBetweenGroups(5, group, GetHashKey("PLAYER"))
    SetRelationshipBetweenGroups(0, group, group)

    SetRelationshipBetweenGroups(5, GetHashKey("PLAYERS"), GetHashKey("FAMILY"))
    SetRelationshipBetweenGroups(5, GetHashKey("FAMILY"), GetHashKey("PLAYERS"))
    SetRelationshipBetweenGroups(5, GetHashKey("PLAYER"), GetHashKey("FAMILY"))
    SetRelationshipBetweenGroups(5, GetHashKey("FAMILY"), GetHashKey("PLAYER"))
    SetRelationshipBetweenGroups(0, GetHashKey("FAMILY"), GetHashKey("FAMILY"))

    for k, v in pairs(population) do
        if DoesEntityExist(v) then
            SetPedRelationshipGroupHash(v, GetHashKey("FAMILY"))
            SetPedRelationshipGroupDefaultHash(v, GetHashKey("FAMILY"))
            SetBlockingOfNonTemporaryEvents(v, false)
            SetPedHearingRange(v, 10000.0)
            SetPedSeeingRange(v, 10000.0)
            SetPedCombatAttributes(v, 0, true)
            SetPedCombatAttributes(v, 5, true)
            SetPedCombatAttributes(v, 46, true)
        end
    end
end)

RegisterNetEvent("cambriolage:continue")
AddEventHandler("cambriolage:continue", function(houseId)
    inRob = true
    playerIsRobbing = true
    Citizen.CreateThread(function()
        while inRob do
            if IsPedDeadOrDying(PlayerPedId(), 1) then
                inRob = false
                TriggerServerEvent("cambriolage:leaveDeath", houseId)
            end
            Wait(4500)
        end
    end)

    local ped = PlayerPedId()
    local coords = cfg_cambriolage["allHouses"][houseId].goCoords
    local streetname = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))

    TriggerServerEvent("police:appel", coords, "Un cambriolage vient de commencer vers " ..streetname.. " !", "police")

    Citizen.CreateThread(function()
        while inRob do
            local interval = 500

            if GetDistanceBetweenCoords(cfg_cambriolage["allHouses"][houseId].backCoords, GetEntityCoords(ped), false) < 35.0 then
                interval = 0
                DrawMarker(6, cfg_cambriolage["allHouses"][houseId].backCoords.x, cfg_cambriolage["allHouses"][houseId].backCoords.y, cfg_cambriolage["allHouses"][houseId].backCoords.z - 1.0, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
            end

            if GetDistanceBetweenCoords(cfg_cambriolage["allHouses"][houseId].backCoords, GetEntityCoords(ped), false) < 2.0 then
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour sortir")

                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent("cambriolage:leave", houseId)
                end
            else
                cfg_cambriolage["allHouses"][houseId].calledLeave = false
            end

            Citizen.Wait(inteval)
        end
    end)

    Citizen.CreateThread(function()
        while inRob do

            for k,v in pairs(cfg_cambriolage["allHouses"][houseId].items) do
                if not v.taked then
                    DrawMarker(6, v.pos.x, v.pos.y, v.pos.z - 1.0, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)

                    if GetDistanceBetweenCoords(v.pos, GetEntityCoords(PlayerPedId()), false) <= 2.0 then
                        ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour prendre l'objet")
        
                        if IsControlJustReleased(0, 38) then
                            if not v.busy and not takedBox then
                                v.busy = true

                                TaskStartScenarioInPlace(PlayerPedId(), "CODE_HUMAN_MEDIC_TEND_TO_DEAD", -1, true)

                                local rand = math.random(5, 8) * 1000
                                local timeout = GetGameTimer() + rand

                                TriggerEvent("core:drawBar", rand, "⌛ Cambriolage en cours...")

                                while timeout > GetGameTimer() do
                                    FreezeEntityPosition(PlayerPedId(), true)
                                    Citizen.Wait(0)
                                end

                                FreezeEntityPosition(PlayerPedId(), false)
                                ClearPedTasksImmediately(PlayerPedId())

                                v.taked = true

                                TakeItemFromProperty(houseId, k)

                                v.busy = false
                            end
                        end
                    else
                        v.called = false
                    end
                end
            end

            Wait(0)
        end
    end)
end)

RegisterNetEvent("cambriolage:enterAsCop")
AddEventHandler("cambriolage:enterAsCop", function(houseId)
    inRob = true
    playerIsRobbing = true
    Citizen.CreateThread(function()
        while inRob do
            if IsPedDeadOrDying(PlayerPedId(), 1) then
                inRob = false
                TriggerServerEvent("cambriolage:leaveDeath", houseId)
            end
            Wait(4500)
        end
    end)

    Citizen.CreateThread(function()
        while inRob do
            local interval = 500

            if GetDistanceBetweenCoords(cfg_cambriolage["allHouses"][houseId].backCoords, GetEntityCoords(PlayerPedId()), false) < 35.0 then
                interval = 0
                DrawMarker(6, cfg_cambriolage["allHouses"][houseId].backCoords.x, cfg_cambriolage["allHouses"][houseId].backCoords.y, cfg_cambriolage["allHouses"][houseId].backCoords.z - 1.0, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
            end

            if GetDistanceBetweenCoords(cfg_cambriolage["allHouses"][houseId].backCoords, GetEntityCoords(PlayerPedId()), false) < 2.0 then
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour sortir")

                if IsControlJustReleased(0, 38) then
                    TriggerServerEvent("cambriolage:leave", houseId)
                end
            else
                cfg_cambriolage["allHouses"][houseId].calledLeave = false
            end

            Citizen.Wait(inteval)
        end
    end)
end)

RegisterNetEvent("cambriolage:taked")
AddEventHandler("cambriolage:taked", function(houseId, objectId)
    cfg_cambriolage["allHouses"][houseId].items[objectId] = nil
end)

RegisterNetEvent("cambriolage:leaved")
AddEventHandler("cambriolage:leaved", function()
    inRob = false
    playerIsRobbing = false

    for k, v in pairs(blips) do
        if DoesBlipExist(v) then
            RemoveBlip(v)
        end
    end

    for k, v in pairs(population) do
        if DoesEntityExist(v) then
            DeleteEntity(v)
        end
    end
    
    blips = {}
    population = {}
end)

Draw2DText = function(x, y, text, scale, colours)
	SetTextFont(4)
	SetTextProportional(7)
	SetTextScale(scale, scale)
	SetTextColour(colours[1], colours[2], colours[3], colours[4])
	SetTextDropShadow(0, 0, 0, 0,255)
	SetTextDropShadow()
	SetTextEdge(4, 0, 0, 0, 255)
	SetTextOutline()
	SetTextEntry("STRING")
	AddTextComponentString(text)
	DrawText(x, y)
end

TakeItemFromProperty = function(houseId, index)
    TriggerServerEvent("cambriolage:take", houseId, index)
    PlaySound(-1, "SELECT", "HUD_MINI_GAME_SOUNDSET", 0, 0, 1)
end

Citizen.CreateThread(function()
	RMenu.Add('menu', 'cambrio', RageUI.CreateMenu("PRIME", "Revendeur", 1, 100))
    RMenu:Get('menu', 'cambrio'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'cambrio').EnableMouse = false
    RMenu:Get('menu', 'cambrio').Closed = function()
		CambrioMenu = false
    end
end)

function openCambrioSellMenu()
	if CambrioMenu then
        RageUI.CloseAll()
        CambrioMenu = false
        return
    else
        CambrioMenu = true
        RageUI.Visible(RMenu:Get('menu', 'cambrio'), true)

        Citizen.CreateThread(function()
            while CambrioMenu do
                RageUI.IsVisible(RMenu:Get('menu', 'cambrio'), true, true, true, function()
                    for k,v in pairs(cfg_cambrio) do
                        RageUI.ButtonWithStyle("Vendre " ..v.name, nil, {RightLabel = ESX.Math.GroupDigits(v.price, 2).."$/unité"}, true, function(Hovered, Active, Selected)
                            if Selected then
                                item = v.nameHash
								local count = KeyboardInput("Combien voulez-vous en vendre ?", "", "1", 100)
                                TriggerServerEvent("cambriolage:sellItem", item, count)
                            end
                        end)
                    end
                end, function()
                end)
                Wait(0)
            end
        end, function()
        end, 1)
    end
end

Citizen.CreateThread(function()
	while true do
		local nearThing = false

			local plyCoords = GetEntityCoords(PlayerPedId(), false)
            local dist = Vdist(plyCoords.x, plyCoords.y, plyCoords.z, -420.95620727539, 185.44697570801, 79.870347595215)

            if dist <= 3.0 then
                nearThing = true
                ESX.ShowHelpNotification("Appuyez sur ~y~[E]~w~ pour ouvrir le menu du revendeur")
                DrawMarker(6, -420.95620727539, 185.44697570801, 79.870347595215, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
                if IsControlJustPressed(1,38) then
					if CambrioMenu == false then
                        openCambrioSellMenu()
					end
                end
            end
		
		if nearThing then
            Citizen.Wait(0)
        else
            Citizen.Wait(500)
        end
	end
end)

Citizen.CreateThread(function()
    local sellcambrioblips = AddBlipForCoord(-420.95620727539, 185.44697570801, 79.870347595215)
    SetBlipSprite (sellcambrioblips, 103)
    SetBlipDisplay(sellcambrioblips, 4)
    SetBlipScale  (sellcambrioblips, 0.6)
    SetBlipColour (sellcambrioblips, 40)
    SetBlipAsShortRange(sellcambrioblips, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Acheteur d'objets volés")
    EndTextCommandSetBlipName(sellcambrioblips)
end)

Citizen.CreateThread(function()
    for k,v in pairs(cfg_cambriolage["allHouses"]) do
        local cambrioblips = AddBlipForCoord(v.pos)
        SetBlipSprite (cambrioblips, 514)
        SetBlipDisplay(cambrioblips, 4)
        SetBlipScale(cambrioblips, 0.8)
        SetBlipColour (cambrioblips, 40)
        SetBlipAsShortRange(cambrioblips, true)
    
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString("Cambriolage")
        EndTextCommandSetBlipName(cambrioblips)
    end
end)

function KeyboardInput(entryTitle, textEntry, inputText, maxLength)
    AddTextEntry(entryTitle, textEntry)
    DisplayOnscreenKeyboard(1, entryTitle, '', inputText, '', '', '', maxLength)
  
    while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
      	Citizen.Wait(0)
    end
  
    if UpdateOnscreenKeyboard() ~= 2 then
      	local result = GetOnscreenKeyboardResult()
      	Citizen.Wait(500)
      	return result
    else
      	Citizen.Wait(500)
      	return nil
    end
end