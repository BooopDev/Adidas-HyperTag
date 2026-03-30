using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

QuestTypeEnum := enum:
    None
    Q1_earn_500_fame
    Q2_use_ability_3_times
    Q3_upgrade_ability
    Q4_choose_ability
    Q5_earn_2000_fame
    Q6_use_2_abilities
    Q7_unlock_ability

quest := class:
    @editable RewardAmount: int = 0
    @editable NameTag: QuestTypeEnum = QuestTypeEnum.None
    @editable Tracker: tracker_device = tracker_device{};
    @editable Analytics: analytics_device = analytics_device{}

quest_manager := class<concrete>:
    var CoreOP:?core_device = false
    
    @editable Quests: []quest = array{}

    Initialize(Core : core_device):void={
        if (CoreOP?.EnablePrint?) then Print("Quest Manager")
        set CoreOP = option{Core}
    }

    LoadNextQuest(PlayerData: player_data):void={
        if (Core := CoreOP?):
            SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
            loop:
                var QuestsActivatedCount: int = PlayerData.ActiveQuestsCount # We want to have 2 active quests at a time
                var Index: int = 0
                for (Quest : SaveData.Quests):
                    if (QuestsActivatedCount >= 2). break
                    if (Quest? and not PlayerData.QuestsInProgress[Index]?):
                        if (set PlayerData.QuestsInProgress[Index] = true){}
                        spawn { TriggerQuestLoop(PlayerData, Index) }
                        set QuestsActivatedCount += 1
                        set PlayerData.ActiveQuestsCount += 1
                    set Index += 1
                break
    }

    TriggerQuestLoop(PlayerData: player_data, QuestID: int)<suspends>:void={
        Print(S2M("Quest started {QuestID} for ") + A2M(PlayerData.Agent))
        Sleep(2.0)
        
        case (QuestID):
            0 => spawn { Q1Loop(PlayerData) }
            1 => spawn { Q2Loop(PlayerData) }
            2 => spawn { Q3Loop(PlayerData) }
            3 => spawn { Q4Loop(PlayerData) }
            4 => spawn { Q5Loop(PlayerData) }
            5 => spawn { Q6Loop(PlayerData) }
            6 => spawn { Q7Loop(PlayerData) }
            _ => {}
    }

    # Q1_earn_500_fame
    # Earn 500 fame by being close to a runner or tagging them.
    Q1Loop(PlayerData: player_data)<suspends>:void={
        QuestID := 0
        if (Core := CoreOP?, Quest := Quests[QuestID], Player := PlayerData.Player?):
            race:
                block:
                    Quest.Tracker.Assign(PlayerData.Agent)
                    loop: # Wait for correct player to complete
                        QuestAgent := Quest.Tracker.CompleteEvent.Await()
                        if (Player = player[QuestAgent]). break
                    if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                    if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}
                block:
                    Sleep(Inf)

        set PlayerData.ActiveQuestsCount -= 1
        if (Core := CoreOP?, Quest := Quests[QuestID]). Quest.Analytics.Submit(PlayerData.Agent)
        LoadNextQuest(PlayerData)
    }

    # Q2_use_ability_3_times
    # Use your ability three times during a round.
    Q2Loop(PlayerData: player_data)<suspends>:void={
        QuestID := 1
        if (Core := CoreOP?, Quest := Quests[QuestID], Player := PlayerData.Player?):
            race:
                block: # Init, Inf
                    Quest.Tracker.Assign(PlayerData.Agent)
                    loop:
                        QuestPlayer := Core.AbilitiesManager.AbilityUsedEvent.Await()
                        if (Player = QuestPlayer and Core.RoundManager.RoundInProgress?):
                            Quest.Tracker.Increment(PlayerData.Agent)
                block: # On Tracker Completion
                    loop: # Wait for correct player to complete
                        QuestAgent := Quest.Tracker.CompleteEvent.Await()
                        if (Player = player[QuestAgent]). break
                    if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                    if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}
                block:
                    Sleep(Inf)

        set PlayerData.ActiveQuestsCount -= 1
        if (Core := CoreOP?, Quest := Quests[QuestID]). Quest.Analytics.Submit(PlayerData.Agent)
        LoadNextQuest(PlayerData)
    }

    # Q3_upgrade_ability
    # Upgrade your ability at an upgrade station one time.
    Q3Loop(PlayerData: player_data)<suspends>:void={
        QuestID := 2
        if (Core := CoreOP?, Quest := Quests[QuestID], Player := PlayerData.Player?):
            race:
                block: # Init, Inf
                    Quest.Tracker.Assign(PlayerData.Agent)
                    loop:
                        QuestPlayer := Core.AbilitiesManager.AbilityUpgradedEvent.Await()
                        if (Player = QuestPlayer):
                            Quest.Tracker.Increment(PlayerData.Agent)
                block: # On Tracker Completion
                    loop: # Wait for correct player to complete
                        QuestAgent := Quest.Tracker.CompleteEvent.Await()
                        if (Player = player[QuestAgent]). break
                    if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                    if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}
                block:
                    Sleep(Inf)

        set PlayerData.ActiveQuestsCount -= 1
        if (Core := CoreOP?, Quest := Quests[QuestID]). Quest.Analytics.Submit(PlayerData.Agent)
        LoadNextQuest(PlayerData)
    }

    # Q4_choose_ability
    # Change your ability during a round.
    Q4Loop(PlayerData: player_data)<suspends>:void={
        QuestID := 3
        if (Core := CoreOP?, Quest := Quests[QuestID], Player := PlayerData.Player?):
            race:
                block: # Init, Inf
                    Quest.Tracker.Assign(PlayerData.Agent)
                    loop:
                        QuestPlayer := Core.AbilitiesManager.AbilityChangedEvent.Await()
                        if (Player = QuestPlayer and Core.RoundManager.RoundInProgress?):
                            Quest.Tracker.Increment(PlayerData.Agent)
                block: # On Tracker Completion
                    loop: # Wait for correct player to complete
                        QuestAgent := Quest.Tracker.CompleteEvent.Await()
                        if (Player = player[QuestAgent]). break
                    if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                    if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}
                block:
                    Sleep(Inf)

        set PlayerData.ActiveQuestsCount -= 1
        if (Core := CoreOP?, Quest := Quests[QuestID]). Quest.Analytics.Submit(PlayerData.Agent)
        LoadNextQuest(PlayerData)
    }

    # Q5_earn_2000_fame
    # Earn 2000 fame by being close to a runner or tagging them.
    Q5Loop(PlayerData: player_data)<suspends>:void={
        QuestID := 4
        if (Core := CoreOP?, Quest := Quests[QuestID], Player := PlayerData.Player?):
            race:
                block:
                    Quest.Tracker.Assign(PlayerData.Agent)
                    loop: # Wait for correct player to complete
                        QuestAgent := Quest.Tracker.CompleteEvent.Await()
                        if (Player = player[QuestAgent]). break
                    if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                    if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}
                block:
                    Sleep(Inf)

        set PlayerData.ActiveQuestsCount -= 1
        if (Core := CoreOP?, Quest := Quests[QuestID]). Quest.Analytics.Submit(PlayerData.Agent)
        LoadNextQuest(PlayerData)
    }

    # Q6_use_2_abilities
    # Use two different abilities during a round.
    Q6Loop(PlayerData: player_data)<suspends>:void={
        QuestID := 5
        var LastUsedAbility: ability_type_v2 = ability_type_v2.None
        if (Core := CoreOP?, Quest := Quests[QuestID], Player := PlayerData.Player?):
            race:
                block: # Init, Inf
                    Quest.Tracker.Assign(PlayerData.Agent)
                    loop:
                        QuestPlayer := Core.AbilitiesManager.AbilityUsedEvent.Await()
                        if:
                            Player = QuestPlayer
                            Core.RoundManager.RoundInProgress?
                            LastUsedAbility = ability_type_v2.None or LastUsedAbility <> PlayerData.ActiveAbility
                        then:
                            Quest.Tracker.Increment(PlayerData.Agent)
                            set LastUsedAbility = PlayerData.ActiveAbility
                block: # On Tracker Completion
                    loop: # Wait for correct player to complete
                        QuestAgent := Quest.Tracker.CompleteEvent.Await()
                        if (Player = player[QuestAgent]). break
                    if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                    if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}
                block:
                    Sleep(Inf)

        set PlayerData.ActiveQuestsCount -= 1
        if (Core := CoreOP?, Quest := Quests[QuestID]). Quest.Analytics.Submit(PlayerData.Agent)
        LoadNextQuest(PlayerData)
    }

    # Q7_unlock_ability
    # Unlock a new ability at one of the shops in the city.
    Q7Loop(PlayerData: player_data)<suspends>:void={
        QuestID := 6
        # Check if at least 8 abilities are already unlocked
        var AllAbilitiesUnlocked: logic = false
        if (Core := CoreOP?):
            SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
            var TotalUnlockedAbilites: int = 0
            for (Index := 0..AbilityIDMap.Length-1):
                if (Ability := SaveData.UnlockedAbilities[Index], Ability = true). set TotalUnlockedAbilites += 1

            if (TotalUnlockedAbilites >= 8). set AllAbilitiesUnlocked = true

            if (AllAbilitiesUnlocked?, Quest := Quests[QuestID]):
                if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}

        if (Core := CoreOP?, Quest := Quests[QuestID], Player := PlayerData.Player?, not AllAbilitiesUnlocked?):
            race:
                block: # Init, Inf
                    Quest.Tracker.Assign(PlayerData.Agent)
                    loop:
                        QuestPlayer := Core.AbilitiesManager.AbilityUnlockedEvent.Await()
                        if (Player = QuestPlayer):
                            Quest.Tracker.Increment(PlayerData.Agent)
                block: # On Tracker Completion
                    loop: # Wait for correct player to complete
                        QuestAgent := Quest.Tracker.CompleteEvent.Await()
                        if (Player = player[QuestAgent]). break
                    if (Core.PersistenceManager.UpdateQuestStatus[PlayerData.Agent, QuestID, false]){}
                    if (Core.PersistenceManager.IncrementCelebrityXP[PlayerData.Agent, Quest.RewardAmount]){}
                block:
                    Sleep(Inf)

        set PlayerData.ActiveQuestsCount -= 1
        if (Core := CoreOP?, Quest := Quests[QuestID]). Quest.Analytics.Submit(PlayerData.Agent)
        LoadNextQuest(PlayerData)
    }