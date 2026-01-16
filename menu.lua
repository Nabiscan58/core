ESX = nil

Citizen.CreateThread(function()
	while ESX == nil do
		TriggerEvent('esx:getShtozaredObjtozect', function(obj) ESX = obj end)
		Citizen.Wait(0)
	end

	while ESX.GetPlayerData().job == nil do
		Citizen.Wait(10)
	end

    PlayerData = ESX.GetPlayerData()
end)

local isPlacingObject = false
local selectedObjectNetId, selectedObjectIndex = nil, nil
local propsConfigs = {}
local lastConfigRefresh = 0

function KeyboardInput(textEntry, inputText, maxLength)
    AddTextEntry('FMMC_KEY_TIP8', textEntry)
    DisplayOnscreenKeyboard(1, 'FMMC_KEY_TIP8', '', inputText, '', '', '', maxLength)

    while true do
        local status = UpdateOnscreenKeyboard()

        if status == 1 then
            local result = GetOnscreenKeyboardResult()
            if result and result ~= "" then
                return result
            else
                return nil
            end
        elseif status == 2 then
            return nil
        end

        DisableAllControlActions(0)
        Wait(0)
    end
end

local function RefreshPropsConfigs()
    ESX.TriggerServerCallback('props:getConfigs', function(result)
        propsConfigs = result or {}
        lastConfigRefresh = GetGameTimer()
    end)
end

RegisterNetEvent('props:configSaved', function(name)
    ESX.ShowNotification("Configuration ~b~" .. name .. "~s~ sauvegardée.")
    RefreshPropsConfigs()
end)

local function IsConfigAlreadyPlaced(cfg, radius)
    local modelHash = cfg.model
    local targetCoords = vector3(cfg.x, cfg.y, cfg.z)
    radius = radius or 0.3

    for _, netId in ipairs(object) do
        local ent = NetworkGetEntityFromNetworkId(netId)
        if DoesEntityExist(ent) and GetEntityModel(ent) == modelHash then
            local coords = GetEntityCoords(ent)
            if #(coords - targetCoords) <= radius then
                return true
            end
        end
    end

    return false
end

function SpawnSavedProp(cfg)
    if isPlacingObject then
        ESX.ShowNotification("~r~Vous placez déjà un objet")
        return
    end

    if IsConfigAlreadyPlaced(cfg, 0.4) then
        ESX.ShowNotification("~r~Ce props est déjà posé à cette position")
        return
    end

    local modelHash = cfg.model
    local coords = vector3(cfg.x, cfg.y, cfg.z)
    local rotation = vector3(cfg.rx, cfg.ry, cfg.rz)
    local Ent = nil

    SpawnObject(modelHash, coords, function(obj)
        Ent = obj
    end)

    while Ent == nil or not DoesEntityExist(Ent) do
        Wait(0)
    end

    SetEntityCoords(Ent, coords.x, coords.y, coords.z, 0.0, 0.0, 0.0, 0)
    SetEntityRotation(Ent, rotation.x, rotation.y, rotation.z, 2, true)
    FreezeEntityPosition(Ent, true)
    SetEntityInvincible(Ent, true)

    local netId = NetworkGetNetworkIdFromEntity(Ent)
    table.insert(object, netId)
end

