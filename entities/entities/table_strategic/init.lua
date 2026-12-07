AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")

include("shared.lua")

util.AddNetworkString( "start_strategic_view" )
util.AddNetworkString( "stop_strategic_view" )
util.AddNetworkString("send_matrix_data")

local normalizedCorner2 = Vector(-26,26,36.3)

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
    local angle = self:GetAngles()
	net.Start("start_strategic_view")
	net.WriteVector(self:GetPos()+Vector(0,0,80))
	net.WriteVector(self:GetPos())
    net.WriteVector(normalizedCorner2)
    net.WriteAngle(angle)
	net.Send(activator)

	phys = self:GetPhysicsObject()
	phys:EnableMotion(false)
	activator:Freeze(true)
end

function CreateGridPoints(origin, normalizedTopLeftCorner, angle, rows)
    local columns = rows

	local matrix = {}

    for i = 1, rows*10+1 do 
        matrix[i] = {}
    end

    height = normalizedTopLeftCorner.Y*2
    width = math.abs(normalizedTopLeftCorner.X)*2

    heightStep = height/(rows*10)
    widthStep = width/(columns*10)

    pointPos = normalizedTopLeftCorner
    for i = 1, rows*10+1 do
        for j =1, columns*10+1 do
            matrix[i][j] = pointPos
            pointPos = pointPos + Vector(widthStep,0,0)
        end
        pointPos = normalizedTopLeftCorner + Vector(0, -i * heightStep)
    end

    for i = 1, rows*10+1 do
        for j =1, columns*10+1 do
            matrix[i][j] = origin + GetRotatedVector(matrix[i][j], angle)
        end
    end

    return matrix
end

function ENT:Think()
	local origin = self:GetPos()
	local angle = self:GetAngles()

    local rotation = angle.y
    
    local normalizedCorner1 = Vector(26,27,36.3)
    

    cornerPos1 = origin + GetRotatedVector(normalizedCorner1, rotation)
    cornerPos2 = origin + GetRotatedVector(normalizedCorner2, rotation)

    matrix = CreateGridPoints(origin, normalizedCorner2, rotation, 5)
	net.Start("send_matrix_data")
	net.WriteTable(matrix, false)
	net.Broadcast()
end