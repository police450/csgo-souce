GM.Name = "Counter-Strike: Souce"
GM.Author = "Daisreich"
GM.Email = "N/A" 
GM.Website = "N/A"
DeriveGamemode( "sandbox" )
if CLIENT then
	local cstrike_pm = CreateClientConVar("cstrike_playermodel", "models/player/ct_gsg9.mdl", false, true)
end
game.AddParticles("particles/fire_01.pcf") 
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds.lua")
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds_ambient_generic.lua")
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds_bots.lua")
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds_hostages.lua")
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds_physics.lua")
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds_radio.lua")
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds_weapons.lua")
sound.AddSoundOverrides("gamemodes/cstrike/gamemode/contents/game_sounds_world.lua")

local cstrike_weapon_rng = CreateConVar("cstrike_weapon_rng", "0", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Enables/Disables the old weapon RNG before the buy menu implementation.")
local mp_friendlyfire = CreateConVar("mp_friendlyfire", "0", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED}, "Enables/Disables Friendly fire (for some reason, Rubat deleted this cvar. This broke TF2 Gamemode and CStrike gamemode.)")

function GM:CreateTeams()
	team.SetUp(1, "Spectator", Color(204, 204, 204))
	team.SetSpawnPoint(1, "worldspawn")

	team.SetUp(2, "Terrorists", Color(255, 64, 64))
	team.SetSpawnPoint(2, "info_player_start")
	
	team.SetUp(3, "Counter-Terrorists", Color(153, 204, 255))
	team.SetSpawnPoint(3, "info_player_start")
end
function GM:Initialize()
	-- Do stuff
end
-- anims

-- test
player_manager.AddValidModel( "css_gign", "models/player/ct_gign.mdl" )
player_manager.AddValidModel( "css_riot", "models/player/ct_gsg9.mdl" )
player_manager.AddValidModel( "css_sas", "models/player/ct_sas.mdl" )
player_manager.AddValidModel( "css_urban", "models/player/ct_urban.mdl" )
player_manager.AddValidModel( "css_arctic", "models/player/t_arctic.mdl" )
player_manager.AddValidModel( "css_guerilla", "models/player/t_guerilla.mdl" ) 
player_manager.AddValidModel( "css_leet", "models/player/t_leet.mdl" )
player_manager.AddValidModel( "css_phoenix", "models/player/t_phoenix.mdl" )
player_manager.AddValidModel( "css_old_terror", "models/player/terror.mdl" )
player_manager.AddValidModel( "css_old_urban", "models/player/urban.mdl" )
player_manager.AddValidHands( "css_gign", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_riot", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_sas", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_urban", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_arctic", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_guerilla", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_leet", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_phoenix", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_old_terror", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )
player_manager.AddValidHands( "css_old_urban", "models/weapons/c_arms_cstrike.mdl", 0, "10000000" )

