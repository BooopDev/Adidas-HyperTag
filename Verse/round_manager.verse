using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

round_manager := class<concrete>:

    @editable SkipIntermissionButton:button_device = button_device{}
    @editable SirenAudioPlayer:audio_player_device = audio_player_device{}
    @editable GrenadeItemGranter:item_granter_device = item_granter_device{}
    @editable OverdriveGranter:item_granter_device = item_granter_device{}
    @editable GrappleGliderGranter:item_granter_device = item_granter_device{}
    @editable GrappleGloveGranter:item_granter_device = item_granter_device{}
    @editable GrenadeButtons:[]button_device = array{}
    @editable GrapplerButtons:[]button_device = array{}
    @editable GrenadeMachines:[]creative_prop = array{}
    @editable IntermissionMusicPlayer:audio_player_device = audio_player_device{}
    @editable GameplayMusicPlayer:audio_player_device = audio_player_device{}

    @editable AnalyticsMatchesCounter: analytics_device = analytics_device{}
    @editable BootChangedCounter0to5: analytics_device = analytics_device{}
    @editable BootChangedCounter6to10: analytics_device = analytics_device{}
    @editable BootChangedCounter11to15: analytics_device = analytics_device{}
    @editable BootChangedCounter16to20: analytics_device = analytics_device{}
    @editable BootChangedCounter21to30: analytics_device = analytics_device{}
    @editable BootChangedCounter31plus: analytics_device = analytics_device{}

    @editable ItemGrantedDance: analytics_device = analytics_device{}
    @editable ItemGrantedAdrenalin: analytics_device = analytics_device{}
    @editable ItemGrantedImpulse: analytics_device = analytics_device{}
    @editable ItemGrantedSmoke: analytics_device = analytics_device{}
    @editable ItemGrantedIce: analytics_device = analytics_device{}
    @editable ItemGrantedApple: analytics_device = analytics_device{}
    @editable ItemGrantedGrappleGloves: analytics_device = analytics_device{}
    @editable ItemGrantedGrapplerGlider: analytics_device = analytics_device{}

    @editable CLSMaster: cinematic_sequence_device = cinematic_sequence_device{}

    var CoreOP:?core_device = false
    var CurrentRound:int = 0
    var RoundInProgress:logic = false
    var RemainingTime:float = 0.0
    var CurrentItemIndex:int = 0
    var VendingMachineMaterial : MI_WeaponIcon_Grenade_material = MI_WeaponIcon_Grenade_material{}
    var GrenadeReadyMap:[agent]int = map{}
    var GrenadeIndexList:[]int = array{}
    UpdateTimerEvent:event(message) = event(message){}
    RoundEnded:event() = event(){}
    RoundStarted:event() = event(){}
    ScoreGoalReached:event() = event(){}

    IntermissionTime:int = 20
    RoundWarmupTime:int = 15
    RoundTime:int = 420
    GrenadeDelayTime:int = 10

    Initialize(Core:core_device):void={
        set CoreOP = option{Core}
        for (Prop:GrenadeMachines) do Prop.SetMaterial(VendingMachineMaterial, ?Index := 1)
        for (Button:GrenadeButtons) do Button.InteractedWithEvent.Subscribe(OnGrenadeButtonPressed)
        for (Button:GrapplerButtons) do Button.InteractedWithEvent.Subscribe(OnGrapplerButtonPressed)
    }

    OnGrapplerButtonPressed(Agent:agent):void={
        if (Core := CoreOP?):
            Core.Quest2Manager.QuestDB.Event_Picked_Grappler.Signal(Agent)
    }

    OnGrenadeButtonPressed(Agent:agent):void={
        if (not GrenadeReadyMap[Agent], set GrenadeReadyMap[Agent] = 0){}

        if (GrenadeReadyMap[Agent] = 0):
            # if (CurrentItemIndex = 1):
            #     OverdriveGranter.CycleToNextItem(Agent)
            # else if (CurrentItemIndex = 7):
            #     GrappleGliderGranter.GrantItem(Agent)
            # else if (CurrentItemIndex = 6):
            #     GrappleGloveGranter.GrantItem(Agent)
            # else:
            case (GrenadeItemGranter.GetItemIndex()):
                #0 => ItemGrantedDance.Submit(Agent)
                0 => ItemGrantedAdrenalin.Submit(Agent)
                1 => ItemGrantedImpulse.Submit(Agent)
                2 => ItemGrantedSmoke.Submit(Agent)
                3 => ItemGrantedIce.Submit(Agent)
                #5 => ItemGrantedApple.Submit(Agent)
                #6 => ItemGrantedGrappleGloves.Submit(Agent)
                4 => ItemGrantedGrapplerGlider.Submit(Agent)
                _ => {}
            GrenadeItemGranter.GrantItem(Agent)
            if (Core := CoreOP?):
                Core.PersistenceManager.UpdateGold(Agent)
                Core.Quest2Manager.QuestDB.Event_Picked_Grenade.Signal(Agent)
            spawn {GrenadeDelay(Agent)}
        else if (Core := CoreOP?):
            Core.AbilitiesManager.AbilityMessage.Show(Agent, S2M("Vending Cooldown: {GrenadeReadyMap[Agent] or 0}"))
    }

    RandomizeGrenadeIndex():void={
        if (GrenadeIndexList.Length <= 0):
            set GrenadeIndexList = Shuffle(for (Index:= 0..5) do Index)

        set CurrentItemIndex = GrenadeIndexList[0] or 0
        set GrenadeIndexList = GrenadeIndexList.RemoveElement[0] or array{}

        for (Button:GrenadeButtons) do Button.SetInteractionText(S2M(ItemIndexToButtonString(CurrentItemIndex)))
        GrenadeItemGranter.SetNextItem(CurrentItemIndex)
        set VendingMachineMaterial.TextureSwitchIndex = CurrentItemIndex * 1.0
        Print("CurrentItem: {ItemIndexToButtonString(CurrentItemIndex)}")
        for (Thing:GrenadeIndexList) do Print("ItemsLeft: {ItemIndexToButtonString(Thing)}")
    }
    
    GrenadeDelay(Agent:agent)<suspends>:void={
        for (Index := 0..GrenadeDelayTime - 1):
            if (set GrenadeReadyMap[Agent] = GrenadeDelayTime - Index){}
            Sleep(1.0)
        if (set GrenadeReadyMap[Agent] = 0){}
    }

    StartGame()<suspends>:void={
        if (Core := CoreOP?). Core.TaggingSystem.RemoveRunnerTokens()
        for (PlayerData:CoreOP?.PlayerList) do PlayerData.WidgetManager.RoleUI.PhaseText.SetText(S2M("Waiting For Game To Start..."))

        race:
            Sleep(10.0)
            SkipIntermissionButton.InteractedWithEvent.Await()
        
        if (CoreOP?.EnablePrint?) then Print("Game Start End")
        
        spawn{StartIntermission(false)}
    }

    StartIntermission(ShowResults:logic)<suspends>:void={
        if (ShowResults?, CurrentRound > 0) then ShowResultsScreen()


        if (CoreOP?.NonSpectatorList().Length > 1):
            CLSMaster.SetPlaybackTime(0.0)
            CLSMaster.Play()
        else:
            CLSMaster.SetPlaybackTime(0.0)
            CLSMaster.Play()
            Sleep(0.01)
            CLSMaster.Stop()

        for (PlayerData:CoreOP?.PlayerList):
            PlayerData.WidgetManager.RoleUI.PhaseText.SetText(S2M("Intermission Phase"))
            GameplayMusicPlayer.Unregister(PlayerData.Agent)
            IntermissionMusicPlayer.Register(PlayerData.Agent)

        if (TaggingSystem := CoreOP?.TaggingSystem) then TaggingSystem.FreeAllRunners()

        race:
            RunTimer(IntermissionTime)
            SkipIntermissionButton.InteractedWithEvent.Await()
        
        if (CoreOP?.NonSpectatorList().Length > 1):
            Sleep(0.0)
            EndIntermission()
        else:
            spawn{StartIntermission(false)} # Repeat Intermission phase
    }

    EndIntermission():void={
        if (TaggingSystem := CoreOP?.TaggingSystem) then TaggingSystem.FreeAllRunners()
        HideResultsScreen()
        PlaySiren()
        if (CoreOP?.EnablePrint?) then Print("Intermission End")
        spawn{StartRoundWarmup()}
    }

    StartRoundWarmup()<suspends>:void={
        if (Core := CoreOP?):
            RandomizeGrenadeIndex()
            Core.SelectAbilityHUDMessage.SetText(S2M(ItemIndexToString(CurrentItemIndex)))
            Core.SelectAbilityHUDMessage.Show()
        set CurrentRound += 1
        set RoundInProgress = true
        for (PlayerData:CoreOP?.PlayerList):
            PlayerData.WidgetManager.DowntownShopUI.Hide()
            PlayerData.WidgetManager.FinancialShopUI.Hide()
            PlayerData.WidgetManager.RebelShopUI.Hide()
            PlayerData.WidgetManager.ShoppingShopUI.Hide()
            if (not PlayerData.IsSpectator?):
                PlayerData.WidgetManager.ShopUI.ShowInteractive()
            PlayerData.WidgetManager.RoleUI.PhaseText.SetText(S2M("Pre-Round Phase"))

        race:
            RunTimer(RoundWarmupTime)
            SkipIntermissionButton.InteractedWithEvent.Await()

        Sleep(0.0)
        EndRoundWarmup()
    }

    EndRoundWarmup():void={
        if (CoreOP?.EnablePrint?) then Print("Warmup End")
        for (PlayerData:CoreOP?.PlayerList) do PlayerData.WidgetManager.ShopUI.Hide()

        spawn{StartRound()}
    }

    StartRound()<suspends>:void={
        if (Core := CoreOP?):

            # Cleanup from previous round
            for (PlayerData : Core.PlayerList):
                Core.TaggingSystem.ScoringDeviceReset.Activate(PlayerData.Agent)
                GameplayMusicPlayer.Register(PlayerData.Agent)
                IntermissionMusicPlayer.Unregister(PlayerData.Agent)

            Core.RoundStartHUDMessage.Show()
            RoundStarted.Signal()
            #Core.TaggingSystem.ChooseRunners() # Not required since we use pickups now, not removing yet
            Core.TaggingSystem.SpawnRunnerTokens()

            for (PlayerData : Core.PlayerList):
                PlayerData.WidgetManager.RoleUI.UpdateIsRunnerText()
                PlayerData.WidgetManager.FameStatUI.Show()
                PlayerData.WidgetManager.ScoreboardUI.Show()
                PlayerData.WidgetManager.RoleUI.PhaseText.SetText(S2M(""))

            if (Agent := Core.GetAnyPlayer[]):
                AnalyticsMatchesCounter.Submit(Agent)
                PlayerCount := Core.GetPlayspace().GetPlayers().Length
                if (PlayerCount <= 5). Core.AnalyticsPlayersCount0to5.Submit(Agent)
                else if (PlayerCount <= 10). Core.AnalyticsPlayersCount6to10.Submit(Agent)
                else if (PlayerCount <= 20). Core.AnalyticsPlayersCount11to20.Submit(Agent)
                else. Core.AnalyticsPlayersCount21plus.Submit(Agent)

            race:
                RunTimer(RoundTime)
                SkipIntermissionButton.InteractedWithEvent.Await()
                ScoreGoalReached.Await()

            Sleep(0.0)
            EndRound()
    }

    EndRound():void={
        RoundEnded.Signal()
        if (TaggingSystem := CoreOP?.TaggingSystem) then TaggingSystem.FreeAllRunners()
        if (AbilitiesManager := CoreOP?.AbilitiesManager) then AbilitiesManager.AbilityLevelResetEveryone()

        if (Core := CoreOP?):
            Core.TaggingSystem.RemoveRunnerTokens()

        set RoundInProgress = false
        if (CoreOP?.EnablePrint?) then Print("Round End")

        for (PlayerData:CoreOP?.PlayerList):
            PlayerData.WidgetManager.FameStatUI.Hide()
            PlayerData.WidgetManager.ScoreboardUI.Hide()

        # Telemetry
        if (Core := CoreOP?, Agent := Core.GetAnyPlayer[]):
            TagCount := Core.TaggingSystem.TagsCountThisRound
            if (TagCount <= 5). BootChangedCounter0to5.Submit(Agent)
            else if (TagCount <= 10). BootChangedCounter6to10.Submit(Agent)
            else if (TagCount <= 15). BootChangedCounter11to15.Submit(Agent)
            else if (TagCount <= 20). BootChangedCounter16to20.Submit(Agent)
            else if (TagCount <= 30). BootChangedCounter21to30.Submit(Agent)
            else. BootChangedCounter31plus.Submit(Agent)

        # Cleanup
        if (Core := CoreOP?):
            Core.TaggingSystem.UpdateLeaderboard(Core)
            if (Tuple := Core.TaggingSystem.SortedPlayers[0], Agent := Tuple(0)):
                Print(A2M(Agent) + " Came First")
                Core.AccoladeManager.First.Award(Agent)
                Core.PersistenceManager.IncrementWins[Agent] or void
                Core.PersistenceManager.IncrementCrowns[Agent] or void

            for (PlayerData : Core.PlayerList):
                Fame := PlayerData.WidgetManager.FameStatUI.Fame

                DoAnalyticsShit(PlayerData.Agent, Fame, Core)

                PlayerData.WidgetManager.DowntownShopUI.Hide()
                PlayerData.WidgetManager.FinancialShopUI.Hide()
                PlayerData.WidgetManager.RebelShopUI.Hide()
                PlayerData.WidgetManager.ShoppingShopUI.Hide()

                Core.PersistenceManager.ConvertAndSaveFame(PlayerData)
                PlayerData.WidgetManager.RoleUI.UpdateGoalsText()
                PlayerData.WidgetManager.RoleUI.UpdateCrownsText()
                PlayerData.WidgetManager.RoleUI.UpdateIsRunnerText()
                PlayerData.WidgetManager.AbilityUI.Reset()
                for (Beacon : Core.AbilitiesManager.UpgradeAbiltyBeacon):
                    Beacon.RemoveAllFromShowList()

        TeleportPlayersToStartPositions()
        spawn{StartIntermission(true)}
    }

    ShowResultsScreen():void={
    }

    HideResultsScreen():void={
    }

    PlaySiren():void={
        SirenAudioPlayer.Play()
    }

    TeleportPlayersToStartPositions():void={
        if (Core := CoreOP?):
            var Index:int = 0
            ShuffledSpawners := Shuffle(Core.SpawnPads)
            for (PlayerData:CoreOP?.PlayerList, Player := PlayerData.Player?, Spawner := ShuffledSpawners[Index]):
                Spawner.Trigger(Player)
                spawn. Core.ResetPlayerState(PlayerData)
                set Index += 1
    }



    RunTimer(Time:int)<suspends>:void={
        defer:
            set RemainingTime = 0.0
            TimerText := S2M("{(RemainingTime + 0.00001).ToTime()}")
            UpdateTimerEvent.Signal(TimerText)

        set RemainingTime = Time * 1.0
        for (Index := 0..Time * 10):
                Sleep(0.1)
                set RemainingTime -= 0.1
                TimerText := S2M("{(RemainingTime + 0.00001).ToTime()}")
                UpdateTimerEvent.Signal(TimerText)
    }

    ItemIndexToString(Index:int):string={
        case (Index):
            #0 => "Vending Machine Randomized: Boogie Bomb"
            0 => "Vending Machine Randomized: Overdrive"
            1 => "Vending Machine Randomized: Impulse Grenade"
            2 => "Vending Machine Randomized: Smoke Grenade"
            3 => "Vending Machine Randomized: Chiller Grenade"
            #5 => "Vending Machine Randomized: Crash Pad"
            #6 => "Vending Machine Randomized: Grapple Gloves"
            4 => "Vending Machine Randomized: Grapple Glider"
            _ => ""
    }

    ItemIndexToButtonString(Index:int):string={
        case (Index):
            #0 => "Grab A Boogie Bomb!"
            0 => "Grab An Overdrive!"
            1 => "Grab An Impulse Grenade!"
            2 => "Grab A Smoke Grenade!"
            3 => "Grab A Chiller Grenade"
            #5 => "Grab A Crash Pad"
            #6 => "Grab Grapple Gloves"
            4 => "Grab A Grapple Glider"
            _ => ""
    }

    DoAnalyticsShit(Agent:agent, Fame:int, Core:core_device):void={
        if (Fame = 0). Core.AnalyticsFameEarned0.Submit(Agent)
        else if (Fame <= 50). Core.AnalyticsFameEarned50.Submit(Agent)
        else if (Fame <= 100). Core.AnalyticsFameEarned100.Submit(Agent)
        else if (Fame <= 150). Core.AnalyticsFameEarned150.Submit(Agent)
        else if (Fame <= 200). Core.AnalyticsFameEarned200.Submit(Agent)
        else if (Fame <= 250). Core.AnalyticsFameEarned250.Submit(Agent)
        else if (Fame <= 300). Core.AnalyticsFameEarned300.Submit(Agent)
        else if (Fame <= 350). Core.AnalyticsFameEarned350.Submit(Agent)
        else if (Fame <= 400). Core.AnalyticsFameEarned400.Submit(Agent)
        else if (Fame <= 450). Core.AnalyticsFameEarned450.Submit(Agent)
        else if (Fame <= 600). Core.AnalyticsFameEarned600.Submit(Agent)
        else if (Fame <= 1000). Core.AnalyticsFameEarned1000.Submit(Agent)
        else if (Fame <= 2000). Core.AnalyticsFameEarned2000.Submit(Agent)
        else if (Fame <= 3000). Core.AnalyticsFameEarned3000.Submit(Agent)
        else if (Fame <= 4000). Core.AnalyticsFameEarned4000.Submit(Agent)
        else if (Fame <= 5000). Core.AnalyticsFameEarned5000.Submit(Agent)
        else if (Fame <= 6000). Core.AnalyticsFameEarned6000.Submit(Agent)
        else if (Fame <= 7000). Core.AnalyticsFameEarned7000.Submit(Agent)
        else if (Fame <= 8000). Core.AnalyticsFameEarned8000.Submit(Agent)
        else if (Fame <= 9000). Core.AnalyticsFameEarned9000.Submit(Agent)
        else. Core.AnalyticsFameEarned10000.Submit(Agent)
    }