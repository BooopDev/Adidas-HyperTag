using { UserInterface.VerseWidgets.Role_Widget }
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }

ui_role := class:
    var CoreOP: ?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false

    var RoleText:text_block = text_block:
        DefaultTextColor := MakeColorFromHex("#000000")
        DefaultJustification := text_justification.Center

    var GoalText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultJustification := text_justification.Right

    var CrownText:text_block = text_block:
        DefaultTextColor := NamedColors.Gold
        DefaultJustification := text_justification.Right

    var TimerText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultJustification := text_justification.Left

    var PhaseText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultJustification := text_justification.Center

    TimerLoop(Core: core_device, PlayerData: player_data)<suspends>:void=
        race:
            PlayerData.RemovedEvent.Await()
            loop:
                Text := Core.RoundManager.UpdateTimerEvent.Await()
                TimerText.SetText(Text)
                

    Initialize(RefCore: core_device, PlayerData:player_data):void={
        set CoreOP = option { RefCore } 
        set Canvas = CreateCanvas()
        set PlayerDataOP = option { PlayerData } 
        UpdateIsRunnerText()
        GoalText.SetText(S2M("000000000 GOAL$"))
        CrownText.SetText(S2M("0"))
        UpdateGoalsText()
        UpdateCrownsText()
        spawn { TimerLoop(RefCore, PlayerData) }
    }

    CreateCanvas():canvas={
        canvas:
            Slots := array:
                canvas_slot:
                    Anchors := anchors{}.FullScreen()
                    Offsets := CreateMargin(0,0,0,0)
                    Alignment := vector2{}.TopLeft()
                    SizeToContent := false
                    ZOrder := 0
                    Widget := Role_Static{}
                canvas_slot:
                    Anchors := anchors{}.Top()
                    Offsets := CreateMargin(-120,40,210,43)
                    Alignment := vector2{}.Top()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := RoleContainer()
                canvas_slot:
                    Anchors := anchors{}.Top()
                    Offsets := CreateMargin(38,80,590,40)
                    Alignment := vector2{}.Top()
                    SizeToContent := false
                    ZOrder := 0
                    Widget := DetailsContainer()
                canvas_slot:
                    Anchors := anchors{}.Top()
                    Offsets := CreateMargin(0,135,100,30)
                    Alignment := vector2{}.Top()
                    SizeToContent := true
                    ZOrder := 0
                    Widget := PhaseText
    }

    RoleContainer():overlay={
        overlay:
            Slots:= array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Center
                    VerticalAlignment := vertical_alignment.Center
                    Widget := RoleText         
    }

    DetailsContainer():overlay={
        overlay:
            Slots:= array:
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Right
                    VerticalAlignment := vertical_alignment.Center
                    Widget := TimerText
                overlay_slot:
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Widget := stack_box:
                        Orientation := orientation.Horizontal
                        Slots := array:
                            stack_box_slot:
                                Padding := CreateMargin(40,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Center
                                Widget := GoalText
                            stack_box_slot:
                                Padding := CreateMargin(2,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := texture_block:
                                    DefaultImage := AdidasLogo
                                    DefaultDesiredSize := vector2{X:= 32.0, Y:= 32.0}
                            stack_box_slot:
                                Padding := CreateMargin(20,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := stack_box:
                                    Orientation := orientation.Horizontal
                                    Slots := array:
                                        stack_box_slot:
                                            Padding := CreateMargin(0,0,0,0)
                                            HorizontalAlignment := horizontal_alignment.Center
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := texture_block:
                                                DefaultImage := Crown2
                                                DefaultTint := NamedColors.Gold
                                                DefaultDesiredSize := vector2{X:= 28.0, Y:= 27.0}
                                        stack_box_slot:
                                            Padding := CreateMargin(4,0,0,0)
                                            HorizontalAlignment := horizontal_alignment.Left
                                            VerticalAlignment := vertical_alignment.Center
                                            Widget := CrownText
    }
    
    UpdateIsRunnerText():void={
        if(PlayerData := PlayerDataOP?, PlayerData.IsTagged?):
            RoleText.SetText(S2M("YOU'RE A RUNNER"))
        else:
            RoleText.SetText(S2M("YOU'RE A CHASER"))
    }
    
    UpdateGoalsText():void={
        if (PlayerData := PlayerDataOP?, Core := CoreOP?):
            SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
            GoalText.SetText(S2M("$ {SaveData.Goals}"))
    }

    UpdateCrownsText():void={
        if (PlayerData := PlayerDataOP?, Core := CoreOP?):
            SaveData := Core.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent)
            Print("Crowns Updated")
            CrownText.SetText(S2M("{SaveData.Crowns}"))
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