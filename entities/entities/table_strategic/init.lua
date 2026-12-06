AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

include("shared.lua")

util.AddNetworkString( "start_strategic_view" )
util.AddNetworkString( "stop_strategic_view" )

net.Receive("stop_strategic_view", function(len,ply)
    ply:Freeze(false)
end)

function ENT:Initialize()
	self:SetModel("models/props_interiors/table_cafeteria.mdl")
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	
	local phys = self:GetPhysicsObject()
	
	if (IsValid(phys)) then
		phys:Wake()
	end
end

function ENT:SpawnFunction(ply, tr, ClassName)
	local SpawnPos = ply:GetShootPos() + ply:GetForward() * 80
	
	local ent = ents.Create(ClassName)
	ent:SetPos(SpawnPos)
	ent:Spawn()
	ent:Activate()
	
	
	return ent
end

function ENT:Use(activator, caller)
	print("i am used")
	net.Start("start_strategic_view")
	net.WriteVector(self:GetPos()+Vector(0,0,80))
	net.WriteVector(self:GetPos())
	net.Send(activator)

	phys = self:GetPhysicsObject()
	phys:EnableMotion(false)
	activator:Freeze(true)
end

function ENT:Think()
	
end