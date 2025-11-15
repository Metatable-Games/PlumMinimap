-- Copyright (c) 2025 Meta Games, LLC. All rights reserved.
-- Re-written minimap system by ReelPlum.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local require = require(require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("knight")).import)

local Value = require("@/Fusion", { "Value" })

local LocalPlayer = Players.LocalPlayer

local VIEWPORT_SIZE = Vector2.new(1920, 1080)

local Controller = {}
Controller.Dependencies = {
	"ClientGui",
}

local function pointToViewport(camera, p, vps) --This is written EgoMoose :D
	local lp = camera.CFrame:pointToObjectSpace(p) -- make point relative to camera so easier to work with

	local r = vps.x / vps.y -- aspect ratio
	local h = -lp.z * math.tan(math.rad(camera.FieldOfView / 2)) -- calc height/2
	local w = r * h -- calc width/2

	local corner = Vector3.new(-w, h, lp.z) -- find the top left corner of the far plane
	local relative = lp - corner -- get the 3d point relative to the corner

	local sx = relative.x / (w * 2) -- find the x percentage
	local sy = -relative.y / (h * 2) -- find the y percentage

	local onscreen = -lp.z > 0 and sx >= 0 and sx <= 1 and sy >= 0 and sy <= 1

	-- returns in pixels as opposed to scale
	return Vector2.new(sx * vps.x, sy * vps.y)
end

function Controller:init()
	self.settings = require(script:WaitForChild("Settings"))

	self.mapCamera = Instance.new("Camera")
	self.mapCamera.Name = "MinimapCamera"
	self.mapCamera.FieldOfView = 70
	self.mapCamera.Parent = workspace

    self.mapVisible = Value(false)
    self.mapParent = Value(nil)

	-- > Technical settings
	self.settings["Divide"] = 1

	-- > Calculate divide based on image map size
	if self.settings["Map"]["mapId"] then
		if self.settings["Map"]["size"].Y > 1024 or self.settings["Map"]["size"].X > 1024 then
			self.settings["Divide"] = math.max(self.settings["Map"]["size"].Y, self.settings["Map"]["size"].X) / 1024
		end
	else
		local max = 0
		for _, data in self.settings["Map"]["images"] do
			local thisMax = math.max(data.size.X, data.size.Y)
			if thisMax > max then
				max = thisMax
			end
		end

		if max > 1024 then
			self.settings["Divide"] = max / 1024
		end
	end
end

function Controller:start()
	self.clientGui = require("ClientGui")
	self.gui = self.clientGui:GetGui("Minimap")

	-- > Connect render step to update minimap camera
	RunService.RenderStepped:Connect(function(deltaTime)
		if not workspace.CurrentCamera then
			return
		end

		local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
		if not character then
			return
		end

		local primaryPart = character:WaitForChild("HumanoidRootPart") :: BasePart?
		if not primaryPart then
			return
		end

		-- > Calculate Y offsets
		local mapSize = self.settings["Gui"]["mapSize"]
		self.settings["Y"] = (mapSize.Y.Offset + (mapSize.Y.Scale * VIEWPORT_SIZE.Y) / (math.tan(math.rad(35)) * 2))
			+ (mapSize.X.Offset + (mapSize.X.Scale * VIEWPORT_SIZE.X) / 2)

		-- > Calculate Position
		local position = Vector3.new(
			primaryPart.Position.X,
			(self.settings["Y"] * self.settings["Technical"]["onePixel"]),
			primaryPart.Position.Z
		) / self.settings["Divide"]

		-- > Calculate heading
		local heading = 0
		if self.settings["Technical"]["rotation"] == true then
			heading = math.deg(self:getAngleAboutYAxis(workspace.CurrentCamera.CFrame))
		end

		self.mapCamera.CFrame = CFrame.new(position) * CFrame.Angles(math.rad(-90), 0, math.rad(heading))
	end)
end

function Controller:getUIPosition(objPosition: Vector3, vps: Vector2)
	return pointToViewport(self.mapCamera, objPosition, vps)
end

function Controller:getDistanceFromPlayer(pos: Vector3)
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
		return (pos - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
	end

	return math.huge
end

function Controller:getAngleAboutYAxis(R: CFrame)
	local px, py, pz, xx, yx, zx, xy, yy, zy, xz, yz, zz = R:GetComponents()
	return math.atan2(zx - xz, xx + zz)
end

function Controller:findTag(tagName: string)
	for _, tag in pairs(self.settings["Tags"]) do
		if tag.tagName == tagName then
			return tag
		end
	end
end

return Controller
