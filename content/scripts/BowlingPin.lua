wasKnockedDown = false

defaultPosition = nil


function OnStart()
    local scene = Engine.GetActiveScene()
    local e = scene:TryGetEntityWithUUID(OwningEntity)
    if not e:IsValid() then
        Log.Error("Bowling pin invalid")
        return
    end

    defaultPosition = e:GetTransformComponent():GetTranslation()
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

    -- if other:HasTagComponent() and other:GetTagComponent().Tag == "PlayerEntity" then
	-- 	wasKnockedDown = true
    -- end
end