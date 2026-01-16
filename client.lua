ESX = nil
local BlanchisseurOpen = false

Citizen.CreateThread(function()
	while ESX == nil do
		TriggerEvent('esx:getShtozaredObjtozect', function(obj) ESX = obj end)
		Citizen.Wait(0)
	end
end)

Citizen.CreateThread(function()
	RMenu.Add('menu', 'main', RageUI.CreateMenu("PRIME", "Menu Blanchisseur", 1, 100))
	RMenu:Get('menu', 'main'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'main').EnableMouse = false
    RMenu:Get('menu', 'main').Closed = function()
		BlanchisseurOpen = false
    end
end)

function openBlanchisseur()
	local coords = GetEntityCoords(PlayerPedId())

    if BlanchisseurOpen then
        BlanchisseurOpen = false
        return
    else
        BlanchisseurOpen = true
        RageUI.Visible(RMenu:Get('menu', 'main'), true)
		_quantite = 10000

        Citizen.CreateThread(function()
            while BlanchisseurOpen do

				if GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), coords, true) > 2.5 then
					RageUI.CloseAll()
					BlanchisseurOpen = false
				end

				RageUI.IsVisible(RMenu:Get('menu', 'main'), true, true, true, function()
                    RageUI.Separator("Pourcentage du blanchisseur: ~y~75%")
					RageUI.ButtonWithStyle("Montant à blanchir: ~y~", nil, {RightLabel = "~y~"..GroupDigitsBlanchiment(_quantite).. " $"}, true, function(Hovered, Active, Selected)
						if (Selected) then
							if Selected then
								SelectNumberBlanchiment()
							end
						end
					end)
                    RageUI.Separator()
					RageUI.ButtonWithStyle("Débuter le blanchiment", "", {}, true, function(Hovered, Active, Selected)
						if (Selected) then
							local time = _quantite * 0.20
							TriggerEvent("core:drawBar", time, "⌛ Blanchiment en cours...")
                            Wait(time)
							TriggerServerEvent('blanchisseur:washMoney', _quantite)
						end
					end)
                    if _quantite == 10000 then
                        RageUI.Separator("Vous pouvez définir le montant à blanchir.")
                    end
                end, function()
				end)
                Wait(0)
            end
        end, function()
        end, 1)
    end
end

local blanchisseurs = {
	{x = 1159.7778320312, y = -3158.9152832031, z = -7.1729979515076, }
}

Citizen.CreateThread(function()
	while true do
		local nearThing = false

		for k in pairs(blanchisseurs) do

			local plyCoords = GetEntityCoords(PlayerPedId(), false)
			local dist = Vdist(plyCoords.x, plyCoords.y, plyCoords.z, blanchisseurs[k].x, blanchisseurs[k].y, blanchisseurs[k].z)

			if dist <= 2.0 then
				nearThing = true
				DrawMarker(6, blanchisseurs[k].x, blanchisseurs[k].y, blanchisseurs[k].z, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
				ESX.ShowHelpNotification("Appuyez sur [~y~E~w~] pour parler avec le blanchisseur")
				if IsControlJustPressed(1,51) then
					if BlanchisseurOpen == false then
						openBlanchisseur()
					end
				end
			end
		end

		if nearThing then
			Wait(0)
		else
			Wait(250)
		end
	end
end)

function SelectNumberBlanchiment()
	DisplayOnscreenKeyboard(1, "FMMC_KEY_TIP8", "", "", "", "", "", 128 + 1)
	
	while UpdateOnscreenKeyboard() ~= 1 and UpdateOnscreenKeyboard() ~= 2 do
		Citizen.Wait(0)
	end
	
	local result = GetOnscreenKeyboardResult()
	
	if result and result ~= "" then
		_quantite = tonumber(result)
		if _quantite < 10000 then
			_quantite = 10000
        elseif _quantite > 100000 then
            _quantite = 100000
		end
	else
		_quantite = 10000
	end
end

function GroupDigitsBlanchiment(value)
	local left,num,right = string.match(value,'^([^%d]*%d)(%d*)(.-)$')

	return left..(num:reverse():gsub('(%d%d%d)','%1' .. ","):reverse())
end