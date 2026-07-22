--[[

This is slightly modified for use with ACC

Please note that this script would need to be updated with a new version once Roblox releases a new
revision of the Blocky rig.

This does not include custom reuploads of Blocky rigs in the Catalogue such as the "mini" R15 rigs.

Queries which version of the blocky R15 rig is used. This does not require HumanoidDescription
This is because Roblox has updated the R15 blocky rig, notably the 2016/2017 version during their
push for "realistic" rtho rigs

-- This is how I queried all the R15 body parts without typing all of them down:
local current = "{\n"
const target = workspace.test_rig

local getId = function(s : string)
	local start_index = 1
	local shortenedId_start,shortenedId_end = string.find(s,"://")
	if shortenedId_end and shortenedId_start then
		-- is a "rbxasset" or "rbxassetid"
		start_index = shortenedId_end
		
	else
		local url_start,url_end = string.find(s,"?id=")
		
		if url_start and url_end then
			-- is a v1 or v2 url
			start_index = url_end
		end
	end
	if start_index ~= 1 then
		return s:sub(start_index+1)
	end
end

for _,parts in pairs(target:GetChildren()) do
	if parts:IsA("MeshPart") then
		local newString = parts.Name .. " = " .. getId(parts.MeshId) .. ",\n"
		current = current .. newString

	end
end

current = current .. "}"
print(current)
]]

export type BlockyRigVersion = {
	["rig_2021"]:number,			-- second gen R15
	["rig_2016"]:number,			-- first gen R15
	["Avatar2_0"]:number,			-- prerelease R15 (2016)
	["ugc"]:number					-- any blocky-alike UGC rig
}
-- ACC only really needs to check if the hands and feet are the default blocky rig, commenting out the others save a bit of performance
local bodyParts = {
	"LeftFoot",
	"LeftHand",
	--"LeftLowerLeg",
	--"LeftUpperLeg",
	--"LeftLowerArm",
	--"LeftUpperArm",
	"RightFoot",
	"RightHand",
	--"RightLowerLeg",
	--"RightUpperLeg",
	--"RightLowerArm",
	--"RightUpperArm",
	--"LowerTorso",
	--"UpperTorso"
}

const BlockyVersions = {
	Avatar2_0 = {

	}, -- I cannot find the 2.0 asset ids!

	rig_2016 = {
		UpperTorso = 532220007,
		LowerTorso = 532220036,
		LeftUpperLeg = 532220018,
		LeftLowerLeg = 532220017,
		LeftLowerArm = 532219991,
		LeftUpperArm = 532219996,
		RightLowerArm = 532219999,
		RightUpperArm = 532220004,
		RightHand = 532219997,
		RightUpperLeg = 532220031,
		LeftHand = 532219986,
		RightLowerLeg = 532220027,
		LeftFoot = 532220012,
		RightFoot = 532220020,
	},

	rig_2021 = {
		RightHand = 7430070997,
		RightFoot = 7430071082,
		LeftHand = 7430070991,
		LowerTorso = 7430071109,
		RightUpperLeg = 7430071119,
		RightLowerLeg = 7430071105,
		LeftUpperLeg = 7430071065,
		RightUpperArm = 7430071041,
		LeftFoot = 7430071039,
		LeftUpperArm = 7430071044,
		UpperTorso = 7430071038,
		LeftLowerArm = 7430071005,
		RightLowerArm = 7430071013,
		LeftLowerLeg = 7430071049,
	},
}

-- Added UGC entries because there are many reuploads of the Blocky rig especially custom size rigs or from people wanting the original 2016 blocky rig for some reason. This is subject to change.
const _UGC = {
	firefighter2 = { -- aka Mini-R15-Chibi-V3 by Unendness, this is what I have equipped currently
		UpperTorso = 116782711630925,
		LowerTorso = 96121645567165,
		RightUpperArm = 112729195958834,
		RightLowerArm = 84797003622545,
		RightHand = 78250591401964,
		Head = 83261551419545,
		LeftHand = 85106392877263,
		LeftUpperArm = 110953150585736,
		LeftLowerArm = 139822197855439,
		LeftUpperLeg = 103188238564783,
		LeftLowerLeg = 128236125073473,
		LeftFoot = 123907693940915,
		RightUpperLeg = 96733821785123,
		RightLowerLeg = 72614911121019,
		RightFoot = 109410950822189,
	}
}



-- I am really bad at regex on lua so I just spam string.find
function getAssetId(asset_string : string) : string
	local assetId = nil
	local start_index = 1
	local shortenedId_start,shortenedId_end = string.find(asset_string,"rbxasset")
	if shortenedId_end and shortenedId_start then
		local _,end_index = string.find(asset_string,"://") 
		if end_index then
			start_index = end_index
		end
	else
		local url_start,url_end = string.find(asset_string,"?id=")
		if url_start and url_end then
			-- is a v1 or v2 url
			start_index = url_end
		end
	end
	if start_index ~= 1 then
		assetId =  asset_string:sub(start_index+1)
	end
	return assetId
end

local r15Query = {}

--[[
Returns true based on a confidence threshold wether the rig is a known variant of the blocky rig
1 = At least one part is a blocky part
3 = three or more is a blocky part
15 = All parts should be a blocky rig
]]

function r15Query:getBlockyRigVersionFromBodyPart(humanoid : Humanoid,bodypartR15 : Enum.BodyPartR15) : BlockyRigVersion
	local found : BlockyRigVersion = nil
	local meshPart = humanoid.Parent:FindFirstChild(bodypartR15.Name)
	if meshPart then
		local meshId_url = meshPart.MeshId
		if meshId_url then
			local id = getAssetId(meshId_url)
			-- first search ROBLOX created rigs
			if id then
				for versionName,assets in BlockyVersions do
					local asset_compare = tostring(assets[bodypartR15.Name])
					if asset_compare == id then
						found = r15Query.BlockyRigVersion()[versionName]
					end
				end
				-- then search UGC rigs.
				for UGCRigName,assets in _UGC do
					local asset_compare = tostring(assets[bodypartR15.Name])
					if asset_compare == id then
						found = r15Query.BlockyRigVersion()["ugc"]
					end
				end
			end
		end
	end
	return found
end

function r15Query:isPartR15Blocky(humanoid : Humanoid,bodyPartR15 : Enum.BodyPartR15)
	return r15Query:getBlockyRigVersionFromBodyPart(humanoid,bodyPartR15) ~= nil
end

function r15Query:isR15Blocky(humanoid : Humanoid,confidence_threshold : number?)
	if confidence_threshold == nil then
		confidence_threshold = 1
	end
	local confidence_level = 0
	local character = humanoid.Parent
	for _,partName in bodyParts do
		local part : MeshPart = character:FindFirstChild(partName)
		if part then
			local bodyPartEnum = humanoid:GetBodyPartR15(part)
			local isBlockyPart = r15Query:getBlockyRigVersionFromBodyPart(humanoid,bodyPartEnum)
			if isBlockyPart then
				confidence_level += 1
			end
		end
	end
	local a = confidence_level >= confidence_threshold
	return a
end

-- constructor
r15Query.BlockyRigVersion = function()
	local v : BlockyRigVersion = {
		Avatar2_0 = 0,
		rig_2016 = 1,
		rig_2021 = 2,
		ugc = 3
	}
	return v
end

return r15Query
