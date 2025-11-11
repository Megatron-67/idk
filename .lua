--!strict

-- Services
local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage") -- Used for the chat listener

-- Get the LocalPlayer
local LocalPlayer = Players.LocalPlayer

-- Variables
local HumanoidConnection: RBXScriptConnection? = nil
local is16NotificationActive = false 

-- --- Notification Function ---

-- Use SetCore to display an in-game notification
local function sendNotification(title: string, text: string)
    StarterGui:SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = 5,
        Button1 = "OK",
    })
end

-- --- Speed Check and Notification ---

-- Function that checks the speed and triggers the notification at 16
local function checkWalkSpeed(newSpeed: number)
    if newSpeed == 16 and not is16NotificationActive then
        sendNotification("Speed Alert", "Your walk speed is exactly 16!")
        is16NotificationActive = true
    elseif newSpeed ~= 16 then
        is16NotificationActive = false
    end
end

-- Function to set up the walk speed monitoring on the character
local function onCharacterAdded(character: Instance)
    -- Disconnect previous connection on respawn
    if HumanoidConnection then
        HumanoidConnection:Disconnect()
        HumanoidConnection = nil
    end

    local Humanoid = character:WaitForChild("Humanoid")
    
    -- Connect to the WalkSpeed property change
    HumanoidConnection = Humanoid.Changed:Connect(function(property)
        if property == "WalkSpeed" then
            checkWalkSpeed(Humanoid.WalkSpeed)
        end
    end)

    -- Initial check
    checkWalkSpeed(Humanoid.WalkSpeed)
end

-- Connect to character loading/respawning
if LocalPlayer.Character then
    onCharacterAdded(LocalPlayer.Character)
end
LocalPlayer.CharacterAdded:Connect(onCharacterAdded)

-- --- Chat Command Handling ---

-- This function intercepts chat messages locally
local function handleChatCommand(message: string)
    local lowerMessage = string.lower(message)
    
    -- Check for the command prefix "/w "
    if string.sub(lowerMessage, 1, 3) == "/w " then
        local speedText = string.sub(message, 4)
        local newSpeed = tonumber(speedText)
        
        -- Validate the number
        if newSpeed and newSpeed > 0 and newSpeed <= 1000 then
            
            -- Set the walk speed locally
            local character = LocalPlayer.Character
            if character then
                local Humanoid = character:FindFirstChildOfClass("Humanoid")
                if Humanoid then
                    Humanoid.WalkSpeed = newSpeed
                    sendNotification("Speed Set", "Walk speed updated to: " .. newSpeed)
                else
                    sendNotification("Error", "Character Humanoid not found.")
                end
            end
        else
            sendNotification("Command Error", "Invalid speed. Use: /w [number] (e.g., /w 100)")
        end
        
        -- Return true to potentially block the message from showing in the chat for others
        return true 
    end
    -- Return false if it was a regular chat message
    return false 
end

-- *** Essential Hook for Client Executors ***
-- Client executors often inject a function to intercept the chat input directly.
-- The most common method involves hooking into the client-side chat function.
-- While the exact method varies by executor, a common hook point is the client's 
-- handling of chat messages sent *from* the server. For simplicity and reliability 
-- in an executor context, we often rely on a simplified `Chatted` proxy or manually 
-- reading the input.

-- Since you are using an executor, you might need to manually call `handleChatCommand` 
-- when the player sends a message, or use an executor-specific hook.
-- The following line is the standard Roblox way to intercept client chat:

ReplicatedStorage.DefaultChatSystemChatEvents.OnClient:Connect(function(messageData)
    -- The messageData table structure varies, but we check if it's an outgoing message
    -- This specific line might require adjustment based on the game's chat system version.
    if messageData and messageData.FromLocalPlayer and handleChatCommand(messageData.Message) then
    end
end)

-- The essential logic for setting speed and notifying is contained in the functions above.
-- The executor should run the entire code block successfully.
