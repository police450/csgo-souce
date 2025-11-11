include( "shared.lua" )
--include("./csshud.lua")

function GM:SpawnMenuOpen()
    return LocalPlayer():IsAdmin()
end

hook.Add("CreateMove", "TauntMove", function(cmd)
	if (LocalPlayer():GetNWBool("Taunting")) then
		cmd:ClearButtons()
		cmd:ClearMovement()
		return true
	end
end)

function TeamSelection()


	local ply = LocalPlayer()
	local teamframe = vgui.Create("DFrame") --create a frame
	teamframe:SetTitle("Pick A Team") --set the title of the menu 
	local TeamRed = vgui.Create( "DButton", teamframe )
	function TeamRed.DoClick() RunConsoleCommand( "changeteam", 2 ) teamframe:Close() end
	TeamRed:SetPos( 10, 65 )
	TeamRed:SetSize( 130, 20 )
	TeamRed:SetText( "Terrorists" )
	local TeamBlu = vgui.Create( "DButton", teamframe )
	function TeamBlu.DoClick() RunConsoleCommand( "changeteam", 3 ) teamframe:Close() end
	TeamBlu:SetPos( 10, 105 )
	TeamBlu:SetSize( 130, 20 )
	TeamBlu:SetText( "Counter-Terrorists" )
	--[[
	local TeamSpectate = vgui.Create( "DButton", teamframe )
	function TeamSpectate.DoClick() RunConsoleCommand( "tf_spectate" ) teamframe:Close() end
	TeamSpectate:SetPos( 10, 45 )
	TeamSpectate:SetSize( 130, 20 )
	TeamSpectate:SetText( "Spectate Team" )
	TeamSpectate.OnCursorEntered = function()
		
		LocalPlayer():StopSound("TV.Tune")
		LocalPlayer():EmitSound("TV.Tune")
		
	end]]
	local TeamFriendly = vgui.Create( "DButton", teamframe )
	function TeamFriendly.DoClick() RunConsoleCommand( "random_team" ) teamframe:Close() end
	TeamFriendly:SetPos( 10, 125 )
	TeamFriendly:SetSize( 130, 20 )
	TeamFriendly:SetText( "Auto Assign" )
	teamframe:SetSize(150,150) --set its size
	teamframe:Center() --position it at the center of the screen CheckUpdateItem
	teamframe:SetDraggable(false) --can you move it around
	teamframe:SetSizable(false) --can you resize it?
	teamframe:ShowCloseButton(false) --can you close it
	teamframe:SetBackgroundBlur(true)
	teamframe:MakePopup() --make it appear 
	teamframe:SetKeyboardInputEnabled( false )
	--[[
	
	local ClassFrame = vgui.Create("DFrame") --create a frame
	ClassFrame:SetSize(ScrW() * 1, ScrH() * 1 ) --set its size
	ClassFrame:Center() --position it at the center of the screen
	ClassFrame:SetTitle("Team Menu") --set the title of the menu 
	ClassFrame:SetDraggable(true) --can you move it around
	ClassFrame:SetSizable(false) --can you resize it?
	ClassFrame:ShowCloseButton(true) --can you close it
	ClassFrame:MakePopup()
	
	local iconC = vgui.Create( "DModelPanel", ClassFrame )
	iconC:SetSize( ScrW() * 1, ScrH() * 1 )
	
	iconC:SetCamPos( Vector( 90, 0, 40 ) )
	iconC:SetPos( 0, 0)
	iconC:SetModel( "models/vgui/ui_team01.mdl" ) -- you can only change colors on playermodels
	iconC:SetZPos(-4)
	
	local spectate = vgui.Create("DModelPanel", ClassFrame)
	spectate:SetPos( 0, 0 )
	spectate:SetModel( "models/vgui/ui_team01_spectate.mdl" )
	spectate:SetSize(ScrW(), ScrH())
	spectate:SetCamPos( Vector( 90, 0, 40 ) )
	spectate:SetZPos(0)
	
	function spectate:LayoutEntity()
		self:RunAnimation()
	end
	
	local teambutton3 = vgui.Create("DButton", iconC)
	teambutton3:SetPos(0 - 140, 232)
	teambutton3:SetZPos(3)
	teambutton3:SetSize(82,57)
	--teambutton3:SetAlpha(0)
	teambutton3.OnCursorEntered = function()
	
		spectate.Entity:SetBodygroup(1, 1)
		LocalPlayer():EmitSound("TV.Tune")
		
	end
	
	function teambutton3.DoClick() RunConsoleCommand( "tf_spectate" ) ClassFrame:Close() end
	
	function iconC:LayoutEntity( ent )
		return
	end]]
	
end


