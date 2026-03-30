using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

# TODO
# Use [faction] ability [times] times
Quest_Faction_Use_Faction_Ability_N_Times(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        "Use faction ability {Goal} times",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    # Loop
    race:
        block:
            loop:
                Player: player = Core.AbilitiesManager.AbilityUsedEvent.Await()
                if (OtherPlayer := PlayerData.Player?, Player = OtherPlayer):
                    case (PlayerData.ActiveAbility):
                        ability_type_v2.Bubble => set CurrentValue += 1
                        ability_type_v2.SuperDash => set CurrentValue += 1
                        ability_type_v2.Staircase => set CurrentValue += 1
                        _ => {}
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Use_Faction_Ability_N_Times(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}


# Use an ability in\n[faction] district
Quest_Faction_Use_Ability_In_Faction_District(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    District := FactionFromID(SaveData.FactionIndex)
    if (District = 0) then return false
    DistrictID := District.ToID()

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        "Use faction ability in\n{District.ToString()} district",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    # Loop
    race:
        block:
            Sleep(0.0)
            loop:
                OtherPlayer: player = Core.AbilitiesManager.AbilityUsedEvent.Await()
                if:
                    Player := PlayerData.Player?
                    Player = OtherPlayer
                    PlayerData.WithinFactionDistrictID = DistrictID
                then:
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Use_Ability_In_Faction_District(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}




# TODO
# Replenish grapple in\n[faction] district
Quest_Faction_Replanish_Grapple_In_District(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    District := FactionFromID(SaveData.FactionIndex)
    if (District = 0) then return false
    DistrictID := District.ToID()

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        "Replenish grapple in\n{District.ToString()} district",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    # Loop
    race:
        block:
            Sleep(0.0)
            loop:
                Agent: agent = QuestDB.Event_Picked_Grappler.Await()
                if:
                    Player := PlayerData.Player?
                    OtherPlayer := player[Agent]
                    Player = OtherPlayer
                    PlayerData.WithinFactionDistrictID = DistrictID
                then:
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Replanish_Grapple_In_District(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}

# TODO
# Pick up a grenade in\n[faction] district
Quest_Faction_Replanish_Grenade_In_District(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    District := FactionFromID(SaveData.FactionIndex)
    if (District = 0) then return false
    DistrictID := District.ToID()

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        "Replenish grenade in\n{District.ToString()} district",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    # Loop
    race:
        block:
            Sleep(0.0)
            loop:
                Agent: agent = QuestDB.Event_Picked_Grenade.Await()
                if:
                    Player := PlayerData.Player?
                    OtherPlayer := player[Agent]
                    Player = OtherPlayer
                    PlayerData.WithinFactionDistrictID = DistrictID
                then:
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Replanish_Grenade_In_District(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}


# TODO
# Upgrade your ability [times] times\nin [faction] district
Quest_Faction_Upgrade_Ability_In_District(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    District := FactionFromID(SaveData.FactionIndex)
    if (District = 0) then return false
    DistrictID := District.ToID()

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        "Upgrade ability in\n{District.ToString()} district {Goal} times",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    # Loop
    race:
        block:
            Sleep(0.0)
            loop:
                Player: player = Core.AbilitiesManager.AbilityUpgradedEvent.Await()
                if:
                    OtherPlayer := PlayerData.Player?
                    Player = OtherPlayer
                    PlayerData.WithinFactionDistrictID = DistrictID
                then:
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Upgrade_Ability_In_District(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}


# TODO
# Earn [amount] Skill Score in\n[faction] district
Quest_Faction_Earn_Score_In_Your_District(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    District := FactionFromID(SaveData.FactionIndex)
    if (District = 0) then return false
    DistrictID := District.ToID()

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        "Earn {Goal} Skill Score in\n{District.ToString()} district",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    # Loop
    race:
        block:
            loop:
                Result: tuple(?player, int) = QuestDB.Event_Earned_SkillScore.Await()
                if:
                    Player := PlayerData.Player?
                    OtherPlayer := Result(0)?
                    Player = OtherPlayer
                    PlayerData.WithinFactionDistrictID = DistrictID
                then:
                    set CurrentValue += Result(1)
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Earn_Score_In_Your_District(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}


# TODO
# Stay as a runner or close to\none for [amount] minutes in\n[faction] district
Quest_Faction_Stay_Next_To_Runner_For_N_In_District(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    District := FactionFromID(SaveData.FactionIndex)
    if (District = 0) then return false
    DistrictID := District.ToID()

    #DescriptionText1 := Stay as a runner or close to one\nfor 4 minutes
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        if (QuestPart = 1) then "Stay as a runner or close to one\nfor 2 minutes in {District.ToString()} district" 
        else "Stay as a runner or close to one\nfor 3 minutes in {District.ToString()} district",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    var Ticker: int = 0 # When this reaches 5 we add 1 second to counter (200ms scoring ticks)
    # Loop
    race:
        block:
            loop:
                OtherPlayerOP: ?player = QuestDB.Event_Scored_Point.Await()
                if (Player := PlayerData.Player?, OtherPlayer := OtherPlayerOP?, Player = OtherPlayer, PlayerData.WithinFactionDistrictID = DistrictID):
                    set Ticker += 1
                    if (Ticker >= 5):
                        set CurrentValue += 1
                        set Ticker = 0
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Stay_Next_To_Runner_For_N_In_District(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}



# TODO
# Tag a runner [amount] times\nin [faction] district
Quest_Faction_Tag_N_Times_In_District(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.FactionDailyQuestPart2Done?) then return false
    if (SaveData.FactionDailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    District := FactionFromID(SaveData.FactionIndex)
    if (District = 0) then return false
    DistrictID := District.ToID()

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.FactionQuestSlot,
        "Tag runner {Goal} times in\n{District.ToString()} district",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.FactionQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)

    # Loop
    race:
        block:
            loop:
                Result: tuple(?player, ?player) = QuestDB.Event_PlayerTaggedARunner.Await()
                if:
                    Player := PlayerData.Player?
                    NewRunner := Result(0)?
                    OldRunner := Result(1)?
                    Player = NewRunner
                    PlayerData.WithinFactionDistrictID = DistrictID
                then:
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.FactionQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkFactionDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Faction_Tag_N_Times_In_District(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkFactionDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Faction_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.FactionQuestSlot)
                    return false
    return true
}