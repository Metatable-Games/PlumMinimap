-- Copyright (c) 2025 Meta Games, LLC. All rights reserved.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage:WaitForChild("Packages")

local require = require(require(Packages:WaitForChild("knight")).import)
local New, Children, Value, Observer = require("@/Fusion", { "New", "Children", "Value", "Observer" })

local Minimap = {}

function Minimap:init(uiController)
	self.uiController = uiController
	self.controller = require("ClientMinimapController")
	self.mapParent = Value(uiController.screenGui or nil)

	Observer(self.controller.mapParent):onChange(function()
		self.mapParent:set(self.controller.mapParent:get() or uiController.screenGui)
	end)
end

function Minimap:start(uiController)
	-- > Set parent to the default screen GUI if not set
	if self.mapParent:get() == nil then
		self.mapParent:set(uiController.screenGui)
	end

	local MapParts = {
		New("UICorner")({
			CornerRadius = self.controller.settings["Gui"]["mapCornerRoundness"],
		}),
	}

	-- > Generate map decal parts
	if self.controller.settings["Map"]["mapId"] then
		-- Legacy single map support
		table.insert(
			MapParts,
			New("Part")({
				Size = Vector3.new(
					self.controller.settings["Map"]["size"].X / self.controller.settings["Divide"],
					0,
					self.controller.settings["Map"]["size"].Y / self.controller.settings["Divide"]
				),
				Position = self.controller.settings["Map"]["mapCenter"] and Vector3.new(
					self.controller.settings["Map"]["mapCenter"].X,
					0,
					self.controller.settings["Map"]["mapCenter"].Z
				) / self.controller.settings["Divide"] or Vector3.new(0, 0, 0),
				Orientation = Vector3.new(0, self.controller.settings["Technical"]["mapRotation"], 0),
				Transparency = 1,
			}, {
				New("Decal")({
					Texture = "rbxassetid://" .. self.controller.settings["Map"]["mapId"],
					Face = "Top",
				}),
			})
		)
	else
		--Add all images to parts table
		for _, data in self.controller.settings["Map"]["images"] do
			local mapPosition = if data.center then data.center else Vector3.new(0, 0, 0)

			table.insert(
				MapParts,
				New("Part")({
					Size = Vector3.new(
						data.size.X / self.controller.settings["Divide"],
						0,
						data.size.Y / self.controller.settings["Divide"]
					),
					Position = Vector3.new(mapPosition.X, 0, mapPosition.Z) / self.controller.settings["Divide"],
					Orientation = Vector3.new(0, self.controller.settings["Technical"]["mapRotation"], 0),
					Transparency = 1,
				}, {
					New("Decal")({
						Texture = "rbxassetid://" .. data.mapId,
						Face = "Top",
					}),
				})
			)
		end
	end

	return New("Frame")({
		Name = "MinimapContainer",
		Active = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),

		Visible = self.controller.mapVisible,
		Parent = self.mapParent,

		[Children] = {
			New("Frame")({
				Name = "Border",
				AnchorPoint = self.controller.settings["Gui"]["anchorPoint"],
				Position = self.controller.settings["Gui"]["mapPosition"],
				BackgroundColor3 = self.controller.settings["Gui"]["borderColor"],
				BackgroundTransparency = self.controller.settings["Gui"]["borderTransparency"],
				BorderSizePixel = 0,
				Size = self.controller.settings["Gui"]["mapSize"] + UDim2.new(
					0,
					self.controller.settings["Gui"]["borderSize"] * 2,
					0,
					self.controller.settings["Gui"]["borderSize"] * 2
				),

				[Children] = {
					require(script.Components:WaitForChild("Blips"))(self),
					require(script.Components:WaitForChild("Player"))(self),

					New("UIAspectRatioConstraint")({
						DominantAxis = Enum.DominantAxis.Width,
						AspectType = Enum.AspectType.FitWithinMaxSize,
						AspectRatio = self.controller.settings["Ratio"],
					}),

					New("UICorner")({
						CornerRadius = self.controller.settings["Gui"]["borderCornerRoundness"],
					}),

					New("ViewportFrame")({
						Name = "MapVPF",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						BackgroundColor3 = self.controller.settings["Gui"]["mapColor"],
						BackgroundTransparency = self.controller.settings["Gui"]["mapTransparency"],
						BorderSizePixel = 0,
						CurrentCamera = workspace:WaitForChild("MinimapCamera"),

						Size = UDim2.new(
							1,
							-self.controller.settings["Gui"]["borderSize"] * 2,
							1,
							-self.controller.settings["Gui"]["borderSize"] * 2
						),

						[Children] = MapParts,
					}),
				},
			}),
		},
	})
end

return Minimap
