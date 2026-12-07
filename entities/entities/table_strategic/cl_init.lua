include("shared.lua")

local camPos = nil
local tableCamBoundRadius = 100
local tableOrigin = nil
local strategicActive = false
local camAngles = Angle(0,0,0)
local tableHeight = 40
local tableCorner = nil
local tableAngles = nil
local matrix = nil

local arrowStart = nil
local arrowEnd = nil
local drawingArrow = false
local arrows = {}

local subGridMousePos = nil

local activeUndo = false

net.Receive("start_strategic_view", function(len)
    camAngles = Angle(0,0,0)
    camPos = net.ReadVector()
    tableOrigin = net.ReadVector()
    tableCorner = net.ReadVector()
    tableAngles = net.ReadAngle()
    strategicActive = true
    print(LocalPlayer():GetAngles().y)
    camAngles = camAngles + Angle(0,LocalPlayer():GetAngles().y,0) + Angle(70,0,0)
    print(camAngles)
    gui.EnableScreenClicker(true)
end)

net.Receive("send_matrix_data", function(len)
    matrix = net.ReadTable(false)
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
    if  string.find( bind, "undo" ) and strategicActive  then
        if activeUndo then 
            table.remove(arrows)
            activeUndo = false
        end
		return true
	end
end )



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

        if not input.IsKeyDown(KEY_Z) then 
            activeUndo = true
        end
    end
end)



function DrawGrid(matrix)

    for row = 1, #matrix, 10 do 
        startPoint = 1
        endPoint = #matrix[row]
        render.DrawLine(matrix[row][startPoint], matrix[row][endPoint], Color(255,255,255,40), false)
    end

    for column = 1, #matrix[1],10 do 
        startPoint = 1
        endPoint = #matrix
        render.DrawLine(matrix[startPoint][column], matrix[endPoint][column], Color(255,255,255,40), false)
    end
end

hook.Add("GUIMousePressed", "mouse_pressed", function(mouseCode, aimVector)
    if not strategicActive then return end
    local mouseX, mouseY = input.GetCursorPos()
    local direction = gui.ScreenToVector(mouseX, mouseY)

    local tr = util.TraceLine( {
            start = camPos,
            endpos = camPos + direction * 10000,
            filter = LocalPlayer()
        } )

    arrowStart = tr.HitPos
    drawingArrow = true
end)

hook.Add("GUIMouseReleased", "mouse_released", function(mouseCode, aimVector)
    if not strategicActive then return end
    drawingArrow = false
    arrows[#arrows+1] = {}
    arrows[#arrows][1] = arrowStart
    arrows[#arrows][2] = arrowEnd
end)

function DrawArrow(arrowStart, arrowEnd)
    render.DrawLine(arrowStart, arrowEnd, Color(255,0,0), false)
    distance = arrowStart:Distance(arrowEnd)
    arrowHead = ((arrowStart - arrowEnd)/distance)
    render.DrawLine(arrowEnd, arrowEnd + GetRotatedVector(arrowHead, 30), Color(255,0,0), false)
    render.DrawLine(arrowEnd, arrowEnd + GetRotatedVector(arrowHead, -30), Color(255,0,0), false)
end

function GetSubGridSquare(subGridMousePos, origin, normalizedCorner, cellSize , angle)
    normalizedMousePos = GetRotatedVector(subGridMousePos - origin, -angle)
    gridColumn = math.Clamp(math.floor(math.abs(normalizedMousePos.X - normalizedCorner.X) / cellSize)+1,1,51)
    gridRow = math.Clamp(math.floor(math.abs(normalizedCorner.Y - normalizedMousePos.Y) / cellSize)+2,1,51)
    return gridRow, gridColumn
end

function DrawSubGridSquare(gridRow,gridColumn, matrix)
    
    render.DrawLine(matrix[gridRow][gridColumn],matrix[gridRow-1][gridColumn], Color(255,255,255), false)
    render.DrawLine(matrix[gridRow-1][gridColumn],matrix[gridRow-1][gridColumn+1], Color(255,255,255), false)
    render.DrawLine(matrix[gridRow-1][gridColumn+1],matrix[gridRow][gridColumn+1], Color(255,255,255), false)
    render.DrawLine(matrix[gridRow][gridColumn+1],matrix[gridRow][gridColumn], Color(255,255,255), false)
end



function ENT:Draw()
	self:DrawModel()
    if matrix then DrawGrid(matrix) end

    if drawingArrow then 
        local mouseX, mouseY = input.GetCursorPos()
        local direction = gui.ScreenToVector(mouseX, mouseY)

        local tr = util.TraceLine( {
                start = camPos,
                endpos = camPos + direction * 10000,
                filter = LocalPlayer()
            } )
            
        arrowEnd = tr.HitPos

        DrawArrow(arrowStart,arrowEnd)
    end

    if strategicActive then
        local mouseX, mouseY = input.GetCursorPos()
        local direction = gui.ScreenToVector(mouseX, mouseY)

        local tr = util.TraceLine( {
                start = camPos,
                endpos = camPos + direction * 10000,
                filter = LocalPlayer()
            } )
            
        subGridMousePos = tr.HitPos
        if math.abs(tableOrigin.Z+tableHeight - subGridMousePos.Z) < 20 then 
            local gridRow, gridColumn = GetSubGridSquare(subGridMousePos, tableOrigin, tableCorner, (tableCorner.X*-2)/50, tableAngles.y)
            DrawSubGridSquare(gridRow, gridColumn, matrix)

            cam.Start3D2D(matrix[gridRow][gridColumn], tableAngles, 0.03)
                draw.SimpleText( math.fmod((gridRow-2),10) .. ":" .. math.fmod((gridColumn-1),10), "DermaDefault", 0,0, color_white )
            cam.End3D2D()
        end
        
        
    end

    if arrows then
        for i=1, #arrows do
            DrawArrow(arrows[i][1],arrows[i][2])
        end
    end

end

