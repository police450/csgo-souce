AddCSLuaFile( "cl_init.lua" )
AddCSLuaFile( "shared.lua" )

include( "shared.lua" )
include("sv_cstrike_bots.lua")
RunConsoleCommand("sv_friction","4")
RunConsoleCommand("sv_stopspeed","75")
RunConsoleCommand("sv_accelerate","5")
RunConsoleCommand("sv_playerpickupallowed","0")
concommand.Add( "changeteam", function( pl, cmd, args )
	--if ( tonumber( args[ 1 ] ) >= 5 and args[ 1 ] ~= 1002 ) then return end
	if ( tonumber( args[ 1 ] ) == 0 or tonumber( args[ 1 ] ) < 1 or tonumber( args[ 1 ] ) > 3) then pl:ChatPrint("Invalid Team!") return end
		local theteam = tonumber( args[ 1 ] )
		local nDiffBetweenTeams = 0;
		local m_iLightestTeam = 0;
		local m_iHeaviestTeam = 0;
		local iMostPlayers = 0;
		local iLeastPlayers = game.MaxPlayers() + 1;
		local i = 1; 
		for k,v in ipairs(team.GetAllTeams()) do
				local iNumPlayers = team.NumPlayers(v);

				if ( iNumPlayers < iLeastPlayers ) then
					iLeastPlayers = iNumPlayers;
					m_iLightestTeam = k; 
				end

				if ( iNumPlayers > iMostPlayers ) then
					iMostPlayers = iNumPlayers;
					m_iHeaviestTeam = k; 
				end
		end 

		nDiffBetweenTeams = ( iMostPlayers - iLeastPlayers );
		if (team.NumPlayers(2) > team.NumPlayers(3) and theteam == 2) then
			pl:PrintMessage(HUD_PRINTTALK,"The team is full. Press the M key to change teams again.")
			return false
		elseif (team.NumPlayers(2) < team.NumPlayers(3) and theteam == 3) then
			pl:PrintMessage(HUD_PRINTTALK,"The team is full. Press the M key to change teams again.")
			return false
		else
			if (pl:Team() == theteam) then
				pl:PrintMessage(HUD_PRINTTALK,"You are already in this team!")
				return false
			else
				pl:SetTeam( tonumber( args[ 1 ] ) )  
			end
		end 
	timer.Simple(0.3, function() if !IsValid(pl) then return end PrintMessage(HUD_PRINTTALK, pl:Nick() ..	' is joining the '.. team.GetName(pl:Team())  ) pl:ConCommand("cstrike_changeclass") end) 
	pl:Spawn()
end )


-- Fixing spawning at the wrong spawnpoint on HL2 maps
function GM:PlayerInitialSpawn(pl,transition)
    GAMEMODE:PlayerSpawnAsSpectator( pl )
    pl:SetTeam(1)
    pl:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
    pl:ConCommand("cstrike_changeteam")
    pl:SetNWInt("Money", 800)
end

function GM:PlayerSelectSpawn(pl)
	local spawnsred = {}
	local spawnsblu = {}

	for k, v in pairs(ents.FindByClass("info_player_counterterrorist")) do
		----print(v, "says")
		table.insert(spawnsblu, v)
	end

	for k, v in pairs(ents.FindByClass("info_player_terrorist")) do
		----print(v, "says")
		table.insert(spawnsred, v)
	end


	if pl:Team() == 2 and IsValid(spawnsred[1]) then
		return table.Random(spawnsred)
	elseif pl:Team() == 3 and IsValid(spawnsblu[1]) then
		return table.Random(spawnsblu)
	end
	
	return self.BaseClass:PlayerSelectSpawn(pl,transition)
end

GM.round_active = false
local function getAlivePlayers()
    local tbl = {}
    for k,v in ipairs(player.GetAll()) do
        if (v:Alive()) then
            table.insert(tbl,v)
        end
    end
    return tbl
end

