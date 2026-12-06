include("shared.lua")

local camPos = nil
local tableCamBoundRadius = 100
local tableOrigin = nil
local strategicActive = false
local camAngles = Angle(0,0,0)
local tableHeight = 38

net.Receive("start_strategic_view", function(len)
    camAngles = Angle(0,0,0)
    camPos = net.ReadVector()
    tableOrigin = net.ReadVector()
    strategicActive = true
    print(LocalPlayer():GetAngles().y)
    camAngles = camAngles + Angle(0,LocalPlayer():GetAngles().y,0) + Angle(90,0,0)
    print(camAngles)
    gui.EnableScreenClicker(true)
end)

hook.Add( "CalcView", "StrategicView", function( ply, pos, angles, fov )
    if not strategicActive then return end
	local view = {
		origin = camPos,
		angles = camAngles,
		fov = fov,
		drawviewer = true
	}
    
	return view
end )

function IsVectorWithinBounds(origin, vector, r, tableHeight)
    normalized = vector - origin
    print(normalized:LengthSqr(), math.pow(r,2))
    if normalized:LengthSqr() < math.pow(r,2) and normalized.Z > tableHeight then
        return true
    else
        return false
    end
end

hook.Add( "PlayerButtonDown", "PlayerButtonDownWikiExample2", function( ply, button )
	if strategicActive and button == KEY_F  then
        strategicActive = false
        net.Start("stop_strategic_view")
        net.SendToServer()
        gui.EnableScreenClicker(false)
    end

end)

hook.Add( "CreateMove", "fafawefafwf", function()
	if strategicActive and input.WasMousePressed( MOUSE_WHEEL_UP)  then 
        local nextPos =  camPos + Vector(0,0,-1.5)
        if IsVectorWithinBounds(tableOrigin, nextPos, tableCamBoundRadius, tableHeight) then
            camPos = nextPos
        end 
    end
    if strategicActive and input.WasMousePressed( MOUSE_WHEEL_DOWN)  then 
        local nextPos =  camPos + Vector(0,0,1.5)
        if IsVectorWithinBounds(tableOrigin, nextPos, tableCamBoundRadius, tableHeight) then
            camPos = nextPos
        end 
    end
end )

hook.Add( "PlayerBindPress", "PlayerBindPressExample", function( ply, bind, pressed )
	if  string.find( bind, "+menu" ) and strategicActive  then
		return true
	end
    if  string.find( bind, "invnext" ) and strategicActive  then
		return true
	end
    if  string.find( bind, "invprev" ) and strategicActive  then
		return true
	end
end )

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
            local nextPos =  camPos + GetRotatedVector(Vector(0.3,0,0), camAngles.y)
            if IsVectorWithinBounds(tableOrigin, nextPos, tableCamBoundRadius, tableHeight) then
                camPos = nextPos
            end
        end
        if input.IsKeyDown(KEY_S) then 
            local nextPos =  camPos + GetRotatedVector(Vector(-0.3,0,0), camAngles.y)
            if IsVectorWithinBounds(tableOrigin, nextPos, tableCamBoundRadius, tableHeight) then
                camPos = nextPos
            end
        end
        if input.IsKeyDown(KEY_A) then 
            local nextPos =  camPos + GetRotatedVector(Vector(0,0.3,0), camAngles.y)
            if IsVectorWithinBounds(tableOrigin, nextPos, tableCamBoundRadius, tableHeight) then
                camPos = nextPos
            end
        end
        if input.IsKeyDown(KEY_D) then
            local nextPos =  camPos + GetRotatedVector(Vector(0,-0.3,0), camAngles.y)
            if IsVectorWithinBounds(tableOrigin, nextPos, tableCamBoundRadius, tableHeight) then
                camPos = nextPos
            end
        end
        if input.IsKeyDown(KEY_E) then 
            camAngles = camAngles + Angle(0,-0.7,0)
            print(camAngles)
        end
        if input.IsKeyDown(KEY_Q) then 
            camAngles = camAngles + Angle(0,0.7,0)
            print(camAngles)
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

