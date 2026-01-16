ESX = nil
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getShtozaredObjtozect', function(o) ESX = o end)
        Citizen.Wait(0)
    end
end)

local zones = {}
local capBlips = {}
local lastInsideKey = nil

local function dist(a,b) return #(a-b) end
local function insideZone(p,z) return dist(p, vector3(z.x,z.y,z.z)) <= z.radius end
local function help(txt)
    BeginTextCommandDisplayHelp("STRING")
    AddTextComponentSubstringPlayerName(txt)
    EndTextCommandDisplayHelp(0, false, false, 1000)
end

local function _isOpenWindow(fromH, toH, h)
    if fromH == toH then return true end
    if fromH < toH then return h >= fromH and h < toH end
    return (h >= fromH) or (h < toH)
end

local function _currentHour()
    return tonumber(os.date("*t").hour) or 0 -- heure IRL côté client
end

local function isOpenNowFor(z)
    return z and z.open_now == true
end

local function setBlipVisible(b, visible)
    if not b then return end
    if b.icon and DoesBlipExist(b.icon) then SetBlipAlpha(b.icon, visible and 255 or 0) end
    if b.radius and DoesBlipExist(b.radius) then SetBlipAlpha(b.radius, visible and 100 or 0) end
end

local function _blipTextForZone(z)
    local base = z.name or z.key
    if z.owner_gang_name and z.owner_gang_name ~= "" then
        return base .. " • Zone: " .. z.owner_gang_name
    end
    return base
end

local capBlips = {} -- capBlips[zoneKey] = { icon=blipId, radius=blipId }

local BLIP_SPRITES = {
    skull = 84,   -- icône deathmatch (skull)
    flag  = 143,  -- icône drapeau
}

local function clearCapBlips()
    for _, b in pairs(capBlips) do
        if b.icon and DoesBlipExist(b.icon)   then RemoveBlip(b.icon) end
        if b.radius and DoesBlipExist(b.radius) then RemoveBlip(b.radius) end
    end
    capBlips = {}
end