local civilitems = {
    {nom = "BBQ", prop = "prop_bbq_2"},
    {nom = "BEER", prop = "prop_beer_neon_01"},
    {nom = "BEER2", prop = "prop_beer_box_01"},
    {nom = "Chaise", prop = "apa_mp_h_din_chair_12"},
    {nom = "Outils", prop = "prop_cs_trolley_01"},
    {nom = "Outils mecano", prop = "prop_carcreeper"},
    {nom = "Sac", prop = "prop_cs_heist_bag_02"},
    {nom = "Table", prop = "apa_mp_h_din_table_06"},
    {nom = "Meuble TV", prop = "hei_heist_str_avunitl_03"},
    {nom = "Ecran", prop = "hei_prop_hei_bank_mon"},
    {nom = "Chaise exterieure", prop = "hei_prop_hei_skid_chair"},
    {nom = "Laptop", prop = "hei_prop_hst_laptop"},
    {nom = "Chaise riche", prop = "p_armchair_01_s"},
    {nom = "Lit double pauvre", prop = "p_lestersbed_s"},
    {nom = "Lit double riche", prop = "p_mbbed_s"},
    {nom = "Canape riche", prop = "p_lev_sofa_s"},
    {nom = "Sofa", prop = "p_res_sofa_l_s"},
    {nom = "Safe", prop = "p_v_43_safe_s"},
    {nom = "Air Hockey", prop = "prop_airhockey_01"},
    {nom = "Arcade", prop = "prop_arcade_01"},
    {nom = "Altere", prop = "prop_barbell_01"},
    {nom = "Basket", prop = "prop_bball_arcade_01"},
    {nom = "Tombe", prop = "prop_coffin_01"},
    {nom = "Dildo", prop = "prop_cs_dildo_01"},
    {nom = "Tv stand", prop = "prop_cs_tv_stand"},
    {nom = "Jeu de flechettes", prop = "prop_dart_bd_cab_01"},
    {nom = "Coffre", prop = "prop_devin_box_01"},
    {nom = "Plante", prop = "prop_fbibombplant"},
    {nom = "Armoire", prop = "prop_fbibombfile"},
    {nom = "Bijoux", prop = "prop_jewel_pickup_new_01"},
    {nom = "Jukebox", prop = "prop_jukebox_02"},
    {nom = "Micro-ondes", prop = "prop_micro_02"},
    {nom = "Billard", prop = "prop_pooltable_02"},
    {nom = "Speaker", prop = "prop_speaker_07"},
    {nom = "Telescope", prop = "prop_t_telescope_01b"},
    {nom = "Table de tennis", prop = "prop_table_tennis"},
    {nom = "TV", prop = "prop_tv_flat_02b"},

    {nom = "Carte de Noël 1", prop = "bzzz_xmas23_convert_card01"},
    {nom = "Carte de Noël 2", prop = "bzzz_xmas23_convert_card02"},
    {nom = "Carte de Noël 3", prop = "bzzz_xmas23_convert_card03"},
    {nom = "Carte de Noël 4", prop = "bzzz_xmas23_convert_card04"},
    {nom = "Carte de Noël 5", prop = "bzzz_xmas23_convert_card05"},
    {nom = "Carte de Noël 6", prop = "bzzz_xmas23_convert_card06"},
    {nom = "Décor Noël (enseigne)", prop = "bzzz_xmas23_convert_christmas"},
    {nom = "Décor Noël (sans musique)", prop = "bzzz_xmas23_convert_christmas_nomusic"},
    {nom = "Décor rouge", prop = "bzzz_xmas23_convert_decor_red"},
    {nom = "Petit décor rouge", prop = "bzzz_xmas23_convert_decor_red_small"},
    {nom = "Décor blanc", prop = "bzzz_xmas23_convert_decor_white"},
    {nom = "Petit décor blanc", prop = "bzzz_xmas23_convert_decor_white_small"},
    {nom = "Décor jaune", prop = "bzzz_xmas23_convert_decor_yellow"},
    {nom = "Petit décor jaune", prop = "bzzz_xmas23_convert_decor_yellow_small"},
    {nom = "Guirlandes murales", prop = "bzzz_xmas23_convert_lights_nocollision"},
    {nom = "Guirlandes murales (petites)", prop = "bzzz_xmas23_convert_lights_nocollision_small"},
    {nom = "Guirlandes rondes", prop = "bzzz_xmas23_convert_lights_round"},
    {nom = "Guirlandes rondes (petites)", prop = "bzzz_xmas23_convert_lights_round_small"},
    {nom = "Colis cadeau Noël", prop = "bzzz_xmas23_convert_package"},
    {nom = "Table de Noël", prop = "bzzz_xmas23_convert_table"},
    {nom = "Grand sapin de Noël A", prop = "bzzz_xmas23_convert_tree_a"},
    {nom = "Grand sapin de Noël B", prop = "bzzz_xmas23_convert_tree_b"},
    {nom = "Sapin avec cadeaux", prop = "bzzz_xmas23_convert_tree_gift"},
    {nom = "Petit cadeau", prop = "bzzz_xmas23_convert_tree_gift_small"},
    {nom = "Sapin avec beaucoup de cadeaux", prop = "bzzz_xmas23_convert_tree_gifts"},
    {nom = "Petit sapin de Noël", prop = "bzzz_xmas23_convert_tree_small"}
}

