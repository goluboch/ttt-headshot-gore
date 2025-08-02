local cvar_enabled = CreateConVar("ttt_bloody_headshots", "1", 128, 'Enable or disable gore on headshots.', 0, 1)
local color_red = COLOR_RED -- local vars are faster then getting global vars

net.Receive("headhit",function()
	if not cvar_enabled:GetBool() then return end -- if CVar is 0, don't do anything
	local headpos = net.ReadVector() -- EyePos() of the dead person
	local force = net.ReadVector() -- damage force and position
	local hgibs = ents.CreateClientProp() -- clientside prop
	hgibs:SetModel("models/props_junk/watermelon01.mdl")
	hgibs:SetPos(headpos)
	hgibs:Spawn()
	hgibs:GibBreakClient(force,color_red) -- color it red so if material fails it still somewhat looks bloody
	hgibs:EmitSound('player/headshot2.wav',75)
	-- effect of blood spraying
	local effectdata = EffectData()

	effectdata:SetOrigin(headpos)
	effectdata:SetColor(0) -- red
	effectdata:SetScale(6)
	effectdata:SetFlags(7) -- mist + spray
	effectdata:SetNormal(vector_up:GetNormalized()) -- effect direction

	util.Effect('bloodspray',effectdata) -- create the effect with data provided

	local spraycd = CurTime() + 0.7
	local bloodycd = CurTime() + 3
	local gibtab = {} -- table to contain all the entities

	for i,v in next,ents.FindInSphere(hgibs:GetPos(),10) do
		if string.find(v:GetClass(), "C_PhysPropClientside") then
			v:SetMaterial('models/flesh')
			if string.match(v:GetModel(),'01a') or string.match(v:GetModel(),'01c') then
				v:SetModelScale(0.6) -- those two pieces are too big
				v:Activate() -- update physics with the new scale
			end
			table.insert(gibtab,v) -- add entity to the table
		end
	end
	hook.Add("Think","BloodSpray",function()
		if CurTime() > spraycd then
			for i,v in pairs(gibtab) do
				if v:IsValid() then -- for each entity in the table, draw blood decal underneath …
					util.Decal('Blood',v:GetPos(),v:GetPos() - Vector(0+math.random(0,15),0+math.random(0,15),5),v)
				end -- if two people get their head splat, only one would spray decals down. maybe this is a problem
			end
			spraycd = CurTime() + 0.7
		end
		if CurTime() > bloodycd then
			hook.Remove("Think","BloodSpray") -- after we're done bleeding everywhere, remove the hook
			gibtab = {} -- empty the table too so the old (probably invalid) gibs don't bleed
		end
	end)
	hgibs:Remove()
end)
