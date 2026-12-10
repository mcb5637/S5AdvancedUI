Script.Load("Data\\Script\\Common\\MapList.lua")
Script.Load("Data\\Script\\Common\\SaveList.lua")
if not AutoScroll then
	Script.Load("Data\\Script\\InterfaceTools\\AutoScroll.lua")
end

AdvancedUI = {}

---@type CPPLAutoScroll<MapListSave>
AdvancedUI.DoSaveScroll = AutoScroll.Init("MainMenuSave_Scoll", "MainMenuSave_MapNameUp", "MainMenuSave_MapNameDown", "MainMenuSave_ScrollBar", true)
---@type CPPLAutoScroll<MapListSave>
AdvancedUI.LoadSaveScroll = AutoScroll.Init("MainMenuLoad_Scoll", "MainMenuLoad_MapNameUp", "MainMenuLoad_MapNameDown", "MainMenuLoad_ScrollBar", true)
---@type CPPLAutoScroll<number>
AdvancedUI.MultiselectionScroll = AutoScroll.Init("MultiSelectionScroll", nil, nil, nil, true)

---@param m MapListSave
---@return string
function AdvancedUI.DoSaveScroll.StringExtract(m)
	local r = m.Desc ~= "" and m.Desc or m.Save
	if m.SlotNumber then
		r = m.SlotNumber.." - "..r
	end
	return r
end

---@param m MapListSave
---@return string
function AdvancedUI.LoadSaveScroll.StringExtract(m)
	return m.Desc ~= "" and m.Desc or m.Save
end

---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.CanNotSave()
	return XNetwork ~= nil and XNetwork.Manager_DoesExist() == 1
end

function AdvancedUI.InitSave()
	SaveList.InitCreate(5)
	AdvancedUI.DoSaveScroll:SetDataToScrollOver(SaveList.SaveGameCreateTable)
	CppLogic.UI.TextInputCustomWidgetSetText("MainMenuSave_NameInput", "")
	CppLogic.UI.InputCustomWidgetSetFocus("MainMenuSave_NameInput", true)
end

function AdvancedUI.InitLoad()
	SaveList.Init()
	AdvancedUI.LoadSaveScroll:SetDataToScrollOver(SaveList.SaveGameTable)
end

function AdvancedUI.OnNameInputChanged()

end

---@return string
function AdvancedUI.CreateSaveName()
	local name = Framework.GetCurrentMapName()
	local t, cn = Framework.GetCurrentMapTypeAndCampaignName()
	local title = Framework.GetMapNameAndDescription(name, t, cn)
	local d = title
	if d == nil or d == "" then
		d = name
	end
	local extra = CppLogic.UI.TextInputCustomWidgetGetText("MainMenuSave_NameInput")
	if extra == "" then
		d = d.." - "..Framework.GetSystemTimeDateString()
	else
		d = extra.." - "..d.." - "..Framework.GetSystemTimeDateString()
	end
	return d
end

function AdvancedUI.DoSaveGame()
	if AdvancedUI.CanNotSave() then
		return
	end
	---@type MapListSave?
	local s = AdvancedUI.DoSaveScroll:GetElementOf(XGUIEng.GetCurrentWidgetID())
	if not s then
		return
	end
	local saveName = AdvancedUI.CreateSaveName()

	local isEMS = CppLogic.UI.GetWidgetName(XGUIEng.GetWidgetsMotherID("MainMenuSaveWindow")) == "EMSPages"

	if s.Name == "" then
		---@diagnostic disable-next-line: undefined-global
		if FrameworkWrapper then
			---@diagnostic disable-next-line: undefined-global
			FrameworkWrapper.Savegame.DoSave(s.Save, saveName)
		else
			Framework.SaveGame(s.Save, saveName)
		end
		GUI.AddNote(XGUIEng.GetStringTableText("InGameMessages/GUI_GameSaved"))
		if isEMS then
			EMS.GL.ShowPage("", 0)
			EMS.GL.ToggleMainMenu()
		else
			GUIAction_ToggleMenu(XGUIEng.GetWidgetID("MainMenuWindow"), 0)
		end
	else
		MainWindow_SaveGame_SaveGameName = s.Save
		MainWindow_SaveGame_SaveGameDescOld = s.Desc
		MainWindow_SaveGame_SaveGameDescNew = saveName
		if isEMS then
			EMS.GL.OpenYesNoDialog(EMS.L.DoYouReallyWantToOverwriteThisSaveGame,
								   function()
									   EMS.GL.ShowPage("", 0)
									   EMS.GL.ToggleMainMenu()
									   if FrameworkWrapper then
										   ---@diagnostic disable-next-line: undefined-global
										   FrameworkWrapper.Savegame.DoSave(MainWindow_SaveGame_SaveGameName, MainWindow_SaveGame_SaveGameDescNew)
									   else
										   Framework.SaveGame(MainWindow_SaveGame_SaveGameName, MainWindow_SaveGame_SaveGameDescNew)
									   end
									   GUI.AddNote(XGUIEng.GetStringTableText("InGameMessages/GUI_GameSaved"))
								   end,
								   function()
									   EMS.GL.ShowPage("MainMenuSaveWindow")
								   end)
		else
			GUIAction_ToggleMenu("MainMenuBoxOverwriteWindow", 1)
		end
	end
end

function AdvancedUI.LoadSave()
	---@type MapListSave?
	local s = AdvancedUI.LoadSaveScroll:GetElementOf(XGUIEng.GetCurrentWidgetID())
	if not s or not Framework.IsSaveGameValid(s.Save) then
		return
	end
	---@diagnostic disable-next-line: undefined-global
	if FrameworkWrapper then
		---@diagnostic disable-next-line: undefined-global
		FrameworkWrapper.Savegame.LoadSave(s.Save)
	else
		Framework.LoadGame(s.Save)
	end
	GUIAction_ToggleMenu(XGUIEng.GetWidgetID("MainMenuWindow"), 0)
end

---@param filter string?
function AdvancedUI.FilterLoad(filter)
	local l = SaveList.ApplyFilter(filter)
	AdvancedUI.LoadSaveScroll:SetDataToScrollOver(l)
	XGUIEng.ShowWidget("MainMenuLoad_FilterClear", filter == "" and 0 or 1)
end

---@param txt string
---@param widget number
function AdvancedUI.OnMarketInputChanged(txt, widget)
	local rt = XGUIEng.GetBaseWidgetUserVariable(widget, 0)
	local num = tonumber(txt)
	if not num then
		return
	end
	if rt == ResourceType.Gold then
		gvGUI.MarketMoneyToBuy = num
	elseif rt == ResourceType.Wood then
		gvGUI.MarketWoodToBuy = num
	elseif rt == ResourceType.Clay then
		gvGUI.MarketClayToBuy = num
	elseif rt == ResourceType.Stone then
		gvGUI.MarketStoneToBuy = num
	elseif rt == ResourceType.Iron then
		gvGUI.MarketIronToBuy = num
	elseif rt == ResourceType.Sulfur then
		gvGUI.MarketSulfurToBuy = num
	end
end

function AdvancedUI.RewriteInputs()
	CppLogic.UI.TextInputCustomWidgetSetText("Trade_Market_MoneyAmount", tostring(gvGUI.MarketMoneyToBuy))
	CppLogic.UI.TextInputCustomWidgetSetText("Trade_Market_WoodAmount", tostring(gvGUI.MarketWoodToBuy))
	CppLogic.UI.TextInputCustomWidgetSetText("Trade_Market_ClayAmount", tostring(gvGUI.MarketClayToBuy))
	CppLogic.UI.TextInputCustomWidgetSetText("Trade_Market_StoneAmount", tostring(gvGUI.MarketStoneToBuy))
	CppLogic.UI.TextInputCustomWidgetSetText("Trade_Market_IronAmount", tostring(gvGUI.MarketIronToBuy))
	CppLogic.UI.TextInputCustomWidgetSetText("Trade_Market_SulfurAmount", tostring(gvGUI.MarketSulfurToBuy))
end

function AdvancedUI.InitMarketUI()
	for _, d in ipairs{
		{
			Name = "Trade_Market_MoneyAmount",
			ResourceType = ResourceType.Gold,
			Parent = "Trade_Market_BuyMoney",
			Before = "Trade_BG_Money",
			Add = "Trade_Market_IncreaseMoney",
			Sub = "Trade_Market_DecreaseMoney",
		},
		{
			Name = "Trade_Market_ClayAmount",
			ResourceType = ResourceType.Clay,
			Parent = "Trade_Market_BuyClay",
			Before = "Trade_BG_Clay",
			Add = "Trade_Market_IncreaseClay",
			Sub = "Trade_Market_DecreaseClay",
		},
		{
			Name = "Trade_Market_WoodAmount",
			ResourceType = ResourceType.Wood,
			Parent = "Trade_Market_BuyWood",
			Before = "Trade_BG_Wood",
			Add = "Trade_Market_IncreaseWood",
			Sub = "Trade_Market_DecreaseWood",
		},
		{
			Name = "Trade_Market_StoneAmount",
			ResourceType = ResourceType.Stone,
			Parent = "Trade_Market_BuyStone",
			Before = "Trade_BG_Stone",
			Add = "Trade_Market_IncreaseStone",
			Sub = "Trade_Market_DecreaseStone",
		},
		{
			Name = "Trade_Market_IronAmount",
			ResourceType = ResourceType.Iron,
			Parent = "Trade_Market_BuyIron",
			Before = "Trade_BG_Iron",
			Add = "Trade_Market_IncreaseIron",
			Sub = "Trade_Market_DecreaseIron",
		},
		{
			Name = "Trade_Market_SulfurAmount",
			ResourceType = ResourceType.Sulfur,
			Parent = "Trade_Market_BuySulfur",
			Before = "Trade_BG_Sulfur",
			Add = "Trade_Market_IncreaseSulfur",
			Sub = "Trade_Market_DecreaseSulfur",
		},
	} do
		local x, y, w, h = CppLogic.UI.WidgetGetPositionAndSize(d.Name)
		CppLogic.UI.RemoveWidget(d.Name)

		assert(XGUIEng.GetWidgetID(d.Name) == 0, "Trade_Market_MoneyAmount already exists")
		CppLogic.UI.ContainerWidgetCreateCustomWidgetChild(d.Parent, d.Name, "CppLogic::Mod::UI::TextInputCustomWidget", d.Before, 4, 0, -1, 0, 0, 100,
														   "AdvancedUI.OnMarketInputChanged", "data\\menu\\fonts\\standard10.met")
		CppLogic.UI.WidgetSetPositionAndSize(d.Name, x, y, w, h)
		XGUIEng.ShowWidget(d.Name, 1)
		CppLogic.UI.WidgetSetBaseData(d.Name, 0, false, false)

		XGUIEng.SetBaseWidgetUserVariable(d.Name, 0, d.ResourceType)

		local stra = CppLogic.UI.ButtonGetActionFunc(d.Add)
		local fadd = CppLogic.API.Eval(stra)
		CppLogic.UI.ButtonOverrideActionFunc(d.Add, function()
			fadd()
			AdvancedUI.RewriteInputs()
		end)
		local strs = CppLogic.UI.ButtonGetActionFunc(d.Sub)
		local fsub = CppLogic.API.Eval(strs)
		CppLogic.UI.ButtonOverrideActionFunc(d.Sub, function()
			fsub()
			AdvancedUI.RewriteInputs()
		end)
	end
end

function AdvancedUI.InitMarketOverrides()
	AdvancedUI.GUIAction_MarketClearDeals = GUIAction_MarketClearDeals
	function GUIAction_MarketClearDeals()
		AdvancedUI.GUIAction_MarketClearDeals()
		AdvancedUI.RewriteInputs()
		CppLogic.UI.InputCustomWidgetSetFocus("Trade_Market_MoneyAmount", false)
		CppLogic.UI.InputCustomWidgetSetFocus("Trade_Market_WoodAmount", false)
		CppLogic.UI.InputCustomWidgetSetFocus("Trade_Market_ClayAmount", false)
		CppLogic.UI.InputCustomWidgetSetFocus("Trade_Market_StoneAmount", false)
		CppLogic.UI.InputCustomWidgetSetFocus("Trade_Market_IronAmount", false)
		CppLogic.UI.InputCustomWidgetSetFocus("Trade_Market_SulfurAmount", false)
	end

	AdvancedUI.GUAction_MarketAcceptDeal = GUAction_MarketAcceptDeal
	---@param selltype number
	function GUAction_MarketAcceptDeal(selltype)
		if XGUIEng.IsModifierPressed(Keys.ModifierControl) == 1 then
			local markets = {}
			for id in CppLogic.Entity.PlayerEntityIterator(CppLogic.Entity.Predicates.OfType(Entities.PB_Market2), GUI.GetPlayerID()) do
				if Logic.GetTransactionProgress(id) == 100 then
					table.insert(markets, id)
				end
			end
			local sellam = InterfaceTool_MarketGetSellAmount(selltype)
			local c = {}

			c[selltype] = sellam * table.getn(markets)

			if InterfaceTool_HasPlayerEnoughResources_Feedback(c) == 1 then
				local buyty, buyam = InterfaceTool_MarketGetBuyResourceTypeAndAmount()
				for _, id in ipairs(markets) do
					---@diagnostic disable-next-line: param-type-mismatch
					GUI.StartTransaction(id, selltype, buyty, buyam)
				end
				XGUIEng.ShowWidget(gvGUI_WidgetID.TradeInProgress, 1)
			end
		else
			AdvancedUI.GUAction_MarketAcceptDeal(selltype)
		end
	end

	AdvancedUI.GUIUpdate_CannonProgress = GUIUpdate_CannonProgress
	function GUIUpdate_CannonProgress()
		AdvancedUI.GUIUpdate_CannonProgress()
		local id = GUI.GetSelectedEntity()
		if IsValid(id) then
			local ty = CppLogic.Entity.Building.FoundryGetCannonTypeInConstruction(id)
			if ty == Entities.PV_Cannon1 then
				CppLogic.UI.WidgetMaterialSetTextureCoordinates("CannonProgressType", 0, 0, 0, 0.25, 0.125)
			elseif ty == Entities.PV_Cannon2 then
				CppLogic.UI.WidgetMaterialSetTextureCoordinates("CannonProgressType", 0, 0, 0.125, 0.25, 0.125)
			elseif ty == Entities.PV_Cannon3 then
				CppLogic.UI.WidgetMaterialSetTextureCoordinates("CannonProgressType", 0, 0, 0.25, 0.25, 0.125)
			elseif ty == Entities.PV_Cannon4 then
				CppLogic.UI.WidgetMaterialSetTextureCoordinates("CannonProgressType", 0, 0, 0.375, 0.25, 0.125)
			end
		end
	end
end

function AdvancedUI.GUIAction_UpdateMultiSelectionContainer()
	local s = {GUI.GetSelectedEntities()}
	AdvancedUI.MultiselectionScroll:SetDataToScrollOver(s)
end

---@param rt number
---@return string textureName
---@return number x
---@return number y
---@return number w
---@return number h
function AdvancedUI.GetResIcon(rt)
	if rt == ResourceType.Gold or rt == ResourceType.GoldRaw then
		return "graphics\\textures\\gui\\i_res_gold_large", 0.0625, 0, 0.875, 0.71875
	elseif rt == ResourceType.Wood or rt == ResourceType.WoodRaw then
		return "graphics\\textures\\gui\\i_res_wood_large", 0.0625, 0, 0.875, 0.875
	elseif rt == ResourceType.Clay or rt == ResourceType.ClayRaw then
		return "graphics\\textures\\gui\\i_res_mud_large", 0.0625, 0, 0.875, 0.71875
	elseif rt == ResourceType.Stone or rt == ResourceType.StoneRaw then
		return "graphics\\textures\\gui\\i_res_stone_large", 0.0625, 0, 0.875, 0.8125
	elseif rt == ResourceType.Iron or rt == ResourceType.IronRaw then
		return "graphics\\textures\\gui\\i_res_iron_large", 0.0625, 0, 0.875, 0.71875
	elseif rt == ResourceType.Sulfur or rt == ResourceType.SulfurRaw then
		return "graphics\\textures\\gui\\i_res_sulfur_large", 0.0625, 0, 0.875, 0.71875
	else
		return "", 0, 0, 1, 1
	end
end

---@param rt number
---@return string
function AdvancedUI.GetResIconString(rt)
	local iconid, texX, texY, texW, texH = AdvancedUI.GetResIcon(rt)
	if iconid == "" then
		return ""
	end
	return "@icon:"..iconid..","..texX..","..texY..","..texW..","..texH..",2,2,255,255,255,a|"
end

function AdvancedUI.GUIUpdate_MarketTradeStatus()
	local id = GUI.GetSelectedEntity()
	local txt = ""
	if IsValid(id) and Logic.GetEntityType(id) == Entities.PB_Market2 then
		local bt, st, ba, sa = CppLogic.Entity.Building.MarketGetCurrentTradeData(id)
		txt = AdvancedUI.GetResIconString(st).." "..sa.." -> "..AdvancedUI.GetResIconString(bt).." "..ba
	end
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), txt)
end

---@param button number
---@param entity number
function AdvancedUI.UpdateMultiselectionButton(button, entity)
	local hero = HeroSelection_GetCurrentSelectedHeroID()

	local src

	if Logic.IsEntityInCategory(entity, EntityCategories.Hero1) == 1 then
		src = "MultiSelectionSource_Hero1"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Hero2) == 1 then
		src = "MultiSelectionSource_Hero2"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Hero3) == 1 then
		src = "MultiSelectionSource_Hero3"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Hero4) == 1 then
		src = "MultiSelectionSource_Hero4"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Hero5) == 1 then
		src = "MultiSelectionSource_Hero5"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Hero6) == 1 then
		src = "MultiSelectionSource_Hero6"
	elseif Logic.GetEntityType(entity) == Entities.CU_BlackKnight then
		src = "MultiSelectionSource_Hero7"
	elseif Logic.GetEntityType(entity) == Entities.CU_Mary_de_Mortfichet then
		src = "MultiSelectionSource_Hero8"
	elseif Logic.GetEntityType(entity) == Entities.CU_Barbarian_Hero then
		src = "MultiSelectionSource_Hero9"
	elseif Logic.GetEntityType(entity) == Entities.PU_Serf then
		src = "MultiSelectionSource_Serf"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Sword) == 1 then
		src = "MultiSelectionSource_Sword"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Bow) == 1 then
		src = "MultiSelectionSource_Bow"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Spear) == 1 then
		src = "MultiSelectionSource_Spear"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.Cannon) == 1 then
		src = "MultiSelectionSource_Cannon"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.CavalryHeavy) == 1 then
		src = "MultiSelectionSource_HeavyCav"
	elseif Logic.IsEntityInCategory(entity, EntityCategories.CavalryLight) == 1 then
		src = "MultiSelectionSource_LightCav"
	elseif EntityCategories.Rifle and Logic.IsEntityInCategory(entity, EntityCategories.Rifle) == 1
		and Logic.IsEntityInCategory(entity, EntityCategories.Hero10) == 0 then
		src = "MultiSelectionSource_Rifle"
	elseif Logic.GetEntityType(entity) == Entities.PU_Scout then
		src = "MultiSelectionSource_Scout"
	elseif Logic.GetEntityType(entity) == Entities.PU_Thief then
		src = "MultiSelectionSource_Thief"
	elseif EntityCategories.Hero10 and Logic.IsEntityInCategory(entity, EntityCategories.Hero10) == 1 then
		src = "MultiSelectionSource_Hero10"
	elseif EntityCategories.Hero11 and Logic.IsEntityInCategory(entity, EntityCategories.Hero11) == 1 then
		src = "MultiSelectionSource_Hero11"
	elseif Logic.GetEntityType(entity) == Entities.CU_Evil_Queen then
		src = "MultiSelectionSource_Hero12"
	else
		src = "MultiSelectionSource_Sword"
	end

	XGUIEng.TransferMaterials(src, button)

	if hero == entity then
		for i = 0, 4 do
			XGUIEng.SetMaterialColor(button, i, 255, 177, 0, 255)
		end
	else
		for i = 0, 4 do
			XGUIEng.SetMaterialColor(button, i, 255, 255, 255, 255)
		end
	end
end

function AdvancedUI.GUIUpdate_MultiSelectionButton()
	local w = XGUIEng.GetCurrentWidgetID()
	local id = AdvancedUI.MultiselectionScroll:GetElementOf(w, 1)
	if not id then
		return
	end
	AdvancedUI.UpdateMultiselectionButton(w, id)
end

function AdvancedUI.GUIAction_MultiSelectionSelectUnit()
	local w = XGUIEng.GetCurrentWidgetID()
	local id = AdvancedUI.MultiselectionScroll:GetElementOf(w, 1)
	if not id then
		return
	end
	if XGUIEng.IsModifierPressed(Keys.ModifierControl) == 1 then
		Camera.ScrollSetLookAt(Logic.EntityGetPos(id))
	elseif XGUIEng.IsModifierPressed(Keys.ModifierShift) == 1 then
		GUI.DeselectEntity(id)
	else
		Camera.ScrollSetLookAt(Logic.EntityGetPos(id))
		GUI.SetSelectedEntity(id)
	end
end

---@param id number
---@return number thp
---@return number tmax
---@return number hp
---@return number max
---@return boolean leader
function AdvancedUI.GetHealthBar(id)
	local hp = Logic.GetEntityHealth(id)
	local max = Logic.GetEntityMaxHealth(id)

	local thp = hp
	local tmax = max
	local l = false

	if Logic.IsEntityInCategory(id, EntityCategories.Leader) == 1 then
		local maxSol = Logic.LeaderGetMaxNumberOfSoldiers(id)
		if maxSol > 0 then
			local shp = CppLogic.Entity.Leader.GetTroopHealth(id)
			local perSol = CppLogic.EntityType.GetMaxHealth(Logic.LeaderGetSoldiersType(id))
			if shp < 0 then
				shp = Logic.LeaderGetNumberOfSoldiers(id) * perSol
			end

			thp = thp + shp
			tmax = tmax + (maxSol * perSol)
			l = true
		end
	end

	return thp, tmax, hp, max, l
end

function AdvancedUI.GUIUpate_MultiSelectionHealthBar()
	local w = XGUIEng.GetCurrentWidgetID()
	local id = AdvancedUI.MultiselectionScroll:GetElementOf(w, 1)
	if not id then
		return
	end

	local hp, max = AdvancedUI.GetHealthBar(id)

	local r, g, b = GUI.GetPlayerColor(Logic.EntityGetPlayer(id))
	XGUIEng.SetMaterialColor(w, 0, r, g, b, 255)

	XGUIEng.SetProgressBarValues(w, hp, max)
end

---@type CPPLAutoScroll<number>
AdvancedUI.DiplomacyPlayerScroll = AutoScroll.Init("DiplomacyWindowScroll", nil, nil, nil, true)
---@type CPPLAutoScroll<number>
AdvancedUI.DiplomacyResDropdown = AutoScroll.Init("DiplomacyWindowResDropdown_Scroll", nil, nil, nil, true)

function AdvancedUI.GUIUpdate_MinimapInDiplomacyMenu()
	AdvancedUI.GUIUpdate_MinimapInDiplomacyMenuOrig()
	AdvancedUI.InitDiplomacyWindow()
end

function AdvancedUI.InitDiplomacyWindow()
	if XGUIEng.IsWidgetExisting("DiplomacyWindowScroll") == 0 then
		return
	end
	local pids = {}
	for i = 1, Logic.GetMaximumNumberOfPlayer() do
		if CppLogic.Logic.GetPlayerName(i) ~= "" or i == GUI.GetPlayerID() then
			table.insert(pids, i)
		end
	end
	AdvancedUI.DiplomacyPlayerScroll:SetDataToScrollOver(pids, true, true)
end

---@type table<number, table<string, number>>
AdvancedUI.WidgetIdCache = {}
---@param containerwid number
---@param name string
function AdvancedUI.GetWidgetId(containerwid, name)
	local c = AdvancedUI.WidgetIdCache[containerwid]
	if not c then
		c = {}
		AdvancedUI.WidgetIdCache[containerwid] = c
	end
	if c[name] then
		return c[name]
	end
	for _, id in CppLogic.UI.ContainerWidgetGetAllChildren(containerwid) do
		local n = CppLogic.UI.GetWidgetName(id)
		if string.find(n, name, nil, true) then
			c[name] = id
			return id
		end
	end