local function createCapForZone(z)
    local style = (z.blip or CAPTURE_BLIP_STYLE or 'skull')
    local sprite = BLIP_SPRITES[style] or BLIP_SPRITES.skull

    -- blip centre
    local ic = AddBlipForCoord(z.x, z.y, z.z)
    SetBlipSprite(ic, sprite)
    SetBlipColour(ic, 1)
    SetBlipScale(ic, 0.85)
    SetBlipAsShortRange(ic, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(_blipTextForZone(z))
    EndTextCommandSetBlipName(ic)

    local r = AddBlipForRadius(z.x, z.y, z.z, 85.0)
    SetBlipColour(r, 1)
    SetBlipAlpha(r, 100)

    return { icon = ic, radius = r }
end

local function updateCapBlipLabel(zoneKey, ownerName)
    local b = capBlips[zoneKey]
    if not b or not b.icon or not DoesBlipExist(b.icon) then return end
    local zr = nil
    for _, z in ipairs(zones) do
        if z.key == zoneKey then
            zr = z
            break
        end
    end
    if not zr then return end
    zr.owner_gang_name = ownerName or ""
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString(_blipTextForZone(zr))
    EndTextCommandSetBlipName(b.icon)
end

local function rebuildCapBlips()
    clearCapBlips()
    for _, z in ipairs(zones) do
        capBlips[z.key] = createCapForZone(z)
    end
end

RegisterNetEvent("capture:window", function(states)
    if not states then return end
    for i=1,#zones do
        local z = zones[i]
        if states[z.key] ~= nil then
            z.open_now = states[z.key]
            if capBlips[z.key] then
                setBlipVisible(capBlips[z.key], z.open_now)
            end
        end
    end
end)

CreateThread(function()
    local lastVis = {}
    while true do
        Wait(5000)
        for _, z in ipairs(zones) do
            if not capBlips[z.key] then
                capBlips[z.key] = createCapForZone(z)
            end
            local vis = isOpenNowFor(z)
            if lastVis[z.key] ~= vis then
                setBlipVisible(capBlips[z.key], vis)
                lastVis[z.key] = vis
            end
        end
    end
end)

local function _fmt_mmss(ms)
    local s = math.floor(ms/1000)
    if s < 0 then s = 0 end
    local m = math.floor(s/60)
    local r = s % 60
    return string.format("%02d:%02d", m, r)
end

local function _measure(txt, scale, font)
    SetTextFont(font)
    SetTextScale(scale, scale)
    BeginTextCommandWidth("STRING")
    AddTextComponentString(txt)
    local w = EndTextCommandGetWidth(font)
    local h = GetTextScaleHeight(scale, font)
    return w, h
end

local function _findZoneLabel(key)
    for _,z in ipairs(zones or {}) do
        if z.key == key then
            return z.name or z.key
        end
    end
    return key
end

local CAPTUREHUD = {active=false, total=0, endAt=0, label="", thread=false, paused=false, pauseLeftMs=0, status=""}

local function CaptureHud_Stop()
    CAPTUREHUD.active = false
    CAPTUREHUD.total = 0
    CAPTUREHUD.endAt = 0
    CAPTUREHUD.label = ""
    CAPTUREHUD.paused = false
    CAPTUREHUD.pauseLeftMs = 0
    CAPTUREHUD.status = ""
end

local function CaptureHud_Start(durationSec, label)
    CAPTUREHUD.active = true
    CAPTUREHUD.total = math.floor((durationSec or 0) * 1000)
    CAPTUREHUD.endAt = GetGameTimer() + CAPTUREHUD.total
    CAPTUREHUD.label = label or ""
    CAPTUREHUD.paused = false
    CAPTUREHUD.pauseLeftMs = 0
    CAPTUREHUD.status = ""
    if CAPTUREHUD.thread then return end
    CAPTUREHUD.thread = true
    CreateThread(function()
        while CAPTUREHUD.active do
            Wait(0)
            local now = GetGameTimer()
            local left = CAPTUREHUD.paused and CAPTUREHUD.pauseLeftMs or (CAPTUREHUD.endAt - now)
            if not CAPTUREHUD.paused and left <= 0 then
                CaptureHud_Stop()
                break
            end
            if left < 0 then left = 0 end
            local pct = (CAPTUREHUD.total > 0) and (left / CAPTUREHUD.total) or 0
            if pct < 0 then pct = 0 end
            if pct > 1 then pct = 1 end
            local baseX = 0.90
            local barY = 0.90
            local w = 0.16
            local h = 0.020
            local leftX = baseX - (w/2.0)
            local timeTxt = _fmt_mmss(left)
            local timeScale = 0.40
            local timeFont = 0
            local timeW, timeH = _measure(timeTxt, timeScale, timeFont)
            local timeTextX = baseX - (timeW/2.0)
            local timeTextY = barY - (h/2.0) - (timeH/2.0) - 0.020
            SetTextFont(timeFont)
            SetTextScale(timeScale, timeScale)
            SetTextColour(255,255,255,255)
            SetTextCentre(false)
            BeginTextCommandDisplayText("STRING")
            AddTextComponentString(timeTxt)
            EndTextCommandDisplayText(timeTextX, timeTextY)
            DrawRect(baseX, barY, w, h, 0,0,0,180)
            local fillW = w * pct
            local fillCenterX = leftX + (fillW/2.0)
            DrawRect(fillCenterX, barY, fillW, h*0.6, 200,40,40,220)
            if CAPTUREHUD.label ~= "" then
                local raidScale = 0.40
                local raidFont = 0
                local raidW, raidH = _measure(CAPTUREHUD.label, raidScale, raidFont)
                local raidTextX = baseX - (raidW/2.0)
                local raidTextY = barY + (h/2.0) + 0.010
                SetTextFont(raidFont)
                SetTextScale(raidScale, raidScale)
                SetTextColour(255,255,255,200)
                SetTextCentre(false)
                BeginTextCommandDisplayText("STRING")
                AddTextComponentString(CAPTUREHUD.label)
                EndTextCommandDisplayText(raidTextX, raidTextY)
            end
            if CAPTUREHUD.status ~= "" then
                local stScale = 0.38
                local stFont = 0
                local stW, stH = _measure(CAPTUREHUD.status, stScale, stFont)
                local stX = baseX - (stW/2.0)
                local stY = barY + (h/2.0) + 0.035
                SetTextFont(stFont)
                SetTextScale(stScale, stScale)
                SetTextColour(255,200,120,220)
                SetTextCentre(false)
                BeginTextCommandDisplayText("STRING")
                AddTextComponentString(CAPTUREHUD.status)
                EndTextCommandDisplayText(stX, stY)
            end
        end
        CAPTUREHUD.thread = false
    end)
end

local function CaptureHud_Pause(leftSec, reason)
    CAPTUREHUD.paused = true
    CAPTUREHUD.pauseLeftMs = math.floor((tonumber(leftSec) or 0) * 1000)
    if CAPTUREHUD.pauseLeftMs <= 0 then
        CAPTUREHUD.pauseLeftMs = math.max(0, CAPTUREHUD.endAt - GetGameTimer())
    end
    CAPTUREHUD.status = reason and ("En pause: "..tostring(reason)) or "En pause"
end

local function CaptureHud_Resume(leftSec)
    local ms = math.floor((tonumber(leftSec) or 0) * 1000)
    if ms <= 0 then ms = CAPTUREHUD.pauseLeftMs end
    CAPTUREHUD.endAt = GetGameTimer() + ms
    CAPTUREHUD.paused = false
    CAPTUREHUD.pauseLeftMs = 0
    CAPTUREHUD.status = ""
end

RegisterNetEvent("capture:state", function(zoneKey, state, gangId, gangName, duration, reason)
    print(("capture:state received: zone=%s state=%s gang=%s (%s) duration=%s reason=%s"):format(
        tostring(zoneKey), tostring(state), tostring(gangName), tostring(gangId), tostring(duration), tostring(reason)
    ))
    if lastInsideKey ~= zoneKey then
        if CAPTUREHUD.active and CAPTUREHUD.zoneKey == zoneKey and (state == "cancel" or state == "captured") then
            CAPTUREHUD.zoneKey = nil
            CaptureHud_Stop()
        end
        return
    end

    if state == "started" then
        local sec = tonumber(duration or 0) or 0
        if sec <= 0 then sec = 10 end
        local label = (_findZoneLabel(zoneKey) or zoneKey) .. " • " .. (gangName or "")
        CAPTUREHUD.zoneKey = zoneKey
        CAPTUREHUD.status = ""
        CaptureHud_Start(sec, label)
        PlaySoundFrontend(-1, "ATM_WINDOW", "HUD_FRONTEND_DEFAULT_SOUNDSET", false)
    elseif state == "paused" then
        CAPTUREHUD.zoneKey = zoneKey
        CaptureHud_Pause(duration, reason)
        PlaySoundFrontend(-1, "CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET", false)
    elseif state == "resumed" then
        CAPTUREHUD.zoneKey = zoneKey
        CaptureHud_Resume(duration)
        PlaySoundFrontend(-1, "CHECKPOINT_AHEAD", "HUD_MINI_GAME_SOUNDSET", false)
    elseif state == "cancel" then
        CAPTUREHUD.zoneKey = nil
        CaptureHud_Stop()
        PlaySoundFrontend(-1, "CHECKPOINT_MISSED", "HUD_MINI_GAME_SOUNDSET", false)
    elseif state == "captured" then
        CAPTUREHUD.zoneKey = nil
        CaptureHud_Stop()
        PlaySoundFrontend(-1, "RACE_PLACED", "HUD_AWARDS", false)
        updateCapBlipLabel(zoneKey, gangName)
    end
end)

RegisterNetEvent("capture:presence", function(zoneKey, data)
    if CAPTUREHUD.active and CAPTUREHUD.zoneKey == zoneKey then
        local orgs = tonumber(data.orgs or 0) or 0
        local att = tonumber(data.attacker or 0) or 0
        local def = tonumber(data.defender or 0) or 0
        CAPTUREHUD.status = ("Orgas: %d • Att: %d • Def: %d"):format(orgs, att, def)
    end
end)

CreateThread(function()
    ESX.TriggerServerCallback("capture:getZones", function(z)
        zones = z
        rebuildCapBlips()
        for i=1,#zones do
            setBlipVisible(capBlips[zones[i].key], isOpenNowFor(zones[i]))
        end
    end)
    local timeout = 0
    while true do
        local interval = 1000
        local p = GetEntityCoords(PlayerPedId())
        local inAny = false
        local currentKey = nil
        for _, z in ipairs(zones) do
            if insideZone(p, z) then
                interval = 0
                currentKey = z.key
                if GetGameTimer() > timeout and not IsPedInAnyVehicle(PlayerPedId(), false) then
                    TriggerServerEvent("capture:hb", z.key)
                    timeout = GetGameTimer() + 1000
                end
                inAny = true
            end
        end
        if inAny then
            if lastInsideKey ~= currentKey then
                if currentKey then
                    if ESX and ESX.ShowNotification then ESX.ShowNotification("~y~Vous entrez dans une zone de capture") else help("~y~Vous entrez dans une zone de capture") end
                end
                lastInsideKey = currentKey
            end
        else
            if lastInsideKey ~= nil then
                if ESX and ESX.ShowNotification then
                    ESX.ShowNotification("~c~Vous sortez de la zone de capture")
                else
                    help("~c~Vous sortez de la zone de capture")
                end
                lastInsideKey = nil
                if CAPTUREHUD.active then
                    CAPTUREHUD.zoneKey = nil
                    CaptureHud_Stop()
                end
            end
        end

        Wait(interval)
    end
end)

CreateThread(function()
    while true do
        local interval = 1000

        for _, z in ipairs(zones) do
            if #(GetEntityCoords(PlayerPedId()) - vector3(z.x, z.y, z.z)) < 500.0 then
                interval = 0
            end
            if isOpenNowFor(z) then
                DrawMarker(1, z.x, z.y, z.z - 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    z.radius*2.0, z.radius*2.0, 1.5, 255, 0, 0, 100, false, true, 2, false, nil, nil, false)
            end
        end

        Wait(interval)
    end
end)

RegisterNetEvent("capture:zonesReload", function()
    ESX.TriggerServerCallback("capture:getZones", function(z)
        zones = z
        rebuildCapBlips()
        for i=1,#zones do
            setBlipVisible(capBlips[zones[i].key], isOpenNowFor(zones[i]))
        end
    end)
end)

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() then
        CaptureHud_Stop()
        clearCapBlips()
    end
end)