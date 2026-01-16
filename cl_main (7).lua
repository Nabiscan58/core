ESX = nil
Citizen.CreateThread(function()
    while ESX == nil do
        TriggerEvent('esx:getShtozaredObjtozect', function(obj) ESX = obj end)
        Citizen.Wait(0)
    end
end)

zUtils = {}

zUtils.CreateNamedRenderTargetForModel = function(name, model)
    local handle = 0
    if not IsNamedRendertargetRegistered(name) then
        RegisterNamedRendertarget(name, 0)
    end
    if not IsNamedRendertargetLinked(model) then
        LinkNamedRendertarget(model)
    end
    if IsNamedRendertargetRegistered(name) then
        handle = GetNamedRendertargetRenderId(name)
    end
    return handle
end

function zUtils.RequestAnimDict(animDict, cb)
    if not HasAnimDictLoaded(animDict) then
        RequestAnimDict(animDict)
        while not HasAnimDictLoaded(animDict) do
            Citizen.Wait(1)
        end
    end
    if cb ~= nil then
        cb()
    end
end

function zUtils.RequestModel(modelHash, cb)
    modelHash = (type(modelHash) == 'number' and modelHash or GetHashKey(modelHash))
    if not IsModelValid(modelHash) then return end
    if not HasModelLoaded(modelHash) then
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Citizen.Wait(1000)
        end
    end
    if cb ~= nil then
        cb()
    end
end

zUtils.ShowHelpNotification = function(msg)
    AddTextEntry("HELPNOTIFICATION_TEXT", msg)
    BeginTextCommandDisplayHelp("HELPNOTIFICATION_TEXT")
    EndTextCommandDisplayHelp(0, false, true, -1)
end

local function DrawText3D(x, y, z, text, scale)
    local on, sx, sy = World3dToScreen2d(x, y, z)
    if not on then return end
    local cam = GetGameplayCamCoords()
    local dist = #(vector3(x, y, z) - cam)
    local s = (scale or 0.35) * (1.0 / dist) * 2.0
    SetTextScale(0.0, s)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextCentre(true)
    SetTextColour(255, 255, 255, 215)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(sx, sy)
end

AXEOFFURY = {
    ["scaleform"] = {["meter"] = nil, ["screen"] = nil},
    ["target"] = {["bar"] = nil, ["screen"] = nil},
    ["currentRender"] = nil,
    ["scene"] = nil,
    ["sex"] = "male",
    ["currentDict"] = "nothing",
    ["score"] = 1.5,
    ["alreadyPlaying"] = false,
    ["focus"] = false,
    ["machines"] = {
        {
            model = GetHashKey('sum_prop_arcade_strength_01a'),
            coords = vector3(-303.27487182617, -881.60943603516, 30.080614089966),
            heading = -13.0
        },
        {
            model = GetHashKey('sum_prop_arcade_strength_01a'),
            coords = vector3(236.53143310547, -890.32110595703, 28.535614013672),
            heading = -100.0
        },
    },
    ["items"] = {
        {model = GetHashKey('sum_prop_arcade_strength_ham_01a'), offset = vector3(0.005, -0.2, 0.985), rotation = vector3(0.0, 180.0, 0.0)},
        {model = GetHashKey('sum_prop_arcade_str_bar_01a'), offset = vector3(0.0, 0.0, 0.001)},
        {model = GetHashKey('sum_prop_arcade_str_lighton'), offset = vector3(0.001, 0.0, 0.0)},
        {model = GetHashKey('sum_prop_arcade_str_lightoff'), offset = vector3(0.0, 0.001, 0.0)}
    },
    ["lb"] = {data = nil, expire = 0, ttl = 15}
}

