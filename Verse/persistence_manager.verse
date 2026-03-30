using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /Fortnite.com/Devices }

var PlayerPersistenceMap: weak_map(player, player_save_data) = map{}

QUESTS_COUNT: int = 6

player_save_data := class<final><persistable>:
    Version:int = 0
    JoinCount:int = 0
    Goals: int = 0
    Crowns: int = 0
    CelebrityXP: int = 0
    CelebrityLevel: int = 0
    Wins: int = 0
    FactionIndex:int = 0
    # Faction Index:
    # 0 = none
    # 1 = downtown
    # 2 = financial
    # 3 = rebel
    # 4 = shopping
    FactionXP:[int]int = map:
        1 => 0
        2 => 0
        3 => 0
        4 => 0
    UnlockedAbilities:[]logic = for (Index := 0..20) do false
    Quests:[]logic = for (Index := 0..6) do true # ! !IMPORTANT! Update QUESTS_COUNT above to match!
    Trails:[]logic = for (Index := 0..8) do false
    CompletedTutorialQuests: int = 0
    LastDailyQuestRotation: int = 0
    DailyQuestPart1Done: logic = false
    DailyQuestPart2Done: logic = false
    FactionDailyQuestPart1Done: logic = false
    FactionDailyQuestPart2Done: logic = false
    DailyQuestOffset: int = 0

ConstructPlayerSaveData<constructor>(OldSaveData:player_save_data)<transacts>:={
    player_save_data:
        Version := OldSaveData.Version
        JoinCount := OldSaveData.JoinCount
        Goals := OldSaveData.Goals
        Crowns := OldSaveData.Crowns
        CelebrityXP := OldSaveData.CelebrityXP
        CelebrityLevel := OldSaveData.CelebrityLevel
        Wins := OldSaveData.Wins
        FactionIndex := OldSaveData.FactionIndex
        FactionXP := OldSaveData.FactionXP
        UnlockedAbilities := OldSaveData.UnlockedAbilities
        Quests := OldSaveData.Quests
        Trails := OldSaveData.Trails
        CompletedTutorialQuests := OldSaveData.CompletedTutorialQuests
        LastDailyQuestRotation := OldSaveData.LastDailyQuestRotation
        DailyQuestPart1Done := OldSaveData.DailyQuestPart1Done
        DailyQuestPart2Done := OldSaveData.DailyQuestPart2Done
        FactionDailyQuestPart1Done := OldSaveData.FactionDailyQuestPart1Done
        FactionDailyQuestPart2Done := OldSaveData.FactionDailyQuestPart2Done
        DailyQuestOffset := OldSaveData.DailyQuestOffset
}

