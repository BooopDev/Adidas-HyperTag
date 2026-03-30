using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

ui_shopping_shop := class:
    var CoreOP:?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false

    ShopAbilities:[int]shop_ability = map:
        20 => shop_ability:
            Name := "Speed Buff"
            Icon := UserInterface.VerseWidgets.Ability_Widget.Icons.widget_ability_shop_icon_speed_boost
            Cost := 0
            LevelCap := 0
        21 => shop_ability:
            Name := "Sprint Rush"
            Icon := UserInterface.VerseWidgets.Ability_Widget.Icons.widget_ability_shop_icon_sprint_rush
            Cost := 4000
            LevelCap := 0
        22 => shop_ability:
            Name := "Shockwave"
            Icon := UserInterface.VerseWidgets.Ability_Widget.Icons.widget_ability_shop_icon_shock_wave
            Cost := 4000
            LevelCap := 0
        23 => shop_ability:
            Name := "Rocket Jump"
            Icon := UserInterface.VerseWidgets.Ability_Widget.Icons.widget_ability_shop_icon_rocket_jump
            Cost := 4000
            LevelCap := 0

    XPBarLength:int = 800

    FactionRankText:text_block = text_block:
        DefaultTextColor := MakeColorFromHex("#E1FF45")
    
    XPText:text_block = text_block:
        DefaultTextColor := NamedColors.White

    XPBar:color_block = color_block:
        DefaultColor := MakeColorFromHex("#E1FF45")
        DefaultDesiredSize := vector2{X:=0.0}

    CloseButton:button_loud = button_loud{}

    Initialize(RefCore: core_device, PlayerData:player_data):void={
        set CoreOP = option {RefCore}
        set PlayerDataOP = option { PlayerData }

        InitializeShopItems()
        CloseButton.SetText(S2M("Close"))
        CloseButton.OnClick().Subscribe(Close)

        set Canvas = CreateCanvas()
    }

    InitializeShopItems():void={
        for (Index -> ShopAbility:ShopAbilities):
            ShopAbility.NameText.SetText(S2M(ShopAbility.Name))
            ShopAbility.IconImage.SetImage(ShopAbility.Icon)
            ShopAbility.Button.SetText(S2M("Buy"))
            ShopAbility.Button.OnClick().SubscribeWidget(ButtonCallback, Index)
    }

    UpdateUI():void={
        if:
            PersistenceManager := CoreOP?.PersistenceManager
            PlayerData := PlayerDataOP?
            SaveData := PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
        then:
            CurrentXP := SaveData.FactionXP[4] or 0
            Print ("UpdateUI: {CurrentXP}")
            FactionRank := CalculateRankXP(CurrentXP)

            for (Index -> ShopAbility:ShopAbilities):
                set ShopAbility.CanBuy = true
                ShopAbility.BGHighlight.SetColor(NamedColors.White)
                ShopAbility.ButtonHighlight.SetColor(MakeColorFromHex("#F4599A"))
                set ShopAbility.CanAfford = logic{SaveData.Goals >= ShopAbility.Cost}

                set ShopAbility.IsUnlocked = SaveData.UnlockedAbilities[Index] or false

                if (ShopAbility.CanAfford?, not ShopAbility.IsUnlocked?):
                    ShopAbility.Button.SetText(S2M("Buy ${ShopAbility.Cost}"))
                    set ShopAbility.CanBuy = true

                if (not ShopAbility.CanAfford?, not ShopAbility.IsUnlocked?):
                    ShopAbility.Button.SetText(S2M("Buy ${ShopAbility.Cost}"))
                    ShopAbility.ButtonHighlight.SetColor(NamedColors.Red)
                    set ShopAbility.CanBuy = false

                if (ShopAbility.LevelCap > FactionRank):
                    ShopAbility.Button.SetText(S2M("Level {ShopAbility.LevelCap}"))
                    ShopAbility.ButtonHighlight.SetColor(NamedColors.Red)
                    set ShopAbility.CanBuy = false

                if (ShopAbility.IsUnlocked? or ShopAbility.IsFree?):
                    ShopAbility.BGHighlight.SetColor(MakeColorFromHex("#F4599A"))
                    ShopAbility.Button.SetText(S2M("Equip"))
                    set ShopAbility.CanBuy = true

                if (ShopAbility.IsEquipped?):
                    ShopAbility.BGHighlight.SetColor(MakeColorFromHex("#F4599A"))
                    ShopAbility.Button.SetText(S2M("Equipped"))
                    set ShopAbility.CanBuy = false

                ShopAbility.FreeWidget.SetVisibility(ShopAbility.IsFree.ToWidgetVisibility())
    }

    CalculateRankXP(CurrentRankXP:int):int={
        var Level: int = 0
        Print ("CalculateRankXP: {CurrentRankXP}")
        loop:
            for (XpBand : XpLevelBands):
                if (CurrentRankXP < XpBand):
                    var XPBandEnd: int = XpBand
                    var XPBandStart: int = 0
                    if (Level <> 0, PrevXPBand := XpLevelBands[Level - 1]). set XPBandStart = PrevXPBand

                    var NewBarXP: float = 0.0
                    set NewBarXP = (CurrentRankXP - XPBandStart) * 1.0
                    NewBarWidth := XPBarLength * (NewBarXP / ((XPBandEnd - XPBandStart) * 1.0))
                    XPBar.SetDesiredSize(vector2{X:=NewBarWidth})
                    FactionRankText.SetText(S2M("Faction Rank: {Level}"))
                    XPText.SetText(S2M("{CurrentRankXP}/{XpBand} XP"))
                    break
                set Level += 1
            break
        return Level
    }

    CreateCanvas():canvas={
        UpdateUI()

        canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(0,0,1920,1080)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := false
                    ZOrder := 0
                    Widget := UserInterface.Factions.Shopping.ShoppingShopStatic{}
                # canvas_slot:
                #     Anchors := anchors{}.Center()
                #     Offsets := CreateMargin(0,365,1920,140)
                #     Alignment := vector2{X:= 0.5, Y:= 0.5}
                #     SizeToContent := false
                #     ZOrder := 2
                #     Widget := Descriptions{}
                canvas_slot:
                    Anchors := anchors{}.TopLeft()
                    Offsets := CreateMargin(930,750,950,300)
                    Alignment := vector2{X:= 0.0, Y:= 0.0}
                    SizeToContent := false
                    ZOrder := 1
                    Widget := Shop()
                canvas_slot:
                    Anchors := anchors{}.TopRight()
                    Offsets := CreateMargin(-450,160,XPBarLength,90)
                    Alignment := vector2{X:= 0.5, Y:= 1.0}
                    SizeToContent := false
                    ZOrder := 1
                    Widget := ProgressBar()
                canvas_slot:
                    Anchors := anchors{}.BottomRight()
                    Offsets := CreateMargin(-300,-110,250,60)
                    Alignment := vector2{X:= 0.0, Y:= 0.0}
                    SizeToContent := false
                    ZOrder := 2
                    Widget := CloseButton
    }

    ProgressBar():overlay={
        overlay:
            Slots := array:
                overlay_slot:
                    Padding := CreateMargin(0,0,0,0)
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Top
                    Widget := FactionRankText
                overlay_slot:
                    Padding := CreateMargin(0,0,0,0)
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Top
                    Widget := XPText
                overlay_slot:
                    Padding := CreateMargin(0,0,0,0)
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Bottom
                    Widget := overlay:
                        Slots := array:
                            overlay_slot:
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := color_block{DefaultColor := MakeColorFromHex("#E1FF45")}
                            overlay_slot:
                                Padding := CreateMargin(5,5,5,5)
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := color_block{DefaultColor := MakeColorFromHex("#8E3158")}
                            overlay_slot:
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := XPBar
    }

    Shop():stack_box={
        stack_box:
            Orientation := orientation.Horizontal
            Slots:= for (Index -> ShopAbility:ShopAbilities):
                stack_box_slot:
                    Padding := margin{Left := 10.0, Right:= 10.0}
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Distribution := option{1.0}
                    Widget := overlay:
                        Slots := array:
                            overlay_slot:
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := ShopAbility.BGHighlight
                            overlay_slot:
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := color_block:
                                    DefaultColor := NamedColors.White
                                    DefaultDesiredSize := vector2{X:=200.0, Y:= 240.0}
                            overlay_slot:
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := ShopAbility.ButtonHighlight
                            overlay_slot:
                                Padding := margin{Bottom := 0.0}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := ShopAbility.IconImage
                            overlay_slot:
                                Padding := margin{Top := -40.0}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Top
                                Widget := ShopAbility.FreeWidget
                            overlay_slot:
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := ShopAbility.Button
                            overlay_slot:
                                Padding := margin{Top := 5.0}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Top
                                Widget := ShopAbility.NameText
    }

    ButtonCallback(Message:widget_message, ID:int):void={
        Print ("Button Pressed {ID}")

        if:
            PersistenceManager := CoreOP?.PersistenceManager
            PlayerData := PlayerDataOP?
            SaveData := PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
            ShopAbility := ShopAbilities[ID]
            ShopAbility.CanBuy?
        then:
            if (ShopAbility.IsUnlocked? or ShopAbility.IsFree?) then EquipAbility(ID, PlayerData)
            else if (ShopAbility.CanAfford?):
                if (PersistenceManager.UnlockAbility[PlayerData.Agent, AbilityIDMap[ID]]):
                    Print("Unlocked {ID}")
                    if (Core := CoreOP?, Player := PlayerData.Player?): 
                        Core.AbilitiesManager.AbilityUnlockedEvent.Signal(Player)
                PersistenceManager.RemoveGoals[PlayerData.Agent, ShopAbility.Cost] or void
                PersistenceManager.UpdateGold(PlayerData.Agent)
                PlayerData.WidgetManager.RoleUI.UpdateGoalsText()
                EquipAbility(ID, PlayerData)

        UpdateUI()
    }

    EquipAbility(ID:int, PlayerData:player_data):void={
        if (Core := CoreOP?, Ability := GetAbilityTypeFromID(ID)?):
            Core.AbilitiesManager.SetActiveAbility(PlayerData.Agent, Ability)
            
        for (Index -> Ability:ShopAbilities):
            set Ability.IsEquipped = if (Index = ID) then true else false
    }

    ShowInteractive():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?], not IsOpen?):
            UpdateUI()
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode := ui_input_mode.All})
            set IsOpen = true

    Show():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?], not IsOpen?):
            UpdateUI()
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode := ui_input_mode.None})
            set IsOpen = true

    Hide():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?]):
            PlayerUI.RemoveWidget(Canvas)    
            set IsOpen = false
    
    Close(Message:widget_message):void={
        Hide()
    }
