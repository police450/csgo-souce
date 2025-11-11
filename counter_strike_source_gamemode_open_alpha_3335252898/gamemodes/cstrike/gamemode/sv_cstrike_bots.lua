if CLIENT then return end

--[[LEADBOT STANDALONE V1.0_DEV by Lead]]--
--[["For epic developers who don't have friends to play with. 😎"]]--
--[[ONLY MEAN TO BE USED WITHIN Team Fortress 2 Gamemode Dev!!!]]--

local profiles = {}
local bots = {}

--local names = {"LeadKiller", "A Random Person", "Foxie117", "G.A.M.E.R v24", "Agent Agrimar"}
local names = {"A Professional With Standards", "AimBot", "AmNot", "Aperture Science Prototype XR7", "Archimedes!", "BeepBeepBoop", "Big Mean Muther Hubbard", "Black Mesa", "BoomerBile", "Cannon Fodder", "CEDA", "Chell", "Chucklenuts", "Companion Cube", "Crazed Gunman", "CreditToTeam", "CRITRAWKETS", "Crowbar", "CryBaby", "CrySomeMore", "C++", "DeadHead", "Delicious Cake", "Divide by Zero", "Dog", "Force of Nature", "Freakin' Unbelievable", "Gentlemanne of Leisure", "GENTLE MANNE of LEISURE ", "GLaDOS", "Glorified Toaster with Legs", "Grim Bloody Fable", "GutsAndGlory!", "Hat-Wearing MAN", "Headful of Eyeballs", "Herr Doktor", "HI THERE", "Hostage", "Humans Are Weak", "H@XX0RZ", "I LIVE!", "It's Filthy in There!", "IvanTheSpaceBiker", "Kaboom!", "Kill Me", "LOS LOS LOS", "Maggot", "Mann Co.", "Me", "Mega Baboon", "Mentlegen", "Mindless Electrons", "MoreGun", "Nobody", "Nom Nom Nom", "NotMe", "Numnutz", "One-Man Cheeseburger Apocalypse", "Poopy Joe", "Pow!", "RageQuit", "Ribs Grow Back", "Saxton Hale", "Screamin' Eagles", "SMELLY UNFORTUNATE", "SomeDude", "Someone Else", "Soulless", "Still Alive", "TAAAAANK!", "Target Practice", "ThatGuy", "The Administrator", "The Combine", "The Freeman", "The G-Man", "THEM", "Tiny Baby Man", "Totally Not A Bot", "trigger_hurt", "WITCH", "ZAWMBEEZ", "Ze Ubermensch", "Zepheniah Mann", "0xDEADBEEF", "10001011101"}
local classtbl4d = {"tank_l4d","boomer","boomer","boomer","jockey","charger","charger","spitter","spitter","smoker","hunter"}
local classtb = {"scout", "soldier", "pyro", "demoman", "heavy", "engineer", "medic", "sniper", "spy"}
local bot_class = CreateConVar("bot_keep_class_after_death", "0", {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY})
local bot_diff = CreateConVar("bot_difficulty", "1", {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY}, "Sets the difficulty level for the bots. Values are: 0=easy, 1=normal, 2=hard, 3=expert. Default is \"Normal\" (1).")
local bot_respawn = CreateConVar("bot_npc_respawn", "0", {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY}, "Should the NPC bots respawn?")
local tf_bot_notarget = CreateConVar("bot_notarget", "0", {FCVAR_ARCHIVE, FCVAR_NOTIFY})
local tf_bot_melee_only = CreateConVar("bot_melee_only", "0", {FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY})

local function IsValidTarget(bot,target)

	if (IsValid(target)) then
		if (target:EntIndex() == bot:EntIndex()) then
			return false
		end
		if (target:IsPlayer() and target:Team() == bot:Team()) then
			return false
		end
		if (target:Health() < 1) then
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
				local nearbyEnemies = 0
				local hasSeenEnemyThisFrame = false
				local enemyPos = nil
		for k,v in ipairs(ents.FindInSphere(bot:GetPos(), 2048)) do
			if (v:IsPlayer() and v:Health() > 1 and IsValidTarget(bot,v) and bot:Visible(v)) then
						
				nearbyEnemies = nearbyEnemies + 1
				local context = { count = nearbyEnemies, place = currentPlace }
				table.insert(npcs, v)	
			end
		end
		BotChatter:Say(bot, "EnemySpotted", context)
		return table.Random(npcs)
end

function LBAddProfile(tab) 
	if profiles[tab["name"]] then return end
	table.insert(profiles, tab) 
end
 
function LBAddBot(team)
	--if !profiles[name] then MsgN("That is not a valid bot!") return end
	if !navmesh.IsLoaded() then
		navmesh.BeginGeneration()
		for k, v in pairs(player.GetAll()) do
			v:ChatPrint("GENERATING NAV")
		end
	end
	local diff = GetConVar("bot_difficulty"):GetFloat() -- math.random(3)
--[[local diffn = "Normal"
	if diff == 0 then
		diffn = "Easy"
	if diff == 1 then 
		diffn = "Normal"
	elseif diff == 2 then
		diffn = "Hard"
	elseif diff == 3 then
		diffn = "Expert"
	end]]
	local name = table.Random(names) -- .." (bot) "..diffn --"Bot"..math.random(0, 99)
	local bot = player.CreateNextBot(name)
	local teamd = 2
	if team == 1 then
		teamd = 3
	end
	
	bot.ControllerBot = ents.Create("ctf_bot_navigator")
	bot.ControllerBot:Spawn()
	bot.LastPath = nil
	bot.CurSegment = 2
	for k, v in pairs(player.GetAll()) do
		v:ChatPrint(tostring(team))
	end
end

function LBFindClosest(bot)
	local players = player.GetHumans()
	local distance = 9999
	local player = player.GetHumans()[1]
	local distanceplayer = 9999
	for k, v in pairs(players) do
		distanceplayer = v:GetPos():Distance(bot:GetPos())
		if distance > distanceplayer and v ~= bot then
			distance = distanceplayer
			player = v
		end
	end

	----print(player:Nick().." is the closest!")
	bot.FollowPly = player
end

hook.Add("PlayerHurt", "LeadBot_Death", function(ply, attacker, hp, dmg)
    if ply.TFBot then
        if (attacker:IsPlayer() and attacker:EntIndex() ~= ply:EntIndex()) then
			ply.TargetEnt = attacker
		end
    end
end)

local function LeadBot_S_Add(team2)
	if !navmesh.IsLoaded() then
		ErrorNoHalt("There is no navmesh! Generate one using \"nav_generate\"!\n")
		return
	end

	local name = table.Random(names) or "Bot"
	local bot = player.CreateNextBot(name)
	local teamv = 2
	if team2 == 1 then
		teamv = 3
	end

	if !IsValid(bot) then ErrorNoHalt("[LeadBot] Player limit reached!\n") return end

	bot.LastSegmented = CurTime() + 1

	bot.ControllerBot = ents.Create("ctf_bot_navigator")
	bot.ControllerBot:Spawn()
	bot.ControllerBot:SetOwner(bot)

	bot.LastPath = nil
	bot.CurSegment = 2
	bot.Pitch = math.Rand(75,120)
	bot.NextChatTime = 0
	bot.TFBot = true
    bot.LastEnemyCount = 0 -- For chatter
    bot.SpottedEnemyTime = 0 -- For chatter
	bot.BotStrategy = math.random(0, 1)

    --timer.Simple(1, function()
        ----TalkToMe(bot, "join")
    --end)
	local ply = bot
	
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
	
	local random = math.random(1,9)
	bot.TFBot = true
	timer.Simple(0.1, function()
	
		bot:Spawn()

	end)

	MsgN("[LeadBot] Bot " .. name .. " with strategy " .. bot.BotStrategy .. " added!")
