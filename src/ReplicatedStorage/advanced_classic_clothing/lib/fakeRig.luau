--[[

###########     ########
############    ########
   ##    ####   ## 
   ##    #####  ########
   ##    ## ### ########
   ##    ##  #####
   ##    ##   ##########
   ##    ##    #########

This library unifies the function of both r6Fix and r15FeetFix into one module which together creates a fake rig which
overrides the body parts B2C would use to apply textures which was set by the Spritemap modulescript.

This module replaces the existing r6Fix module and removes the r15FeetFix module (which has only been around for a FEW DAYS!)

]]

const _BLOCKYRIG_R6 = {
	["LeftArm"] = "rbxassetid://82557091159947",
	["RightArm"] = "rbxassetid://131826949635623",
	["LeftLeg"] = "rbxassetid://109302786609504",
	["RightLeg"] = "rbxassetid://93063343924594",
	["Torso"] = "rbxassetid://76316612146587"
}

const _BODYPARTNAMETOENUM_R6 = {
    ["Left Arm"] = Enum.BodyPart.LeftArm,
    ["Right Arm"] = Enum.BodyPart.RightArm,
    ["Left Leg"] = Enum.BodyPart.LeftLeg,
    ["Right Leg"] = Enum.BodyPart.RightArm,
    ["Torso"] = Enum.BodyPart.Torso
}
local runservice = game:GetService("RunService")
local r15BlockyVersion = require(script.Parent.r15BlockyVersion)

local _UNIFIED_RIG = false                          -- Don't change this here, there is a const named _UNIFIED_RIG (set to false). This makes sure that the same fake rig is used for the server and client.

const _FOLDER_NAME = "FakeRig"

local fakeRig = {}
fakeRig.__index = fakeRig

function isCLientOrServer()
    if _UNIFIED_RIG == true then
        return "Unified"
    end
    if runservice:IsClient() then
        return "Client"
    end
    return "Server"
end

function fakeRig:SetUnified()
    if _UNIFIED_RIG == false then
        _UNIFIED_RIG = true
    end
end

function fakeRig:FakeRigFolderExists(humanoid : Humanoid)
    local character = humanoid.Parent
    return character:FindFirstChild(string.format("%s_%s",_FOLDER_NAME,isCLientOrServer())) ~= nil
end

--[[
This will either create a blank fakeRig folder (with no parts in it) or retrieves a folder with an already existing fakeRig folder.
Use FakeRigFolderExists() : boolean to check if there is a fake rig already created
]]
function fakeRig:createOrGetFakePartsFolder(humanoid : Humanoid)
    const character = humanoid.Parent
    local found = character:FindFirstChild(string.format("%s_%s",_FOLDER_NAME,isCLientOrServer()))
    if found then
        return found
    else
        if runservice:IsClient() == true and isCLientOrServer() == "Unified" then
            error("[Advanced Classic Clothing] FakeRig can only be created on the server when Unified fake rig is enabled.")
        else
            local fakeRigFolder = Instance.new("Folder")
            fakeRigFolder.Name = string.format("%s_%s",_FOLDER_NAME,isCLientOrServer())
            fakeRigFolder.Parent = character
            return fakeRigFolder
        end
    end
end

function createFakeRigJoints(realBodyPart : MeshPart,fakeBodyPart : MeshPart,CFrameOffset : CFrame)
    local attachment0,attachment1 = realBodyPart:FindFirstChild("FakeRigCentreAttachment") or Instance.new("Attachment"),Instance.new("Attachment")
    attachment0.Name = "FakeRigCentreAttachment"
    attachment1.Name = "FakeRigAttachment"
    attachment0.Parent = realBodyPart
    attachment1.Parent = fakeBodyPart
    attachment0.CFrame = CFrameOffset
    local rigidConstraint = Instance.new("RigidConstraint")
    rigidConstraint.Attachment0 = attachment0
    rigidConstraint.Attachment1 = attachment1
    rigidConstraint.Parent = fakeBodyPart
end

function r6_queryMeshRigs(humanoid : Humanoid)
    local character = humanoid.Parent
    local mesh_list = {}
    if humanoid.RigType == Enum.HumanoidRigType.R6 then
        for _,characterMesh in pairs(character:GetChildren()) do
            if characterMesh:IsA("CharacterMesh") then
                local bodyPart : Enum.BodyPart = characterMesh.BodyPart
                if not(mesh_list[bodyPart.Name]) then
                    mesh_list[bodyPart.Name] = characterMesh
                end
            end
        end
    end
    return mesh_list
end


