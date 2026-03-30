using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }
using { /Verse.org/Colors }
using { /Verse.org/Simulation/Tags }

custom_districts := enum{None , Downtown, Financial, Rebel, Shopping}
custom_faction := enum{None , Residents, Brokers, Backline}

(Faction: custom_faction).ToID():int={
    case (Faction):
        custom_faction.None => return 0
        custom_faction.Residents => return 1 # Downtown
        custom_faction.Brokers => return 2 # Financial
        custom_faction.Backline => return 3 # Rebel
}

(District: custom_districts).ToID():int={
    case (District):
        custom_districts.Downtown => return 1 # Downtown
        custom_districts.Financial => return 2 # Financial
        custom_districts.Rebel => return 3 # Rebel
        custom_districts.Shopping => return 4
        _ => return 0
}

FactionFromID(ID: int):custom_faction={
    case (ID):
        0 => return custom_faction.None
        1 => return custom_faction.Residents
        2 => return custom_faction.Brokers
        3 => return custom_faction.Backline
        _ => return custom_faction.None
}

DistrictFromFaction(Faction: custom_faction):custom_districts={
    case (Faction):
        custom_faction.Residents => return custom_districts.Downtown
        custom_faction.Brokers => return custom_districts.Financial 
        custom_faction.Backline => return custom_districts.Rebel
        _ => return custom_districts.None
}

(Faction: custom_faction).ToString():string={
    case (Faction):
        custom_faction.None => return "None"
        custom_faction.Residents => return "Residents"
        custom_faction.Brokers => return "Brokers"
        custom_faction.Backline => return "Backline"
}

(District: custom_districts).ToString():string={
    case (District):
        custom_districts.None => return "None"
        custom_districts.Downtown => return "Downtown"
        custom_districts.Financial => return "Financial"
        custom_districts.Rebel => return "Rebel"
        custom_districts.Shopping => return "Shopping"
}

