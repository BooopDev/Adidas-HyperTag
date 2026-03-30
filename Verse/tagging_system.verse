using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Teams }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /Verse.org/Random }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }


tag_runner_token_spawn := class(tag){}

tag_player_reference_p1 := class(tag){}
tag_player_reference_p2 := class(tag){}
tag_player_reference_p3 := class(tag){}

runner_data := class:
    @editable Volume:volume_device = volume_device{}
    @editable Prop:cinematic_sequence_device = cinematic_sequence_device{}
    @editable ExplosiveDevice:explosive_device = explosive_device{}
    @editable Beacon:beacon_device = beacon_device{}
    @editable ProxVolume:volume_device = volume_device{}
    FreeEvent:event() = event(){}
    var PlayerData:?player_data = false
    
runner_token := class:
    @editable Collectiable: collectible_object_device = collectible_object_device{}
    @editable Beacon: beacon_device = beacon_device{}
    @editable BeaconBeam: beacon_device = beacon_device{}
    @editable Model: creative_prop = creative_prop{}

tagging_system := class:

    @editable RunnerDataArray:[]runner_data = array{}
    @editable AddEffectArray:[]visual_effect_powerup_device = array{}
    @editable RemoveEffectArray:[]visual_effect_powerup_device = array{}
    @editable HUDMessage:hud_message_device = hud_message_device{}
    @editable ChaserMesage:hud_message_device = hud_message_device{}
    @editable RunnerTokens: []runner_token = array{}
    MaxRunners: int = 4
    TagDelay:float = 3.0
    RunnerRatio:int = 8 # For Every N Players there is 1 Runner 
    var RunnerPointAmount:int = 0 # Set by score device
    var ChaserPointAmount:int = 0 # Set by score device:w 
    var TagPointAmount:int = 0 
    var CoreOP:?core_device = false
    var ChaserTeamOP:?team = false
    var RunnerTeamOP:?team = false
    var TeamCollectionOP:?fort_team_collection = false
    var RunnerSpawnTokenPositions: []vector3 = array{}
    var PlayerReferenceTopOne: []player_reference_device = array{} 
    var PlayerReferenceTopTwo: []player_reference_device = array{} 
    var PlayerReferenceTopThree: []player_reference_device = array{} 
    var TagsCountThisRound: int = 0
    var SortedPlayers: []tuple(agent, int) = array{}

    @editable ScoringDeviceRunner: score_manager_device = score_manager_device{}
    @editable ScoringDeviceChaser: score_manager_device = score_manager_device{}
    @editable ScoringDeviceTag: score_manager_device = score_manager_device{}
    @editable ScoringDeviceReset: score_manager_device = score_manager_device{}

    Initialize(Core:core_device):void={
        if (CoreOP?.EnablePrint?) then Print("Tagging System")
        set CoreOP = option{Core}
        for (Token : RunnerTokens). Token.Collectiable.CollectedEvent.SubscribeAgent(RunnerTokenCollected, Token)
        TeamCollection := Core.GetPlayspace().GetTeamCollection()
        Teams := TeamCollection.GetTeams()
        if:
            ChaserTeam := Teams[0]
            RunnerTeam := Teams[1]
        then:
            set ChaserTeamOP = option{ChaserTeam}
            set RunnerTeamOP = option{RunnerTeam}
            set TeamCollectionOP = option{TeamCollection}
        spawn. PointGlobalLoop()
        spawn. ScoreboardGlobalLoop()

        TaggedRunnerSpawnPoints := Core.FindCreativeObjectsWithTag(tag_runner_token_spawn{})
        set RunnerSpawnTokenPositions = for:
            TaggedRunnerSpawnPoint : TaggedRunnerSpawnPoints
            RunnerSpawnPoint := creative_object[TaggedRunnerSpawnPoint]
        do:
            RunnerSpawnPoint.GetTransform().Translation

        set RunnerPointAmount = ScoringDeviceRunner.GetScoreAward()
        set ChaserPointAmount = ScoringDeviceChaser.GetScoreAward()
        set TagPointAmount = ScoringDeviceTag.GetScoreAward() 
        # Player Reference Devices
        TaggedPlayerReferenceP1s := Core.FindCreativeObjectsWithTag(tag_player_reference_p1{})
        for:
            TaggedPlayerReferenceP1 : TaggedPlayerReferenceP1s
            PlayerReferenceP1 := player_reference_device[TaggedPlayerReferenceP1]
        do:
            set PlayerReferenceTopOne += array { PlayerReferenceP1 }

        TaggedPlayerReferenceP2s := Core.FindCreativeObjectsWithTag(tag_player_reference_p2{})
        for:
            TaggedPlayerReferenceP2 : TaggedPlayerReferenceP2s
            PlayerReferenceP2 := player_reference_device[TaggedPlayerReferenceP2]
        do:
            set PlayerReferenceTopTwo += array { PlayerReferenceP2 }

        TaggedPlayerReferenceP3s := Core.FindCreativeObjectsWithTag(tag_player_reference_p3{})
        for:
            TaggedPlayerReferenceP3 : TaggedPlayerReferenceP3s
            PlayerReferenceP3 := player_reference_device[TaggedPlayerReferenceP3]
        do:
            set PlayerReferenceTopThree += array { PlayerReferenceP3 }
    }

    ChooseRunners():void={
        FreeAllRunners()

        ExpectedRunners := Max(Min(Floor(CoreOP?.NonSpectatorList().Length / RunnerRatio) or 0, RunnerDataArray.Length), 1)
        PlayerDataArray := for (PlayerData:CoreOP?.NonSpectatorList()) do PlayerData
        ShuffledPlayerDataArray := Shuffle(PlayerDataArray)
        if (CoreOP?.EnablePrint?) then Print ("Expected:{ExpectedRunners}")
        for (Index -> PlayerData:ShuffledPlayerDataArray, Index < ExpectedRunners):
            if (CoreOP?.EnablePrint?) then Print("Created")
            CreateRunner(PlayerData)
    }

    CreateRunner(PlayerData:player_data):void={
        ExistingRunnerData := for (RunnerData:RunnerDataArray, PlayerData = RunnerData.PlayerData?) do RunnerData

        if:
            ExistingRunnerData.Length = 0
            RunnerData := GetAvailableRunnerData[]
            TeamCollectionOP?.AddToTeam[PlayerData.Agent, RunnerTeamOP?]
        then:
            for (Effect:AddEffectArray) do Effect.Pickup(PlayerData.Agent)
            set RunnerData.PlayerData = option{PlayerData}
            set PlayerData.IsTagged = true
            HUDMessage.Show(PlayerData.Agent)
            RunnerData.Beacon.Enable()

            if (Trail := PlayerData.Trail?) then Trail.Vfx.Pickup(PlayerData.Agent)

            PlayerData.WidgetManager.FameStatUI.UpdateFameAmount(TagPointAmount)
            ScoringDeviceTag.Activate(PlayerData.Agent)

            spawn {RunnerLoop(PlayerData, RunnerData)}
        else:
            if (CoreOP?.EnablePrint?) then Print("Runner Data Unavailable")
    }

    SwapRunner(PlayerData:player_data, RunnerData:runner_data):void={
        TeamCollectionOP?.AddToTeam[RunnerData.PlayerData?.Agent, ChaserTeamOP?] or void
        TeamCollectionOP?.AddToTeam[PlayerData.Agent, RunnerTeamOP?] or void
        
        PlayerData.WidgetManager.FameStatUI.UpdateFameAmount(TagPointAmount)
        ScoringDeviceTag.Activate(PlayerData.Agent)

        if (OldRunnerPlayerData := RunnerData.PlayerData?):
            for (Effect:RemoveEffectArray) do Effect.Pickup(OldRunnerPlayerData.Agent)
            set OldRunnerPlayerData.IsTagged = false
            HUDMessage.Hide(OldRunnerPlayerData.Agent)
            ChaserMesage.Show(OldRunnerPlayerData.Agent)
            if (Trail := OldRunnerPlayerData.Trail?) then Trail.VfxClear.Pickup(OldRunnerPlayerData.Agent)
            if (Core := CoreOP?):
                Core.Quest2Manager.QuestDB.Event_PlayerTaggedARunner.Signal(PlayerData.Player, OldRunnerPlayerData.Player)

        for (Effect:AddEffectArray) do Effect.Pickup(PlayerData.Agent)
        if (Trail := PlayerData.Trail?) then Trail.Vfx.Pickup(PlayerData.Agent)

        set RunnerData.PlayerData = option{PlayerData}
        set PlayerData.IsTagged = true
        HUDMessage.Show(PlayerData.Agent)

        spawn {ApplyKnockback(PlayerData, RunnerData.ExplosiveDevice)}
        spawn {RunnerLoop(PlayerData, RunnerData)}
    }

    BalanceTeams():void={
        Runners := for (RunnerData:RunnerDataArray, PlayerData := RunnerData.PlayerData?) do PlayerData
        Chasers := for (PlayerData:CoreOP?.NonSpectatorList(), not Runners.Find[PlayerData]) do PlayerData
        ExpectedRunners := Max(Min(Floor(CoreOP?.NonSpectatorList().Length / RunnerRatio) or 0, RunnerDataArray.Length), 1)
        Delta := ExpectedRunners - Runners.Length
        
        if (Delta > 0, Chasers.Length > 0):
            ShuffledChasers := Shuffle(Chasers)
            for (Index -> PlayerData:ShuffledChasers, Index < Delta) do CreateRunner(PlayerData)
    }

    RunnerLoop(PlayerData:player_data, RunnerData:runner_data)<suspends>:void={
        if (Core := CoreOP?) then Core.AccoladeManager.BootCollected.Award(PlayerData.Agent)

        PlayerData.WidgetManager.RoleUI.UpdateIsRunnerText()
        race:
            block:
                PlayerData.RemovedEvent.Await()
                ResetRunnerData(RunnerData, PlayerData)
                BalanceTeams()
            RunnerData.FreeEvent.Await()
            VolumeCheck(RunnerData, PlayerData)
            LoopCheck(RunnerData, PlayerData)
            TeleportPropLoop(RunnerData, PlayerData)
            #PointLoop(RunnerData, PlayerData)
        PlayerData.WidgetManager.RoleUI.UpdateIsRunnerText()
    }

    CompareScores<public>(A:tuple(agent, int), B:tuple(agent, int))<computes><decides>:void=
        A(1) > B(1)

    ScoreboardGlobalLoop()<suspends>:void={
        if(Core := CoreOP?):
            loop:
                race:
                    block:
                        Core.RoundManager.RoundEnded.Await()
                    block:
                        Core.RoundManager.RoundStarted.Await()
                        loop:
                            if (not Core.RoundManager.RoundInProgress?). break
                            UpdateLeaderboard(Core)
                            Sleep(0.5)
    }

    UpdateLeaderboard(Core: core_device):void={
        UnsortedPlayers: []tuple(agent, int) = for (Player : Core.NonSpectatorList()):
            (Player.Agent, Player.WidgetManager.FameStatUI.Fame)
        set SortedPlayers = SortBy(UnsortedPlayers, CompareScores)
        if (Tuple := SortedPlayers[0]):
            for (PlayerReference : PlayerReferenceTopOne):
                PlayerReference.Clear()
                PlayerReference.Register(Tuple(0))
        if (Tuple := SortedPlayers[1]):
            for (PlayerReference : PlayerReferenceTopTwo):
                PlayerReference.Clear()
                PlayerReference.Register(Tuple(0))
        if (Tuple := SortedPlayers[2]):
            for (PlayerReference : PlayerReferenceTopThree):
                PlayerReference.Clear()
                PlayerReference.Register(Tuple(0))
    }

    PointGlobalLoop()<suspends>:void={ # Should take roughly 5.5 mins to score 1000 points
        if(Core := CoreOP?):
            loop:
                race:
                    block:
                        Core.RoundManager.RoundEnded.Await()
                    block:
                        Core.RoundManager.RoundStarted.Await()
                        loop:
                            RunnerVolumes := for:
                                Runner : RunnerDataArray
                                PlayerData := Runner.PlayerData?
                                Core.RoundManager.RoundInProgress?
                            do:
                                PlayerData.WidgetManager.FameStatUI.UpdateFameAmount(RunnerPointAmount)
                                ScoringDeviceRunner.Activate(PlayerData.Agent)
                                Core.Quest2Manager.QuestDB.Event_Scored_Point.Signal(PlayerData.Player)
                                Runner.ProxVolume
                                
                            for (Player : Core.NonSpectatorList(), not Player.IsTagged?, Core.RoundManager.RoundInProgress?):
                                var WithinVolume: logic = false
                                for (Volume : RunnerVolumes, Volume.IsInVolume[Player.Agent]). set WithinVolume = true
                                if (WithinVolume?):
                                    Player.WidgetManager.FameStatUI.UpdateFameAmount(ChaserPointAmount)
                                    ScoringDeviceChaser.Activate(Player.Agent)
                                    Core.Quest2Manager.QuestDB.Event_Scored_Point.Signal(Player.Player)
                            Sleep(0.2)
    }

    VolumeCheck(RunnerData:runner_data, CurrentPlayerData:player_data)<suspends>:void={
        Sleep(TagDelay)

        TaggablePlayerDataArray := for:
            Agent:RunnerData.Volume.GetAgentsInVolume()
            PlayerData := CoreOP?.NonSpectatorList()[Agent]
            not PlayerData = CurrentPlayerData
            not PlayerData.IsTagged?
        do:
            PlayerData

        if (PlayerData := TaggablePlayerDataArray[0]):
            SwapRunner(PlayerData, RunnerData)
        else:
            Sleep(Inf)
    }

    LoopCheck(RunnerData:runner_data, CurrentPlayerData:player_data)<suspends>:void={
        Sleep(TagDelay)
        loop:
            Agent := RunnerData.Volume.AgentEntersEvent.Await()
            if:
                PlayerData := CoreOP?.NonSpectatorList()[Agent]
                not PlayerData = CurrentPlayerData
                not PlayerData.IsTagged?
            then:
                SwapRunner(PlayerData, RunnerData)
                break
    }

    TeleportPropLoop(RunnerData:runner_data, TagPlayerData:player_data)<suspends>:void={
        loop:
            Transform := TagPlayerData.FortChar.GetTransform()
            RunnerData.Prop.TeleportTo[Transform.Translation, rotation{}] or void
            Sleep(0.0)
    }

    FreeAllRunners():void={
        for (RunnerData:RunnerDataArray, PlayerData := RunnerData.PlayerData?):
            ResetRunnerData(RunnerData, PlayerData)
    }

    FreeRunner(PlayerData:player_data):void={
        for (RunnerData:RunnerDataArray, PlayerData = RunnerData.PlayerData?):
            ResetRunnerData(RunnerData, PlayerData)
    }
    
    ResetRunnerData(RunnerData:runner_data, PlayerData:player_data):void={
        RunnerData.FreeEvent.Signal()
        for (Effect:RemoveEffectArray) do Effect.Pickup(PlayerData.Agent)
        if (Trail := PlayerData.Trail?) then Trail.VfxClear.Pickup(PlayerData.Agent)
        set PlayerData.IsTagged = false
        HUDMessage.Hide(PlayerData.Agent)
        RunnerData.Beacon.Disable()
        TeamCollectionOP?.AddToTeam[RunnerData.PlayerData?.Agent, ChaserTeamOP?] or void
        set RunnerData.PlayerData = false
    }

    ApplyKnockback(NewChaserData:player_data, Explosive:explosive_device)<suspends>:void={
        Explosive.TeleportTo[NewChaserData.FortChar.GetTransform()] or void
        DelayTicks(2)
        Explosive.Explode(NewChaserData.Agent)
        Explosive.Reset()
    }

    GetAvailableRunnerData()<transacts><decides>:runner_data={
        AvailableRunnerData := for (RunnerData:RunnerDataArray, not RunnerData.PlayerData?) do RunnerData
        return AvailableRunnerData[0]
    }

    SpawnRunnerTokens():void={
        ExpectedRunners := Max(Min((Floor(CoreOP?.NonSpectatorList().Length / RunnerRatio) or 0) + 1, RunnerDataArray.Length), 1)
        Print("Expected Runners {ExpectedRunners}")
        ShuffledTokenPositions := Shuffle(RunnerSpawnTokenPositions) 
        
        for (TokenIndex -> Token : RunnerTokens, TokenIndex < ExpectedRunners):
            Token.Model.Show()
            if (Token.Model.TeleportTo[ShuffledTokenPositions[TokenIndex], rotation{}]){}
            Token.Beacon.Enable()
            Token.BeaconBeam.Enable()
            Token.Collectiable.Show()
            Token.Collectiable.RespawnForAll()
    }
    
    RemoveRunnerTokens():void={
        for (Token : RunnerTokens):
            Token.Beacon.Disable()
            Token.BeaconBeam.Disable()
            Token.Collectiable.Hide()
            Token.Model.Hide()
            if (Token.Model.TeleportTo[vector3{X:=0.0,Y:=0.0,Z:=-1000.0}, rotation{}]){}
    }

    RunnerTokenCollected(Agent: agent, RunnerToken: runner_token):void={
        if (PlayerData := CoreOP?.NonSpectatorList()[Agent]):
            RunnerToken.Beacon.Disable()
            RunnerToken.BeaconBeam.Disable()
            RunnerToken.Collectiable.Hide()
            RunnerToken.Model.Hide()
            if (RunnerToken.Model.TeleportTo[vector3{X:=0.0,Y:=0.0,Z:=-1000.0}, rotation{}]){}
            CreateRunner(PlayerData)
        else:
            RunnerToken.Collectiable.RespawnForAll()
    }
