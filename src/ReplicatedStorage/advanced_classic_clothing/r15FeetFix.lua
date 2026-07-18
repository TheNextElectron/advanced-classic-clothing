--[[

I know this module has a weird name but this aims to fix improperly rotated sprites for the bottom hands and feet
meshes on the Blocky rig to be the correct way round. This bug has existed until now since the initial release of
Advanced Classic Clothing.

This bug is very noticable with the blocky feet because most textures have shoe treads. The same is also noticable
on hands with glove textures but it is less common

This script can only detect R15 blocky rigs made after ROBLOX's push to RTHO rigs (some time after 2016)

]]

const PARTS_FOLDERNAME = "FakeR15"
const ROTATION = CFrame.new() * CFrame.Angles(0,math.rad(180),0)
local r15Blocky = require(script.Parent.lib.r15BlockyVersion)

function CreateCloneOfBodyPart(meshPart : MeshPart)
	local clone = meshPart:Clone()
	clone:ClearAllChildren()
	clone.Material = Enum.Material.SmoothPlastic
	return clone
end

local function createFakeParts(humanoid : Humanoid)
	local character = humanoid.Parent
	local fakePartsFolder : Folder = character:FindFirstChild(PARTS_FOLDERNAME)
	if not fakePartsFolder then
		fakePartsFolder = Instance.new("Folder",character)
		fakePartsFolder.Name = PARTS_FOLDERNAME
	else
		return fakePartsFolder -- previously configured
	end

	for _,partName in {"LeftFoot","RightFoot","LeftHand","RightHand"} do
		local bodyPart = character:FindFirstChild(partName)
		if bodyPart then
			local cloned_bodyPart = CreateCloneOfBodyPart(bodyPart)
			cloned_bodyPart.Parent = fakePartsFolder
			cloned_bodyPart.Anchored = false

			local centreAttachment0 = Instance.new("Attachment",bodyPart)
			local centreAttachment1 = Instance.new("Attachment",bodyPart)
			centreAttachment0.Name = "CentreAttachment"
			centreAttachment1.Name = "CentreAttachment"
			centreAttachment0.Parent = bodyPart
			centreAttachment1.Parent = cloned_bodyPart
			centreAttachment0.CFrame = ROTATION
			local ridgidConstraint = Instance.new("RigidConstraint",cloned_bodyPart)
			ridgidConstraint.Attachment0 = centreAttachment0
			ridgidConstraint.Attachment1 = centreAttachment1
			bodyPart.Transparency = 1
		end
	end
	fakePartsFolder.Parent = character
	return fakePartsFolder
end

local rotateFix = {}

function rotateFix:getFakePartsR15(humanoid : Humanoid)
	local isDefaultRig = r15Blocky:isR15Blocky(humanoid,1)
	if isDefaultRig == true then
		local fakePartsFolder = createFakeParts(humanoid)
		return fakePartsFolder
	end
	return nil
end

function rotateFix:DestroyIfEmpty(humanoid : Humanoid)
	local character = humanoid.Parent
	local fakeRigFolder = rotateFix:getFakePartsR15(humanoid)
	
	if fakeRigFolder then
		for r_,meshParts in pairs(fakeRigFolder:GetChildren()) do
			if meshParts:IsA("MeshPart") then
				local found = meshParts:FindFirstChildWhichIsA("Texture")
				if not(found) then
					local name = meshParts.Name
					local realPart = character:FindFirstChild(name)
					if realPart then
						realPart.Transparency = meshParts.Transparency
						realPart.Color = meshParts.Color
					end
					meshParts:Destroy()
				end
			end
		end
		if fakeRigFolder:FindFirstChildWhichIsA("MeshPart") == nil then
			fakeRigFolder:Destroy()
		end
	end
end

return rotateFix