AXEOFFURY.DrawOnMachine = function(id)
    AXEOFFURY["target"]["bar"] = zUtils.CreateNamedRenderTargetForModel('arc_strenght_02a', 'sum_prop_arcade_str_bar_01a')
    AXEOFFURY["target"]["screen"] = zUtils.CreateNamedRenderTargetForModel('arc_strenght_01a', 'sum_prop_arcade_strength_01a')
    AXEOFFURY["currentRender"] = GetDefaultScriptRendertargetRenderId()
    while not RequestScriptAudioBank('DLC_SUM20/sum20_Arcade_General', 0) do
        Citizen.Wait(0)
    end
    AXEOFFURY.ScaleFormScreenInitAxeOfFury()
    AXEOFFURY.ScaleFormMeterInitAxeOfFury()
    Citizen.CreateThread(function()
        while DoesEntityExist(AXEOFFURY["machines"][id].entity) do
            local interval = 1000
            if #(GetEntityCoords(PlayerPedId()) - AXEOFFURY["machines"][id].coords) < 10.0 then
                interval = 0
            end
            SetTextRenderId(AXEOFFURY["target"]["screen"])
            SetScriptGfxDrawOrder(4)
            SetScriptGfxDrawBehindPausemenu(true)
            DrawInteractiveSprite('ArcadeUI_Axe_of_Fury', 'SCORE_DISPLAY_AXE_OF_FURY', 0.5, 0.5, 1.0, 1.0, 0.0, 255, 255, 255, 255)
            DrawScaleformMovie(AXEOFFURY["scaleform"]["screen"], 0.4, 0.375, 0.525, 0.575, 255, 255, 255, 255, 0)
            SetTextRenderId(AXEOFFURY["currentRender"])
            SetTextRenderId(AXEOFFURY["target"]["bar"])
            SetScriptGfxDrawOrder(4)
            SetScriptGfxDrawBehindPausemenu(true)
            DrawRect(0.5, AXEOFFURY["score"], 1.0, 1.0, 255, 0, 0, 255, false)
            ResetScriptGfxAlign()
            SetTextRenderId(AXEOFFURY["currentRender"])
            Citizen.Wait(interval)
        end
    end)
    ESX.TriggerServerCallback("axeoffury:getHighScore", function(highScore)
        if highScore then
            AXEOFFURY.SetHighScore(highScore)
        end
    end)
end

AXEOFFURY.RemoveAxeOfFuryMachineItems = function(id)
    for _, entity in pairs(AXEOFFURY["machines"][id].Items or {}) do
        DeleteEntity(entity)
    end
    AXEOFFURY.AxeOfFuryScreensDestroy()
end

AXEOFFURY.AxeOfFuryScreensDestroy = function()
    SetScaleformMovieAsNoLongerNeeded(AXEOFFURY["scaleform"]["screen"])
    SetScaleformMovieAsNoLongerNeeded(AXEOFFURY["scaleform"]["meter"])
    ReleaseNamedRendertarget(AXEOFFURY["target"]["bar"])
    ReleaseNamedRendertarget(AXEOFFURY["target"]["screen"])
    ReleaseNamedRendertarget(AXEOFFURY["currentRender"])
    ReleaseScriptAudioBank('DLC_SUM20/sum20_Arcade_General')
    SetStreamedTextureDictAsNoLongerNeeded('ArcadeUI_Axe_of_Fury')
    RemoveAnimDict(AXEOFFURY["currentDict"])
end

AXEOFFURY.ShowScale = function()
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'SHOW')
    EndScaleformMovieMethod()
end

AXEOFFURY.SetScreenPosition = function(param1, parma2)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["screen"], 'SET_SCREEN_POSITION')
    ScaleformMovieMethodAddParamFloat(param1)
    ScaleformMovieMethodAddParamFloat(parma2)
    EndScaleformMovieMethod()
end

AXEOFFURY.ScaleFormScreenInitAxeOfFury = function()
    RequestStreamedTextureDict('ArcadeUI_Axe_of_Fury', false)
    AXEOFFURY["scaleform"]["screen"] = RequestScaleformMovie('STRENGTH_TEST_SCORE')
    while not HasScaleformMovieLoaded(AXEOFFURY["scaleform"]["screen"]) do
        Citizen.Wait(0)
    end