function GM:PlayerSpawn( ply )
    self.BaseClass.PlayerSpawn(self,ply)
    player_manager.SetPlayerClass(ply, "player_cstrike")
    ply:PrintMessage(HUD_PRINTCENTER,"Press the B key to open the buy menu")
    ply:SendLua([[surface.PlaySound("Hud.Hint")]])
    ply:SetViewOffset(Vector(0,0,62))
    ply:SetViewOffsetDucked(Vector(0,0,47))
    ply:SetHull(Vector(-16, -16, 0 ),Vector(16, 16, 62 ))
    ply:SetHullDuck(Vector(-16, -16, 0 ),Vector(16, 16, 45 ))
    ply:SetRunSpeed(230 * 0.5)
    ply:SetWalkSpeed(230)
    ply:SetDuckSpeed(0.4)
    ply:SetUnDuckSpeed(0.2)
    ply:ShouldDropWeapon(false)
    ply:SetCrouchedWalkSpeed(0.33)
    
    if (ply:Team() != 1) then
        ply:SetNoCollideWithTeammates(true)
        ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
    else
        ply:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
        ply:Spectate(OBS_MODE_CHASE)
        ply:SpectateEntity(table.Random(getAlivePlayers()))
    end
    local spawn = GAMEMODE:PlayerSelectSpawn(ply,false)
    if (IsValid(spawn)) then
        ply:SetPos(spawn:GetPos())
        ply:SetAngles(spawn:GetAngles())
    end
    if (!(string.find(game.GetMap(),"cs_") || string.find(game.GetMap(),"de_"))) then
        TeleportPlayerToRandomNavArea(ply)
    end
	for k,v in ipairs(player.GetAll()) do
		if (player.GetCount() == 1) then

			if (!GAMEMODE.round_active and ply:Team() != 1) then
				RunConsoleCommand("gmod_admin_cleanup")
				GAMEMODE.round_active = true
				timer.Simple(0.1, function()
					
					for k,v in ipairs(player.GetAll()) do
						v:Spawn()
						v:SetNWBool("Taunting",true) 
						timer.Simple(5, function()
							v:SetNWBool("Taunting",false)
						end)
					end

				end)  
			end 

		end
	end
end

function GM:HandlePlayerLanding( ply, velocity, onGround )
    if (!onGround) then
	    ply:SetNWFloat("m_flStamina",( 25 / 19 ) * 1000.0)
    end
end

function GM:EntityTakeDamage(ent,dmginfo)
    if (ent:IsPlayer() and dmginfo:GetDamage() > 0) then
        ent:SetNWFloat("m_flStamina",( 25 / 19 ) * 1000.0)
    end
    if (dmginfo:GetAttacker():IsPlayer()) then
        if (dmginfo:IsExplosionDamage()) then
            dmginfo:ScaleDamage(2)
        end
        if (ent:IsPlayer()) then
            if (dmginfo:GetAttacker():Team() == ent:Team() and dmginfo:GetAttacker():EntIndex() ~= ent:EntIndex()) then
                if (!GetConVar("mp_friendlyfire"):GetBool() or dmginfo:GetAttacker():IsBot()) then
                    dmginfo:ScaleDamage(0)
                    dmginfo:SetAttacker(Entity(1))
                    return false
                else

                    PrintMessage(HUD_PRINTTALK,dmginfo:GetAttacker():Nick().." attacked "..ent:Nick())

                end
            end
        end
    end

end

function GM:Think(  )
    for k,v in ipairs(ents.FindByClass("prop_physics")) do
        v:SetCollisionGroup(COLLISION_GROUP_PUSHAWAY)
    end
    for k,v in ipairs(ents.FindByClass("prop_physics_multiplayer")) do
        v:SetCollisionGroup(COLLISION_GROUP_PUSHAWAY)
    end
    for k,v in ipairs(player.GetAll()) do
        if ( v:GetNWFloat("m_flStamina",0) > 0 ) then
            local frame_msec = 1000.0 * FrameTime();

            if ( v:GetNWFloat("m_flStamina",0) > 0 ) then
                v:SetNWFloat("m_flStamina",(v:GetNWFloat("m_flStamina",0) - frame_msec))
        
                if ( v:GetNWFloat("m_flStamina",0) < 0 ) then
                    v:SetNWFloat("m_flStamina",0)
                end
                
            end
        end
    end