end

hook.Add("PostCleanupMap", "LeadBot_S_PostCleanup", function()
	for k, v in pairs(player.GetBots()) do
		if v.TFBot then
			v.ControllerBot = ents.Create("ctf_bot_navigator")
			v.ControllerBot:Spawn()
			v.ControllerBot:SetOwner(v)
		end
	end
end)

hook.Add("PlayerDeath", "LeadBot_S_Death", function(bot)
	if bot.TFBot then
		BotChatter:Say(bot, "Pain", {})
	end
end)

hook.Add("StartCommand", "LeadBot_S_Command", function(bot, cmd)
	if bot.TFBot then
	end
end)


hook.Add("PlayerSpawn", "LeadBot_S_PlayerSpawn", function(bot)
end)
hook.Add("SetupMove", "LeadBot_Control2", function(bot, mv, cmd)

	local buttons = 0
	if bot.TFBot then

		if bot:Team() == 3 then -- Counter-Terrorist (Rescue team)
			for _, hostage in ipairs(ents.FindByClass("hostage_entity")) do
				if IsValid(hostage) and hostage:GetPos():Distance(bot:GetPos()) < 80 then
					-- Look at the hostage
					local lookAng = (hostage:GetPos() - bot:GetShootPos()):Angle()
					bot:SetEyeAngles(lookAng)

					-- Press +use to interact
					mv:SetButtons(IN_USE)

					-- Tell the hostage to follow
					if hostage.SetEntity then
						hostage:SetEntity(bot)
					end
				end
			end
		end
        
		-- Objective-based logic
		local c4 = ents.FindByClass("planted_c4")[1]

		-- T-side logic
		if bot:Team() == 2 and bot:HasWeapon("weapon_c4_cstrike") then
			if IsValid(bot.BombTarget) and bot:GetPos():Distance(bot.BombTarget:GetPos()) < 128 then
				bot.botPos = bot.BombTarget:GetPos()
				-- CHATTER INTEGRATION: Planting bomb
				if not bot.isPlanting then
					bot.isPlanting = true
					BotChatter:Say(bot, "PlantingBomb")
				end
			else
				bot.isPlanting = false
			end
		end

		-- CT-side logic
		if bot:Team() == 3 and IsValid(c4) then
			bot.botPos = c4:GetPos()
			if bot:GetPos():Distance(c4:GetPos()) < 128 then
				-- CHATTER INTEGRATION: Defusing bomb
				if not bot.isDefusing then
					bot.isDefusing = true
					BotChatter:Say(bot, "DefusingBomb")
				end
			else
				bot.isDefusing = false
			end
		end

		if (GAMEMODE:IsBombTargetAvailable() and bot:Team() == 2 and IsValid(bot.BombTarget)) then
			local pos = bot.BombTarget:GetPos()
			local mins, maxs = bot.BombTarget:WorldSpaceAABB() -- https://forum.facepunch.com/gmoddev/lmcw/Brush-entitys-ent-GetPos/1/#postdwfmq
			pos = (mins + maxs) * 0.5
			bot.botPos = pos
		elseif bot:Team() == 3 and IsValid(ents.FindByClass("hostage_entity")[1]) then
			for _, hostage in ipairs(ents.FindByClass("hostage_entity")) do
				if hostage:GetEnemy() == bot then -- if it's following the bot
					local rescues = ents.FindByClass("info_hostage_rescue")
					if #rescues > 0 then
						bot.botPos = rescues[1]:GetPos()
						--mv:SetForwardSpeed(bot:GetMaxSpeed())
					end
				end
			end
		elseif (IsValid(bot.BombTarget)) then
			if (bot:GetNWBool("InBombTarget",false) == true) then
				if (bot:GetActiveWeapon():GetClass() != "weapon_c4_cstrike") then
					bot:SelectWeapon("weapon_c4_cstrike")
				end
			end
		elseif (IsValid(c4) and bot:Team() == 3) then
				bot.botPos = c4:GetPos()
				--mv:SetForwardSpeed(bot:GetWalkSpeed())
				local shouldvegoneforthehead = c4:EyePos()
				local bone = 1
				shouldvegoneforthehead = c4:GetBonePosition(bone) or c4:WorldSpaceCenter()

				local lerp = 1.2
				if bot.Difficulty == 0 then
					lerp = 0.9
				elseif bot.Difficulty == 2 then
					lerp = 2
				elseif bot.Difficulty == 3 then
					lerp = 4
				end
			if (bot.TargetEnt and !bot:Visible(bot.TargetEnt) || !bot.TargetEnt ) then
				bot:SetEyeAngles(LerpAngle(FrameTime() * 5 * lerp, bot:EyeAngles(), (shouldvegoneforthehead - bot:GetShootPos()):GetNormalized():Angle()))
			end
		else
			if (bot.TargetEnt != nil) then
				bot.botPos = bot.TargetEnt:GetPos()
			else
					-- our enemy doesn't exist anymore, find a random spot every 1.5 seconds
					if (CurTime() > bot.LastSegmented) then
						bot.botPos = bot.ControllerBot:FindSpot("random", {radius = 9500})
			        	bot.LastSegmented = CurTime() + 10
					end
			end
		end
		
		local nearbyEnemies = 0
		local hasSeenEnemyThisFrame = false
		local enemyPos = nil
		for _, v in ipairs(ents.FindInSphere(bot:GetPos(), 2048)) do
			if IsValidTarget(bot, v) and bot:Visible(v) then
				hasSeenEnemyThisFrame = true
				nearbyEnemies = nearbyEnemies + 1
				enemyPos = v:GetPos()
			end
		end
		local currentPlace = BotChatter:GetPlaceName(bot:GetPos())
		
		local context = { count = nearbyEnemies, place = currentPlace }
		-- if our targetent is not alive, don't do anything until it's nil
		for k,v in ipairs(ents.FindInSphere(bot:GetPos(), bot:GetModelRadius() * 1.02)) do
			if (v:IsPlayer() and v:Team() ~= bot:Team()) then
				if (!timer.Exists("UpdateTarget"..bot:EntIndex())) then
					timer.Create("UpdateTarget"..bot:EntIndex(),0.5,1, function()
						bot.TargetEnt = v
						BotChatter:Say(bot, "EnemySpotted", context)
						timer.Create("UpdateTarget"..v:EntIndex(),0.5,1, function()
							v.TargetEnt = bot
						end)
					end)
				end
			end
		end
		for k,v in ipairs(ents.FindInSphere(bot:GetPos(), 1200)) do
			if (v:IsPlayer() and v:Team() ~= bot:Team()) then
				if (!timer.Exists("UpdateTarget"..bot:EntIndex())) then
					timer.Create("UpdateTarget"..bot:EntIndex(),0.5,1, function()
						if (v:GetEyeTrace().Entity == bot) then
							bot.TargetEnt = v
							BotChatter:Say(bot, "EnemySpotted", context)
							timer.Create("UpdateTarget"..v:EntIndex(),0.5,1, function()
								if (bot:GetEyeTrace().Entity == v) then
									v.TargetEnt = bot
								end
							end)
						end
					end)
				end
			end
		end

		bot.CameraTest = true
				
		if (IsValid(bot.TargetEnt)) then
			if (!IsValidTarget(bot,bot.TargetEnt)) then
				bot.TargetEnt = lookForNearestPlayer(bot)
			end
		end
		bot.movingAway = false
	
		local controller = bot.ControllerBot
		if (controller ~= nil) then
			if (bot.botPos ~= nil) then
				controller.PosGen = bot.botPos
			end
		end
		if (bot.OverrideModelScale) then
			bot:SetModelScale(bot.OverrideModelScale)
		end
		if !IsValid(controller) then
			bot.ControllerBot = ents.Create("ctf_bot_navigator")
			bot.ControllerBot:Spawn()
			bot.ControllerBot:SetOwner(bot)
			controller = bot.ControllerBot
		else
			controller:SetPos(bot:GetPos())
			if IsValid(bot.P) then
				if bot.botPos != nil then
					bot.P:Compute(bot, controller.PosGen)
					bot.P:Update(bot, controller.PosGen)
				end
			end
		end
	
		local moveawayrange = bot:GetModelRadius()
		
			for k,v in ipairs(ents.FindInSphere(bot:GetPos(),moveawayrange)) do
				if (IsValid(v) and v:IsPlayer() and v:Team() == bot:Team() and v:EntIndex() != bot:EntIndex() and bot:GetNWBool("Taunting",false) != true) then
					local forward = bot:EyeAngles():Forward()
					local right = bot:EyeAngles():Right()
					local avoidVector = bot:GetPos()
					local between = bot:GetPos() - v:GetPos()
					local between2 = between:GetNormalized()
					avoidVector = avoidVector + ( Vector(1,1,1) - ( between2 / moveawayrange ) ) * between
					local vecDelta = v:WorldSpaceCenter() - bot:GetPos() + Vector(0.5,0.5,0.5) + Vector(0,0,72)
					local vRad = v:WorldSpaceAABB()
					vRad.z = 0
					local flAvoidRadius = vRad:Length()
					local flPushStrength = math.Remap(vecDelta:Length(), flAvoidRadius, 0, 0, 256)
					
					local vecPush
					if (bot:GetVelocity():Length2DSqr() > 0.1) then
						local vecVelocity = bot:GetVelocity()
						vecVelocity.z = 0.0
						local vecUp = Vector( 0, 0, 1 )
						vecPush = vecUp:Cross(vecVelocity)
					else
						local angView = bot:EyeAngles()
						angView.x = 0.0
						vecPush = angView:Right()
					end
					local vecSeparationVelocity = avoidVector * 50
					if (vecDelta:Dot(vecPush) < 0) then
						local vel = vecPush * flPushStrength
						vecSeparationVelocity = vel
					else
						local vel = vecPush * -flPushStrength
						vecSeparationVelocity = vel
					end
					local flMaxPlayerSpeed = bot:GetMaxSpeed()
					local flCropFraction = 1.33333333
					if (bot:Crouching() and bot:IsOnGround()) then
						flMaxPlayerSpeed = flMaxPlayerSpeed * flCropFraction
					end
					local flMaxPlayerSpeedSqr = flMaxPlayerSpeed * flMaxPlayerSpeed

					if ( vecSeparationVelocity:LengthSqr() > flMaxPlayerSpeedSqr ) then
						vecSeparationVelocity:Normalize()
						vecSeparationVelocity = vecSeparationVelocity * flMaxPlayerSpeed
					end
					local vAngles = bot:EyeAngles()
					vAngles.x = 0 
					local currentdir = vAngles:Forward()
					local rightdir = vAngles:Right()
					local vDirection = vecSeparationVelocity:GetNormalized()
					
					local fwd = vDirection:Dot( currentdir )
					local rt = vDirection:Dot( rightdir )

					local forward2 = fwd * flPushStrength
					local side = rt * flPushStrength
					
					avoidVector:Normalize()
					bot.movingAway = true
					bot.pushAwayMove = mv:GetForwardSpeed() + (forward2 * 0.5)
					mv:SetForwardSpeed(mv:GetForwardSpeed() + (forward2 * 0.5))
					mv:SetSideSpeed(mv:GetSideSpeed() + (side * 0.5))
				end
			end
			 --[[
		local BotCanTarget = tf_bot_notarget:GetBool()
 
		if ( bot:IsBot() and !BotCanTarget and !IsValid(bot.TargetEnt) ) then 
			
			if (math.random(1,4) == 1) then
				for k, v in pairs(player.GetBots()) do
					if v:IsPlayer() and v:EntIndex() != bot:EntIndex() and v:GetPos():Distance(bot:GetPos()) < 1200 and !IsValid(bot.TargetEnt) then
						if (!v:IsFriendly(bot)) then -- TODO: find a better way to do this
							local targetpos = v:EyePos() - Vector(0, 0, 10) -- bot eye check, don't start shooting targets just because we barely see their head
							local trace = util.TraceLine({start = bot:GetShootPos(), endpos = targetpos, filter = function( ent ) return ent == v end})

							if (math.random(1,4) == 1) then

								for _,trgt in ipairs(ents.FindInSphere(trace.HitPos, 230)) do
									if (trgt == bot.TargetEnt and !trgt:IsFlagSet(FL_NOTARGET) and !bot:IsL4D()) then
										bot.TargetEnt = trgt
									end
								end

							end
							if (!IsValid(bot.TargetEnt) && bot:IsL4D() and !v:IsFlagSet(FL_NOTARGET) ) then

								if (v:EntIndex() == bot:EntIndex()) then return end
								if (v:EntIndex() == bot.ControllerBot:EntIndex()) then return end
								bot.TargetEnt = v

							end
						end
					end
				end
			end
		end]]
				
		if !controller.nextRandomLook or controller.nextRandomLook < CurTime() then
			controller.LookAt = Angle(math.Rand(-45,45),math.Rand(-360,360),0)
			controller.nextRandomLook = CurTime() + math.Rand(1,3)
		end
		
	
		-- force a recompute
				if (bot.botPos) then
					bot.ControllerBot.PosGen = bot.botPos
				end

			if IsValid(bot.TargetEnt) and bot:Visible(bot.TargetEnt) and bot:GetPos():Distance(bot.TargetEnt:GetPos()) < 6000 and bot.TargetEnt:Health() > 0 then
				local shouldvegoneforthehead = bot.TargetEnt:EyePos()
				local bone = 1
				shouldvegoneforthehead = bot.TargetEnt:GetBonePosition(bone) or bot.TargetEnt:WorldSpaceCenter()

				local lerp = 1.2
				if bot.Difficulty == 0 then
					lerp = 0.9
				elseif bot.Difficulty == 2 then
					lerp = 2
				elseif bot.Difficulty == 3 then
					lerp = 4
				end
				bot:SetEyeAngles(LerpAngle(FrameTime() * 5 * lerp, bot:EyeAngles(), (shouldvegoneforthehead - bot:GetShootPos()):GetNormalized():Angle()))
			else
				
        		if (IsValid(c4)) then
					if (bot:Team() == 3) then return end
				end
				bot:SetEyeAngles(LerpAngle(FrameTime() * 5 * 1.2, bot:EyeAngles(), (controller.LookAt * 0.4))) 
			end
		if bot.ControllerBot.P then
			bot.LastPath = bot.ControllerBot.P:GetAllSegments()
		end
	
		if !bot.ControllerBot.P then
			return
		end
		if bot.CurSegment ~= 2 and !table.EqualValues( bot.LastPath, bot.ControllerBot.P:GetAllSegments() ) then
			bot.CurSegment = 2
		end
	
		------------------------------
		--------[[BOT EYES]]---------
		------------------------------
	end
end)
hook.Add("SetupMove", "LeadBot_Control", function(bot, mv, cmd)
	local buttons = 0
	if bot.TFBot then
		
		if (IsValid(bot.TargetEnt)) then
			if (!IsValidTarget(bot,bot.TargetEnt)) then
				bot.TargetEnt = lookForNearestPlayer(bot)
			end
		end

		local controller = bot.ControllerBot
		bot.movement = mv
		if bot:IsPlayer() and !bot:IsBot() then
			bot:PrintMessage(HUD_PRINTCENTER, "You're being controlled by a bot, ask an admin to stop being controlled.")
		end
		bot.ControllerBot:SetPos(bot:GetPos())

		local intel
		local fintel
		local intelcap
		local fintelcap
		local targetpos2 = Vector(0, 0, 0)

		------------------------------
		--------[[BOT LOGIC]]---------
		------------------------------
		
		if IsValid(bot.TargetEnt) then
			
			-- move to our target
			local distance = bot.TargetEnt:GetPos():Distance(bot:GetPos())

			-- back up if the target is really close
			-- TODO: find a random spot rather than trying to back up into what could just be a wall
			-- something like controller.PosGen = controller:FindSpot("random", {pos = bot:GetPos() - bot:GetForward() * 350, radius = 1000})?
			if (distance >= bot:GetModelRadius() and !bot:GetNWBool("Taunting",false) and IsValid(bot.TargetEnt) and !bot.TargetEnt:Visible(bot)) or distance >= 300 * bot:GetModelScale() and !bot:GetNWBool("Taunting",false) then
				--mv:SetForwardSpeed(bot:GetWalkSpeed())
            	--bot.botPos = bot.TargetEnt:GetPos()
			end
	
			-- back up if the target is really close
			-- TODO: find a random spot rather than trying to back up into what could just be a wall
			bot.LastSegmented = CurTime()
		end
			
			
		cmd:SetButtons(buttons)
	end
end)

