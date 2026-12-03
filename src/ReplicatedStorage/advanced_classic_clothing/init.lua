const _VERSION = "1.7"
local _SPRITEMAP = { -- enter a custom spritemap script here
	["R6"] = script.Spritemaps.SpritemapR6_Blocky,				-- blocky R6
	["R15"] = script.Spritemaps.SpritemapR15,					-- generic R15
	["R15_dogu15"] = script.Spritemaps.SpritemapR15_dogu15, 	-- R15 dogu15 rig, see 1.31 minor update.
}
-- i might turn this into a type l8tr
local textureProperties = {
	OffsetStudsU = "OffsetStudsU",
	OffsetStudsV = "OffsetStudsV",
	StudsPerTileU = "StudsPerTileU",
	StudsPerTileV = "StudsPerTileV",
	ZIndex = "ZIndex",
	Color3 = "Color3",
	Transparency = "Transparency",
	ColorMap = "ColorMap",
	Texture = "ColorMap",
	Face = "Face"
}

local _debug = false --									<-- set to true to enable debug prints
local _unifiedFakeRig = false	--						<-- [V1.6] ACC will use the same fake rig for use by ACC for both server and client
--															If this is set to true, ACC would error if the client attempts to create clothing
--															To resolve this, you can require the FakeRig modulescript on a serversided script and call createOrGetFakePartsFolder()
--															Make sure the server creates the fake rig BEFORE creating clothing client sided!

local _spritesheet = require(script.spritesheet_applicator)			-- the spritesheet applicator
local faceSide = require(script.spritesheet_applicator.faceSide)	-- get the 2d plane size from a 3d object from zindex
local fakeRig = require(script.lib.fakeRig)							-- creates a fake blocky rig for both R6 and R15 (mainly to fix bugs and provide customisation)

local output = function(t)
	if _debug == true then
		local m = debug.traceback(t)
		print(m)
	end
end

local layered_clothing = {}
layered_clothing.Texture = table.clone(textureProperties)

layered_clothing.__index = layered_clothing


