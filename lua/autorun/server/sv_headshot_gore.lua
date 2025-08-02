-- i don't know any other way to precache the gibs …
-- otherwise, clientside prop won't gib
local model = ents.Create("prop_physics")
model:SetModel("models/props_junk/watermelon01.mdl")
model:PrecacheGibs()
model:Remove()

util.AddNetworkString('headhit')

local headhit

hook.Add("DoPlayerDeath","HeadshotDetection",function(ply,infl,dinfo)
	if ply:LastHitGroup() == 1 and dinfo:GetWeapon():IsValid() then
		net.Start('headhit')
			net.WriteVector(ply:EyePos()) -- where's the head?
			net.WriteVector((dinfo:GetDamageForce() + dinfo:GetDamagePosition()) * 0.03)
		net.Broadcast()
		headhit = true
	end
end)

hook.Add("TTTOnCorpseCreated", "CorpseModify", function(corpse)
	if headhit then -- did we hit the head?
		corpse:ManipulateBoneScale(corpse:LookupBone("ValveBiped.Bip01_Head1"),Vector(0,0,0)) -- remove the head on the model
		headhit = false -- now that we're done, we should return headhit back to false
						-- maybe if 2 people die at the same time, it would splat their heads,
						-- despite the hitgroup …
	end
end)