local lspditems = {
    {nom = "Cible #1", prop = "prop_range_target_01"},
    {nom = "Cible #2", prop = "prop_range_target_02"},
    {nom = "Cible #3", prop = "prop_range_target_03"},
    {nom = "Cone", prop = "prop_roadcone02a"},
    {nom = "Barrière", prop = "prop_barrier_work05"},
    {nom = "Herse", prop = "p_ld_stinger_s"},
    {nom = "Gros carton", prop = "prop_boxpile_07d"},
    {nom = "Tente", prop = "prop_gazebo_01"},
    {nom = "Tente #2", prop = "prop_gazebo_02"},
    {nom = "Tente #3", prop = "prop_gazebo_03"},
    {nom = "Chaise", prop = "prop_direct_chair_01"},
    {nom = "Chaise #2", prop = "v_ilev_chair02_ped"},
    {nom = "Lumières", prop = "prop_worklight_03b"},
    {nom = "Lampe #2", prop = "prop_warninglight_01"},
    {nom = "Panneau STOP", prop = "prop_sign_road_01a"},
    {nom = "Table", prop = "prop_table_03"},
    {nom = "Panneau trafic", prop = "prop_trafficdiv_01"},
    {nom = "Barrière béton", prop = "prop_barier_conc_01a"},
    {nom = "Barrière béton (courte)", prop = "prop_barier_conc_01b"},
    {nom = "Bidon barrière", prop = "prop_barrier_wat_03b"},
    {nom = "Double barrière", prop = "prop_sec_barier_03a"},
    {nom = "Barrière 'STOP'", prop = "prop_sec_barier_01a"},
    {nom = "Barrière 'STOP 2'", prop = "prop_sec_barier_04b"},
    {nom = "Grillages", prop = "prop_fnclink_02gate5"},
    {nom = "Poteaux", prop = "prop_gate_frame_06"},
}

local emsitems = {
    {nom = "Sac médical", prop = "prop_mk_bomb_01"},
    {nom = "Chaise roulante", prop = "prop_wheelchair_01"},
    {nom = "Sac EMS", prop = "prop_ld_bomb"},
    {nom = "Machine Cardiaque", prop = "prop_ld_purse_01"},
    {nom = "Lit", prop = "v_med_bed1"},
    {nom = "Lit 2", prop = "v_med_bed2"},
    {nom = "Lit 3", prop = "v_med_emptybed"},
    {nom = "Lit 4", prop = "v_med_cor_emblmtable"},
    {nom = "Comptoir", prop = "v_med_bench1"},
    {nom = "Comptoir 2", prop = "v_med_bench2"},
    {nom = "Comptoir 3", prop = "v_med_benchcentr"},
    {nom = "Set Table EMS", prop = "v_med_benchset1"},
    {nom = "Poubelle", prop = "v_med_bin"},
    {nom = "Bouteilles 1", prop = "v_med_bottles1"},
    {nom = "Bouteilles 2", prop = "v_med_bottles2"},
    {nom = "Bouteilles 3", prop = "v_med_bottles3"},
    {nom = "Centrifugeuse 1", prop = "v_med_centrifuge1"},
    {nom = "Centrifugeuse 2", prop = "v_med_centrifuge2"},
    {nom = "Frigo", prop = "v_med_cooler"},
    {nom = "Table d'autopsy", prop = "v_med_cor_autopsytbl"},
    {nom = "Panier a linge", prop = "v_med_cor_cembin"},
    {nom = "Chariot 1", prop = "v_med_cor_cemtrolly"},
    {nom = "Chariot 2", prop = "v_med_cor_cemtrolly2"},
    {nom = "Chariot 3", prop = "v_med_trolley"},
    {nom = "Chariot 4", prop = "v_med_trolley2"},
    {nom = "Chaise", prop = "v_med_cor_medstool"},
    {nom = "Mini Frigo", prop = "v_med_cor_minifridge"},
    {nom = "Étagère", prop = "v_med_cor_shelfrack"},
    {nom = "TV", prop = "v_med_cor_tvstand"},
    {nom = "Unité EMS", prop = "v_med_cor_unita"},
    {nom = "Unité murale", prop = "v_med_cor_wallunita"},
    {nom = "Unité murale 2", prop = "v_med_cor_wallunitb"},
    {nom = "Table", prop = "v_med_cor_wheelbench"},
    {nom = "Gazebo", prop = "prop_gazebo_01"},
    {nom = "Gazebo 2", prop = "prop_gazebo_03"},
}