end

AXEOFFURY.SetTextRenderScreen2 = function()
    local strenghtArc2 = GetNamedRendertargetRenderId('arc_strenght_01a')
    SetTextRenderId(strenghtArc2)
    SetScriptGfxDrawOrder(4)
    SetScriptGfxDrawBehindPausemenu(true)
    DrawInteractiveSprite('ArcadeUI_Axe_of_Fury', 'SCORE_DISPLAY_AXE_OF_FURY', 0.5, 0.5, 1.0, 1.0, 0.0, 255, 255, 255, 255)
    DrawScaleformMovie(AXEOFFURY["scaleform"]["screen"], 0.4, 0.375, 0.525, 0.575, 255, 255, 255, 255, 0)
    SetTextRenderId(GetDefaultScriptRendertargetRenderId())
end

AXEOFFURY.SetHighScore = function(value1)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["screen"], 'SET_INSTANT_HIGH_SCORE')
    ScaleformMovieMethodAddParamInt(math.floor(value1))
    EndScaleformMovieMethod()
end

AXEOFFURY.SetScore = function(time, countUpDuration, holdDuration, countDownDuration)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["screen"], 'SET_SCORE')
    ScaleformMovieMethodAddParamInt(math.floor(time))
    ScaleformMovieMethodAddParamFloat(countUpDuration)
    ScaleformMovieMethodAddParamFloat(holdDuration)
    ScaleformMovieMethodAddParamFloat(countDownDuration)
    EndScaleformMovieMethod()
end