quest2_manager := class<concrete>:
    var CoreOP:?core_device = false

    @editable FactionTriggers: []volume_device = array{
        volume_device{},volume_device{},volume_device{},volume_device{}
    }

    @editable var ResetDebug: button_device = button_device{}
    @editable var ResetFaction: button_device = button_device{}

    var QuestDB: quest2_database = quest2_database{}

    Initialize(Core : core_device):void={
        if (CoreOP?.EnablePrint?) then Print("Quest2 Manager")
        set CoreOP = option{Core}
        set QuestDB = quest2_database{} 

        ResetDebug.InteractedWithEvent.Subscribe(ResetProgressDebug)
        ResetFaction.InteractedWithEvent.Subscribe(ResetFactionDebug)

        if:
            Downtown := FactionTriggers[0]
            Financial := FactionTriggers[1]
            Rebel := FactionTriggers[2]
            Shopping := FactionTriggers[3]
        then:
            Downtown.AgentEntersEvent.SubscribeAgent(TrackFactionLocation, 1)
            Financial.AgentEntersEvent.SubscribeAgent(TrackFactionLocation, 2)
            Rebel.AgentEntersEvent.SubscribeAgent(TrackFactionLocation, 3)
            Shopping.AgentEntersEvent.SubscribeAgent(TrackFactionLocation, 4)
    }

    TrackFactionLocation(Agent: agent, District: int):void={
        if:
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
        then:
            set PlayerData.WithinFactionDistrictID = District
            Print(A2M(Agent) + S2M("QUEST: entered district {District}"))
    }

    AwardQuestReward(PlayerData: player_data, Quest: quest2, Part: int):void={
        if:
            Core := CoreOP?
            SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
        then:
            if:
                Currency := Quest.RewardAmountCurrency?
                case (Part):
                    1 => Core.PersistenceManager.IncrementGoals[PlayerData.Agent, Currency(0)]
                    2 => Core.PersistenceManager.IncrementGoals[PlayerData.Agent, Currency(1)]
                    _ => {}

            if: 
                XP := Quest.RewardAmountXP?
                case (Part):
                    1 => Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, XP(0)]
                    2 => Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, XP(1)]
                    _ => {}

            if: 
                RepTuple := Quest.RewardAmountRep?
                var Rep: int = 0
                case (Part):
                    1 => set Rep = RepTuple(0) 
                    2 => set Rep = RepTuple(1)
                    _ => {}
                case (SaveData.FactionIndex):
                    0 => {}
                    1 => Core.PersistenceManager.IncrementFactionXP[PlayerData.Agent, 1, Rep]
                    2 => Core.PersistenceManager.IncrementFactionXP[PlayerData.Agent, 2, Rep]
                    3 => Core.PersistenceManager.IncrementFactionXP[PlayerData.Agent, 3, Rep] 
                    4 => Core.PersistenceManager.IncrementFactionXP[PlayerData.Agent, 4, Rep] 
                    _ => {}

            PlayerData.WidgetManager.RoleUI.UpdateGoalsText()
            PlayerData.WidgetManager.RoleUI.UpdateCrownsText()
            PlayerData.WidgetManager.RoleUI.UpdateIsRunnerText()
    }

    BeginQuests(Core: core_device, PlayerData: player_data):void={
        var SaveData: player_save_data = Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)

        # Rotate quests if needed
        CurrentTime := Int[GetSecondsSinceEpoch()] or 0
        if (CurrentTime - SaveData.LastDailyQuestRotation > Epoch24Hours):
            if(Core.PersistenceManager.RotateDailyQuests[PlayerData.Agent]){}
            set SaveData = Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)

        # Pick Quests
        TutorialQuestID := SaveData.CompletedTutorialQuests
        DailyQuestID := Mod[SaveData.DailyQuestOffset, QuestDB.DailyQuests.Length] or 0
        Print("Daily {SaveData.DailyQuestOffset} / {QuestDB.DailyQuests.Length}")



        # Spawn Quests
        if (TutorialQuest := QuestDB.TutorialQuests[TutorialQuestID]):
            Print("Starting Tutorial quest ID {TutorialQuestID}")
            case (TutorialQuestID):
                0 => spawn { Quest_Tutorial_Earn_Score_1(Core, PlayerData, TutorialQuest) }
                1 => spawn { Quest_Tutorial_Use_Ability(Core, PlayerData, TutorialQuest) }
                2 => spawn { Quest_Tutorial_Upgrade_Ability(Core, PlayerData, TutorialQuest) }
                3 => spawn { Quest_Tutorial_Earn_Score_2(Core, PlayerData, TutorialQuest) }
                4 => spawn { Quest_Tutorial_Use_Two_Different_Abilities(Core, PlayerData, TutorialQuest) }
                5 => spawn { Quest_Daily_Upgrade_Ability_N_Times(Core, PlayerData, TutorialQuest) }
                _ => {Print("ERROR, TUTORIAL QUEST OUT OF BOUNDS, MAYBE DONE? {TutorialQuestID}")}
        else:
            Print("ERROR: TutorialQuestID WAS OUT OF BOUNDS {TutorialQuestID}", ?Color := MakeColorFromHex("#F4599A"))

        BeginFactionQuest(Core, PlayerData)

        if (DailyQuest := QuestDB.DailyQuests[DailyQuestID]):
            Print("Starting Daily quest ID {DailyQuestID}")
            case (DailyQuestID):
                0 => spawn { Quest_Daily_Earn_Score_InDistrict(Core, PlayerData, DailyQuest, custom_districts.Downtown) }
                1 => spawn { Quest_Daily_Earn_Score_InDistrict(Core, PlayerData, DailyQuest, custom_districts.Financial) }
                2 => spawn { Quest_Daily_Earn_Score_InDistrict(Core, PlayerData, DailyQuest, custom_districts.Rebel) }
                3 => spawn { Quest_Daily_Earn_Score_InDistrict(Core, PlayerData, DailyQuest, custom_districts.Shopping) }
                4 => spawn { Quest_Daily_Earn_Score(Core, PlayerData, DailyQuest) }
                5 => spawn { Quest_Daily_Tag_N_Runners(Core, PlayerData, DailyQuest) }
                6 => spawn { Quest_Daily_Upgrade_Ability_N_Times(Core, PlayerData, DailyQuest) }
                7 => spawn { Quest_Daily_Pick_Grappler_N_Times(Core, PlayerData, DailyQuest) }
                8 => spawn { Quest_Daily_Pick_Grenade_N_Times(Core, PlayerData, DailyQuest) }
                9 => spawn { Quest_Daily_Stay_Next_To_Runner_For_N(Core, PlayerData, DailyQuest) }
                _ => {Print("ERROR, DAILY QUEST OUT OF BOUNDS {DailyQuestID}")}
        else:
            Print("ERROR: DailyQuestID WAS OUT OF BOUNDS {DailyQuestID}", ?Color := MakeColorFromHex("#F4599A"))
    }

    BeginFactionQuest(Core: core_device, PlayerData: player_data):void={
        var SaveData: player_save_data = Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)

        if (SaveData.FactionIndex = 0) then return # Not part of a faction
        if (SaveData.FactionDailyQuestPart2Done?) then return # Done todays quest already

        FactionQuestID := Mod[SaveData.DailyQuestOffset, QuestDB.FactionQuests.Length] or 0
        Print("Faction {SaveData.DailyQuestOffset} / {QuestDB.FactionQuests.Length}")

        if (FactionQuest := QuestDB.FactionQuests[FactionQuestID]):
            Print("Starting Faction quest ID {FactionQuestID}")
            case (FactionQuestID):
                0 => spawn { Quest_Faction_Use_Faction_Ability_N_Times(Core, PlayerData, FactionQuest) }
                1 => spawn { Quest_Faction_Use_Ability_In_Faction_District(Core, PlayerData, FactionQuest) }
                2 => spawn { Quest_Faction_Replanish_Grapple_In_District(Core, PlayerData, FactionQuest) }
                3 => spawn { Quest_Faction_Replanish_Grenade_In_District(Core, PlayerData, FactionQuest) }
                4 => spawn { Quest_Faction_Upgrade_Ability_In_District(Core, PlayerData, FactionQuest) }
                5 => spawn { Quest_Faction_Earn_Score_In_Your_District(Core, PlayerData, FactionQuest) }
                6 => spawn { Quest_Faction_Stay_Next_To_Runner_For_N_In_District(Core, PlayerData, FactionQuest) }
                7 => spawn { Quest_Faction_Tag_N_Times_In_District(Core, PlayerData, FactionQuest) }
                _ => {Print("ERROR, FACTION QUEST OUT OF BOUNDS {FactionQuestID}")}
        else:
            Print("ERROR: FactionQuestID WAS OUT OF BOUNDS {FactionQuestID}", ?Color := MakeColorFromHex("#F4599A"))
    }


    <# Boring Helpers #>
    ResetProgressDebug(Agent: agent):void={
        spawn { ResetProgressDebugSuspends(Agent) }
    }

    ResetProgressDebugSuspends(Agent: agent)<suspends>:void={
        if:
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
            PlayerOpt := player[Agent]
        then:
            Print(S2M("Reset data for ") + A2M(Agent))
            QuestDB.Event_Stop_All_Quests.Signal(option { PlayerOpt })
            Sleep(0.2)
            if(Core.PersistenceManager.ResetQuestsDebug[PlayerData.Agent]){}
            Core.Quest2Manager.BeginQuests(Core, PlayerData)
    }

    ResetFactionDebug(Agent: agent):void={
        spawn { ResetFactionDebugSuspends(Agent) }
    }

    ResetFactionDebugSuspends(Agent: agent)<suspends>:void={
        if:
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
            PlayerOpt := player[Agent]
        then:
            Print(S2M("Reset data for faction ") + A2M(Agent))
            QuestDB.Event_Stop_All_Faction_Quests.Signal(option { PlayerOpt })
            Sleep(0.2)
            if(Core.PersistenceManager.ResetFactionDebug[PlayerData.Agent]){}
    }