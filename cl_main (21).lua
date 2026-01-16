ESX = nil

local currentZone = nil
local currentJob = nil
local zoneStates = {}
local jukeboxMenuOpen = false

local volumeLabels = {}
for i = 0, 20 do
    volumeLabels[#volumeLabels + 1] = (i * 5) .. "%"
end

local volumeIndex = 11

Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getShtozaredObjtozect', function(obj)
            ESX = obj
        end)
        Citizen.Wait(500)
    end

    local data = ESX.GetPlayerData()
    while not data or not data.job do
        Citizen.Wait(100)
        data = ESX.GetPlayerData()
    end

    ESX.PlayerData = data
    currentJob = data.job and data.job.name or nil
end)

RegisterNetEvent('esx:playerLoaded')
AddEventHandler('esx:playerLoaded', function(xPlayer)
    ESX.PlayerData = xPlayer
    currentJob = xPlayer.job and xPlayer.job.name or nil
end)

RegisterNetEvent('esx:affiliateJob')
AddEventHandler('esx:affiliateJob', function(job)
    ESX.PlayerData.job = job
    currentJob = job.name
end)

local function buildSoundId(job, zoneId)
    return "jobmusic_" .. job .. "_" .. zoneId
end

RegisterNetEvent("jobmusic:soundStatus")
AddEventHandler("jobmusic:soundStatus", function(type, job, zoneId, data)
    local id = buildSoundId(job, zoneId)

    if type == "play" then
        if data and data.link and data.position then
            exports.xsound:PlayUrlPos(id, data.link, data.volume or 0.5, data.position, false)
            exports.xsound:Distance(id, data.distance or 40.0)
        end
    elseif type == "stop" then
        if exports.xsound:soundExists(id) then
            exports.xsound:Destroy(id)
        end
    elseif type == "pause" then
        if exports.xsound:soundExists(id) then
            exports.xsound:Pause(id)
        end
    elseif type == "resume" then
        if exports.xsound:soundExists(id) then
            exports.xsound:Resume(id)
        end
    elseif type == "volume" then
        if exports.xsound:soundExists(id) and data and data.volume then
            exports.xsound:setVolume(id, data.volume)
        end
    end
end)

RegisterNetEvent("jobmusic:syncZoneState")
AddEventHandler("jobmusic:syncZoneState", function(job, zoneId, data)
    zoneStates[job] = zoneStates[job] or {}
    if not data then
        zoneStates[job][zoneId] = {
            queue = {},
            current = 0,
            playing = false,
            volume = cfg_jukebox.DefaultVolume or 0.5
        }
    else
        zoneStates[job][zoneId] = data
        if not zoneStates[job][zoneId].volume then
            zoneStates[job][zoneId].volume = cfg_jukebox.DefaultVolume or 0.5
        end
    end
end)

RegisterNetEvent("jobmusic:addTrackResult")
AddEventHandler("jobmusic:addTrackResult", function(success, titleOrMsg)
    if success then
        ESX.ShowNotification("~y~Musique ajoutée : ~s~" .. tostring(titleOrMsg))
    else
        ESX.ShowNotification("~r~Erreur: ~s~" .. tostring(titleOrMsg))
    end
end)

local function getZoneDefinition(job, zoneId)
    if not cfg_jukebox or not cfg_jukebox.JobMusicZones then
        return nil
    end

    if not cfg_jukebox.JobMusicZones[job] then
        return nil
    end

    for _, z in ipairs(cfg_jukebox.JobMusicZones[job]) do
        if z.id == zoneId then
            return z
        end
    end

    return nil
end

local function getCurrentZoneState()
    if not currentJob or not currentZone then
        return nil
    end

    if not zoneStates[currentJob] then
        return nil
    end

    return zoneStates[currentJob][currentZone]
end

local function KeyboardInputJukebox(textEntry, exampleText, maxLength)
    local input = exports["property"]:KeyboardInput(textEntry or "", exampleText or "", maxLength or 180)
    if input and input ~= "" then
        return tostring(input)
    end
    return nil
end

local function getZoneLabel(job, zoneId)
    local z = getZoneDefinition(job, zoneId)
    if not z then
        return "Zone inconnue"
    end
    return z.label
end

