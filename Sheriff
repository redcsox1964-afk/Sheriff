local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function sendSheriff()
	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		local textChannels = TextChatService:FindFirstChild("TextChannels")
		local general = textChannels and textChannels:FindFirstChild("RBXGeneral")
		if general then
			general:SendAsync("/sheriff")
		end
	else
		local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
		local sayMessage = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
		if sayMessage then
			sayMessage:FireServer("/sheriff", "All")
		end
	end
end

sendSheriff()
