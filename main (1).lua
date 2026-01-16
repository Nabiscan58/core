local ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent("pince.usableItem")
AddEventHandler("pince.usableItem", function()
    local player, distance = ESX.Game.GetClosestPlayer()

    if player ~= -1 and distance <= 3.0 then
        ESX.TriggerServerCallback("lspd:bracelet:hadBracelet", function(hasBracelet, identifier)
            if hasBracelet then
                local success = exports['rm_minigames']:timedAction(3)
                if success then
                    TriggerServerEvent("lspd:bracelet:delete", identifier)
                    ESX.ShowNotification('Son bracelet a été retiré.')
                else
                    ESX.ShowNotification('Vous avez échoué à retirer le bracelet.')
                end
            else
                ESX.ShowNotification('La personne n\'a pas de bracelet.')
            end
        end, GetPlayerServerId(player))
    else
        ESX.ShowNotification('Il n\'y a personne autour !')
    end
end)