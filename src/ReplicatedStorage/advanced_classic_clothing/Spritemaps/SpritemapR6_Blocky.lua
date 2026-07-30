--[[

     @@@ MESHED R6 DEPRECIATION @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
     As of 1.4, Meshed rigs are no longer supported. The only R6 rig left supported is Blocky.
     Attempting to use this spritemap modulescript in older versions of ACC would result in an error,
     Trying to force this spritemap to a meshed R6 will not work and would cause an error.
	 @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@

]]

local spritesheet = {}

--[[
[V1.4 Depreciated] The fake R6 rig (ACC rig) is mainly used for the Blocky character. If you
want to change the orientation of any bodypart or displace them using CFrames,
you can edit the keys below.

The way the fake rigs are attached is by using RigidConstraints and the CFrame below
are applied on Attachment0 of the RigidConstraint

You can change the values below if something don't look right or create some of the
most cursed R6 rigs in ROBLOX.

This property no longer functions on ACC 1.6+, Use the FakeRig property instead.

]]
spritesheet.ACCRigPartCFrameR6 = function()
	return {
		["Torso"] = CFrame.Angles(0,math.rad(180),0),
		["Left Leg"] = CFrame.Angles(0,math.rad(180),0),
		["Right Leg"] = CFrame.Angles(0,math.rad(180),0),
		["Left Arm"] = CFrame.Angles(0,math.rad(180),0),
		["Right Arm"] = CFrame.Angles(0,math.rad(180),0),
	}
end

--[[
[V1.6] Currently applies to R6/R15 blocky, This creates fake body parts which is used to fix
incorrectly rotated clothing textures especially on the bottom hands and feet
Blocy rig also includes simililar/identical reuploads of the default Blocky rigs such as those
"mini" rigs.

FakeRig entry contains the name of the body part which is to be created. Each key has a another KV
pair. Currently there is only a CFrame which is used to offset/rotate the fake body part.

The real body part would be invisible while the fake body part would remain visible.

TextureReversePolarityR15 contains a table per body part which states if the NormalId (the side of which
the texture should be on) should be on the opposite side (reversed)

e.g. If Enum.NormalId.Left is specified, it would flip to Enum.NormalId.Right

Note that TextureReversePolarityR15 will not apply to R6 rigs.

]]

spritesheet.fakeRig = function()
	return {
		FakeRig = {
			["Torso"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["Left Leg"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["Right Leg"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["Left Arm"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["Right Arm"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["LeftLeg"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["RightLeg"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["LeftArm"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
			["RightArm"] = {
				["CFrame"] = CFrame.Angles(0, math.rad(180), 0)
			},
		},
	}
end

spritesheet.clothing = function()
	return {
		["shirt"] = {
			"Torso",
			"Left Arm",
			"Right Arm",
		},
		["pants"] = {
			"Torso",
			"Left Leg",
			"Right Leg",
		}
	}
end

return spritesheet