end

---@type table<number, number>
AdvancedUI.PlayerToResDonationType = {}

function AdvancedUI.GUIUpdate_DiplomacyPlayerName()
	---@type number?
	local sel = AdvancedUI.DiplomacyPlayerScroll:GetElementOf(XGUIEng.GetCurrentWidgetID(), 1)
	if not sel then
		return
	end
	local name = CppLogic.Logic.GetPlayerName(sel)
	if name == "" and sel == GUI.GetPlayerID() then
		name = UserTool_GetPlayerName(sel)
	end
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), name)

	local container = XGUIEng.GetWidgetsMotherID(XGUIEng.GetCurrentWidgetID())

	local diplowid = AdvancedUI.GetWidgetId(container, "OpponentState")
	local colorwid = AdvancedUI.GetWidgetId(container, "ColorRender")
	local resconfwid = AdvancedUI.GetWidgetId(container, "ResourceSend")
	local resamountwid = AdvancedUI.GetWidgetId(container, "ResourceAmount")
	local restypewid = AdvancedUI.GetWidgetId(container, "ResourceName")
	local colorChangeWid = AdvancedUI.GetWidgetId(container, "ColorChange")

	local diplo = Logic.GetDiplomacyState(sel, GUI.GetPlayerID())
	if sel == GUI.GetPlayerID() then
		XGUIEng.ShowWidget(diplowid, 0)
	else
		XGUIEng.ShowWidget(diplowid, 1)
		local source = "data\\graphics\\textures\\gui\\window_status_neutral.png"
		if diplo == Diplomacy.Friendly then
			source = "data\\graphics\\textures\\gui\\window_status_friend.png"
		elseif diplo == Diplomacy.Hostile then
			source = "data\\graphics\\textures\\gui\\window_status_hostile.png"
		end
		XGUIEng.SetMaterialTexture(diplowid, 0, source)
	end

	local r, g, b = GUI.GetPlayerColor(sel)
	XGUIEng.SetMaterialColor(colorwid, 0, r, g, b, 255)

	if not AdvancedUI.ShowResDonation(sel) then
		XGUIEng.ShowWidget(restypewid, 0)
		XGUIEng.ShowWidget(resamountwid, 0)
		XGUIEng.ShowWidget(resconfwid, 0)
	else
		XGUIEng.ShowWidget(restypewid, 1)
		XGUIEng.ShowWidget(resamountwid, 1)
		XGUIEng.ShowWidget(resconfwid, 1)
	end

	XGUIEng.ShowWidget(colorChangeWid, AdvancedUI.ShowColorChange(sel) and 1 or 0)

	XGUIEng.ShowWidget(AdvancedUI.GetWidgetId(container, "PlayerSelect"), AdvancedUI.ShowPlayerSelect(sel) and 1 or 0)
	XGUIEng.ShowWidget("DiplomacyWindowFoW", AdvancedUI.ShowPlayerSelect(0) and 1 or 0)
end

---@diagnostic disable-next-line: duplicate-set-field
---@param p number
---@return boolean
function AdvancedUI.ShowResDonation(p)
	return XNetwork.Manager_DoesExist() == 1
end

AdvancedUI.ResDonationTypes = {
	ResourceType.Gold,
	ResourceType.Clay,
	ResourceType.Wood,
	ResourceType.Stone,
	ResourceType.Iron,
	ResourceType.Sulfur,
}

function AdvancedUI.GUIAction_DiplomacyResType()
	local w = XGUIEng.GetCurrentWidgetID()
	---@type number?
	local sel = AdvancedUI.DiplomacyPlayerScroll:GetElementOf(w, 1)
	if not sel then
		return
	end
	if AdvancedUI.DiplomacyResDropdown:IsDropdownAttachedTo(w) then
		AdvancedUI.DiplomacyResDropdown:HideDropdown()
	else
		AdvancedUI.DiplomacyResDropdown:ShowAsDropdown(AdvancedUI.ResDonationTypes, w)
	end
end

AdvancedUI.ResTypeNameSTT = {
	[ResourceType.Gold] = "InGameMessages/GUI_NameMoney",
	[ResourceType.Stone] = "InGameMessages/GUI_NameStone",
	[ResourceType.Iron] = "InGameMessages/GUI_NameIron",
	[ResourceType.Sulfur] = "InGameMessages/GUI_NameSulfur",
	[ResourceType.Clay] = "InGameMessages/GUI_NameClay",
	[ResourceType.Wood] = "InGameMessages/GUI_NameWood",
}

---@param rt number
---@return string
function AdvancedUI.GetTextByResType(rt)
	local r = AdvancedUI.ResTypeNameSTT[rt]
	if not r then
		local n = tostring(rt)
		for k, v in pairs(ResourceType) do
			if v == rt then
				n = k
				break
			end
		end
		r = "@center|"..n
	else
		r = "@center|"..XGUIEng.GetStringTableText(r)
	end
	return r
end

function AdvancedUI.GUIUpdate_DiplomacyResType()
	local w = XGUIEng.GetCurrentWidgetID()
	---@type number?
	local sel = AdvancedUI.DiplomacyPlayerScroll:GetElementOf(w, 1)
	if not sel then
		return
	end
	local rt = AdvancedUI.PlayerToResDonationType[sel] or ResourceType.Gold
	local name = AdvancedUI.GetTextByResType(rt)
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), name)
	if AdvancedUI.DiplomacyResDropdown:IsDropdownAttachedTo(w) then
		XGUIEng.SetMaterialTexture(w, 0, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32.png")
		XGUIEng.SetMaterialTexture(w, 1, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_hi.png")
		XGUIEng.SetMaterialTexture(w, 2, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_sel.png")
		XGUIEng.SetMaterialTexture(w, 3, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_in.png")
		XGUIEng.SetMaterialTexture(w, 4, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_akt.png")
	else
		XGUIEng.SetMaterialTexture(w, 0, "data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32.png")
		XGUIEng.SetMaterialTexture(w, 1, "data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_hi.png")
		XGUIEng.SetMaterialTexture(w, 2, "data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_sel.png")
		XGUIEng.SetMaterialTexture(w, 3, "data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_in.png")
		XGUIEng.SetMaterialTexture(w, 4, "data\\graphics\\textures\\gui\\dropdown\\dropmenuup187x32_akt.png")
	end
end

function AdvancedUI.GUIAction_DiplomacySelectResType()
	---@type number?
	local sel = AdvancedUI.DiplomacyResDropdown:GetElementOf(XGUIEng.GetCurrentWidgetID(), 0)
	if not sel then
		return
	end
	---@type number?
	local pl = AdvancedUI.DiplomacyPlayerScroll:GetElementOf(AdvancedUI.DiplomacyResDropdown.DropdownParent, 1)
	if not pl then
		return
	end
	AdvancedUI.PlayerToResDonationType[pl] = sel
	AdvancedUI.DiplomacyResDropdown:HideDropdown()
end

function AdvancedUI.GUIUpdate_DiplomacySelectResType()
	---@type number?
	local sel = AdvancedUI.DiplomacyResDropdown:GetElementOf(XGUIEng.GetCurrentWidgetID(), 0)
	if not sel then
		return
	end
	local name = AdvancedUI.GetTextByResType(sel)
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), name)
end

function AdvancedUI.GUIAction_DiploSendRes()
	---@type number?
	local sel = AdvancedUI.DiplomacyPlayerScroll:GetElementOf(XGUIEng.GetCurrentWidgetID(), 1)
	if not sel then
		return
	end
	local wid = AdvancedUI.GetWidgetId(XGUIEng.GetWidgetsMotherID(XGUIEng.GetCurrentWidgetID()), "ResourceAmount")
	local text = CppLogic.UI.TextInputCustomWidgetGetText(wid)
	local num = tonumber(text)
	if not num then
		return
	end
	local rt = AdvancedUI.PlayerToResDonationType[sel] or ResourceType.Gold
	CppLogic.UI.Commands.Player_DonateResources(sel, rt, num)
end

---@param pid number
---@return boolean
---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.ShowPlayerSelect(pid)
	return false
end

---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.GUIAction_SelectPlayer()
end

---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.GUIUpdate_SelectPlayer()
end

---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.GUIUpdate_UpdateFoW()
end

---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.GUIAction_ToggleFoW()
end

function AdvancedUI.GUIAction_ColorChange()
	---@type number?
	local sel = AdvancedUI.DiplomacyPlayerScroll:GetElementOf(XGUIEng.GetCurrentWidgetID(), 1)
	if not sel then
		return
	end
	AdvancedUI.DoColorChange(sel)
end

---@param pid number
---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.DoColorChange(pid)
end

---@param pid number
---@return boolean
---@diagnostic disable-next-line: duplicate-set-field
function AdvancedUI.ShowColorChange(pid)
	return false
end

---@return boolean
function AdvancedUI.ShowExtendedInfo()
	return XGUIEng.IsModifierPressed(Keys.ModifierControl) == 1
end

function AdvancedUI.GUIUpdate_SelectionGeneric()
	AdvancedUI.GUIUpdate_SelectionGenericBackup()
	local sel = GUI.GetSelectedEntity()
	if not sel then
		return
	end
	local top = Logic.GetFoundationTop(sel)
	local ty = Logic.GetEntityType(sel)

	--- 0 undefined, 1 leader, 2 tower, 3 serf, 4 settler, 5 hero, 6 cannon, 7 refiner/mine, 8 worker, 9 worker refiner/mine
	local layout = 0
	local leaderRange = false
	if Logic.IsEntityInCategory(sel, EntityCategories.Leader) == 1 then
		layout = 1
		leaderRange = Logic.IsEntityInCategory(sel, EntityCategories.LongRange) == 1
	elseif Logic.IsHero(sel) == 1 then
		layout = 5
		leaderRange = Logic.IsEntityInCategory(sel, EntityCategories.LongRange) == 1
	elseif Logic.IsEntityInCategory(sel, EntityCategories.Cannon) == 1 then
		layout = 6
		leaderRange = true
	elseif ty == Entities.PU_Serf then
		layout = 3
	elseif Logic.IsBuilding(sel) == 1 and IsValid(top) then
		layout = 2
	elseif Logic.IsWorker(sel) == 1 then
		if CppLogic.Entity.HasTrackedResources(sel) then
			layout = 9
		else
			layout = 8
		end
	elseif Logic.IsSettler(sel) == 1 then
		layout = 4
	elseif Logic.IsBuilding(sel) == 1 and (AdvancedUI.IsMine(sel) or AdvancedUI.IsRefiner(sel)) then
		layout = 7
	end

	if layout == 1 or layout == 5 or layout == 6 then
		XGUIEng.ShowWidget("DetailsSpeed", 1)
		if leaderRange then
			XGUIEng.ShowWidget("DetailsRange", 1)
		else
			XGUIEng.ShowWidget("DetailsRange", 0)
		end
		XGUIEng.ShowWidget("DetailsResources", 0)
		XGUIEng.ShowWidget("DetailsWorktime", 0)
		XGUIEng.ShowWidget("DetailsMotivation", 0)
		XGUIEng.ShowWidget("DetailsExploration", 1)
	elseif layout == 3 or layout == 4 then
		XGUIEng.ShowWidget("DetailsSpeed", 1)
		XGUIEng.ShowWidget("DetailsRange", 0)
		XGUIEng.ShowWidget("DetailsResources", 0)
		XGUIEng.ShowWidget("DetailsWorktime", 0)
		XGUIEng.ShowWidget("DetailsMotivation", 0)
		XGUIEng.ShowWidget("DetailsExploration", 1)
	elseif layout == 2 then
		XGUIEng.ShowWidget("DetailsSpeed", 0)
		XGUIEng.ShowWidget("DetailsRange", 1)
		XGUIEng.ShowWidget("DetailsResources", 0)
		XGUIEng.ShowWidget("DetailsWorktime", 0)
		XGUIEng.ShowWidget("DetailsMotivation", 0)
		XGUIEng.ShowWidget("DetailsExploration", 1)
	elseif layout == 7 then
		XGUIEng.ShowWidget("DetailsSpeed", 0)
		XGUIEng.ShowWidget("DetailsRange", 0)
		XGUIEng.ShowWidget("DetailsResources", 1)
		XGUIEng.ShowWidget("DetailsWorktime", 0)
		XGUIEng.ShowWidget("DetailsMotivation", 0)
		XGUIEng.ShowWidget("DetailsExploration", 1)
	elseif layout == 8 or layout == 9 then
		XGUIEng.ShowWidget("DetailsSpeed", 0)
		XGUIEng.ShowWidget("DetailsRange", 0)
		XGUIEng.ShowWidget("DetailsResources", layout == 9 and 1 or 0)
		XGUIEng.ShowWidget("DetailsWorktime", 1)
		XGUIEng.ShowWidget("DetailsMotivation", 1)
		XGUIEng.ShowWidget("DetailsExploration", 1)
	else
		XGUIEng.ShowWidget("DetailsSpeed", 0)
		XGUIEng.ShowWidget("DetailsRange", 0)
		XGUIEng.ShowWidget("DetailsResources", 0)
		XGUIEng.ShowWidget("DetailsWorktime", 0)
		XGUIEng.ShowWidget("DetailsMotivation", 0)
		XGUIEng.ShowWidget("DetailsExploration", 0)
		XGUIEng.ShowWidget("DetailsExploration", 1)
	end
end

function AdvancedUI.GUIUpate_DetailsHealthBar()
	local w = XGUIEng.GetCurrentWidgetID()
	local id = GUI.GetSelectedEntity()
	if id == nil then
		return
	end
	local r, g, b = GUI.GetPlayerColor(Logic.EntityGetPlayer(id))
	XGUIEng.SetMaterialColor(w, 0, r, g, b, 170)
	local thp, tmax, hp, max = AdvancedUI.GetHealthBar(id)
	if AdvancedUI.ShowExtendedInfo() then
		hp = thp
		max = tmax
	end
	XGUIEng.SetProgressBarValues(w, hp, max)
end

function AdvancedUI.GUIUpdate_DetailsHealthPoints()
	local w = XGUIEng.GetCurrentWidgetID()
	local id = GUI.GetSelectedEntity()
	if id == nil then
		return
	end
	local thp, tmax, hp, max = AdvancedUI.GetHealthBar(id)
	if AdvancedUI.ShowExtendedInfo() then
		hp = thp
		max = tmax
	end
	local s = "@center "..hp.."/"..max
	if AdvancedUI.ShowExtendedInfo() and Logic.IsLeader(id) == 1 then
		local re, sec = CppLogic.Entity.Leader.GetRegeneration(id)
		s = s.."+"..re.."/"..sec
	end
	XGUIEng.SetText(w, s)
end

AdvancedUI.ExtractTitleBuffer = {}
---@param s string
---@return string
function AdvancedUI.ExtractTitle(s)
	if AdvancedUI.ExtractTitleBuffer[s] then
		return AdvancedUI.ExtractTitleBuffer[s]
	end
	local _, _, title = string.find(XGUIEng.GetStringTableText(s), "(@color:180,180,180.*@color:255,255,255)")
	title = title.." "
	AdvancedUI.ExtractTitleBuffer[s] = title
	return title
end

function AdvancedUI.GUITooltip_DetailsHealthBar()
	if AdvancedUI.ShowExtendedInfo() then
		XGUIEng.SetText("TooltipBottomShortCut", "")
		XGUIEng.SetText("TooltipBottomCosts", "")
		local txt = AdvancedUI.ExtractTitle("MenuSelectionGeneric/health")
		local id = GUI.GetSelectedEntity()
		if id then
			local thp, tmax, hp, max, l = AdvancedUI.GetHealthBar(id)
			txt = txt..XGUIEng.GetStringTableText("AdvancedUI/hp")..hp.."/"..max
			local second
			if l then
				second = "@cr|"..XGUIEng.GetStringTableText("AdvancedUI/hp_troop")..thp.."/"..tmax
			else
				second = "@cr|"
			end
			if Logic.IsLeader(id) == 1 then
				local _, sec, base = CppLogic.Entity.Leader.GetRegeneration(id)
				txt = txt.."@tab:0.5|"..XGUIEng.GetStringTableText("AdvancedUI/reg")..": +"..base.."/"..sec
				local b = CppLogic.Entity.Leader.GetLeveledRegenBonus(id)
				if b then
					second = second.."@tab:0.5|"..XGUIEng.GetStringTableText("AdvancedUI/level")..(Logic.GetLeaderExperienceLevel(id) + 1)..": +"..b
				end
			end
			txt = txt..second
		end
		XGUIEng.SetText("TooltipBottomText", txt)
	else
		GUITooltip_Generic("MenuSelectionGeneric/health")
	end
end

---@param id number
---@param t table<string,number>
---@return string
function AdvancedUI.GetName(id, t)
	local n = ""
	for k, v in pairs(t) do
		if v == id then
			n = k
			break
		end
	end
	local x = XGUIEng.GetStringTableText("Names/"..n)
	return x or n
end

function AdvancedUI.GUITooltip_Armor()
	local id = GUI.GetSelectedEntity()
	if AdvancedUI.ShowExtendedInfo() and id and (Logic.IsBuilding(id) == 1 or Logic.IsSettler(id) == 1) then
		XGUIEng.SetText("TooltipBottomShortCut", "")
		XGUIEng.SetText("TooltipBottomCosts", "")
		local txt = AdvancedUI.ExtractTitle("MenuSelectionGeneric/armor")
		local pl = Logic.EntityGetPlayer(id)
		local ty = Logic.GetEntityType(id)
		local _, class, dodge = CppLogic.EntityType.GetArmor(ty)
		local base, boni = CppLogic.Entity.GetBaseArmor(id)
		local techs = boni and CppLogic.EntityType.GetArmorModifierTechs(ty) or {}
		local dodgeTechs = {}
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/ac")..AdvancedUI.GetName(class, ArmorClasses).."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/armor")..base
		if Logic.IsSettler(id) == 1 then
			txt = txt.."@tab:0.5|"..XGUIEng.GetStringTableText("AdvancedUI/dod")..": "..dodge.."%"
			dodgeTechs = CppLogic.EntityType.Settler.GetDodgeModifierTechs(ty)
			local b = CppLogic.Entity.Settler.GetLeveledDodgeBonus(id)
			if b then
				txt = txt.."@color:255,255,255|@cr|@tab:0.5|"..XGUIEng.GetStringTableText("AdvancedUI/level")..(Logic.GetLeaderExperienceLevel(id) + 1)..": +"..b.."%"
			end
		end
		for i = 1, math.max(table.getn(techs), table.getn(dodgeTechs)) do
			local t = techs[i]
			local dt = dodgeTechs[i]
			txt = txt.."@cr|"
			if t then
				local op, num = CppLogic.Technology.GetArmorModifier(t)
				txt = txt..AdvancedUI.GetColoredTechBoni(pl, t, op, num)
			end
			if dt then
				local op, num = CppLogic.Technology.GetDodgeModifier(dt)
				txt = txt.."@tab:0.5|"..AdvancedUI.GetColoredTechBoni(pl, dt, op, num).."%"
			end
		end
		XGUIEng.SetText("TooltipBottomText", txt)
	else
		GUITooltip_Generic("MenuSelectionGeneric/armor")
	end
end

function AdvancedUI.GUIUpdate_Armor()
	local id = GUI.GetSelectedEntity()
	if AdvancedUI.ShowExtendedInfo() and id and Logic.IsSettler(id) == 1 then
		local d = Logic.GetEntityArmor(id)
		if not d then
			d = 0
		end
		local r = CppLogic.Entity.Settler.GetDodgeChance(id)
		XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "@ra|"..d.."@color:0,0,0,0|...@defaultcolor|"..r.."%")
	else
		GUIUpdate_Armor()
	end
end

---@param c boolean
---@return string
function AdvancedUI.GetConditionColor(c)
	return c and "@color:255,255,255|" or "@color:180,180,180|"
end

---@param pl number
---@param t number
---@param op number
---@param num number|string
---@return string
function AdvancedUI.GetColoredTechBoni(pl, t, op, num)
	return AdvancedUI.GetConditionColor(Logic.IsTechnologyResearched(pl, t) == 1)..AdvancedUI.GetName(t, Technologies)..": "..string.char(op)..num
end

function AdvancedUI.GUITooltip_Damage()
	local id = GUI.GetSelectedEntity()
	local top = Logic.GetFoundationTop(id)
	local valid = id and (Logic.IsBuilding(id) == 1 or Logic.IsSettler(id) == 1)
	if IsValid(top) then
		id = top
	end
	if AdvancedUI.ShowExtendedInfo() and id and valid then
		XGUIEng.SetText("TooltipBottomShortCut", "")
		XGUIEng.SetText("TooltipBottomCosts", "")
		local txt = AdvancedUI.ExtractTitle("MenuSelectionGeneric/damage")
		local pl = Logic.EntityGetPlayer(id)
		local ty = Logic.GetEntityType(id)
		local _, class, rand = CppLogic.EntityType.GetAutoAttackDamage(ty)
		local base, boni = CppLogic.Entity.GetBaseDamage(id)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/dc")..AdvancedUI.GetName(class, DamageClasses)
			.."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/damage")..base.."@tab:0.5|"..XGUIEng.GetStringTableText("AdvancedUI/damageRand")..rand
		if Logic.IsSettler(id) == 1 then
			local b, r = CppLogic.Entity.Leader.GetLeveledDamageBonus(id)
			if b and r then
				if b < 0 then
					b = 0
				end
				txt = txt.."@color:255,255,255|@cr|"..XGUIEng.GetStringTableText("AdvancedUI/level")..(Logic.GetLeaderExperienceLevel(id) + 1)..":"
				if boni then
					txt = txt.." +"..b
				end
				txt = txt.."@tab:0.5|+"..r
			end
			local techs, randomTechs = CppLogic.EntityType.Settler.GetDamageModifierTechs(ty)
			if not boni then
				techs = {}
			end
			for i = 1, math.max(table.getn(techs), table.getn(randomTechs)) do
				local t = techs[i]
				local rt = randomTechs[i]
				txt = txt.."@cr|"
				if t then
					local op, num = CppLogic.Technology.GetDamageModifier(t)
					txt = txt..AdvancedUI.GetColoredTechBoni(pl, t, op, num)
				end
				if rt then
					local op, num = CppLogic.Technology.GetDamageBonusModifier(rt)
					txt = txt.."@tab:0.5|"..AdvancedUI.GetColoredTechBoni(pl, rt, op, num)
				end
			end
		end
		XGUIEng.SetText("TooltipBottomText", txt)
	else
		GUITooltip_Generic("MenuSelectionGeneric/damage")
	end
end

function AdvancedUI.GUIUpdate_Damage()
	local id = GUI.GetSelectedEntity()
	local top = Logic.GetFoundationTop(id)
	if IsValid(top) then
		id = top
	end
	if AdvancedUI.ShowExtendedInfo() and id and Logic.IsSettler(id) == 1 then
		local d = Logic.GetEntityDamage(id)
		if not d then
			d = 0
		end
		local r = CppLogic.Entity.Settler.GetRandomDamageBonus(id)
		XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "@ra|"..d.."+"..r)
	else
		GUIUpdate_Damage()
	end
end

AdvancedUI.ExperienceBorders = CppLogic.Logic.CalculateExperienceBorders()
---@param l_v number
---@param v number
---@param stt string
---@param txt string
---@param perc boolean?
---@param range boolean?
---@return string
function AdvancedUI.CheckExperienceLevelText(l_v, v, stt, txt, perc, range)
	if v == l_v then
		return txt
	end
	txt = txt.." "..XGUIEng.GetStringTableText(stt).." +"
	local val = v - l_v
	if range then
		txt = txt..AdvancedUI.FormatScm(val)
	else
		txt = txt..val
	end
	if perc then
		txt = txt.."%"
	end
	return txt
end

