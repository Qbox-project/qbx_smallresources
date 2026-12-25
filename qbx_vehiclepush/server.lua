---@type table<number, { vehicle: number, direction: string }>
local pushes = {}

---@param vehicle number
---@param direction? string
local function setDirection(vehicle, direction)
    local state = Entity(vehicle).state
    -- An unchanged value is not sent to the clients, but a new network owner needs it
    if state.pushVehicle == direction then state:set('pushVehicle', nil, true) end
    state:set('pushVehicle', direction, true)
end

---@param vehicle number
local function stopPush(vehicle)
    for _, push in pairs(pushes) do
        if push.vehicle == vehicle then
            return setDirection(vehicle, push.direction)
        end
    end

    setDirection(vehicle)
end

RegisterNetEvent('qbx_vehiclepush:server:push', function(data)
    if type(data) ~= 'table' or math.type(data.netId) ~= 'integer' then return end
    if data.direction ~= nil and data.direction ~= 'left' and data.direction ~= 'right' and data.direction ~= 'front' and data.direction ~= 'back' then return end

    local push = pushes[source]
    if data.direction == nil then
        pushes[source] = nil
        -- A client that was moved far away no longer knows the vehicle
        if push and DoesEntityExist(push.vehicle) then return stopPush(push.vehicle) end
    end

    local vehicle = NetworkGetEntityFromNetworkId(data.netId)
    if not DoesEntityExist(vehicle) or GetEntityType(vehicle) ~= 2 then return end

    local ped = GetPlayerPed(source)
    if ped == 0 then return end
    if (not push or push.vehicle ~= vehicle) and #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > 10.0 then return end
    -- Stopping must remain possible when a driver enters the vehicle.
    if data.direction == nil then
        stopPush(vehicle)
        return
    end
    if GetVehiclePedIsIn(ped, false) ~= 0 then return end
    if GetPedInVehicleSeat(vehicle, -1) ~= 0 then return end

    pushes[source] = { vehicle = vehicle, direction = data.direction }
    setDirection(vehicle, data.direction)
end)

AddEventHandler('playerDropped', function()
    local push = pushes[source]
    pushes[source] = nil
    if push and DoesEntityExist(push.vehicle) then
        stopPush(push.vehicle)
    end
end)