local gangitems = {
    {nom = "Chaise", prop = "bkr_prop_weed_chair_01a"},
    {nom = "Sac pour arme", prop = "prop_gun_case_01"},
    {nom = "Prop meth", prop = "bkr_prop_meth_pseudoephedrine"},
    {nom = "Sac de meth ouvert", prop = "bkr_prop_meth_openbag_01a"},
    {nom = "Gros sac de meth", prop = "bkr_prop_meth_bigbag_04a"},
    {nom = "Gros sac de weed", prop = "bkr_prop_weed_bigbag_03a"},
    {nom = "Weed plante", prop = "bkr_prop_weed_01_small_01a"},
    {nom = "Weed", prop = "bkr_prop_weed_dry_02b"},
    {nom = "Table de weed", prop = "bkr_prop_weed_table_01a"},
    {nom = "Cash", prop = "hei_prop_cash_crate_half_full"},
    {nom = "Valise de cash", prop = "prop_cash_case_02"},
    {nom = "Petite pile de cash", prop = "prop_cash_crate_01"},
    {nom = "Poubelle", prop = "prop_cs_dumpster_01a"},
    {nom = "Canapé", prop = "v_tre_sofa_mess_c_s"},
    {nom = "Canapé 2", prop = "v_res_tre_sofa_mess_a"},
    {nom = "Pile de cash", prop = "bkr_prop_bkr_cashpile_04"},
    {nom = "Pile de cash 2", prop = "bkr_prop_bkr_cashpile_05"},
    {nom = "Block de coke", prop = "bkr_prop_coke_block_01a"},
    {nom = "Coke en bouteille", prop = "bkr_prop_coke_bottle_01a"},
    {nom = "Coke coupé", prop = "bkr_prop_coke_cut_01"},
    {nom = "Bol de coke", prop = "bkr_prop_coke_fullmetalbowl_02"},
}

Citizen.CreateThread(function()
	RMenu.Add('menu', 'propsmenu', RageUI.CreateMenu("Prime", "Menu Props", 1, 100))
    RMenu.Add('menu', 'civilitems', RageUI.CreateSubMenu(RMenu:Get('menu', 'propsmenu'), "Prime", "Menu Props"))
    RMenu.Add('menu', 'emsitems', RageUI.CreateSubMenu(RMenu:Get('menu', 'propsmenu'), "Prime", "Menu Props"))
    RMenu.Add('menu', 'lspditems', RageUI.CreateSubMenu(RMenu:Get('menu', 'propsmenu'), "Prime", "Menu Props"))
    RMenu.Add('menu', 'gangitems', RageUI.CreateSubMenu(RMenu:Get('menu', 'propsmenu'), "Prime", "Menu Props"))
    RMenu.Add('menu', 'objectlist', RageUI.CreateSubMenu(RMenu:Get('menu', 'propsmenu'), "Prime", "Menu Props"))
        
    RMenu.Add('menu', 'objectoptions', RageUI.CreateSubMenu(RMenu:Get('menu', 'objectlist'), "Prime", "Options de l'objet"))
    RMenu.Add('menu', 'propsconfigs', RageUI.CreateSubMenu(RMenu:Get('menu', 'propsmenu'), "Prime", "Configs Props"))

    RMenu:Get('menu', 'objectoptions'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'propsconfigs'):SetRectangleBanner(255, 220, 0, 140)

	RMenu:Get('menu', 'propsmenu'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'civilitems'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'emsitems'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'lspditems'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'gangitems'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'objectlist'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'propsmenu').EnableMouse = false
    RMenu:Get('menu', 'propsmenu').Closed = function()
		PropsOpen = false
    end
end)

object = {}