hook.Remove("PlayerSpawn", "leadbot_spawn")

hook.Add("PlayerDisconnected", "leadbot_removed", function(ply)
	for k,v in ipairs(player.GetAll()) do
		if (k < 0) then
			GAMEMODE.round_active = false
		end
	end
	if IsValid(ply) and IsValid(ply.ControllerBot) then
		ply.ControllerBot:Remove()
	end
	
	ply:StopSound("MVM.GiantScoutLoop")
	ply:StopSound("MVM.GiantSoldierLoop")
	ply:StopSound("MVM.GiantPyroLoop")
	ply:StopSound("MVM.GiantDemomanLoop")
	ply:StopSound("MVM.GiantHeavyLoop")
end)

hook.Add("Think", "leadbot_think", function()
		----print(bot)
		--[[for m, n in pairs(ents.FindByClass("prop_buys")) do
			if n:GetPos():Distance(bot:GetPos()) < 120 then
				--print(n)
			end
		end]]
		--[[if bot:Team() == 1 then
			bot:SetTeam(TEAM_PLAYERS)
		end]]
		--[[if bot.TFBot then
			if IsValid(bot:GetActiveWeapon()) then
				local wep = bot:GetActiveWeapon()
				local ammoty = wep:GetPrimaryAmmoType() or wep.Primary.Ammo
				--bot:SetAmmo(32, ammoty)
			end]]

			--[[if nzRound:InState(ROUND_WAITING) and !IsValid(bot:GetActiveWeapon()) then
				bot:KillSilent()
			end]]	

			--if bot:GetActiveWeapon() == NULL or (IsValid(bot:GetActiveWeapon()) and bot:GetActiveWeapon():GetClass() ~= Entity(1):GetActiveWeapon():GetClass()) or !IsValid(bot:GetActiveWeapon()) then
				--if Entity(1):GetActiveWeapon():GetClass() ~= "nz_quickknife_crowbar" and Entity(1):GetActiveWeapon():GetClass() ~= "nz_grenade" and !IsValid(bot.UseTarget) then
					--bot:StripWeapons()
					--bot:Give(Entity(1):GetActiveWeapon():GetClass())
				--end
			--end
		--end
	--end
end)