AXEOFFURY.PlayAxeFury = function(id)
    AXEOFFURY.AxeOfFurySetGender()
    local arcadeProp = AXEOFFURY["machines"][id].entity
    local arcadePropCoords = GetEntityCoords(arcadeProp)
    local arcadePropHeading = GetEntityHeading(arcadeProp)
    local barHighScore = 1.5
    local scoreMultiplier = 0.0
    local hammerHitSound = 'Hit_00'
    local screenScore = 0
    local animationResult = 'RESULT_BAD'
    local arcadePropHammer = AXEOFFURY["machines"][id].Items[1]
    local hammerCoord = GetEntityCoords(arcadePropHammer)
    local hammerRotation = GetEntityRotation(arcadePropHammer)
    local arcadeProplight  = AXEOFFURY["machines"][id].Items[2]
    local lightCoord = GetEntityCoords(arcadeProplight)
    local taskTransitionResult = 'BadResult'
    local soundResult = 'Result_00'
    local soundStage = 'Stage_07'
    AXEOFFURY["currentDict"] = AXEOFFURY["sex"] == 'male' and 'ANIM_HEIST@ARCADE@STRENGTH@MALE@' or 'ANIM_HEIST@ARCADE@STRENGTH@FEMALE@'
    zUtils.RequestAnimDict(AXEOFFURY["currentDict"])
    AXEOFFURY.ScaleFormMeterInitAxeOfFury()
    AXEOFFURY.SetTextRenderScreen2()
    Citizen.CreateThread(function()
        while AXEOFFURY["alreadyPlaying"] do
            SetScriptGfxDrawOrder(4)
            SetScriptGfxDrawBehindPausemenu(true)
            DrawScaleformMovieFullscreen(AXEOFFURY["scaleform"]["meter"], 255, 255, 255, 255, 0)
            SetTextRenderId(AXEOFFURY["currentRender"])
            Citizen.Wait(0)
        end
    end)
    AXEOFFURY.ShowScale()
    AXEOFFURY.SetMeterBarLineVisible(true)
    AXEOFFURY.SetButtonVisible(true)
    AXEOFFURY.FlashMeter()
    AXEOFFURY.FlashButton()
    AXEOFFURY.SetMeterBarValue(1.0)
    AXEOFFURY.SetMeterFillValue(0.0)
    AXEOFFURY.SetIsKeyBoardControl(true)
    Citizen.CreateThread(function()
        local meterValue = 0
        local animName = 'enter'
        local startAnimCoords = GetAnimInitialOffsetPosition(AXEOFFURY["currentDict"], animName, arcadePropCoords.x, arcadePropCoords.y, arcadePropCoords.z, 0.0, 0.0, arcadePropHeading, 0.01, 2)
        local initialRotation = GetAnimInitialOffsetRotation(AXEOFFURY["currentDict"], animName, arcadePropCoords.x, arcadePropCoords.y, arcadePropCoords.z, 0.0, 0.0, arcadePropHeading, 0.01, 2)
        TaskGoStraightToCoord(PlayerPedId(), startAnimCoords.x, startAnimCoords.y, startAnimCoords.z, 1.0, 2000, initialRotation.z, 0.1)
        local timeout = GetGameTimer() + 2000
        while #(GetEntityCoords(PlayerPedId()) - startAnimCoords) > 0.1 and math.floor(GetEntityRotation(PlayerPedId()).z) ~= math.floor(initialRotation.z) and GetGameTimer() < timeout do
            Citizen.Wait(100)
        end
        ClearPedTasks(PlayerPedId())
        TriggerServerEvent('axeoffury:start', arcadePropCoords, id, GetPlayerServerId(PlayerId()))
        AXEOFFURY["scene"] = NetworkCreateSynchronisedScene(arcadePropCoords.x, arcadePropCoords.y, arcadePropCoords.z, 0.0, 0.0, arcadePropHeading, 2, 1, 0, 1.0, 0, 1.0)
        PlayFacialAnim(PlayerPedId(), 'ENTER_FACIAL', AXEOFFURY["currentDict"])
        NetworkAddPedToSynchronisedScene(PlayerPedId(), AXEOFFURY["scene"], AXEOFFURY["currentDict"], animName, 2.0, -2.0, 5, 0, 1000.0, 0)
        NetworkStartSynchronisedScene(AXEOFFURY["scene"])
        Citizen.Wait(3000)
        AXEOFFURY.SetScore(5000, 0.0, 1.0, 5.0)
        AXEOFFURY["focus"] = true
        Citizen.CreateThread(function()
            local meterValue = 0
            while AXEOFFURY["focus"] do
                if IsControlJustPressed(0, 201) then
                    meterValue = meterValue + 0.02
                    scoreMultiplier = meterValue
                    AXEOFFURY.SetMeterFillValue(meterValue)
                    AXEOFFURY.FlashButton()
                    AXEOFFURY.PlaySoundAxeOfFury('Button_Mash_Hit', arcadePropCoords)
                end
                if meterValue >= 1.0 then
                    meterValue = 1.0
                    scoreMultiplier = meterValue
                    AXEOFFURY.FlashMeter()
                    break
                end
                Citizen.Wait(0)
            end
        end)
        AXEOFFURY.PlayAnimationAxeOfFury('STAGE_1_LOOP')
        Citizen.Wait(2000)
        AXEOFFURY.PlayAnimationAxeOfFury('STAGE_2_LOOP')
        Citizen.Wait(2000)
        AXEOFFURY.PlayAnimationAxeOfFury('STAGE_3_LOOP')
        Citizen.Wait(2000)
        AXEOFFURY.PlayAnimationAxeOfFury('STAGE_4_LOOP')
        AXEOFFURY["focus"] = false
        Citizen.Wait(1500)
        AXEOFFURY.SetButtonVisible(false)
        AXEOFFURY.SetMeterBarIconVisible(true)
        AXEOFFURY.PlaySoundAxeOfFury('Bar_Drop', arcadePropCoords)
        Citizen.CreateThread(function()
            local meterValue = 1.0
            while true do
                meterValue = meterValue - 0.01
                AXEOFFURY.SetMeterBarValue(meterValue)
                if IsControlJustPressed(0, 201) then
                    AXEOFFURY.SetMeterBarValue(meterValue)
                    barHighScore, screenScore = AXEOFFURY.CalculateScoreBar(meterValue, scoreMultiplier)
                    hammerHitSound = AXEOFFURY.GetHammerSound(barHighScore)
                    break
                end
                if meterValue <= 0.0 then
                    meterValue = 0.0
                    AXEOFFURY.SetMeterBarValue(meterValue)
                    barHighScore, screenScore = AXEOFFURY.CalculateScoreBar(meterValue, scoreMultiplier)
                    hammerHitSound = AXEOFFURY.GetHammerSound(barHighScore)
                    break
                end
                Citizen.Wait(0)
            end
        end)
        Citizen.Wait(1000)
        animationResult, taskTransitionResult = AXEOFFURY.ReactionScore(screenScore)
        soundStage, soundResult = AXEOFFURY.ScoreSound(screenScore)
        AXEOFFURY.PlayAnimationAxeOfFury(animationResult, 4000)
        Citizen.Wait(1100)
        TriggerServerEvent('axeoffury:updateScore', barHighScore, screenScore, arcadePropCoords, hammerHitSound, soundResult, lightCoord, id, hammerCoord, arcadePropHeading, hammerRotation)
        Citizen.Wait(1000)
        AXEOFFURY.HideMeter()
        Citizen.Wait(2000)
        AXEOFFURY["alreadyPlaying"] = false
    end)