function AdvancedUI.GUITooltip_Experience()
	local id = GUI.GetSelectedEntity()
	local top = Logic.GetFoundationTop(id)
	if IsValid(top) then
		id = top
	end
	if AdvancedUI.ShowExtendedInfo() and id and Logic.IsLeader(id) == 1 then
		XGUIEng.SetText("TooltipBottomShortCut", "")
		XGUIEng.SetText("TooltipBottomCosts", "")
		local lvl = Logic.GetLeaderExperienceLevel(id)
		local txt = AdvancedUI.ExtractTitle("MenuSelectionGeneric/Experience")..XGUIEng.GetStringTableText("AdvancedUI/xp")..CppLogic.Entity.Leader.GetExperience(id)
		if AdvancedUI.ExperienceBorders[lvl + 1] then
			txt = txt.."/"..AdvancedUI.ExperienceBorders[lvl + 1]
		end
		local ec = CppLogic.Entity.Settler.GetExperienceClass(id)
		local l_rd, l_auto, l_d, l_dod, l_expl, l_reg, l_rang, l_miss, l_speed = 0, 0, 0, 0, 0, 0, 0, 0, 0
		for i = 0, 4 do
			local rd, auto, d, dod, expl, reg, rang, miss, speed = CppLogic.Logic.GetExperienceLevelData(ec, i)
			txt = txt.."@cr|"..AdvancedUI.GetConditionColor(lvl >= i)..XGUIEng.GetStringTableText("AdvancedUI/level")..(i + 1)
			txt = AdvancedUI.CheckExperienceLevelText(l_d, d, "AdvancedUI/dmg", txt)
			txt = AdvancedUI.CheckExperienceLevelText(l_rd, rd, "AdvancedUI/rdmg", txt)
			txt = AdvancedUI.CheckExperienceLevelText(l_rang, rang, "AdvancedUI/rang", txt, false, true)
			txt = AdvancedUI.CheckExperienceLevelText(l_expl, expl, "AdvancedUI/expl", txt)
			txt = AdvancedUI.CheckExperienceLevelText(l_auto, auto, "AdvancedUI/auto", txt, false, true)
			txt = AdvancedUI.CheckExperienceLevelText(l_reg, reg, "AdvancedUI/reg", txt)
			txt = AdvancedUI.CheckExperienceLevelText(l_dod, dod, "AdvancedUI/dod", txt, true)
			txt = AdvancedUI.CheckExperienceLevelText(-l_miss, -miss, "AdvancedUI/miss", txt, true)
			txt = AdvancedUI.CheckExperienceLevelText(l_speed, speed, "AdvancedUI/speed", txt)
			l_rd, l_auto, l_d, l_dod, l_expl, l_reg, l_rang, l_miss, l_speed = rd, auto, d, dod, expl, reg, rang, miss, speed
		end
		XGUIEng.SetText("TooltipBottomText", txt)
	else
		GUITooltip_Generic("MenuSelectionGeneric/Experience")
	end
end

function AdvancedUI.GUIUpdate_Speed()
	local id = GUI.GetSelectedEntity()
	if not id or Logic.IsSettler(id) == 0 then
		return
	end
	local speed = math.floor(CppLogic.Entity.GetSpeed(id))
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "@ra|"..speed)
end

function AdvancedUI.GUITooltip_Speed()
	if AdvancedUI.ShowExtendedInfo() then
		local id = GUI.GetSelectedEntity()
		if not id or Logic.IsSettler(id) == 0 then
			return
		end
		local txt = "@color:180,180,180|"..XGUIEng.GetStringTableText("AdvancedUI/speed").."@cr|@color:255,255,255|"
		local base = CppLogic.Entity.Settler.GetBaseMovementSpeed(id)
		local ty = Logic.GetEntityType(id)
		local techs = CppLogic.EntityType.Settler.GetSpeedModifierTechs(ty)
		local pl = Logic.EntityGetPlayer(id)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/speed")..": "..base
		for _, t in ipairs(techs) do
			local op, num = CppLogic.Technology.GetSpeedModifier(t)
			txt = txt.."@cr|"..AdvancedUI.GetColoredTechBoni(pl, t, op, num)
		end
		local lvl = CppLogic.Entity.Settler.GetLeveledSpeedBonus(id)
		if lvl then
			txt = txt.."@color:255,255,255|@cr|"..XGUIEng.GetStringTableText("AdvancedUI/level")..(Logic.GetLeaderExperienceLevel(id) + 1)..":"
			txt = txt.." +"..lvl
		end
		local speedmod = CppLogic.Entity.MovingEntityGetSpeedFactor(id)
		if speedmod ~= 1 then
			txt = txt.."@cr|Logic: *"..speedmod
		end
		txt = txt.."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/weather").." *"..math.pow(CppLogic.Logic.GetWeatherSpeedFactor(), 2)
		XGUIEng.SetText("TooltipBottomText", txt)
	else
		XGUIEng.SetText("TooltipBottomText", XGUIEng.GetStringTableText("AdvancedUI/speedFull"))
	end
	XGUIEng.SetText("TooltipBottomShortCut", "")
	XGUIEng.SetText("TooltipBottomCosts", "")
end

---@param n number
---@return string
function AdvancedUI.FormatScm(n)
	return CppLogic.API.FormatNumber(n / 100, 2, true)
end

function AdvancedUI.GUIUpdate_Range()
	local id = GUI.GetSelectedEntity()
	if not id then
		return
	end
	local top = Logic.GetFoundationTop(id)
	if IsValid(top) then
		id = top
	else
		if Logic.IsEntityInCategory(id, EntityCategories.LongRange) == 0 and Logic.IsEntityInCategory(id, EntityCategories.Cannon) == 0
			and Logic.IsHero(id) == 0 then
			return
		end
	end
	local ran = math.floor(CppLogic.Entity.GetAutoAttackMaxRange(id))
	local txt = "@ra|"..AdvancedUI.FormatScm(ran)
	if AdvancedUI.ShowExtendedInfo() and top == 0 then
		local mc = CppLogic.Entity.Settler.GetAutoAttackMissChance(id)
		txt = txt.."@color:0,0,0,0|...@defaultcolor|"..mc.."%"
	end
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), txt)
end

function AdvancedUI.GUITooltip_Range()
	if AdvancedUI.ShowExtendedInfo() then
		local id = GUI.GetSelectedEntity()
		if not id then
			return
		end
		local top = Logic.GetFoundationTop(id)
		if IsValid(top) then
			id = top
		end
		local txt = "@color:180,180,180|"..XGUIEng.GetStringTableText("AdvancedUI/rang").."@cr|@color:255,255,255|"
		local base, boni = CppLogic.Entity.GetAutoAttackMaxRangeBase(id)
		local techs = {}
		local ty = Logic.GetEntityType(id)
		local missBase = 0
		if Logic.IsSettler(id) == 1 and boni then
			techs = CppLogic.EntityType.Settler.GetMaxRangeModifierTechs(ty)
			missBase = CppLogic.EntityType.GetAutoAttackMissChance(ty)
		end
		local pl = Logic.EntityGetPlayer(id)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(base)
		if Logic.IsSettler(id) == 1 then
			txt = txt.."@tab:0.5|"..XGUIEng.GetStringTableText("AdvancedUI/miss")..": "..missBase.."%"
		end
		for _, t in ipairs(techs) do
			local op, num = CppLogic.Technology.GetRangeModifier(t)
			txt = txt.."@cr|"..AdvancedUI.GetColoredTechBoni(pl, t, op, AdvancedUI.FormatScm(num))
		end
		txt = txt.."@color:255,255,255|@cr|"..XGUIEng.GetStringTableText("AdvancedUI/level")..(Logic.GetLeaderExperienceLevel(id) + 1)..":"
		if Logic.IsSettler(id) == 1 and boni then
			local lvl = CppLogic.Entity.Settler.GetLeveledRangeBonus(id)
			if lvl then
				txt = txt.." +"..AdvancedUI.FormatScm(lvl)
			end
		end
		if Logic.IsSettler(id) == 1 then
			local mc = CppLogic.Entity.Settler.GetLeveledMissChanceBonus(id)
			if mc then
				txt = txt.."@tab:0.5"..mc
			end
		end
		if Logic.IsSettler(id) == 1 then
			local _, minr = CppLogic.EntityType.GetAutoAttackRange(ty)
			txt = txt.."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/minRang")..AdvancedUI.FormatScm(minr)
		end
		XGUIEng.SetText("TooltipBottomText", txt)
	else
		XGUIEng.SetText("TooltipBottomText", XGUIEng.GetStringTableText("AdvancedUI/rangFull"))
	end
	XGUIEng.SetText("TooltipBottomShortCut", "")
	XGUIEng.SetText("TooltipBottomCosts", "")
end

---resource type under a mine
---@param id number|string
---@return number?
function AdvancedUI.GetMineResType(id)
	local d = CppLogic.Entity.Building.GetBuildOnEntity(id)
	if d == 0 then
		return
	end
	local rt = Logic.GetResourceDoodadGoodType(d)
	if rt == 0 then
		return
	end
	return rt
end

---checks if the entity is a miner or a mine
---@param id number
---@return boolean
function AdvancedUI.IsMine(id)
	if Logic.IsBuilding(id) == 1 then
		return AdvancedUI.GetMineResType(id) ~= nil
	else
		return Logic.GetEntityType(id) == Entities.PU_Miner
	end
end

---gets the raw res of a refiner building or a worker supposed to work in one (0 if not a refiner, assert if no worker or work building)
---@param id any
---@return number resourceType
---@return number amount
function AdvancedUI.GetRefinerRes(id)
	local ty
	if Logic.IsBuilding(id) == 1 then
		ty = Logic.GetWorkerTypeByBuilding(id)
	else
		ty = Logic.GetEntityType(id)
	end
	if ty == 0 then
		return 0, 0
	end
	return CppLogic.EntityType.Settler.WorkerGetRefinerData(ty)
end

---checks if the entity is a refiner building or a worker supposed to work in one
---@param id any
---@return boolean
function AdvancedUI.IsRefiner(id)
	return AdvancedUI.GetRefinerRes(id) ~= 0
end

function AdvancedUI.GUIUpdate_Resources()
	local id = GUI.GetSelectedEntity()
	if IsDestroyed(id) then
		return
	end
	local txt = ""
	local prod, used = CppLogic.Entity.GetTrackedResources(id)
	if not prod or not used then
		XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "")
		return
	end
	local build = id
	if Logic.IsWorker(build) == 1 then
		build = Logic.GetSettlersWorkBuilding(build)
	end
	local resAdd, resSub
	if AdvancedUI.IsRefiner(id) then
		resSub = AdvancedUI.GetRefinerRes(id)
		resAdd = CppLogic.Logic.GetResourceFromRaw(resSub)
	elseif IsDestroyed(build) then
		local m = 0
		for rt, a in pairs(prod) do
			if a > m then
				m = a
				resAdd = rt
			end
		end
	elseif AdvancedUI.IsMine(build) then
		resAdd = AdvancedUI.GetMineResType(build)
	end
	if not resAdd then
		XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "")
		return
	end
	txt = "@ra|+"..prod[resAdd]
	if resSub then
		txt = txt.."/-"..used[resSub]
	end
	local iconid, texX, texY, texW, texH = AdvancedUI.GetResIcon(resAdd)
	XGUIEng.SetMaterialTexture("DetailsResources_Icon", 0, iconid)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsResources_Icon", 0, texX, texY, texW, texH)
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), txt)
end

function AdvancedUI.GUITooltip_Resources()
	local txt = ""
	if AdvancedUI.ShowExtendedInfo() then
		local id = GUI.GetSelectedEntity()
		if IsDestroyed(id) then
			return
		end
		local ptProd, ptUse, pwProd, pwUse, pcProd, pcProd3, pmProd3, pmUseProd3 = CppLogic.Entity.GetTrackedResourceStatistics(id)
		if not ptProd then
			return
		end
		txt = "@color:180,180,180|"..XGUIEng.GetStringTableText("AdvancedUI/res").."@cr|@color:255,255,255|"

		txt = txt.."@tab:0.2|"..XGUIEng.GetStringTableText("AdvancedUI/minute").."@tab:0.4|"..XGUIEng.GetStringTableText("AdvancedUI/workcycle")
			.."@tab:0.6|"..XGUIEng.GetStringTableText("AdvancedUI/worktime")

		local prec = 3
		txt = txt.."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/resProd").."@tab:0.2|"..CppLogic.API.FormatNumber(ptProd, prec, true).."/min"
			---@diagnostic disable-next-line: param-type-mismatch
			.."@tab:0.4|"..CppLogic.API.FormatNumber(pcProd, prec, true).."@tab:0.6|"..CppLogic.API.FormatNumber(pwProd, prec, true)

		---@diagnostic disable-next-line: param-type-mismatch
		txt = txt.."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/last3").."@tab:0.2|"..CppLogic.API.FormatNumber(pmProd3, prec, true).."/min"
			---@diagnostic disable-next-line: param-type-mismatch
			.."@tab:0.4|"..CppLogic.API.FormatNumber(pcProd3, prec, true)

		if AdvancedUI.IsRefiner(id) then
			local resType, refineAmount = AdvancedUI.GetRefinerRes(id)
			---@diagnostic disable-next-line: param-type-mismatch
			txt = txt.."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/resUse").."@tab:0.2|"..CppLogic.API.FormatNumber(ptUse, prec, true).."/min"
				---@diagnostic disable-next-line: param-type-mismatch
				.."@tab:0.4|"..CppLogic.API.FormatNumber(refineAmount, prec, true).."@tab:0.6|"..CppLogic.API.FormatNumber(pwUse, prec, true)

			---@diagnostic disable-next-line: param-type-mismatch
			txt = txt.."@cr|"..XGUIEng.GetStringTableText("AdvancedUI/last3").."@tab:0.2|"..CppLogic.API.FormatNumber(pmUseProd3, prec, true).."/min"
		end
	else
		txt = XGUIEng.GetStringTableText("AdvancedUI/resFull")
	end
	XGUIEng.SetText("TooltipBottomText", txt)
	XGUIEng.SetText("TooltipBottomShortCut", "")
	XGUIEng.SetText("TooltipBottomCosts", "")
end

function AdvancedUI.GUIUpdate_WorkTimeBar()
	local id = GUI.GetSelectedEntity()
	if IsDestroyed(id) or Logic.IsWorker(id) == 0 then
		return
	end
	local c, m = CppLogic.Entity.Settler.WorkerGetCurrentWorkTime(id)
	XGUIEng.SetProgressBarValues(XGUIEng.GetCurrentWidgetID(), c, m)
end

function AdvancedUI.GUIUpdate_WorkTimeText()
	local id = GUI.GetSelectedEntity()
	if IsDestroyed(id) or Logic.IsWorker(id) == 0 then
		return
	end
	local c, m = CppLogic.Entity.Settler.WorkerGetCurrentWorkTime(id)
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "@center|"..c.."/"..m)
end

function AdvancedUI.GUITooltip_WorkTime()
	local txt = ""
	if AdvancedUI.ShowExtendedInfo() then
		local id = GUI.GetSelectedEntity()
		if IsDestroyed(id) or Logic.IsWorker(id) == 0 then
			return
		end
		local prec = 3
		local work, camp, farm, resi, maxFarm, maxResi = CppLogic.EntityType.Settler.WorkerGetWorktimeData(Logic.GetEntityType(id))
		txt = "@color:180,180,180|"..XGUIEng.GetStringTableText("AdvancedUI/worktime").."@cr|@color:255,255,255|"..XGUIEng.GetStringTableText("AdvancedUI/worktimeHeader")
		txt = txt..CppLogic.API.FormatNumber(farm * 100, prec, true).."%@tab:0.4|"..CppLogic.API.FormatNumber(resi * 100, prec, true).."%@tab:0.6|"
			..CppLogic.API.FormatNumber(work, prec, true).."@tab:0.8|"..CppLogic.API.FormatNumber(camp * 100, prec, true).."%"
		if Logic.GetSettlersFarm(id) == 0 then
			txt = txt.."@color:180,180,180|"
		end
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/worktimeMax")..CppLogic.API.FormatNumber(maxFarm, prec, true).."@tab:0.4|"
		if Logic.GetSettlersResidence(id) == 0 then
			txt = txt.."@color:180,180,180|"
		else
			txt = txt.."@color:255,255,255|"
		end
		txt = txt..CppLogic.API.FormatNumber(maxResi, prec, true)
	else
		txt = XGUIEng.GetStringTableText("AdvancedUI/worktimeFull")
	end
	XGUIEng.SetText("TooltipBottomText", txt)
	XGUIEng.SetText("TooltipBottomShortCut", "")
	XGUIEng.SetText("TooltipBottomCosts", "")
end

function AdvancedUI.GUIUpdate_Motivation()
	local id = GUI.GetSelectedEntity()
	if IsDestroyed(id) or Logic.IsWorker(id) == 0 then
		return
	end
	local moti = CppLogic.Entity.Settler.WorkerGetMotivation(id)
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "@ra|"..CppLogic.API.FormatNumber(moti * 100, 1, true).."%")

	local texture = "Data\\Graphics\\Textures\\GUI\\i_res_motiv_good.png"

	if moti > gvGUI.MotivationThresholds.Happy
	then
		texture = "Data\\Graphics\\Textures\\GUI\\i_res_motiv_fine.png"
	elseif moti > gvGUI.MotivationThresholds.Sad
		and moti < gvGUI.MotivationThresholds.Happy
	then
		texture = "Data\\Graphics\\Textures\\GUI\\i_res_motiv_good.png"
	elseif moti > gvGUI.MotivationThresholds.Angry
		and moti < gvGUI.MotivationThresholds.Sad
	then
		texture = "Data\\Graphics\\Textures\\GUI\\i_res_motiv_bad.png"
	elseif moti > gvGUI.MotivationThresholds.Leave
		and moti < gvGUI.MotivationThresholds.Angry
	then
		texture = "Data\\Graphics\\Textures\\GUI\\i_res_motiv_worse.png"
	end

	XGUIEng.SetMaterialTexture("DetailsMotivation_Icon", 1, texture)
end

function AdvancedUI.GUITooltip_Motivation()
	local txt = XGUIEng.GetStringTableText("AdvancedUI/motivation")
	XGUIEng.SetText("TooltipBottomText", txt)
	XGUIEng.SetText("TooltipBottomShortCut", "")
	XGUIEng.SetText("TooltipBottomCosts", "")
end

---@param id number
---@param ab number
---@return string
function AdvancedUI.GetCooldownText(id, ab)
	local max = Logic.HeroGetAbilityRechargeTime(id, ab)
	local c = Logic.HeroGetAbiltityChargeSeconds(id, ab)
	return c.."/"..max
end

function AdvancedUI.GUIUpdate_Exploration()
	local id = GUI.GetSelectedEntity()
	if IsDestroyed(id) then
		return
	end
	local ex = Logic.GetEntityExplorationRange(id)
	XGUIEng.SetText(XGUIEng.GetCurrentWidgetID(), "@ra|"..CppLogic.API.FormatNumber(ex, 2, true))
end

function AdvancedUI.GUITooltip_Exploration()
	local txt = ""
	if AdvancedUI.ShowExtendedInfo() then
		local id = GUI.GetSelectedEntity()
		if IsDestroyed(id) then
			return
		end
		local ty = Logic.GetEntityType(id)
		local techs = CppLogic.EntityType.GetExplorationModifierTechs(ty)
		local base = CppLogic.EntityType.GetExploration(ty)
		local pl = GetPlayer(id)
		txt = "@color:180,180,180|"..XGUIEng.GetStringTableText("AdvancedUI/expl").."@cr|@color:255,255,255|"
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/explBase")..base
		for _, t in ipairs(techs) do
			local op, num = CppLogic.Technology.GetExplorationModifier(t)
			txt = txt.."@cr|"..AdvancedUI.GetColoredTechBoni(pl, t, op, num)
		end
		if Logic.IsSettler(id) == 1 then
			local b = CppLogic.Entity.Settler.GetLeveledExplorationBonus(id)
			if b then
				if b < 0 then
					b = 0
				end
				txt = txt.."@color:255,255,255|@cr|"..XGUIEng.GetStringTableText("AdvancedUI/level")..(Logic.GetLeaderExperienceLevel(id) + 1)..":"
				txt = txt.." +"..b
			end
		end
	else
		txt = XGUIEng.GetStringTableText("AdvancedUI/explorationFull")
	end
	XGUIEng.SetText("TooltipBottomText", txt)
	XGUIEng.SetText("TooltipBottomShortCut", "")
	XGUIEng.SetText("TooltipBottomCosts", "")
end

---@param key string
function AdvancedUI.SetTTShortcutKey(key)
	if not key then
		key = ""
	else
		key = XGUIEng.GetStringTableText("MenuGeneric/Key_name")..": ["..XGUIEng.GetStringTableText(key).."]"
	end
	XGUIEng.SetText("TooltipBottomShortCut", key)
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityHawk(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local maxR, ht = CppLogic.EntityType.Settler.GetAbilityDataHawk(Logic.GetEntityType(id))
		local hawk = CppLogic.Entity.Settler.GetHawkOfHero(id)
		local hawkVision = 0
		local hawkSpeed = 0
		if IsValid(hawk) then
			hawkVision = Logic.GetEntityExplorationRange(hawk)
			hawkSpeed = CppLogic.Entity.GetSpeed(hawk)
		end
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(maxR).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/expl")..": "..hawkVision.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/speed")..": "..hawkSpeed
		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilitySendHawk))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityFear(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local range, dur, flightRange = CppLogic.EntityType.Settler.GetAbilityDataFear(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/duration")..": "..dur.." sec @cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/flightRange")..": "..AdvancedUI.FormatScm(flightRange)
		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityInflictFear))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityBomb(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local dmg, dur, range = CppLogic.EntityType.GetBombData(Entities.XD_Bomb1)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/dmg")..": "..dmg.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/duration")..": "..dur.." sec @cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range)
		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityPlaceBomb))
end

---@param tt string
---@param key string
---@param top number
function AdvancedUI.GUITooltip_AbilityPlaceCannon(tt, key, top)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local dmg, class = CppLogic.EntityType.GetAutoAttackDamage(top)
		local max, _, aoe = CppLogic.EntityType.GetAutoAttackRange(top)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/dmg")..": "..dmg.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/dc")..AdvancedUI.GetName(class, DamageClasses).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(max).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/aoeRange")..": "..AdvancedUI.FormatScm(aoe)
		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityBuildCannon))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityRangedEffect(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local dmg, arm, health, range = CppLogic.EntityType.Settler.GetAbilityDataRangedEffect(Logic.GetEntityType(id))
		local dur = Logic.GetRangedEffectDuration(id)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range).."@cr|"
		if dur > 0 then
			txt = txt..XGUIEng.GetStringTableText("AdvancedUI/duration")..": "..dur.." sec @cr|"
		end
		if dmg ~= 1 then
			txt = txt..XGUIEng.GetStringTableText("AdvancedUI/damageFactor")..CppLogic.API.FormatNumber(dmg, 3, true).."@cr|"
		end
		if arm ~= 1 then
			txt = txt..XGUIEng.GetStringTableText("AdvancedUI/armorFactor")..CppLogic.API.FormatNumber(arm, 3, true).."@cr|"
		end
		if health ~= 0 then
			txt = txt..XGUIEng.GetStringTableText("AdvancedUI/healFactor")..CppLogic.API.FormatNumber(health, 3, true)
		end
		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityRangedEffect))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityCircularAttack(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local dmg, class, range = CppLogic.EntityType.Settler.GetAbilityDataCircularAttack(Logic.GetEntityType(id))
		local dmgmod = CppLogic.Entity.Settler.GetCircularAttackDamage(id)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/damage")..dmg.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/dmg")..": "..dmgmod.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/dc")..AdvancedUI.GetName(class, DamageClasses)

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityCircularAttack))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityCamo(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local dur, range = CppLogic.EntityType.Settler.GetAbilityDataCamouflage(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/duration")..": "..dur.." sec @cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range)

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityCamouflage))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilitySummon(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local num, type = CppLogic.EntityType.Settler.GetAbilityDataSummon(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/summon")..num.." "..AdvancedUI.GetName(type, Entities)

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilitySummon))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityConvert(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local startR, maxR, fact = CppLogic.EntityType.Settler.GetAbilityDataConvertSettler(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/startRange")..AdvancedUI.FormatScm(startR).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/maxRange")..AdvancedUI.FormatScm(maxR).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/duration")..": "..CppLogic.API.FormatNumber(fact / 1000, 5, true).." sec/HP"

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityConvertSettlers))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilitySnipe(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local fact, range = CppLogic.EntityType.Settler.GetAbilityDataSniper(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/dmg")..": "..CppLogic.API.FormatNumber(fact, 3, true).." dmg/HP@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range)

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilitySniper))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityShuriken(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local dmg, class, num, range, arc = CppLogic.EntityType.Settler.GetAbilityDataShuriken(Logic.GetEntityType(id))
		local dmgMod = CppLogic.Entity.Settler.GetShurikenDamage(id)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/damage")..dmg.."*"..num.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/dmg")..": "..dmgMod.."*"..num.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/dc")..AdvancedUI.GetName(class, DamageClasses).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/angle")..arc

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityShuriken))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityMotivate(tt, key)
	local id = HeroSelection_GetCurrentSelectedHeroID()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		if IsDestroyed(id) then
			return
		end
		local range, wt = CppLogic.EntityType.Settler.GetAbilityDataMotivate(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/worktime")..": "..wt

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_NormalButton(tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityMotivateWorkers))
end