local ActivityTranslateFixCstrike = {}  
hook.Add("Think", "CSViewPunch", function() 
	for k,v in ipairs(player.GetAll()) do
		if (v.CSPunchAngle and v:GetViewPunchAngles() != Angle(0,0,0)) then
			local angle = v:GetViewPunchAngles() * 0.1
			v:SetViewPunchAngles(Angle(0,0,0))
			v.CSPunchAngle = v.CSPunchAngle + angle
		end
	end
end)
hook.Add("TranslateActivity", "CstrikePMStuff", function(pl, act) 
	local holdtype
    if (IsValid(pl:GetActiveWeapon())) then
       holdtype = pl:GetActiveWeapon().HoldType or pl:GetActiveWeapon():GetHoldType() 
    end
	
		if (IsValid(pl:GetActiveWeapon())) then
			
			if (pl:GetActiveWeapon():GetClass() == "weapon_scout_cstrike") then
				
				if (pl:Crouching()) then 
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_scout"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_scout"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_scout"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_scout"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_scout"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_scout_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_scout"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_scout"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_scout"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_scout"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_scout"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_sg550_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_sg550"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_sg550"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_sg550"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_sg550"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_sg550"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_tmp_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_tmp"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_tmp"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_tmp"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_tmp"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_tmp"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_ump45_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_ump45"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_ump45"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_ump45"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_ump45"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_ump45"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_sg552_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_sg552"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_sg552"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_sg552"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_sg552"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_sg552"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_galil_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_galil"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_galil"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_galil"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_galil"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_galil"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_mp5_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_mp5"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_mp5"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_mp5"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_mp5"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_mp5"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_p90_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_p90"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_p90"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_p90"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_p90"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_p90"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_mac10_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_mac10"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_mac10"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_mac10"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_mac10"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_mac10"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_g3sg1_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_g3"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_g3"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_g3"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_g3"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_g3"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_awp_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_awp"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_awp"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_awp"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_awp"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_awp"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_aug_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_aug"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_aug"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_aug"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_aug"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_aug"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_famas_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_famas"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_famas"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_famas"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_famas"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_famas"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_xm1014_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_xm1014"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_xm1014"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_xm1014"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_xm1014"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_xm1014"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_m4a1_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_m4"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_m4"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_m4"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_m4"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_m4"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_m249para_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_m249"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_m249"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_m249"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_m249"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_m249"), pl:GetCycle() - 0.2, true)
					end
				end

			elseif (holdtype == "pistol" || holdtype == "revolver") then


				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_pistol"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_pistol"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_pistol"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_pistol"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_pistol"), pl:GetCycle() - 0.2, true)
					end
				end
				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_pistol"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_pistol"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_pistol"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_pistol"), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_pistol"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end 
			elseif (holdtype == "ar2") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_ak"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_ak"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_ak"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_ak"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_ak"), pl:GetCycle() - 0.2, true)
					end
				end
				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_ak"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_ak"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_ak"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_ak"), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_ak"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end  
			elseif (holdtype == "shotgun" || holdtype == "crossbow" || holdtype == "physgun") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_m3s90"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_m3s90"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_m3s90"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_m3s90"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_m3s90"), pl:GetCycle() - 0.2, true)
					end
				end
				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_m3s90"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_m3s90"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_m3s90"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_m3s90"), pl:GetCycle() - 0.2, true)
							end
						else 
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_m3s90"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end 
			elseif (holdtype == "smg" || holdtype == "ar2") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_mp5"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_mp5"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_mp5"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_mp5"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_mp5"), pl:GetCycle() - 0.2, true)
					end
				end

				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_mp5"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_mp5"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_mp5"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_mp5"), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_mp5"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end 
			elseif (holdtype == "melee" || holdtype == "fist" || holdtype == "melee2" || holdtype == "knife") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_knife"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_knife"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_knife"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_knife"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_knife"), pl:GetCycle() - 0.2, true)
					end
				end
				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_knife"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_knife"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_knife"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_knife"), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_knife"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end 
			elseif (holdtype == "rpg") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_awp"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_awp"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_awp"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_awp"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_awp"), pl:GetCycle() - 0.2, true)
					end
				end
				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_awp"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_awp"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_awp"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_awp"), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_awp"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end 
			elseif (holdtype == "slam") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_c4"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_c4"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_c4"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_c4"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_c4"), pl:GetCycle() - 0.2, true)
					end
				end

				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_c4"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_c4"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_c4"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_c4"), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_c4"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end
			elseif (holdtype == "grenade") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_gren"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_gren"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_gren"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_gren"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_gren"), pl:GetCycle() - 0.2, true)
					end
				end

				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_gren2"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_gren2"), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_gren2"), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_gren2"), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_gren2"), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end
			elseif (holdtype == "duel") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_elites"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_elites"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_elites"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_elites"), pl:GetCycle() - 0.2, true)
						end

					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_elites"), pl:GetCycle() - 0.2, true)
					end
				end
				if (pl:KeyDown(IN_ATTACK) and pl:GetActiveWeapon():GetNextPrimaryFire()>CurTime() and pl:GetActiveWeapon().IsFiring) then
					pl:GetActiveWeapon().IsFiring = true
					if (pl:Crouching()) then
						if (pl:GetVelocity():Length2D() > 10) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_walk_shoot_elites_"..table.Random({"L","R"})), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("crouch_idle_shoot_elites_"..table.Random({"L","R"})), pl:GetCycle() - 0.2, true)
						end
					else
						if (pl:GetVelocity():Length2D() > 10) then
							if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("walk_shoot_elites_"..table.Random({"L","R"})), pl:GetCycle() - 0.2, true)
							else
								pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("run_shoot_elites_"..table.Random({"L","R"})), pl:GetCycle() - 0.2, true)
							end
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_CUSTOM, pl:LookupSequence("idle_shoot_elites_"..table.Random({"L","R"})), pl:GetCycle() - 0.2, true)
						end
					end
				end
				if (CurTime()>pl:GetActiveWeapon():GetNextPrimaryFire()-0.1) then
					pl:GetActiveWeapon().IsFiring = false
				end
			else

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_knife"), pl:GetCycle() - 0.2, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_knife"), pl:GetCycle() - 0.2, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_knife"), pl:GetCycle() - 0.2, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_knife"), pl:GetCycle() - 0.2, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_knife"), pl:GetCycle() - 0.2, true)
					end
				end
				
			end

            ActivityTranslateFixCstrike[ACT_MP_STAND_IDLE] 						= ACT_IDLE
            ActivityTranslateFixCstrike[ACT_MP_RUN] 							= ACT_RUN
            ActivityTranslateFixCstrike[ACT_MP_WALK] 							= ACT_WALK
            ActivityTranslateFixCstrike[ACT_MP_AIRWALK] 						= ACT_MP_AIRWALK
            ActivityTranslateFixCstrike[ACT_MP_CROUCH_IDLE] 							= ACT_CROUCHIDLE
            ActivityTranslateFixCstrike[ACT_MP_CROUCHWALK] 							= ACT_RUN_CROUCH
            
			ActivityTranslateFixCstrike[ACT_MP_JUMP] 						= ACT_HOP
			ActivityTranslateFixCstrike[ACT_MP_SWIM] 						= ACT_RUN

			return ActivityTranslateFixCstrike[act] or act

		else
			
			if (pl:Crouching()) then
				if (pl:GetVelocity():Length2D() > 10) then
					pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_walk_upper_knife"), 0, true)
				else
					pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("crouch_idle_upper_knife"), 0, true)
				end
			else
				if (pl:GetVelocity():Length2D() > 10) then
					if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("walk_upper_knife"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("run_upper_knife"), 0, true)
					end
				else
					pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_FLINCH, pl:LookupSequence("idle_upper_knife"), 0, true)
				end
			end
			
            ActivityTranslateFixCstrike[ACT_MP_STAND_IDLE] 						= ACT_IDLE
            ActivityTranslateFixCstrike[ACT_MP_RUN] 							= ACT_RUN
            ActivityTranslateFixCstrike[ACT_MP_WALK] 							= ACT_WALK
            ActivityTranslateFixCstrike[ACT_MP_AIRWALK] 						= ACT_MP_AIRWALK
            ActivityTranslateFixCstrike[ACT_MP_CROUCH_IDLE] 							= ACT_CROUCHIDLE
            ActivityTranslateFixCstrike[ACT_MP_CROUCHWALK] 							= ACT_RUN_CROUCH
            
			ActivityTranslateFixCstrike[ACT_MP_JUMP] 						= ACT_HOP
			ActivityTranslateFixCstrike[ACT_MP_SWIM] 						= ACT_RUN
			
			return ActivityTranslateFixCstrike[act] or act

        end

