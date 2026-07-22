local savedDeltaTime = 0.0167

local listenerHeldHandle = nil
local listenerPressedHandle = nil

shouldMoveBall = false
shouldResetPosition = false
resultingImpulse = 0.0
resultingPosOffset = 0.0

local defaultPosition = Vec3:new(-0.1, 0.15, 0.0)
isPaused = false

function ResetBall(entity, updater)
    entity:GetTransformComponent():SetTranslation(defaultPosition)
	updater.SetMotionType(PhysicsComponentMotionType.Kinematic, 0)
    updater.SetVelocity(Vec3:new(0.0, 0.0, 0.0))
    updater.SetAngularVelocity(Vec3:new(0.0, 0.0, 0.0))
    updater.SetPosition(defaultPosition, 0)
    shouldResetPosition = false
    --shouldMoveBall = false
    resultingPosOffset = 0.0
end

local scene = nil
local e = nil
function OnStart()
    scene = Engine.GetActiveScene()
    e = scene:TryGetEntityWithUUID(OwningEntity)
    if not e:IsValid() then
        Log.Error("aaa banana invalid")
        return
    end
end

function OnUpdate(deltaTime)
    if isPaused then
		return
	end
    savedDeltaTime = deltaTime

    local updater = Physics.GetBodyUpdater(e)

    if shouldResetPosition then
        ResetBall(e, updater)
        return
    end

    --if not shouldMoveBall then
        local tc = e:GetTransformComponent()	
        local pos = tc:GetTranslation()
        pos.z = resultingPosOffset
        tc:SetTranslation(pos)
        updater.SetPosition(pos, 0)
    --end
end

function LaunchBall(resImpulse)
    resultingImpulse = resImpulse

    local updater = Physics.GetBodyUpdater(e)
    updater.SetMotionType(PhysicsComponentMotionType.Dynamic, 0)
    updater.AddImpulse(Vec3:new(-resultingImpulse, 0.0, 0.0))
    --shouldMoveBall = false
end

function OnDestroy()
    if listenerHeldHandle ~= nil then
    Input.RemoveEventListener(InputEventType.KeyHeld, listenerHeldHandle)
    end
    if listenerPressedHandle ~= nil then
    Input.RemoveEventListener(InputEventType.KeyPressed, listenerPressedHandle)
    end
end

