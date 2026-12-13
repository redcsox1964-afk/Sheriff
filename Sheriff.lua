local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")

local shared = odh_shared_plugins

-- Replace with your own stripped GitHub raw PNG path (no "https://raw.githubusercontent.com" or ".png")
local SHERIFF_TAB_ICON = "/axioriasolver/testplugin/refs/heads/main/icon"

local sheriff_tab = shared.CreateTab("Sheriff", SHERIFF_TAB_ICON)
local sheriff_section = sheriff_tab:AddSection("Sheriff Chat", "OVERDRIVE H ON TOP")

sheriff_section:AddLabel("5 stars og")

local spam_enabled = false
local spam_delay = 1.2 -- seconds between messages (keep >= 1.0s to avoid chat throttle)
local spam_thread = nil

local function sendChatMessage(message)
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return false
	end

	-- Modern TextChatService path
	local textChannels = TextChatService:FindFirstChild("TextChannels")
	if textChannels then
		local targetChannel = textChannels:FindFirstChild("RBXGeneral")
		if not targetChannel then
			for _, child in ipairs(textChannels:GetChildren()) do
				if child:IsA("TextChannel") then
					targetChannel = child
					break
				end
			end
		end

		if targetChannel and typeof(targetChannel.SendAsync) == "function" then
			local ok, err = pcall(function()
				targetChannel:SendAsync(message)
			end)
			if ok then
				return true
			else
				warn("[Sheriff Plugin] TextChannel SendAsync failed: " .. tostring(err))
			end
		end
	end

	-- Fallback for games still using DefaultChatSystemChatEvents
	local okLegacy = pcall(function()
		local chatEvents = game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
		local sayMessage = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
		if sayMessage then
			sayMessage:FireServer(message, "All")
		end
	end)

	return okLegacy
end

sheriff_section:AddButton("Say /sheriff", function()
	local sent = sendChatMessage("/sheriff")
	if sent then
		shared.Notify("Sent /sheriff", 2)
	else
		shared.Notify("Could not find an active chat channel", 3)
	end
end)

sheriff_section:AddToggle("Spam", function(state)
	spam_enabled = state

	if spam_enabled then
		shared.Notify("Sheriff spam: ON", 2)

		if spam_thread then
			task.cancel(spam_thread)
			spam_thread = nil
		end

		spam_thread = task.spawn(function()
			while spam_enabled do
				sendChatMessage("/sheriff")
				task.wait(spam_delay)
			end
			spam_thread = nil
		end)
	else
		shared.Notify("Sheriff spam: OFF", 2)
		if spam_thread then
			task.cancel(spam_thread)
			spam_thread = nil
		end
	end
end)

sheriff_section:AddSlider("Spam Delay (s)", 0.5, 5, 1.2, function(value)
	spam_delay = tonumber(value) or 1.2
end)