end)


hook.Add("DoAnimationEvent", "CstrikeAnimEventTest" , function( ply , event , data )
	local holdtype
    if (IsValid(ply:GetActiveWeapon())) then
       holdtype = ply:GetActiveWeapon().HoldType or ply:GetActiveWeapon():GetHoldType() 
    end
	if event == PLAYERANIMEVENT_ATTACK_PRIMARY then 
			local pl = ply 
						   
			if (pl:GetActiveWeapon():GetClass() == "weapon_scout_cstrike") then
							
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_scout"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_scout"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_scout"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_scout"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_scout"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_scout_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_scout"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_scout"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_scout"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_scout"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_scout"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_sg550_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_sg550"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_sg550"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_sg550"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_sg550"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_sg550"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_tmp_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_tmp"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_tmp"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_tmp"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_tmp"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_tmp"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_ump45_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_ump45"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_ump45"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_ump45"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_ump45"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_ump45"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_sg552_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_sg552"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_sg552"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_sg552"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_sg552"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_sg552"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_galil_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_galil"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_galil"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_galil"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_galil"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_galil"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_mp5_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_mp5"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_mp5"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_mp5"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_mp5"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_mp5"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_p90_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_p90"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_p90"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_p90"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_p90"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_p90"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_mac10_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_mac10"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_mac10"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_mac10"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_mac10"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_mac10"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_g3sg1_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_g3"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_g3"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_g3"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_g3"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_g3"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_awp_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_awp"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_awp"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_awp"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_awp"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_awp"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_aug_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_aug"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_aug"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_aug"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_aug"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_aug"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_famas_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_famas"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_famas"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_famas"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_famas"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_famas"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_xm1014_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_xm1014"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_xm1014"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_xm1014"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_xm1014"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_xm1014"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_m4a1_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_m4"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_m4"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_m4"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_m4"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_m4"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_m249para_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_m249"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_m249"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_m249"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_m249"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_m249"), 0, true)
					end
				end

			elseif (holdtype == "melee" or holdtype == "melee2" or holdtype == "knife") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_knife"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_knife"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_knife"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_knife"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_knife"), 0, true)
					end
				end
			elseif (holdtype == "fist") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_knife"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_knife"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_knife"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_knife"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_knife"), 0, true)
					end
				end
			elseif (holdtype == "duel") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_elites_"..table.Random({"L","R"})), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_elites_"..table.Random({"L","R"})), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_elites_"..table.Random({"L","R"})), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_elites_"..table.Random({"L","R"})), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_elites_"..table.Random({"L","R"})), 0, true)
					end
				end
			elseif (holdtype == "pistol" or holdtype == "revolver") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_pistol"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_pistol"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_pistol"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_pistol"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_pistol"), 0, true)
					end
				end
			elseif (holdtype == "smg" || holdtype == "ar2") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_mp5"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_mp5"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_mp5"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_mp5"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_mp5"), 0, true)
					end
				end

			elseif (holdtype == "ar2") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_ak"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_ak"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_ak"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_ak"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_ak"), 0, true)
					end
				end
				
			elseif (holdtype == "shotgun" || holdtype == "physgun") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_m3s90"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_m3s90"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_m3s90"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_m3s90"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_m3s90"), 0, true)
					end
				end
			elseif (holdtype == "crossbow") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_gali"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_gali"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_gali"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_gali"), 0, true)
						end 
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_gali"), 0, true)
					end
				end
			elseif (holdtype == "rpg") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_awp"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_awp"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_awp"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_awp"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_awp"), 0, true)
					end
				end
			elseif (holdtype == "slam") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_c4"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_c4"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_c4"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_c4"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_c4"), 0, true)
					end
				end
			elseif (holdtype == "grenade") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_shoot_gren2"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_shoot_gren2"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_gren2"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_gren2"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_shoot_gren2"), 0, true)
					end
				end
			end
	end
	if event == PLAYERANIMEVENT_RELOAD then
			local pl = ply 
			
			if (pl:GetActiveWeapon():GetClass() == "weapon_scout_cstrike") then
							
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_scout"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_scout"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_scout"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_scout"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_scout"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_scout_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_scout"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_scout"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_scout"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_scout"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_scout"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_sg550_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_sg550"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_sg550"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_sg550"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_sg550"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_sg550"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_tmp_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_tmp"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_tmp"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_tmp"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_tmp"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_tmp"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_ump45_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_ump45"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_ump45"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_ump45"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_ump45"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_ump45"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_sg552_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_sg552"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_sg552"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_sg552"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_sg552"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_sg552"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_galil_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_galil"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_galil"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_galil"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_galil"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_galil"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_mp5_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_mp5"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_mp5"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_mp5"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_mp5"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_mp5"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_p90_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_p90"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_p90"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_p90"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_p90"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_p90"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_mac10_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_mac10"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_mac10"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_mac10"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_mac10"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_mac10"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_g3sg1_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_g3"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_g3"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_g3"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_g3"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_g3"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_awp_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_awp"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_awp"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_awp"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_awp"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_awp"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_aug_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_aug"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_aug"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_aug"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_aug"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_aug"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_famas_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_famas"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_famas"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_famas"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_famas"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_famas"), 0, true)
					end
				end
 
			elseif (pl:GetActiveWeapon():GetClass() == "weapon_m4a1_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_m4"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_m4"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_m4"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_m4"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_m4"), 0, true)
					end
				end

			elseif (pl:GetActiveWeapon():GetClass() == "weapon_m249para_cstrike") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_m249"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_m249"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_m249"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_m249"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_m249"), 0, true)
					end
				end
			elseif (holdtype == "duel") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_elites"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_elites"), 0, true) 
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_elites"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_elites"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_elites"), 0, true)
					end
				end
			elseif (holdtype == "pistol" or holdtype == "revolver") then
				
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_pistol"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_pistol"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_shoot_pistol"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_shoot_pistol"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_pistol"), 0, true)
					end
				end
			elseif (holdtype == "smg") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_mp5"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_mp5"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_mp5"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_mp5"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_mp5"), 0, true)
					end
				end

			elseif (holdtype == "ar2") then

				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_ak"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_ak"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_ak"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_ak"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_ak"), 0, true)
					end
				end
				
			elseif (holdtype == "shotgun" || holdtype == "physgun") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_m3s90_start"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_m3s90_start"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_m3s90_start"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_m3s90_start"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_m3s90_start"), 0, true)
					end
				end
			elseif (holdtype == "crossbow") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_gali"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_gali"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_gali"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_gali"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_gali"), 0, true)
					end
				end
			elseif (holdtype == "rpg") then
				if (pl:Crouching()) then
					if (pl:GetVelocity():Length2D() > 10) then
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_walk_reload_awp"), 0, true)
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("crouch_idle_reload_awp"), 0, true)
					end
				else
					if (pl:GetVelocity():Length2D() > 10) then
						if (pl:KeyDown(IN_WALK) || pl:KeyDown(IN_SPEED) || pl:GetVelocity():Length() < 60) then
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("walk_reload_awp"), 0, true)
						else
							pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("run_reload_awp"), 0, true)
						end
					else
						pl:AddVCDSequenceToGestureSlot( GESTURE_SLOT_VCD, pl:LookupSequence("idle_reload_awp"), 0, true)
					end
				end
			end
	end
