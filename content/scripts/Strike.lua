--move
local offsetZPosition = 10.0
local startPos
local targetZPos = 0.0
local moveSpeed = 7.0

--scale
local scaleSpeed = 1.5
local minScale = 0.5
local maxScale = 1.0

isPlayingAnimation = false

local scene = nil
local e = nil
local state = 0	-- 0 - двигаемся до середины; 1 - скейл вверх; 2 - скейл вниз; 3 - доводим вправо

function OnStart()
	scene = Engine.GetActiveScene()
    e = scene:TryGetEntityWithUUID(OwningEntity)
	startPos = -offsetZPosition
end

function OnUpdate(deltaTime)
	--Log.Info(isPlayingAnimation)
	if not isPlayingAnimation then return end	

    local tc = e:GetTransformComponent()	
    local pos = tc:GetTranslation()
	local scale = tc:GetScale()
	if state == 3 then		-- доводим вправо
		pos.z = pos.z + deltaTime * moveSpeed
		if pos.z > targetZPos then
			pos.z = startPos
			targetZPos = 0
			state = 0
			isPlayingAnimation = false
		end
		tc:SetTranslation(pos)
	end
	if state == 2 then	-- скейл вниз
		local val = deltaTime * scaleSpeed
		scale = scale - Vec3:new(val, val, val)
		if scale.z < minScale then
			scale = Vec3:new(minScale, minScale, minScale)
			state = 3
		end

		tc:SetScale(scale)
	end
	if state == 1 then -- скейл вверх
		local val = deltaTime * scaleSpeed
		scale = scale + Vec3:new(val, val, val)
		if scale.z > maxScale then
			scale = Vec3:new(maxScale, maxScale, maxScale)
			state = 2
		end

		tc:SetScale(scale)
	end
	if state == 0 then	-- движемся до середины
		pos.z = pos.z + deltaTime * moveSpeed
		if pos.z > targetZPos then
			pos.z = targetZPos
			targetZPos = offsetZPosition
			state = 1
		end

		tc:SetTranslation(pos)
	end
end