OpenJobMusicMenu = function()
    if not currentJob or not currentZone then
        return
    end

    if jukeboxMenuOpen then
        jukeboxMenuOpen = false
        return
    end

    if RMenu['jobmusic'] then
        for name, menu in pairs(RMenu['jobmusic']) do
            RMenu:Delete('jobmusic', name)
        end
    end

    RMenu.Add('jobmusic', 'main', RageUI.CreateMenu("Musique", "Gestion musique job", 1375, 100))
    local menu = RMenu:Get('jobmusic', 'main')
    menu:SetRectangleBanner(255, 220, 0, 140)

    menu.Closed = function()
        jukeboxMenuOpen = false
        if RMenu['jobmusic'] then
            for name, m in pairs(RMenu['jobmusic']) do
                RMenu:Delete('jobmusic', name)
            end
        end
    end

    RageUI.CloseAll()
    jukeboxMenuOpen = true
    RageUI.Visible(menu, true)

    Citizen.CreateThread(function()
        while jukeboxMenuOpen do
            Citizen.Wait(1)

            local zState = getCurrentZoneState()

            RageUI.IsVisible(menu, true, true, true, function()
                RageUI.Separator("Zone: ~y~" .. getZoneLabel(currentJob, currentZone or ""))

                if not zState then
                    RageUI.Separator("Chargement de la file d'attente...")
                    return
                end

                local currentTitle = "Aucune musique"
                if zState.current ~= 0 and zState.queue[zState.current] then
                    currentTitle = zState.queue[zState.current].title
                end

                local vol = zState.volume or 0.5
                local currentIndex = math.floor(vol * 20.0 + 0.5) + 1

                if currentIndex < 1 then
                    currentIndex = 1
                elseif currentIndex > #volumeLabels then
                    currentIndex = #volumeLabels
                end

                if not volumeIndex then
                    volumeIndex = currentIndex
                end

                RageUI.List("Volume", volumeLabels or {"…"}, volumeIndex, "Volume de la musique de la zone", {}, true,
                    function(Hovered, Active, Selected, Index)
                        volumeIndex = Index
                        if Selected then
                            local newVol = (volumeIndex - 1) / 20.0
                            TriggerServerEvent("jobmusic:setVolume", currentZone, newVol)
                        end
                    end
                )

                RageUI.Line()

                RageUI.ButtonWithStyle("Ajouter une musique (YouTube)", nil, {RightLabel = "➕"}, true, function(Hovered, Active, Selected)
                    if Selected then
                        local link = KeyboardInputJukebox("Lien YouTube", "", 180)
                        if link and link ~= "" then
                            TriggerServerEvent("jobmusic:addTrack", currentZone, link)
                        end
                    end
                end)

                local playIcon = zState.playing and "⏸️" or "▶️"
                RageUI.ButtonWithStyle("Play / Pause", nil, {RightLabel = playIcon}, true, function(Hovered, Active, Selected)
                    if Selected then
                        if zState.playing then
                            TriggerServerEvent("jobmusic:pause", currentZone)
                        else
                            TriggerServerEvent("jobmusic:resume", currentZone)
                        end
                    end
                end)

                RageUI.ButtonWithStyle("Stop", nil, {RightLabel = "⏹️"}, true, function(Hovered, Active, Selected)
                    if Selected then
                        TriggerServerEvent("jobmusic:stop", currentZone)
                    end
                end)

                RageUI.ButtonWithStyle("Musique suivante", nil, {RightLabel = "⏭️"}, true, function(Hovered, Active, Selected)
                    if Selected then
                        TriggerServerEvent("jobmusic:next", currentZone)
                    end
                end)

                RageUI.Line()
                RageUI.Separator("File d'attente")

                if #zState.queue == 0 then
                    RageUI.Separator("~c~Aucune musique en file.")
                else
                    for i, track in ipairs(zState.queue) do
                        local lbl = track.title or "Sans titre"
                        local right = ""

                        if i == zState.current then
                            if zState.playing then
                                right = "~g~Lecture"
                            else
                                right = "~o~En pause"
                            end
                        end

                        RageUI.ButtonWithStyle(i .. ". " .. lbl, nil, {RightLabel = right}, true, function(Hovered, Active, Selected)
                            if Selected then
                                TriggerServerEvent("jobmusic:removeTrack", currentZone, i)
                            end
                        end)
                    end
                end
            end)

            if not RageUI.Visible(menu) then
                jukeboxMenuOpen = false
            end
        end
    end)
end

Citizen.CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local newZone = nil
        local nearAny = false
        local job = currentJob

        if job and cfg_jukebox and cfg_jukebox.JobMusicZones and cfg_jukebox.JobMusicZones[job] then
            for _, z in ipairs(cfg_jukebox.JobMusicZones[job]) do
                local dist = #(pos - z.center)
                if dist <= z.radius then
                    newZone = z.id
                    nearAny = true
                    break
                end
            end
        end

        if newZone ~= currentZone then
            currentZone = newZone
            if currentZone then
                TriggerServerEvent("jobmusic:requestZoneState", currentZone)
            end
        end

        if nearAny then
            Citizen.Wait(cfg_jukebox.ZoneCheckIntervalMs or 500)
        else
            Citizen.Wait(1000)
        end
    end
end)

Citizen.CreateThread(function()
    while true do
        local waitTime = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)
        local job = currentJob

        if job and cfg_jukebox and cfg_jukebox.JobMusicZones and cfg_jukebox.JobMusicZones[job] then
            for _, z in ipairs(cfg_jukebox.JobMusicZones[job]) do
                local dist = #(pos - z.center)
                if dist <= (z.radius + 5.0) then
                    waitTime = 0
                    DrawMarker(25, z.center.x, z.center.y, z.center.z - 0.98, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.7, 0.7, 0.4, 255, 220, 0, 180, false, false, 2, false, nil, nil, false)

                    if dist <= 2.5 then
                        ESX.ShowHelpNotification("Appuyez sur ~y~[E]~s~ pour gérer la musique ~y~(" .. z.label .. ")")
                        if IsControlJustPressed(0, cfg_jukebox.MenuKey or 38) and not jukeboxMenuOpen then
                            currentZone = z.id
                            TriggerServerEvent("jobmusic:requestZoneState", currentZone)
                            Citizen.Wait(200)
                            OpenJobMusicMenu()
                        end
                    end
                end
            end
        end

        Citizen.Wait(waitTime)
    end
end)