end)


hook.Add("UpdateAnimation", "CstrikeUpdateAnim", function(pl, velocity, maxseqgroundspeed) 

	
        local pitch = math.Clamp(math.NormalizeAngle(-pl:EyeAngles().p), -45, 90)
        local pitch2 = math.Clamp(math.NormalizeAngle(-pl:EyeAngles().p), -1, 1)
        pl:SetPoseParameter("body_pitch", -pitch)
        pl:SetPoseParameter("head_pitch", pitch2)
        
        if not pl.PlayerBodyYaw or not pl.TargetBodyYaw then
            pl.TargetBodyYaw = pl:EyeAngles().y
            pl.PlayerBodyYaw = pl.TargetBodyYaw
        end
        
        local diff
        diff = pl.PlayerBodyYaw - pl:EyeAngles().y
        local yaw
        yaw = pl.PlayerBodyYaw - pl:EyeAngles().y
        
        if velocity:Length2D() > 0.5 or diff > 60 or diff < -60 then
            pl.TargetBodyYaw = pl:EyeAngles().y
        end
            
        local d = pl.TargetBodyYaw - pl.PlayerBodyYaw
        if d > 180 then
            pl.PlayerBodyYaw = math.NormalizeAngle(Lerp(FrameTime() * 8, pl.PlayerBodyYaw+360, pl.TargetBodyYaw))
        elseif d < -180 then
            pl.PlayerBodyYaw = math.NormalizeAngle(Lerp(FrameTime() * 8, pl.PlayerBodyYaw-360, pl.TargetBodyYaw))
        else
            pl.PlayerBodyYaw = Lerp(FrameTime() * 8, pl.PlayerBodyYaw, pl.TargetBodyYaw)
        end
        
        pl:SetPoseParameter("body_yaw", -yaw)
		
		if CLIENT then
			pl:SetRenderAngles(Angle(0, pl.PlayerBodyYaw, 0))
		end
        pl:SetPlaybackRate(1)
        return false
end) 

