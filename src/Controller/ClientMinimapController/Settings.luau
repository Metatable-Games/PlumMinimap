--[[
	This is the settings. Here you can change things, that make the experince with the minimap different.
	You can add new icons, and add new things to display on the minimap.
--]]

local Settings = {
	["Tags"] = { --This is where the tags are put. The tagged thing will be displayed on the minimap with the desired settings. You can use a plugin like Tag Editor to give parts tags.
		{
			tagName = "Template", --This is the name of the tag you give the part in your workspace / ReplicatedStorage.
			toolTip = "I don't want to snap to the borders! I rotate tho!", --This is the text you want to show up if you hover over the blip on the map. You can set it to "" to hide it.
			iconID = 5254553771, --This is the image of your blip.
			color = Color3.fromRGB(255, 255, 255), --The color showing on the background
			size = UDim2.new(0, 20, 0, 20), --The size of the blip, when it shows on the map
			snapToBorder = true, --If you want it to snap on the border.
			rotate = false, --If you want the blip to rotate with its world orientation.
		},
		--[[
			EXPLANATION OF THE DIFFERENT VARIABLES:
			{
				{
				tagName = "Template"; --This is the name of the tag. All assets with the given tag will be shown on the minimap.
				toolTip = "This is the tooltip!"; --This is the text, that will be shown, when a player hovers the mouse over the blip on the map. Write "" if you don't want a tooltip to be shown.
				iconID = 000000000; --This is the icon of the blip. All the blips on the map with this tag will have this icon. (Paste the textureid of the decal.)
				color = Color3.fromRGB(255,255,255); --This is the color of the blip's icon. Set it to "255,255,255" if your blip's icon has the color you want already.
				size = UDim2.new(0, 20, 0, 20); --The size of the blip shown on the map. The player blip is 25x25 pixels.
				snapToBorder = true/false; --Set this to true/false to choose if it will snap to the border of the minimap.
				rotate = true/false; --Choose if the blip will rotate with the asset. I recommend setting "snapToBorder" to false if this is true.
			}; --The ";" is VERY important. Make sure that it's here after every line.
			--]]
	},

	["Gui"] = { --This is all the settings for the Guis. (This is more advanced! Please don't touch if you're not experienced!)
		["mapSize"] = UDim2.new(0.25, 0, 0.25, 0), --This is the size of the map.
		["borderSize"] = 3, --This is the size of the border surrounding the map.
		["anchorPoint"] = Vector2.new(1, 1), --This is the anchorpoint for the map gui.
		["mapPosition"] = UDim2.new(1, -5, 1, -5), --This is the position of the map. "anchorPoint" will have an effect on the position.

		["Ratio"] = nil, --Use this to set GUI aspect ratio manually.

		--This is the colors of the things
		["mapColor"] = Color3.fromRGB(61, 134, 149), --This is the color, if some parts of the map are transparent / you're at the edge of the map.
		["borderColor"] = Color3.fromRGB(51, 51, 51), --The color of the border sorrounding the map.

		--This is the transparency of the gui elements
		["mapTransparency"] = 0.5, --This is the backgroundtransparency of the map.
		["borderTransparency"] = 0, --This is the backgroundtransparency of the border.

		--This is the rounded corners of the gui things
		["mapCornerRoundness"] = UDim.new(0, 5), --This is the roundness of the map gui.
		["borderCornerRoundness"] = UDim.new(0, 5), --This is the roundness of the border sorrounding the map gui. (I recommend keeping it the same as the roundness of the map gui).

		["blipColor"] = Color3.fromRGB(255, 255, 255), --This is the backgroundcolor for the blips
		["blipTransparency"] = 0.5, --This is the background transparency for the blips.
		["blipBorderSizePixel"] = 2, --This is the bordersize for the blips.
		["blipBorderColor"] = Color3.fromRGB(0, 0, 0), --This is the color for the blip's border.

		["playerSize"] = UDim2.new(0, 25, 0, 25), --This is the size of the player that is in the center of the map. Default is 25x25 pixels.
		["playerIcon"] = 5483943698, --This is the textureid for the player displayed in the center of the map.

		["toolTipHeight"] = 15,
		["toolTipColor"] = Color3.fromRGB(30, 30, 30),
		["toolTipBorderColor"] = Color3.fromRGB(0, 0, 0),
		["toolTipTransparency"] = 0.5,
		["toolTipBorderSize"] = 2,
		["toolTipTextColor"] = Color3.fromRGB(255, 255, 255),
	},

	["Map"] = {
		["images"] = {
			--[[
				{
					["mapId"]: number --The image id for this map
					["center"]: Vector3 --The center of this maps image
					["size"]: Vector2 --The size of the image for this map
				},
				]]
			{
				["mapId"] = 6313124211,
				["center"] = Vector3.new(0, 0, 0),
				["size"] = Vector2.new(5000, 5000),
			},

			--[[
				An example of how this could look with just two images. Your map would probably have more.
				{
					["mapId"] = 15018103561; --The image id for this map
					["center"] = Vector3.new(2088, 75, 2088); --The center of this maps image
					["size"] = Vector2.new(1024, 1024); --The size of the image for this map
				},
				{
					["mapId"] = 15018026927; --The image id for this map
					["center"] = Vector3.new(1064, 75, 2088); --The center of this maps image
					["size"] = Vector2.new(751, 766); --The size of the image for this map
				},
				--]]
		},
	},

	["Technical"] = { --This is some technical settings.
		["onePixel"] = 1, --This is what one pixel is in studs.
		["maxBlipDistance"] = 1000, --This is how far away the blips can be from the character before disappearing from the map (In studs). Default is 500.
		["rotation"] = true, --This controlls of the map is rotating with the camera. Set it to false to make it stop rotating with the camera.
		["Visible"] = true, --This is for when you want to have your minimap hidden when the player initially joins. You will have to toggle the minimap with scripts if this is set to false.
		["mapRotation"] = -180, --The amount of degrees the map has to be rotated for it to be correct.
	},
}

return Settings
