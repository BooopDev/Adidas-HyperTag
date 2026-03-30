using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }
using { UserInterface.VerseWidgets.Role_Widget }
using { UserInterface.VerseWidgets.Shop_Widget }
using { UserInterface.VerseWidgets.Ability_Widget.Icons }

shop_ability := class:
    var IsEquipped:logic = false
    var IsUnlocked:logic = false
    var IsFree:logic = false
    var CanAfford:logic = false
    var Level:int = 0
    var CanBuy:logic = false

    Cost:int
    LevelCap:int

    Name:string
    Icon:texture

    NameText:text_block = text_block:
        DefaultJustification := text_justification.Center
        DefaultTextColor := MakeColorFromHex("#F4599A")
    
    IconImage:texture_block = texture_block:
        DefaultImage := widget_ability_icon_rocket_jump
        DefaultDesiredSize := vector2{X:=160.0, Y:= 160.0}
        DefaultTint := MakeColorFromHex("#F4599A")

    Button:button_quiet = button_quiet{}

    BGHighlight:color_block = color_block:
        DefaultColor := NamedColors.White
        DefaultDesiredSize := vector2{X:=215.0, Y:= 255.0}

    ButtonHighlight:color_block = color_block:
        DefaultColor := MakeColorFromHex("#E1FF45")
        DefaultDesiredSize := vector2{X:=215.0, Y:= 57.5}

    FreeWidget:Shop_Free = Shop_Free{}

ui_shop := class:
    var CoreOP:?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false
    ShopAbilities:[int]shop_ability = map:
            0 => shop_ability:
                Name := "Speed Buff"
                Icon := widget_ability_shop_icon_speed_boost
                Cost := 0
                LevelCap := 0
            1 => shop_ability:
                Name := "Sprint Rush"
                Icon := widget_ability_shop_icon_sprint_rush
                Cost := 4000
                LevelCap := 0
            2 => shop_ability:
                Name := "Shockwave"
                Icon := widget_ability_shop_icon_shock_wave
                Cost := 4000
                LevelCap := 0
            3 => shop_ability:
                Name := "Rocket Jump"
                Icon := widget_ability_shop_icon_rocket_jump
                Cost := 4000
                LevelCap := 0
            4 => shop_ability:
                Name := "Double Jump"
                Icon := widget_ability_shop_icon_double_jump
                Cost := 0
                LevelCap := 0
            5 => shop_ability:
                Name := "Root Area"
                Icon := widget_ability_shop_icon_root
                Cost := 4000
                LevelCap := 0
            6 => shop_ability:
                Name := "Cloak"
                Icon := widget_ability_shop_icon_cloak
                Cost := 4000
                LevelCap := 0
            7 => shop_ability:
                Name := "Forward Leap"
                Icon := widget_ability_shop_icon_forward_leap
                Cost := 4000
                LevelCap := 0
            12 => shop_ability:
                Name := "Low Gravity"
                Icon := widget_ability_shop_icon_low_gravity
                Cost := 4000
                LevelCap := 0
            9 => shop_ability:
                Name := "Ice Blast" 
                Icon := widget_ability_shop_icon_ice_blast
                Cost := 4000
                LevelCap := 0