function openPropsMenu()
    if PropsOpen then
        PropsOpen = false
        return
    else
        PropsOpen = true
        RageUI.Visible(RMenu:Get('menu', 'propsmenu'), true)

        Citizen.CreateThread(function()
            while PropsOpen do
                Wait(0)
                RageUI.IsVisible(RMenu:Get('menu', 'propsmenu'), true, true, true, function()
                    RageUI.ButtonWithStyle("Configs props", nil, {RightLabel = "→"}, true, function(Hovered, Active, Selected)
                        if Selected then
                            if GetGameTimer() - lastConfigRefresh > 5 * 60 * 1000 then
                                RefreshPropsConfigs()
                            end
                        end
                    end, RMenu:Get('menu', 'propsconfigs'))

                    RageUI.Separator("↓ ~y~Catégories d'objets ~s~↓")

                    RageUI.ButtonWithStyle("Civil", nil, {RightLabel = "→"}, true, function(Hovered, Active, Selected)
                    end, RMenu:Get('menu', 'civilitems'))
                    RageUI.ButtonWithStyle("LSPD", nil, {RightLabel = "→"}, true, function(Hovered, Active, Selected)
                    end, RMenu:Get('menu', 'lspditems'))
                    RageUI.ButtonWithStyle("EMS", nil, {RightLabel = "→"}, true, function(Hovered, Active, Selected)
                    end, RMenu:Get('menu', 'emsitems'))
                    RageUI.ButtonWithStyle("Gang", nil, {RightLabel = "→"}, true, function(Hovered, Active, Selected)
                    end, RMenu:Get('menu', 'gangitems'))
                    RageUI.ButtonWithStyle("Gestion des objets", nil, {RightLabel = "→"}, true, function(Hovered, Active, Selected)
                    end, RMenu:Get('menu', 'objectlist'))
                end, function()
                end)

                RageUI.IsVisible(RMenu:Get('menu', 'objectlist'), true, true, true, function()
                    for k,v in pairs(object) do
                        if GoodName(GetEntityModel(NetworkGetEntityFromNetworkId(v))) == 0 then
                            table.remove(object, k)
                        end

                        RageUI.ButtonWithStyle("Objet: "..GoodName(GetEntityModel(NetworkGetEntityFromNetworkId(v))).." ["..v.."]", nil, {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                            if Active then
                                local entity = NetworkGetEntityFromNetworkId(v)
                                local ObjCoords = GetEntityCoords(entity)
                                DrawMarker(0, ObjCoords.x, ObjCoords.y, ObjCoords.z+1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.3, 0.3, 0.3, 0, 255, 0, 170, 1, 0, 2, 1, nil, nil, 0)
                            end
                            if Selected then
                                selectedObjectNetId = v
                                selectedObjectIndex = k
                            end
                        end, RMenu:Get('menu', 'objectoptions'))
                    end
                end, function()
                end)

                RageUI.IsVisible(RMenu:Get('menu', 'objectoptions'), true, true, true, function()
                    if not selectedObjectNetId or not NetworkDoesNetworkIdExist(selectedObjectNetId) then
                        RageUI.Separator("~r~Objet introuvable")
                        return
                    end

                    RageUI.ButtonWithStyle("Supprimer cet objet", nil, {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                        if Selected then
                            RemoveObj(selectedObjectNetId, selectedObjectIndex)
                            selectedObjectNetId = nil
                            selectedObjectIndex = nil
                            RageUI.GoBack()
                        end
                    end)

                    RageUI.ButtonWithStyle("Sauvegarder cette configuration", "Sauvegarder ce props pour le replacer plus tard.", {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                        if Selected then
                            local entity = NetworkGetEntityFromNetworkId(selectedObjectNetId)
                            if DoesEntityExist(entity) then
                                local coords = GetEntityCoords(entity)
                                local rot = GetEntityRotation(entity, 2)
                                local model = GetEntityModel(entity)
                                local defaultName = tostring(GoodName(model))
                                local cfgName = KeyboardInput("Nom de la configuration", "", 32)

                                if cfgName and cfgName ~= "" then
                                    TriggerServerEvent('props:saveConfig', {
                                        name = cfgName,
                                        model = model,
                                        coords = {x = coords.x, y = coords.y, z = coords.z},
                                        rotation = {x = rot.x, y = rot.y, z = rot.z}
                                    })
                                else
                                    ESX.ShowNotification("~r~Nom invalide.")
                                end
                            else
                                ESX.ShowNotification("~r~L'objet n'existe plus.")
                            end
                        end
                    end)
                end, function()
                end)

                RageUI.IsVisible(RMenu:Get('menu', 'propsconfigs'), true, true, true, function()
                    if #propsConfigs == 0 then
                        RageUI.Separator("~c~Aucune configuration sauvegardée")
                    end

                    for _, cfg in ipairs(propsConfigs) do
                        local label = cfg.name .. " [" .. tostring(cfg.id) .. "]"
                        RageUI.ButtonWithStyle(label, "Poser ce props à sa position sauvegardée.", {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                            if Selected then
                                SpawnSavedProp(cfg)
                            end
                        end)
                    end
                end, function()
                end)

                RageUI.IsVisible(RMenu:Get('menu', 'civilitems'), true, true, true, function()
                    for k,v in pairs(civilitems) do
                        RageUI.ButtonWithStyle(v.nom, nil, {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                            if (Selected) then
                                SpawnObj(v.prop)
                            end
                        end)
                    end
                end, function()
                end)

                RageUI.IsVisible(RMenu:Get('menu', 'lspditems'), true, true, true, function()
                    for k,v in pairs(lspditems) do
                        RageUI.ButtonWithStyle(v.nom, nil, {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                            if (Selected) then
                                SpawnObj(v.prop)
                            end
                        end)
                    end
                end, function()
                end)

                RageUI.IsVisible(RMenu:Get('menu', 'emsitems'), true, true, true, function()
                    for k,v in pairs(emsitems) do
                        RageUI.ButtonWithStyle(v.nom, nil, {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                            if (Selected) then
                                SpawnObj(v.prop)
                            end
                        end)
                    end
                end, function()
                end)

                RageUI.IsVisible(RMenu:Get('menu', 'gangitems'), true, true, true, function()
                    for k,v in pairs(gangitems) do
                        RageUI.ButtonWithStyle(v.nom, nil, {RightLabel = "→→→"}, true, function(Hovered, Active, Selected)
                            if (Selected) then
                                SpawnObj(v.prop)
                            end
                        end)
                    end
                end, function()
                end)
            end
        end, function()
        end, 1)
    end
end

RegisterNetEvent('props:openMenu')
AddEventHandler('props:openMenu', function()
    ESX.PlayerData = ESX.GetPlayerData()
    local ranks = ESX.PlayerData.rank
    local hasVIP = false
    local isPolice = false
	
	for _, rankInfo in ipairs(ranks) do
		if rankInfo.name == "essential" or rankInfo.name == "diamond" or rankInfo.name == "prime" then
			hasVIP = true
		end
	end

    if ESX.PlayerData.job.name == "police" or ESX.PlayerData.job.name == "sheriff" or ESX.PlayerData.job.name == "marshall" or ESX.PlayerData.job.name == "ems" or ESX.PlayerData.job.name == "lsfd" then
        isPolice = true
    end

    if hasVIP == true or isPolice == true then
        openPropsMenu()
    else
        ESX.ShowNotification("~r~Vous devez avoir le VIP pour ouvrir ce menu ! (Essential, Diamond ou Prime) Sinon vous pouvez aussi accéder au menu en ayant le JOB nécessaire. (POLICE, EMS, LSFD)")
    end
end)

RegisterCommand("props", function()
    ESX.PlayerData = ESX.GetPlayerData()
    local ranks = ESX.PlayerData.rank
    local hasVIP = false
    local isPolice = false
	
	for _, rankInfo in ipairs(ranks) do
		if rankInfo.name == "essential" or rankInfo.name == "diamond" or rankInfo.name == "prime" then
			hasVIP = true
		end
	end

    if ESX.PlayerData.job.name == "police" or ESX.PlayerData.job.name == "sheriff" or ESX.PlayerData.job.name == "marshall" or ESX.PlayerData.job.name == "ems" or ESX.PlayerData.job.name == "lsfd" then
        isPolice = true
    end

    if hasVIP == true or isPolice == true then
        openPropsMenu()
    else
        ESX.ShowNotification("~r~Vous devez avoir le VIP pour ouvrir ce menu ! (Essential, Diamond ou Prime) Sinon vous pouvez aussi accéder au menu en ayant le JOB nécessaire. (POLICE, EMS, LSFD)")
    end
end, false)

RegisterKeyMapping("props", "Ouvrir le menu Props", "keyboard", "F9")