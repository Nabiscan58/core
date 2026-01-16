ESX = nil
local OnJailActive = false
local DidJob = false
local inAction = false
local wintime = false

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getShtozaredObjtozect', function(obj) ESX = obj end)
        Citizen.Wait(0)
	end
	
    RMenu.Add('menu', 'debutjail', RageUI.CreateMenu("PRIME", "Prison", 1, 100))
    RMenu:Get('menu', 'debutjail'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'debutjail').EnableMouse = false
    RMenu:Get('menu', 'debutjail').Closed = function()
		OnJailActive = false
    end
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
end)

RegisterNetEvent('esx:affiliateJob')
AddEventHandler('esx:affiliateJob', function(job)
	ESX.PlayerData.job = job
	ESX.PlayerData.job.grade_name = grade
end)

JAIL = {
    ["points"] = {
        ["in"] = {
            {pos = vector3(1717.029, 2496.091, 44.65484)},
        },
		["out"] = {
            {pos = vector3(1850.0936279297, 2606.2492675781, 45.573390960693)},
        },
        ["task"] = {
            {pos = vector3(1681.77, 2546.75, 45.56)},
            {pos = vector3(1681.92, 2535.49, 45.56)},
            {pos = vector3(1672.82, 2533.71, 45.56)},
            {pos = vector3(1665.61, 2524.79, 45.56)},
            {pos = vector3(1656.94, 2514.06, 45.56)},
            {pos = vector3(1644.81, 2501.26, 45.56)},
            {pos = vector3(1633.66, 2509.9, 45.56)},
            {pos = vector3(1620.72, 2524.55, 45.56)},
            {pos = vector3(1633.36, 2536.13, 45.56)},
            {pos = vector3(1645.3, 2554.56, 45.56)},
            {pos = vector3(1617.27, 2560.45, 45.56)},
            {pos = vector3(1615.94, 2545.23, 45.56)},
        },
        ["jail"] = {
            {pos = vector3(1738.9500732422, 3854.458984375, 34.096715545654)},
            {pos = vector3(-1073.6220703125, -809.3828125, 10.051557159424)},
            {pos = vector3(1846.0137939453, 2586.0893554688, 44.672664642334)},
            {pos = vector3(-818.34765625, -703.87725830078, 22.059976196289)},
        },
    },
    Items = {
        "WORLD_HUMAN_GARDENER_PLANT",
        "WORLD_HUMAN_GARDENER_LEAF_BLOWER",
        "WORLD_HUMAN_BUM_WASH",
        "WORLD_HUMAN_CONST_DRILL",
        "WORLD_HUMAN_JANITOR"
    },
}