hook.Add("OnPlayerReady", "leadbot_ready", function()
	RunConsoleCommand("lk.ready_bots")
end)
hook.Add("StartCommand", "leadbot_control", function(bot, cmd)
	if (bot.TFBot) then
		local buttons = 0
		
	
			if (bot.botPos) then
				if (bot:GetVelocity():Length2D() < 20 and bot:GetNWBool("Taunting",false) == false) then

					if (bot:IsOnGround() and !bot:Crouching()) then
						
						if (math.random(1,5) == 1 and !bot:Crouching()) then
							buttons = buttons + IN_JUMP
						end
						cmd:SetSideMove(table.Random({-1500,1500}))
						cmd:SetForwardMove(table.Random({-1500,1500}))
					else
						buttons = buttons + IN_DUCK
					end
					
				end
			end
		if (IsValid(bot.BombTarget)) then
			if (bot:GetNWBool("InBombTarget",false) == true) then
				if (bot:GetActiveWeapon():GetClass() != "weapon_c4_cstrike") then
					bot:SelectWeapon("weapon_c4_cstrike")
				end
			end
		end
		
		if bot:Team() == 2 and bot:HasWeapon("weapon_c4_cstrike") then
			if IsValid(bot.BombTarget) and bot:GetNWBool("InBombTarget", false) == true then
				-- Force bot to stand still and plant
				cmd:ClearMovement()
				cmd:SetButtons(IN_ATTACK)
				return
			end
		end

		if (GAMEMODE:IsBombTargetAvailable() and bot:Team() == 2 and IsValid(bot.BombTarget)) then
			local pos = bot.BombTarget:GetPos()
			local mins, maxs = bot.BombTarget:WorldSpaceAABB() -- https://forum.facepunch.com/gmoddev/lmcw/Brush-entitys-ent-GetPos/1/#postdwfmq
			pos = (mins + maxs) * 0.5
			bot.botPos = pos
		end
        local c4 = ents.FindByClass("planted_c4")[1]
        if (IsValid(c4)) then
			if (bot:Team() == 3) then
				buttons = buttons + IN_USE
			end
		end
		if (IsValid(bot:GetActiveWeapon())) then
			if (bot:GetActiveWeapon():Clip1() == 0 and bot:GetActiveWeapon():Ammo1() > 0) then
				cmd:SetButtons(IN_RELOAD)
			end
		end	
		if (bot.botPos) then
			if bot:GetVelocity():Length() <= 50 and bot:GetPos():Distance(bot.botPos) > bot:GetModelRadius() then
				for k,v in ipairs(ents.FindInSphere(bot:GetPos(), 90)) do
					if (string.find(v:GetClass(),"breakable")) then
						v:Fire("Break","",0)
					end
				end
			end
		end
		
		local curgoal = navmesh.GetNavArea(bot:GetPos(),128)
		if (curgoal ~= nil) then 
			if curgoal:HasAttributes(NAV_MESH_JUMP) then
				if (bot:IsOnGround()) then
					
					if (math.random(1,5) == 1 and !bot:Crouching()) then
						buttons = buttons + IN_JUMP
					end

				end
			end
			if curgoal:HasAttributes(NAV_MESH_CROUCH) then
				if (curgoal:HasAttributes(NAV_MESH_JUMP) and !bot:IsOnGround()) then
					if (math.random(1,5) == 1 and !bot:Crouching()) then
						buttons = buttons + IN_DUCK
					end
				elseif (!curgoal:HasAttributes(NAV_MESH_JUMP)) then
					buttons = buttons + IN_DUCK
				end
			end
		end
		if not IsValid(bot.TargetEnt) or not IsValidTarget(bot, bot.TargetEnt) then
			bot.TargetEnt = lookForNearestPlayer(bot)
		end
		if IsValid(bot.TargetEnt) then
			if (bot.TargetEnt:Health() > 0) then 
						if (bot:GetNWBool("Taunting",false) != true) then
							if (bot:Visible(bot.TargetEnt)) then
									if (IsValid(bot:GetActiveWeapon())) then
										if (math.random(1,2) == 1 and IsValidTarget(bot,bot.TargetEnt)) then
											buttons = buttons + IN_ATTACK
										end
									end
							end
						end

			end
		end
		cmd:SetButtons(buttons)
	end
end)

