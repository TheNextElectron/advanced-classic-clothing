const _faces = {
	[Enum.NormalId.Front.Name] = {"X","Y"},
	[Enum.NormalId.Back.Name] = {"X","Y"},
	[Enum.NormalId.Top.Name] = {"X","Z"},
	[Enum.NormalId.Bottom.Name] = {"X","Z"},
	[Enum.NormalId.Left.Name] = {"Z","Y"},
	[Enum.NormalId.Right.Name] = {"Z","Y"},
}

const _ValToNormalId = {
	[0] = Enum.NormalId.Right,
	[1] = Enum.NormalId.Top,
	[2] = Enum.NormalId.Back,
	[3] = Enum.NormalId.Left,
	[4] = Enum.NormalId.Bottom,
	[5] = Enum.NormalId.Front
}


local module = {
}

function module:get2dObjectSize(object : BasePart,face : Enum.NormalId)
	if object then
		local nIdAxis = _faces[face.Name]
		if nIdAxis then
			local x = nIdAxis[1]
			local y = nIdAxis[2]
			local objectSize = object.Size

				
			return Vector2.new(objectSize[x],objectSize[y])
		else
			warn("axis not found")
		end
	end
end

function module:ReversePolarity(normalId : Enum.NormalId)
	local reversed =  _ValToNormalId[(normalId.Value + 3) % (#_ValToNormalId + 1)]
	return reversed
end

return module
