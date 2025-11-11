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
    if (ent:IsPlayer()) then
        ent:SetNWBool("InBuyZone",true)
    end
end

function ENT:Touch(ent)
    if (ent:IsPlayer()) then
        ent:SetNWBool("InBuyZone",true)
    end
end

function ENT:EndTouch(ent)
    if (ent:IsPlayer()) then
        ent:SetNWBool("InBuyZone",false)
    end
end