concommand.Add("cstrike_changeteam", TeamSelection)

	hook.Remove("PlayerFireAnimationEvent","OnStepEventPlayStepSound")
	hook.Add("PlayerFireAnimationEvent","OnStepEventPlayStepSound",function( pl, pos, ang, event, name )
		if (event == 7001 and !pl:GetNWBool("Taunting",false) and !pl:GetNWBool("Congaing",false) and !pl:GetNWBool("Russian",false)) then
			
			local tr = util.TraceLine( {
				start = pl:GetPos() + Vector(0,0,64),
				endpos = pl:GetPos() - Vector(0,0,4) * 8,
				mask = MASK_PLAYERSOLID_BRUSHONLY,
				collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT
			} )
			--debugoverlay.Line( pl:GetPos() + Vector(0,0,72), pl:GetPos() - Vector(0,0,4) * 4, 1, Color(255,255,255) )
			if (pl:GetModel() == "models/bots/headless_hatman.mdl") then
				pl:EmitSound("Halloween.HeadlessBossFootfalls") 
				ParticleEffectAttach("halloween_boss_foot_impact", PATTACH_ABSORIGIN,pl,0)
			else
				if (tr.MatType == MAT_CONCRETE) then

					pl:EmitSound("player/footsteps/concrete"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_DEFAULT) then

					pl:EmitSound("player/footsteps/concrete"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_GRASS) then

					pl:EmitSound("player/footsteps/grass"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_DIRT) then 

					pl:EmitSound("player/footsteps/dirt"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_METAL) then

					pl:EmitSound("player/footsteps/metal"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_SNOW) then

					pl:EmitSound("player/footsteps/snow"..math.random(1,6)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_PLASTIC) then

					pl:EmitSound("Plastic.Step"..table.Random({"Right","Left"}))

				elseif (tr.MatType == MAT_FLESH || tr.MatType == MAT_BLOODYFLESH) then

					pl:EmitSound("Flesh.Step"..table.Random({"Right","Left"}))

				elseif (tr.MatType == MAT_SAND) then

					pl:EmitSound("player/footsteps/sand"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_SLOSH) then

					pl:EmitSound("player/footsteps/mud"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_TILE) then

					pl:EmitSound("player/footsteps/tile"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_VENT) then
 
					pl:EmitSound("player/footsteps/duct"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_COMPUTER) then

					pl:EmitSound("player/footsteps/duct"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_FOLIAGE) then

					pl:EmitSound("player/footsteps/foilage"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_WOOD) then

					pl:EmitSound("player/footsteps/wood"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)

				elseif (tr.MatType == MAT_GRATE) then

					pl:EmitSound("player/footsteps/metalgrate"..math.random(1,4)..".wav",75,math.Rand(95,105),1,CHAN_BODY)
				end
			end
			  
		end
	end)

	--[[
  Counter-Strike: Source
     Heads Up Display
      Version 1.1.1
        19/12/21
By DyaMetR
]]

-- Main framework table
CSSHUD = {};

-- Version number
CSSHUD.Version = "1.1.1";

--[[
  METHODS
]]

--[[
  Correctly includes a file
  @param {string} file
  @void
]]--
function CSSHUD:IncludeFile(file)
  if SERVER then
    include(file);
    AddCSLuaFile(file);
  end
  if CLIENT then
    include(file);
  end
end

--[[
  INCLUDES
]]
CSSHUD:IncludeFile("csshud/core.lua");

local tModels = {
    "models/player/t_phoenix.mdl",
    "models/player/t_leet.mdl",
    "models/player/t_arctic.mdl",
    "models/player/t_guerilla.mdl"
}

local ctModels = {
    "models/player/ct_urban.mdl",
    "models/player/ct_gsg9.mdl",
    "models/player/ct_sas.mdl",
    "models/player/ct_gign.mdl"
}

net.Receive("CStrike_SelectClassMenu", function()
    local ply = LocalPlayer()
    local teamID = ply:Team()
    local models = {}

    if teamID == 2 then
        models = tModels
    elseif teamID == 3 then
        models = ctModels
    else
        chat.AddText(Color(255, 0, 0), "You must be on a valid team to pick a class!")
        return
    end

    local frame = vgui.Create("DFrame")
    frame:SetTitle("Select Your Class")
    frame:SetSize(500, 120)
    frame:Center()
    frame:MakePopup()

    local panel = vgui.Create("DIconLayout", frame)
    panel:Dock(FILL)
    panel:SetSpaceX(10)

    for _, modelPath in ipairs(models) do
        local icon = vgui.Create("SpawnIcon", panel)
        icon:SetModel(modelPath)
        icon:SetSize(100, 100)
        icon.DoClick = function()
            net.Start("CStrike_ClassSelection")
            net.WriteString(modelPath)
            net.SendToServer()
            frame:Close()
        end
    end
end)

concommand.Add("cstrike_changeclass", function( ply, cmd, args )
    local teamID = ply:Team()
    local models = {}

    if teamID == 2 then
        models = tModels
    elseif teamID == 3 then
        models = ctModels
    else
        chat.AddText(Color(255, 0, 0), "You must be on a valid team to pick a class!")
        return
    end

    local frame = vgui.Create("DFrame")
    frame:SetTitle("Select Your Class")
    frame:SetSize(300, 400)
    frame:Center()
    frame:MakePopup()
	frame:SetBackgroundBlur(true)
	frame:ShowCloseButton(false)

    local panel = vgui.Create("DIconLayout", frame)
    panel:Dock(FILL)
    panel:SetSpaceX(10)

    for _, modelPath in ipairs(models) do
        local icon = vgui.Create("SpawnIcon", panel)
        icon:SetModel(modelPath)
        icon:SetSize(100, 100)
        icon.DoClick = function()
            net.Start("CStrike_ClassSelection")
            net.WriteString(modelPath)
            net.SendToServer()
            frame:Close()
        end
    end

    -- Add Random option
    local randBtn = vgui.Create("SpawnIcon", panel)
    randBtn:SetModel("models/class_menu/random_class_icon.mdl")
    randBtn:SetSize(100, 100)
    randBtn.DoClick = function()
        local mdl = table.Random(models)
            net.Start("CStrike_ClassSelection")
            net.WriteString(mdl)
            net.SendToServer()
            frame:Close()
    end

    -- Add Keep Current Model option
	
    local keepBtn = vgui.Create("SpawnIcon", panel)
    keepBtn:SetModel(player_manager.TranslatePlayerModel(ply:GetInfo("cl_playermodel")))
    keepBtn:SetSize(100, 100)
    keepBtn.DoClick = function()
        net.Start("CStrike_ClassSelection")
        net.WriteString("__current__")
        net.SendToServer()
        frame:Close()
    end
end)
