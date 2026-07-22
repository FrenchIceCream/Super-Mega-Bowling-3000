local maxTimer = 2.0
local timer = 0.0
local shouldShowTextHint = true


function OnStart()
	listenerPressedHandle = Input.AddEventListener(InputEventType.KeyReleased,
        function(event)
            local scene = Engine.GetActiveScene()
            local e = scene:TryGetEntityWithUUID(OwningEntity)
            if not e:IsValid() then
                Log.Error("Menu invalid")
                return
            end

            if event.key == Key.Space then
				AssetManager.OpenScene("Scene.scene")
            end
        end
    )
end

function OnUpdate(deltaTime)
    timer = timer + deltaTime
    if timer > maxTimer then
        shouldShowTextHint = not shouldShowTextHint
        timer = 0.0
    end
end

function OnDrawUI()
    if not shouldShowTextHint then return end

	ImGui.SetNextWindowSize(300, 50)
    ImGui.SetNextWindowBgAlpha(0)
    local sizeX, sizeY = ImGui.GetWindowSize()
    ImGui.SetNextWindowPos(sizeX / 2 + 100, sizeY - 10)
    ImGui.Begin("Press spacebar...", true, ImGuiWindowFlags.NoTitleBar)
    ImGui.SetWindowFontScale(2)
	ImGui.TextColored(0, 0, 0, 1, "Press spacebar...")
	ImGui.End()	
end

function OnDestroy()
	if listenerPressedHandle ~= nil then
    	Input.RemoveEventListener(InputEventType.KeyReleased, listenerPressedHandle)
    end
end