local RES_SCALE = 1				-- advanced (default 1, don't change) - Change resolution scale

if _unifiedFakeRig == true then
	fakeRig:SetUnified()
end

-- [V1.5] Reverses the normal Id to be the opposite of itself for the hands and feet parts for the Blocky rig.
function ReversePolarity(normal_id : Enum.NormalId)
	return faceSide:ReversePolarity(normal_id)
end

-- [V1.5] Ignore property list when replicating changes from the real R15 rig to the fake one

const BASEPART_IGNORE_PROPERTY = {
	"Position",
	"MeshContent",
	"MeshId",
	"TextureID",
	"TextureContent",
	"CFrame",
	"Origin",
	"Mass",
	"Massless",
	"AssemblyMass",
	"JointOffset"
}

layered_clothing.new = function(name : string,imageId,humanoidModel : Model,clothingType : string,optional_spriteMap)
	if humanoidModel then
		clothingType = string.lower(clothingType)

		local humanoid = humanoidModel:FindFirstChildWhichIsA("Humanoid")
		if not humanoid then
			error("[Advanced Classic Clothing] No humanoid found in model")
		end
		-- either autoselect spritemap for the current rig type or load custom one from a ModuleScript or predefined string.
		local _spritemap : {}|Instance = _SPRITEMAP[humanoid.RigType.Name]

		local targetSpriteSheet
		if optional_spriteMap then
			if type(optional_spriteMap) == "string" then
				_spritemap = _SPRITEMAP[optional_spriteMap]
			elseif typeof(optional_spriteMap) == "Instance" then
				if optional_spriteMap.ClassName == "ModuleScript" then
					_spritemap = optional_spriteMap
				else
					error("[Advanced Classic Clothing] The sprite map is not a valid Modulescript")
				end
			end
		end

		if _spritemap then
			targetSpriteSheet = require(_spritemap)
		else
			error("[Advanced Classic Clothing] Unable to find spritesheet name " .. humanoid.RigType.Name .. " Or string " .. optional_spriteMap .. " Not found")
		end

		local _ac = {}

		-- Private variables and constants
		const ObjectId = tostring(math.random(100000,999999))
		const imageSize = (targetSpriteSheet.IMAGE_SIZE or Vector2.new(585,559)) * RES_SCALE
		const spriteMap_loader = _spritesheet.loadImage({imageId = imageId,imageSizePx = imageSize})
		const imageAssets = {}
		const imageAssetsFromBodyPart = {}
		const propertyChangedSignals : {RBXScriptConnection} = {}
		-- spritesheetLoaderMap is clothing texture
		const clothing_assembly = targetSpriteSheet.clothing()[clothingType] or targetSpriteSheet.clothing()["shirt"] -- the clothing type, pants or shirt and any predefined by the spritesheet data e.g. gloves or shoes

		if clothing_assembly == nil then
			error("[Advanced Classic Clothing] Cannot find clothing type " .. clothingType .. ", Clothing type is not case sensitive")
		end

		local fakeRigData
		local currentFakeRig
		local NormalIdReversePolarity

		if targetSpriteSheet["fakeRig"] then
			fakeRigData = targetSpriteSheet.fakeRig()
			currentFakeRig = fakeRig:CreateFakeRigFromConfiguration(humanoid, fakeRigData.FakeRig)
			NormalIdReversePolarity = fakeRigData["TextureReversePolarity"]
		end

		-- private functions

		local addTextureToTable = function(texture : Texture,bodyPart : BasePart)
			local bodyPartName = bodyPart.Name
			if imageAssetsFromBodyPart[bodyPartName] == nil then
				imageAssetsFromBodyPart[bodyPartName] = {}
			end
			table.insert(imageAssets,texture)
			table.insert(imageAssetsFromBodyPart[bodyPartName],texture)
		end

		local disconnectAllPropertySignals = function()
			for _,scriptConnection in propertyChangedSignals do
				scriptConnection:Disconnect()
			end
		end

		if humanoid.RigType.Name == "R6" then
			-- [V1.4/1.6] -- Create fake R6 blocky rig used only for ACC. For each R6 character, there can only be one fake R6 rig for use with ACC.
			if currentFakeRig then
				for _,currentBodyPartName in clothing_assembly do
					local bodyPart = currentFakeRig:FindFirstChild(currentBodyPartName)
					if bodyPart then
						local texture = Instance.new("Texture",bodyPart)
						texture.Texture = imageId
						texture.Name = string.format("%s_%s",name,ObjectId)
						addTextureToTable(texture, bodyPart)
					end
				end
			end
		end

		if humanoid.RigType == Enum.HumanoidRigType.R15 then
			local ss_data = targetSpriteSheet.spritesheet() -- the spritesheet data containing the location and size of the images in pixels
			local ss_negate_offsets
			if targetSpriteSheet["jointsNegateOffsetR15"] then
				ss_negate_offsets = targetSpriteSheet.jointsNegateOffsetR15()
			end
			for _,_bodyPartName in clothing_assembly do
				local body_part_data = ss_data[_bodyPartName]

				local sprite_offset_data		-- get the current offset from the select body part name
				local offsets_normalIds
				local sprite_rotation
				if ss_negate_offsets and ss_negate_offsets[_bodyPartName] then
					sprite_offset_data = ss_negate_offsets[_bodyPartName].offset
					offsets_normalIds = ss_negate_offsets[_bodyPartName].appliesToNormalId
					sprite_rotation = ss_negate_offsets[_bodyPartName].rotation
				end
				local character_body_part = humanoidModel:FindFirstChild(_bodyPartName)
				local fake_character_body_part = nil
				if currentFakeRig then
					fake_character_body_part = currentFakeRig:FindFirstChild(_bodyPartName)
				end
				if body_part_data and character_body_part then
					for _sidename,currentSpriteData in body_part_data do
						local normalid = currentSpriteData.normalid
						local offset = currentSpriteData.offset * RES_SCALE
						local size = currentSpriteData.size * RES_SCALE
						
						
						--[V1.5] Applies the opposite direction of the texture (except Top and Bottom) on the hands and feet and create events which applies changes from the real rig to the fake rig.
						if fake_character_body_part then
							if NormalIdReversePolarity then
								local reversableNormalIds = NormalIdReversePolarity[_bodyPartName]
								if reversableNormalIds then
									local normalIdTarget = table.find(reversableNormalIds, normalid)
									if normalIdTarget ~= nil then
										normalid = ReversePolarity(normalid)
									end
								end
							end
							
							character_body_part.Changed:Connect(function(property)
								if table.find(BASEPART_IGNORE_PROPERTY,property) == nil then
									if fake_character_body_part then
										fake_character_body_part[property] = character_body_part[property]
									end
								end
							end)
						end
						-- get target body size from the normalid

						local object_size_2d = faceSide:get2dObjectSize(character_body_part,normalid) -- returns a 2d vector cross section for the current side of the body part

						local centreMeshImage = Vector2.zero
						centreMeshImage = object_size_2d / 2 -- for some reason the image appears centred if the part is a mesh so divide the 2d cross section by 2 to resolve -- this weird issue also showed up on the CRT model (the screen is curved) which is why the applicator has an offset parameter already

						if object_size_2d and offset and size then

						-- [V1.1] Modify sprite image offset and size with negate offsets (remove streched image on R15 joints)

						if sprite_offset_data then
							local top = (sprite_offset_data[1] or 0) * RES_SCALE
							local bottom = (sprite_offset_data[2] or 0) * RES_SCALE
							local left = (sprite_offset_data[3] or 0) * RES_SCALE
							local right = (sprite_offset_data[4] or 0) * RES_SCALE
							if table.find(offsets_normalIds,normalid) then
								-- calculate top left sides
								offset = offset - Vector2.new(left,top)
								size = size + Vector2.new(left,top)
								--calculate bottom right sides
								size = size + Vector2.new(right,bottom)
							end
						end


							local offset_dictionary = {
								offsetStuds = centreMeshImage
							}

							local clothing_sprite = spriteMap_loader:getSpriteIcon(
								offset,
								size,
								object_size_2d,
								offset_dictionary
							)
							if clothing_sprite then
								if offsets_normalIds then
									if table.find(offsets_normalIds, normalid) then
										clothing_sprite.Rotation = sprite_rotation or 0
									end
								end
								clothing_sprite.Parent = fake_character_body_part or character_body_part
								clothing_sprite.Face = normalid
								clothing_sprite.Name = ObjectId .. "_" .. name .. "_" .. _sidename
								addTextureToTable(clothing_sprite, character_body_part)

								-- [V1.2] Update size of sprite image when character proportions changes.
								local sizePropertyChanged = character_body_part:GetPropertyChangedSignal("Size"):Connect(function()
									local newSize_2d = faceSide:get2dObjectSize(character_body_part,normalid)
									if offset_dictionary.offsetStuds ~= Vector2.zero then
										offset_dictionary.offsetStuds = newSize_2d / 2
									end
									spriteMap_loader:UpdateSizeFromAttributes(clothing_sprite,offset,size,newSize_2d,offset_dictionary)
								end)
								table.insert(propertyChangedSignals,sizePropertyChanged)
							end
						end
					end
				else
					output("Cannot find sprite sheet data for " .. _bodyPartName .. " Ignoring")
				end
			end
 		end
		-- This adds events which listens for property changes on the real body part and applies them on the fake body part.
		-- The problem is that to much clothing on a single rig would create too much threads which therefore may bring in a
		-- memory or performance issue, may have to find a fix later.
		if currentFakeRig then
			local createdParts = fakeRig:queryFakeBodyParts(humanoid)
			for _,fakePart in createdParts do
				output("created link to " .. fakePart.Name)
				local realPart = humanoidModel:FindFirstChild(fakePart.Name)
				local propertyChanged = realPart.Changed:Connect(function(propertyName)
					if table.find(BASEPART_IGNORE_PROPERTY, propertyName) == nil then
						fakePart[propertyName] = realPart[propertyName]
					end
				end)
				table.insert(propertyChangedSignals,propertyChanged)
			end
		end

		function _ac:ChangeTextureProperty(property : string,value : any)
			for _,sprites in imageAssets do
				if sprites:IsA("Texture") then
					sprites[property] = value
				end
			end
		end

		function _ac:ChangeTexturePropertyFromBodyPartName(bodyPartName : string,property : string, value : any)
			local textures = _ac:getspriteMap_loadersFromBodyPartName(bodyPartName)
			if textures then
				for _,sprites in textures do
					sprites[property] = value
				end
			end
		end

		function _ac:ChangeZIndex(zindex : number)
			self:ChangeTextureProperty("ZIndex",zindex)
		end

		function _ac:getClothingType()
			return clothingType
		end

		function _ac:DestroyMethods()
			disconnectAllPropertySignals()
			table.clear(_ac)
			return nil
		end

		function _ac:changeResampleMode(resampleMode : Enum.ResamplerMode)
			if table.find(Enum.ResamplerMode:GetEnumItems(),resampleMode) then
				_ac:ChangeTextureProperty("ResampleMode",resampleMode)
			end
		end

		function _ac:changeResampleModeFromBodyPartName(bodyPartName : string,resampleMode : Enum.ResamplerMode)
			if table.find(Enum.ResamplerMode:GetEnumItems(),resampleMode) then
				_ac:ChangeTexturePropertyFromBodyPartName(bodyPartName,"ResampleMode",resampleMode)
			end
		end

		function _ac:Destroy()
			spriteMap_loader:DestroyAllInstances()
			for _,createdTextures in imageAssets do
				if createdTextures then
					createdTextures:Destroy()
				end
			end
			_ac:DestroyMethods()
			fakeRig:DestroyIfEmpty(humanoid)
			return nil
		end

		function _ac:getAllspriteMap_loaders()
			return table.clone(imageAssets)
		end

		function _ac:getspriteMap_loadersFromBodyPartName(bodyPartName : string)
			return table.clone(imageAssetsFromBodyPart[bodyPartName])
		end

		function _ac:getObjectId()
			return ObjectId
		end

		return _ac
	else
		error("[Advanced Classic Clothing] This is not a valid model with a humanoid")
	end
end

function layered_clothing:getSpriteMaps()
	return table.clone(_SPRITEMAP)
end

function layered_clothing:Version()
	return _VERSION
end
return layered_clothing