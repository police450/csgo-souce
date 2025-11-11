AddCSLuaFile()
 
ENT.Base = "base_brush"
ENT.Type = "brush"

function ENT:GetHostagesCount()
    local tbl = {}
    for k,v in ipairs(ents.FindByClass("hostage_entity")) do
        table.insert(tbl,v)
    end
    return table.Count(tbl)
end

function ENT:Initialize()
	local pos = self:GetPos()
	local mins, maxs = self:WorldSpaceAABB() -- https://forum.facepunch.com/gmoddev/lmcw/Brush-entitys-ent-GetPos/1/#postdwfmq
	pos = (mins + maxs) * 0.5

	self.Pos = pos
end 

function ENT:StartTouch(ent) 
    if (ent:IsPlayer() && ent:Team() == 2) then
        ent:SetNWBool("InBombTarget",true)
    end
end

function ENT:Touch(ent)
    if (ent:IsPlayer() && ent:Team() == 2) then
        if SERVER then
            for k,v in ipairs(ent:GetWeapons()) do
                if (v:GetClass() == "weapon_c4_cstrike") then
                    ent:PrintMessage(HUD_PRINTCENTER,[[You are in the target zone.
Select the bomb in your inventory
and plant it by holding FIRE.]])
                end
            end
        end
        ent:SetNWBool("InBombTarget",true)
    end
end

function ENT:EndTouch(ent)
    if (ent:IsPlayer() && ent:Team() == 2) then
        ent:SetNWBool("InBombTarget",false)
    end
end

function ENT:KeyValue( k, v )
	-- Store 'OnEndTouch' outputs for map created entities
	if ( k == "BombExplode" ) then
		self:StoreOutput( k, v )
	end
end

function ENT:AcceptInput(inputName, activator, caller)
    if inputName == "BombExplode" then
        self:TriggerOutput("BombExplode", self)
    end
end