persistence_manager := class<concrete>:

    @editable GoldGranter:item_granter_device = item_granter_device{}
    @editable GoldRemover:item_remover_device = item_remover_device{}

    GetOrCreateSaveData(Agent:agent)<transacts>:player_save_data={
        if (Player := player[Agent]):
            if (not Player.IsActive[]) then return player_save_data{}
            if (PlayerSaveData := PlayerPersistenceMap[Player]) then return PlayerSaveData
            if (set PlayerPersistenceMap[Player] = player_save_data{}){}
        
        return player_save_data{}
    }

    ResetSaveData(Agent:agent)<transacts><decides>:void={
        Player := player[Agent]
        Player.IsActive[]
        set PlayerPersistenceMap[Player] = player_save_data{}
    }

    IncrementJoinCount(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            JoinCount := OldSaveData.JoinCount + 1

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    GetJoinCount(Agent:agent)<transacts><decides>:int={
        Player := player[Agent]
        Player.IsActive[]
        SaveData := GetOrCreateSaveData(Agent)
        return SaveData.JoinCount
    }

    IsAbilityUnlocked(Agent:agent, AbilityType: ability_type_v2)<decides><transacts>:void={
        if:
            Player := player[Agent]
            Player.IsActive[]
            SaveData := GetOrCreateSaveData(Agent)
        then:
            if (AbilityID := GetAbilityTypeID(AbilityType)?, SaveData.UnlockedAbilities[AbilityID] = true):
                true
        false
    }

    UnlockAbility(Agent:agent, AbilityType:ability_type_v2)<transacts><decides>:player_save_data={
        Print("Unlock Start")
        SetAbilityUnlockStatus[Agent, AbilityType, true]
    }

    LockAbility(Agent:agent, AbilityType:ability_type_v2)<transacts><decides>:player_save_data={
        SetAbilityUnlockStatus[Agent, AbilityType, false]
    }
    
    SetAbilityUnlockStatus(Agent:agent, AbilityType:ability_type_v2, Status:logic)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)
        
        AbilityID := GetAbilityTypeID(AbilityType)?
        NewUnlockedAbilities := for (Index -> IsUnlocked:OldSaveData.UnlockedAbilities):
            if (Index = AbilityID) then Status else IsUnlocked

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            UnlockedAbilities := NewUnlockedAbilities

        Print("set Saved")
        set PlayerPersistenceMap[Player] = NewSaveData
    }

    IncrementCelebrityXP(Agent:agent, amount: int)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            CelebrityXP := OldSaveData.CelebrityXP + amount

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    IncrementFactionXP(Agent:agent, Index:int, Amount: int)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        Index > 0 and Index < 5
        OldSaveData := GetOrCreateSaveData(Agent)

        var NewFactionXP:[int]int = OldSaveData.FactionXP
        if (set NewFactionXP[Index] += Amount){}

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            FactionXP := NewFactionXP

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    IncrementCurrentFactionXP(Agent:agent, Amount: int)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        var NewFactionXP:[int]int = OldSaveData.FactionXP
        if (set NewFactionXP[OldSaveData.FactionIndex] += Amount){}

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            FactionXP := NewFactionXP

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    # Resets accamulated fame
    ConvertAndSaveFame(PlayerData: player_data):void={
        if (Player := PlayerData.Player?, not Player.IsActive[]). return
        OldSaveData := GetOrCreateSaveData(PlayerData.Agent)
        OldCelebrtiyXP: int = OldSaveData.CelebrityXP

        Fame := PlayerData.WidgetManager.FameStatUI.Fame
        PlayerData.WidgetManager.FameStatUI.Reset()
        
        Goals := Int[(Fame * 1.0) / 10.0] or 0
        if (IncrementGoals[PlayerData.Agent, Goals]) then UpdateGold(PlayerData.Agent)
        if (IncrementCelebrityXP[PlayerData.Agent, Fame]){}
        if (IncrementFactionXP[PlayerData.Agent, OldSaveData.FactionIndex, Fame]){} #! Change Fame to adjust faction xp gain

        PlayerData.WidgetManager.EndGameUI.FillWithDataAndShowInteractive(OldCelebrtiyXP, Fame, Goals)
    }

    IncrementGoals(Agent:agent, amount: int)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            Goals := OldSaveData.Goals + amount

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    UpdateGold(Agent:agent):void={
        if:
            Player := player[Agent]
            Player.IsActive[]
            SaveData := GetOrCreateSaveData(Agent)
        then:
            if (SaveData.Goals >= 500):
                Print("")
                GoldGranter.GrantItem(Agent)
            else:
                GoldRemover.Remove(Agent)
    }

    IncrementWins(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            Wins := OldSaveData.Wins + 1

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    IncrementCrowns(Agent:agent, ?Amount:int = 1)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            Crowns := OldSaveData.Crowns + Amount

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    RemoveGoals(Agent:agent, amount: int)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            Goals := Max(OldSaveData.Goals - amount, 0)

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    SetGoals(Agent:agent, amount: int)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            Goals := amount

        set PlayerPersistenceMap[Player] = NewSaveData
    }
    
    UpdateQuestStatus(Agent:agent, index: int, status: logic)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)
        var NewQuests: []logic = OldSaveData.Quests
        set NewQuests[index] = status

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            Quests := NewQuests

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    IsTrailUnlocked(Agent:agent, Index: int)<transacts>:logic={
        if:
            Player := player[Agent]
            Player.IsActive[]
            SaveData := GetOrCreateSaveData(Agent)
            Trail := SaveData.Trails[Index]
            Trail = true
        then:
            return true
        return false
    }

    # Internal, doesn't check if player can afford a trail
    TrailPurchase(Agent:agent, Trail: trail_class)<decides><transacts>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)
        var NewTrails: []logic = OldSaveData.Trails
        set NewTrails[Trail.ID] = true
        var NewGoals: int = Max(0, OldSaveData.Goals - Trail.PriceGoals)
        var NewCrowns: int = Max(0, OldSaveData.Crowns - Trail.PriceCrowns)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            Trails := NewTrails
            Goals := NewGoals
            Crowns := NewCrowns

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    IncrementCompletedTutorialQuest(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            CompletedTutorialQuests := OldSaveData.CompletedTutorialQuests + 1

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    RotateDailyQuests(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        CurrentTime := Int[GetSecondsSinceEpoch()] or 0
        var NewDailyQuestOffset: int = OldSaveData.DailyQuestOffset
        if (NewDailyQuestOffset = 0):
            set NewDailyQuestOffset = GetRandomInt(0, CurrentTime)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            LastDailyQuestRotation := CurrentTime
            DailyQuestPart1Done := false
            DailyQuestPart2Done := false
            FactionDailyQuestPart1Done := false
            FactionDailyQuestPart2Done := false
            DailyQuestOffset := NewDailyQuestOffset + 1

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    MarkDailyPart1Done(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            DailyQuestPart1Done := true

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    MarkDailyPart2Done(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            DailyQuestPart2Done := true

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    MarkFactionDailyPart1Done(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            FactionDailyQuestPart1Done := true

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    MarkFactionDailyPart2Done(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            FactionDailyQuestPart2Done := true

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    ResetQuestsDebug(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            DailyQuestPart1Done := false
            DailyQuestPart2Done := false
            FactionDailyQuestPart2Done := false
            FactionDailyQuestPart1Done := false
            LastDailyQuestRotation := 0
            CompletedTutorialQuests := 0

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    ResetFactionDebug(Agent:agent)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            FactionIndex := 0

        set PlayerPersistenceMap[Player] = NewSaveData
    }

    UpdateFactionIndex(Agent:agent, Index:int)<transacts><decides>:player_save_data={
        Player := player[Agent]
        Player.IsActive[]
        OldSaveData := GetOrCreateSaveData(Agent)

        NewSaveData := player_save_data:
            ConstructPlayerSaveData<constructor>(OldSaveData)
            FactionIndex := Index

        set PlayerPersistenceMap[Player] = NewSaveData
    }