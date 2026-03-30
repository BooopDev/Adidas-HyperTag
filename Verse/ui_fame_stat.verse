using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }
using { UserInterface.VerseWidgets.Fame_Widget }


ui_fame_stat := class():
    var CoreOP: ?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false

    var FameStatUIBG: Fame_Stat_Verse = Fame_Stat_Verse{}
    var FameStatUIBars: Fame_Stat_Bars_Verse = Fame_Stat_Bars_Verse{}
    var Bar: color_block = color_block{}
    var Fame: int = 0
    BarMaxWidth: float = 504.0
    MaxFame: int = 10000

    FameAmountText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}}
        DefaultShadowOpacity := 0.0
        DefaultJustification := text_justification.Right

    Initialize(RefCore: core_device, PlayerData:player_data):void={
        set CoreOP = option{ RefCore }
        set Canvas = CreateCanvas()
        set PlayerDataOP = option { PlayerData } 
        FameAmountText.SetText(S2M("00000/10000 XP"))
        Reset()
        set Fame = 0
        UpdateFameAmount(0)
    }

    CreateCanvas():canvas={
        set Bar = color_block:
            DefaultColor := MakeColorFromHex("#F4599A")
            DefaultDesiredSize := vector2{X:=BarMaxWidth, Y:=31.0}

        canvas:
            Slots := array:
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(0, 0, 0, 0)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 0
                    Widget := FameStatUIBG
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(72,-(81 - 30), 507, 30)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := true
                    ZOrder := 1
                    Widget := Bar
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(0, 0, 0, 0)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 2
                    Widget := FameStatUIBars
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(334,-(119 - 32), 252, 34)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 10
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := FameAmountText
    }

    UpdateFameAmount<public>(FameAmount:int):void={
        FameAmountClamped := Clamp(Fame + FameAmount, 0, MaxFame)
        set Fame = FameAmountClamped

        #padding: string = if (FameAmount < 10). "0000"
                            #else if (FameAmount < 100). "000" 
                            #else if (FameAmount < 1000). "00"
                            #else if (FameAmount < 10000). "0"
                            #else. ""
        padding := ""
        
        if (PlayerData := PlayerDataOP?, Core := CoreOP?):
            Core.Quest2Manager.QuestDB.Event_Earned_SkillScore.Signal(PlayerData.Player, FameAmount)
            if:
                Fame > 5000
                PlayerData.WidgetManager.AbilityUI.LevelAvailable < 3
            then:
                set PlayerData.WidgetManager.AbilityUI.LevelAvailable = 3
                PlayerData.WidgetManager.AbilityUI.UpgradeIcon.SetVisibility(widget_visibility.Visible)
                Core.AccoladeManager.SkillUpgrade.Award(PlayerData.Agent)
                Core.UpgradeAbilityHUDMessage.Show(PlayerData.Agent)
                for (Beacon : Core.AbilitiesManager.UpgradeAbiltyBeacon):
                    Beacon.AddToShowList(PlayerData.Agent)
            else if:
                Fame > 2000
                PlayerData.WidgetManager.AbilityUI.LevelAvailable < 2
            then:
                set PlayerData.WidgetManager.AbilityUI.LevelAvailable = 2
                PlayerData.WidgetManager.AbilityUI.UpgradeIcon.SetVisibility(widget_visibility.Visible)
                Core.AccoladeManager.SkillUpgrade.Award(PlayerData.Agent)
                Core.UpgradeAbilityHUDMessage.Show(PlayerData.Agent)
                for (Beacon : Core.AbilitiesManager.UpgradeAbiltyBeacon):
                    Beacon.AddToShowList(PlayerData.Agent)
            

        FameAmountText.SetText(S2M("{padding}{FameAmountClamped}/{MaxFame} XP"))
        Bar.SetDesiredSize(vector2{X:=Clamp(BarMaxWidth * ((Fame * 1.0) / (MaxFame * 1.0)),1.0,BarMaxWidth), Y:=30.0})
        
        if (FameAmountClamped = MaxFame, Core := CoreOP?):
            Core.RoundManager.ScoreGoalReached.Signal()
    }

    ShowInteractive():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?], not IsOpen?):
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode := ui_input_mode.All})
            set IsOpen = true

    Show():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?], not IsOpen?):
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode := ui_input_mode.None})
            set IsOpen = true

    Hide():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?]):
            PlayerUI.RemoveWidget(Canvas)    
            set IsOpen = false 

    Reset():void=
        set Fame = 0
        UpdateFameAmount(0)

