-- Copyright (c) 2025 Meta Games, LLC. All rights reserved.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local require = require(require(Packages:WaitForChild("knight")).import)

local New, Children, Computed = require("@/Fusion", { "New", "Children", "Computed" })

local BlipComponent = require(script:WaitForChild("BlipComponent"))

return function(minimap)
	local blips = Computed(function()
		local blips = {}

		-- > Force a fusion re-render when tagged instances change
		local _ = minimap.uiController.taggedInstanceAdded:get()
		local _ = minimap.uiController.taggedInstanceRemoved:get()

		-- > Create blip components for all tagged instances
		for _, tag in pairs(minimap.controller.settings["Tags"]) do
			for _, obj in pairs(CollectionService:GetTagged(tag.tagName)) do
				table.insert(blips, BlipComponent(minimap, obj, tag))
			end
		end

		return blips
	end)

	return New("Frame")({
		Name = "BlipContainer",
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,

		[Children] = blips,
	})
end