end

AXEOFFURY.PlaySoundAxeOfFury = function(audioName, coords)
    PlaySoundFromCoord(-1, audioName, coords, 'sum20_am_Axe_of_Fury_sounds', true, 15, false)
end

AXEOFFURY.SetTextRenderLine = function()
    SetScriptGfxDrawOrder(4)
    SetScriptGfxDrawBehindPausemenu(true)
    DrawScaleformMovieFullscreen(AXEOFFURY["scaleform"]["meter"], 255, 255, 255, 255, 0)
    SetTextRenderId(GetDefaultScriptRendertargetRenderId())
end

AXEOFFURY.ScaleFormMeterInitAxeOfFury = function()
    AXEOFFURY["scaleform"]["meter"] = RequestScaleformMovie('AXE_OF_FURY')
    while not HasScaleformMovieLoaded(AXEOFFURY["scaleform"]["meter"]) do
        Citizen.Wait(0)
    end
end

AXEOFFURY.CalculateScoreBar = function(meterValue, scoreMultiplier)
    local muscleStatus = 0
    local score = (1.0 - (math.abs(0.5 - meterValue) * 2.0))
    score = score * scoreMultiplier * (0.9 + muscleStatus)
    local scoreBar = (1.5 - score) + 0.05
    local scoreScreen = 1100.0 * score
    return scoreBar, scoreScreen
end

AXEOFFURY.GetHammerSound = function(barHeightScore)
    if barHeightScore <= 0.7 then
        return 'Hit_02'
    end
    if barHeightScore <= 0.9 then
        return 'Hit_01'
    else
        return 'Hit_00'
    end
end

AXEOFFURY.ReactionScore = function(score)
    local animationResult = ""
    local taskTransitionResult = ""
    if score > 825 then
        animationResult = 'RESULT_PERFECT'
        taskTransitionResult = 'PerfectResult'
    end
    if score > 550 and score <= 825 then
        animationResult = 'RESULT_GOOD'
        taskTransitionResult = 'GoodResult'
    end
    if score > 275 and score <= 550 then
        animationResult = 'RESULT_AVERAGE'
        taskTransitionResult = 'AverageResult'
    end
    if score <= 275 then
        animationResult = 'RESULT_BAD'
        taskTransitionResult = 'BadResult'
    end
    return animationResult, taskTransitionResult
end

AXEOFFURY.PlayAnimationAxeOfFury = function(animaion, duration)
    PlayFacialAnim(PlayerPedId(), animaion .. '_FACIAL', AXEOFFURY["currentDict"])
    TaskPlayAnim(PlayerPedId(), AXEOFFURY["currentDict"], animaion, 8.0, -8.0, duration or 2500, 1, 0, false, false, false)
