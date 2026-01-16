local huntingZones = {
    {
        name = "Chasse Cayo Perico",
        center = vector3(4848.76, -4622.7, 15.47),
        radius = 230.0,
        blipColor = 1,
        blipSprite = 141,
        maxAnimalsInZone = 30,
        animals = {
            {model = "a_c_panther", chance = 15},
            {model = "a_c_rhesus", chance = 10},
            {model = "a_c_hen", chance = 15},
            {model = "a_c_chickenhawk", chance = 10},
            {model = "a_c_boar", chance = 50},
        }
    },
    {
        name = "Zone de Chasse LS",
        center = vector3(-1543.32, 4634.24, 25.33),
        radius = 280.0,
        blipColor = 2,
        blipSprite = 141,
        maxAnimalsInZone = 30,
        animals = {
            { model = "a_c_boar", chance = 30 },
            { model = "a_c_mtlion", chance = 10 },
            { model = "a_c_rabbit_01", chance = 20 },
            { model = "a_c_seagull", chance = 10 },
        }
    },
    {
        name = "Chasse Arctique",
        center = vector3(4621.9028320312, 14008.836914062, 10.4994163513184),
        radius = 200.0,
        blipColor = 0,
        blipSprite = 141,
        maxAnimalsInZone = 30,
        animals = {
            { model = "ft-pbear", chance = 100 },
        }
    },
    {
        name = "Zone de Chasse Roxwood",
        center = vector3(-1700.9384765625, 8068.90234375, 44.490272521973),
        radius = 150.0,
        blipColor = 44,
        blipSprite = 141,
        maxAnimalsInZone = 30,
        animals = {
            { model = "a_c_boar", chance = 30 },
            { model = "a_c_mtlion", chance = 10 },
            { model = "a_c_rabbit_01", chance = 20 },
            { model = "a_c_seagull", chance = 10 },
        }
    }
}

local huntingObjects = {
    items2buy = {
        {model = "clippompe", name = "Munitions de chasse", money = 5000},
        {model = "WEAPON_KNIFE", name = "Couteau", money = 25000},
        {model = "WEAPON_MUSKET", name = "Mousquet", money = 150000},
    },
    items4sale = {
        {model = "viande", name = "Viande", money = 7500},
        {model = "peaulapin", name = "Peau de lapin", money = 7500},
        {model = "peaurat", name = "Peau de rat", money = 7500},
        {model = "peausanglier", name = "Peau de sanglier", money = 9000},
        {model = "peaupuma", name = "Peau de puma", money = 10000},
        {model = "plume", name = "Plume", money = 10000},
        {model = "plumeaigle", name = "Plume d'aigle", money = 15000},
        {model = "peaupanther", name = "Peau de panthère", money = 15000},
        {model = "peausinge", name = "Peau de singe", money = 25000},
        {model = "peauours", name = "Peau d'ours", money = 35000},
    }
}

Citizen.CreateThread(function()
	while ESX == nil do
		TriggerEvent('esx:getShtozaredObjtozect', function(obj) ESX = obj end)
		Citizen.Wait(0)
	end
end)

local animals = {}
local isInHuntingZone = false
local OnGoingHuntSession = false
local activeZone = nil
local closestDeadAnimal = nil
local animalSpawnDistance = 75
local weaponGiven = false
local OnChasseActive = false

Citizen.CreateThread(function()	
	RMenu.Add('menu', 'chasse', RageUI.CreateMenu("PRIME", "Chasse", 1, 100))
    RMenu:Get('menu', 'chasse'):SetRectangleBanner(255, 220, 0, 140)
    RMenu:Get('menu', 'chasse').EnableMouse = false
    RMenu:Get('menu', 'chasse').Closed = function()
		OnChasseActive = false
    end
end)

-- openChasseMenu

local chasseSearchPos = {
	{x = -774.25775146484, y = 5602.4741210938, z = 32.840837097168, }
}