hook.Add("PostPlayerDeath", "leadbot_respawn", function(bot)
	if (IsValid(bot)) then
	end
end)

function table.EqualValues(t1,t2,ignore_mt)
	ignore_mt = ignore_mt or true
	local ty1 = type(t1)
	local ty2 = type(t2)
	if ty1 ~= ty2 then return false end
	-- non-table types can be directly compared
	if ty1 ~= 'table' and ty2 ~= 'table' then return t1 == t2 end
	-- as well as tables which have the metamethod __eq
	local mt = getmetatable(t1)
	if not ignore_mt and mt and mt.__eq then return t1 == t2 end
	for k1,v1 in pairs(t1) do
		local v2 = t2[k1]
		if v2 == nil or not table.EqualValues(v1,v2) then return false end
	end
	for k2,v2 in pairs(t2) do
		local v1 = t1[k2]
		if v1 == nil or not table.EqualValues(v1,v2) then return false end
	end
	return true
end

concommand.Add("print_save_data", function(ply)
	PrintTable(ply:GetSaveTable())
end)
concommand.Add("bot_kick_all", function() for k, v in pairs(player.GetBots()) do v:Kick("Kicked from server") end end)
concommand.Add("bot_bring_all", function(ply) for k, v in pairs(player.GetBots()) do v:SetPos(ply:GetPos()) end end)
concommand.Add("bot_goto", function(ply) local bots = {} for k, v in pairs(player.GetBots()) do table.insert(bots, v) end ply:SetPos(table.Random(bots):GetPos()) end)
concommand.Add("bot_bring", function(ply) local bots = {} for k, v in pairs(player.GetBots()) do table.insert(bots, v) end local pos = navmesh.GetNavArea(Entity(1):GetPos(), 5):GetRandomPoint() table.Random(bots):SetPos(pos) end)
concommand.Add("bot_kill_all", function() for k, v in pairs(player.GetBots()) do v:Kill() end end)
concommand.Add("bot_kill_bots", function() for k, v in pairs(player.GetBots()) do v:Kill() end end)
concommand.Add("bot_say", function(ply, _, args) for k, v in pairs(player.GetBots()) do v:Say(args[1]) end end)

--concommand.Add("lk.noclip", function(ply) if ply:GetMoveType() == MOVETYPE_NOCLIP then ply:SetMoveType(MOVETYPE_WALK) else ply:SetMoveType(MOVETYPE_NOCLIP) end end)
--concommand.Add("lk.downme", function(ply) ply:DownPlayer() end)
concommand.Add("bot_add", function(ply, _, _, args)   
	if (game.SinglePlayer()) then 
		--print("Doesn't work in Singleplayer!") 
	end 
	if ply:IsAdmin() or ply:IsSuperAdmin() then 
		for i=0, args[1]-1 do
			LeadBot_S_Add(args[2]) 
		end
	end 
end)
concommand.Add("bot_name_add", function(_, _, args) table.insert(names, args[1]) MsgN(args[1].." added to names list!") end)
concommand.Add("bot_quota", function(_, _, args) for i=0, args[1]-1 do LeadBot_S_Add() end end)

concommand.Add("bot_scramble", function(_, _, args) for k, v in pairs(player.GetBots()) do local teamd = TEAM_RED if math.random(2) == 1 then teamd = TEAM_BLU end v:SetTeam(teamd) end end)

--concommand.Add("lk.neutral", function(_, _, args) for k, v in pairs(player.GetBots()) do v:SetTeam(TEAM_NEUTRAL) end end)
--:SpectateEntity(table.Random(player.GetBots()))
concommand.Add("spectate_bot", function(ply, _, args) if args[1] == "2" then ply:Spectate(OBS_MODE_CHASE) return elseif args[1] == "1" then ply:Spectate(OBS_MODE_IN_EYE) return elseif args[1] == "3" then ply:Spectate(OBS_MODE_ROAMING) return end ply:StripWeapons() local bot = table.Random(player.GetBots()) ply:SpectateEntity(bot) ply:Spectate(OBS_MODE_IN_EYE) end)
concommand.Add("unspectate_bot", function(ply) ply:UnSpectate() ply:KillSilent() ply:Spawn() end)

--[[concommand.Add("bot_difficulty", function(_, _, args)
	if !args[1] then MsgN("Defines the skill of bots joining the game.") return
	local diffn = "easy"
	if args[1] == "2" then
		diffn = "medium"
	elseif args[1] == "3" then
		diffn = "hard" 
	end

	for k, v in pairs(player.GetBots()) do
		v.Difficulty = args[1]
	end 

	for k, v in pairs(player.GetAll()) do 
		v:ChatPrint("Difficulty has been set to "..args[1].." ("..diffn..")") 
	end 
end)]]


-- bot movement

function Astar( bot, start, goal )
	if ( !IsValid( start ) || !IsValid( goal ) ) then return false end
	if ( start == goal ) then return true end

	start:ClearSearchLists()

	start:AddToOpenList()

	local cameFrom = {}

	start:SetCostSoFar( 0 )

	start:SetTotalCost( heuristic_cost_estimate( bot, start, goal ) )
	start:UpdateOnOpenList()

	while ( !start:IsOpenListEmpty() ) do
		local current = start:PopOpenList() // Remove the area with lowest cost in the open list and return it
		if ( current == goal ) then
			return reconstruct_path( cameFrom, current )
		end

		current:AddToClosedList()

		for k, neighbor in pairs( current:GetAdjacentAreas() ) do
			local newCostSoFar = current:GetCostSoFar() + heuristic_cost_estimate( bot, current, neighbor )

			if ( neighbor:IsUnderwater() ) then // Add your own area filters or whatever here
				continue
			end
			
			if ( ( neighbor:IsOpen() || neighbor:IsClosed() ) && neighbor:GetCostSoFar() <= newCostSoFar ) then
				continue
			else
				neighbor:SetCostSoFar( newCostSoFar );
				neighbor:SetTotalCost( newCostSoFar + heuristic_cost_estimate( bot, neighbor, goal ) )

				if ( neighbor:IsClosed() ) then
				
					neighbor:RemoveFromClosedList()
				end

				if ( neighbor:IsOpen() ) then
					// This area is already on the open list, update its position in the list to keep costs sorted
					neighbor:UpdateOnOpenList()
				else
					neighbor:AddToOpenList()
				end

				cameFrom[ neighbor:GetID() ] = current:GetID()
			end
		end
	end

	return false