---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityBinoculars(tt, key)
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt)
		local id = GUI.GetSelectedEntity()
		if IsDestroyed(id) then
			return
		end
		local range, num, spacing = CppLogic.EntityType.Settler.GetAbilityDataBinocular(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..range.."*"..num.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/spacing")..AdvancedUI.FormatScm(spacing)

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
		XGUIEng.SetText("TooltipBottomCosts", "") -- cd unused
	else
		GUITooltip_NormalButton(tt, key)
	end
end

---@param tech number
---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityFindRes(tech, tt, key)
	local id = GUI.GetSelectedEntity()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt.."_normal")
		if IsDestroyed(id) then
			return
		end
		local range = CppLogic.EntityType.Settler.GetAbilityDataFindRes(Logic.GetEntityType(id))
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range)

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_AbilityButton(tech, tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityScoutFindResources))
end

---@param tech number
---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilityTorch(tech, tt, key)
	local id = GUI.GetSelectedEntity()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt.."_normal")
		if IsDestroyed(id) then
			return
		end
		local ty = CppLogic.EntityType.Settler.GetAbilityDataTorch(Logic.GetEntityType(id))
		local dur, range = CppLogic.EntityType.GetTorchData(ty)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/duration")..": "..dur.." sec @cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..range

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_AbilityButton(tech, tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityScoutTorches))
end

---@param tech number
---@param tt string
---@param key string
function AdvancedUI.GUITooltip_AbilitySabotage(tech, tt, key)
	local id = GUI.GetSelectedEntity()
	if AdvancedUI.ShowExtendedInfo() then
		local txt = AdvancedUI.ExtractTitle(tt.."_normal")
		if IsDestroyed(id) then
			return
		end
		local arm, disarm, ty = CppLogic.EntityType.Settler.GetAbilityDataSabotage(Logic.GetEntityType(id))
		local dmg, perc, dur, range = CppLogic.EntityType.GetKegData(ty)
		txt = txt..XGUIEng.GetStringTableText("AdvancedUI/duration")..": "..dur.." sec @cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/rang")..": "..AdvancedUI.FormatScm(range).."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/dmg")..": "..dmg.."@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/targetDmg")..perc.."%@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/fuseTime")..arm.." sec@cr|"
			..XGUIEng.GetStringTableText("AdvancedUI/defuseTime")..disarm.." sec"

		XGUIEng.SetText("TooltipBottomText", txt)
		AdvancedUI.SetTTShortcutKey(key)
	else
		GUITooltip_AbilityButton(tech, tt, key)
	end
	XGUIEng.SetText("TooltipBottomCosts", AdvancedUI.GetCooldownText(id, Abilities.AbilityPlaceKeg))
end

AdvancedUI.RangeMarker = {}

---@type AdvUIRangeMarker
AdvancedUI.RangeMarker.AutoAttack = {Range = 0}
---@type AdvUIRangeMarker
AdvancedUI.RangeMarker.AoE = {Range = 0}

---@class AdvUIRangeMarker
---@field Decal TerrainDecalAccess?
---@field Range number
---@field Models nil|LogicModel[]

---@param m AdvUIRangeMarker
---@param p Position
---@param r number
---@param coneOpen number?
---@param coneDir number?
function AdvancedUI.RangeMarker.Update(m, p, r, coneOpen, coneDir)
	if m.Range ~= r then
		if m.Decal then
			m.Decal:Destroy()
		end
		m.Decal = nil
	end
	if not AdvancedUI.RangeMarker.IsValidPosition(p) then
		return
	end
	if r > 1500 or coneOpen then
		if not m.Models then
			m.Models = {}
		end
		local min, max = nil, nil
		local i = 1
		if coneOpen then
			min = coneDir - coneOpen
			max = coneDir + coneOpen
		end
		local make = function(p)
			if not m.Models[i] then
				m.Models[i] = CppLogic.Logic.CreateFreeModel()
				m.Models[i]:SetModel(Models.XD_CoordinateEntity)
			end
			m.Models[i]:ResetTransform()
			m.Models[i]:Translate(p, nil, nil, nil, true)
			m.Models[i]:Rotate(p.r)
			i = i + 1
		end

		AdvancedUI.RangeMarker.CallFuncWithCirclePositions(p, r, 150, make, min, max)
		if coneOpen then
			local e = {}
			e.X, e.Y = AdvancedUI.RangeMarker.ModifyCirclePos(p, min or 0, r)
			e.r = min
			AdvancedUI.RangeMarker.CallFuncWithLinePositions(p, e, make, 150)
			e.X, e.Y = AdvancedUI.RangeMarker.ModifyCirclePos(p, max or 0, r)
			e.r = max
			AdvancedUI.RangeMarker.CallFuncWithLinePositions(p, e, make, 150)
		end
		while m.Models[i] do
			m.Models[i]:Clear()
			m.Models[i] = nil
			i = i + 1
		end
	else
		if not m.Decal then
			m.Decal = CppLogic.UI.CreateSelectionDecal("Selection_Building", p, r, r)
		else
			m.Decal:SetPos(p)
		end
		if m.Models then
			for _, e in ipairs(m.Models) do
				e:Clear()
			end
			m.Models = nil
		end
	end
end

---@param _pos Position
---@param angle number
---@param _range number
---@return number x
---@return number y
function AdvancedUI.RangeMarker.ModifyCirclePos(_pos, angle, _range)
	local nSin = math.sin(math.rad(angle))
	local nCos = math.cos(math.rad(angle))
	return _pos.X - nCos * _range, _pos.Y - nSin * _range
end

---@param _pos Position
---@param _range number
---@param _spacing number
---@param _func fun(p:PositionR)
---@param minAngle number?
---@param maxAngle number?
function AdvancedUI.RangeMarker.CallFuncWithCirclePositions(_pos, _range, _spacing, _func, minAngle, maxAngle)
	-- Determine angle step size
	if not minAngle then
		minAngle = 0
	end
	if not maxAngle then
		maxAngle = 360
	end
	local perimeter = 2 * _range * math.pi / 360 * (maxAngle - minAngle)
	local n = math.floor(perimeter / _spacing)
	local angleStep = (maxAngle - minAngle) / n

	-- Go!
	local p = {}
	for i = 0, (n - 1) do
		local angle = i * angleStep + minAngle
		p.X, p.Y = AdvancedUI.RangeMarker.ModifyCirclePos(_pos, angle, _range)
		p.r = angle
		if AdvancedUI.RangeMarker.IsValidPosition(p) then
			_func(p)
		end
	end
end

---@param _position Position
function AdvancedUI.RangeMarker.IsValidPosition(_position)
	if (type(_position) == "table") then
		if (type(_position.X) == "number") and (type(_position.Y) == "number") then
			local x, y = Logic.WorldGetSize()
			if ((_position.X + 100 <= x) and (_position.X >= 0)) and ((_position.Y + 100 <= y) and (_position.Y >= 0)) then
				return true
			end
		end
	end
	return false
end

---@param a Position|PositionR
---@param b Position|PositionR
---@param func fun(p:Position|PositionR)
---@param periode number
function AdvancedUI.RangeMarker.CallFuncWithLinePositions(a, b, func, periode)
	local ax = a.X
	local ay = a.Y
	local bx = b.X
	local by = b.Y

	-- vector a->b
	local dx = bx - ax
	local dy = by - ay

	-- number of points
	local d = math.sqrt(dx * dx + dy * dy)
	local n = math.floor(d / periode + 0.5)

	-- "normalize"
	dx = dx / n
	dy = dy / n

	local p = {}
	if b.r then
		p.r = b.r
	end
	for i = 1, n do
		p.X, p.Y = ax + dx * i, ay + dy * i
		func(p)
	end
end

---@param a number
---@param b number
---@return number
function AdvancedUI.RangeMarker.AngleDifference(a, b)
	local c = a - b
	if c == 0 then
		return 0
	end
	if c < 0 then
		while c < -180 do
			c = c + 360
		end
		return c
	else
		while c > 180 do
			c = c - 360
		end
		return c
	end
end

---@param _Pos1 Position
---@param _Pos2 Position
---@return number
function AdvancedUI.RangeMarker.GetAngleBetween(_Pos1, _Pos2)
	local delta_X = 0
	local delta_Y = 0
	local alpha = 0
	if type(_Pos1) == "string" or type(_Pos1) == "number" then
		_Pos1 = GetPosition(GetEntityId(_Pos1))
	end
	if type(_Pos2) == "string" or type(_Pos2) == "number" then
		_Pos2 = GetPosition(GetEntityId(_Pos2))
	end
	delta_X = _Pos1.X - _Pos2.X
	delta_Y = _Pos1.Y - _Pos2.Y
	if delta_X == 0 and delta_Y == 0 then -- Gleicher Punkt
		return 0
	end
	alpha = math.deg(math.asin(math.abs(delta_X) / (math.sqrt(__pow(delta_X, 2) + __pow(delta_Y, 2)))))
	if delta_X >= 0 and delta_Y > 0 then
		alpha = 270 - alpha
	elseif delta_X < 0 and delta_Y > 0 then
		alpha = 270 + alpha
	elseif delta_X < 0 and delta_Y <= 0 then
		alpha = 90 - alpha
	elseif delta_X >= 0 and delta_Y <= 0 then
		alpha = 90 + alpha
	end
	return alpha
end

---@param m AdvUIRangeMarker
function AdvancedUI.RangeMarker.Clear(m)
	if m.Decal then
		m.Decal:Destroy()
	end
	m.Decal = nil
	if m.Models then
		for _, e in ipairs(m.Models) do
			e:Clear()
		end
		m.Models = nil
	end
end

---@type table<string, fun(p:Position,tp:Position,id:number):number?,number?,number?>
AdvancedUI.RangeMarker.StateMapping = {}
function AdvancedUI.RangeMarker.StateMapping.SnipeCommand(p, tp, id)
	local _, r = CppLogic.EntityType.Settler.GetAbilityDataSniper(Logic.GetEntityType(id))
	return r
end

function AdvancedUI.RangeMarker.StateMapping.ShurikenCommand(p, tp, id)
	local _, _, _, r, a = CppLogic.EntityType.Settler.GetAbilityDataShuriken(Logic.GetEntityType(id))
	return r, nil, a
end

function AdvancedUI.RangeMarker.StateMapping.PlaceBombCommand(p, tp, id)
	local _, _, r = CppLogic.EntityType.GetBombData(Entities.XD_Bomb1)
	return nil, r
end

function AdvancedUI.RangeMarker.StateMapping.ConvertSettlerCommand(p, tp, id)
	local s, m = CppLogic.EntityType.Settler.GetAbilityDataConvertSettler(Logic.GetEntityType(id))
	tp.X, tp.Y = p.X, p.Y
	return s, m
end

function AdvancedUI.RangeMarker.StateMapping.PlaceCannon(p, tp, id)
	local _, t = CppLogic.UI.GetPlaceBuildingUCat()
	if t == Entities.PU_Hero2_Cannon1 then
		local a = CppLogic.EntityType.GetAutoAttackRange(Entities.PU_Hero2_Cannon1)
		if a > 0 then
			return nil, a
		end
	elseif t == Entities.PU_Hero3_TrapCannon then
		local _, _, a = CppLogic.EntityType.GetAutoAttackRange(Entities.PU_Hero3_TrapCannon)
		if a > 0 then
			return nil, a
		end
	end
end

function AdvancedUI.RangeMarker.StateMapping.SendHawkCommand(p, tp, id)
	local r = CppLogic.EntityType.Settler.GetAbilityDataHawk(Logic.GetEntityType(id))
	local a = Logic.GetEntityExplorationRange(CppLogic.Entity.Settler.GetHawkOfHero(id))
	return r, a
end

function AdvancedUI.RangeMarker.StateMapping.ScoutBinocularsCommand(p, tp, id)
	local _, num, spac = CppLogic.EntityType.Settler.GetAbilityDataBinocular(Logic.GetEntityType(id))
	return num * spac
end

function AdvancedUI.RangeMarker.StateMapping.PlaceTorch(p, tp, id)
	local ty = CppLogic.EntityType.Settler.GetAbilityDataTorch(Logic.GetEntityType(id))
	local dur, range = CppLogic.EntityType.GetTorchData(ty)
	return nil, range * 100
end

function AdvancedUI.RangeMarker.StateMapping.PlaceKegCommand(p, tp, id)
	local _, _, ty = CppLogic.EntityType.Settler.GetAbilityDataSabotage(Logic.GetEntityType(id))
	local dmg, perc, del, range = CppLogic.EntityType.GetKegData(ty)
	return nil, range
end

---@type table<string, fun(p:Position,tp:Position,id:number):number?,number?>
AdvancedUI.RangeMarker.WidgetMapping = {}
function AdvancedUI.RangeMarker.WidgetMapping.Hero1_ProtectUnits(p, tp, id)
	local r = CppLogic.EntityType.Settler.GetAbilityDataFear(Logic.GetEntityType(id))
	return r
end

AdvancedUI.RangeMarker.WidgetMapping.Hero7_InflictFear = AdvancedUI.RangeMarker.WidgetMapping.Hero1_ProtectUnits
AdvancedUI.RangeMarker.WidgetMapping.Hero11_FireworksFear = AdvancedUI.RangeMarker.WidgetMapping.Hero1_ProtectUnits
function AdvancedUI.RangeMarker.WidgetMapping.Hero4_CircularAttack(p, tp, id)
	local _, _, r = CppLogic.EntityType.Settler.GetAbilityDataCircularAttack(Logic.GetEntityType(id))
	return r
end

AdvancedUI.RangeMarker.WidgetMapping.Hero8_Poison = AdvancedUI.RangeMarker.WidgetMapping.Hero4_CircularAttack
AdvancedUI.RangeMarker.WidgetMapping.Hero12_PoisonRange = AdvancedUI.RangeMarker.WidgetMapping.Hero4_CircularAttack
function AdvancedUI.RangeMarker.WidgetMapping.Hero4_AuraOfWar(p, tp, id)
	local _, _, _, r = CppLogic.EntityType.Settler.GetAbilityDataRangedEffect(Logic.GetEntityType(id))
	return r
end

AdvancedUI.RangeMarker.WidgetMapping.Hero3_Heal = AdvancedUI.RangeMarker.WidgetMapping.Hero4_AuraOfWar
AdvancedUI.RangeMarker.WidgetMapping.Hero6_Bless = AdvancedUI.RangeMarker.WidgetMapping.Hero4_AuraOfWar
AdvancedUI.RangeMarker.WidgetMapping.Hero7_Madness = AdvancedUI.RangeMarker.WidgetMapping.Hero4_AuraOfWar
AdvancedUI.RangeMarker.WidgetMapping.Hero8_MoraleDamage = AdvancedUI.RangeMarker.WidgetMapping.Hero4_AuraOfWar
AdvancedUI.RangeMarker.WidgetMapping.Hero9_Berserk = AdvancedUI.RangeMarker.WidgetMapping.Hero4_AuraOfWar
AdvancedUI.RangeMarker.WidgetMapping.Hero10_LongRangeAura = AdvancedUI.RangeMarker.WidgetMapping.Hero4_AuraOfWar
function AdvancedUI.RangeMarker.WidgetMapping.Hero11_FireworksMotivate(p, tp, id)
	local r = CppLogic.EntityType.Settler.GetAbilityDataMotivate(Logic.GetEntityType(id))
	return r
end

function AdvancedUI.RangeMarker.WidgetMapping.Scout_FindResources(p, tp, id)
	local r = CppLogic.EntityType.Settler.GetAbilityDataFindRes(Logic.GetEntityType(id))
	return r
end

function AdvancedUI.RangeMarker.Show()
	local id = GUI.GetSelectedEntity()
	local is_top = false
	if IsValid(id) then
		local top = Logic.GetFoundationTop(id)
		if IsValid(top) then
			id = top
			is_top = true
		end
	end
	if IsDestroyed(id) or not (Logic.IsLeader(id) == 1 or is_top) then
		AdvancedUI.RangeMarker.Clear(AdvancedUI.RangeMarker.AutoAttack)
		AdvancedUI.RangeMarker.Clear(AdvancedUI.RangeMarker.AoE)
		return
	end

	local autoattack, aoe, coneOpen = nil, nil, nil
	local p = GetPosition(id)
	local tx, ty = GUI.Debug_GetMapPositionUnderMouse()
	local guiState = GUI.GetCurrentStateName()
	local t = {X = tx, Y = ty}

	if AdvancedUI.RangeMarker.StateMapping[guiState] then
		autoattack, aoe, coneOpen = AdvancedUI.RangeMarker.StateMapping[guiState](p, t, id)
	else
		local x, y = GUI.GetMousePosition()
		local dx, dy = GUI.GetScreenSize()
		x = x / dx * 1024
		y = y / dy * 768
		local wid = CppLogic.UI.GetWidgetAtPosition("root", x, y)
		local done = false
		if wid ~= 0 then
			local widn = CppLogic.UI.GetWidgetName(wid)
			if AdvancedUI.RangeMarker.WidgetMapping[widn] then
				autoattack, aoe = AdvancedUI.RangeMarker.WidgetMapping[widn](p, t, id)
				done = true
			end
		end
		if not done then
			if Logic.IsEntityInCategory(id, EntityCategories.Melee) == 0 then
				autoattack = CppLogic.Entity.GetAutoAttackMaxRange(id)
			end
			local _, _, a = CppLogic.EntityType.GetAutoAttackRange(Logic.GetEntityType(id))
			if a > 0 then
				aoe = a
			end
		end
	end

	if autoattack and coneOpen then
		AdvancedUI.RangeMarker.Update(AdvancedUI.RangeMarker.AutoAttack, p, autoattack, coneOpen, AdvancedUI.RangeMarker.GetAngleBetween(t, p))
	elseif autoattack then
		AdvancedUI.RangeMarker.Update(AdvancedUI.RangeMarker.AutoAttack, p, autoattack)
	else
		AdvancedUI.RangeMarker.Clear(AdvancedUI.RangeMarker.AutoAttack)
	end
	if aoe then
		AdvancedUI.RangeMarker.Update(AdvancedUI.RangeMarker.AoE, t, aoe)
	else
		AdvancedUI.RangeMarker.Clear(AdvancedUI.RangeMarker.AoE)
	end
end

---@enum AdvancedUIProdEntryType
AdvancedUI.ProdQueueEntryType = {
	Tech = 1,
	Construct = 2,
	Upgrade = 3,
	Train = 4,
	Cannon = 5,
	Serf = 6,
}

---@class AdvancedUIProdEntry
---@field Player number
---@field Material number|string|fun(w:number)
---@field Progress fun(e:AdvancedUIProdEntry):number,number
---@field Tooltip string
---@field Select number[]
---@field SelectCurrent number?
---@field Id number
---@field Type AdvancedUIProdEntryType
---@field Upgrade number

---@type CPPLAutoScroll<AdvancedUIProdEntry>
AdvancedUI.ProdQueueScroll = AutoScroll.Init("ProductionQueueScroll", nil, nil, nil, true)

function AdvancedUI.ProdQueueUpdateButton()
	local w = XGUIEng.GetCurrentWidgetID()
	local e = AdvancedUI.ProdQueueScroll:GetElementOf(w, 1)
	if not e then
		return
	end
	if type(e.Material) == "function" then
		e.Material(w)
	else
		---@diagnostic disable-next-line: param-type-mismatch
		XGUIEng.TransferMaterials(e.Material, w)
	end
end

function AdvancedUI.ProdQueueTooltipButton()
	local w = XGUIEng.GetCurrentWidgetID()
	local e = AdvancedUI.ProdQueueScroll:GetElementOf(w, 1)
	if not e then
		return
	end
	XGUIEng.SetText("TooltipBottomText", e.Tooltip)
	XGUIEng.SetText("TooltipBottomShortCut", "")
	XGUIEng.SetText("TooltipBottomCosts", "")
end

function AdvancedUI.ProdQueueActionButton()
	local w = XGUIEng.GetCurrentWidgetID()
	local e = AdvancedUI.ProdQueueScroll:GetElementOf(w, 1)
	if not e then
		return
	end
	if not e.SelectCurrent then
		e.SelectCurrent = 1
	else
		e.SelectCurrent = math.mod(e.SelectCurrent, table.getn(e.Select)) + 1
	end
	local id = e.Select[e.SelectCurrent]
	local p = GetPosition(id)
	Camera.ScrollSetLookAt(p.X, p.Y)
	GUI.SetSelectedEntity(id)
end

function AdvancedUI.ProdQueueUpdateBar()
	local w = XGUIEng.GetCurrentWidgetID()
	local e = AdvancedUI.ProdQueueScroll:GetElementOf(w, 1)
	if not e then
		return
	end
	local r, g, b = GUI.GetPlayerColor(e.Player)
	XGUIEng.SetMaterialColor(w, 0, r, g, b, 255)
	XGUIEng.SetProgressBarValues(w, e:Progress())
end

function AdvancedUI.ProdQueueUpdateAmount()
	local w = XGUIEng.GetCurrentWidgetID()
	local e = AdvancedUI.ProdQueueScroll:GetElementOf(w, 1)
	if not e then
		return
	end
	local n = table.getn(e.Select)
	local txt = n > 1 and tostring(n) or ""
	XGUIEng.SetText(w, txt)

	local up = e.Upgrade
	if up == 1 then
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 0, 0, 0.25, 0.25, 0.25)
		XGUIEng.SetMaterialTexture(w, 0, "data\\graphics\\textures\\gui\\upgrade.png")
		XGUIEng.SetMaterialColor(w, 0, 255, 255, 255, 255)
	elseif up == 2 then
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 0, 0, 0.5, 0.25, 0.25)
		XGUIEng.SetMaterialTexture(w, 0, "data\\graphics\\textures\\gui\\upgrade.png")
		XGUIEng.SetMaterialColor(w, 0, 255, 255, 255, 255)
	elseif up == 3 then
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 0, 0, 0.75, 0.25, 0.25)
		XGUIEng.SetMaterialTexture(w, 0, "data\\graphics\\textures\\gui\\upgrade.png")
		XGUIEng.SetMaterialColor(w, 0, 255, 255, 255, 255)
	else
		XGUIEng.SetMaterialColor(w, 0, 255, 255, 255, 0)
	end
end

---@param p nil|AdvancedUIProdEntry[]
function AdvancedUI.ProdQueueReInit(p)
	if XGUIEng.IsWidgetExisting("ProductionQueueScroll") == 0 then
		return
	end
	if not p then
		p = AdvancedUI.ProdQueueScroll.Over
	end
	AdvancedUI.ProdQueueScroll:SetDataToScrollOver(p)
end

---@param e AdvancedUIProdEntry
function AdvancedUI.ProdQueueInsert(e)
	table.insert(AdvancedUI.ProdQueueScroll.Over, e)
	AdvancedUI.ProdQueueReInit()
end

---@param p fun(e:AdvancedUIProdEntry):boolean
---@return AdvancedUIProdEntry?
function AdvancedUI.ProdQueueTryFind(p)
	for _, e in ipairs(AdvancedUI.ProdQueueScroll.Over) do
		if p(e) then
			return e
		end
	end
	return nil
end

