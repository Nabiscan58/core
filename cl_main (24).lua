ESX = nil
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getShtozaredObjtozect', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

local containers = {}
local collisions = {}
local locks = {}
local clientContainer = {}
local clientLock = {}
local rndContainer = nil
local startped
local containersBlip
local weaponBox
local guardPeds = {}
local zoneIds = {}
local SpawnedEntities = {}

local function IsNightClient(cb)
  ESX.TriggerServerCallback('jomidar-ammorobbery:sv:IsNight', function(ok)
      cb(ok)
  end)
end

local function RegisterNetEntity(ent)
    if ent and DoesEntityExist(ent) then
        local netId = NetworkGetNetworkIdFromEntity(ent)
        if netId and netId ~= 0 then
            TriggerServerEvent('jomidar-ammorobbery:sv:registerEntity', netId)
        end
    end
end

local function rot(h, off)
    local r = h * 0.017453292519943
    local s = math.sin(r)
    local c = math.cos(r)
    return vector3(off.x * c - off.y * s, off.x * s + off.y * c, off.z)
end

local function add(a, b)
    return vector3(a.x + b.x, a.y + b.y, a.z + b.z)
end

local function mul(v, m)
    return vector3(v.x * m, v.y * m, v.z * m)
end

local function buildContainersForSite(site)
    local h = site.center.w
    local r = h * 0.017453292519943
    local f = vector3(math.sin(r), math.cos(r), 0.0)
    local s = vector3(math.cos(r), -math.sin(r), 0.0)
    local rowA = vector3(site.center.x, site.center.y, site.center.z)
    local rowB = add(rowA, mul(f, -site.rowSpacing))
    local lockOff = vector3(0.0, -1.85, 1.10)
    local targetOff = vector3(0.0, -2.10, 1.00)
    local boxOff = vector3(0.0, 1.00, 0.20)
    local t = {}
    for i=-1,1 do
        local pos = add(rowA, mul(s, site.colSpacing * i))
        local hd = h
        local model = cfg_containers.ContainerModels.rowA[i+2]
        local lpos = add(pos, rot(hd, lockOff))
        local toff = add(pos, rot(hd, targetOff))
        local bpos = add(pos, rot(hd, boxOff))
        t[#t+1] = {pos=pos, heading=hd, lock={pos=lpos, taken=false}, box=vector4(bpos.x, bpos.y, bpos.z, hd), containerModel=model, target=toff}
    end
    for i=-1,1 do
        local pos = add(rowB, mul(s, site.colSpacing * i))
        local hd = (h + 180.0) % 360.0
        local model = cfg_containers.ContainerModels.rowB[i+2]
        local lpos = add(pos, rot(hd, lockOff))
        local toff = add(pos, rot(hd, targetOff))
        local bpos = add(pos, rot(hd, boxOff))
        t[#t+1] = {pos=pos, heading=hd, lock={pos=lpos, taken=false}, box=vector4(bpos.x, bpos.y, bpos.z, hd), containerModel=model, target=toff}
    end
    return t, vector3(site.center.x, site.center.y, site.center.z)
end

local function loadModel(model)
    RequestModel(model)
    while not HasModelLoaded(model) do
        Wait(1)
    end
end

local function loadAnimDict(dict)
    RequestAnimDict(dict)
    while not HasAnimDictLoaded(dict) do
        Wait(1)
    end
end

local function loadPtfxAsset(asset)
    RequestNamedPtfxAsset(asset)
    while not HasNamedPtfxAssetLoaded(asset) do
        Wait(1)
    end
end

local function Notify(msg)
    if ESX and ESX.ShowNotification then ESX.ShowNotification(msg) else TriggerEvent('esx:showNotification', msg) end
end

local function Progress(ms, text, cb)
    Wait(ms)
    if cb then cb() end
end

CreateThread(function()
    RequestModel(cfg_containers.PedModel)
    while not HasModelLoaded(cfg_containers.PedModel) do
        Wait(1)
    end
    startped = CreatePed(2, cfg_containers.PedModel, cfg_containers.StartPedLoc.x, cfg_containers.StartPedLoc.y, cfg_containers.StartPedLoc.z-1, cfg_containers.StartPedLoc.w, false, false)
    SetPedFleeAttributes(startped, 0, 0)
    SetPedDiesWhenInjured(startped, false)
    TaskStartScenarioInPlace(startped, cfg_containers.StartPedAnimation, 0, true)
    SetPedKeepTask(startped, true)
    SetBlockingOfNonTemporaryEvents(startped, true)
    SetEntityInvincible(startped, true)
    FreezeEntityPosition(startped, true)

    local startBlip = AddBlipForEntity(startped)
    SetBlipSprite(startBlip, 280)
    SetBlipColour(startBlip, 1) -- rouge
    SetBlipScale(startBlip, 0.9)
    SetBlipAsShortRange(startBlip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Informateur container")
    EndTextCommandSetBlipName(startBlip)

    Wait(100)
    exports.ox_target:addLocalEntity(startped, {
        {
            name = 'ammo_rob_start',
            icon = 'fas fa-user-secret',
            label = 'Trouver un container à braquer',
            distance = 2.0,
            onSelect = function()
                TriggerEvent('jomidar-ammorobbery:cl:start')
            end
        }
    })
end)

RegisterNetEvent('jomidar-ammorobbery:cl:clear')
AddEventHandler('jomidar-ammorobbery:cl:clear', function()
    for i = 1, #cfg_containers['containers'] do
        DeleteEntity(containers[i])
        DeleteEntity(locks[i])
        DeleteEntity(collisions[i])
        if zoneIds[i] then
            exports.ox_target:removeZone(zoneIds[i])
            zoneIds[i] = nil
        end
        cfg_containers['containers'][i]['lock']['taken'] = false
        DeleteEntity(clientContainer[i])
        DeleteEntity(clientLock[i])
    end
    if weaponBox and DoesEntityExist(weaponBox) then
        if exports.ox_target and exports.ox_target.removeLocalEntity then
            exports.ox_target:removeLocalEntity(weaponBox)
        end
        DeleteEntity(weaponBox)
        weaponBox = nil
    end
end)

RegisterNetEvent('jomidar-ammorobbery:cl:start')
AddEventHandler('jomidar-ammorobbery:cl:start', function()
    IsNightClient(function(ok)
        if not ok then
            Notify('~r~Disponible entre 18h00 et 06h00')
            return
        end
        ESX.TriggerServerCallback('jomidar-ammorobbery:sv:GetCops', function(cops)
            ESX.TriggerServerCallback('jomidar-ammorobbery:sv:coolc', function(isCooldown)
                if not isCooldown then
                    if cops >= cfg_containers.CopAmount then
                        TriggerServerEvent('jomidar-ammorobbery:sv:coolout')
                        TriggerServerEvent('jomidar-ammorobbery:sv:ClearSync')
                        SetupContainers()

                        local coords = GetEntityCoords(PlayerPedId())
                        local streetname = GetStreetNameFromHashKey(GetStreetNameAtCoord(coords.x, coords.y, coords.z))
                        if GetDistanceBetweenCoords(GetEntityCoords(PlayerPedId()), 755.57, 4899.1, 0, true) <= 3000 then
                            TriggerServerEvent("police:appel", coords, "Braquage de container vers " ..streetname.. " !", "sheriff")
                        else
                            TriggerServerEvent("police:appel", coords, "Braquage de container vers " ..streetname.. " !", "police")
                        end
                    else
                        Notify('~r~Pas assez de policiers en service')
                    end
                else
                    Notify('~r~Braquage déjà effectué dans les dernières '..cfg_containers.Cooldown..' minutes')
                end
            end)
        end)
    end)
end)

function SetupContainers()
    local site = cfg_containers.Sites[math.random(1, #cfg_containers.Sites)]
    cfg_containers['containers'], siteCenter = buildContainersForSite(site)
    if DoesBlipExist(containersBlip) then
        RemoveBlip(containersBlip)
    end
    containersBlip = AddBlipForCoord(siteCenter.x, siteCenter.y, siteCenter.z)
    SetBlipSprite(containersBlip, 677)
    SetBlipColour(containersBlip, 1)
    SetBlipScale(containersBlip, 0.7)
    SetBlipRoute(containersBlip, true)
    SetBlipRouteColour(containersBlip, 1)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString('Containers')
    EndTextCommandSetBlipName(containersBlip)
    Notify('~r~Allez chercher les containers marqués sur votre GPS')
    local playerPed = PlayerPedId()
    while #(GetEntityCoords(playerPed) - siteCenter) > 100.0 do
        Wait(1000)
    end
    rndContainer = math.random(1, #cfg_containers['containers'])
    if rndContainer == 1 then
        Notify('~r~Trouvez le container S8B5')
    elseif rndContainer == 2 then
        Notify('~r~Trouvez le container 8E7T')
    elseif rndContainer == 3 then
        Notify('~r~Trouvez le container S92H')
    elseif rndContainer == 4 then
        Notify('~r~Trouvez le container 9C0B')
    elseif rndContainer == 5 then
        Notify('~r~Trouvez le container B09W')
    else
        Notify('~r~Trouvez le container 0B06')
    end
    for k, v in pairs(cfg_containers['containers']) do
        loadModel(v.containerModel)
        Wait(100)
        containers[k] = CreateObject(GetHashKey(v.containerModel), v.pos, true, true, false)
        RegisterNetEntity(containers[k])
        PlaceObjectOnGroundProperly(containers[k])
        SetEntityHeading(containers[k], v.heading)
        FreezeEntityPosition(containers[k], true)
        Wait(math.random(100, 500))
        collisions[k] = CreateObject(GetHashKey('prop_ld_container'), v.pos, true, true, false)
        RegisterNetEntity(collisions[k])
        PlaceObjectOnGroundProperly(collisions[k])
        SetEntityHeading(collisions[k], v.heading)
        SetEntityVisible(collisions[k], false)
        FreezeEntityPosition(collisions[k], true)
        Wait(math.random(100, 500))
        locks[k] = CreateObject(GetHashKey('tr_prop_tr_lock_01a'), v.lock.pos, true, true, false)
        RegisterNetEntity(locks[k])
        PlaceObjectOnGroundProperly(locks[k])
        SetEntityHeading(locks[k], v.heading)
        FreezeEntityPosition(locks[k], true)
        zoneIds[k] = exports.ox_target:addSphereZone({
            coords = v.target,
            radius = 1.0,
            debug = false,
            options = {
                {
                    name = 'opencontainer_'..k,
                    icon = 'fas fa-user-secret',
                    label = 'Ouvrir le container',
                    onSelect = function()
                        if not cfg_containers['containers'][k]['lock']['taken'] then
                            OpenContainer(k)
                        else
                            Notify("Déjà ouvert")
                        end
                    end
                }
            }
        })
    end
    weaponBox = CreateObject(GetHashKey("ex_prop_crate_ammo_sc"), vector3(cfg_containers['containers'][rndContainer].box.x, cfg_containers['containers'][rndContainer].box.y, cfg_containers['containers'][rndContainer].box.z), true, true, false)
    RegisterNetEntity(weaponBox)
    PlaceObjectOnGroundProperly(weaponBox)
    SetEntityHeading(weaponBox, cfg_containers['containers'][rndContainer].box.w)
    FreezeEntityPosition(weaponBox, true)
    TriggerServerEvent("jomidar-ammorobbery:sv:synctarget")
    CreateThread(function()
        Wait(5 * 60 * 1000)
        -- clear all spawned objects
        for i = 1, #cfg_containers['containers'] do
            DeleteEntity(containers[i])
            DeleteEntity(locks[i])
            DeleteEntity(collisions[i])
            if zoneIds[i] then
                exports.ox_target:removeZone(zoneIds[i])
                zoneIds[i] = nil
            end
            cfg_containers['containers'][i]['lock']['taken'] = false
            DeleteEntity(clientContainer[i])
            DeleteEntity(clientLock[i])
        end
        DeleteEntity(weaponBox)
    end)
end

function OpenContainer(index)
    -- Progress(11500, "Opening the container...", function() end)
    local coords = cfg_containers['containers'][index].pos
    TriggerServerEvent("sJobs.alerteCitoyens", coords, "Un container a été cambriolé", "sheriff")
    TriggerServerEvent("sJobs.alerteCitoyens", coords, "Un container a été cambriolé", "police")

    local ped = PlayerPedId()
    local sceneObject = containers[index]
    local lockObject = locks[index]
    if not (sceneObject and DoesEntityExist(sceneObject)) then
        Notify("Container introuvable")
        return
    end
    if not (lockObject and DoesEntityExist(lockObject)) then
        Notify("Serrure introuvable")
        return
    end

    local place = GetOffsetFromEntityInWorldCoords(sceneObject, 0.0, -1.0, 0.0)
    SetEntityCoordsNoOffset(ped, place.x, place.y, place.z)
    SetEntityHeading(ped, GetEntityHeading(sceneObject))

    local animDict = 'anim@scripted@player@mission@tunf_train_ig1_container_p1@male@'
    loadAnimDict(animDict)
    loadPtfxAsset('scr_tn_tr')

    TriggerServerEvent('jomidar-ammorobbery:sv:lockSync', index)

    for i = 1, #ContainerAnimation['objects'] do
        loadModel(ContainerAnimation['objects'][i])
    end
    ContainerAnimation['sceneObjects'][1] = CreateObject(GetHashKey(ContainerAnimation['objects'][1]), place, true, true, false)
    ContainerAnimation['sceneObjects'][2] = CreateObject(GetHashKey(ContainerAnimation['objects'][2]), place, true, true, false)

    local scene = NetworkCreateSynchronisedScene(GetEntityCoords(sceneObject), GetEntityRotation(sceneObject), 2, true, false, 1065353216, 0, 1065353216)
    NetworkAddPedToSynchronisedScene(ped, scene, animDict, ContainerAnimation['animations'][1][1], 4.0, -4.0, 1033, 0, 1000.0, 0)
    NetworkAddEntityToSynchronisedScene(sceneObject, scene, animDict, ContainerAnimation['animations'][1][2], 1.0, -1.0, 1148846080)
    NetworkAddEntityToSynchronisedScene(lockObject, scene, animDict, ContainerAnimation['animations'][1][3], 1.0, -1.0, 1148846080)
    NetworkAddEntityToSynchronisedScene(ContainerAnimation['sceneObjects'][1], scene, animDict, ContainerAnimation['animations'][1][4], 1.0, -1.0, 1148846080)
    NetworkAddEntityToSynchronisedScene(ContainerAnimation['sceneObjects'][2], scene, animDict, ContainerAnimation['animations'][1][5], 1.0, -1.0, 1148846080)

    NetworkStartSynchronisedScene(scene)
    Wait(4000)
    UseParticleFxAssetNextCall('scr_tn_tr')
    local sparks = StartParticleFxLoopedOnEntity("scr_tn_tr_angle_grinder_sparks", ContainerAnimation['sceneObjects'][1], 0.0, 0.25, 0.0, 0.0, 0.0, 0.0, 1.0, false, false, false, 1065353216, 1065353216, 1065353216, 1)
    Wait(1000)
    StopParticleFxLooped(sparks, 1)

    local ad = GetAnimDuration(animDict, 'action')
    if ad and ad > 0 then
        Wait(math.max(0, math.floor(ad * 1000 - 5000)))
    end

    TriggerServerEvent('jomidar-ammorobbery:sv:containerSync', GetEntityCoords(sceneObject), GetEntityRotation(sceneObject), index)
    TriggerServerEvent('jomidar-ammorobbery:sv:objectSync', NetworkGetNetworkIdFromEntity(sceneObject))
    TriggerServerEvent('jomidar-ammorobbery:sv:objectSync', NetworkGetNetworkIdFromEntity(lockObject))

    DeleteObject(ContainerAnimation['sceneObjects'][1])
    DeleteObject(ContainerAnimation['sceneObjects'][2])
    ClearPedTasks(ped)

    if rndContainer == index then
        SpawnGuards(index)
        RemoveBlip(containersBlip)
    end
end

local function groundAt(v)
    local found, z = GetGroundZFor_3dCoord(v.x, v.y, v.z + 50.0, true)
    if found then return vector3(v.x, v.y, z) end
    return v
end

function SpawnGuards(containerIndex)
    for i = #guardPeds, 1, -1 do
        if DoesEntityExist(guardPeds[i].ped) then
            RemoveBlip(guardPeds[i].blip)
            DeleteEntity(guardPeds[i].ped)
        end
        table.remove(guardPeds, i)
    end
    local base = cfg_containers['containers'][containerIndex]
    if not base then return end
    local pos = base.pos
    local hd = base.heading
    for _, off in ipairs(cfg_containers.GuardOffsets) do
        local w = add(pos, rot(hd, off.pos))
        w = groundAt(w)
        local model = GetHashKey('s_m_y_blackops_01')
        RequestModel(model)
        while not HasModelLoaded(model) do
            Wait(1)
        end
        local ped = CreatePed(4, model, w.x, w.y, w.z, (hd + (off.h or 0.0)) % 360.0, true, true)
        RegisterNetEntity(ped)
        GiveWeaponToPed(ped, GetHashKey("WEAPON_ASSAULTRIFLE"), 250, false, true)
        SetEntityAsMissionEntity(ped, true, true)
        SetPedCombatAttributes(ped, 46, true)
        SetPedFleeAttributes(ped, 0, false)
        SetPedCombatAbility(ped, 2)
        SetPedCombatRange(ped, 2)
        SetPedCombatMovement(ped, 2)
        SetPedRelationshipGroupHash(ped, GetHashKey("HATES_PLAYER"))
        TaskCombatPed(ped, PlayerPedId(), 0, 16)
        local blip = AddBlipForEntity(ped)
        SetBlipAsFriendly(blip, false)
        table.insert(guardPeds, { ped = ped, blip = blip })
    end
end

Citizen.CreateThread(function()
    AddRelationshipGroup("GUARDS")
    AddRelationshipGroup("PLAYER")
    SetRelationshipBetweenGroups(5, GetHashKey("GUARDS"), GetHashKey("PLAYER"))
    SetRelationshipBetweenGroups(5, GetHashKey("PLAYER"), GetHashKey("GUARDS"))
end)

Citizen.CreateThread(function()
    while true do
        Wait(1000)
        for i = #guardPeds, 1, -1 do
            if IsPedDeadOrDying(guardPeds[i].ped, true) then
                RemoveBlip(guardPeds[i].blip)
                table.remove(guardPeds, i)
            end
        end
    end
end)

RegisterNetEvent('jomidar-ammorobbery:cl:containerSync')
AddEventHandler('jomidar-ammorobbery:cl:containerSync', function(coords, rotation, index)
    local animDict = 'anim@scripted@player@mission@tunf_train_ig1_container_p1@male@'
    loadAnimDict(animDict)
    clientContainer[index] = CreateObject(GetHashKey(cfg_containers['containers'][index].containerModel), coords, 0, 0, 0)
    clientLock[index] = CreateObject(GetHashKey('tr_prop_tr_lock_01a'), coords, 0, 0, 0)
    local clientScene = CreateSynchronizedScene(coords, rotation, 2, true, false, 1065353216, 0, 1065353216)
    PlaySynchronizedEntityAnim(clientContainer[index], clientScene, ContainerAnimation['animations'][1][2], animDict, 1.0, -1.0, 0, 1148846080)
    ForceEntityAiAndAnimationUpdate(clientContainer[index])
    PlaySynchronizedEntityAnim(clientLock[index], clientScene, ContainerAnimation['animations'][1][3], animDict, 1.0, -1.0, 0, 1148846080)
    ForceEntityAiAndAnimationUpdate(clientLock[index])
    SetSynchronizedScenePhase(clientScene, 0.99)
    SetEntityCollision(clientContainer[index], false, true)
    FreezeEntityPosition(clientContainer[index], true)
end)

RegisterNetEvent('jomidar-ammorobbery:cl:lockSync')
AddEventHandler('jomidar-ammorobbery:cl:lockSync', function(index)
    cfg_containers['containers'][index]['lock']['taken'] = true
end)

RegisterNetEvent('jomidar-ammorobbery:cl:objectSync')
AddEventHandler('jomidar-ammorobbery:cl:objectSync', function(e)
    local entity = NetworkGetEntityFromNetworkId(e)
    DeleteEntity(entity)
    DeleteObject(entity)
end)

RegisterNetEvent('jomidar-ammorobbery:cl:targetsync')
AddEventHandler('jomidar-ammorobbery:cl:targetsync', function()
    if weaponBox and DoesEntityExist(weaponBox) then
        exports.ox_target:addLocalEntity(weaponBox, {
            {
                name = 'open_crate',
                icon = 'fas fa-user-secret',
                label = 'Ouvrir la caisse',
                distance = 1.4,
                onSelect = function()
                    openCrate()
                end
            }
        })
    end
end)

function openCrate()
  TriggerServerEvent('Jommidar-ammorobbery:AddItem')
end

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for i = 1, #cfg_containers['containers'] do
            DeleteEntity(containers[i])
            DeleteEntity(locks[i])
            DeleteEntity(collisions[i])
            if zoneIds[i] then
                exports.ox_target:removeZone(zoneIds[i])
                zoneIds[i] = nil
            end
            cfg_containers['containers'][i]['lock']['taken'] = false
            DeleteEntity(clientContainer[i])
            DeleteEntity(clientLock[i])
        end
        if weaponBox and DoesEntityExist(weaponBox) then
            if exports.ox_target and exports.ox_target.removeLocalEntity then
                exports.ox_target:removeLocalEntity(weaponBox)
            end
            DeleteEntity(weaponBox)
            weaponBox = nil
        end
    end
end)