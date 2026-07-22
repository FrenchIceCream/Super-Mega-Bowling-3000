local timer = 0.0
local maxTimer
local shouldTickTimer = false

local playerEntity = nil

function OnStart()
	local scene = Engine.GetActiveScene()
	local Game = scene:TryGetEntityWithTag("Game")
	local GameScript = Scripting.ListScripts(Game)[1]
	maxTimer = Scripting.GetValueFromScript(GameScript, "maxTimer")
end

function OnUpdate(deltaTime)
	if shouldTickTimer then
		timer = timer + deltaTime
		if timer > maxTimer then
			if playerEntity then
				local scene = Engine.GetActiveScene()

				ProcessBall(scene)
				ProcessPins(scene)
				
				local arrow = scene:TryGetEntityWithTag("Arrow")
				if arrow:IsValid() then
					local scriptUuid = Scripting.ListScripts(arrow)[1]
					Scripting.SetValueInScript(scriptUuid,"state", -1)
				end
			end
			
			shouldTickTimer = false
			playerEntity = nil
			timer = 0.0
		end
	end
end


function OnCollisionStarted(event)
    local scene = Engine.GetActiveScene()
    local e1uuid = event.entity1
    local e2uuid = event.entity2
    e1 = scene:TryGetEntityWithUUID(e1uuid)
    if not e1:IsValid() then
        Log.Error("e1 not valid")
        return
    end
    e2 = scene:TryGetEntityWithUUID(e2uuid)
    if not e2:IsValid() then
        Log.Error("e2 not valid")
        return
    end

    local other = nil

    if e1uuid == OwningEntity then other = e2 
    elseif e2uuid == OwningEntity then other = e1 
    end

    if not other then return end

    -- If other has PlayerEntity tag, respawn at position
    if other:HasTagComponent() and other:GetTagComponent().Tag == "PlayerEntity" then
		shouldTickTimer = true
		playerEntity = other
    end

	for i = 1, 10 do
		local name = "Pin" .. tostring(i)
		local pin = scene:TryGetEntityWithTag(name)
		if pin == other then
			local scriptUuid = Scripting.ListScripts(pin)[1]		
			local updater = Physics.GetBodyUpdater(pin)
			if updater then
				local scriptUuid = Scripting.ListScripts(pin)[1]
				Scripting.SetValueInScript(scriptUuid,"wasKnockedDown", true)
			end
		end
	end
end


function ProcessBall(scene)
	local updater = Physics.GetBodyUpdater(playerEntity)
    if updater then
		local scriptUuid = Scripting.ListScripts(playerEntity)[1]
		Scripting.SetValueInScript(scriptUuid,"shouldResetPosition", true)
		
		local Game = scene:TryGetEntityWithTag("Game")
		local GameScript = Scripting.ListScripts(Game)[1]
    end
end

local scoreLastTime = 0;
function ProcessPins(scene)
	local score = 0

	for i = 1, 10 do
		local name = "Pin" .. tostring(i)
		local pin = scene:TryGetEntityWithTag(name)
		if pin:IsValid() then
			local scriptUuid = Scripting.ListScripts(pin)[1]
			local pinKnocked = Scripting.GetValueFromScript(scriptUuid,"wasKnockedDown")
			
			local updater = Physics.GetBodyUpdater(pin)
			if updater then
				local scriptUuid = Scripting.ListScripts(pin)[1]
				local defaultPosition = Scripting.GetValueFromScript(scriptUuid, "defaultPosition")
				updater.SetMotionType(PhysicsComponentMotionType.Kinematic, 0)
				if pinKnocked then
					pin:GetTransformComponent():SetTranslation(defaultPosition - Vec3:new(0.0, 2.0, 0.0))
					updater.SetPosition(defaultPosition - Vec3:new(0.0, 2.0, 0.0), 0)
					updater.SetMotionType(PhysicsComponentMotionType.Kinematic, 0)
					updater.SetVelocity(Vec3:new(0.0, 0.0, 0.0))
					updater.SetAngularVelocity(Vec3:new(0.0, 0.0, 0.0))
					score = score + 1
				else
					pin:GetTransformComponent():SetTranslation(defaultPosition)
					updater.SetPosition(defaultPosition, 0)
					updater.SetMotionType(PhysicsComponentMotionType.Dynamic, 0)
					updater.SetVelocity(Vec3:new(0.0, 0.0, 0.0))
					updater.SetAngularVelocity(Vec3:new(0.0, 0.0, 0.0))
				end
			end
		end
	end

	local Game = scene:TryGetEntityWithTag("Game")
    local GameScript = Scripting.ListScripts(Game)[1]
	local gameScore = Scripting.GetValueFromScript(GameScript,"score")


	Scripting.SetValueInScript(GameScript,"score", gameScore + score - scoreLastTime)

	local gameAttempt = Scripting.GetValueFromScript(GameScript, "attempt")
	local gameRound = Scripting.GetValueFromScript(GameScript, "round")

	local scores = Scripting.GetValueFromScript(GameScript,"scores")
	local id = (gameRound - 1) * 2 + gameAttempt
	local scores = Scripting.GetValueFromScript(GameScript,"scores")
	local id = (gameRound - 1) * 2 + gameAttempt
	scores[id] = score - scoreLastTime

	if score == 10 then
		if gameAttempt == 1 then
			scores[id] = "X"
		else
			scores[id] = "/"
		end
	end

	if gameAttempt == 1 then
		scoreLastTime = score
	else
		scoreLastTime = 0
	end	

	local AddAttempt = Scripting.GetValueFromScript(GameScript, "AddAttempt")
	AddAttempt()
	if score == 10 and gameAttempt == 1 then
		local strikeObj = scene:TryGetEntityWithTag("Strike")
		local strikeScript = Scripting.ListScripts(strikeObj)[1]
		Scripting.SetValueInScript(strikeScript,"isPlayingAnimation", true)
		AddAttempt()
		scoreLastTime = 0
	end
end