end

AXEOFFURY.ScoreSound = function(score)
    local scorewhatisthat = nil
    local soundStage = nil
    local soundResult = nil
    if score == 1100 then
        scorewhatisthat = 'STRENGTH_SCORE_1000_1100'
        soundStage = 'Stage_00'
        soundResult = 'Result_05'
    end
    if (score >= 1000 and score < 1100) then
        scorewhatisthat = 'STRENGTH_SCORE_1000_1100'
        soundStage = 'Stage_01'
        soundResult = 'Result_04'
    end
    if (score >= 700 and score <= 999) then
        scorewhatisthat = 'STRENGTH_SCORE_700_999'
        soundStage = 'Stage_02'
        soundResult = 'Result_03'
    end
    if (score >= 500 and score <= 699) then
        scorewhatisthat = 'STRENGTH_SCORE_500_699'
        soundStage = 'Stage_03'
        soundResult = 'Result_02'
    end
    if (score >= 300 and score <= 499) then
        scorewhatisthat = 'STRENGTH_SCORE_300_499'
        soundStage = 'Stage_04'
        soundResult = 'Result_01'
    end
    if (score >= 100 and score <= 299) then
        scorewhatisthat = 'STRENGTH_SCORE_100_299'
        soundStage = 'Stage_05'
        soundResult = 'Result_00'
    end
    if (score >= 1 and score <= 99) then
        scorewhatisthat = 'STRENGTH_SCORE_0_99'
        soundStage = 'Stage_06'
        soundResult = 'Result_00'
    else
        scorewhatisthat = 'STRENGTH_SCORE_0'
        soundStage = 'Stage_07'
        soundResult = 'Result_00'
    end
    return soundStage, soundResult
end

AXEOFFURY.LightFlashEnd = function(lightCoord)
    local nbloop = 8
    local light = 'sum_prop_arcade_str_lighton'
    for i = 1, nbloop do
        CreateModelHide(lightCoord, 3.0, light, true)
        Citizen.Wait(200)
        RemoveModelHide(lightCoord, 3.0, light, 0)
        Citizen.Wait(200)
        CreateModelHide(lightCoord, 3.0, light, true)
    end
end

AXEOFFURY.DrawOnScaleformMeter = function()
    SetScriptGfxDrawOrder(4)
    SetScriptGfxDrawBehindPausemenu(true)
    DrawScaleformMovieFullscreen(AXEOFFURY["scaleform"]["meter"], 255, 255, 255, 255, 0)
    SetTextRenderId(GetDefaultScriptRendertargetRenderId())
end

AXEOFFURY.SetMeterFillValue = function(param1)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'SET_METER_FILL_VALUE')
    ScaleformMovieMethodAddParamFloat(param1)
    EndScaleformMovieMethod()
end

AXEOFFURY.FlashButton = function()
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'FLASH_BUTTON')
    EndScaleformMovieMethod()
end

AXEOFFURY.HideMeter = function()
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'HIDE')
    EndScaleformMovieMethod()
end

AXEOFFURY.FlashMeter = function()
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'FLASH_METER')
    EndScaleformMovieMethod()
end

AXEOFFURY.SetMeterBarValue = function(param1)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'SET_METER_BAR_VALUE')
    ScaleformMovieMethodAddParamFloat(param1)
    EndScaleformMovieMethod()
end

AXEOFFURY.SetButtonVisible = function(value)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'SET_BUTTON_VISIBLE')
    ScaleformMovieMethodAddParamBool(value)
    EndScaleformMovieMethod()
end

AXEOFFURY.SetMeterBarIconVisible = function(value)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'SET_METER_BAR_ICON_VISIBLE')
    ScaleformMovieMethodAddParamBool(value)
    EndScaleformMovieMethod()
end