function r6_isMeshedRig(humanoid : Humanoid,meshPart : Part)
    local foundMeshedRigs = r6_queryMeshRigs(humanoid)
    local bodyPartEnum = _BODYPARTNAMETOENUM_R6[meshPart.Name]
    if bodyPartEnum then
        if foundMeshedRigs[bodyPartEnum.Name] then
            return true
        end
    end
    return false
end

function r6_createFakeBodyPart(meshId : string,realBodyPart : Part)
    local fakePart = Instance.new("Part")
    local specialMesh = Instance.new("SpecialMesh")
    specialMesh.Parent = fakePart
    specialMesh.MeshId = meshId
    fakePart.Size = realBodyPart.Size
    fakePart.Name = realBodyPart.Name
    return fakePart
end

-- R6 blocky works a little differently where it creates a new fake rig using UV mapped meshes.
function createFakeBodyPartToCharacter(fakeRigFolder : Folder,humanoid : Humanoid,bodyPartName : string,CFrameOffset : CFrame)
    const character = humanoid.Parent

    local realBodyPart = character:FindFirstChild(bodyPartName)
    local fakePartExists = fakeRigFolder:FindFirstChild(bodyPartName)
    local fakeBodyPart = nil
    if realBodyPart and not(fakePartExists) then
        if humanoid.RigType == Enum.HumanoidRigType.R15 then
            if r15BlockyVersion:isPartR15Blocky(humanoid, Enum.BodyPartR15[bodyPartName]) then
                fakeBodyPart = realBodyPart:Clone()
                fakeBodyPart:ClearAllChildren()
                fakeBodyPart.Anchored = true
                createFakeRigJoints(realBodyPart, fakeBodyPart,CFrameOffset)
            end
        else -- R6
            local BodyPartEnum = _BODYPARTNAMETOENUM_R6[bodyPartName]
            if BodyPartEnum then
                local meshId = _BLOCKYRIG_R6[BodyPartEnum.Name] -- asset id of the UV mapped rig
                local isMeshedRig = r6_isMeshedRig(humanoid, realBodyPart)
                if meshId and isMeshedRig == false then
                    fakeBodyPart = r6_createFakeBodyPart(meshId,realBodyPart)
                    createFakeRigJoints(realBodyPart, fakeBodyPart, CFrameOffset)
                elseif isMeshedRig == true then
                    warn("[Advanced Classic Clothing] The R6 rig " .. bodyPartName .. " is a mesh rig which is not supported by B2C")
                end
            end
        end
    end
    if fakeBodyPart then
        fakeBodyPart.CanCollide = false
        fakeBodyPart.Anchored = false
        fakeBodyPart.Massless = true
        fakeBodyPart.Parent = fakeRigFolder
        fakeBodyPart.Material = Enum.Material.SmoothPlastic
        fakeBodyPart.Color = realBodyPart.Color
        fakeBodyPart:SetAttribute("FakeRig",true)
        realBodyPart.Transparency = 1
    end
end

function fakeRig:CreateFakeRigFromConfiguration(humanoid : Humanoid,config)
    const fakeRigFolder = fakeRig:createOrGetFakePartsFolder(humanoid)
    if fakeRigFolder then
        for bodyPartName : string,data in config do
            local cframe : CFrame = data["CFrame"]
            createFakeBodyPartToCharacter(fakeRigFolder, humanoid, bodyPartName, cframe)
        end 
    end
    return fakeRigFolder
end

function fakeRig:queryFakeBodyParts(humanoid : Humanoid)
    local foundFakeRigParts = {}
    local fakeRigFolderExists = fakeRig:FakeRigFolderExists(humanoid)
    if fakeRigFolderExists then
       for _,foundParts : BasePart in pairs(fakeRig:createOrGetFakePartsFolder(humanoid):GetChildren()) do
            local isFakeRig = foundParts:GetAttribute("FakeRig")
            if isFakeRig then
                table.insert(foundFakeRigParts,foundParts)
            end
        end
    end
    return foundFakeRigParts
end

function fakeRig:DestroyIfEmpty(humanoid)
    local allbodyParts = fakeRig:queryFakeBodyParts(humanoid)
    for _,currentBodyPart in allbodyParts do
        local realBodyPart = humanoid.Parent:FindFirstChild(currentBodyPart.Name)
        if currentBodyPart:FindFirstChildWhichIsA("Texture") == nil then
            if realBodyPart then
                realBodyPart.Transparency = currentBodyPart.Transparency
            end
            currentBodyPart:Destroy()
        end
    end
    if #fakeRig:queryFakeBodyParts(humanoid) == 0 then
        fakeRig:createOrGetFakePartsFolder(humanoid):Destroy()
    end
end


return fakeRig