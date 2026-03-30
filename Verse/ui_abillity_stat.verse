using { UserInterface.VerseWidgets.Ability_Widget }
using { UserInterface.VerseWidgets.Ability_Widget.Icons }
using { UserInterface.VerseWidgets.Ability_Widget.Materials }
using { /Fortnite.com }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Assets }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

ui_ability_stat := class():
    var CoreOP: ?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false

    var AbilityBG: Ability_Stat_Verse := Ability_Stat_Verse{}
    var AbilityBGYellow: Ability_Stat_Yellow_Verse := Ability_Stat_Yellow_Verse{}
    var AbilityCrossFG: Ability_Stat_Cross_Verse := Ability_Stat_Cross_Verse{}

    var UpgradeIcon: texture_block := texture_block:
        DefaultImage := widget_ability_upgrade_arrow
    var AbilityIcon: texture_block := texture_block:
        DefaultImage := widget_ability_icon_rocket_jump 
    var Level: int = 1
    var LevelAvailable: int = 1

    LevelText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}}
        DefaultShadowOpacity := 0.0
        DefaultJustification := text_justification.Left

    CooldownText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}}
        DefaultShadowOpacity := 0.0
        DefaultJustification := text_justification.Right

    Initialize(RefCore: core_device, PlayerData:player_data):void={
        set CoreOP = option { RefCore }
        set Canvas = CreateCanvas()
        set PlayerDataOP = option { PlayerData } 
        LevelText.SetText(S2M("LVL 1"))
        CooldownText.SetText(S2M(""))
        UpdateLevel(PlayerData)
        AbilityIcon.SetTint(NamedColors.Black)
        LevelText.SetTextColor(NamedColors.Black)
        CooldownText.SetTextColor(NamedColors.Black)
        AbilityIcon.SetTint(NamedColors.Black)
        AbilityCrossFG.SetVisibility(widget_visibility.Hidden)
    }

    CreateCanvas():canvas={
        texture_block

        canvas:
            Slots := array:
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(0, 0, 0, 0)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 0
                    Widget := AbilityBG
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(0, 0, 0, 0)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := AbilityBGYellow
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(907,-100, 100, 30)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 10
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := LevelText
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(921,-167, 107, 30)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 10
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := CooldownText
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(900,-174, 35, 35)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 9
                    Widget := UpgradeIcon
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(827, 9, 256, 256)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 8
                    Widget := AbilityIcon
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(0, 0, 0, 0)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 1000
                    Widget := AbilityCrossFG
    }
    
    UpdateLevel(PlayerData: player_data):void={
        NewLevel := PlayerData.AbilityLevel
        LevelText.SetText(S2M("LVL {NewLevel}"))
        set Level = NewLevel
        if (Level = LevelAvailable):
            UpgradeIcon.SetVisibility(widget_visibility.Hidden)
    }
    
    Reset():void={
        set LevelAvailable = 1
        set Level = 1
        UpgradeIcon.SetVisibility(widget_visibility.Hidden)
    }

    CountdownLoop(Cooldown: float)<suspends>:void={
        var StartTimestamp: float = GetSimulationElapsedTime()
        var EndTimestamp: float = GetSimulationElapsedTime() + Cooldown
        AbilityBGYellow.SetVisibility(widget_visibility.Hidden)
        LevelText.SetTextColor(NamedColors.White)
        CooldownText.SetTextColor(NamedColors.White)
        AbilityIcon.SetTint(NamedColors.White)
        
        var TimeSpent: float = 0.0 #Estimated
        loop:
            if (StartTimestamp + TimeSpent < EndTimestamp):
                if (CooldownInt := Clamp(Ceil[Cooldown - TimeSpent],0,999)). CooldownText.SetText(S2M("{CooldownInt}"))
                set TimeSpent += 0.2
            else:
                if (Core := CoreOP?, Agent := PlayerDataOP?.Agent):
                    Core.AbilitiesManager.AudioAbilityReadyLocal.Play(Agent)
                CooldownText.SetText(S2M(""))
                AbilityBGYellow.SetVisibility(widget_visibility.Visible)
                LevelText.SetTextColor(NamedColors.Black)
                CooldownText.SetTextColor(NamedColors.Black)
                AbilityIcon.SetTint(NamedColors.Black)
                break
            Sleep(0.2)
    }

    ShowUseTrigger():void={
        AbilityCrossFG.SetVisibility(widget_visibility.Visible)
    }
    HideUseTrigger():void={
        AbilityCrossFG.SetVisibility(widget_visibility.Hidden)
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
