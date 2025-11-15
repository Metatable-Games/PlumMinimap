-- Copyright (c) 2025 Meta Games, LLC. All rights reserved.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local require = require(require(Packages:WaitForChild("knight")).import)

local New, Value, Spring, OnEvent, Ref = require("@/Fusion", { "New", "Value", "Spring", "OnEvent", "Ref" })
local BorderSnap = require(script:WaitForChild("BorderSnap"))

return function(minimap: any, obj: BasePart | Model, tag: any)
	assert(
		obj:IsA("BasePart") and obj.Position or obj:GetPivot().Position,
		"Object does not have a valid Vector3 position"
	)

	local GuiToolTip = minimap.uiController:GetGui("GuiToolTip")
	local Position = Value(UDim2.fromScale(0, 0))
	local Rotation = Value(0)
	local Visible = Value(true)
	local Blip = Value(nil)

	RunService.RenderStepped:Connect(function(deltaTime)
		local blipUI = Blip:get()
		if not blipUI then
			return
		end

		local objCFrame = obj:IsA("BasePart") and obj.CFrame or obj:GetPivot()
		assert(objCFrame, "Object does not have a valid CFrame")

		-- > Ensure the blip is within max distance
		if
			minimap.controller:getDistanceFromPlayer(objCFrame.Position)
			> minimap.controller.settings["Technical"]["maxBlipDistance"]
		then
			Visible:set(false)
			return
		end

		local map = blipUI.Parent
		if not map then
			return
		end

		local Pos = minimap.controller:getUIPosition(
			Vector3.new(objCFrame.Position.X, 0, objCFrame.Position.Z) / minimap.controller.settings["Divide"],
			map.AbsoluteSize
		)
		local NewRotation = 0

		if tag.snapToBorder == true then
			Visible:set(true)
			Pos = BorderSnap:ClampToBorder(
				Pos,
				Vector2.new(map.AbsoluteSize.X, map.AbsoluteSize.Y),
				minimap.controller.settings["Gui"]["mapCornerRoundness"]
			)
		else
			local n = BorderSnap:ClampToBorder(
				Pos,
				Vector2.new(map.AbsoluteSize.X, map.AbsoluteSize.Y),
				minimap.controller.settings["Gui"]["mapCornerRoundness"]
			)
			if n.X ~= Pos.X or n.Y ~= Pos.Y then
				Visible:set(false)
			elseif Visible:get() == false then
				Visible:set(true)
			end
		end

		if tag.rotate == true then
			--Get the rotation of the object
			local direction = workspace.CurrentCamera.CFrame.LookVector
			local heading = math.deg(math.atan2(direction.X, direction.Z))

			if minimap.controller.settings["Technical"]["rotation"] then
				NewRotation = heading - math.deg(minimap.controller:getAngleAboutYAxis(objCFrame)) + 180
			else
				NewRotation = -math.deg(minimap.controller:getAngleAboutYAxis(objCFrame))
			end
		end

		Position:set(UDim2.fromOffset(Pos.X, Pos.Y))
		Rotation:set(NewRotation)
	end)

	return New("ImageButton")({
		BackgroundTransparency = minimap.controller.settings["Gui"]["blipTransparency"],
		BorderSizePixel = minimap.controller.settings["Gui"]["blipBorderSizePixel"],
		BackgroundColor3 = minimap.controller.settings["Gui"]["blipColor"],
		BorderColor3 = minimap.controller.settings["Gui"]["blipBorderColor"],

		AnchorPoint = Vector2.new(0.5, 0.5),
		AutoButtonColor = false,

		Size = tag.size,
		ImageColor3 = tag.color,
		Image = "rbxassetid://" .. tag.iconID,
		Position = Spring(Position, 25, 1),
		Rotation = Spring(Rotation, 25, 1),
		Visible = Spring(Visible, 25, 1),

		[Ref] = Blip,

		[OnEvent("MouseEnter")] = function(rbx)
			GuiToolTip.tooltipEnabled:set(true)
			GuiToolTip.toolTipText:set(tag.toolTip)
		end,

		[OnEvent("MouseLeave")] = function(rbx)
			GuiToolTip.tooltipEnabled:set(false)
			GuiToolTip.toolTipText:set("")
		end,
	})
end
