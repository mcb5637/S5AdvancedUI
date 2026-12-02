---@diagnostic disable: inject-field
---@type ModPack
ModLoader.AdvancedUI = {
	Manifest = {
		StringTableTexts = {
			AdvancedUI = true,
			ExtraUINames = "Names",
		},
		GUITextures = {
			"data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_hi.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_sel.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_in.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_akt.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_hi.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_sel.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_in.png",
			"data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_akt.png",
			"data\\graphics\\textures\\gui\\i_details.png",
			"data\\graphics\\textures\\gui\\bg_bottom.dds",
			"data\\graphics\\textures\\gui\\build_headquarters.png",
			"data\\graphics\\textures\\gui\\upgrade.png",
		},
		EntityTypeMerges = {
			{
				AppliesTo = {
					Entities.PB_ClayMine1,
					Entities.PB_ClayMine2,
					Entities.PB_ClayMine3,
					Entities.PB_Brickworks1,
					Entities.PB_Brickworks2,
					Entities.PB_Sawmill1,
					Entities.PB_Sawmill2,
					Entities.PB_StoneMine1,
					Entities.PB_StoneMine2,
					Entities.PB_StoneMine3,
					Entities.PB_StoneMason1,
					Entities.PB_StoneMason2,
					Entities.PB_IronMine1,
					Entities.PB_IronMine2,
					Entities.PB_IronMine3,
					Entities.PB_Blacksmith1,
					Entities.PB_Blacksmith2,
					Entities.PB_Blacksmith3,
					Entities.PB_SulfurMine1,
					Entities.PB_SulfurMine2,
					Entities.PB_SulfurMine3,
					Entities.PB_Alchemist1,
					Entities.PB_Alchemist2,
					Entities.PB_Bank1,
					Entities.PB_Bank2,

					Entities.PU_Miner,
					Entities.PU_BrickMaker,
					Entities.PU_Sawmillworker,
					Entities.PU_Stonecutter,
					Entities.PU_Smith,
					Entities.PU_Alchemist,
					Entities.PU_Treasurer,

					-- these are nil in base => need to be at the end
					Entities.PB_GunsmithWorkshop1,
					Entities.PB_GunsmithWorkshop2,

					Entities.PU_Gunsmith,
				},
				MergeFunc = function(obj, type)
					local beh = obj.Behavior:AsListAccess()
					for b in beh:Elements() do
						local logic = b:AsStructAccess().Logic:AsObjectAccess()
						if logic:ObjectType() and logic.Class:AsFieldAccess():Get() == "CppLogic::Mod::ResourceTrackerBehavior" then
							return
						end
					end
					beh:Insert(function(toinsert)
						local logic = toinsert:AsStructAccess().Logic:AsObjectAccess()
						logic:New("EGL::CGLEBehaviorProps")
						logic.Class:AsFieldAccess():Set("CppLogic::Mod::ResourceTrackerBehavior")
						toinsert:AsStructAccess().Display:AsObjectAccess():New()
					end)
				end,
				DoNotRemoveOnOverride = true,
			},
		},
	},
	Settings = {
		EntityStats = false,
		RangeMarker = false,
		ProductionQueue = false,
	},
}

---gets called on loading your ModPack.
---@param mp ModpackDesc
function ModLoader.AdvancedUI.Init(mp)
	--- merge own manifest into the main mods one
	ModLoader.MergeManifest(ModLoader.Manifest, ModLoader.AdvancedUI.Manifest)
end

for _,e in ipairs{"SetPlayerName", "SetPlayerRawName"} do
	local orig = Logic[e]
	Logic[e] = function(p, n)
		orig(p, n)
		AdvancedUI.InitDiplomacyWindow()
	end
end
