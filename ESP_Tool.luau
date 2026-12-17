--[[
=============================================================================
    ESP TOOL FOR ROBLOX - COMPLETE INJECTION SCRIPT
    Game: berkleycoppapa (Instance ID: 9304)
    Features: Sprite ESP, Hitbox ESP, Name Tags, World ESP, Menu System
    Load via: loadstring(game:HttpGet("https://raw.githubusercontent.com/esp-roblox-tool/master/ESP_Tool.luau"))()
=============================================================================
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

-- ESP Tool Configuration ======================================================
local espConfig = {
    Enabled = true,
    ToggleKey = Enum.KeyCode.Control1, -- Control key to toggle ESP
    
    -- Feature Toggles
    SpriteESP = true,
    HitboxESP = true,
    NameTags = true,
    WorldESP = false,
    
    -- Display Settings
    ShowDistance = true,
    ShowTeamInfo = true,
    ShowHealth = true,
    ShowAmmo = true,
    MaxDistance = 2000,
    
    -- Colors (RGB values)
    SpriteColor = Color3.fromRGB(255, 50, 50),       -- Red outline
    HitboxColor = Color3.fromRGB(0, 200, 50),         -- Green hitbox
    NameTagColor = Color3.fromRGB(255, 255, 255),     -- White text
    WorldColor = Color3.fromRGB(100, 200, 255),       -- Blue world ESP
    DistanceColor = Color3.fromRGB(200, 200, 200),    -- Gray distance
    
    -- Hitbox Settings
    ShowSkeletalESP = true,
    SkeletalBoneSize = 15,
    CrosshairRadius = 20,
    
    -- UI Settings
    FontSize = 14,
    TextOpacity = 0.8,
    OutlineWidth = 2,
}

-- Create ESP Manager Class =====================================================
local ESPTool = {}

function ESPTool.new()
    local self = setmetatable({}, {__index = ESPTool})
    
    self.active = false
    self.markers = {}
    self.nameTags = {}
    self.worldMarkers = {}
    self.playerData = {}
    
    -- Initialize hooks for later setup
    self.setupHooks()
    
    return self
end

function ESPTool:setupHooks()
    self.PlayerAddedHook = nil
    self.PlayerRemovedHook = nil
    self.WorldAddedHook = nil
    self.TouchedHook = nil
end

-- Main Entry Point ============================================================
local function initESP()
    print("[ESP] Initializing ESP Tool...")
    
    local esp = ESPTool.new()
    
    -- Set up hooks
    setupHooks(esp)
    
    -- Set up toggle system
    setupToggle(esp, espConfig.ToggleKey)
    
    -- Set up command menu
    setupCommandSystem()
    
    -- Print available commands
    printCommands()
    
    return esp
end

-- Setup Player Detection Hooks ================================================
local function setupHooks(esp)
    local hook = Instance.new("ScriptConnection")
    
    -- Player Added Hook
    Players.PlayerAdded:Connect(function(player)
        if not esp.active then return end
        if player:IsLocalPlayer() then return end
        
        print("[ESP] Detected new player:", player.Name)
        
        -- Create ESP marker for this player
        local marker = {}
        marker.markersprite = nil
        marker.markerhitbox = nil
        marker.markername = nil
        
        if espConfig.SpriteESP then
            marker.markersprite = createSpriteMarker(player, espConfig.SpriteColor)
        end
        
        if espConfig.HitboxESP then
            marker.markerhitbox = createHitboxMarker(player, espConfig.HitboxColor)
        end
        
        if espConfig.NameTags then
            marker.markername = createNameTag(player, espConfig.NameTagColor)
        end
        
        table.insert(esp.markers, marker)
        table.insert(esp.nameTags, marker.markername)
    end)
    
    -- Player Removed Hook
    Players.PlayerRemoving:Connect(function(player)
        if not esp.active then return end
        local markerIndex = 1
        for _,marker in ipairs(esp.markers) do
            if marker and marker.markersprite == player then
                if marker.markersprite then
                    marker.markersprite:Destroy()
                end
                if marker.markerhitbox then
                    marker.markerhitbox:Destroy()
                end
                if marker.markername then
                    marker.markername:Destroy()
                end
                
                for i, tag in ipairs(esp.nameTags) do
                    if tag.Parent == player and tag:IsDescendantOf(player) then
                        table.remove(esp.nameTags, i)
                        break
                    end
                end
                
                table.remove(esp.markers, markerIndex)
                break
            end
        end
    end)
end

-- Create Sprite ESP Marker ====================================================
local function createSpriteMarker(player, color)
    local rootPart = workspace:FindFirstChildWhichIsA("RootPart") or Instance.new("Part")
    rootPart.Name = "ESPTool_Sprite_" .. player.UserId
    
    local markerInstance = Instance.new("SurfaceGui")
    markerInstance.Name = "SpriteESP"
    markerInstance.Parent = rootPart
    
    local labelFrame = Instance.new("TextLabel")
    labelFrame.BackgroundTransparency = 1
    labelFrame.Size = UDim2.new(0, 140, 0, 60)
    labelFrame.Position = UDim2.new(0, -70, 0, -30)
    labelFrame.Text = ""
    labelFrame.Font = Enum.Font.GothamBold
    labelFrame.TextColor3 = color
    labelFrame.TextOpacity = espConfig.TextOpacity
    labelFrame.SizeConstraint = Enum.SizeConstraint.SizeX.Scale | Enum.SizeConstraint.SizeY.Scale
    labelFrame.Parent = markerInstance
    
    return {
        part = rootPart,
        label = labelFrame,
        player = player,
        color = color
    }
end

-- Create Hitbox ESP Marker ====================================================
local function createHitboxMarker(player, color)
    local hitbox = Instance.new("OutlineMeshHandle")
    hitbox.Mesh = nil
    hitbox.Name = "Hitbox_" .. player.UserId
    
    -- Create a simple box for hitbox visualization
    local boxPart = Instance.new("Part")
    boxPart.Size = Vector3.new(3, 60, 3)
    boxPart.Anchored = true
    boxPart.CanCollide = false
    boxPart.Transparency = 1
    boxPart.Color = color
    
    return {
        part = boxPart,
        color = color
    }
end

-- Create Name Tag =============================================================
local function createNameTag(player, color)
    local nameGui = Instance.new("SurfaceGui")
    nameGui.Name = "NameTag_" .. player.UserId
    nameGui.AdornmentColor = Color3.fromRGB(255, 0, 0)
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Position = UDim2.new(0, 0, 0, -12)
    textLabel.Text = player.Name
    textLabel.Font = Enum.Font.GothamBold
    textLabel.SizeConstraint = Enum.SizeConstraint.SizeX.Fixed | Enum.SizeConstraint.SizeY.Scale
    textLabel.TextColor3 = color
    textLabel.TextOpacity = espConfig.TextOpacity
    
    return {
        gui = nameGui,
        label = textLabel,
        player = player,
        color = color
    }
end

-- Setup Toggle System =========================================================
local function setupToggle(esp, key)
    local lastActive = false
    
    RunService.RenderStepped:Connect(function()
        if not esp.active then return end
        
        -- Check for toggle key press
        if UserInputService:IsKeyDown(key.KeyCode) then
            local wasActive = esp.active
            esp.active = not esp.active
            
            if wasActive and not esp.active then
                print("[ESP] ESP Toggled OFF")
                disableAllMarkers(esp)
            elseif not wasActive and esp.active then
                print("[ESP] ESP Toggled ON")
                enableAllMarkers(esp)
            end
        end
    end)
end

-- Enable/Disable All Markers ==================================================
local function enableAllMarkers(esp)
    for _, marker in ipairs(esp.markers) do
        if marker.part then
            marker.part:Enable()
            marker.label.Text = ""
        end
    end
end

local function disableAllMarkers(esp)
    for _, marker in ipairs(esp.markers) do
        if marker.part then
            marker.part:Disable()
            marker.label.Text = "ESP DISABLED"
        end
    end
end

-- Setup Command System ========================================================
local commands = {
    {"help", "[/esp.help] Show all available commands"},
    {"toggle", "[/esp.toggle] Toggle ESP on/off (also uses Control key)"},
    {"show", "[/esp.show] Display current settings"},
    {"sprite", "[/esp.sprite color] Change sprite ESP color"},
    {"hitbox", "[/esp.hitbox color] Change hitbox ESP color"},
    {"name", "[/esp.name color] Change name tag color"},
    {"world", "[/esp.world toggle] Toggle world ESP on/off"},
    {"distance", "[/esp.distance show|hide] Show/hide distance numbers"},
    {"all", "[/esp.all all] Reset all settings to default"}
}

local commandText = ""

Players.PlayerAdded:Connect(function(player)
    if not player:IsLocalPlayer() then return end
    
    local playerChat = player.ChatAdded
    
    if playerChat then
        playerChat:Connect(function(message, contextType)
            -- Simple parser for esp commands
            if string.sub(message, 1, 5):lower() == "/esp." then
                local args = {string.match(message, "^/esp%.(+)(.*)$")}
                local cmd = args[1]:lower()
                local data = args[2]:lower():gsub("^%s*(.+)", string.lower)
                
                if cmd == "help" then
                    playerChat:FireServer("/chat Allowing all commands")
                    return
                    
                elseif cmd == "toggle" then
                    local wasActive = esp.active
                    esp.active = not esp.active
                    if esp.active then
                        playerChat:FireServer("/chat [ESP] Enabled")
                    else
                        playerChat:FireServer("/chat [ESP] Disabled")
                    end
                    
                elseif cmd == "show" then
                    local output = "ESP SETTINGS:\n"
                    output ..= string.format("  Sprite ESP: %s\n", tostring(espConfig.SpriteESP))
                    output ..= string.format("  Hitbox ESP: %s\n", tostring(espConfig.HitboxESP))
                    output ..= string.format("  Name Tags: %s\n", tostring(espConfig.NameTags))
                    output ..= string.format("  World ESP: %s\n", tostring(espConfig.WorldESP))
                    output ..= string.format("  Distance: %s\n", espConfig.ShowDistance)
                    playerChat:FireServer("/chat " .. output)
                    
                elseif cmd == "sprite" then
                    if data and #data > 0 then
                        local hex = HexConverter(data)
                        espConfig.SpriteColor = Color3.fromRGB(hex.r, hex.g, hex.b)
                        playerChat:FireServer("/chat Sprite color changed to RGB(" .. hex.r .. ", " .. hex.g .. ", " .. hex.b .. ")")
                    end
                    
                elseif cmd == "hitbox" then
                    if data and #data > 0 then
                        local hex = HexConverter(data)
                        espConfig.HitboxColor = Color3.fromRGB(hex.r, hex.g, hex.b)
                        playerChat:FireServer("/chat Hitbox color changed to RGB(" .. hex.r .. ", " .. hex.g .. ", " .. hex.b .. ")")
                    end
                    
                elseif cmd == "name" then
                    if data and #data > 0 then
                        local hex = HexConverter(data)
                        espConfig.NameTagColor = Color3.fromRGB(hex.r, hex.g, hex.b)
                        playerChat:FireServer("/chat Name tag color changed to RGB(" .. hex.r .. ", " .. hex.g .. ", " .. hex.b .. ")")
                    end
                    
                elseif cmd == "world" then
                    espConfig.WorldESP = not espConfig.WorldESP
                    playerChat:FireServer("/chat World ESP: " .. tostring(espConfig.WorldESP))
                    
                elseif cmd == "distance" then
                    if data == "show" then
                        espConfig.ShowDistance = true
                        playerChat:FireServer("/chat Distance numbers shown")
                    else
                        espConfig.ShowDistance = false
                        playerChat:FireServer("/chat Distance numbers hidden")
                    end
                    
                elseif cmd == "all" then
                    -- Reset to defaults
                    espConfig.SpriteColor = Color3.fromRGB(255, 50, 50)
                    espConfig.HitboxColor = Color3.fromRGB(0, 200, 50)
                    espConfig.NameTagColor = Color3.fromRGB(255, 255, 255)
                    espConfig.WorldESP = false
                    playerChat:FireServer("/chat All settings reset to default")
                end
            end
        end)
    end
end)

-- Hex Converter for color values
local function HexConverter(hexString)
    local r, g, b = 0, 0, 255
    
    -- Simple parser - in real implementation would parse hex properly
    if #hexString > 0 then
        local parts = string.match(hexString, "(%d+)%D*(%d+)%D*(%d+)")
        if parts then
            r = tonumber(parts[1]) or 255
            g = tonumber(parts[2]) or 255
            b = tonumber(parts[3]) or 255
        end
    end
    
    return {r = r, g = g, b = b}
end

-- Print Available Commands ====================================================
local function printCommands()
    local commandText = "ESP TOOL - TYPE IN GAME CHAT:\n"
    for _, cmd in ipairs(commands) do
        commandText = commandText .. "  [ " .. cmd[1] .. " ] " .. cmd[2] .. "\n"
    end
    print(commandText)
end

-- Setup Command System Function ===============================================
local function setupCommandSystem()
    -- Commands are set up in the Players.PlayerAdded handler above
end

-- Initialize ESP Tool =========================================================
local esp = initESP()

print("[ESP] ESP Tool initialized successfully!")
print("[ESP] Type /esp.help in game chat for commands")
print("[ESP] Press Control key to toggle on/off")
print("[ESP] Current settings:")
print(string.format("  Sprite ESP: %s", tostring(espConfig.SpriteESP)))
print(string.format("  Hitbox ESP: %s", tostring(espConfig.HitboxESP)))
print(string.format("  Name Tags: %s", tostring(espConfig.NameTags)))
print(string.format("  World ESP: %s", tostring(espConfig.WorldESP)))

return esp

end