---@param p fun(e:AdvancedUIProdEntry):boolean
function AdvancedUI.ProdQueueRemove(p)
	for k = table.getn(AdvancedUI.ProdQueueScroll.Over), 1, -1 do
		local v = AdvancedUI.ProdQueueScroll.Over[k]
		if p(v) then
			table.remove(AdvancedUI.ProdQueueScroll.Over, k)
		end
	end
	AdvancedUI.ProdQueueReInit()
end

---@param id number
function AdvancedUI.ProdQueueRemoveId(id)
	for k = table.getn(AdvancedUI.ProdQueueScroll.Over), 1, -1 do
		---@type AdvancedUIProdEntry
		local v = AdvancedUI.ProdQueueScroll.Over[k]
		for i = table.getn(v.Select), 1, -1 do
			if v.Select[i] == id then
				table.remove(v.Select, i)
			end
		end
		if not v.Select[1] then
			table.remove(AdvancedUI.ProdQueueScroll.Over, k)
		end
	end
	AdvancedUI.ProdQueueReInit()
end

---@param p number
---@return boolean
function AdvancedUI.ProdQueueForPlayer(p)
	return p == GUI.GetPlayerID()
end

---@param tech number
---@param p number
---@param ent number
---@return AdvancedUIProdEntry
function AdvancedUI.MakeResearchEntry(tech, p, ent)
	return {
		Material = gvGUI_TechnologyButtonIDArray[tech],
		Player = p,
		Progress = function(e)
			return Logic.GetTechnologyProgress(e.Player, e.Id), 100
		end,
		Id = tech,
		Select = {ent},
		Tooltip = AdvancedUI.GetName(tech, Technologies),
		Type = AdvancedUI.ProdQueueEntryType.Tech,
		Upgrade = 0,
	}
end

function AdvancedUI.OnResearchStart()
	local p = Event.GetPlayerID()
	if not AdvancedUI.ProdQueueForPlayer(p) then
		return
	end
	local tech = Event.GetTechnologyType()
	local ent = Event.GetEntityID()
	AdvancedUI.ProdQueueInsert(AdvancedUI.MakeResearchEntry(tech, p, ent))
end

function AdvancedUI.OnResearchDone()
	local p = Event.GetPlayerID()
	local tech = Event.GetTechnologyType()
	AdvancedUI.ProdQueueRemove(function(e)
		return e.Player == p and e.Id == tech and e.Type == AdvancedUI.ProdQueueEntryType.Tech
	end)
end

---@type table<number, string|fun(w:number)>
AdvancedUI.EntityButtons = {
	[Entities.PB_Residence1] = "Build_Residence",
	[Entities.PB_Farm1] = "Build_Farm",
	[Entities.PB_ClayMine1] = "Build_Mine",
	[Entities.PB_StoneMine1] = "Build_Mine",
	[Entities.PB_IronMine1] = "Build_Mine",
	[Entities.PB_SulfurMine1] = "Build_Mine",
	[Entities.PB_VillageCenter1] = "Build_Village",
	[Entities.PB_University1] = "Build_University",
	[Entities.PB_Monastery1] = "Build_Monastery",
	[Entities.PB_Market1] = "Build_Market",
	[Entities.PB_Brickworks1] = "Build_Brickworks",
	[Entities.PB_Sawmill1] = "Build_Sawmill",
	[Entities.PB_Blacksmith1] = "Build_Blacksmith",
	[Entities.PB_Alchemist1] = "Build_Alchemist",
	[Entities.PB_StoneMason1] = "Build_Stonemason",
	[Entities.PB_Bank1] = "Build_Bank",
	[Entities.PB_WeatherTower1] = "Build_Weathermachine",
	[Entities.PB_PowerPlant1] = "Build_PowerPlant",
	[Entities.PB_Barracks1] = "Build_Barracks",
	[Entities.PB_Archery1] = "Build_Archery",
	[Entities.PB_Stable1] = "Build_Stables",
	[Entities.PB_Foundry1] = "Build_Foundry",
	[Entities.PB_Tower1] = "Build_Tower",
	[Entities.PB_Headquarters1] = function(w)
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 0, 0, 0.5, 0.25, 0.5)
		XGUIEng.SetMaterialTexture(w, 0, "data\\graphics\\textures\\gui\\build_headquarters.png")
		XGUIEng.SetMaterialColor(w, 0, 255, 255, 255, 255)
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 1, 0.25, 0.5, 0.25, 0.5)
		XGUIEng.SetMaterialTexture(w, 1, "data\\graphics\\textures\\gui\\build_headquarters.png")
		XGUIEng.SetMaterialColor(w, 1, 255, 255, 255, 255)
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 2, 0.5, 0.5, 0.25, 0.5)
		XGUIEng.SetMaterialTexture(w, 2, "data\\graphics\\textures\\gui\\build_headquarters.png")
		XGUIEng.SetMaterialColor(w, 2, 255, 255, 255, 255)
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 3, 0, 0.5, 0.25, 0.5)
		XGUIEng.SetMaterialTexture(w, 3, "data\\graphics\\textures\\gui\\build_headquarters.png")
		XGUIEng.SetMaterialColor(w, 3, 100, 100, 100, 150)
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 4, 0.75, 0.5, 0.25, 0.5)
		XGUIEng.SetMaterialTexture(w, 4, "data\\graphics\\textures\\gui\\build_headquarters.png")
		XGUIEng.SetMaterialColor(w, 4, 255, 255, 255, 255)
		CppLogic.UI.WidgetMaterialSetTextureCoordinates(w, 10, 0, 0, 0.25, 0.25)
		XGUIEng.SetMaterialColor(w, 10, 255, 255, 255, 0)
	end,
	[Entities.PB_Beautification01] = "Build_Beautification01",
	[Entities.PB_Beautification02] = "Build_Beautification02",
	[Entities.PB_Beautification03] = "Build_Beautification03",
	[Entities.PB_Beautification04] = "Build_Beautification04",
	[Entities.PB_Beautification05] = "Build_Beautification05",
	[Entities.PB_Beautification06] = "Build_Beautification06",
	[Entities.PB_Beautification07] = "Build_Beautification07",
	[Entities.PB_Beautification08] = "Build_Beautification08",
	[Entities.PB_Beautification09] = "Build_Beautification09",
	[Entities.PB_Beautification10] = "Build_Beautification10",
	[Entities.PB_Beautification11] = "Build_Beautification11",
	[Entities.PB_Beautification12] = "Build_Beautification12",
}

---@type table<number, string|fun(w:number)>
AdvancedUI.TrainingButtons = {
	[UpgradeCategories.LeaderSword] = "Buy_LeaderSword",
	[UpgradeCategories.LeaderPoleArm] = "Buy_LeaderSpear",
	[UpgradeCategories.LeaderBow] = "Buy_LeaderBow",
	[UpgradeCategories.LeaderRifle] = "Buy_LeaderRifle",
	[UpgradeCategories.LeaderCavalry] = "Buy_LeaderCavalryLight",
	[UpgradeCategories.LeaderHeavyCavalry] = "Buy_LeaderCavalryHeavy",
}

---@type table<number, string|fun(w:number)>
AdvancedUI.CannonButtons = {
	[Entities.PV_Cannon1] = "Buy_Cannon1",
	[Entities.PV_Cannon2] = "Buy_Cannon2",
	[Entities.PV_Cannon3] = "Buy_Cannon3",
	[Entities.PV_Cannon4] = "Buy_Cannon4",
}

if Entities.PB_GunsmithWorkshop1 then
	AdvancedUI.EntityButtons[Entities.PB_GunsmithWorkshop1] = "Build_GunsmithWorkshop"
	AdvancedUI.EntityButtons[Entities.PB_Tavern1] = "Build_Tavern"
	AdvancedUI.EntityButtons[Entities.PB_MasterBuilderWorkshop] = "Build_MasterBuilderWorkshop"

	AdvancedUI.TrainingButtons[UpgradeCategories.Scout] = "Buy_Scout"
	AdvancedUI.TrainingButtons[UpgradeCategories.Thief] = "Buy_Thief"
end

---@param ty number
---@param pl number
---@param id number
---@return AdvancedUIProdEntry
function AdvancedUI.MakeConstructionEntry(ty, pl, id)
	return {
		Material = AdvancedUI.EntityButtons[ty],
		Player = pl,
		Progress = function(e)
			local h = 0
			for _, id in ipairs(e.Select) do
				local c = CppLogic.Entity.Building.GetHeight(id)
				if c > h then
					h = c
				end
			end
			return h * 100, 100
		end,
		Select = {id},
		Tooltip = AdvancedUI.GetName(ty, Entities),
		Type = AdvancedUI.ProdQueueEntryType.Construct,
		Id = ty,
		Upgrade = 0,
	}
end

function AdvancedUI.OnEntityCreated()
	local id = Event.GetEntityID()
	local pl = Logic.EntityGetPlayer(id)
	if not AdvancedUI.ProdQueueForPlayer(pl) then
		return
	end
	if Logic.IsBuilding(id) == 1 and Logic.IsConstructionComplete(id) == 0 then
		local ty = Logic.GetEntityType(id)
		if not AdvancedUI.EntityButtons[ty] then
			return
		end

		local e = AdvancedUI.ProdQueueTryFind(function(e)
			return e.Type == AdvancedUI.ProdQueueEntryType.Construct and e.Player == pl and e.Id == ty
		end)
		if e then
			table.insert(e.Select, id)
		else
			AdvancedUI.ProdQueueInsert(AdvancedUI.MakeConstructionEntry(ty, pl, id))
		end
	end
end

function AdvancedUI.EventRemoveId()
	local id = Event.GetEntityID()
	AdvancedUI.ProdQueueRemoveId(id)
end

function AdvancedUI.EventRemoveId1()
	local id = Event.GetEntityID1()
	AdvancedUI.ProdQueueRemoveId(id)
end

function AdvancedUI.OnBuildingConstructionComplete(bid, pid)
	AdvancedUI.GameCallback_OnBuildingConstructionComplete(bid, pid)
	AdvancedUI.ProdQueueRemoveId(bid)
end

---@param id number
---@param pl number
---@param nextTy number
---@param ind number
---@param firstTy number
---@return AdvancedUIProdEntry
function AdvancedUI.MakeUpgradeEntry(id, pl, nextTy, ind, firstTy)
	return {
		Material = AdvancedUI.EntityButtons[firstTy],
		Player = pl,
		Progress = function(e)
			local m = Logic.GetTotalUpgradeTimeForBuilding(e.Select[1])
			local h = 0
			for _, id in ipairs(e.Select) do
				local c = Logic.GetRemainingUpgradeTimeForBuilding(id)
				if c > h then
					h = c
				end
			end
			return m - h, m
		end,
		Select = {id},
		Tooltip = AdvancedUI.GetName(nextTy, Entities),
		Id = nextTy,
		Type = AdvancedUI.ProdQueueEntryType.Upgrade,
		Upgrade = ind,
	}
end

function AdvancedUI.OnUpgradeStarted()
	local id = Event.GetEntityID()
	local pl = Logic.EntityGetPlayer(id)
	if not AdvancedUI.ProdQueueForPlayer(pl) then
		return
	end
	local ty = Logic.GetEntityType(id)
	local nextTy = nil
	local ucatid = Logic.GetUpgradeCategoryByBuildingType(ty)
	if ucatid == 0 then
		return
	end
	local ucat = {Logic.GetBuildingTypesInUpgradeCategory(ucatid)}
	if not AdvancedUI.EntityButtons[ucat[2]] then
		return
	end
	local ind = 0
	for i = 2, ucat[1] do
		if ucat[i] == ty then
			nextTy = ucat[i + 1]
			ind = i - 1
			break
		end
	end
	if not nextTy or not AdvancedUI.EntityButtons[ucat[2]] then
		return
	end

	local e = AdvancedUI.ProdQueueTryFind(function(e)
		return e.Type == AdvancedUI.ProdQueueEntryType.Upgrade and e.Player == pl and e.Id == nextTy
	end)
	if e then
		table.insert(e.Select, id)
	else
		AdvancedUI.ProdQueueInsert(AdvancedUI.MakeUpgradeEntry(id, pl, nextTy, ind, ucat[2]))
	end
end

---@param ucat number
---@param pl number
---@param id number
---@param ty number
---@return AdvancedUIProdEntry
function AdvancedUI.MakeTrainingEntry(ucat, pl, id, ty)
	return {
		Material = AdvancedUI.TrainingButtons[ucat],
		Player = pl,
		Progress = function(e)
			local h = 0
			for _, id in ipairs(e.Select) do
				local c, t = CppLogic.Entity.Settler.GetTrainingProgress(id)
				c = c / t
				if c > h then
					h = c
				end
			end
			return h * 100, 100
		end,
		Select = {id},
		Tooltip = AdvancedUI.GetName(ty, Entities),
		Id = ucat,
		Type = AdvancedUI.ProdQueueEntryType.Train,
		Upgrade = 0,
	}
end

function AdvancedUI.OnTrainingStart()
	local id = Event.GetEntityID2()
	local ty = Logic.GetEntityType(id)
	local ucat = CppLogic.EntityType.Settler.GetUpgradeCategory(ty)
	local pl = Logic.EntityGetPlayer(id)
	if not AdvancedUI.ProdQueueForPlayer(pl) then
		return
	end
	if not AdvancedUI.TrainingButtons[ucat] then
		return
	end
	local e = AdvancedUI.ProdQueueTryFind(function(e)
		return e.Type == AdvancedUI.ProdQueueEntryType.Train and e.Player == pl and e.Id == ucat
	end)
	if e then
		table.insert(e.Select, id)
	else
		AdvancedUI.ProdQueueInsert(AdvancedUI.MakeTrainingEntry(ucat, pl, id, ty))
	end
end

---@param ct number
---@param pl number
---@param id number
---@return AdvancedUIProdEntry
function AdvancedUI.MakeCannonEntry(ct, pl, id)
	return {
		Material = AdvancedUI.CannonButtons[ct],
		Player = pl,
		Progress = function(e)
			local h = 0
			for _, id in ipairs(e.Select) do
				local c = Logic.GetCannonProgress(id)
				if c > h then
					h = c
				end
			end
			return h, 100
		end,
		Select = {id},
		Tooltip = AdvancedUI.GetName(ct, Entities),
		Id = ct,
		Type = AdvancedUI.ProdQueueEntryType.Cannon,
		Upgrade = 0,
	}
end

function AdvancedUI.OnCannonStart()
	local id = Event.GetEntityID()
	local pl = Logic.EntityGetPlayer(id)
	if not AdvancedUI.ProdQueueForPlayer(pl) then
		return
	end
	local ct = CppLogic.Entity.Building.FoundryGetCannonTypeInConstruction(id)
	if not AdvancedUI.CannonButtons[ct] then
		return
	end
	local e = AdvancedUI.ProdQueueTryFind(function(e)
		return e.Type == AdvancedUI.ProdQueueEntryType.Cannon and e.Player == pl and e.Id == ct
	end)
	if e then
		table.insert(e.Select, id)
	else
		AdvancedUI.ProdQueueInsert(AdvancedUI.MakeCannonEntry(ct, pl, id))
	end
end

function AdvancedUI.OnCannonConstructionComplete(build, any)
	AdvancedUI.GameCallback_OnCannonConstructionCompleteOrig(build, any)
	AdvancedUI.ProdQueueRemoveId(build)
end

---@param pl number
---@param id number
---@param ty number
---@return AdvancedUIProdEntry
function AdvancedUI.MakeSerfEntry(pl, id, ty)
	return {
		Material = "Buy_Serf",
		Player = pl,
		Progress = function(e)
			local h = 0
			for _, id in ipairs(e.Select) do
				local c, t = CppLogic.Entity.Settler.GetTrainingProgress(id)
				c = c / t
				if c > h then
					h = c
				end
			end
			return h * 100, 100
		end,
		Select = {id},
		Tooltip = AdvancedUI.GetName(ty, Entities),
		Id = ty,
		Type = AdvancedUI.ProdQueueEntryType.Serf,
		Upgrade = 0,
	}
end

function AdvancedUI.OnBuySerf()
	local id = Event.GetEntityID2()
	local pl = Logic.EntityGetPlayer(id)
	if not AdvancedUI.ProdQueueForPlayer(pl) then
		return
	end
	local ty = Logic.GetEntityType(id)
	local e = AdvancedUI.ProdQueueTryFind(function(e)
		return e.Type == AdvancedUI.ProdQueueEntryType.Serf and e.Player == pl and e.Id == ty
	end)
	if e then
		table.insert(e.Select, id)
	else
		AdvancedUI.ProdQueueInsert(AdvancedUI.MakeSerfEntry(pl, id, ty))
	end
end

function AdvancedUI.ClearLeftSerfs()
	local rem = false
	for k = table.getn(AdvancedUI.ProdQueueScroll.Over), 1, -1 do
		---@type AdvancedUIProdEntry
		local v = AdvancedUI.ProdQueueScroll.Over[k]
		if v.Type == AdvancedUI.ProdQueueEntryType.Serf then
			for i = table.getn(v.Select), 1, -1 do
				local id = v.Select[i]
				local e, l = CppLogic.Entity.Settler.GetEnteredBuilding(id)
				if e == 0 and l == 0 then
					table.remove(v.Select, i)
				end
			end
			if not v.Select[1] then
				table.remove(AdvancedUI.ProdQueueScroll.Over, k)
				rem = true
			end
		end
	end
	if rem then
		AdvancedUI.ProdQueueReInit()
	end
end

function AdvancedUI.RebuildProductionQueue()
	---@type AdvancedUIProdEntry[]
	local d = {}
	---@type AdvancedUIProdEntry?
	local serfs = nil
	---@type table<number, AdvancedUIProdEntry>
	local construct = {}
	---@type table<number, AdvancedUIProdEntry>
	local upgrade = {}
	---@type table<number, AdvancedUIProdEntry>
	local recruit = {}
	---@type table<number, AdvancedUIProdEntry>
	local cannon = {}
	for id in CppLogic.Entity.EntityIterator(CppLogic.Entity.Predicates.IsCombatRelevant()) do
		local pl = Logic.EntityGetPlayer(id)
		if AdvancedUI.ProdQueueForPlayer(pl) then
			local ty = Logic.GetEntityType(id)
			if Logic.IsBuilding(id) == 1 and not CppLogic.Entity.Building.IsConstructionSite(id) then
				if Logic.IsConstructionComplete(id) == 0 then
					if AdvancedUI.EntityButtons[ty] then
						if construct[ty] then
							table.insert(construct[ty], id)
						else
							local e = AdvancedUI.MakeConstructionEntry(ty, pl, id)
							table.insert(d, e)
							construct[ty] = e.Select
						end
					end
				elseif Logic.GetTechnologyResearchedAtBuilding(id) ~= 0 then
					local t = Logic.GetTechnologyResearchedAtBuilding(id)
					local e = AdvancedUI.MakeResearchEntry(t, pl, id)
					table.insert(d, e)
				elseif Logic.GetRemainingUpgradeTimeForBuilding(id) < Logic.GetTotalUpgradeTimeForBuilding(id) then
					local nextTy = nil
					local ucatid = Logic.GetUpgradeCategoryByBuildingType(ty)
					if ucatid ~= 0 then
						local ucat = {Logic.GetBuildingTypesInUpgradeCategory(ucatid)}
						if AdvancedUI.EntityButtons[ucat[2]] then
							local ind = 0
							for i = 2, ucat[1] do
								if ucat[i] == ty then
									nextTy = ucat[i + 1]
									ind = i - 1
									break
								end
							end
							if nextTy then
								if upgrade[ty] then
									table.insert(upgrade[ty], id)
								else
									local e = AdvancedUI.MakeUpgradeEntry(id, pl, nextTy, ind, ucat[2])
									table.insert(d, e)
									upgrade[ty] = e.Select
								end
							end
						end
					end
				elseif ty == Entities.PB_Foundry1 or ty == Entities.PB_Foundry2 then
					local ct = CppLogic.Entity.Building.FoundryGetCannonTypeInConstruction(id)
					if ct and AdvancedUI.CannonButtons[ct] then
						if cannon[ct] then
							table.insert(cannon[ct], id)
						else
							local e = AdvancedUI.MakeCannonEntry(ct, pl, id)
							table.insert(d, e)
							cannon[ct] = e.Select
						end
					end
				end
			elseif Logic.IsSerf(id) == 1 then
				local en, le = CppLogic.Entity.Settler.GetEnteredBuilding(id)
				if en ~= 0 or le ~= 0 then
					if serfs then
						table.insert(serfs, id)
					else
						local e = AdvancedUI.MakeSerfEntry(pl, id, Entities.PU_Serf)
						table.insert(d, e)
						serfs = e.Select
					end
				end
			elseif Logic.IsLeader(id) == 1 and Logic.LeaderGetBarrack(id) ~= 0 then
				local ucat = CppLogic.EntityType.Settler.GetUpgradeCategory(ty)
				if recruit[ucat] then
					table.insert(recruit[ucat], id)
				else
					local e = AdvancedUI.MakeTrainingEntry(ucat, pl, id, ty)
					table.insert(d, e)
					recruit[ucat] = e.Select
				end
			end
		end
	end
	AdvancedUI.ProdQueueReInit(d)
end