end

hook.Remove( "StartCommand", "Stamina")
hook.Add( "SetupMove", "Stamina", function( ply, mv, cmd )

	if ( ply:GetNWFloat("m_flStamina",0) > 0 ) then
		local flRatio;

		flRatio = ( 100 - ( ( ply:GetNWFloat("m_flStamina",0) / 1000.0 ) * 19 ) ) / 100;
		
		// This Goldsrc code was run with variable timesteps and it had framerate dependencies.
		// People looking at Goldsrc for reference are usually 
		// (these days) measuring the stoppage at 60fps or greater, so we need
		// to account for the fact that Goldsrc was applying more stopping power
		// since it applied the slowdown across more frames.
		local flReferenceFrametime = 1.0 / 70.0;
		local flFrametimeRatio = FrameTime() / flReferenceFrametime;

		flRatio = math.pow( flRatio, flFrametimeRatio );
        if (ply:IsOnGround()) then
		    mv:SetVelocity(Vector(mv:GetVelocity().x * flRatio, mv:GetVelocity().y * flRatio,ply:GetVelocity().z))
        end
	end
end)
function GM:IsBombTargetAvailable()
    local tbl = {}
    for k,v in ipairs(ents.FindByClass("func_bomb_target")) do
        table.insert(tbl,v)
    end
    return table.Count(tbl) > 0
end
function GM:GetRandomAvailableBombTarget()
    local tbl = {}
    for k,v in ipairs(ents.FindByClass("func_bomb_target")) do
        table.insert(tbl,v)
    end
    return table.Random(tbl)
end
function GM:GetRandomTeamPlayer(theteam)
    local tbl = {}
    for k,v in ipairs(team.GetPlayers(theteam)) do
        table.insert(tbl,v)
    end
    return table.Random(tbl)
end
function GM:PlayerLoadout( ply )
    ply:StripWeapons()
    -- since we don't have bots at this time, scrap this for now
    --if (ply:IsBot()) then
    

	ply:RemoveAllAmmo()
    ply:GiveAmmo( 256,	"Pistol", 		true )
    ply:GiveAmmo( 256,	"SMG1", 		true )
    ply:GiveAmmo( 5,	"grenade", 		true )
    ply:GiveAmmo( 64,	"Buckshot", 	true )
    ply:GiveAmmo( 32,	"357", 			true )
    ply:GiveAmmo( 32,	"XBowBolt", 	true )
    ply:GiveAmmo( 150,	"SniperRound", 	true )
    ply:GiveAmmo( 6,	"AR2AltFire", 	true )
    ply:GiveAmmo( 100,	"AR2", 			true )
    timer.Simple(0.1, function()
        ply:SetJumpPower(245)
        if (ply:Team() != 1) then
            if (GetConVar("cstrike_weapon_rng"):GetBool()) then
                ply:Give( table.Random({"weapon_ak47_cstrike","weapon_aug_cstrike","weapon_awp_cstrike","weapon_famas_cstrike","weapon_g3sg1_cstrike","weapon_galil_cstrike","weapon_m249para_cstrike","weapon_m3_cstrike","weapon_m4a1_cstrike","weapon_mac10_cstrike","weapon_mp5_cstrike","weapon_p90_cstrike","weapon_scout_cstrike","weapon_sg550_cstrike","weapon_sg552_cstrike","weapon_tmp_cstrike","weapon_ump45_cstrike","weapon_xm1014_cstrike"}) )
                if (ply:Team() == 3) then
                    ply:Give( table.Random({"weapon_p228_cstrike","weapon_usp_cstrike","weapon_elite_cstrike","weapon_deagle_cstrike","weapon_glock_cstrike","weapon_fiveseven_cstrike"}) )
                else
                    ply:Give( table.Random({"weapon_p228_cstrike","weapon_usp_cstrike","weapon_elite_cstrike","weapon_deagle_cstrike","weapon_glock_cstrike","weapon_fiveseven_cstrike"}) )
                end
                ply:Give( "weapon_knife_cstrike" ) 
                ply:Give( table.Random({"weapon_flashbang_cstrike","weapon_hegrenade_cstrike"}) ) 
                for k,v in ipairs(ply:GetWeapons()) do
                    if (v:Clip1() == 0) then
                        v:SetClip1(v.Primary.ClipSize)
                    end
                end
            else
                if (ply:Team() == 3) then
                    ply:Give( "weapon_usp_cstrike" )
                else
                    ply:Give( "weapon_glock_cstrike" )
                end
                ply:Give( "weapon_knife_cstrike" ) 
            end
        end
        
    end)

    --[[else
        if (ply:Team() != 1) then
            if (ply:Team() == 3) then
                ply:Give( "weapon_usp_cstrike" )
            else
                ply:Give( "weapon_glock_cstrike" )
            end
            ply:Give( "weapon_knife_cstrike" ) 
        end 
    end]]
    
    timer.Simple(0.1, function() -- Small delay to make sure player is fully initialized
        if not IsValid(ply) or not ply.BuyLoadout or ply:IsBot() then return end

        for _, wepClass in ipairs(ply.BuyLoadout) do
            ply:Give(wepClass)
        end
    end)
    ply:SetArmor(100)
    
    -- Prevent default Loadout.
    return true