local function RemapValClamped(val, A, B, C, D)
    if A == B then return (C + D) * 0.5 end -- avoid division by zero
    local clamped = math.Clamp((val - A) / (B - A), 0, 1)
    return C + (D - C) * clamped
end

hook.Add("PlayerStepSoundTime", "FootTime", function(ply, iType, iWalking)
	if (CLIENT and ply ~= LocalPlayer()) then
		return 99999999
	else
		if (ply:Crouching()) then
			local speed = 400
			return speed
		elseif (iType == STEPSOUNDTIME_ON_LADDER) then
			local speed = 350
			return speed
		elseif (iType == STEPSOUNDTIME_WATER_KNEE) then
			local speed = 600
			return speed
		else
			local speed = 300
			if (ply:KeyDown(IN_SPEED) || ply:KeyDown(IN_WALK)) then
				speed = 400 
			end
			return speed
		end
	end

end)
hook.Add( "PlayerFootstep", "SilenceFootstepIfWorldModel", function( ply, pos, foot, sound, volume, rf )
	 -- Only allow the player who made the footstep to hear it
    if CLIENT and ply == LocalPlayer() then return
	else
		return true
	end
end )

function GM:RoundWin(teamnum)
    if SERVER then
        if (teamnum == 2 && table.Count(team.GetPlayers(2)) > 0) then
            for k,v in ipairs(player.GetAll()) do
				v:SendLua([[surface.PlaySound("Event.TERWin")]])
			end
			PrintMessage(HUD_PRINTCENTER,"Terrorists Win")
        elseif (teamnum == 3 && table.Count(team.GetPlayers(3)) > 0) then  
            for k,v in ipairs(player.GetAll()) do
				v:SendLua([[surface.PlaySound("Event.CTWin")]])
			end
			PrintMessage(HUD_PRINTCENTER,"Counter-Terrorists Win")
        else
            for k,v in ipairs(player.GetAll()) do
				v:SendLua([[surface.PlaySound("Event.RoundDraw")]])
			end
			PrintMessage(HUD_PRINTCENTER,"Round Draw")
        end
		
		for _, ply in ipairs(player.GetAll()) do
			if ply:IsBot() and ply:Team() == teamnum and math.random(1, 3) == 1 then
				BotChatter:Say(ply, "CelebrateWin")
			end
		end
    end
	
	GAMEMODE.RoundHasWinner = true
	timer.Create("RoundWin", 5, 1, function()
		
		GAMEMODE.RoundHasWinner = false
		if SERVER then
			RunConsoleCommand("gmod_admin_cleanup")
			for k,v in ipairs(player.GetAll()) do
				v:Spawn()
				v:SetNWBool("Taunting",true)
				timer.Simple(5, function()
					v:SetNWBool("Taunting",false)
				end)
			end
			team.SetScore(2,0)
			team.SetScore(3,0)
			if (string.find(game.GetMap(),"de_")) then
				timer.Simple(0.2, function()
				
					local nuker = GAMEMODE:GetRandomTeamPlayer(2)
					if (IsValid(nuker)) then 
						nuker:Give("weapon_c4_cstrike")
						nuker.BombTarget = GAMEMODE:GetRandomAvailableBombTarget()
						nuker:SelectWeapon(nuker:GetWeapons()[1]:GetClass())
											
						nuker:PrintMessage(HUD_PRINTCENTER,[[You have the bomb.
Find the target zone or DROP
the bomb for another Terrorist.]])
						nuker:SendLua([[surface.PlaySound("Hud.Hint")]])
					end
					
				end)
			end
		end
	end)

