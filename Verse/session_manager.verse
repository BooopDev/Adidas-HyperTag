using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }

tag_spawn_pad := class(tag){}

player_data := class<unique>:
    Player:?player
    Agent:agent
    FortChar:fort_character
    RemovedEvent:event() = event(){}
    var IsSpectator:logic = false
    # Tagging
    var IsTagged:logic = false
    var Trail: ?trail_class = false
    # Ability
    var AbilityInUseLock: logic = false
    var ActiveAbility: ability_type_v2 = ability_type_v2.None
    var AbilityLevel: int = 1
    # UI
    var WidgetManager: widget_manager = widget_manager{}
    # Quests
    var ActiveQuestsCount: int = 0
    var QuestsInProgress:[]logic = for (Index := 0..QUESTS_COUNT) do false

    var WithinFactionDistrictID: int = 0

session_manager := class():
    var CoreOP: ?core_device = false

    Initialize(Core : core_device):void={
        if (CoreOP?.EnablePrint?) then Print("Session Manager")
        set CoreOP = option{Core}
        SetupPlayers()
    }

    SetupPlayers():void={
        if (Playspace := CoreOP?.GetPlayspace()):
            Playspace.ParticipantAddedEvent().Subscribe(RegisterPlayer)
            Playspace.ParticipantRemovedEvent().Subscribe(RemovePlayer)

            Agents := Playspace.GetParticipants()
            for (Agent : Agents) do RegisterPlayer(Agent)
    }

    RegisterPlayer(Agent: agent):void={
        if:
            Core := CoreOP?
            not Core.PlayerList[Agent]

            TeamCollection := Core.GetPlayspace().GetTeamCollection()
            Teams := TeamCollection.GetTeams()
            TeamCollection.AddToTeam[Agent, Teams[0]]

            NewPlayerData := player_data:
                Player := option {player[Agent]}
                Agent := Agent
                FortChar := Agent.GetFortCharacter[]

            set Core.PlayerList[Agent] = NewPlayerData
            Core.PersistenceManager.IncrementJoinCount[Agent] or void
        then:
            spawn. Core.ResetPlayerState(NewPlayerData)
            if (JoinCount := Core.PersistenceManager.GetJoinCount[Agent], JoinCount = 1):
                Core.FirstTimePopup.Show(Agent)
                Core.PersistenceManager.IncrementGoals[Agent, 3000] or void
                NewPlayerData.WidgetManager.RoleUI.UpdateGoalsText()
            
            Core.PersistenceManager.UpdateGold(Agent)

            #spawn {Core.WeaponCooldown.CooldownLoop(NewPlayerData)}
            Core.TaggingSystem.ScoringDeviceReset.Activate(Agent)
            if (Core.EnablePrint?) then Print("SM: "+ A2M(Agent) + " registered")
            NewPlayerData.WidgetManager.Initialize(Core, NewPlayerData)
            Core.AbilitiesManager.SetActiveAbility(NewPlayerData.Agent, ability_type_v2.None)
            #Core.QuestManager.LoadNextQuest(NewPlayerData)
            spawn {Core.AccoladeManager.StartXPTimer(NewPlayerData)}

            if (Core.RoundManager.RoundInProgress?):
                Core.RoundManager.GameplayMusicPlayer.Register(Agent)
            else:
                Core.RoundManager.IntermissionMusicPlayer.Register(Agent)
                
            Core.TrailManager.SetDefaultTrail(NewPlayerData)
            Core.TrailManager.LoadTrails(Agent)

            #Core.Quest2Manager.BeginQuests(Core, NewPlayerData)

            # Debug Code
            # if (Core.PersistenceManager.IncrementCelebrityXP[Agent, 900001]){}
            # if (Core.PersistenceManager.IncrementFactionXP[Agent, 1, 900001]){}
            # if (Core.PersistenceManager.IncrementFactionXP[Agent, 2, 900001]){}
            # if (Core.PersistenceManager.IncrementFactionXP[Agent, 3, 900001]){}
            # if (Core.PersistenceManager.IncrementFactionXP[Agent, 4, 900001]){}
            # if (Core.PersistenceManager.IncrementGoals[Agent, 900001]){}
            # Core.PersistenceManager.UpdateGold(Agent)
            # for (i := 0..99). if (Core.PersistenceManager.IncrementCrowns[Agent]){}
            # NewPlayerData.WidgetManager.RoleUI.UpdateGoalsText()
            # NewPlayerData.WidgetManager.RoleUI.UpdateCrownsText()
    }

    RemovePlayer(Agent: agent):void={
        if:
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
        then:
            var NewList:[agent]player_data = map{}
            for (Key -> Value : Core.PlayerList, Key <> Agent):
                set NewList = ConcatenateMaps(NewList, map{Key => Value})
            set Core.PlayerList = NewList
            PlayerData.RemovedEvent.Signal()
            if (CoreOP?.EnablePrint?) then Print("SM: " + A2M(Agent) + " removed")
            if (NewList.Length <= 0). Core.EngGameDevice.Activate(Agent)
    }