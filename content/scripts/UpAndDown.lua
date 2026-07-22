local entity
local timer = 0.0

function OnStart()
	local scene = Engine.GetActiveScene()
	entity = scene:TryGetEntityWithUUID(OwningEntity)
end

function OnUpdate(deltaTime)
	local tc = entity:GetTransformComponent()
	timer = timer + deltaTime
	tc:SetTranslation(tc:GetTranslation() + Vec3:new(0, math.sin(timer + tc:GetTranslation().z) * 0.0001, 0))
end

function OnDestroy()
	-- Called when the script is removed or entity is destroyed
end