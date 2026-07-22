--[[

This library unifies the function of both r6Fix and r15FeetFix into one module which together creates a fake rig which
overrides the body parts B2C would use to apply textures which was set by the Spritemap modulescript.

]]


local RunService = game:GetService("RunService")
local _UNIFIED_RIG = false                          -- Don't change this here, there is a const named _UNIFIED_RIG (set to false). This makes sure that the same fake rig is used for the server and client.

const _FOLDER_NAME = "FakeRig"

local fakeRig = {}
fakeRig.__index = fakeRig

function isCLientOrServer()
    if _UNIFIED_RIG == true then
        return "Unified"
    end
    if RunService:IsClient() then
        return "Client"
    end
    return "Server"
end

function fakeRig:SetUnified()
    if _UNIFIED_RIG == false then
        _UNIFIED_RIG = true
    end
end

function fakeRig:createOrGetFakePartsFolder(humanoid : Humanoid)
    const character = humanoid.Parent
    local found = character:FindFirstChild(string.format("%s_%s",_FOLDER_NAME,isCLientOrServer()))
    if found then
        return found
    else
        local fakeRigFolder = Instance.new("Folder")
        fakeRigFolder.Name = string.format("%s_%s",_FOLDER_NAME,isCLientOrServer())
        fakeRigFolder.Parent = character
        return fakeRigFolder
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

function createFakeBodyPartToCharacter(fakeRigFolder : Folder,humanoid : Humanoid,bodyPartName : string,CFrameOffset : CFrame)
    const character = humanoid.Parent

    local MeshPart = character:FindFirstChild(bodyPartName)
    local fakePartExists = fakeRigFolder:FindFirstChild(bodyPartName)
    if MeshPart and not(fakePartExists) then
        local clone = MeshPart:Clone()
        clone:ClearAllChildren()
        clone.Anchored = true
        createFakeRigJoints(MeshPart, clone,CFrameOffset)
        MeshPart.Transparency = 1
        clone.Parent = fakeRigFolder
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

return fakeRig