Citizen.CreateThread(function()
	while true do
		local nearThing = false
		
		for k in pairs(chasseSearchPos) do
			local plyCoords = GetEntityCoords(PlayerPedId(), false)
			local dist = Vdist(plyCoords.x, plyCoords.y, plyCoords.z, chasseSearchPos[k].x, chasseSearchPos[k].y, chasseSearchPos[k].z)

			if dist <= 3.0 then
				nearThing = true
				DrawMarker(6, chasseSearchPos[k].x, chasseSearchPos[k].y, chasseSearchPos[k].z, nil, nil, nil, -90, nil, nil, 0.6, 0.6, 0.6, 255, 220, 0, 140)
				ESX.ShowHelpNotification("Appuyez sur [~y~E~w~] pour parler avec le ~y~chasseur")
				if IsControlJustPressed(1,51) then
					if OnChasseActive == false then
						openChasseMenu()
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

function openChasseMenu()
    if OnChasseActive then
        OnChasseActive = false
        return
    else
        OnChasseActive = true
        RageUI.Visible(RMenu:Get('menu', 'chasse'), true)

        Citizen.CreateThread(function()
            while OnChasseActive do
                RageUI.IsVisible(RMenu:Get('menu', 'chasse'), true, true, true, function()     
                    
                    RageUI.ButtonWithStyle("Trouver un point de chasse", nil, {RightLabel = "🌄"}, true, function(Hovered, Active, Selected)
                        if (Selected) then
                            ESX.ShowNotification("Un itinéraire a été ajouté sur votre GPS")
							SetNewWaypoint(-1542.0833740234, 4633.5385742188)
							RageUI.CloseAll()
							OnChasseActive = false
                        end
					end)

                    RageUI.Separator("Objets à acheter")

                    for k,v in pairs(huntingObjects.items2buy) do
                        RageUI.ButtonWithStyle(v.name, nil, {RightLabel = v.money.. "$"}, true, function(Hovered, Active, Selected)
                            if (Selected) then
                                TriggerServerEvent("hunting:buyObject", v.model)
                                RageUI.CloseAll()
                                OnChasseActive = false
                            end
                        end)
                    end

                    RageUI.Separator("Objets à revendre")

                    for k, v in pairs(huntingObjects.items4sale) do
                        RageUI.ButtonWithStyle(v.name, nil, {RightLabel = v.money .. "$"}, true, function(Hovered, Active, Selected)
                            if (Selected) then
                                local quantityCount = KeyboardInput("Indiquez la quantité en vente", "", 30)
                                quantityCount = tonumber(quantityCount)
                    
                                if quantityCount == nil or quantityCount <= 0 or quantityCount > 50 then
                                    ESX.ShowNotification("Vous ne pouvez pas en vendre autant !")
                                    return
                                else
                                    TriggerServerEvent("hunting:sellAnimal", v.model, quantityCount)
                                end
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

function CreateHuntingBlip(zone)
	local blip = AddBlipForCoord(zone.center)
	
	SetBlipSprite(blip, zone.blipSprite)
	SetBlipDisplay(blip, 4)
	SetBlipColour(blip, zone.blipColor)
	SetBlipScale(blip, 1.2)

	SetBlipAsShortRange(blip, true)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString(zone.name)
	EndTextCommandSetBlipName(blip)

    local areaBlip = AddBlipForRadius(zone.center.x, zone.center.y, zone.center.z, zone.radius)
    SetBlipColour(areaBlip, zone.blipColor)
    SetBlipAlpha(areaBlip, 128)
    SetBlipAsShortRange(areaBlip, true)

    return blip
end

function CreateHuntingBlips()
    for _, zone in ipairs(huntingZones) do
        CreateHuntingBlip(zone)
    end
end

function IsPlayerInHuntingZone(zone)
    local playerCoords = GetEntityCoords(PlayerPedId())
    local distance = #(playerCoords - zone.center)
    return distance <= zone.radius
end

function GetRandomAnimalForZone(zone)
    local totalChance = 0

    for _, animal in ipairs(zone.animals) do
        totalChance = totalChance + animal.chance
    end

    local randomChance = math.random(1, totalChance)
    local cumulativeChance = 0

    for _, animal in ipairs(zone.animals) do
        cumulativeChance = cumulativeChance + animal.chance
        if randomChance <= cumulativeChance then
            return GetHashKey(animal.model), animal.model
        end
    end
end

function GetSafeZCoord(x, y, z)
    local retval, groundZ = GetGroundZFor_3dCoord(x, y, z + 100.0, false)
    if not retval then
        retval, groundZ = GetGroundZFor_3dCoord(x, y, z + 1000.0, false)
    end
    if not retval then
        groundZ = z
    end
    return groundZ
end

function SpawnAnimalInZone(zone)
    if not isInHuntingZone or #animals >= zone.maxAnimalsInZone then 
        return 
    end

    local playerPed = PlayerPedId()
    local playerCoords = GetEntityCoords(playerPed)

    local spawnOffset = vector3(
        math.random(-animalSpawnDistance, animalSpawnDistance),
        math.random(-animalSpawnDistance, animalSpawnDistance),
        0.0
    )

    local spawnCoords = zone.center + spawnOffset
    local groundZ = GetSafeZCoord(spawnCoords.x, spawnCoords.y, spawnCoords.z)

    spawnCoords = vector3(spawnCoords.x, spawnCoords.y, groundZ)

    local animalModel, animalName = GetRandomAnimalForZone(zone)
    RequestModel(animalModel)
    while not HasModelLoaded(animalModel) do
        Wait(100)
    end

    local animal = CreatePed(28, animalModel, spawnCoords.x, spawnCoords.y, spawnCoords.z, 0.0, true, false)
    SetEntityAsMissionEntity(animal, true, true)
    TaskWanderStandard(animal, 1.0, 10)

    local blip = AddBlipForEntity(animal)
	
	SetBlipSprite(blip, 1)
	SetBlipDisplay(blip, 4)
	SetBlipColour(blip, 1)
	SetBlipScale(blip, 0.75)

	SetBlipAsShortRange(blip, true)
	BeginTextCommandSetBlipName("STRING")
	AddTextComponentString("Animal")
	EndTextCommandSetBlipName(blip)

    table.insert(animals, { entity = animal, name = animalName, blip = blip })
end

function RemoveDistantAnimals(zone)
    for i = #animals, 1, -1 do
        local animal = animals[i]
        if DoesEntityExist(animal.entity) then
            local animalCoords = GetEntityCoords(animal.entity)
            local distance = #(animalCoords - zone.center)
            if distance > zone.radius * 1.2 then
                DeleteEntity(animal.entity)
                RemoveBlip(animal.blip)
                table.remove(animals, i)
                SpawnAnimalInZone(zone)
            end
        end
    end
end

function GetClosestDeadAnimal(playerCoords)
    local closestAnimal = nil
    local minDistance = 1000.0

    for _, animal in ipairs(animals) do
        if DoesEntityExist(animal.entity) and IsEntityDead(animal.entity) then
            local animalCoords = GetEntityCoords(animal.entity)
            local distance = #(playerCoords - animalCoords)
            if distance < minDistance then
                minDistance = distance
                closestAnimal = animal.entity
            end
        end
    end

    return closestAnimal
end

Citizen.CreateThread(function()
    CreateHuntingBlips()
    while true do
        Citizen.Wait(1000)

        isInHuntingZone = false
        for _, zone in ipairs(huntingZones) do
            if IsPlayerInHuntingZone(zone) then
                isInHuntingZone = true
                activeZone = zone
                break
            end
        end

        if isInHuntingZone and not OnGoingHuntSession then
            OnGoingHuntSession = true
            
            if not weaponGiven then
                ESX.ShowAdvancedNotification("Chef - Zone de chasse", "~y~Prime", "Bienvenue en zone de chasse, vous devez avoir une arme sur vous pour chasser !", "CHAR_MP_RAY_LAVOY", 8)
                
                local purchaseAllowed = true
                Citizen.SetTimeout(10000, function()
                    purchaseAllowed = false
                end)
                
                Citizen.CreateThread(function()
                    while purchaseAllowed do
                        Citizen.Wait(0)
                        weaponGiven = true
                    end
                end)
            end

            for i = 1, activeZone.maxAnimalsInZone do
                SpawnAnimalInZone(activeZone)
                Citizen.Wait(2.5 * 1000)
            end
        elseif not isInHuntingZone and OnGoingHuntSession then
            OnGoingHuntSession = false

            for _, animal in ipairs(animals) do
                if DoesEntityExist(animal.entity) then
                    DeleteEntity(animal.entity)
                    RemoveBlip(animal.blip)
                end
            end
            animals = {}
            activeZone = nil
        end

        if OnGoingHuntSession then
            RemoveDistantAnimals(activeZone)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        local interval = 1000

        if OnGoingHuntSession then
            local playerCoords = GetEntityCoords(PlayerPedId())
            local closestDeadAnimal = GetClosestDeadAnimal(playerCoords)

            if closestDeadAnimal and DoesEntityExist(closestDeadAnimal) then
                local animalCoords = GetEntityCoords(closestDeadAnimal)
                local distanceToAnimal = #(playerCoords - animalCoords)

                if distanceToAnimal < 2.0 then
                    interval = 0

                    ESX.ShowHelpNotification("Appuyez sur ~y~[E]~s~ pour dépecer l'animal")

                    if IsControlJustPressed(0, 38) then
                        for i = #animals, 1, -1 do
                            local animal = animals[i]
                            if animal.entity == closestDeadAnimal and DoesEntityExist(animal.entity) then
                                local playerPed = PlayerPedId()
                                local currentWeapon = GetSelectedPedWeapon(playerPed)
                    
                                if currentWeapon ~= GetHashKey("WEAPON_KNIFE") then
                                    TriggerEvent('esx:showNotification', "~r~Vous devez avoir un couteau en main pour dépecer un animal.")
                                else
                                    local animalName = animal.name

                                    -- Charger et jouer l'animation mechanic4
                                    RequestAnimDict("amb@medic@standing@kneel@base")
                                    while not HasAnimDictLoaded("amb@medic@standing@kneel@base") do
                                        Citizen.Wait(10)
                                    end
                                    TaskPlayAnim(playerPed, "amb@medic@standing@kneel@base", "base", 8.0, -8.0, 5000, 1, 0, false, false, false)
                                    
                                    Citizen.Wait(5000) -- Temps de l'animation

                                    ClearPedTasks(playerPed)

                                    RemoveBlip(animal.blip)
                                    TriggerServerEvent('hunting:animalSkinned', animalName)
                                    DeleteEntity(animal.entity)
                                    table.remove(animals, i)
                                    SpawnAnimalInZone(activeZone)
                                end
                            end
                        end
                    end
                    
                end
            end
        end

        Citizen.Wait(interval)
    end
end)

Citizen.CreateThread(function()
    local blipCoords = vector3(-774.69, 5602.46, 33.74)
    local blipHeading = 72.58
    local blip = AddBlipForCoord(blipCoords)

    SetBlipSprite(blip, 141)
    SetBlipDisplay(blip, 4)
    SetBlipScale(blip, 0.8)
    SetBlipColour(blip, 0)
    SetBlipAsShortRange(blip, true)

    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Chasseur")
    EndTextCommandSetBlipName(blip)
end)

function KeyboardInput(one, two, max)
    local i = nil

    exports.dialog:openDialog(one, function(value)
        i = value
    end)
    while i == nil do Wait(1) end
    i = tostring(i)
    
    return i
end