end
function SaveBoughtWeapon(ply, weaponClass)
    if not IsValid(ply) then return end

    ply.BuyLoadout = ply.BuyLoadout or {}

    -- Prevent duplicates
    if not table.HasValue(ply.BuyLoadout, weaponClass) then
        table.insert(ply.BuyLoadout, weaponClass)
    end
end
BuyMenu = BuyMenu or {}
BuyMenu.Items = {
    -- Rifles
    { name = "AK-47",           class = "weapon_ak47_cstrike",       price = 2700, type = "rifle" },
    { name = "M4A1",            class = "weapon_m4a1_cstrike",       price = 3100, type = "rifle" },
    { name = "FAMAS",           class = "weapon_famas_cstrike",      price = 2250, type = "rifle" },
    { name = "GALIL",           class = "weapon_galil_cstrike",      price = 2000, type = "rifle" },
    { name = "SG-552",          class = "weapon_sg552_cstrike",      price = 3500, type = "rifle" },
    { name = "AUG",             class = "weapon_aug_cstrike",        price = 3500, type = "rifle" },

    -- SMGs
    { name = "MP5 Navy",        class = "weapon_mp5_cstrike",    price = 1500, type = "smg" },
    { name = "TMP",             class = "weapon_tmp_cstrike",        price = 1250, type = "smg" },
    { name = "MAC-10",          class = "weapon_mac10_cstrike",      price = 1400, type = "smg" },
    { name = "UMP45",           class = "weapon_ump45_cstrike",      price = 1700, type = "smg" },
    { name = "P90",             class = "weapon_p90_cstrike",        price = 2350, type = "smg" },

    -- Snipers
    { name = "AWP",             class = "weapon_awp_cstrike",        price = 4750, type = "sniper" },
    { name = "Scout",           class = "weapon_scout_cstrike",      price = 2750, type = "sniper" },
    { name = "SG-550",          class = "weapon_sg550_cstrike",      price = 4200, type = "sniper" },
    { name = "G3SG1",           class = "weapon_g3sg1_cstrike",      price = 5000, type = "sniper" },

    -- Pistols
    { name = "Glock",           class = "weapon_glock_cstrike",      price = 400,  type = "pistol" },
    { name = "USP",             class = "weapon_usp_cstrike",        price = 500,  type = "pistol" },
    { name = "P228",            class = "weapon_p228_cstrike",       price = 600,  type = "pistol" },
    { name = "Deagle",          class = "weapon_deagle_cstrike",     price = 650,  type = "pistol" },
    { name = "Five-Seven",      class = "weapon_fiveseven_cstrike",  price = 750,  type = "pistol" },
    { name = "Dual Elites",     class = "weapon_elite_cstrike",      price = 800,  type = "pistol" },

    -- Shotguns
    { name = "M3",              class = "weapon_m3_cstrike",         price = 1700, type = "shotgun" },
    { name = "XM1014",          class = "weapon_xm1014_cstrike",     price = 3000, type = "shotgun" },

    -- Machine Guns
    { name = "M249",            class = "weapon_m249para_cstrike",       price = 5750, type = "machinegun" },

    -- Grenades
    { name = "HE Grenade",      class = "weapon_hegrenade_cstrike",  price = 300,  type = "grenade" },
    { name = "Flashbang",       class = "weapon_flashbang_cstrike",  price = 200,  type = "grenade" },
    { name = "Smoke Grenade",   class = "weapon_smokegrenade_cstrike", price = 300, type = "grenade" }
}