end
function GM:GetAliveTeamPlayerCount(ply)
    local tbl = {}
    for k,v in ipairs(team.GetPlayers(ply:Team())) do
        if (v:Alive()) then
            table.insert(tbl, v)
        end
    end
    return table.Count(tbl)
end

function GM:PlayerDeathThink(ply)
    if (ply:GetObserverMode() != OBS_MODE_DEATHCAM and ply:GetObserverMode() != OBS_MODE_FREEZECAM) then
        if (ply:KeyPressed(IN_ATTACK) || ply:KeyPressed(IN_ATTACK2)) then
            ply:SpectateEntity(table.Random(getAlivePlayers()))
            ply:SetObserverMode(OBS_MODE_CHASE)
        elseif (ply:KeyPressed(IN_JUMP)) then
            if (ply:GetObserverMode() == OBS_MODE_CHASE) then
                ply:SetObserverMode(OBS_MODE_IN_EYE)
            elseif (ply:GetObserverMode() == OBS_MODE_IN_EYE) then
                ply:SetObserverMode(OBS_MODE_ROAMING)
            elseif (ply:GetObserverMode() == OBS_MODE_ROAMING) then
                ply:SetObserverMode(OBS_MODE_CHASE)
            end
        end
    end
    if (ply:GetObserverTarget():IsPlayer()) then
        if (!ply:GetObserverTarget():Alive()) then
            if (!ply.SwitchingToRandom) then
                ply.SwitchingToRandom = true
                timer.Simple(2.5, function()
                    ply:SpectateEntity(table.Random(getAlivePlayers()))
                    ply.SwitchingToRandom = false
                end)
            end
        end
    end
    return