<# 
            8 => shop_ability:
                Name := "Bubble" # 
                Icon := widget_ability_shop_icon_rocket_jump
                Cost := 0
                LevelCap := 0
            10 => shop_ability:
                Name := "Bubble Trap"
                Icon := widget_ability_shop_icon_rocket_jump
                Cost := 0
                LevelCap := 0
            11 => shop_ability:
                Name := "Ice Trap"
                Icon := widget_ability_shop_icon_sprint_rush
                Cost := 0
                LevelCap := 0
                #>


    XPBarLength:int = 1117

    CelebrityLevelText:text_block = text_block:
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

        set Canvas = if (ShopAbilities.Length > 8) then CreateCanvas2() else CreateCanvas()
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
            CurrentXP := SaveData.CelebrityXP
            Print ("UpdateUI: {CurrentXP}")
            CelebLevel := CalculateCelebXP(CurrentXP)

            for (Index -> ShopAbility:ShopAbilities):
                set ShopAbility.CanBuy = true
                ShopAbility.BGHighlight.SetColor(NamedColors.White)
                ShopAbility.ButtonHighlight.SetColor(MakeColorFromHex("#E1FF45"))
                set ShopAbility.CanAfford = logic{SaveData.Goals >= ShopAbility.Cost}

                set ShopAbility.IsUnlocked = SaveData.UnlockedAbilities[Index] or false

                if (ShopAbility.CanAfford?, not ShopAbility.IsUnlocked?):
                    ShopAbility.Button.SetText(S2M("Buy ${ShopAbility.Cost}"))
                    set ShopAbility.CanBuy = true

                if (not ShopAbility.CanAfford?, not ShopAbility.IsUnlocked?):
                    ShopAbility.Button.SetText(S2M("Buy ${ShopAbility.Cost}"))
                    ShopAbility.ButtonHighlight.SetColor(NamedColors.Red)
                    set ShopAbility.CanBuy = false

                if (ShopAbility.LevelCap > CelebLevel):
                    ShopAbility.Button.SetText(S2M("Level {ShopAbility.LevelCap}"))
                    ShopAbility.ButtonHighlight.SetColor(NamedColors.Red)
                    set ShopAbility.CanBuy = false

                if (ShopAbility.IsUnlocked? or ShopAbility.IsFree?):
                    ShopAbility.BGHighlight.SetColor(MakeColorFromHex("#E1FF45"))
                    ShopAbility.Button.SetText(S2M("Equip"))
                    set ShopAbility.CanBuy = true

                if (ShopAbility.IsEquipped?):
                    ShopAbility.BGHighlight.SetColor(MakeColorFromHex("#E1FF45"))
                    ShopAbility.Button.SetText(S2M("Equipped"))
                    set ShopAbility.CanBuy = false

                ShopAbility.FreeWidget.SetVisibility(ShopAbility.IsFree.ToWidgetVisibility())
    }

    CalculateCelebXP(CurrentFame:int):int={
        var Level: int = 0
        Print ("CalculateCelebXP: {CurrentFame}")
        loop:
            for (XpBand : XpLevelBands):
                if (CurrentFame < XpBand):
                    var XPBandEnd: int = XpBand
                    var XPBandStart: int = 0
                    if (Level <> 0, PrevXPBand := XpLevelBands[Level - 1]). set XPBandStart = PrevXPBand

                    var NewBarXP: float = 0.0
                    set NewBarXP = (CurrentFame - XPBandStart) * 1.0
                    NewBarWidth := XPBarLength * (NewBarXP / ((XPBandEnd - XPBandStart) * 1.0))
                    XPBar.SetDesiredSize(vector2{X:=NewBarWidth})
                    CelebrityLevelText.SetText(S2M("Level: {Level}"))
                    XPText.SetText(S2M("{CurrentFame}/{XpBand} XP"))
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
                    Widget := Shop_Static{}
                canvas_slot:
                    Anchors := anchors{}.Center()
                    Offsets := CreateMargin(0,365,1920,140)
                    Alignment := vector2{X:= 0.5, Y:= 0.5}
                    SizeToContent := false
                    ZOrder := 2
                    Widget := Descriptions{}
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(0,-45,1850,230)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := true
                    ZOrder := 1
                    Widget := Shop()
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(384,-370,1115,45)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := CelebrityUI()
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(385,-334,XPBarLength,29)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := ProgressBar()
    }

    CreateCanvas2():canvas={
        UpdateUI()

        canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(0,0,1920,1080)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := false
                    ZOrder := 0
                    Widget := Shop_Static2{}
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(0,-350,1920,140)
                    Alignment := vector2{X:= 0.5, Y:= 1.0}
                    SizeToContent := false
                    ZOrder := 2
                    Widget := Descriptions{}
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(0,-75,1920,140)
                    Alignment := vector2{X:= 0.5, Y:= 1.0}
                    SizeToContent := false
                    ZOrder := 2
                    Widget := Descriptions2{}
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(0,-290,1850,230)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := true
                    ZOrder := 1
                    Widget := Shop()
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(0,-20,1850,230)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := true
                    ZOrder := 1
                    Widget := Shop2()
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(380,-600,1115,45)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := CelebrityUI()
                canvas_slot:
                    Anchors := anchors{}.Bottom()
                    Offsets := CreateMargin(380,-565,XPBarLength,29)
                    Alignment := vector2{}.Bottom()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := ProgressBar()
    }

    CelebrityUI():overlay={
        overlay:
            Slots := array:
                overlay_slot:
                    Padding := CreateMargin(0,0,0,0)
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Center
                    Widget := CelebrityLevelText
                overlay_slot:
                    Padding := CreateMargin(0,0,180,0)
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Center
                    Widget := XPText
                overlay_slot:
                    Padding := CreateMargin(0,0,0,0)
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Center
                    Widget := CloseButton
    }

    ProgressBar():overlay={
        overlay:
            Slots:= array:
                overlay_slot:
                    Padding := CreateMargin(0,0,0,0)
                    HorizontalAlignment := horizontal_alignment.Left
                    VerticalAlignment := vertical_alignment.Fill
                    Widget := XPBar
    }

    Shop():stack_box={
        stack_box:
            Orientation := orientation.Horizontal
            Slots:= for (Index -> ShopAbility:ShopAbilities, Index < 8):
                stack_box_slot:
                    Padding := margin{Left := 10.0, Right:= 10.0}
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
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

    Shop2():stack_box={
        stack_box:
            Orientation := orientation.Horizontal
            Slots:= for (Index -> ShopAbility:ShopAbilities, Index >= 8):
                stack_box_slot:
                    Padding := margin{Left := 10.0, Right:= 10.0}
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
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

        PlayerData.WidgetManager.DowntownShopUI.ResetAll()
        PlayerData.WidgetManager.RebelShopUI.ResetAll()
        PlayerData.WidgetManager.FinancialShopUI.ResetAll()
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

    ResetAll():void={
        for (Ability:ShopAbilities) do set Ability.IsEquipped = false
    }