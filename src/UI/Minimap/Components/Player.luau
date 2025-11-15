-- Copyright (c) 2025 Meta Games, LLC. All rights reserved.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local require = require(require(Packages:WaitForChild("knight")).import)

local LocalPlayer = Players.LocalPlayer

local Controller = require("ClientMinimapController")
local New, Value = require("@/Fusion", { "New", "Value" })

return function(minimap)
    local Rotation = Value(0)

    RunService.RenderStepped:Connect(function()
		local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		local rootpart = char and char:FindFirstChild("HumanoidRootPart")

		if char and rootpart and workspace.CurrentCamera then
			local heading = math.deg(minimap.controller:getAngleAboutYAxis(workspace.CurrentCamera.CFrame))
			local orientation = math.deg(minimap.controller:getAngleAboutYAxis(rootpart.CFrame))
			
			if Controller.settings["Technical"]["rotation"] == true then
				Rotation:set(heading - orientation)
			else
				Rotation:set(-orientation)
			end
		end
	end)

    return New("ImageLabel")({
		Image = "rbxassetid://"..Controller.settings["Gui"]["playerIcon"];
		Size = Controller.settings["Gui"]["playerSize"];
		
		BackgroundTransparency = 1;
		Position = UDim2.new(.5,0,.5,0);
		AnchorPoint = Vector2.new(.5,.5);
		ZIndex = 10;
		
		Rotation = Rotation;
	})
end