end
function TeleportPlayerToRandomNavArea(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end

    local navAreas = navmesh.GetAllNavAreas()
    if not navAreas or #navAreas == 0 then
        print("No navmesh found on this map!")
        return
    end

    -- Filter out underwater areas
    local validAreas = {}
    for _, area in ipairs(navAreas) do
        local center = area:GetCenter()
        local contents = util.PointContents(center)

        -- CONTENTS_WATER = 32, CONTENTS_TRANSLUCENT = 64
        if bit.band(contents, CONTENTS_WATER) == 0 then
            table.insert(validAreas, area)
        end
    end

    if #validAreas == 0 then
        ply:ChatPrint("No valid non-underwater nav areas found!")
        return
    end

    -- Pick a random non-water area
    local chosenArea = validAreas[math.random(#validAreas)]
    local pos = chosenArea:GetCenter()
    pos.z = pos.z + 10 -- Slight offset to avoid clipping

    ply:SetPos(pos)
    ply:SetVelocity(Vector(0, 0, 0))
end
function GM:PostPlayerDeath(ply)

        -- if the enemy team is alive and my team isn't, their team wins the game
        if (ply:Team() != 1) then
            if (string.find(game.GetMap(),"cs_") || string.find(game.GetMap(),"de_")) then
                if (GAMEMODE:GetAliveTeamPlayerCount(ply) == 0) then

                    if (ply:Team() == 2) then
                        local c4 = ents.FindByClass("planted_c4")[1]
                        if (!IsValid(c4)) then
                            GAMEMODE:RoundWin(3)
                        end
                    else
                        GAMEMODE:RoundWin(2)
                    end

                end
            else
                timer.Simple(5.5, function()
                    ply:Spawn()
                    ply:EmitSound("Item.Materialize")
                end)
            end
            ply:AddDeaths(1)
        end

end
function GM:PlayerSetModel( ply )
    self.BaseClass.PlayerSetModel(self,ply)
    ply:SetModel(ply:GetInfo("cstrike_playermodel"))
    if (ply:Team() == 1) then
        ply:SetModel("models/weapons/c_arms.mdl")
    end

    if (ply:IsBot()) then
        if (ply:Team() == 3) then
            ply:SetModel(table.Random(
                {
                    "models/player/ct_gsg9.mdl",
                    "models/player/ct_urban.mdl",
                    "models/player/ct_sas.mdl",
                    "models/player/ct_gign.mdl",
                    --"models/player/urban.mdl",
                }
            ))
        else
            ply:SetModel(table.Random(
                {
                    "models/player/t_guerilla.mdl",
                    "models/player/t_leet.mdl",
                    "models/player/t_phoenix.mdl",
                    "models/player/t_arctic.mdl",
                    --"models/player/terror.mdl",
                }
            ))
        end
    end 
end 

local function IsValidTarget(bot,target)

	if (IsValid(target)) then
		if (target:EntIndex() == bot:EntIndex()) then
			return false
		end
		if (target:IsPlayer() and target:Team() == bot:Team()) then
			return false
		end
		if (target:Health() < 0) then
			return false
		end
		if (target:IsPlayer() and target:Team() == 1) then
			return false
		end
		if (target:EntIndex() == bot.ControllerBot:EntIndex()) then
			return false
		end
		if (target:IsFlagSet(FL_NOTARGET)) then
			return false
		end
		if (target:EntIndex() == bot:EntIndex()) then
			return false
		end
		return true
	end
	return false

end
function lookForNearestPlayer(bot)
	local npcs = {}
		for k,v in ipairs(ents.FindInSphere(bot:GetPos(), 8000000)) do
			if (v:IsPlayer() and v:Health() > 0 and IsValidTarget(bot,v)) then
				table.insert(npcs, v)	
			end
		end
		return table.Random(npcs)
end
function GM:DoPlayerDeath( ply, attacker, dmginfo )
    ply:CreateRagdoll()
    ply.BuyLoadout = {}
    for k,v in ipairs(ply:GetWeapons()) do
        if (v:GetClass() == "weapon_c4_cstrike") then
            ply:DropWeapon(v)
        end
    end
	timer.Simple(0.2, function()
	
		for k,v in ipairs(player.GetAll()) do
			if (v.TargetEnt == ply) then
				v.TargetEnt = nil
			end
		end

	end)
    timer.Simple(0.05, function()
        if (!ply:Alive()) then
            ply:Spectate(OBS_MODE_DEATHCAM)
            if (IsValid(attacker) and attacker:IsPlayer() and attacker:EntIndex() ~= ply:EntIndex()) then
                ply:SpectateEntity(attacker)
                attacker:AddFrags(1)
                if (attacker.TFBot) then
                    attacker.TargetEnt = lookForNearestPlayer(attacker)
                end
                if (attacker:Team() == ply:Team()) then
                    attacker:SetNWInt("Money", attacker:GetNWInt("Money",0) - 800)
                    ply:SetNWInt("Money", ply:GetNWInt("Money",0) + 800) 
                else
                    attacker:SetNWInt("Money", attacker:GetNWInt("Money",0) + 800)
                    ply:SetNWInt("Money", ply:GetNWInt("Money",0) + 800) 
                end
                timer.Simple(1.0, function()
                    if (!ply:Alive()) then
                        ply:SetObserverMode(OBS_MODE_FREEZECAM)
                        ply:SendLua([[surface.PlaySound("ui/freeze_cam.wav")]])
                        timer.Simple(4, function()
                            if (!ply:Alive()) then
                                ply:SpectateEntity(table.Random(getAlivePlayers()))
                                ply:SetObserverMode(OBS_MODE_CHASE)
                            end
                        end)
                    end
                end)
            else
                timer.Simple(5.5, function()
                    if (!ply:Alive()) then
                        ply:SpectateEntity(table.Random(getAlivePlayers()))
                        ply:SetObserverMode(OBS_MODE_CHASE)
                    end
                end)
            end
        end
    end)
end
hook.Add( "EntityTakeDamage", "CSArmorDamage", function( target, dmginfo )
    if (target:IsPlayer()) then
        if (target.TFBot) then
            local att = dmginfo:GetAttacker()
            timer.Create("UpdateTarget"..target:EntIndex(),0.5,1, function()
				target.TargetEnt = att
			end)
        end
    end
    if (target:IsPlayer() && target:Armor() > 0) then
        sound.Play("Player.DamageKevlar",target:GetPos())
    end
end)
function GM:ScalePlayerDamage( ply, hitgroup, dmginfo )
    if ( hitgroup == HITGROUP_HEAD ) then
        dmginfo:ScaleDamage( 3 )
        if (ply:Armor() > 0) then
            ply:EmitSound("Player.DamageHelmet")
            ply:EmitSound("Player.DamageHeadShot")
        else
            ply:EmitSound("Player.DamageHeadShot")
        end
            
        local angle = dmginfo:GetDamage() * -0.5
        if angle < -12 then
            angle = -12
        end
        local angle2 = dmginfo:GetDamage() * math.Rand(-1,1)
        if angle2 < -9 then
            angle2 = -9
        elseif angle2 < 9 then
            angle2 = 9
        end
        ply:SendLua([[LocalPlayer().CSPunchAngle = Angle(]]..angle..[[,0,]]..angle2..[[)]])
    else
        dmginfo:ScaleDamage( 1 )
        local angle = dmginfo:GetDamage() * -0.1
        if angle < -4 then
            angle = -4
        end
        ply:SendLua([[LocalPlayer().CSPunchAngle = Angle(]]..angle..[[,0,0)]])
    end
end

concommand.Add( "random_team", function( ply, cmd, args )

	local nDiffBetweenTeams = 0;
	local m_iLightestTeam = 0;
	local m_iHeaviestTeam = 0;
	local iMostPlayers = 0;
	local iLeastPlayers = game.MaxPlayers() + 1;
	local i = 1; 
	for k,v in ipairs(team.GetAllTeams()) do
			local iNumPlayers = team.NumPlayers(v);

			if ( iNumPlayers < iLeastPlayers ) then
				iLeastPlayers = iNumPlayers;
				m_iLightestTeam = k; 
			end

			if ( iNumPlayers > iMostPlayers ) then
				iMostPlayers = iNumPlayers;
				m_iHeaviestTeam = k; 
			end
	end 

	nDiffBetweenTeams = ( iMostPlayers - iLeastPlayers );
	if (team.NumPlayers(2) > team.NumPlayers(3)) then
		ply:SetTeam(3)	
	elseif (team.NumPlayers(2) < team.NumPlayers(3)) then
		ply:SetTeam(2)	
	else
		ply:SetTeam(math.random(2,3))	
	end
	if ply:Alive() and ply:Team() != 1 then ply:Spawn() end 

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

-- server-side
local function GetRandomItemByType(itemType, money)
    local candidates = {}

    for _, item in ipairs(BuyMenu.Items or {}) do
        if item.type == itemType and item.price <= money then
            table.insert(candidates, item)
        end
    end

    if #candidates == 0 then return nil end

    return candidates[math.random(#candidates)]
end

function BotBuyLoadout(ply)
    if not IsValid(ply) or not ply:IsBot() then return end

    local money = ply:GetNWInt("Money", 0)

    -- Buy Primary Weapon: Rifle, SMG, or Sniper
    local primaryTypes = { "rifle", "smg", "sniper" }
    local chosenPrimaryType = primaryTypes[math.random(#primaryTypes)]
    local primary = GetRandomItemByType(chosenPrimaryType, money)

    if primary then
        ply:Give(primary.class)
        timer.Simple(0.5, function()
            ply:SelectWeapon(primary.class)
        end)
        money = money - primary.price
        ply:SetNWInt("Money", money)
    end

    -- Buy Pistol
    local pistol = GetRandomItemByType("pistol", money)
    if pistol then
        ply:Give(pistol.class)
        timer.Simple(0.1, function()
            ply:SelectWeapon(pistol.class)
        end)
        money = money - pistol.price
        ply:SetNWInt("Money", money)
    end

    -- Buy Grenade(s) — allow up to 2
    for i = 1, 2 do
        local grenade = GetRandomItemByType("grenade", money)
        if grenade then
            ply:Give(grenade.class)
            money = money - grenade.price
            ply:SetNWInt("Money", money)
        else
            break
        end
    end

    ply:EmitSound("buttons/weapon_confirm.wav")
end
hook.Add("PlayerSpawn", "BotBuyLoadout", function(ply)
    if ply:IsBot() then
        timer.Simple(0.5, function()
            BotBuyLoadout(ply)
        end)
    end
end)

hook.Add("PlayerCanPickupWeapon", "ReplaceWeaponInSameSlot", function(ply, weapon)
    if not IsValid(ply) or not IsValid(weapon) then return true end

    local newSlot = weapon.Slot
    if newSlot == nil then return true end

    -- Remove existing weapon in same slot
    for _, wep in ipairs(ply:GetWeapons()) do
        if wep ~= weapon and wep.Slot == newSlot then
            ply:StripWeapon(wep:GetClass())
        end
    end

    return true
end)

hook.Add("PlayerPickedUpWeapon", "SelectNewWeaponAfterPickup", function(ply, weapon)
    if not IsValid(ply) or not IsValid(weapon) then return end

    -- Delay selection to ensure weapon is fully initialized
    timer.Simple(0.1, function()
        if IsValid(ply) and IsValid(weapon) then
            ply:SelectWeapon(weapon:GetClass())
        end
    end)
end)

hook.Add( "PlayerButtonDown", "PlayerButtonDownCStrike", function( pl, key )
	if key == KEY_M then
		pl:ConCommand("cstrike_changeteam")
    elseif key == KEY_B then
		pl:ConCommand("cs_openbuymenu")
	end  	
end)

util.AddNetworkString("CStrike_RequestClassMenu")
util.AddNetworkString("CStrike_SelectClassMenu")
util.AddNetworkString("CStrike_ClassSelection")

-- Send menu to player
net.Receive("CStrike_RequestClassMenu", function(_, ply)
    if not IsValid(ply) then return end
    net.Start("CStrike_SelectClassMenu")
    net.Send(ply)
end)

-- Receive chosen model and set it
net.Receive("CStrike_ClassSelection", function(_, ply)
    local mdl = net.ReadString()

    if not mdl or mdl == "" then return end

    -- Declare valid models per team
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

    if mdl == "__current__" then
        ply:SetModel(player_manager.TranslatePlayerModel(ply:GetInfo("cl_playermodel")))
        ply:SendLua([[RunConsoleCommand("cstrike_playermodel","]] .. player_manager.TranslatePlayerModel(ply:GetInfo("cl_playermodel")) .. [[")]])
        player_manager.SetPlayerClass(ply, "player_cstrike")
        return
    end
    local teamID = ply:Team()

    local valid = false

    if teamID == 2 and table.HasValue(tModels, mdl) then
        valid = true
    elseif teamID == 3 and table.HasValue(ctModels, mdl) then
        valid = true
    end

    if valid then
        ply:SetModel(mdl)
        ply:SendLua([[RunConsoleCommand("cstrike_playermodel","]]..mdl..[[")]])
        player_manager.SetPlayerClass(ply, "player_cstrike")
    else
        ply:ChatPrint("You can't choose that class on your team.")
    end
end)
