include("shared.lua")

local camPos = nil
local strategicActive = false
local camAngles = Angle(0,0,0)

net.Receive("start_strategic_view", function(len)
    camPos = net.ReadVector()
    strategicActive = true
end)

hook.Add( "CalcView", "StrategicView", function( ply, pos, angles, fov )
    if not strategicActive then return end
	local view = {
		origin = camPos,
		angles = Angle(90,0,0)+camAngles,
		fov = fov,
		drawviewer = true
	}
	return view
end )

hook.Add( "PlayerButtonDown", "PlayerButtonDownWikiExample2", function( ply, button )
	if strategicActive and button == KEY_F  then
        strategicActive = false
        net.Start("stop_strategic_view")
        net.SendToServer()
    end

end)

hook.Add("InputMouseApply", "testMouseWheel", function(cmd, x, y, ang)
    if strategicActive and cmd:GetMouseWheel() > 0 then 
        camPos = camPos + Vector(0,0,-1.5)
    elseif strategicActive and cmd:GetMouseWheel() < 0 then
        camPos = camPos + Vector(0,0,1.5)
    end 
end)


function GetRotatedVector(vector, angle)
    degrees = math.rad(angle)

    local x = vector.x
    local y = vector.y
    local z = vector.z

    return Vector(x*math.cos(degrees)-y*math.sin(degrees), 
                                x*math.sin(degrees)+y*math.cos(degrees),
                                z)
end


hook.Add("Think","bran", function()
    local ply = LocalPlayer()
    if strategicActive then 
        if input.IsKeyDown(KEY_W) then
            camPos = camPos + GetRotatedVector(Vector(0.3,0,0), camAngles.y)
        end
        if input.IsKeyDown(KEY_S) then 
            camPos = camPos + GetRotatedVector(Vector(-0.3,0,0), camAngles.y)
        end
        if input.IsKeyDown(KEY_A) then 
            camPos = camPos + GetRotatedVector(Vector(0,0.3,0), camAngles.y)
        end
        if input.IsKeyDown(KEY_D) then 
            camPos = camPos + GetRotatedVector(Vector(0,-0.3,0), camAngles.y)
        end
        if input.IsKeyDown(KEY_E) then 
            camAngles = camAngles + Angle(0,-0.7,0)
        end
        if input.IsKeyDown(KEY_Q) then 
            camAngles = camAngles + Angle(0,0.7,0)
        end
    end
end)

function CreateGridPoints(origin, normalizedTopLeftCorner, angle, rows)
    local columns = rows

	local matrix = {}

    for i = 1, rows+1 do 
        matrix[i] = {}
    end

    height = normalizedTopLeftCorner.Y*2
    width = math.abs(normalizedTopLeftCorner.X)*2

    heightStep = height/rows
    widthStep = width/columns

    pointPos = normalizedTopLeftCorner
    for i = 1, rows+1 do
        for j =1, columns+1 do
            matrix[i][j] = pointPos
            pointPos = pointPos + Vector(widthStep,0,0)
        end
        pointPos = normalizedTopLeftCorner + Vector(0, -i * heightStep)
    end

    for i = 1, rows+1 do
        for j =1, columns+1 do
            matrix[i][j] = origin + GetRotatedVector(matrix[i][j], angle)
        end
    end

    return matrix
end

function DrawGrid(matrix)

    for row = 1, #matrix do 
        startPoint = 1
        endPoint = #matrix[row]
        render.DrawLine(matrix[row][startPoint], matrix[row][endPoint], Color(255,255,255), false)
    end

    for column = 1, #matrix[1] do 
        startPoint = 1
        endPoint = #matrix
        render.DrawLine(matrix[startPoint][column], matrix[endPoint][column], Color(255,255,255), false)
    end
end



function ENT:Draw()
	self:DrawModel()
	local origin = self:GetPos()
	local angle = self:GetAngles()

    local rotation = angle.y
    
    local normalizedCorner1 = Vector(26,27,36.3)
    local normalizedCorner2 = Vector(-26,27,36.3)

    cornerPos1 = origin + GetRotatedVector(normalizedCorner1, rotation)
    cornerPos2 = origin + GetRotatedVector(normalizedCorner2, rotation)
    
    render.DrawLine(origin, cornerPos1, Color(255,255,255), true)
    render.DrawLine(origin, cornerPos2, Color(255,0,0), true)

    matrix = CreateGridPoints(origin, normalizedCorner2, rotation, 5)
    DrawGrid(matrix)
end

