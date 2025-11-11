AddCSLuaFile()

ENT.Base 			= "base_nextbot"
ENT.Spawnable		= true

function ENT:Initialize()

	self:SetModel( table.Random({"models/Characters/Hostage_01.mdl","models/Characters/Hostage_02.mdl","models/Characters/hostage_03.mdl","models/Characters/hostage_04.mdl"}) )
	
	self.LoseTargetDist	= 2000	-- How far the enemy has to be before we lose them
	self.SearchRadius 	= 1000	-- How far to search for enemies
	self:SetHealth(100)
    self:SetSequence(self:SelectWeightedSequence(ACT_IDLE))
	self:SetPlaybackRate(1)
    self:SetCollisionGroup(COLLISION_GROUP_PUSHAWAY)

end

----------------------------------------------------
-- ENT:Get/SetEnemy()
-- Simple functions used in keeping our enemy saved
----------------------------------------------------
function ENT:SetEnemy(ent)
	self.Enemy = ent
end
function ENT:GetEnemy()
	return self.Enemy
end

----------------------------------------------------
-- ENT:HaveEnemy()
-- Returns true if we have a enemy
----------------------------------------------------
function ENT:HaveEnemy()
	-- If our current enemy is valid
	if ( self:GetEnemy() and IsValid(self:GetEnemy()) ) then
		-- If the enemy is too far
		if ( self:GetRangeTo(self:GetEnemy():GetPos()) > self.LoseTargetDist ) then
			-- If the enemy is lost then call FindEnemy() to look for a new one
			-- FindEnemy() will return true if an enemy is found, making this function return true
			return false
		-- If the enemy is dead( we have to check if its a player before we use Alive() )
		elseif ( self:GetEnemy():IsPlayer() and !self:GetEnemy():Alive() ) then
			return false
		end	
		-- The enemy is neither too far nor too dead so we can return true
		return true
	else
		-- The enemy isn't valid so lets look for a new one
		return false
	end
end

----------------------------------------------------
-- ENT:FindEnemy()
-- Returns true and sets our enemy if we find one
----------------------------------------------------
function ENT:FindEnemy()
	-- Search around us for entities
	-- This can be done any way you want eg. ents.FindInCone() to replicate eyesight
	return false
end

----------------------------------------------------
-- ENT:RunBehaviour()
-- This is where the meat of our AI is
----------------------------------------------------
function ENT:RunBehaviour()
	-- This function is called when the entity is first spawned. It acts as a giant loop that will run as long as the NPC exists
	while ( true ) do
		if (self:GetCycle() == 1) then
			self:SetCycle(0)
		end
		-- Lets use the above mentioned functions to see if we have/can find a enemy
		if ( self:HaveEnemy() ) then
			self:SetEyeTarget(self:GetEnemy():EyePos())
		end
		if ( self:HaveEnemy() and self:GetPos():Distance(self:GetEnemy():GetPos()) > 100) then
			-- Now that we have an enemy, the code in this block will run
			self.loco:FaceTowards(self:GetEnemy():GetPos())	-- Face our enemy
			self:StartActivity( ACT_RUN )			-- Set the animation
			self.loco:SetDesiredSpeed( 230 )		-- Set the speed that we will be moving at. Don't worry, the animation will speed up/slow down to match
			self.loco:SetAcceleration(400)			-- We are going to run at the enemy quickly, so we want to accelerate really fast
			self:ChaseEnemy( ) 						-- The new function like MoveToPos.
			self.loco:SetAcceleration(400)			-- Set this back to its default since we are done chasing the enemy
			self:StartActivity( ACT_IDLE )			--We are done so go back to idle
			-- Now once the above function is finished doing what it needs to do, the code will loop back to the start
			-- unless you put stuff after the if statement. Then that will be run before it loops
        end
		-- At this point in the code the bot has stopped chasing the player or finished walking to a random spot
		-- Using this next function we are going to wait 2 seconds until we go ahead and repeat it 
		coroutine.wait(0.1)
		
	end

