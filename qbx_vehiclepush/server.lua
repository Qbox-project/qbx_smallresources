local pushedVehicles = {}

RegisterNetEvent('qbx_vehiclepush:server:push', function(data)
    if type(data) ~= 'table' or math.type(data.netId) ~= 'integer' then return end
    if data.direction ~= nil and data.direction ~= 'left' and data.direction ~= 'right' and data.direction ~= 'front' and data.direction ~= 'back' then return end

    local vehicle = NetworkGetEntityFromNetworkId(data.netId)
    if not DoesEntityExist(vehicle) or GetEntityType(vehicle) ~= 2 then return end

    local ped = GetPlayerPed(source)
    if ped == 0 then return end
    if pushedVehicles[source] ~= vehicle and #(GetEntityCoords(ped) - GetEntityCoords(vehicle)) > 10.0 then return end
    -- Stopping must remain possible when a driver enters the vehicle.
    if data.direction == nil then
        pushedVehicles[source] = nil
        Entity(vehicle).state:set('pushVehicle', nil, true)
        return
    end
    if GetVehiclePedIsIn(ped, false) ~= 0 then return end
    if GetPedInVehicleSeat(vehicle, -1) ~= 0 then return end

    pushedVehicles[source] = vehicle
    local state = Entity(vehicle).state
    -- An unchanged value is not sent to the clients, but a new network owner needs it
    if state.pushVehicle == data.direction then state:set('pushVehicle', nil, true) end
    state:set('pushVehicle', data.direction, true)
end)

AddEventHandler('playerDropped', function()
    local vehicle = pushedVehicles[source]
    pushedVehicles[source] = nil
    if vehicle and DoesEntityExist(vehicle) then
        Entity(vehicle).state:set('pushVehicle', nil, true)
    end
end)