end

function heuristic_cost_estimate( m_me, start, goal )
	-- this term causes the same bot to choose different routes over time,
	-- but keep the same route for a period in case of repaths
	local timeMod = math.floor(CurTime() / 10) + 1
	local entIndex = m_me:EntIndex()
	local areaID = start:GetID()
	local preference = 1.0 + 50.0 * (1.0 + math.cos(entIndex * areaID * timeMod))
	// Perhaps play with some calculations on which corner is closest/farthest or whatever
	return start:GetCenter():Distance( goal:GetCenter() ) * preference
end

// using CNavAreas as table keys doesn't work, we use IDs
function reconstruct_path( cameFrom, current )
	local total_path = { current }

	current = current:GetID()
	while ( cameFrom[ current ] ) do
		current = cameFrom[ current ]
		table.insert( total_path, navmesh.GetNavAreaByID( current ) )
	end
	return total_path
end

function AstarVector( bot, start, goal )
	local startArea = navmesh.GetNearestNavArea( start )
	local goalArea = navmesh.GetNearestNavArea( goal )
	return Astar( bot, startArea, goalArea )
end

function drawThePath( path, time )
	local prevArea
	for _, area in pairs( path ) do
		debugoverlay.Sphere( area:GetCenter(), 8, time or 9, color_white, true  )
		if ( prevArea ) then
			debugoverlay.Line( area:GetCenter(), prevArea:GetCenter(), time or 9, color_white, true )
		end

		area:Draw()
		prevArea = area
	end
end

concommand.Add( "test_astar", function( ply )

	// Use the start position of the player who ran the console command
	local start = navmesh.GetNearestNavArea( ply:GetPos() )

	// Target position, use the player's aim position for this example
	local goal = navmesh.GetNearestNavArea( ply:GetEyeTrace().HitPos )

	local path = Astar( ply, start, goal )
	if ( !istable( path ) ) then // We can't physically get to the goal or we are in the goal.
		return
	end

	PrintTable( path ) // Print the generated path to console for debugging
	
	if (GetConVar("developer"):GetInt() > 0) then
		drawThePath( path ) // Draw the generated path for 9 seconds
	end

end)

