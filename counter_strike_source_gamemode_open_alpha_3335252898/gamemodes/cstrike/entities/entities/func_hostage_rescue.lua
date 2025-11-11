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
    if (ent:GetClass() == "hostage_entity") then 
        ent:EmitSound("Hostage.Rescued")
        ent:SetEnemy(nil)
        ent:Remove()
        
        timer.Simple(0.05, function()
        
            if (self:GetHostagesCount() == 0) then
                    local c4 = ents.FindByName("planted_c4")[1]
                    if (!IsValid(c4)) then
                        GAMEMODE:RoundWin(3)
                    end
            else

                for k,v in ipairs(player.GetAll()) do
                    v:SendLua([[LocalPlayer():EmitSound("Event.HostageRescued")]])
                end

            end

        end)
    end
end

function ENT:Touch(ent)
end

function ENT:EndTouch(ent)
end