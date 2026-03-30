using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

# Earn 5000 Skill Score in\nthe Downtown district
# Earn 5000 Skill Score in\nthe Financial district
# Earn 5000 Skill Score in\nthe Rebel district
# Earn 5000 Skill Score in\nthe Shopping district
Quest_Daily_Earn_Score_InDistrict(Core: core_device, PlayerData: player_data, Quest: quest2, District: custom_districts)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.DailyQuestPart2Done?) then return false
    if (SaveData.DailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    DistrictID := District.ToID()

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.DailyQuestSlot,
        "Earn {Goal} Skill Score in\n{District.ToString()} district",
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.DailyQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)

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
                    PlayerData.WidgetManager.QuestUI.DailyQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Daily_Earn_Score_InDistrict(Core, PlayerData, Quest, District)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
    return true
}


# Earn 10000 Skill Score
Quest_Daily_Earn_Score(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.DailyQuestPart2Done?) then return false
    if (SaveData.DailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.DailyQuestSlot,
        if (QuestPart = 1) then Quest.DescriptionText(0) else Quest.DescriptionText(1),
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.DailyQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)

    # Loop
    race:
        block:
            loop:
                Result: tuple(?player, int) = QuestDB.Event_Earned_SkillScore.Await()
                if (Player := PlayerData.Player?, OtherPlayer := Result(0)?, Player = OtherPlayer):
                    set CurrentValue += Result(1)
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.DailyQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Daily_Earn_Score(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
    return true
}


# Tag 3 runners
Quest_Daily_Tag_N_Runners(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.DailyQuestPart2Done?) then return false
    if (SaveData.DailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.DailyQuestSlot,
        if (QuestPart = 1) then Quest.DescriptionText(0) else Quest.DescriptionText(1),
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.DailyQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)

    # Loop
    race:
        block:
            loop:
                Result: tuple(?player, ?player) = QuestDB.Event_PlayerTaggedARunner.Await()
                if (Player := PlayerData.Player?, NewRunner := Result(0)?, OldRunner := Result(1)?, Player = NewRunner):
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.DailyQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Daily_Earn_Score(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
    return true
}


# Upgrade your ability 3 time
Quest_Daily_Upgrade_Ability_N_Times(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.DailyQuestPart2Done?) then return false
    if (SaveData.DailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.DailyQuestSlot,
        if (QuestPart = 1) then Quest.DescriptionText(0) else Quest.DescriptionText(1),
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.DailyQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)

    # Loop
    race:
        block:
            loop:
                Player: player = Core.AbilitiesManager.AbilityUpgradedEvent.Await()
                if (OtherPlayer := PlayerData.Player?, Player = OtherPlayer):
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.DailyQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Daily_Upgrade_Ability_N_Times(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
    return true
}


# TODO
# Replenish grapple as a Runner\n7 times
Quest_Daily_Pick_Grappler_N_Times(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.DailyQuestPart2Done?) then return false
    if (SaveData.DailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.DailyQuestSlot,
        if (QuestPart = 1) then Quest.DescriptionText(0) else Quest.DescriptionText(1),
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.DailyQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)

    race:
        block:
            loop:
                Agent: agent = QuestDB.Event_Picked_Grappler.Await()
                if (Player := PlayerData.Player?, OtherPlayer := player[Agent], Player = OtherPlayer):
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.DailyQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Daily_Pick_Grappler_N_Times(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
    return true
}


# TODO
# Pick up a grenade as a Runner\n7 times
Quest_Daily_Pick_Grenade_N_Times(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.DailyQuestPart2Done?) then return false
    if (SaveData.DailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.DailyQuestSlot,
        if (QuestPart = 1) then Quest.DescriptionText(0) else Quest.DescriptionText(1),
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.DailyQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)

    race:
        block:
            loop:
                Agent: agent = QuestDB.Event_Picked_Grenade.Await()
                if (Player := PlayerData.Player?, OtherPlayer := player[Agent], Player = OtherPlayer):
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.DailyQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Daily_Stay_Next_To_Runner_For_N(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
    return true
}


# Stay as a runner or close to one\nfor 4 minutes
Quest_Daily_Stay_Next_To_Runner_For_N(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB
    SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
    var QuestPart: int = 1
    # Restore completion progress
    if (SaveData.DailyQuestPart2Done?) then return false
    if (SaveData.DailyQuestPart1Done?) then set QuestPart = 2

    var Goal: int = if (QuestPart = 1) then Quest.Target(0) else Quest.Target(1)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(
        PlayerData.WidgetManager.QuestUI.DailyQuestSlot,
        if (QuestPart = 1) then Quest.DescriptionText(0) else Quest.DescriptionText(1),
        Goal
    )
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.DailyQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)

    var Ticker: int = 0 # When this reaches 5 we add 1 second to counter (200ms scoring ticks)
    # Loop
    race:
        block:
            loop:
                OtherPlayerOP: ?player = QuestDB.Event_Scored_Point.Await()
                if (Player := PlayerData.Player?, OtherPlayer := OtherPlayerOP?, Player = OtherPlayer):
                    set Ticker += 1
                    if (Ticker >= 5):
                        set CurrentValue += 1
                        set Ticker = 0
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.DailyQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.DailyQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, QuestPart)
                    if (QuestPart = 1): # Start part 2
                        if(Core.PersistenceManager.MarkDailyPart1Done[PlayerData.Agent]){}
                        spawn {Quest_Daily_Stay_Next_To_Runner_For_N(Core, PlayerData, Quest)}
                    # Done with Faciton quests for today
                    if (QuestPart = 2) then if(Core.PersistenceManager.MarkDailyPart2Done[PlayerData.Agent]){}
                    break
        block:
            PlayerData.RemovedEvent.Await()
            return false
        block:
            loop:
                PlayerOpt: ?player = QuestDB.Event_Stop_All_Quests.Await() 
                if (Player := PlayerData.Player?, OtherPlayer := PlayerOpt?, Player = OtherPlayer):
                    return false
    return true
}