-- server-side, e.g. in lua/autorun/server/buymenu_money.lua
hook.Add("PlayerInitialSpawn", "InitBuyMoney", function(ply)
    ply:SetNWInt("Money", 800)
end)

-- client-side, e.g. in lua/autorun/client/buymenu_client.lua
if CLIENT then
function OpenBuyMenu()
	if (LocalPlayer():GetNWBool("InBuyZone",false) == false) then 
		LocalPlayer():PrintMessage(HUD_PRINTCENTER,"You are not in a buy zone.")
		return 
	end
		local frame = vgui.Create("DFrame")
		frame:SetTitle("Counter-Strike Buy Menu")
		frame:SetSize(350, 600)
		frame:Center()
		frame:MakePopup()
		frame:SetBackgroundBlur(true)

		local scroll = vgui.Create("DScrollPanel", frame)
		scroll:Dock(FILL)

		for _, item in ipairs(BuyMenu.Items) do
			local btn = vgui.Create("DButton", scroll)
			btn:SetText(item.name .. " - $" .. item.price)
			btn:SetTall(30)
			btn:Dock(TOP)
			btn:DockMargin(5, 5, 5, 0)

			btn.DoClick = function()
				net.Start("BuyMenu_BuyItem")
				net.WriteString(item.class)
				net.WriteInt(item.price, 16)
				net.SendToServer()
			end
		end
end
	concommand.Add("cs_openbuymenu", OpenBuyMenu)
end
-- shared file
if SERVER then
    util.AddNetworkString("BuyMenu_BuyItem")
end

-- server-side
net.Receive("BuyMenu_BuyItem", function(len, ply)
    local class = net.ReadString()
    local price = net.ReadInt(16)

    if not class or not price then return end

    local money = ply:GetNWInt("Money", 0)
    if money >= price then
        ply:SetNWInt("Money", money - price)
        ply:Give(class)
		SaveBoughtWeapon(ply, class)
		timer.Simple(0, function()
            ply:SelectWeapon(class)
		end)
        ply:EmitSound("buttons/weapon_confirm.wav")
    else
        ply:EmitSound("buttons/weapon_cant_buy.wav")
    end
end)

-- simple example: buying allowed within 300 units of spawn
hook.Add("PlayerSay", "BuyMenu_ChatCommand", function(ply, text)
    if string.lower(text) == "!buy" then
        if ply:GetNWBool("InBuyZone",false) == true then
            ply:ConCommand("cs_openbuymenu")
        else
            ply:ChatPrint("You're not in a buy zone!")
        end
        return ""
    end
end)

if CLIENT then
hook.Add( "Tick", "BuyMenuBehh", function()
end )

end
