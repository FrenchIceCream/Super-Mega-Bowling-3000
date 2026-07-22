local MOVE_SPEED = 2.0
local IMPULSE_TRANSFORM_SPEED = 4	--скорость визаульного обновления стрелки
local MAX_POS_Z = 0.7
local MIN_IMPULSE_POWER = 40.0
local MAX_IMPULSE_POWER = 70.0
local MIN_IMPULSE_SCALE = 0.5
local MAX_IMPULSE_SCALE = 3.0
local currentScaleX = 0.0

-- используется bowlingBall'ом
local resultingImpulse = 0.0
local resultingPosOffset = 0.0

local posSign = 1.0;
local impulseSign = 1.0;
local listenerPressedHandle = nil

-- 0 - перемещаешься влево-вправо
-- 1 - выбираешь силу броска
state = 0
isPaused = false


function OnStart()
    local scene = Engine.GetActiveScene()
    local e = scene:TryGetEntityWithUUID(OwningEntity)
    if not e:IsValid() then
        Log.Error("Arrow invalid")
        return
    end

    listenerPressedHandle = Input.AddEventListener(InputEventType.KeyReleased,
        function(event)
			if isPaused then
				return
			end
            local scene = Engine.GetActiveScene()
            local e = scene:TryGetEntityWithUUID(OwningEntity)
            if not e:IsValid() then
                Log.Error("Arrow invalid 2")
                return
            end

            if event.key == Key.Space then
				if state == 1 then
					local scaleArrowValue = (MAX_IMPULSE_SCALE - MIN_IMPULSE_SCALE)
					local percent = (currentScaleX - MIN_IMPULSE_SCALE) / scaleArrowValue
					resultingImpulse = (MAX_IMPULSE_POWER - MIN_IMPULSE_POWER) * percent + MIN_IMPULSE_POWER
					
					--передаем значения в мяч
					local playerEntity = scene:TryGetEntityWithTag("PlayerEntity")
					if not playerEntity:IsValid() then
						return
					end

					local scriptUuid = Scripting.ListScripts(playerEntity)[1]
					local val = Scripting.GetValueFromScript(scriptUuid, "shouldMoveBall")
					if val == nil then
						Log.Warn("shouldMoveBall is nil for script " .. tostring(scriptUuid))
					end

					local LaunchBall = Scripting.GetValueFromScript(scriptUuid, "LaunchBall")
					LaunchBall(resultingImpulse)
					-- Scripting.SetValueInScript(scriptUuid,"shouldMoveBall", true)
					-- Scripting.SetValueInScript(scriptUuid,"resultingImpulse", resultingImpulse)



					state = 2
				end
				
				if state == 0 then
					state = 1
				end
            end
        end
    )
end

function OnUpdate(deltaTime)
	if isPaused then
		return
	end

	local scene = Engine.GetActiveScene()
    local owningEntity = scene:TryGetEntityWithUUID(OwningEntity)

	local tc = owningEntity:GetTransformComponent()	

	if state == -1 then
		resultingImpulse = 0.0
		resultingPosOffset = 0.0
					
		local scene = Engine.GetActiveScene()
		local owningEntity = scene:TryGetEntityWithUUID(OwningEntity)

		tc:SetTranslation(Vec3:new(0.0, -0.02, 0.0))
		tc:SetScale(Vec3:new(1.0, 1.0, 1.0))
		state = 0
	end

	if state == 0 then
		local pos = tc:GetTranslation()
		local speed = MOVE_SPEED * deltaTime
		local right = tc:GetUpVector()
		local deltaPos = Vec3:new(0,0,0)
		
		deltaPos = deltaPos + right * posSign * 0.01;
		pos = pos + deltaPos

		if pos.z > MAX_POS_Z or pos.z < -MAX_POS_Z  then
			pos.z = MAX_POS_Z * posSign
			posSign = -posSign
		end

		tc:SetTranslation(pos)  
		resultingPosOffset = pos.z

		local playerEntity = scene:TryGetEntityWithTag("PlayerEntity")
		if not playerEntity:IsValid() then
			return
		end

		local scriptUuid = Scripting.ListScripts(playerEntity)[1]
		Scripting.SetValueInScript(scriptUuid,"resultingPosOffset", resultingPosOffset)
	end
    
	if state == 1 then
		local speed = IMPULSE_TRANSFORM_SPEED * deltaTime
		local scale = tc:GetScale()
		
		scale.x = scale.x + impulseSign * speed
		
		if scale.x > MAX_IMPULSE_SCALE then
			scale.x = MAX_IMPULSE_SCALE
			impulseSign = -impulseSign
		end

		if scale.x < MIN_IMPULSE_SCALE then
			scale.x = MIN_IMPULSE_SCALE
			impulseSign = -impulseSign
		end

		tc:SetScale(scale)
		currentScaleX  = scale.x
	end
end

function OnDestroy()
	if listenerPressedHandle ~= nil then
    	Input.RemoveEventListener(InputEventType.KeyReleased, listenerPressedHandle)
    end
end