AXEOFFURY.SetIsKeyBoardControl = function(value)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'SET_IS_KEYBOARD_CONTROL')
    ScaleformMovieMethodAddParamBool(value)
    EndScaleformMovieMethod()
end

AXEOFFURY.SetMeterBarLineVisible = function(value)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["meter"], 'SET_METER_BAR_LINE_VISIBLE')
    ScaleformMovieMethodAddParamBool(value)
    EndScaleformMovieMethod()
end

AXEOFFURY.SetInstantScore = function(value)
    BeginScaleformMovieMethod(AXEOFFURY["scaleform"]["screen"], 'SET_INSTANT_SCORE')
    ScaleformMovieMethodAddParamInt(math.floor(value))
    EndScaleformMovieMethod()
end

AXEOFFURY.AxeOfFurySetGender = function()
    TriggerEvent('skinchanger:getSkin', function(skin)
        AXEOFFURY["sex"] = skin.sex == 0 and 'male' or 'female'
    end)
end

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        for id, machine in pairs(AXEOFFURY["machines"]) do
            if DoesEntityExist(machine.entity) then
                DeleteEntity(machine.entity)
            end
        end
    end
end)

RegisterNetEvent('axeoffury:startSound')
AddEventHandler('axeoffury:startSound', function(coords, arcadePropHammer, targetPlayer)
    if not AXEOFFURY["machines"][arcadePropHammer].Items or not DoesEntityExist(AXEOFFURY["machines"][arcadePropHammer].Items[1]) then
        return
    end
    AXEOFFURY.PlaySoundAxeOfFury('Start_Game', coords)
    Citizen.Wait(500)
    local hammer = AXEOFFURY["machines"][arcadePropHammer].Items[1]
    local playerId = GetPlayerFromServerId(targetPlayer)
    if playerId == -1 then
        return
    end
    local playerPed = GetPlayerPed(playerId)
    AttachEntityToEntity(hammer, playerPed, GetPedBoneIndex(playerPed, 60309), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, false, false, false, false, 2, true)
    Citizen.Wait(3500)
    local soundLoop = GetSoundId()
    PlaySoundFromCoord(soundLoop, 'Power_Level_Loop', coords, 'sum20_am_Axe_of_Fury_sounds', true, 15, false)
    local nbloop = 6
    for i = 1, nbloop do
        AXEOFFURY.PlaySoundAxeOfFury('Button_Mash_Hit', coords)
        Citizen.Wait(1000)
    end
    Citizen.Wait(2000)
    StopSound(soundLoop)
    ReleaseSoundId(soundLoop)
end)

RegisterNetEvent('axeoffury:updateScore')
AddEventHandler('axeoffury:updateScore', function(barHeightScore, screenScore, arcadePropCoords, hammerHitSound, soundResult, lightCoord, arcadePropHammer, hammerCoord, arcadePropHeading, hammerRotation, highScore)
    if not AXEOFFURY["machines"][arcadePropHammer].Items or not DoesEntityExist(AXEOFFURY["machines"][arcadePropHammer].Items[1]) then
        return
    end
    AXEOFFURY["score"] = barHeightScore
    AXEOFFURY.PlaySoundAxeOfFury(hammerHitSound, arcadePropCoords)
    Citizen.Wait(100)
    AXEOFFURY.SetScore(screenScore, 1.0, 5.0, 2.0)
    Citizen.CreateThread(function()
        AXEOFFURY.LightFlashEnd(lightCoord)
    end)
    AXEOFFURY.PlaySoundAxeOfFury(soundResult, arcadePropCoords)
    Citizen.Wait(2500)
    local hammer = AXEOFFURY["machines"][arcadePropHammer].Items[1]
    DetachEntity(hammer)
    SetEntityCoords(hammer, hammerCoord.x, hammerCoord.y, hammerCoord.z)
    SetEntityHeading(hammer, arcadePropHeading)
    FreezeEntityPosition(hammer, true)
    SetEntityRotation(hammer, hammerRotation.x, hammerRotation.y, hammerRotation.z, 2, true)
    AXEOFFURY.PlaySoundAxeOfFury('End_Game', arcadePropCoords)
    Citizen.Wait(2000)
    AXEOFFURY["score"] = 1.5
    AXEOFFURY.SetHighScore(highScore)
    AXEOFFURY["lb"].expire = 0
end)

