using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }
using { /Fortnite.com/Characters }

core_device := class(creative_device):
    @editable EngGameDevice: end_game_device = end_game_device{}

    @editable TagPlayerButton:button_device = button_device{}
    @editable FreePlayerButton:button_device = button_device{}

    @editable AbilitiesManager: abilities_manager = abilities_manager{}
    @editable TaggingSystem: tagging_system = tagging_system{}
    @editable RoundManager:round_manager = round_manager{}
    @editable WeaponCooldown:weapon_cooldown = weapon_cooldown{}
    @editable GiveGoalsButton:button_device = button_device{}
    @editable GiveXPButton:button_device = button_device{}
    @editable QuestManager: quest_manager = quest_manager{}
    @editable Quest2Manager: quest2_manager = quest2_manager{}
    @editable AccoladeManager:accolade_manager = accolade_manager{}
    @editable TrailManager:trail_manager = trail_manager{}
    
    @editable OpenShopButton: []button_device = array{}

    @editable RoundStartHUDMessage:hud_message_device = hud_message_device{}
    @editable SelectAbilityHUDMessage:hud_message_device = hud_message_device{}
    @editable UpgradeAbilityHUDMessage:hud_message_device = hud_message_device{}
    @editable FirstTimePopup:popup_dialog_device = popup_dialog_device{}
    
    @editable AnalyticsFameEarned0: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned50: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned100: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned150: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned200: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned250: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned300: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned350: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned400: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned450: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned600: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned1000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned1500: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned2000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned3000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned4000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned5000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned6000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned7000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned8000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned9000: analytics_device = analytics_device{}
    @editable AnalyticsFameEarned10000: analytics_device = analytics_device{}

    @editable AnalyticsPlayersCount0to5: analytics_device = analytics_device{}
    @editable AnalyticsPlayersCount6to10: analytics_device = analytics_device{}
    @editable AnalyticsPlayersCount11to20: analytics_device = analytics_device{}
    @editable AnalyticsPlayersCount21plus: analytics_device = analytics_device{}

    SessionManager: session_manager = session_manager{}
    @editable Spinner:spinner = spinner{}
    @editable PersistenceManager: persistence_manager = persistence_manager{}

    @editable DowntownFactionShopButton:button_device = button_device{}
    @editable DowntownPopupDevice:popup_dialog_device = popup_dialog_device{}

    @editable FinancialFactionShopButton:button_device = button_device{}
    @editable FinancialPopupDevice:popup_dialog_device = popup_dialog_device{}

    @editable RebelFactionShopButton:button_device = button_device{}
    @editable RebelPopupDevice:popup_dialog_device = popup_dialog_device{}

    @editable ShoppingFactionShopButton:button_device = button_device{}
    @editable ShoppingPopupDevice:popup_dialog_device = popup_dialog_device{}

    @editable SpectatorSwitch:switch_device = switch_device{}
    @editable SpectateClass:class_and_team_selector_device = class_and_team_selector_device{}
    @editable ResetClass:class_and_team_selector_device = class_and_team_selector_device{}

    var PlayerList: [agent]player_data = map{}
    @editable SpawnPads:[]trigger_device = array{}
    var EnablePrint:logic = true

    OnBegin<override>()<suspends>:void={
        if (EnablePrint?) then Print("Game Manager")
        
        for (ShopButton : OpenShopButton):
            ShopButton.InteractedWithEvent.Subscribe(OpenShopUIDev)

        #spawn {SharedTimerLoop(Self)} # Converts active timer to text, shared between players
        InitializeManagers()
        InitializeCallbacks()
        
        if (EnablePrint?) then Print("PlayerList: {PlayerList.Length}")
        RoundManager.StartGame()
    }

    InitializeManagers()<suspends>:void={
        #Quest2Manager.Initialize(Self)
        TrailManager.Initialize(Self)
        SessionManager.Initialize(Self)
        TaggingSystem.Initialize(Self)
        AbilitiesManager.Initialize(Self)
        RoundManager.Initialize(Self)
        Spinner.Initialize(Self)
        #WeaponCooldown.Initialize(Self)
        Sleep(1.0)
    }

    InitializeCallbacks():void={
        TagPlayerButton.InteractedWithEvent.Subscribe(TagPlayer)
        FreePlayerButton.InteractedWithEvent.Subscribe(FreeRunner)
        GiveGoalsButton.InteractedWithEvent.Subscribe(GiveGoals)
        GiveXPButton.InteractedWithEvent.Subscribe(GiveXP)
        SpectatorSwitch.TurnedOnEvent.Subscribe(SwitchToSpectateMode)
        SpectatorSwitch.TurnedOffEvent.Subscribe(SwitchToPlayerMode)

        DowntownFactionShopButton.InteractedWithEvent.SubscribeAgent(OpenFactionShop, 1)
        FinancialFactionShopButton.InteractedWithEvent.SubscribeAgent(OpenFactionShop, 2)
        RebelFactionShopButton.InteractedWithEvent.SubscribeAgent(OpenFactionShop, 3)
        ShoppingFactionShopButton.InteractedWithEvent.SubscribeAgent(OpenFactionShop, 4)

        DowntownPopupDevice.RespondingButtonEvent.SubscribePopup(OnPopupResponse, 1)
        FinancialPopupDevice.RespondingButtonEvent.SubscribePopup(OnPopupResponse, 2)
        RebelPopupDevice.RespondingButtonEvent.SubscribePopup(OnPopupResponse, 3)
        ShoppingPopupDevice.RespondingButtonEvent.SubscribePopup(OnPopupResponse, 4)
    }

    NonSpectatorList()<transacts>:[agent]player_data={
        var ValidPlayerListMap:[agent]player_data = map{}
        for (Agent -> PlayerData:PlayerList, not PlayerData.IsSpectator?):
            if(set ValidPlayerListMap[Agent] = PlayerData){}
        return ValidPlayerListMap
    }

    SwitchToSpectateMode(Agent:agent):void={
        if:
            Player := player[Agent]
            FortChar := Player.GetFortCharacter[]
            PlayerData := PlayerList[Player]
        then:
            set PlayerData.IsSpectator = true
            SpectateClass.ChangeClass(Agent)
            FortChar.Hide()
    }

    SwitchToPlayerMode(Agent:agent):void={
        if:
            Player := player[Agent]
            FortChar := Player.GetFortCharacter[]
            PlayerData := PlayerList[Player]
            AbilitiesManager.Class10
        then:
            set PlayerData.IsSpectator = false
            ResetClass.ChangeClass(Agent)
            FortChar.Show()
    }

    ResetPlayerState(PlayerData:player_data)<suspends>:void={
        Sleep(10.0)
        if (PlayerData.IsSpectator?):
            SwitchToSpectateMode(PlayerData.Agent)
        else:
            SwitchToPlayerMode(PlayerData.Agent)
    }

    TagPlayer(Agent:agent):void={
        if (PlayerData := PlayerList[Agent]):
            TaggingSystem.CreateRunner(PlayerData)
    }

    FreeRunner(Agent:agent):void={
        if (PlayerData := PlayerList[Agent]):
            TaggingSystem.FreeRunner(PlayerData)
    }

    GiveGoals(Agent:agent):void={
        RoundManager.RandomizeGrenadeIndex()
        if (PlayerData := PlayerList[Agent], PersistenceManager.IncrementGoals[Agent, 1000]):
            PersistenceManager.UpdateGold(Agent)
            PlayerData.WidgetManager.RoleUI.UpdateGoalsText()

        Print("{PersistenceManager.GetOrCreateSaveData(Agent).Goals}")
    }

    GiveXP(Agent:agent):void={
        if (PlayerData := PlayerList[Agent], PersistenceManager.IncrementCelebrityXP[Agent, 5000]):
        Print("{PersistenceManager.GetOrCreateSaveData(Agent).CelebrityXP}")
    }

    OpenShopUIDev(Agent: agent):void={
        if (Player := PlayerList[Agent]):
            Player.WidgetManager.ShopUI.ShowInteractive()
    }

    OpenFactionShop(Agent:agent, FactionIndex:int):void={
        if:
            PlayerData := PlayerList[Agent]
            SaveData := PersistenceManager.GetOrCreateSaveData(Agent)
        then:
            if (SaveData.FactionIndex = FactionIndex):
                case (FactionIndex):
                    1 => PlayerData.WidgetManager.DowntownShopUI.ShowInteractive()
                    2 => PlayerData.WidgetManager.FinancialShopUI.ShowInteractive()
                    3 => PlayerData.WidgetManager.RebelShopUI.ShowInteractive()
                    4 => PlayerData.WidgetManager.ShoppingShopUI.ShowInteractive()
                    _ => PlayerData.WidgetManager.DowntownShopUI.ShowInteractive()
            else:
                case (FactionIndex):
                    1 => DowntownPopupDevice.Show(Agent)
                    2 => FinancialPopupDevice.Show(Agent)
                    3 => RebelPopupDevice.Show(Agent)
                    4 => ShoppingPopupDevice.Show(Agent)
                    _ => DowntownPopupDevice.Show(Agent)
    }

    OnPopupResponse(Agent:agent, ButtonIndex:int, FactionIndex:int):void={
        if:
            PlayerData := PlayerList[Agent]
            ButtonIndex = 0
            SaveData := PersistenceManager.GetOrCreateSaveData(Agent)
            PersistenceManager.UpdateFactionIndex[Agent, FactionIndex]
            Player := player[Agent]
        then:
            #Quest2Manager.QuestDB.Event_Stop_All_Faction_Quests.Signal(option { Player })
            #Quest2Manager.BeginFactionQuest(Self, PlayerData)
            case (FactionIndex):
                1 => PlayerData.WidgetManager.DowntownShopUI.ShowInteractive()
                2 => PlayerData.WidgetManager.FinancialShopUI.ShowInteractive()
                3 => PlayerData.WidgetManager.RebelShopUI.ShowInteractive()
                4 => PlayerData.WidgetManager.ShoppingShopUI.ShowInteractive()
                _ => PlayerData.WidgetManager.DowntownShopUI.ShowInteractive()
    }

# Faction Index:
# 0 = none
# 1 = downtown
# 2 = financial
# 3 = rebel
# 4 = shopping