local rePathDelay = 1 // How many seconds need to pass before we need to remake the path to keep it updated
hook.Add( "StartCommand", "TFBot_Movement", function( ply, cmd )

	// Only run this code on bots, and only if bot_mimic is set to 0
	if ( !ply.TFBot || ply.botPos == nil ) then return end
	local currentArea = navmesh.GetNearestNavArea( ply:GetPos(), false, 62, true )
	cmd:ClearMovement()

	// internal variable to regenerate the path every X seconds to keep the pace with the target player
	ply.lastRePath = ply.lastRePath or 0

	// internal variable to limit how often the path can be (re)generated
	ply.lastRePath2 = ply.lastRePath2 or 0 

	if ( ply.path && ply.lastRePath + rePathDelay < CurTime() && currentArea != ply.targetArea ) then
		ply.path = nil
		ply.lastRePath = CurTime()
	end

	if ( !ply.path && ply.lastRePath2 + rePathDelay < CurTime() ) then

		local targetPos = ply.botPos // target position to go to, the first player on the server)
		local targetArea = navmesh.GetNearestNavArea( targetPos )

		ply.targetArea = nil
		ply.path = Astar( ply, currentArea, targetArea )
		if ( !istable( ply.path ) ) then // We are in the same area as the target, or we can't navigate to the target
			ply.path = nil // Clear the path, bail and try again next time
			ply.lastRePath2 = CurTime()
			return
		end
		//PrintTable( ply.path )

		// TODO: Add inbetween points on area intersections
		// TODO: On last area, move towards the target position, not center of the last area
		table.remove( ply.path ) // Just for this example, remove the starting area, we are already in it!
	end

	// We have no path, or its empty (we arrived at the goal), try to get a new path.
	if ( !ply.path || #ply.path < 1 ) then
		ply.path = nil
		ply.targetArea = nil
		return
	end

	// We got a path to follow to our target!
	if (GetConVar("developer"):GetInt() > 0) then
		drawThePath( ply.path, .1 ) // Draw the path for debugging
	end

	// Select the next area we want to go into
	if ( !IsValid( ply.targetArea ) ) then
		ply.targetArea = ply.path[ #ply.path ]
	end

	// The area we selected is invalid or we are already there, remove it, bail and wait for next cycle
	if ( !IsValid( ply.targetArea ) || ( ply.targetArea == currentArea && ply.targetArea:GetCenter():Distance( ply:GetPos() ) < 100 ) ) then
		table.remove( ply.path ) // Removes last element
		ply.targetArea = nil
		return
	end

	// We got the target to go to, aim there and MOVE
	local targetang = ( ply.targetArea:GetCenter() - ply:GetPos() ):GetNormalized():Angle()
	if (ply:GetNWBool("Taunting",false) == true) then 
		cmd:SetForwardMove( 0 )
	else
		cmd:SetViewAngles( targetang )
		cmd:SetForwardMove( ply:GetMaxSpeed() )
	end

end )



--[[
    CS:S Bot Chatter System & AI Integration (Advanced)
    - Self-contained chatter database.
    - Advanced statement queue with redundancy checks and meme transmission.
    - Meme system for inter-bot communication (bomb status, help requests).
    - Expanded contextual triggers for a more dynamic and intelligent AI.
]]

--=============================================================================--
--                        BOT CHATTER SYSTEM & MEMES                           --
--=============================================================================--

BotChatter = {}
BotChatter.StatementQueue = {}
BotChatter.BaseDir = "bot"

-- Meme System: Allows bots to transmit game state info to teammates.
BotMemes = {}

--- Base Meme ---
function BotMemes:Create(type)
    local meme = { type = type }
    --- Transmits the meme to all friendly bots.
    function meme:Transmit(sender)
        for _, ply in ipairs(team.GetPlayers(sender:Team())) do
            if IsValid(ply) and ply:IsBot() and ply ~= sender then
                self:Interpret(sender, ply)
            end
        end
    end
    --- How a receiving bot interprets this meme. To be overridden.
    function meme:Interpret(sender, receiver) end
    return meme
end

--- HelpMeme: A bot is calling for backup. ---
function BotMemes:Help(place)
    local meme = BotMemes:Create("Help")
    meme.place = place
    function meme:Interpret(sender, receiver)
        -- A simple interpretation: if not busy, move towards the location of the call.
        if not receiver.TargetEnt then
            receiver.botPos = sender:GetPos()
            BotChatter:Say(receiver, "OnMyWay")
        end
    end
    return meme
end

--- BombsiteStatusMeme: Reports if a bombsite is clear or planted. ---
function BotMemes:BombsiteStatus(zoneIndex, status)
    local meme = BotMemes:Create("BombsiteStatus")
    meme.zoneIndex = zoneIndex
    meme.status = status -- "CLEAR" or "PLANTED"
    function meme:Interpret(sender, receiver)
        -- In a full gamemode, this would update the bot's internal knowledge state.
        -- For now, we can make the bot acknowledge.
        if receiver.lastAcknowledgedMeme ~= sender:EntIndex() then
             BotChatter:Say(receiver, "Affirmative")
             receiver.lastAcknowledgedMeme = sender:EntIndex()
        end
    end
    return meme
end

-- The botchatter.db is now converted into a Lua table directly.
BotChatter.Database = {
    Places = {
        BombsiteA = { name = "BombsiteA", isPlace = true, speakables = { { phrase = "a.wav", criteria = {} } } },
        BombsiteB = { name = "BombsiteB", isPlace = true, speakables = { { phrase = "b.wav", criteria = {} } } },
        BombsiteC = { name = "BombsiteC", isPlace = true, speakables = { { phrase = "c.wav", criteria = {} } } },
        HostageRescueZone = { name = "HostageRescueZone", isPlace = true, speakables = { { phrase = "rescue_zone.wav", criteria = {} }, { phrase = "rescue_zone2.wav", criteria = {} } } },
        VipRescueZone = { name = "VipRescueZone", isPlace = true, speakables = { { phrase = "rescue_zone.wav", criteria = {} }, { phrase = "rescue_zone2.wav", criteria = {} } } },
        CTSpawn = { name = "CTSpawn", isPlace = true, speakables = { { phrase = "ct_spawn.wav", criteria = {} } } },
        TSpawn = { name = "TSpawn", isPlace = true, speakables = { { phrase = "t_spawn.wav", criteria = {} } } },
        Bridge = { name = "Bridge", isPlace = true, speakables = { { phrase = "bridge.wav", criteria = {} } } },
        Middle = { name = "Middle", isPlace = true, speakables = { { phrase = "middle.wav", criteria = {} } } },
        House = { name = "House", isPlace = true, speakables = { { phrase = "house.wav", criteria = {} } } },
        Apartment = { name = "Apartment", isPlace = true, speakables = { { phrase = "apartment.wav", criteria = {} } } },
        Apartments = { name = "Apartments", isPlace = true, speakables = { { phrase = "apartments.wav", criteria = {} } } },
        Market = { name = "Market", isPlace = true, speakables = { { phrase = "market.wav", criteria = {} }, { phrase = "market2.wav", criteria = {} } } },
        Sewers = { name = "Sewers", isPlace = true, speakables = { { phrase = "sewers.wav", criteria = {} }, { phrase = "sewers2.wav", criteria = {} } } },
        Tunnel = { name = "Tunnel", isPlace = true, speakables = { { phrase = "tunnel.wav", criteria = {} }, { phrase = "tunnel2.wav", criteria = {} } } },
        Ducts = { name = "Ducts", isPlace = true, speakables = { { phrase = "vents.wav", criteria = {} }, { phrase = "vents2.wav", criteria = {} }, { phrase = "ventilation_system.wav", criteria = {} } } },
        Village = { name = "Village", isPlace = true, speakables = { { phrase = "villiage.wav", criteria = {} } } },
        Roof = { name = "Roof", isPlace = true, speakables = { { phrase = "roof.wav", criteria = {} } } },
        Upstairs = { name = "Upstairs", isPlace = true, speakables = { { phrase = "upstairs.wav", criteria = {} } } },
        Downstairs = { name = "Downstairs", isPlace = true, speakables = { { phrase = "downstairs.wav", criteria = {} } } },
        Basement = { name = "Basement", isPlace = true, speakables = { { phrase = "basement.wav", criteria = {} } } },
        Crawlspace = { name = "Crawlspace", isPlace = true, speakables = { { phrase = "crawlspace.wav", criteria = {} } } },
        Kitchen = { name = "Kitchen", isPlace = true, speakables = { { phrase = "kitchen.wav", criteria = {} }, { phrase = "kitchen2.wav", criteria = {} } } },
        Inside = { name = "Inside", isPlace = true, speakables = { { phrase = "inside.wav", criteria = {} } } },
        Outside = { name = "Outside", isPlace = true, speakables = { { phrase = "outside.wav", criteria = {} } } },
        Tower = { name = "Tower", isPlace = true, speakables = { { phrase = "tower.wav", criteria = {} } } },
    },
    Chatter = {
        EnemySpotted = { name = "EnemySpotted", radioEvent = "EVENT_RADIO_ENEMY_SPOTTED", isImportant = false, speakables = {
            { phrase = "one_guy.wav", criteria = { count = 1 } },
            { phrase = "two_of_them.wav", criteria = { count = 2 } },
            { phrase = "three.wav", criteria = { count = 3 } },
            { phrase = "three_of_them.wav", criteria = { count = 3 } },
            { phrase = "a_bunch_of_them.wav", criteria = { count = "Many" } },
            { phrase = "theyre_all_over_the_place2.wav", criteria = { count = "Many" } },
            { phrase = "theyre_everywhere2.wav", criteria = { count = "Many" } },
            { phrase = "theres_too_many_of_them.wav", criteria = { count = "Many" } },
        } },
        EnemyDown = { name = "EnemyDown", radioEvent = "EVENT_RADIO_ENEMY_DOWN", isImportant = false, speakables = {
            { phrase = "enemy_down.wav", criteria = {} }, { phrase = "enemy_down2.wav", criteria = {} }
        } },
        InCombat = { name = "InCombat", radioEvent = "EVENT_RADIO_ENEMY_SPOTTED", isImportant = false, speakables = {
            { phrase = "attacking.wav", criteria = {} }, { phrase = "in_combat.wav", criteria = {} }, { phrase = "in_combat2.wav", criteria = {} }
        } },
        Clear = { name = "Clear", radioEvent = "EVENT_RADIO_SECTOR_CLEAR", isImportant = false, speakables = {
            { phrase = "clear.wav", criteria = {} }, { phrase = "area_clear.wav", criteria = {} }, { phrase = "all_clear_here.wav", criteria = {} }
        } },
        RequestReport = { name = "RequestReport", radioEvent = "EVENT_RADIO_REPORT_IN_TEAM", isImportant = false, speakables = {
            { phrase = "report_in_team.wav", criteria = {} }, { phrase = "where_are_they.wav", criteria = {} }
        } },
        KilledMyEnemy = { name = "KilledMyEnemy", radioEvent = "EVENT_RADIO_ENEMY_DOWN", isImportant = false, speakables = {
            { phrase = "hes_dead.wav", criteria = {} }, { phrase = "got_him.wav", criteria = {} }, { phrase = "took_him_out.wav", criteria = {} }
        } },
        LostEnemy = { name = "LostEnemy", isImportant = false, speakables = {
            { phrase = "he_got_away.wav", criteria = {} }, { phrase = "i_lost_him.wav", criteria = {} }
        } },
        NoEnemiesLeft = { name = "NoEnemiesLeft", isImportant = false, speakables = {
            { phrase = "that_was_the_last_one.wav", criteria = {} }
        } },
        OneEnemyLeft = { name = "OneEnemyLeft", isImportant = false, speakables = {
            { phrase = "one_guy_left.wav", criteria = {} }
        } },
        TwoEnemiesLeft = { name = "TwoEnemiesLeft", isImportant = false, speakables = {
            { phrase = "two_enemies_left.wav", criteria = {} }
        } },
        ThreeEnemiesLeft = { name = "ThreeEnemiesLeft", isImportant = false, speakables = {
            { phrase = "three_left.wav", criteria = {} }
        } },
        Help = { name = "Help", radioEvent = "EVENT_RADIO_TAKING_FIRE", isImportant = false, speakables = {
            { phrase = "taking_fire_need_assistance2.wav", criteria = {} }, { phrase = "help.wav", criteria = {} }, { phrase = "need_help2.wav", criteria = {} }
        } },
        Affirmative = { name = "Affirmative", radioEvent = "EVENT_RADIO_AFFIRMATIVE", isImportant = true, speakables = {
            { phrase = "affirmative.wav", criteria = {} }, { phrase = "roger.wav", criteria = {} }, { phrase = "roger_that.wav", criteria = {} }
        } },
        Negative = { name = "Negative", radioEvent = "EVENT_RADIO_NEGATIVE", isImportant = true, speakables = {
            { phrase = "ahh_negative.wav", criteria = {} }, { phrase = "negative.wav", criteria = {} }, { phrase = "no.wav", criteria = {} }
        } },
        BombsiteClear = { name = "BombsiteClear", radioEvent = "EVENT_RADIO_SECTOR_CLEAR", isImportant = true, speakables = {
            { phrase = "clear.wav", criteria = {} }, { phrase = "nothing.wav", criteria = {} }
        } },
        DefusingBomb = { name = "DefusingBomb", radioEvent = "EVENT_RADIO_COVER_ME", isImportant = true, speakables = {
            { phrase = "defusing.wav", criteria = {} }, { phrase = "defusing_bomb.wav", criteria = {} }
        } },
        PlantingBomb = { name = "PlantingBomb", radioEvent = "EVENT_RADIO_COVER_ME", isImportant = false, speakables = {
            { phrase = "planting_the_bomb.wav", criteria = { place = "ANY" } },
            { phrase = "planting.wav", criteria = { place = "ANY" } },
            { phrase = "planting_at_a.wav", criteria = { place = "BombsiteA" } },
            { phrase = "planting_at_b.wav", criteria = { place = "BombsiteB" } },
            { phrase = "planting_at_c.wav", criteria = { place = "BombsiteC" } },
        } },
        SpottedBomber = { name = "SpottedBomber", radioEvent = "EVENT_RADIO_ENEMY_SPOTTED", isImportant = true, speakables = {
            { phrase = "i_see_the_bomber.wav", criteria = {} }, { phrase = "hes_got_the_bomb.wav", criteria = {} }
        } },
        SpottedLooseBomb = { name = "SpottedLooseBomb", isImportant = true, speakables = {
            { phrase = "bombs_on_the_ground.wav", criteria = {} }, { phrase = "they_dropped_the_bomb.wav", criteria = {} }
        } },
        Pain = { name = "Pain", isImportant = false, speakables = {
            { phrase = "pain2.wav", criteria = {} }, { phrase = "pain5.wav", criteria = {} }, { phrase = "pain9.wav", criteria = {} }
        } },
        FriendlyFire = { name = "FriendlyFire", isImportant = true, speakables = {
            { phrase = "cut_it_out.wav", criteria = {} }, { phrase = "stop_it.wav", criteria = {} }, { phrase = "im_on_your_side.wav", criteria = {} }, { phrase = "hey.wav", criteria = {} }, { phrase = "ouch.wav", criteria = {} }
        } },
        -- Add more chatter definitions here as needed
    }
}


---
-- Queues a statement for a bot to say, with redundancy checks.
---
function BotChatter:Say(bot, phraseName, context, meme)
    if not IsValid(bot) or not bot.TFBot then return end

    local phraseData = self.Database.Chatter[phraseName]
    if not phraseData then return end
    
    context = context or {}

    -- Redundancy Check: Don't say the same important thing someone else is already queued to say.
    for _, stmt in ipairs(self.StatementQueue) do
        if stmt.phraseName == phraseName and phraseData.isImportant then
            -- If another bot has the same plan, change ours to "AgreeWithPlan"
            if phraseName == stmt.phraseName and context.place == stmt.context.place then
                phraseName = "AgreeWithPlan" -- A hypothetical phrase
                context = {}
                meme = nil
                break
            end
            return -- Don't queue redundant important messages
        end
    end

    table.insert(self.StatementQueue, {
        bot = bot,
        phraseName = phraseName,
        context = context,
        meme = meme,
        timestamp = CurTime()
    })
end

---
-- Selects a random valid speakable from a phrase based on context.
---
function BotChatter:GetSpeakable(phraseData, context)
    local validSpeakables = {}
    for _, speakable in ipairs(phraseData.speakables) do
        local crit = speakable.criteria
        local match = true
        if crit.count then
            local contextCount = context.count or 1
            if crit.count == "Many" and contextCount < 4 then match = false end
            if type(crit.count) == "number" and crit.count ~= contextCount then match = false end
        end
        if crit.place and crit.place ~= "ANY" and crit.place ~= (context.place or "UNDEFINED") then match = false end
        if match then table.insert(validSpeakables, speakable.phrase) end
    end
    if #validSpeakables > 0 then return table.Random(validSpeakables) end
    for _, speakable in ipairs(phraseData.speakables) do
        if not next(speakable.criteria) then table.insert(validSpeakables, speakable.phrase) end
    end
    if #validSpeakables > 0 then return table.Random(validSpeakables) end
    return nil
end

---
-- Gets the place name for a given position.
---
function BotChatter:GetPlaceName(pos)
    local area = navmesh.GetNearestNavArea(pos)
    if IsValid(area) then
        return area:GetPlace() -- Note: Requires place names in the navmesh.
    end
    return nil
end

-- Think hook to process the chatter queue
hook.Add("Think", "BotChatterThink", function()
    if #BotChatter.StatementQueue == 0 then return end
    
    -- Sort queue by timestamp to speak in order
    table.sort(BotChatter.StatementQueue, function(a, b) return a.timestamp < b.timestamp end)

    local statement = table.remove(BotChatter.StatementQueue, 1)
    if not IsValid(statement.bot) then return end
	if CurTime() < statement.bot.NextChatTime then return end
	 
    local bot = statement.bot
    local phraseData = BotChatter.Database.Chatter[statement.phraseName]
    if not phraseData then return end

    -- Handle place announcement
    local placeName = statement.context.place
    if placeName and BotChatter.Database.Places[placeName] then
        local placeSpeakable = BotChatter:GetSpeakable(BotChatter.Database.Places[placeName], {})
        if placeSpeakable then
            bot:EmitSound(table.concat({BotChatter.BaseDir, placeSpeakable}, "/"),125,bot.Pitch,1,CHAN_VOICE)
            bot:ChatPrint(string.format("[%s]", placeName))
            bot.NextChatTime = CurTime() + 0.75 -- Pause after saying place name
        end
    end
    
        if not IsValid(bot) then return end
        local speakable = BotChatter:GetSpeakable(phraseData, statement.context)
        if not speakable then return end

        bot:EmitSound(table.concat({BotChatter.BaseDir, speakable}, "/"),125,bot.Pitch,1,CHAN_VOICE)
        bot:ChatPrint(string.format("[%s]: %s", phraseData.name, speakable))
        
        -- Transmit any associated meme
        if statement.meme then
            statement.meme:Transmit(bot)
        end
        
        bot.NextChatTime = CurTime() + 2.0 -- Cooldown after main phrase
end)


-- CHATTER INTEGRATION: PlayerHurt
hook.Add("PlayerHurt", "LeadBot_HurtChatter", function(victim, attacker)
    if IsValid(attacker) and attacker:IsPlayer() and attacker ~= victim then
        if attacker:Team() == victim:Team() then
            BotChatter:Say(victim, "FriendlyFire")
        end
    end
end)