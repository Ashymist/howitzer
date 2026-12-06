ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.Category = "Howitzer"

ENT.PrintName = "Strategic Table"
ENT.Author = "inc"
ENT.Purpose = "Coordinate howitzer strikes"

ENT.Spawnable = true

function GetRotatedVector(vector, angle)
    degrees = math.rad(angle)

    local x = vector.x
    local y = vector.y
    local z = vector.z

    return Vector(x*math.cos(degrees)-y*math.sin(degrees), 
                                x*math.sin(degrees)+y*math.cos(degrees),
                                z)
end