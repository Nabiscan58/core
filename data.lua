ESX = nil

Citizen.CreateThread(function()
	while ESX == nil do
		TriggerEvent('esx:getShtozaredObjtozect', function(obj) ESX = obj end)
		Citizen.Wait(0)
	end

	Citizen.SetTimeout(3 * 1000, function()
		TriggerServerEvent("cn5rp:logged")
	end)
end)

My = {}

RegisterNetEvent("cn5rp:logged")
AddEventHandler("cn5rp:logged", function(data)
    if data.exp then
        MEXP = data.exp
        My.exp = data.exp
        My.level = data.level

        while not MEXP do Wait(100) print("Waiting for infos") end

        TriggerEvent("XNL_NET:XNL_SetInitialXPLevels", MEXP, true, true)

        Citizen.CreateThread(function()
            while true do
                if MEXP < 5000 then
                    ESX.TriggerServerCallback("cn5rp:getExp", function(gotxp)
                        MEXP = gotxp
                    end)
                end
                Citizen.Wait(2 * 60 * 1000)
            end
        end)

        -- if MEXP < 3000 then
        --     local startTime = GetGameTimer()
        --     Citizen.CreateThread(function()
        --         while true do
        --             Citizen.Wait(50)
        -- 
        --             DisableControlAction(2, 37, true)
        --             DisablePlayerFiring(PlayerPedId(), true)
        --             DisableControlAction(0, 106, true)
        --             DisableControlAction(0, 140, true)
        -- 
        --             if IsDisabledControlJustPressed(2, 37) then
        --                 SetCurrentPedWeapon(PlayerPedId(), GetHashKey("WEAPON_UNARMED"), true)
        --                 ESX.ShowNotification("~r~Vous ne pouvez pas frapper/tirer avant d'être niveau 3.")
        --             end
        -- 
        --             if IsDisabledControlJustPressed(0, 106) then
        --                 SetCurrentPedWeapon(PlayerPedId(), GetHashKey("WEAPON_UNARMED"), true)
        --                 ESX.ShowNotification("~r~Vous ne pouvez pas frapper/tirer avant d'être niveau 3.")
        --             end
        -- 
        --             if IsControlJustPressed(0, 106) then
        --                 ESX.ShowNotification("~r~Vous ne pouvez pas frapper/tirer avant d'être niveau 3.")
        --             end
        -- 
        --             if MEXP > 3000 then
        --                 break
        --             end
        --         end
        --     end)
        -- end
    end
end)