round = 1	--всего 10, в последнем страйк дает дополнительный бросок
attempt = 1 --попытки на раунд (2 обычно, 3 при страйке в 10 раунде)
score = 0	--кол-во сбитых кегель (кеглей?)
hasEnded = false

--timers
maxTimer = 3.0
DrawUI = false

scores = {"-1", "-1", "-1", "-1", "-1", "-1", "-1", "-1", "-1", "-1",
		 "-1", "-1", "-1", "-1", "-1", "-1", "-1", "-1", "-1", "-1"}


inputHandle = nil
function OnStart()
  inputHandle = Input.AddEventListener(InputEventType.KeyPressed,
    function (event)
      if event.key == Key.Escape then 
        DrawUI = not DrawUI
      end
    end
  )
end

function OnDestroy()
  if inputHandle ~= nil then
    Input.RemoveEventListener(InputEventType.KeyPressed, inputHandle)
  end
end

function OnDrawUI()
	ImGui.SetNextWindowSize(250, 90)
	
	if hasEnded then
		ImGui.Begin("Game ended!", true, ImGuiWindowFlags.NoMove)
		local resStr = ""
		--forming string
		for i = 1, 20 do
			if scores[i] == "-1" then
				resStr = resStr .. " "	
			else
				resStr = resStr .. tostring(scores[i])	
			end

			if i % 2 == 0 then
				resStr = resStr .. "|"
			end
		end

		ImGui.TextColored(1, 1, 0, 1, resStr)
		ImGui.End()
	else
		ImGui.Begin("Game Statistics", true, ImGuiWindowFlags.NoMove)
		local scoreText = tostring(score)
		local roundText = tostring(round)
		local attemptText = tostring(attempt)

		local resStr = ""
		--forming string
		for i = 1, 20 do
			if scores[i] == "-1" then
				resStr = resStr .. " "	
			else
				resStr = resStr .. tostring(scores[i])	
			end

			if i % 2 == 0 then
				resStr = resStr .. "|"
			end
		end

		ImGui.TextColored(1, 1, 0, 1, resStr)
		--ImGui.TextColored(1, 1, 0, 1, "Attempt: " .. attemptText)
		--ImGui.TextColored(1, 1, 0, 1, "Round: " .. roundText)
		--ImGui.TextColored(1, 1, 0, 1, "Score: " .. scoreText)
		ImGui.End()
	end
	

	if not DrawUI then return end

	local sizeX, sizeY = ImGui.GetWindowSize()
    ImGui.SetNextWindowPos(sizeX / 2 + 100, sizeY/2)

	ImGui.Begin("Main menu")
	if ImGui.Button("Back to Title", 200, 20) then 
		AssetManager.OpenScene("MenuScene.scene")
	end
	ImGui.End()
end


inputHandle = nil
function OnStart()
  inputHandle = Input.AddEventListener(InputEventType.KeyPressed,
    function (event)
      if event.key == Key.Escape then 
        DrawUI = not DrawUI
      end
    end
  )
end

function OnDestroy()
  if inputHandle ~= nil then
    Input.RemoveEventListener(InputEventType.KeyPressed, inputHandle)
  end
end

function RepositionPins()
    local scene = Engine.GetActiveScene()

    for i = 1, 10 do
		local name = "Pin" .. tostring(i)
		local pin = scene:TryGetEntityWithTag(name)
		local scriptUuid = Scripting.ListScripts(pin)[1]		
		local updater = Physics.GetBodyUpdater(pin)
		if updater then
			local defaultPosition = Scripting.GetValueFromScript(scriptUuid, "defaultPosition")
			local scriptUuid = Scripting.ListScripts(pin)[1]
			Scripting.SetValueInScript(scriptUuid,"wasKnockedDown", false)
            pin:GetTransformComponent():SetTranslation(defaultPosition)
			updater.SetPosition(defaultPosition, 0)
			updater.SetVelocity(Vec3:new(0.0, 0.0, 0.0))
			updater.SetAngularVelocity(Vec3:new(0.0, 0.0, 0.0))
			updater.SetMotionType(PhysicsComponentMotionType.Dynamic, 0)
		end
	end
end


function AddAttempt()
	attempt = attempt + 1

	if attempt > 2 then
		round = round + 1
		attempt = 0

		if round > 10 then
			EndGame() 
		end
	end

	if attempt == 0 then
		RepositionPins() 
		attempt = 1
	end
end


function EndGame()
	local scene = Engine.GetActiveScene()
	local Arrow = scene:TryGetEntityWithTag("Arrow")
	local ArrowScript = Scripting.ListScripts(Arrow)[1]
	Scripting.SetValueInScript(ArrowScript,"isPaused", true)
	hasEnded = true
end