function OpenJailMenu()
    if OnJailActive then
        OnJailActive = false
        return
    else
        OnJailActive = true
        _quantite = 600
        RageUI.Visible(RMenu:Get('menu', 'debutjail'), true)

        Citizen.CreateThread(function()
            while OnJailActive do
                RageUI.IsVisible(RMenu:Get('menu', 'debutjail'), true, true, true, function()  
                    
                    RageUI.ButtonWithStyle("Combien de temps ? (Secondes)", nil, {RightLabel = "~y~"..GroupDigitsJail(_quantite).. " seconde(s)"}, true, function(Hovered, Active, Selected)
						if (Selected) then
							SelectNumberJail()
						end
					end)

                    RageUI.Separator()
                
                    for _, player in ipairs(GetActivePlayers()) do
                        local dst = GetDistanceBetweenCoords(GetEntityCoords(GetPlayerPed(player)), GetEntityCoords(PlayerPedId()), true)
                        local coords = GetEntityCoords(GetPlayerPed(player))

                        if dst < 3.0 then
                            RageUI.ButtonWithStyle("Joueur #".._, nil, {RightLabel = curr_pl_billing}, true, function(h, a, s)
                                if a then
                                    DrawMarker(20, coords.x, coords.y, coords.z + 1.1, nil, nil, nil, nil, nil, nil, 0.4, 0.4, 0.4, 255, 220, 0, 140, true, true)
                                    curr_pl_billing = ""
                                else
                                    curr_pl_billing = "🩹"
                                end
                                if s then
                                    if _quantite >= 600 and _quantite <= 7200 then
                                        TriggerServerEvent("jail:sendPlayerToJail", GetPlayerServerId(player), _quantite)
                                        RageUI.CloseAll()
                                        OnJailActive = false
                                    else
                                        ESX.ShowNotification("~r~Vous devez mettre en 600 secondes de prison et 7200 secondes.")
                                    end
                                end
                            end)
                        end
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

        for k,v in pairs(JAIL["points"]["jail"]) do
            local plyCoords = GetEntityCoords(PlayerPedId(), false)
            local dist = Vdist(plyCoords.x, plyCoords.y, plyCoords.z, v.pos.x, v.pos.y, v.pos.z)

            if dist <= 3.5 then
                nearThing = true
                DrawMarker(6, v.pos.x, v.pos.y, v.pos.z, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
                ESX.ShowHelpNotification("Appuyez sur ~INPUT_CONTEXT~ pour ouvrir le menu de la prison")
                if IsControlJustPressed(0, 38) then
                    if ESX.PlayerData.job ~= nil and ESX.PlayerData.job.name == 'police' or ESX.PlayerData.job.name == 'marshall' or ESX.PlayerData.job.name == 'sheriff' or ESX.PlayerData.job.name == 'milice' then
                        if OnJailActive == false then
				            OpenJailMenu()
                        end
                    else
                        ESX.ShowNotification("~r~Vous n'avez pas le job requis !")
                    end
                end
            end
        end
        
        if nearThing then
			Citizen.Wait(0)
		else
			Citizen.Wait(1000)
		end
    end
end)

function RandomItem()
    return JAIL.Items[math.random(#JAIL.Items)]
end

Citizen.CreateThread(function()
	while true do
		local nearThing = false

		for k,v in pairs(JAIL["points"]["task"]) do
			local plyCoords = GetEntityCoords(PlayerPedId(), false)
			local dist = Vdist(plyCoords.x, plyCoords.y, plyCoords.z, v.pos.x, v.pos.y, v.pos.z)

			if dist < 50.0 then
				nearThing = true
                DrawMarker(1, v.pos.x, v.pos.y, v.pos.z - 1.0, nil, nil, nil, 90, nil, nil, 0.9, 0.9, 0.5, 255, 220, 0, 140, true, false)
                Draw3DTextH(v.pos.x, v.pos.y, v.pos.z - 1.5, "Tâche", 4, 0.1, 0.1)
				if dist < 3.0 then
					ESX.ShowHelpNotification("Appuyez sur ~y~[E]~w~ pour faire une tâche")
					if IsControlJustPressed(1, 38) then
                        TaskStartScenarioInPlace(PlayerPedId(), RandomItem(), 0, true)
                        Wait(5000)
                        wintime = true
                        Wait(1500)
                        wintime = false
                        ClearPedTasksImmediately(PlayerPedId())
                        ESX.ShowNotification("~y~Vous avez gagné 5 secondes !")
					end
				end
			end
		end
		if nearThing == true then
			Citizen.Wait(0)
		else
			Citizen.Wait(1000)
		end
	end
end)

RegisterNetEvent('jail:sendJailTimer')
AddEventHandler('jail:sendJailTimer', function(timetoout)
    InJail = true
    JailTimer(timetoout)
    for k,v in pairs(JAIL["points"]["in"]) do
        SetEntityCoords(PlayerPedId(), v.pos.x, v.pos.y, v.pos.z)
    end
    local model = GetEntityModel(PlayerPedId())
    TriggerEvent('skinchanger:getSkin', function(skin)
        if model == GetHashKey("mp_m_freemode_01") then
            clothesSkin = {
                ['bags_1'] = 0, ['bags_2'] = 0,
                ['tshirt_1'] = 15, ['tshirt_2'] = 0,
                ['torso_1'] = 56, ['torso_2'] = 0,
                ['arms'] = 0, ['arms_2'] = 0,
                ['pants_1'] = 27, ['pants_2'] = 2,
                ['shoes_1'] = 1, ['shoes_2'] = 14,
                ['mask_1'] = 0, ['mask_2'] = 0,
                ['bproof_1'] = 0,
                ['chain_1'] = 0,
            }
        else
            clothesSkin = {
                ['bags_1'] = 0, ['bags_2'] = 0,
                ['tshirt_1'] = 15, ['tshirt_2'] = 0,
                ['torso_1'] = 56, ['torso_2'] = 0,
                ['arms'] = 0, ['arms_2'] = 0,
                ['pants_1'] = 27, ['pants_2'] = 0,
                ['shoes_1'] = 1, ['shoes_2'] = 14,
                ['mask_1'] = 0, ['mask_2'] = 0,
                ['bproof_1'] = 0,
                ['chain_1'] = 0,
            }
        end
        TriggerEvent('skinchanger:loadClothes', skin, clothesSkin)
    end)
end)

RegisterNetEvent('jail:sendPlayerOutOfJail')
AddEventHandler('jail:sendPlayerOutOfJail', function()
    InJail = false
    for k,v in pairs(JAIL["points"]["out"]) do
        SetEntityCoords(PlayerPedId(), v.pos.x, v.pos.y, v.pos.z)
    end
end)

function secondsToClock(seconds)
    seconds = tonumber(seconds) or 0

    if seconds <= 0 then
        return 0, 0, 0
    end

    local hours = math.floor(seconds / 3600)
    local mins = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60

    return hours, mins, secs
end

function JailTimer(timetoout)
    local jailTimer = ESX.Math.Round(timetoout * 1000 / 1000)
    local minuteCounter = 0

    Citizen.CreateThread(function()
        while jailTimer > 0 do
            Citizen.Wait(1000)

            if jailTimer > 0 then
                jailTimer = jailTimer - 1

                if wintime then
                    jailTimer = jailTimer - 5
                end

                if jailTimer % 60 == 0 then
                    minuteCounter = minuteCounter + 1

                    if minuteCounter == 5 then
                        TriggerServerEvent("jail:updateJailTime")
                    end
                end
            end
        end
    end)

    Citizen.CreateThread(function()
        local text, timeHeld = "", 0

        while jailTimer > 0 and InJail do
            Citizen.Wait(0)
            local hours, mins, secs = secondsToClock(jailTimer)

            local text
            if hours > 0 then
                text = "Vous sortez de prison dans ~y~" .. string.format("%02d:%02d:%02d", hours, mins, secs)
            else
                text = "Vous sortez de prison dans ~y~" .. string.format("%02d:%02d", mins, secs)
            end

            timeHeld = 0

            DrawGenericTextThisFrame()

            SetTextEntry("STRING")
            AddTextComponentString(text)
            DrawText(0.5, 0.92)
        end

        if jailTimer < 1 and InJail then
            for k, v in pairs(JAIL["points"]["out"]) do
                SetEntityCoords(PlayerPedId(), v.pos.x, v.pos.y, v.pos.z)
            end
            InJail = false
            TriggerServerEvent("jail:getOutJail")
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        Citizen.Wait(2500)
        if InJail then
            local coordsJoueur = GetEntityCoords(PlayerPedId(), true)
            local distance = GetDistanceBetweenCoords(1691.754, 2517.576, 45.56481, coordsJoueur, true)

            if distance > 250 then
                SetEntityCoords(PlayerPedId(), 1691.754, 2517.576, 45.56481)
            end
        end
    end
end)

function DrawGenericTextThisFrame()
	SetTextFont(4)
	SetTextScale(0.0, 0.8)
	SetTextColour(255, 255, 255, 255)
	SetTextDropshadow(0, 0, 0, 0, 255)
	SetTextEdge(1, 0, 0, 0, 255)
	SetTextDropShadow()
	SetTextOutline()
	SetTextCentre(true)
end

function Draw3DTextH(x,y,z,textInput,fontId,scaleX,scaleY)
    local px,py,pz=table.unpack(GetGameplayCamCoords())
    local dist = GetDistanceBetweenCoords(px,py,pz, x,y,z, 1)    
    local scale = (1/dist)*20
    local fov = (1/GetGameplayCamFov())*100
    local scale = scale*fov

    SetTextScale(scaleX*scale, scaleY*scale)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextDropshadow(1, 1, 1, 1, 255)
    SetTextEntry("STRING")
    SetTextCentre(1)
    AddTextComponentString(textInput)
    SetDrawOrigin(x,y,z+2, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end

function SelectNumberJail()
	DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP8", "", "", "", "", "", 128 + 1)
	
	while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
		Citizen.Wait(0)
	end
	
	local result = GetOnscreenKeyboardResult()
	
	if result and result ~= "" then
		_quantite = tonumber(result)
        if _quantite > 7200 then
            ESX.ShowNotification("~r~Vous ne pouvez pas mettre plus de 7200 secondes !")
		end
	else
		_quantite = 600
	end
end

function GroupDigitsJail(value)
	local left,num,right = string.match(value,'^([^%d]*%d)(%d*)(.-)$')

	return left..(num:reverse():gsub('(%d%d%d)','%1' .. ","):reverse())
end

RegisterCommand("sprison", function(source, args)
    local id = args[1]

    TriggerServerEvent("jail:admin:getOutJail", id)
end)