function AdvancedUI.InitStatWidgets()
	-- manual func overrides
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsHealth_Tooltip", function() AdvancedUI.GUITooltip_DetailsHealthBar() end)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsArmor_Tooltip", function() AdvancedUI.GUITooltip_Armor() end)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsDamage_Tooltip", function() AdvancedUI.GUITooltip_Damage() end)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsDamage_Amount", function() AdvancedUI.GUIUpdate_Damage() end)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsExperience_Tooltip", function() AdvancedUI.GUITooltip_Experience() end)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsArmor_Amount", function() AdvancedUI.GUIUpdate_Armor() end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero1_SendHawk", function() AdvancedUI.GUITooltip_AbilityHawk("MenuHero1/command_sendhawk", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero1_ProtectUnits", function() AdvancedUI.GUITooltip_AbilityFear("MenuHero1/command_protectunits", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero2_PlaceBomb", function() AdvancedUI.GUITooltip_AbilityBomb("MenuHero2/command_bomb", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero2_BuildCannon",
										  function() AdvancedUI.GUITooltip_AbilityPlaceCannon("MenuHero2/command_buildcannon", "KeyBindings/HeroAbility2", Entities.PU_Hero2_Cannon1) end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero3_BuildTrap",
										  function()
											  AdvancedUI.GUITooltip_AbilityPlaceCannon("MenuHero3/command_buildTrap", "KeyBindings/HeroAbility1", Entities
												  .PU_Hero3_TrapCannon)
										  end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero3_Heal", function() AdvancedUI.GUITooltip_AbilityRangedEffect("MenuHero3/command_heal", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero4_CircularAttack",
										  function() AdvancedUI.GUITooltip_AbilityCircularAttack("MenuHero4/command_circularattack", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero4_AuraOfWar", function() AdvancedUI.GUITooltip_AbilityRangedEffect("MenuHero4/command_auraofwar", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero5_Camouflage", function() AdvancedUI.GUITooltip_AbilityCamo("MenuHero5/command_camouflage", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero5_Summon", function() AdvancedUI.GUITooltip_AbilitySummon("MenuHero5/command_summon", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero6_Bless", function() AdvancedUI.GUITooltip_AbilityRangedEffect("MenuHero6/command_bless", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero6_ConvertSettler",
										  function() AdvancedUI.GUITooltip_AbilityConvert("MenuHero6/command_convertbuilding", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero7_InflictFear", function() AdvancedUI.GUITooltip_AbilityFear("MenuHero7/command_inflictFear", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero7_Madness", function() AdvancedUI.GUITooltip_AbilityRangedEffect("MenuHero7/command_madness", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero8_Poison", function() AdvancedUI.GUITooltip_AbilityCircularAttack("MenuHero8/command_poison", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero8_MoraleDamage",
										  function() AdvancedUI.GUITooltip_AbilityRangedEffect("MenuHero8/command_moraledamage", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero9_Berserk", function() AdvancedUI.GUITooltip_AbilityRangedEffect("MenuHero9/command_berserk", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero9_CallWolfs", function() AdvancedUI.GUITooltip_AbilitySummon("MenuHero9/command_callwolfs", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero10_SniperAttack", function() AdvancedUI.GUITooltip_AbilitySnipe("AOMenuHero10/command_sniperattack", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero10_LongRangeAura",
										  function() AdvancedUI.GUITooltip_AbilityRangedEffect("AOMenuHero10/command_longrangeaura", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero11_Shuriken", function() AdvancedUI.GUITooltip_AbilityShuriken("AOMenuHero11/command_Shuriken", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero11_FireworksFear", function() AdvancedUI.GUITooltip_AbilityFear("AOMenuHero11/command_FireworksFear", "KeyBindings/HeroAbility2") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero11_FireworksMotivate",
										  function() AdvancedUI.GUITooltip_AbilityMotivate("AOMenuHero11/command_fireworksmotivate", "KeyBindings/HeroAbility3") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero12_PoisonArrows",
										  function() AdvancedUI.GUITooltip_AbilityShuriken("AOMenuHero12/command_poisonarrows", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Hero12_PoisonRange",
										  function() AdvancedUI.GUITooltip_AbilityCircularAttack("AOMenuHero12/command_PoisonRange", "KeyBindings/HeroAbility2") end)

	CppLogic.UI.WidgetOverrideTooltipFunc("Scout_UseBinocular",
										  function() AdvancedUI.GUITooltip_AbilityBinoculars("AOMenuScout/command_usebinocular_normal", "KeyBindings/HeroAbility1") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Scout_FindResources",
										  function()
											  AdvancedUI.GUITooltip_AbilityFindRes(Technologies.T_ScoutFindResources, "AOMenuScout/command_findresources",
																				   "KeyBindings/HeroAbility2")
										  end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Scout_Torches",
										  function() AdvancedUI.GUITooltip_AbilityTorch(Technologies.T_ScoutTorches, "AOMenuScout/command_torches", "KeyBindings/HeroAbility3") end)
	CppLogic.UI.WidgetOverrideTooltipFunc("Thief_PlaceExplosives",
										  function()
											  AdvancedUI.GUITooltip_AbilitySabotage(Technologies.T_ThiefSabotage, "AOMenuThief/command_PlaceExplosives",
																					"KeyBindings/HeroAbility1")
										  end)

	-- correct existing widgets
	XGUIEng.SetWidgetPositionAndSize("Details_Generic", 454, 0, 77, 200)
	XGUIEng.SetWidgetPositionAndSize("DetailsArmor", 0, 116, 77, 20)
	XGUIEng.SetWidgetPositionAndSize("DetailsHealth", 8, 32, 69, 20)
	XGUIEng.SetWidgetPositionAndSize("DetailsDamage", 0, 131, 77, 20)
	XGUIEng.SetWidgetPositionAndSize("DetailsGroupStrength", 3, 52, 74, 33)
	XGUIEng.SetWidgetPositionAndSize("DetailsExperience", 0, 166, 77, 20)

	-- export
	assert(XGUIEng.GetWidgetID("DetailsSpeed") == 0, "DetailsSpeed already exists")
	assert(XGUIEng.GetWidgetID("DetailsSpeed_Tooltip") == 0, "DetailsSpeed_Tooltip already exists")
	assert(XGUIEng.GetWidgetID("DetailsSpeed_Amount") == 0, "DetailsSpeed_Amount already exists")
	assert(XGUIEng.GetWidgetID("DetailsSpeed_Icon") == 0, "DetailsSpeed_Icon already exists")
	assert(XGUIEng.GetWidgetID("DetailsRange") == 0, "DetailsRange already exists")
	assert(XGUIEng.GetWidgetID("DetailsRange_Tooltip") == 0, "DetailsRange_Tooltip already exists")
	assert(XGUIEng.GetWidgetID("DetailsRange_Amount") == 0, "DetailsRange_Amount already exists")
	assert(XGUIEng.GetWidgetID("DetailsRange_Icon") == 0, "DetailsRange_Icon already exists")
	assert(XGUIEng.GetWidgetID("DetailsExploration") == 0, "DetailsExploration already exists")
	assert(XGUIEng.GetWidgetID("DetailsExploration_Tooltip") == 0, "DetailsExploration_Tooltip already exists")
	assert(XGUIEng.GetWidgetID("DetailsExploration_Amount") == 0, "DetailsExploration_Amount already exists")
	assert(XGUIEng.GetWidgetID("DetailsExploration_Icon") == 0, "DetailsExploration_Icon already exists")
	assert(XGUIEng.GetWidgetID("DetailsResources") == 0, "DetailsResources already exists")
	assert(XGUIEng.GetWidgetID("DetailsResources_Tooltip") == 0, "DetailsResources_Tooltip already exists")
	assert(XGUIEng.GetWidgetID("DetailsResources_Amount") == 0, "DetailsResources_Amount already exists")
	assert(XGUIEng.GetWidgetID("DetailsResources_Icon") == 0, "DetailsResources_Icon already exists")
	assert(XGUIEng.GetWidgetID("DetailsMotivation") == 0, "DetailsMotivation already exists")
	assert(XGUIEng.GetWidgetID("DetailsMotivation_Tooltip") == 0, "DetailsMotivation_Tooltip already exists")
	assert(XGUIEng.GetWidgetID("DetailsMotivation_Amount") == 0, "DetailsMotivation_Amount already exists")
	assert(XGUIEng.GetWidgetID("DetailsMotivation_Icon") == 0, "DetailsMotivation_Icon already exists")
	assert(XGUIEng.GetWidgetID("DetailsWorktime") == 0, "DetailsWorktime already exists")
	assert(XGUIEng.GetWidgetID("DetailsWorktime_Tooltip") == 0, "DetailsWorktime_Tooltip already exists")
	assert(XGUIEng.GetWidgetID("DetailsWorktime_Amount") == 0, "DetailsWorktime_Amount already exists")
	assert(XGUIEng.GetWidgetID("DetailsWorktime_bar") == 0, "DetailsWorktime_bar already exists")
	assert(XGUIEng.GetWidgetID("DetailsWorktime_bar_bg") == 0, "DetailsWorktime_bar_bg already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("Details_Generic", "DetailsSpeed", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsSpeed", 0, 84, 77, 20)
	XGUIEng.ShowWidget("DetailsSpeed", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsSpeed", 0, false, false)
	CppLogic.UI.ContainerWidgetCreatePureTooltipWidgetChild("DetailsSpeed", "DetailsSpeed_Tooltip", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsSpeed_Tooltip", 0, 0, 77, 20)
	XGUIEng.ShowWidget("DetailsSpeed_Tooltip", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsSpeed_Tooltip", 20, false, false)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsSpeed_Tooltip", function() AdvancedUI.GUITooltip_Speed() end)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("DetailsSpeed", "DetailsSpeed_Amount", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsSpeed_Amount", 55, 0, 22, 20)
	XGUIEng.ShowWidget("DetailsSpeed_Amount", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsSpeed_Amount", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsSpeed_Amount", 0, 0, 0, 0.25, 0.25)
	XGUIEng.SetMaterialColor("DetailsSpeed_Amount", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetFont("DetailsSpeed_Amount", "data\\menu\\fonts\\standardinvert10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DetailsSpeed_Amount", 0)
	XGUIEng.SetText("DetailsSpeed_Amount", "99", 1)
	XGUIEng.SetTextColor("DetailsSpeed_Amount", 134, 124, 114, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DetailsSpeed_Amount", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsSpeed_Amount", function() AdvancedUI.GUIUpdate_Speed() end)
	XGUIEng.SetLinesToPrint("DetailsSpeed_Amount", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("DetailsSpeed_Amount", 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DetailsSpeed", "DetailsSpeed_Icon", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsSpeed_Icon", 9, 3, 16, 16)
	XGUIEng.ShowWidget("DetailsSpeed_Icon", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsSpeed_Icon", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsSpeed_Icon", 0, 0, 0.5, 0.5, 0.125)
	XGUIEng.SetMaterialTexture("DetailsSpeed_Icon", 0, "data\\graphics\\textures\\gui\\i_details.png")
	XGUIEng.SetMaterialColor("DetailsSpeed_Icon", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("Details_Generic", "DetailsRange", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsRange", 0, 146, 77, 20)
	XGUIEng.ShowWidget("DetailsRange", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsRange", 0, false, false)
	CppLogic.UI.ContainerWidgetCreatePureTooltipWidgetChild("DetailsRange", "DetailsRange_Tooltip", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsRange_Tooltip", 0, 0, 77, 20)
	XGUIEng.ShowWidget("DetailsRange_Tooltip", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsRange_Tooltip", 20, false, false)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsRange_Tooltip", function() AdvancedUI.GUITooltip_Range() end)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("DetailsRange", "DetailsRange_Amount", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsRange_Amount", 55, 0, 22, 20)
	XGUIEng.ShowWidget("DetailsRange_Amount", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsRange_Amount", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsRange_Amount", 0, 0, 0, 0.25, 0.25)
	XGUIEng.SetMaterialColor("DetailsRange_Amount", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetFont("DetailsRange_Amount", "data\\menu\\fonts\\standardinvert10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DetailsRange_Amount", 0)
	XGUIEng.SetText("DetailsRange_Amount", "99", 1)
	XGUIEng.SetTextColor("DetailsRange_Amount", 134, 124, 114, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DetailsRange_Amount", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsRange_Amount", function() AdvancedUI.GUIUpdate_Range() end)
	XGUIEng.SetLinesToPrint("DetailsRange_Amount", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("DetailsRange_Amount", 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DetailsRange", "DetailsRange_Icon", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsRange_Icon", 9, 3, 16, 16)
	XGUIEng.ShowWidget("DetailsRange_Icon", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsRange_Icon", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsRange_Icon", 0, 0, 0.625, 0.5, 0.125)
	XGUIEng.SetMaterialTexture("DetailsRange_Icon", 0, "data\\graphics\\textures\\gui\\i_details.png")
	XGUIEng.SetMaterialColor("DetailsRange_Icon", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("Details_Generic", "DetailsExploration", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsExploration", 0, 100, 77, 20)
	XGUIEng.ShowWidget("DetailsExploration", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsExploration", 0, false, false)
	CppLogic.UI.ContainerWidgetCreatePureTooltipWidgetChild("DetailsExploration", "DetailsExploration_Tooltip", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsExploration_Tooltip", 0, 0, 77, 20)
	XGUIEng.ShowWidget("DetailsExploration_Tooltip", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsExploration_Tooltip", 20, false, false)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsExploration_Tooltip", function() AdvancedUI.GUITooltip_Exploration() end)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("DetailsExploration", "DetailsExploration_Amount", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsExploration_Amount", 55, 0, 22, 20)
	XGUIEng.ShowWidget("DetailsExploration_Amount", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsExploration_Amount", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsExploration_Amount", 0, 0, 0, 0.25, 0.25)
	XGUIEng.SetMaterialColor("DetailsExploration_Amount", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetFont("DetailsExploration_Amount", "data\\menu\\fonts\\standardinvert10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DetailsExploration_Amount", 0)
	XGUIEng.SetText("DetailsExploration_Amount", "99", 1)
	XGUIEng.SetTextColor("DetailsExploration_Amount", 134, 124, 114, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DetailsExploration_Amount", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsExploration_Amount", function() AdvancedUI.GUIUpdate_Exploration() end)
	XGUIEng.SetLinesToPrint("DetailsExploration_Amount", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("DetailsExploration_Amount", 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DetailsExploration", "DetailsExploration_Icon", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsExploration_Icon", 9, 3, 16, 16)
	XGUIEng.ShowWidget("DetailsExploration_Icon", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsExploration_Icon", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsExploration_Icon", 0, 0, 0.375, 0.5, 0.125)
	XGUIEng.SetMaterialTexture("DetailsExploration_Icon", 0, "data\\graphics\\textures\\gui\\i_details.png")
	XGUIEng.SetMaterialColor("DetailsExploration_Icon", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("Details_Generic", "DetailsResources", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsResources", 0, 131, 77, 20)
	XGUIEng.ShowWidget("DetailsResources", 0)
	CppLogic.UI.WidgetSetBaseData("DetailsResources", 0, false, false)
	CppLogic.UI.ContainerWidgetCreatePureTooltipWidgetChild("DetailsResources", "DetailsResources_Tooltip", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsResources_Tooltip", 0, 0, 77, 20)
	XGUIEng.ShowWidget("DetailsResources_Tooltip", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsResources_Tooltip", 20, false, false)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsResources_Tooltip", function() AdvancedUI.GUITooltip_Resources() end)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("DetailsResources", "DetailsResources_Amount", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsResources_Amount", 55, 0, 22, 20)
	XGUIEng.ShowWidget("DetailsResources_Amount", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsResources_Amount", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsResources_Amount", 0, 0, 0, 0.25, 0.25)
	XGUIEng.SetMaterialColor("DetailsResources_Amount", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetFont("DetailsResources_Amount", "data\\menu\\fonts\\standardinvert10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DetailsResources_Amount", 0)
	XGUIEng.SetText("DetailsResources_Amount", "99", 1)
	XGUIEng.SetTextColor("DetailsResources_Amount", 134, 124, 114, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DetailsResources_Amount", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsResources_Amount", function() AdvancedUI.GUIUpdate_Resources() end)
	XGUIEng.SetLinesToPrint("DetailsResources_Amount", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("DetailsResources_Amount", 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DetailsResources", "DetailsResources_Icon", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsResources_Icon", 9, 3, 16, 16)
	XGUIEng.ShowWidget("DetailsResources_Icon", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsResources_Icon", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsResources_Icon", 0, 0, 0.25, 0.5, 0.125)
	XGUIEng.SetMaterialTexture("DetailsResources_Icon", 0, "data\\graphics\\textures\\gui\\i_details.png")
	XGUIEng.SetMaterialColor("DetailsResources_Icon", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("Details_Generic", "DetailsMotivation", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsMotivation", 0, 66, 77, 20)
	XGUIEng.ShowWidget("DetailsMotivation", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsMotivation", 0, false, false)
	CppLogic.UI.ContainerWidgetCreatePureTooltipWidgetChild("DetailsMotivation", "DetailsMotivation_Tooltip", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsMotivation_Tooltip", 0, 0, 77, 20)
	XGUIEng.ShowWidget("DetailsMotivation_Tooltip", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsMotivation_Tooltip", 20, false, false)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsMotivation_Tooltip", function() AdvancedUI.GUITooltip_Motivation() end)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("DetailsMotivation", "DetailsMotivation_Amount", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsMotivation_Amount", 55, 0, 22, 20)
	XGUIEng.ShowWidget("DetailsMotivation_Amount", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsMotivation_Amount", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsMotivation_Amount", 0, 0, 0, 0.25, 0.25)
	XGUIEng.SetMaterialColor("DetailsMotivation_Amount", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetFont("DetailsMotivation_Amount", "data\\menu\\fonts\\standardinvert10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DetailsMotivation_Amount", 0)
	XGUIEng.SetText("DetailsMotivation_Amount", "99", 1)
	XGUIEng.SetTextColor("DetailsMotivation_Amount", 134, 124, 114, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DetailsMotivation_Amount", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsMotivation_Amount", function() AdvancedUI.GUIUpdate_Motivation() end)
	XGUIEng.SetLinesToPrint("DetailsMotivation_Amount", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("DetailsMotivation_Amount", 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DetailsMotivation", "DetailsMotivation_Icon", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsMotivation_Icon", 9, 3, 16, 16)
	XGUIEng.ShowWidget("DetailsMotivation_Icon", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsMotivation_Icon", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsMotivation_Icon", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DetailsMotivation_Icon", 0, "data\\graphics\\textures\\gui\\i_res_motiv_good.png")
	XGUIEng.SetMaterialColor("DetailsMotivation_Icon", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("Details_Generic", "DetailsWorktime", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsWorktime", 8, 50, 69, 20)
	XGUIEng.ShowWidget("DetailsWorktime", 0)
	CppLogic.UI.WidgetSetBaseData("DetailsWorktime", 0, false, false)
	CppLogic.UI.ContainerWidgetCreatePureTooltipWidgetChild("DetailsWorktime", "DetailsWorktime_Tooltip", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsWorktime_Tooltip", 0, 0, 67, 20)
	XGUIEng.ShowWidget("DetailsWorktime_Tooltip", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsWorktime_Tooltip", 10000, false, false)
	CppLogic.UI.WidgetOverrideTooltipFunc("DetailsWorktime_Tooltip", function() AdvancedUI.GUITooltip_WorkTime() end)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("DetailsWorktime", "DetailsWorktime_Amount", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsWorktime_Amount", 0, 0, 67, 20)
	XGUIEng.ShowWidget("DetailsWorktime_Amount", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsWorktime_Amount", 100, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsWorktime_Amount", 0, 0, 0, 0.25, 0.25)
	XGUIEng.SetMaterialColor("DetailsWorktime_Amount", 0, 0, 0, 0, 0)
	CppLogic.UI.WidgetSetFont("DetailsWorktime_Amount", "data\\menu\\fonts\\OnscreenNumbersSmall.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DetailsWorktime_Amount", 2)
	XGUIEng.SetText("DetailsWorktime_Amount", "1000/10000", 1)
	XGUIEng.SetTextColor("DetailsWorktime_Amount", 255, 255, 255, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DetailsWorktime_Amount", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsWorktime_Amount", function() AdvancedUI.GUIUpdate_WorkTimeText() end)
	XGUIEng.SetLinesToPrint("DetailsWorktime_Amount", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("DetailsWorktime_Amount", 0)
	CppLogic.UI.ContainerWidgetCreateProgressBarWidgetChild("DetailsWorktime", "DetailsWorktime_bar", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsWorktime_bar", 4, 5, 61, 10)
	XGUIEng.ShowWidget("DetailsWorktime_bar", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsWorktime_bar", 10, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsWorktime_bar", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DetailsWorktime_bar", 0, "data\\graphics\\textures\\gui\\progress_bar_health.png")
	XGUIEng.SetMaterialColor("DetailsWorktime_bar", 0, 0, 200, 255, 255)
	XGUIEng.SetProgressBarValues("DetailsWorktime_bar", 100, 100)
	CppLogic.UI.WidgetSetUpdateManualFlag("DetailsWorktime_bar", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DetailsWorktime_bar", function() AdvancedUI.GUIUpdate_WorkTimeBar() end)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DetailsWorktime", "DetailsWorktime_bar_bg", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DetailsWorktime_bar_bg", 0, 3, 69, 15)
	XGUIEng.ShowWidget("DetailsWorktime_bar_bg", 1)
	CppLogic.UI.WidgetSetBaseData("DetailsWorktime_bar_bg", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DetailsWorktime_bar_bg", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DetailsWorktime_bar_bg", 0, "data\\graphics\\textures\\gui\\progress_bar_health_bg.png")
	XGUIEng.SetMaterialColor("DetailsWorktime_bar_bg", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetTooltipData("DetailsSpeed_Tooltip", "TooltipBottom", true, true)
	CppLogic.UI.WidgetSetTooltipData("DetailsRange_Tooltip", "TooltipBottom", true, true)
	CppLogic.UI.WidgetSetTooltipData("DetailsExploration_Tooltip", "TooltipBottom", true, true)
	CppLogic.UI.WidgetSetTooltipData("DetailsResources_Tooltip", "TooltipBottom", true, true)
	CppLogic.UI.WidgetSetTooltipData("DetailsMotivation_Tooltip", "TooltipBottom", true, true)
	CppLogic.UI.WidgetSetTooltipData("DetailsWorktime_Tooltip", "TooltipBottom", true, true)
end

function AdvancedUI.InitProductionQueueUI()
	assert(XGUIEng.GetWidgetID("ProductionQueue") == 0, "ProductionQueue already exists")
	assert(XGUIEng.GetWidgetID("ProductionQueueEntry") == 0, "ProductionQueueEntry already exists")
	assert(XGUIEng.GetWidgetID("ProductionQueueAmount") == 0, "ProductionQueueAmount already exists")
	assert(XGUIEng.GetWidgetID("ProductionQueueBar") == 0, "ProductionQueueBar already exists")
	assert(XGUIEng.GetWidgetID("ProductionQueueButton") == 0, "ProductionQueueButton already exists")
	assert(XGUIEng.GetWidgetID("ProductionQueueScroll") == 0, "ProductionQueueScroll already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("Normal", "ProductionQueue", nil)
	CppLogic.UI.WidgetSetPositionAndSize("ProductionQueue", 680, 105, 300, 400)
	XGUIEng.ShowWidget("ProductionQueue", 1)
	CppLogic.UI.WidgetSetBaseData("ProductionQueue", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("ProductionQueue", "ProductionQueueEntry", nil)
	CppLogic.UI.WidgetSetPositionAndSize("ProductionQueueEntry", 0, 0, 16, 16)
	XGUIEng.ShowWidget("ProductionQueueEntry", 1)
	CppLogic.UI.WidgetSetBaseData("ProductionQueueEntry", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("ProductionQueueEntry", "ProductionQueueAmount", nil)
	CppLogic.UI.WidgetSetPositionAndSize("ProductionQueueAmount", 0, 0, 16, 16)
	XGUIEng.ShowWidget("ProductionQueueAmount", 1)
	CppLogic.UI.WidgetSetBaseData("ProductionQueueAmount", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueAmount", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueAmount", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetFont("ProductionQueueAmount", "data\\menu\\fonts\\OnscreenNumbersSmall.met")
	CppLogic.UI.WidgetSetStringFrameDistance("ProductionQueueAmount", 0)
	XGUIEng.SetText("ProductionQueueAmount", "55", 1)
	XGUIEng.SetTextColor("ProductionQueueAmount", 255, 240, 0, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("ProductionQueueAmount", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("ProductionQueueAmount", function() AdvancedUI.ProdQueueUpdateAmount() end)
	XGUIEng.SetLinesToPrint("ProductionQueueAmount", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("ProductionQueueAmount", 0)
	CppLogic.UI.ContainerWidgetCreateProgressBarWidgetChild("ProductionQueueEntry", "ProductionQueueBar", nil)
	CppLogic.UI.WidgetSetPositionAndSize("ProductionQueueBar", 0, 14, 16, 2)
	XGUIEng.ShowWidget("ProductionQueueBar", 1)
	CppLogic.UI.WidgetSetBaseData("ProductionQueueBar", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueBar", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueBar", 0, 0, 0, 0, 255)
	XGUIEng.SetProgressBarValues("ProductionQueueBar", 50, 100)
	CppLogic.UI.WidgetSetUpdateManualFlag("ProductionQueueBar", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("ProductionQueueBar", function() AdvancedUI.ProdQueueUpdateBar() end)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("ProductionQueueEntry", "ProductionQueueButton", nil)
	CppLogic.UI.WidgetSetPositionAndSize("ProductionQueueButton", 0, 0, 16, 16)
	XGUIEng.ShowWidget("ProductionQueueButton", 1)
	CppLogic.UI.WidgetSetBaseData("ProductionQueueButton", 0, false, false)
	XGUIEng.DisableButton("ProductionQueueButton", 0)
	XGUIEng.HighLightButton("ProductionQueueButton", 0)
	CppLogic.UI.ButtonOverrideActionFunc("ProductionQueueButton", function() AdvancedUI.ProdQueueActionButton() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueButton", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueButton", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueButton", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueButton", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueButton", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueButton", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueButton", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueButton", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueButton", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueButton", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetOverrideTooltipFunc("ProductionQueueButton", function() AdvancedUI.ProdQueueTooltipButton() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("ProductionQueueButton", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("ProductionQueueButton", 10, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetUpdateManualFlag("ProductionQueueButton", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("ProductionQueueButton", function() AdvancedUI.ProdQueueUpdateButton() end)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("ProductionQueue", "ProductionQueueScroll", "CppLogic::Mod::UI::AutoScrollCustomWidget", nil, 2, 2, 0, 0, 0, 0, "",
		"ProductionQueueEntry")
	CppLogic.UI.WidgetSetPositionAndSize("ProductionQueueScroll", 0, 0, 300, 400)
	XGUIEng.ShowWidget("ProductionQueueScroll", 1)
	CppLogic.UI.WidgetSetBaseData("ProductionQueueScroll", 0, false, true)
	CppLogic.UI.WidgetSetTooltipData("ProductionQueueButton", "TooltipBottom", true, true)


	AdvancedUI.ProdQueueScroll:Setup()
	AdvancedUI.ProdQueueReInit()

	AdvancedUI.ExtractTitleBuffer = {}

	XGUIEng.ShowWidget("ProductionQueue", ModLoader.AdvancedUI.Settings.ProductionQueue and 1 or 0)
	if GUI.GetSelectedEntity() ~= 0 and AdvancedUI.GUIUpdate_SelectionGenericBackup then
		GUIUpdate_SelectionGeneric()
	end
end

function AdvancedUI.Init()
	GUIAction_UpdateMultiSelectionContainer = AdvancedUI.GUIAction_UpdateMultiSelectionContainer
	AdvancedUI.GUIUpdate_MinimapInDiplomacyMenuOrig = GUIUpdate_MinimapInDiplomacyMenu
	GUIUpdate_MinimapInDiplomacyMenu = AdvancedUI.GUIUpdate_MinimapInDiplomacyMenu
	AdvancedUI.InitMarketOverrides()

	AdvancedUI.GUIUpdate_SelectionGenericBackup = GUIUpdate_SelectionGeneric
	GUIUpdate_SelectionGeneric = AdvancedUI.GUIUpdate_SelectionGeneric
	GUIUpate_DetailsHealthBar = AdvancedUI.GUIUpate_DetailsHealthBar
	GUIUpdate_DetailsHealthPoints = AdvancedUI.GUIUpdate_DetailsHealthPoints
	AdvancedUI.GUIUpdate_AverageMotivation = GUIUpdate_AverageMotivation
	AdvancedUI.GameCallback_OnBuildingConstructionComplete = GameCallback_OnBuildingConstructionComplete
	GameCallback_OnBuildingConstructionComplete = AdvancedUI.OnBuildingConstructionComplete
	function GUIUpdate_AverageMotivation()
		AdvancedUI.GUIUpdate_AverageMotivation()
		if ModLoader.AdvancedUI.Settings.RangeMarker then
			AdvancedUI.RangeMarker.Show()
		end
	end

	AdvancedUI.GameCallback_OnCannonConstructionCompleteOrig = GameCallback_OnCannonConstructionComplete
	GameCallback_OnCannonConstructionComplete = AdvancedUI.OnCannonConstructionComplete

	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_RESEARCH_STARTED, nil, "AdvancedUI.OnResearchStart", 1)
	Trigger.RequestTriggerBackup(Events.LOGIC_EVENT_RESEARCH_DONE, nil, "AdvancedUI.OnResearchDone", 1)
	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_RESEARCH_CANCELED, nil, "AdvancedUI.OnResearchDone", 1)
	Trigger.RequestTriggerBackup(Events.LOGIC_EVENT_ENTITY_CREATED, nil, "AdvancedUI.OnEntityCreated", 1)
	Trigger.RequestTriggerBackup(Events.LOGIC_EVENT_ENTITY_DESTROYED, nil, "AdvancedUI.EventRemoveId", 1)
	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_UPGRADE_STARTED, nil, "AdvancedUI.OnUpgradeStarted", 1)
	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_UPGRADE_CANCELED, nil, "AdvancedUI.EventRemoveId", 1)
	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_TRAINING_START, nil, "AdvancedUI.OnTrainingStart", 1)
	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_TRAINING_COMPLETE, nil, "AdvancedUI.EventRemoveId1", 1)
	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_CANNON_CONSTRUCTION_STARTED, nil, "AdvancedUI.OnCannonStart", 1)
	Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_SERF_BOUGHT, nil, "AdvancedUI.OnBuySerf", 1)
	Trigger.RequestTriggerBackup(Events.LOGIC_EVENT_EVERY_TURN, nil, "AdvancedUI.ClearLeftSerfs", 1)

	AdvancedUI.InitUI()
	return true
end

function AdvancedUI.InitUI()
	AdvancedUI.WidgetIdCache = {}

	MainWindow_SaveGame_GenerateList = AdvancedUI.InitSave
	MainWindow_LoadGame_GenerateList = AdvancedUI.InitLoad
	local function rem(w)
		if CppLogic.UI.IsContainerWidget(w) then
			for _, c in ipairs(CppLogic.UI.ContainerWidgetGetAllChildren(w)) do
				rem(c)
			end
		end
		CppLogic.UI.RemoveWidget(w)
	end

	rem("MainMenuSaveGameFileRequester")
	rem("MainMenuLoadGameFileRequester")
	for _, id in ipairs(CppLogic.UI.ContainerWidgetGetAllChildren("MultiSelectionContainer")) do
		rem(id)
	end
	for i = 1, 8 do
		rem("DiplomacyWindowPlayer0"..i)
	end
	rem("DiplomacyWindowController")

	if not CppLogic.UI.TextButtonSetCenterText then
		function CppLogic.UI.TextButtonSetCenterText() end
	end
	assert(XGUIEng.GetWidgetID("MainMenuSave_MapList") == 0, "MainMenuSave_MapList already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_MapSelectors") == 0, "MainMenuSave_MapSelectors already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_MapSelector") == 0, "MainMenuSave_MapSelector already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_Scoll") == 0, "MainMenuSave_Scoll already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_SliderTravel") == 0, "MainMenuSave_SliderTravel already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_SliderGfx") == 0, "MainMenuSave_SliderGfx already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_ScrollBar") == 0, "MainMenuSave_ScrollBar already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_MapNameUp") == 0, "MainMenuSave_MapNameUp already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_MapNameDown") == 0, "MainMenuSave_MapNameDown already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_ScrollBGInterior") == 0, "MainMenuSave_ScrollBGInterior already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_ScrollBG") == 0, "MainMenuSave_ScrollBG already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_MapNameBG") == 0, "MainMenuSave_MapNameBG already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuSaveWindow", "MainMenuSave_MapList", "MainMenuSaveBG")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_MapList", 174.5, 38, 475, 272)
	XGUIEng.ShowWidget("MainMenuSave_MapList", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_MapList", 10, false, false)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuSave_MapList", "MainMenuSave_MapSelectors", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_MapSelectors", 4, 6, 420, 259)
	XGUIEng.ShowWidget("MainMenuSave_MapSelectors", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_MapSelectors", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateTextButtonWidgetChild("MainMenuSave_MapSelectors", "MainMenuSave_MapSelector", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_MapSelector", 4, 4, 412, 20)
	XGUIEng.ShowWidget("MainMenuSave_MapSelector", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_MapSelector", 0, false, false)
	CppLogic.UI.WidgetSetGroup("MainMenuSave_MapSelector", "MapNames")
	XGUIEng.DisableButton("MainMenuSave_MapSelector", 0)
	XGUIEng.HighLightButton("MainMenuSave_MapSelector", 0)
	CppLogic.UI.ButtonOverrideActionFunc("MainMenuSave_MapSelector", function() AdvancedUI.DoSaveGame() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapSelector", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapSelector", 0, 151, 150, 151, 68)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapSelector", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapSelector", 1, 250, 214, 121, 128)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapSelector", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapSelector", 2, 150, 100, 50, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapSelector", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapSelector", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapSelector", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapSelector", 4, 220, 170, 120, 255)
	CppLogic.UI.WidgetSetTooltipData("MainMenuSave_MapSelector", nil, false, true)
	CppLogic.UI.WidgetSetUpdateManualFlag("MainMenuSave_MapSelector", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("MainMenuSave_MapSelector", function() AdvancedUI.DoSaveScroll:GUIUpdate_DefaultSelect(true) end)
	CppLogic.UI.WidgetSetFont("MainMenuSave_MapSelector", "data\\menu\\fonts\\standard10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("MainMenuSave_MapSelector", 0)
	XGUIEng.SetText("MainMenuSave_MapSelector", "", 1)
	XGUIEng.SetTextColor("MainMenuSave_MapSelector", 255, 255, 255, 255)
	CppLogic.UI.TextButtonSetCenterText("MainMenuSave_MapSelector", true)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("MainMenuSave_MapList", "MainMenuSave_Scoll", "CppLogic::Mod::UI::AutoScrollCustomWidget", nil, 4, 0, 0, 0, 0, 0,
													   "MainMenuSave_SliderGfx", "MainMenuSave_MapSelector")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_Scoll", 0, 0, 461, 261)
	XGUIEng.ShowWidget("MainMenuSave_Scoll", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_Scoll", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuSave_MapList", "MainMenuSave_SliderTravel", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_SliderTravel", 427, 42, 37, 180)
	XGUIEng.ShowWidget("MainMenuSave_SliderTravel", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_SliderTravel", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuSave_SliderTravel", "MainMenuSave_SliderGfx", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_SliderGfx", 5, 100, 23, 23)
	XGUIEng.ShowWidget("MainMenuSave_SliderGfx", 0)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_SliderGfx", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_SliderGfx", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_SliderGfx", 0, "data\\graphics\\textures\\gui\\mainmenu\\scroll_handle.png")
	XGUIEng.SetMaterialColor("MainMenuSave_SliderGfx", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuSave_MapList", "MainMenuSave_ScrollBar", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_ScrollBar", 425, 6, 41, 259)
	XGUIEng.ShowWidget("MainMenuSave_ScrollBar", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_ScrollBar", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("MainMenuSave_ScrollBar", "MainMenuSave_MapNameUp", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_MapNameUp", 5, 0, 36, 42)
	XGUIEng.ShowWidget("MainMenuSave_MapNameUp", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_MapNameUp", 0, false, false)
	XGUIEng.DisableButton("MainMenuSave_MapNameUp", 0)
	XGUIEng.HighLightButton("MainMenuSave_MapNameUp", 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameUp", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameUp", 0, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameUp", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameUp", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameUp", 1, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up_hi.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameUp", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameUp", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameUp", 2, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up_sel.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameUp", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameUp", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameUp", 3, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameUp", 3, 128, 128, 128, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameUp", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameUp", 4, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameUp", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetTooltipData("MainMenuSave_MapNameUp", nil, false, true)
	CppLogic.UI.WidgetSetUpdateManualFlag("MainMenuSave_MapNameUp", false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameUp", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameUp", 10, 255, 255, 255, 0)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("MainMenuSave_ScrollBar", "MainMenuSave_MapNameDown", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_MapNameDown", 5, 217, 36, 42)
	XGUIEng.ShowWidget("MainMenuSave_MapNameDown", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_MapNameDown", 0, false, false)
	XGUIEng.DisableButton("MainMenuSave_MapNameDown", 0)
	XGUIEng.HighLightButton("MainMenuSave_MapNameDown", 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameDown", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameDown", 0, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameDown", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameDown", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameDown", 1, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down_hi.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameDown", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameDown", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameDown", 2, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down_sel.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameDown", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameDown", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameDown", 3, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameDown", 3, 128, 128, 128, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameDown", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuSave_MapNameDown", 4, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down.png")
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameDown", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetTooltipData("MainMenuSave_MapNameDown", nil, false, true)
	CppLogic.UI.WidgetSetUpdateManualFlag("MainMenuSave_MapNameDown", false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameDown", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameDown", 10, 255, 255, 255, 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuSave_ScrollBar", "MainMenuSave_ScrollBGInterior", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_ScrollBGInterior", 7, 9, 23, 239)
	XGUIEng.ShowWidget("MainMenuSave_ScrollBGInterior", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_ScrollBGInterior", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_ScrollBGInterior", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_ScrollBGInterior", 0, 255, 255, 255, 64)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuSave_ScrollBar", "MainMenuSave_ScrollBG", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_ScrollBG", 0, 0, 37, 259)
	XGUIEng.ShowWidget("MainMenuSave_ScrollBG", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_ScrollBG", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_ScrollBG", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_ScrollBG", 0, 0, 0, 0, 192)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuSave_MapList", "MainMenuSave_MapNameBG", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_MapNameBG", 4, 6, 420, 259)
	XGUIEng.ShowWidget("MainMenuSave_MapNameBG", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_MapNameBG", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_MapNameBG", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_MapNameBG", 0, 0, 0, 0, 192)

	if not CppLogic.UI.TextButtonSetCenterText then
		function CppLogic.UI.TextButtonSetCenterText() end
	end
	assert(XGUIEng.GetWidgetID("MainMenuSave_Name") == 0, "MainMenuSave_Name already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_NameInput") == 0, "MainMenuSave_NameInput already exists")
	assert(XGUIEng.GetWidgetID("MainMenuSave_NameBG") == 0, "MainMenuSave_NameBG already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuSaveWindow", "MainMenuSave_Name", "MainMenuSaveBG")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_Name", 178.5, 325, 420, 28)
	XGUIEng.ShowWidget("MainMenuSave_Name", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_Name", 100, false, false)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("MainMenuSave_Name", "MainMenuSave_NameInput", "CppLogic::Mod::UI::TextInputCustomWidget", nil, 0, 0, 0, 1, 1000, 0,
													   "AdvancedUI.OnNameInputChanged", "")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_NameInput", 0, 0, 420, 17)
	XGUIEng.ShowWidget("MainMenuSave_NameInput", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_NameInput", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuSave_Name", "MainMenuSave_NameBG", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuSave_NameBG", 0, 0, 420, 17)
	XGUIEng.ShowWidget("MainMenuSave_NameBG", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuSave_NameBG", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuSave_NameBG", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuSave_NameBG", 0, 0, 0, 0, 192)


	if not CppLogic.UI.TextButtonSetCenterText then
		function CppLogic.UI.TextButtonSetCenterText() end
	end
	assert(XGUIEng.GetWidgetID("MainMenuLoad_MapList") == 0, "MainMenuLoad_MapList already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_MapSelectors") == 0, "MainMenuLoad_MapSelectors already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_MapSelector") == 0, "MainMenuLoad_MapSelector already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_Scoll") == 0, "MainMenuLoad_Scoll already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_SliderTravel") == 0, "MainMenuLoad_SliderTravel already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_SliderGfx") == 0, "MainMenuLoad_SliderGfx already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_ScrollBar") == 0, "MainMenuLoad_ScrollBar already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_MapNameUp") == 0, "MainMenuLoad_MapNameUp already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_MapNameDown") == 0, "MainMenuLoad_MapNameDown already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_ScrollBGInterior") == 0, "MainMenuLoad_ScrollBGInterior already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_ScrollBG") == 0, "MainMenuLoad_ScrollBG already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_MapNameBG") == 0, "MainMenuLoad_MapNameBG already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuLoadWindow", "MainMenuLoad_MapList", "MainMenuLoadWindowBG")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_MapList", 174.5, 38, 475, 272)
	XGUIEng.ShowWidget("MainMenuLoad_MapList", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_MapList", 10, false, false)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuLoad_MapList", "MainMenuLoad_MapSelectors", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_MapSelectors", 4, 6, 420, 259)
	XGUIEng.ShowWidget("MainMenuLoad_MapSelectors", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_MapSelectors", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateTextButtonWidgetChild("MainMenuLoad_MapSelectors", "MainMenuLoad_MapSelector", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_MapSelector", 4, 4, 412, 20)
	XGUIEng.ShowWidget("MainMenuLoad_MapSelector", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_MapSelector", 0, false, false)
	CppLogic.UI.WidgetSetGroup("MainMenuLoad_MapSelector", "MapNames")
	XGUIEng.DisableButton("MainMenuLoad_MapSelector", 0)
	XGUIEng.HighLightButton("MainMenuLoad_MapSelector", 0)
	CppLogic.UI.ButtonOverrideActionFunc("MainMenuLoad_MapSelector", function() AdvancedUI.LoadSave() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapSelector", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapSelector", 0, 151, 150, 151, 68)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapSelector", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapSelector", 1, 250, 214, 121, 128)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapSelector", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapSelector", 2, 150, 100, 50, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapSelector", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapSelector", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapSelector", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapSelector", 4, 220, 170, 120, 255)
	CppLogic.UI.WidgetSetTooltipData("MainMenuLoad_MapSelector", nil, false, true)
	CppLogic.UI.WidgetSetUpdateManualFlag("MainMenuLoad_MapSelector", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("MainMenuLoad_MapSelector", function() AdvancedUI.LoadSaveScroll:GUIUpdate_DefaultSelect(true) end)
	CppLogic.UI.WidgetSetFont("MainMenuLoad_MapSelector", "data\\menu\\fonts\\standard10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("MainMenuLoad_MapSelector", 0)
	XGUIEng.SetText("MainMenuLoad_MapSelector", "", 1)
	XGUIEng.SetTextColor("MainMenuLoad_MapSelector", 255, 255, 255, 255)
	CppLogic.UI.TextButtonSetCenterText("MainMenuLoad_MapSelector", true)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("MainMenuLoad_MapList", "MainMenuLoad_Scoll", "CppLogic::Mod::UI::AutoScrollCustomWidget", nil, 4, 0, 0, 0, 0, 0,
													   "MainMenuLoad_SliderGfx", "MainMenuLoad_MapSelector")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_Scoll", 0, 0, 461, 261)
	XGUIEng.ShowWidget("MainMenuLoad_Scoll", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_Scoll", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuLoad_MapList", "MainMenuLoad_SliderTravel", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_SliderTravel", 427, 42, 37, 180)
	XGUIEng.ShowWidget("MainMenuLoad_SliderTravel", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_SliderTravel", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuLoad_SliderTravel", "MainMenuLoad_SliderGfx", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_SliderGfx", 5, 100, 23, 23)
	XGUIEng.ShowWidget("MainMenuLoad_SliderGfx", 0)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_SliderGfx", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_SliderGfx", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_SliderGfx", 0, "data\\graphics\\textures\\gui\\mainmenu\\scroll_handle.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_SliderGfx", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuLoad_MapList", "MainMenuLoad_ScrollBar", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_ScrollBar", 425, 6, 41, 259)
	XGUIEng.ShowWidget("MainMenuLoad_ScrollBar", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_ScrollBar", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("MainMenuLoad_ScrollBar", "MainMenuLoad_MapNameUp", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_MapNameUp", 5, 0, 36, 42)
	XGUIEng.ShowWidget("MainMenuLoad_MapNameUp", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_MapNameUp", 0, false, false)
	XGUIEng.DisableButton("MainMenuLoad_MapNameUp", 0)
	XGUIEng.HighLightButton("MainMenuLoad_MapNameUp", 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameUp", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameUp", 0, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameUp", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameUp", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameUp", 1, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up_hi.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameUp", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameUp", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameUp", 2, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up_sel.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameUp", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameUp", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameUp", 3, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameUp", 3, 128, 128, 128, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameUp", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameUp", 4, "data\\graphics\\textures\\gui\\mainmenu\\scroll_up.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameUp", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetTooltipData("MainMenuLoad_MapNameUp", nil, false, true)
	CppLogic.UI.WidgetSetUpdateManualFlag("MainMenuLoad_MapNameUp", false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameUp", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameUp", 10, 255, 255, 255, 0)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("MainMenuLoad_ScrollBar", "MainMenuLoad_MapNameDown", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_MapNameDown", 5, 217, 36, 42)
	XGUIEng.ShowWidget("MainMenuLoad_MapNameDown", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_MapNameDown", 0, false, false)
	XGUIEng.DisableButton("MainMenuLoad_MapNameDown", 0)
	XGUIEng.HighLightButton("MainMenuLoad_MapNameDown", 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameDown", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameDown", 0, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameDown", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameDown", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameDown", 1, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down_hi.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameDown", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameDown", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameDown", 2, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down_sel.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameDown", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameDown", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameDown", 3, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameDown", 3, 128, 128, 128, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameDown", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_MapNameDown", 4, "data\\graphics\\textures\\gui\\mainmenu\\scroll_down.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameDown", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetTooltipData("MainMenuLoad_MapNameDown", nil, false, true)
	CppLogic.UI.WidgetSetUpdateManualFlag("MainMenuLoad_MapNameDown", false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameDown", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameDown", 10, 255, 255, 255, 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuLoad_ScrollBar", "MainMenuLoad_ScrollBGInterior", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_ScrollBGInterior", 7, 9, 23, 239)
	XGUIEng.ShowWidget("MainMenuLoad_ScrollBGInterior", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_ScrollBGInterior", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_ScrollBGInterior", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_ScrollBGInterior", 0, 255, 255, 255, 64)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuLoad_ScrollBar", "MainMenuLoad_ScrollBG", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_ScrollBG", 0, 0, 37, 259)
	XGUIEng.ShowWidget("MainMenuLoad_ScrollBG", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_ScrollBG", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_ScrollBG", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_ScrollBG", 0, 0, 0, 0, 192)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuLoad_MapList", "MainMenuLoad_MapNameBG", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_MapNameBG", 4, 6, 420, 259)
	XGUIEng.ShowWidget("MainMenuLoad_MapNameBG", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_MapNameBG", 0, false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_MapNameBG", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_MapNameBG", 0, 0, 0, 0, 192)



	if not CppLogic.UI.TextButtonSetCenterText then
		function CppLogic.UI.TextButtonSetCenterText() end
	end
	assert(XGUIEng.GetWidgetID("MainMenuLoad_Filter") == 0, "MainMenuLoad_Filter already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_FilterInput") == 0, "MainMenuLoad_FilterInput already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_FilterClear") == 0, "MainMenuLoad_FilterClear already exists")
	assert(XGUIEng.GetWidgetID("MainMenuLoad_NameBG") == 0, "MainMenuLoad_NameBG already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MainMenuLoadWindow", "MainMenuLoad_Filter", "MainMenuLoadWindowBG")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_Filter", 178.5, 325, 450, 28)
	XGUIEng.ShowWidget("MainMenuLoad_Filter", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_Filter", 100, false, false)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("MainMenuLoad_Filter", "MainMenuLoad_FilterInput", "CppLogic::Mod::UI::TextInputCustomWidget", nil, 0, 0, 0, 1, 1000, 0,
													   "AdvancedUI.FilterLoad", "")
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_FilterInput", 0, 0, 420, 17)
	XGUIEng.ShowWidget("MainMenuLoad_FilterInput", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_FilterInput", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("MainMenuLoad_Filter", "MainMenuLoad_FilterClear", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_FilterClear", 425, 0, 17, 17)
	XGUIEng.ShowWidget("MainMenuLoad_FilterClear", 0)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_FilterClear", 0, false, false)
	XGUIEng.DisableButton("MainMenuLoad_FilterClear", 0)
	XGUIEng.HighLightButton("MainMenuLoad_FilterClear", 0)
	CppLogic.UI.ButtonOverrideActionFunc("MainMenuLoad_FilterClear",
										 function()
											 AdvancedUI.FilterLoad(nil); CppLogic.UI.TextInputCustomWidgetSetText("MainMenuLoad_FilterInput", "")
										 end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_FilterClear", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_FilterClear", 0, "graphics\\textures\\gui\\trade_cancel.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_FilterClear", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_FilterClear", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_FilterClear", 1, "graphics\\textures\\gui\\trade_cancel.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_FilterClear", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_FilterClear", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_FilterClear", 2, "graphics\\textures\\gui\\trade_cancel.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_FilterClear", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_FilterClear", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_FilterClear", 3, "graphics\\textures\\gui\\trade_cancel.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_FilterClear", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_FilterClear", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("MainMenuLoad_FilterClear", 4, "graphics\\textures\\gui\\trade_cancel.png")
	XGUIEng.SetMaterialColor("MainMenuLoad_FilterClear", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetTooltipData("MainMenuLoad_FilterClear", nil, false, false)
	CppLogic.UI.WidgetSetUpdateManualFlag("MainMenuLoad_FilterClear", true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_FilterClear", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_FilterClear", 10, 255, 255, 255, 0)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("MainMenuLoad_Filter", "MainMenuLoad_NameBG", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MainMenuLoad_NameBG", 0, 0, 420, 17)
	XGUIEng.ShowWidget("MainMenuLoad_NameBG", 1)
	CppLogic.UI.WidgetSetBaseData("MainMenuLoad_NameBG", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MainMenuLoad_NameBG", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MainMenuLoad_NameBG", 0, 0, 0, 0, 192)



	assert(XGUIEng.GetWidgetID("MultiSelectionEntity") == 0, "MultiSelectionEntity already exists")
	assert(XGUIEng.GetWidgetID("MultiSelection_health") == 0, "MultiSelection_health already exists")
	assert(XGUIEng.GetWidgetID("MultiSelection_button") == 0, "MultiSelection_button already exists")
	assert(XGUIEng.GetWidgetID("MultiSelectionScroll") == 0, "MultiSelectionScroll already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("MultiSelectionContainer", "MultiSelectionEntity", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MultiSelectionEntity", 4, 4, 32, 32)
	XGUIEng.ShowWidget("MultiSelectionEntity", 1)
	CppLogic.UI.WidgetSetBaseData("MultiSelectionEntity", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateProgressBarWidgetChild("MultiSelectionEntity", "MultiSelection_health", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MultiSelection_health", 1, 27, 30, 4)
	XGUIEng.ShowWidget("MultiSelection_health", 1)
	CppLogic.UI.WidgetSetBaseData("MultiSelection_health", 1, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MultiSelection_health", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("MultiSelection_health", 0, 50, 200, 50, 255)
	XGUIEng.SetProgressBarValues("MultiSelection_health", 100, 100)
	CppLogic.UI.WidgetSetUpdateManualFlag("MultiSelection_health", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("MultiSelection_health", function() AdvancedUI.GUIUpate_MultiSelectionHealthBar() end)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("MultiSelectionEntity", "MultiSelection_button", nil)
	CppLogic.UI.WidgetSetPositionAndSize("MultiSelection_button", 0, 0, 32, 32)
	XGUIEng.ShowWidget("MultiSelection_button", 1)
	CppLogic.UI.WidgetSetBaseData("MultiSelection_button", 0, false, false)
	CppLogic.UI.WidgetSetGroup("MultiSelection_button", "Command_group")
	XGUIEng.DisableButton("MultiSelection_button", 0)
	XGUIEng.HighLightButton("MultiSelection_button", 0)
	CppLogic.UI.ButtonOverrideActionFunc("MultiSelection_button", function() AdvancedUI.GUIAction_MultiSelectionSelectUnit() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MultiSelection_button", 0, 0, 0, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("MultiSelection_button", 0, "data\\graphics\\textures\\gui\\b_units_military.png")
	XGUIEng.SetMaterialColor("MultiSelection_button", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MultiSelection_button", 1, 0.25, 0, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("MultiSelection_button", 1, "data\\graphics\\textures\\gui\\b_units_military.png")
	XGUIEng.SetMaterialColor("MultiSelection_button", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MultiSelection_button", 2, 0.5, 0, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("MultiSelection_button", 2, "data\\graphics\\textures\\gui\\b_units_military.png")
	XGUIEng.SetMaterialColor("MultiSelection_button", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MultiSelection_button", 3, 0, 0, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("MultiSelection_button", 3, "data\\graphics\\textures\\gui\\b_units_military.png")
	XGUIEng.SetMaterialColor("MultiSelection_button", 3, 128, 128, 128, 128)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MultiSelection_button", 4, 0.75, 0, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("MultiSelection_button", 4, "data\\graphics\\textures\\gui\\b_units_military.png")
	XGUIEng.SetMaterialColor("MultiSelection_button", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetTooltipData("MultiSelection_button", "TooltipBottom", false, true)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("MultiSelection_button", 10, 0, 0, 0.25, 0.25)
	XGUIEng.SetMaterialColor("MultiSelection_button", 10, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetUpdateManualFlag("MultiSelection_button", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("MultiSelection_button", function() AdvancedUI.GUIUpdate_MultiSelectionButton() end)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("MultiSelectionContainer", "MultiSelectionScroll", "CppLogic::Mod::UI::AutoScrollCustomWidget", nil, 4, 0, 0, 0, 0, 0, "",
													   "MultiSelectionEntity")
	CppLogic.UI.WidgetSetPositionAndSize("MultiSelectionScroll", 0, 0, 40, 450)
	XGUIEng.ShowWidget("MultiSelectionScroll", 1)
	CppLogic.UI.WidgetSetBaseData("MultiSelectionScroll", 0, false, false)

	CppLogic.UI.WidgetSetBaseData("MultiSelectionContainer", 0, true, false)
	CppLogic.UI.WidgetSetPositionAndSize("MultiSelectionContainer", 984, 99, 40, 450)



	assert(XGUIEng.GetWidgetID("TradeProgressText") == 0, "TradeProgressText already exists")
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("TradeInProgress", "TradeProgressText", "CancelTrade")
	CppLogic.UI.WidgetSetPositionAndSize("TradeProgressText", 185, 20, 100, 15)
	XGUIEng.ShowWidget("TradeProgressText", 1)
	CppLogic.UI.WidgetSetBaseData("TradeProgressText", 0, true, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("TradeProgressText", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("TradeProgressText", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetFont("TradeProgressText", "data\\menu\\fonts\\standard10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("TradeProgressText", -4)
	XGUIEng.SetText("TradeProgressText", "0", 1)
	XGUIEng.SetTextColor("TradeProgressText", 255, 255, 255, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("TradeProgressText", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("TradeProgressText", function() AdvancedUI.GUIUpdate_MarketTradeStatus() end)
	XGUIEng.SetLinesToPrint("TradeProgressText", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("TradeProgressText", 0)



	assert(XGUIEng.GetWidgetID("CannonProgressType") == 0, "CannonProgressType already exists")
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("CannonInProgress", "CannonProgressType", "CannonInProgressBackground")
	CppLogic.UI.WidgetSetPositionAndSize("CannonProgressType", 51, 47, 32, 32)
	XGUIEng.ShowWidget("CannonProgressType", 1)
	CppLogic.UI.WidgetSetBaseData("CannonProgressType", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("CannonProgressType", 0, 0, 0, 0.25, 0.125)
	XGUIEng.SetMaterialTexture("CannonProgressType", 0, "data\\graphics\\textures\\gui\\b_foundry.png")
	XGUIEng.SetMaterialColor("CannonProgressType", 0, 255, 255, 255, 255)




	assert(XGUIEng.GetWidgetID("DiplomacyWindowResDropdown") == 0, "DiplomacyWindowResDropdown already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowResDropdown_Scrollable") == 0, "DiplomacyWindowResDropdown_Scrollable already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowResDropdown_Scroll") == 0, "DiplomacyWindowResDropdown_Scroll already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowResDropdown_DropBG") == 0, "DiplomacyWindowResDropdown_DropBG already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayers") == 0, "DiplomacyWindowPlayers already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowSelectors") == 0, "DiplomacyWindowSelectors already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayer") == 0, "DiplomacyWindowPlayer already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerColorChange") == 0, "DiplomacyWindowPlayerColorChange already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerColorFrame") == 0, "DiplomacyWindowPlayerColorFrame already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerName") == 0, "DiplomacyWindowPlayerName already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerSetAlly") == 0, "DiplomacyWindowPlayerSetAlly already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerSetNeutral") == 0, "DiplomacyWindowPlayerSetNeutral already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerSetHostile") == 0, "DiplomacyWindowPlayerSetHostile already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerSelect") == 0, "DiplomacyWindowPlayerSelect already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerMPResourceAmount") == 0, "DiplomacyWindowPlayerMPResourceAmount already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerMPResourceName") == 0, "DiplomacyWindowPlayerMPResourceName already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerMPResourceSend") == 0, "DiplomacyWindowPlayerMPResourceSend already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerColorRender") == 0, "DiplomacyWindowPlayerColorRender already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowPlayerOpponentState") == 0, "DiplomacyWindowPlayerOpponentState already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowScroll") == 0, "DiplomacyWindowScroll already exists")
	assert(XGUIEng.GetWidgetID("DiplomacyWindowFoW") == 0, "DiplomacyWindowFoW already exists")
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("DiplomacyWindow", "DiplomacyWindowResDropdown", "DiplomacyWindowCloseButton")
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowResDropdown", 500, 150, 160, 100)
	XGUIEng.ShowWidget("DiplomacyWindowResDropdown", 0)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowResDropdown", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateTextButtonWidgetChild("DiplomacyWindowResDropdown", "DiplomacyWindowResDropdown_Scrollable", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowResDropdown_Scrollable", 0, 0, 150, 31)
	XGUIEng.ShowWidget("DiplomacyWindowResDropdown_Scrollable", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowResDropdown_Scrollable", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowResDropdown_Scrollable", 0)
	XGUIEng.HighLightButton("DiplomacyWindowResDropdown_Scrollable", 0)
	CppLogic.UI.ButtonOverrideActionFunc("DiplomacyWindowResDropdown_Scrollable", function() AdvancedUI.GUIAction_DiplomacySelectResType() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowResDropdown_Scrollable", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowResDropdown_Scrollable", 0, "data\\graphics\\textures\\gui\\window_bg187x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowResDropdown_Scrollable", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowResDropdown_Scrollable", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowResDropdown_Scrollable", 1, "data\\graphics\\textures\\gui\\window_bg187x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowResDropdown_Scrollable", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowResDropdown_Scrollable", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowResDropdown_Scrollable", 2, "data\\graphics\\textures\\gui\\window_bg187x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowResDropdown_Scrollable", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowResDropdown_Scrollable", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowResDropdown_Scrollable", 3, "data\\graphics\\textures\\gui\\window_bg187x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowResDropdown_Scrollable", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowResDropdown_Scrollable", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowResDropdown_Scrollable", 4, "data\\graphics\\textures\\gui\\window_bg187x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowResDropdown_Scrollable", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetFont("DiplomacyWindowResDropdown_Scrollable", "data\\menu\\fonts\\medium11bold.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DiplomacyWindowResDropdown_Scrollable", 3)
	XGUIEng.SetText("DiplomacyWindowResDropdown_Scrollable", "", 1)
	XGUIEng.SetTextColor("DiplomacyWindowResDropdown_Scrollable", 255, 255, 255, 255)
	CppLogic.UI.TextButtonSetCenterText("DiplomacyWindowResDropdown_Scrollable", true)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowResDropdown_Scrollable", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DiplomacyWindowResDropdown_Scrollable", function() AdvancedUI.GUIUpdate_DiplomacySelectResType() end)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("DiplomacyWindowResDropdown", "DiplomacyWindowResDropdown_Scroll", "CppLogic::Mod::UI::AutoScrollCustomWidget", nil, 1, 0, 0,
													   0, 0, 0, "", "DiplomacyWindowResDropdown_Scrollable")
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowResDropdown_Scroll", 0, 0, 160, 100)
	XGUIEng.ShowWidget("DiplomacyWindowResDropdown_Scroll", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowResDropdown_Scroll", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DiplomacyWindowResDropdown", "DiplomacyWindowResDropdown_DropBG", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowResDropdown_DropBG", 0, 0, 160, 100)
	XGUIEng.ShowWidget("DiplomacyWindowResDropdown_DropBG", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowResDropdown_DropBG", 0, true, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowResDropdown_DropBG", 0, 0.75, 0.4000000059604645, 0.15000000596046448, 0.4000000059604645)
	XGUIEng.SetMaterialTexture("DiplomacyWindowResDropdown_DropBG", 0, "data\\graphics\\textures\\gui\\bg_windowcomplete.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowResDropdown_DropBG", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("DiplomacyWindow", "DiplomacyWindowPlayers", "DiplomacyStatusFriendly")
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayers", 0, 0, 900, 414)
	XGUIEng.ShowWidget("DiplomacyWindowPlayers", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayers", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("DiplomacyWindowPlayers", "DiplomacyWindowSelectors", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowSelectors", 56.5, 16, 785, 340)
	XGUIEng.ShowWidget("DiplomacyWindowSelectors", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowSelectors", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateContainerWidgetChild("DiplomacyWindowSelectors", "DiplomacyWindowPlayer", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayer", 0, 0, 785, 42)
	XGUIEng.ShowWidget("DiplomacyWindowPlayer", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayer", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerColorChange", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerColorChange", 304, 5, 32, 32)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerColorChange", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerColorChange", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowPlayerColorChange", 0)
	XGUIEng.HighLightButton("DiplomacyWindowPlayerColorChange", 0)
	CppLogic.UI.ButtonOverrideActionFunc("DiplomacyWindowPlayerColorChange", function() AdvancedUI.GUIAction_ColorChange() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorChange", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorChange", 0, 255, 255, 255, 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorChange", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorChange", 1, 202, 202, 202, 86)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorChange", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorChange", 2, 100, 100, 100, 100)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorChange", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorChange", 3, 155, 155, 155, 100)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorChange", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorChange", 4, 155, 155, 155, 100)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorChange", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorChange", 10, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerColorChange", true)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerColorFrame", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerColorFrame", 304, 5, 32, 32)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerColorFrame", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerColorFrame", 10, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorFrame", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerColorFrame", 0, "data\\graphics\\textures\\gui\\window_bg32x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorFrame", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateStaticTextWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerName", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerName", 3, 5, 258.5, 32)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerName", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerName", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerName", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerName", 0, "data\\graphics\\textures\\gui\\window_bg258x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerName", 0, 0, 0, 0, 128)
	CppLogic.UI.WidgetSetFont("DiplomacyWindowPlayerName", "data\\menu\\fonts\\medium11bold.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DiplomacyWindowPlayerName", 8)
	XGUIEng.SetText("DiplomacyWindowPlayerName", "", 1)
	XGUIEng.SetTextColor("DiplomacyWindowPlayerName", 255, 255, 255, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerName", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DiplomacyWindowPlayerName", function() AdvancedUI.GUIUpdate_DiplomacyPlayerName() end)
	XGUIEng.SetLinesToPrint("DiplomacyWindowPlayerName", 0, 0)
	CppLogic.UI.StaticTextWidgetSetLineDistanceFactor("DiplomacyWindowPlayerName", 0)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerSetAlly", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerSetAlly", 395.25, 4, 35, 35)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerSetAlly", 0)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerSetAlly", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowPlayerSetAlly", 0)
	XGUIEng.HighLightButton("DiplomacyWindowPlayerSetAlly", 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetAlly", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetAlly", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetAlly", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetAlly", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetAlly", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetAlly", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetAlly", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetAlly", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetAlly", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetAlly", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetAlly", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetAlly", 10, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerSetAlly", true)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerSetNeutral", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerSetNeutral", 356.25, 4, 35, 35)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerSetNeutral", 0)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerSetNeutral", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowPlayerSetNeutral", 0)
	XGUIEng.HighLightButton("DiplomacyWindowPlayerSetNeutral", 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetNeutral", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetNeutral", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetNeutral", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetNeutral", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetNeutral", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetNeutral", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetNeutral", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetNeutral", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetNeutral", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetNeutral", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetNeutral", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetNeutral", 10, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerSetNeutral", true)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerSetHostile", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerSetHostile", 316.25, 4, 35, 35)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerSetHostile", 0)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerSetHostile", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowPlayerSetHostile", 0)
	XGUIEng.HighLightButton("DiplomacyWindowPlayerSetHostile", 0)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetHostile", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetHostile", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetHostile", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetHostile", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetHostile", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetHostile", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetHostile", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetHostile", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetHostile", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetHostile", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSetHostile", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSetHostile", 10, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerSetHostile", true)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerSelect", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerSelect", 341, 5, 32, 32)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerSelect", 0)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerSelect", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowPlayerSelect", 0)
	XGUIEng.HighLightButton("DiplomacyWindowPlayerSelect", 0)
	CppLogic.UI.ButtonOverrideActionFunc("DiplomacyWindowPlayerSelect", function() AdvancedUI.GUIAction_SelectPlayer() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSelect", 0, 0, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerSelect", 0, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSelect", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSelect", 1, 0.25, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerSelect", 1, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSelect", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSelect", 2, 0.5, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerSelect", 2, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSelect", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSelect", 3, 0, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerSelect", 3, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSelect", 3, 128, 128, 128, 128)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSelect", 4, 0.75, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerSelect", 4, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSelect", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerSelect", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerSelect", 10, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerSelect", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DiplomacyWindowPlayerSelect", function() AdvancedUI.GUIUpdate_SelectPlayer() end)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerMPResourceAmount", "CppLogic::Mod::UI::TextInputCustomWidget", nil, 4, 0, 0, 0,
													   -1073741824, 100, "", "")
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerMPResourceAmount", 610, 5, 120, 31)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerMPResourceAmount", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerMPResourceAmount", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateTextButtonWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerMPResourceName", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerMPResourceName", 440, 5, 160, 31)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerMPResourceName", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerMPResourceName", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowPlayerMPResourceName", 0)
	XGUIEng.HighLightButton("DiplomacyWindowPlayerMPResourceName", 0)
	CppLogic.UI.ButtonOverrideActionFunc("DiplomacyWindowPlayerMPResourceName", function() AdvancedUI.GUIAction_DiplomacyResType() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceName", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceName", 0, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceName", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceName", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceName", 1, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_hi.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceName", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceName", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceName", 2, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_sel.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceName", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceName", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceName", 3, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_in.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceName", 3, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceName", 4, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceName", 4, "data\\graphics\\textures\\gui\\dropdown\\dropmenudown187x32_akt.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceName", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetFont("DiplomacyWindowPlayerMPResourceName", "data\\menu\\fonts\\medium11bold.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DiplomacyWindowPlayerMPResourceName", 6)
	XGUIEng.SetText("DiplomacyWindowPlayerMPResourceName", "Type", 1)
	XGUIEng.SetTextColor("DiplomacyWindowPlayerMPResourceName", 255, 255, 255, 255)
	CppLogic.UI.TextButtonSetCenterText("DiplomacyWindowPlayerMPResourceName", true)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerMPResourceName", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DiplomacyWindowPlayerMPResourceName", function() AdvancedUI.GUIUpdate_DiplomacyResType() end)
	CppLogic.UI.ContainerWidgetCreateTextButtonWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerMPResourceSend", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerMPResourceSend", 753, 5, 32, 32)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerMPResourceSend", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerMPResourceSend", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowPlayerMPResourceSend", 0)
	XGUIEng.HighLightButton("DiplomacyWindowPlayerMPResourceSend", 0)
	CppLogic.UI.ButtonOverrideActionFunc("DiplomacyWindowPlayerMPResourceSend", function() AdvancedUI.GUIAction_DiploSendRes() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceSend", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceSend", 0, "data\\graphics\\textures\\gui\\trade_ok.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceSend", 0, 200, 200, 200, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceSend", 1, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceSend", 1, "data\\graphics\\textures\\gui\\trade_ok.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceSend", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceSend", 2, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceSend", 2, "data\\graphics\\textures\\gui\\trade_ok.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceSend", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceSend", 3, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceSend", 3, "data\\graphics\\textures\\gui\\trade_ok.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceSend", 3, 128, 128, 128, 128)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerMPResourceSend", 4, 0.6100000143051147, 0, 0.20000000298023224, 0.10000000149011612)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerMPResourceSend", 4, "data\\graphics\\textures\\gui\\trade_ok.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerMPResourceSend", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetSetFont("DiplomacyWindowPlayerMPResourceSend", "data\\menu\\fonts\\standard10.met")
	CppLogic.UI.WidgetSetStringFrameDistance("DiplomacyWindowPlayerMPResourceSend", 0)
	XGUIEng.SetText("DiplomacyWindowPlayerMPResourceSend", "", 1)
	XGUIEng.SetTextColor("DiplomacyWindowPlayerMPResourceSend", 0, 0, 0, 255)
	CppLogic.UI.TextButtonSetCenterText("DiplomacyWindowPlayerMPResourceSend", true)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowPlayerMPResourceSend", true)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerColorRender", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerColorRender", 304, 5, 32, 32)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerColorRender", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerColorRender", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerColorRender", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerColorRender", 0, 81, 85, 255, 255)
	CppLogic.UI.ContainerWidgetCreateStaticWidgetChild("DiplomacyWindowPlayer", "DiplomacyWindowPlayerOpponentState", nil)
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowPlayerOpponentState", 267, 5, 32, 32)
	XGUIEng.ShowWidget("DiplomacyWindowPlayerOpponentState", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowPlayerOpponentState", 0, false, false)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowPlayerOpponentState", 0, 0, 0, 1, 1)
	XGUIEng.SetMaterialTexture("DiplomacyWindowPlayerOpponentState", 0, "graphics\\textures\\gui\\window_status_hostile.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowPlayerOpponentState", 0, 255, 255, 255, 255)
	CppLogic.UI.ContainerWidgetCreateCustomWidgetChild("DiplomacyWindowPlayers", "DiplomacyWindowScroll", "CppLogic::Mod::UI::AutoScrollCustomWidget", nil, 0, 0, 0, 0, 0, 0, "",
													   "DiplomacyWindowPlayer")
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowScroll", 0, 0, 900, 414)
	XGUIEng.ShowWidget("DiplomacyWindowScroll", 1)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowScroll", 0, false, false)
	CppLogic.UI.ContainerWidgetCreateGFXButtonWidgetChild("DiplomacyWindow", "DiplomacyWindowFoW", "DiplomacyStatusFriendly")
	CppLogic.UI.WidgetSetPositionAndSize("DiplomacyWindowFoW", 64, 368, 32, 32)
	XGUIEng.ShowWidget("DiplomacyWindowFoW", 0)
	CppLogic.UI.WidgetSetBaseData("DiplomacyWindowFoW", 0, false, false)
	XGUIEng.DisableButton("DiplomacyWindowFoW", 0)
	XGUIEng.HighLightButton("DiplomacyWindowFoW", 0)
	CppLogic.UI.ButtonOverrideActionFunc("DiplomacyWindowFoW", function() AdvancedUI.GUIAction_ToggleFoW() end)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowFoW", 0, 0, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowFoW", 0, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowFoW", 0, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowFoW", 1, 0.25, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowFoW", 1, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowFoW", 1, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowFoW", 2, 0.5, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowFoW", 2, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowFoW", 2, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowFoW", 3, 0, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowFoW", 3, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowFoW", 3, 128, 128, 128, 128)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowFoW", 4, 0.75, 0.1875, 0.25, 0.0625)
	XGUIEng.SetMaterialTexture("DiplomacyWindowFoW", 4, "data\\graphics\\textures\\gui\\b_civil_keep.png")
	XGUIEng.SetMaterialColor("DiplomacyWindowFoW", 4, 255, 255, 255, 255)
	CppLogic.UI.WidgetMaterialSetTextureCoordinates("DiplomacyWindowFoW", 10, 0, 0, 1, 1)
	XGUIEng.SetMaterialColor("DiplomacyWindowFoW", 10, 255, 255, 255, 0)
	CppLogic.UI.WidgetSetUpdateManualFlag("DiplomacyWindowFoW", false)
	CppLogic.UI.WidgetOverrideUpdateFunc("DiplomacyWindowFoW", function() AdvancedUI.GUIUpdate_UpdateFoW() end)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowResDropdown_Scrollable", nil, false, false)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowPlayerColorChange", nil, false, false)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowPlayerSetAlly", nil, false, true)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowPlayerSetNeutral", nil, false, true)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowPlayerSetHostile", nil, false, true)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowPlayerSelect", nil, false, true)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowPlayerMPResourceName", nil, false, true)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowPlayerMPResourceSend", nil, false, true)
	CppLogic.UI.WidgetSetTooltipData("DiplomacyWindowFoW", nil, false, true)



	AdvancedUI.DoSaveScroll:Setup()
	AdvancedUI.LoadSaveScroll:Setup()
	AdvancedUI.MultiselectionScroll:Setup()
	AdvancedUI.DiplomacyPlayerScroll:Setup()
	AdvancedUI.DiplomacyResDropdown:Setup()
	AdvancedUI.DiplomacyResDropdown:SetupDropdownWidgets("DiplomacyWindowResDropdown", "DiplomacyWindowResDropdown_DropBG")

	AdvancedUI.InitMarketUI()

	AdvancedUI.ExtractTitleBuffer = {}

	if ModLoader.AdvancedUI.Settings.EntityStats then
		AdvancedUI.InitStatWidgets()
	end
	AdvancedUI.InitProductionQueueUI()
end

CppLogic.API.EnableScriptTriggerEval(true)
CppLogic.Logic.EnableResourceTriggers(true)
CppLogic.Logic.EnableResearchTriggers(true)
Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_MAP_STARTED, nil, "AdvancedUI.Init", 1)
Trigger.RequestTriggerBackup(Events.CPPLOGIC_EVENT_ON_SAVEGAME_LOADED, nil, "AdvancedUI.InitUI", 1)
