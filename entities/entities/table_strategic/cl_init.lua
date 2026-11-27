include("shared.lua")

function ENT:Draw()
	self:DrawModel()
	local pos = self:GetPos()
	local angle = self:GetAngles()
	local size = Vector(1,1,1)
	cornerPos1 = Vector(-26,-26,36.1)
	cornerPos2 = Vector(26,26,36.1)
	local color = Color(150,0,0,255)
	render.SetColorMaterial()
	render.DrawBox(pos,angle,cornerPos1,cornerPos2,color)
end