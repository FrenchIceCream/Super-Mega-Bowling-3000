function OnCollisionEnded(event)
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

    -- If other has PlayerEntity tag, respawn at position
    if other:HasTagComponent() and other:GetTagComponent().Tag == "PlayerEntity" then
        local playerScriptUuid = Scripting.ListScripts(other)[1]
	    local playerShouldMove = Scripting.GetValueFromScript(playerScriptUuid,"shouldMoveBall")

        if playerShouldMove then
            return
        end

		local Game = scene:TryGetEntityWithTag("Game")
    	local GameScript = Scripting.ListScripts(Game)[1]
        local gameAttempt = Scripting.GetValueFromScript(GameScript, "attempt")
	    local gameRound = Scripting.GetValueFromScript(GameScript, "round")
        local scores = Scripting.GetValueFromScript(GameScript,"scores")
        local id = (gameRound - 1) * 2 + gameAttempt
        scores[id] = "-"

        local AddAttempt = Scripting.GetValueFromScript(GameScript, "AddAttempt")
		AddAttempt()

		local arrow = scene:TryGetEntityWithTag("Arrow")
		if arrow:IsValid() then
			local scriptUuid = Scripting.ListScripts(arrow)[1]
			Scripting.SetValueInScript(scriptUuid,"state", -1)
		end
		
        local updater = Physics.GetBodyUpdater(other)
        if updater then
		    local scriptUuid = Scripting.ListScripts(other)[1]
		    Scripting.SetValueInScript(scriptUuid,"shouldResetPosition", true)
        end
    end
end