end	
function ENT:OnInjured(dmginfo)
    self:EmitSound("Hostage.Pain")
    if (dmginfo:GetAttacker() ~= nil) then
        if (dmginfo:GetAttacker():IsPlayer()) then
			dmginfo:GetAttacker():PrintMessage(HUD_PRINTCENTER,[[Be careful around hostages.
You will lose money if you kill a hostage.]])
			dmginfo:GetAttacker():SendLua([[surface.PlaySound("Hud.Hint")]])
        end
    end
    for k,v in ipairs(ents.FindInSphere(self:GetPos(),300)) do
        if (math.random(1,8) == 1 and v:GetClass() == "hostage_entity" and v:EntIndex() ~= self:EntIndex()) then
            v:EmitSound("Hostage.DamageReaction"..math.random(1,10))
        end
    end
end

function ENT:OnKilled( dmginfo )
	
	hook.Call( "OnNPCKilled", GAMEMODE, self, dmginfo:GetAttacker(), dmginfo:GetInflictor() )

    self:EmitSound("hostage/hdie/hdeath"..math.random(1,3)..".wav",75,100,1,CHAN_VOICE)
	self:BecomeRagdoll(dmginfo)
    if (dmginfo:GetAttacker() ~= nil) then
        if (dmginfo:GetAttacker():IsPlayer()) then
			dmginfo:GetAttacker():SetNWInt("Money",dmginfo:GetAttacker():GetNWInt("Money",0) - 1600)
        end
    end
    for k,v in ipairs(player.GetAll()) do
        v:SendLua([[surface.PlaySound("Event.HostageKilled")]])
    end

end
function ENT:Use( activator )

	if ( activator:IsPlayer() ) then 
        if (!self.UseCooldown) then
            if (math.random(1,16) == 1) then
				if (activator:Team() == 3) then
					for k,v in ipairs(player.GetAll()) do
						if (v:Team() == 2) then
							v:SendLua([[surface.PlaySound("Event.HostageTouched")]])
						end
					end
				end

            end
            if (!self.FollowingPlayer) then
                if (activator:Team() == 3) then
                    self:EmitSound("Hostage.StartFollowCT")
                    self:SetEnemy(activator)
                --[[else
                    self:EmitSound("Hostage.StartFollowT"..math.random(1,7))
                    self:SetEnemy(activator)]]
				else
					
						activator:PrintMessage(HUD_PRINTCENTER,[[Only Counter-Terrorists can move the hostages.]])
						activator:SendLua([[surface.PlaySound("Hud.Hint")]])
                end
                self.FollowingPlayer = true
            else
                if (activator:Team() == 3) then
                    self:EmitSound(table.Random({
                        "hostage/hunuse/comeback.wav",
                        "hostage/hunuse/dontleaveme.wav",
                        "hostage/hunuse/illstayhere.wav",
                        "hostage/hunuse/notleaveme.wav",
                        "hostage/hunuse/yeahillstay.wav",
                    }),75,100,1,CHAN_VOICE)
                end
                self:SetEnemy(nil)
                self.FollowingPlayer = false
            end
            self.UseCooldown = true
            timer.Simple(1.5, function()
                self.UseCooldown = false
            end)
        end
	end

end

----------------------------------------------------
-- ENT:ChaseEnemy()
-- Works similarly to Garry's MoveToPos function
--  except it will constantly follow the
--  position of the enemy until there no longer
--  is one.
----------------------------------------------------
function ENT:ChaseEnemy( options )

	local options = options or {}
	local path = Path( "Follow" )
	path:SetMinLookAheadDistance( options.lookahead or 300 )
	path:SetGoalTolerance( options.tolerance or 20 )
	path:Compute( self, self:GetEnemy():GetPos() )		-- Compute the path towards the enemies position

	if ( !path:IsValid() ) then return "failed" end

	while ( path:IsValid() and self:HaveEnemy() and self:GetPos():Distance(self:GetEnemy():GetPos()) > 100 ) do
	
		if ( path:GetAge() > 0.1 ) then					-- Since we are following the player we have to constantly remake the path
			path:Compute(self, self:GetEnemy():GetPos())-- Compute the path towards the enemy's position again
		end
		path:Update( self )								-- This function moves the bot along the path
		
		if ( options.draw ) then path:Draw() end
		-- If we're stuck, then call the HandleStuck function and abandon
		if ( self.loco:IsStuck() ) then
			self:HandleStuck()
			return "stuck"
		end

		coroutine.yield()

	end

	return "ok"

end

list.Set( "NPC", "hostage_entity", {
	Name = "Hostage",
	Class = "hostage_entity",
	Category = "Counter-Strike: Source"
})