Citizen.CreateThread(function()
    Citizen.Wait(5000)
    for id, machine in pairs(AXEOFFURY["machines"]) do
        RequestModel(machine.model)
        while not HasModelLoaded(machine.model) do
            Citizen.Wait(1)
        end
        local entity = CreateObject(machine.model, machine.coords.x, machine.coords.y, machine.coords.z, false, false, true)
        SetEntityHeading(entity, machine.heading)
        SetEntityCollision(entity, true, true)
        FreezeEntityPosition(entity, true)
        AXEOFFURY["machines"][id].entity = entity
        if not AXEOFFURY["machines"][id].Items then AXEOFFURY["machines"][id].Items = {} end
        AXEOFFURY.RemoveAxeOfFuryMachineItems(id)
        for itemId, item in pairs(AXEOFFURY["items"]) do
            zUtils.RequestModel(item.model)
            local coords = GetOffsetFromEntityInWorldCoords(entity, item.offset.x, item.offset.y, item.offset.z)
            local object = CreateObject(item.model, coords.x, coords.y, coords.z, false, false, false)
            SetEntityCoordsNoOffset(object, coords.x, coords.y, coords.z)
            FreezeEntityPosition(object, true)
            SetEntityHeading(object, machine.heading)
            SetModelAsNoLongerNeeded(item.model)
            if item.rotation then
                SetEntityRotation(object, item.rotation.x, item.rotation.y, item.rotation.z, 2, true)
            end
            AXEOFFURY["machines"][id].Items[itemId] = object
        end
        AXEOFFURY.DrawOnMachine(id)
    end
    while true do
        local interval = 1000
        local ped = PlayerPedId()
        local pcoords = GetEntityCoords(ped)
        for id, machine in pairs(AXEOFFURY["machines"]) do
            local dist = #(pcoords - machine.coords)
            if dist < 6.0 then
                interval = 0
                if GetGameTimer() > AXEOFFURY["lb"].expire then
                    ESX.TriggerServerCallback("axeoffury:getLeaderboard", function(rows)
                        AXEOFFURY["lb"].data = rows or {}
                        AXEOFFURY["lb"].expire = GetGameTimer() + AXEOFFURY["lb"].ttl * 1000
                    end)
                end
                if AXEOFFURY["lb"].data then
                    local rad = math.rad(machine.heading)
                    local posx = machine.coords.x - math.cos(rad) * 1.5
                    local posy = machine.coords.y - math.sin(rad) * 1.5
                    local posz = machine.coords.z + 3.0
                    DrawText3D(posx, posy, posz, "~r~Axe Of Fury~s~ - Top 10", 1.5)
                    local rows = AXEOFFURY["lb"].data
                    if #rows == 0 then
                        DrawText3D(posx, posy, posz - 0.2, "Aucun score", 1.35)
                    else
                        for i = 1, math.min(10, #rows) do
                            local r = rows[i]
                            local name = r.name or "Inconnu"
                            if #name > 16 then name = string.sub(name, 1, 16) .. "…" end
                            local line = i .. ". " .. name .. " - " .. tostring(r.score or 0)
                            DrawText3D(posx, posy, posz - 0.11 * i, line, 1.35)
                        end
                    end
                end
            end
            if dist < 2.0 then
                interval = 0
                zUtils.ShowHelpNotification("Appuyez sur ~INPUT_PICKUP~ pour jouer à ~r~Axe Of Fury~s~")
                if IsControlJustPressed(0, 38) then
                    AXEOFFURY["alreadyPlaying"] = true
                    AXEOFFURY.PlayAxeFury(id)
                end
            end
        end
        Citizen.Wait(interval)
    end
end)