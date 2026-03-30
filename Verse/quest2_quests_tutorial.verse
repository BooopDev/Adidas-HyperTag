using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

# Earn 500 Skill Score by being\nclose to a runner or tagging them
Quest_Tutorial_Earn_Score_1(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB

    var Goal: int = Quest.Target(0)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot,
        Quest.DescriptionText(0), Goal)
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)

    # Loop
    race:
        block:
            loop:
                Result: tuple(?player, int) = QuestDB.Event_Earned_SkillScore.Await()
                if (Player := PlayerData.Player?, OtherPlayer := Result(0)?, Player = OtherPlayer):
                    set CurrentValue += Result(1)
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)
                    # Save Progress
                    if(Core.PersistenceManager.IncrementCompletedTutorialQuest[PlayerData.Agent]){}
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, 1)
                    # Start Next Quest
                    if (TutorialQuest := QuestDB.TutorialQuests[1]):
                        spawn {Quest_Tutorial_Use_Ability(Core, PlayerData, TutorialQuest)}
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

# Use your ability three times during a round
Quest_Tutorial_Use_Ability(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB

    var Goal: int = Quest.Target(0)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot,
        Quest.DescriptionText(0), Goal)
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)

    # Loop
    race:
        block:
            loop:
                Player: player = Core.AbilitiesManager.AbilityUsedEvent.Await()
                if (OtherPlayer := PlayerData.Player?, Player = OtherPlayer):
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)
                    # Save Progress
                    if(Core.PersistenceManager.IncrementCompletedTutorialQuest[PlayerData.Agent]){}
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, 1)
                    # Start Next Quest
                    if (TutorialQuest := QuestDB.TutorialQuests[2]):
                        spawn {Quest_Tutorial_Upgrade_Ability(Core, PlayerData, TutorialQuest)}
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


# Upgrade your ability at an upgrade station one time
Quest_Tutorial_Upgrade_Ability(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB

    var Goal: int = Quest.Target(0)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot,
        Quest.DescriptionText(0), Goal)
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)

    # Loop
    race:
        block:
            loop:
                Player: player = Core.AbilitiesManager.AbilityUpgradedEvent.Await()
                if (OtherPlayer := PlayerData.Player?, Player = OtherPlayer):
                    set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)
                    # Save Progress
                    if(Core.PersistenceManager.IncrementCompletedTutorialQuest[PlayerData.Agent]){}
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, 1)
                    # Start Next Quest
                    if (TutorialQuest := QuestDB.TutorialQuests[3]):
                        spawn {Quest_Tutorial_Earn_Score_2(Core, PlayerData, TutorialQuest)}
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


# Earn 2000 Skill Score by being\nclose to a runner or tagging them
Quest_Tutorial_Earn_Score_2(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB

    var Goal: int = Quest.Target(0)
    var CurrentValue: int = 0

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot,
        Quest.DescriptionText(0), Goal)
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)

    # Loop
    race:
        block:
            loop:
                Result: tuple(?player, int) = QuestDB.Event_Earned_SkillScore.Await()
                if (Player := PlayerData.Player?, OtherPlayer := Result(0)?, Player = OtherPlayer):
                    set CurrentValue += Result(1)
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, 1)
                    # Save Progress
                    if(Core.PersistenceManager.IncrementCompletedTutorialQuest[PlayerData.Agent]){}
                    # Start Next Quest
                    if (TutorialQuest := QuestDB.TutorialQuests[4]):
                        spawn {Quest_Tutorial_Use_Two_Different_Abilities(Core, PlayerData, TutorialQuest)}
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

# Use two different abilities during a round
Quest_Tutorial_Use_Two_Different_Abilities(Core: core_device, PlayerData: player_data, Quest: quest2)<suspends>:logic={
    Sleep(1.0)
    QuestDB := Core.Quest2Manager.QuestDB

    var Goal: int = Quest.Target(0)
    var CurrentValue: int = 0

    var LastUsedAbility: ability_type_v2 = ability_type_v2.None

    # Update UI
    PlayerData.WidgetManager.QuestUI.UpdateData(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot,
        Quest.DescriptionText(0), Goal)
    PlayerData.WidgetManager.QuestUI.UpdateCounter(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, 0, Goal)
    PlayerData.WidgetManager.QuestUI.Show(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)

    # Loop
    race:
        block:
            loop:
                Player: player = Core.AbilitiesManager.AbilityUsedEvent.Await()
                if (OtherPlayer := PlayerData.Player?, Player = OtherPlayer):
                    # If non None ability was used and its different from last used ability
                    if (LastUsedAbility <> ability_type_v2.None, LastUsedAbility <> PlayerData.ActiveAbility):
                        set CurrentValue += 1
                    # Set last used ability to ability used (other then None)
                    if (LastUsedAbility = ability_type_v2.None, PlayerData.ActiveAbility <> ability_type_v2.None):
                        set LastUsedAbility = PlayerData.ActiveAbility
                        set CurrentValue += 1
                PlayerData.WidgetManager.QuestUI.UpdateCounter(
                    PlayerData.WidgetManager.QuestUI.TutorialQuestSlot, CurrentValue, Goal
                )
                if (CurrentValue >= Goal): 
                    # Hide UI
                    PlayerData.WidgetManager.QuestUI.Hide(PlayerData.WidgetManager.QuestUI.TutorialQuestSlot)
                    # Save Progress
                    if(Core.PersistenceManager.IncrementCompletedTutorialQuest[PlayerData.Agent]){}
                    # Reward
                    Core.Quest2Manager.AwardQuestReward(PlayerData, Quest, 1)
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
