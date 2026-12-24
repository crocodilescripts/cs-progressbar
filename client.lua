local action, active, cancelled, objects = {}, false, false, {}
local texts = Config.Texts[Config.Locale] or Config.Texts.en

local controls = {
    disableMouse = { 1, 2, 106 },
    disableMovement = { 30, 31, 36, 21, 75 },
    disableCarMovement = { 63, 64, 71, 72 },
    disableCombat = { 24, 25, 37, 47, 58, 140, 141, 142, 143, 263, 264, 257 },
}

local function attach(prop, ped)
    local model = type(prop.model) == 'string' and joaat(prop.model) or prop.model
    RequestModel(model)
    local limit = GetGameTimer() + 3000
    while not HasModelLoaded(model) and GetGameTimer() < limit do Wait(5) end
    if not HasModelLoaded(model) then return end
    local at = GetEntityCoords(ped)
    local object = CreateObject(model, at.x, at.y, at.z, true, true, true)
    local pos, rot = prop.coords or vec3(0.0, 0.0, 0.0), prop.rotation or vec3(0.0, 0.0, 0.0)
    AttachEntityToEntity(object, ped, GetPedBoneIndex(ped, prop.bone or 60309), pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 0, true)
    SetModelAsNoLongerNeeded(model)
    objects[#objects + 1] = object
end

local function play(anim, ped)
    if anim.task then return TaskStartScenarioInPlace(ped, anim.task, 0, true) end
    if not (anim.animDict and anim.anim) then return end
    RequestAnimDict(anim.animDict)
    local limit = GetGameTimer() + 3000
    while not HasAnimDictLoaded(anim.animDict) and GetGameTimer() < limit do Wait(5) end
    TaskPlayAnim(ped, anim.animDict, anim.anim, 3.0, 3.0, -1, anim.flags or 1, 0, false, false, false)
end

local function cleanup()
    local ped = PlayerPedId()
    local anim = action.animation
    if anim then
        if anim.task then
            ClearPedTasks(ped)
        elseif anim.animDict and anim.anim then
            StopAnimTask(ped, anim.animDict, anim.anim, 1.0)
            ClearPedSecondaryTask(ped)
        else
            ClearPedTasks(ped)
        end
    end
    for _, object in ipairs(objects) do
        if DoesEntityExist(object) then
            DetachEntity(object, true, true)
            DeleteObject(object)
        end
    end
    objects = {}
    active = false
    LocalPlayer.state:set('inv_busy', false, true)
end

local function start(data, onStart, onTick, onFinish)
    local ped = PlayerPedId()
    if active then
        if onFinish then onFinish(true) end
        return
    end
    data.duration = tonumber(data.duration)
    if not data.duration or data.duration < 0 or (IsEntityDead(ped) and not data.useWhileDead) then
        if onFinish then onFinish(true) end
        return
    end
    active, cancelled, action = true, false, data
    LocalPlayer.state:set('inv_busy', true, true)
    SendNUIMessage({
        action = 'start', style = data.style or Config.Style, duration = data.duration, label = data.label, description = data.description,
        accent = Config.Accent, cancelled = Config.Cancelled, text = Config.Text, empty = Config.Empty, scale = Config.Scale, bottom = Config.Bottom, segments = Config.Segments, ring = Config.Ring,
    })
    if data.animation then play(data.animation, ped) end
    if data.prop and data.prop.model then attach(data.prop, ped) end
    if data.propTwo and data.propTwo.model then attach(data.propTwo, ped) end
    CreateThread(function()
        if onStart then pcall(onStart) end
        local began = GetGameTimer()
        local disabled, blocked = data.controlDisables or {}, {}
        for kind, list in pairs(controls) do
            if disabled[kind] then
                for _, control in ipairs(list) do blocked[#blocked + 1] = control end
            end
        end
        local me, checked = PlayerId(), 0
        while not cancelled and GetGameTimer() - began < data.duration do
            Wait(0)
            for i = 1, #blocked do DisableControlAction(0, blocked[i], true) end
            if disabled.disableCombat then DisablePlayerFiring(me, true) end
            if onTick then pcall(onTick) end
            if data.canCancel and IsControlJustPressed(0, Config.CancelKey) then cancelled = true break end
            if not data.useWhileDead and GetGameTimer() >= checked then
                checked = GetGameTimer() + 100
                if IsEntityDead(PlayerPedId()) then cancelled = true break end
            end
        end
        SendNUIMessage({ action = cancelled and 'cancel' or 'done', message = texts.cancelled })
        cleanup()
        if onFinish then pcall(onFinish, cancelled) end
    end)
end

exports('Progress', function(data, finish) start(data, nil, nil, finish) end)
exports('ProgressWithStartEvent', function(data, onStart, finish) start(data, onStart, nil, finish) end)
exports('ProgressWithTickEvent', function(data, onTick, finish) start(data, nil, onTick, finish) end)
exports('ProgressWithStartAndTick', function(data, onStart, onTick, finish) start(data, onStart, onTick, finish) end)
exports('isDoingSomething', function() return active end)
exports('Cancel', function() if active then cancelled = true end end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and active then
        SendNUIMessage({ action = 'cancel', message = '' })
        cleanup()
    end
end)
