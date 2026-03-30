using { /Fortnite.com }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }
using { UserInterface.VerseWidgets }
using { UserInterface.VerseWidgets.EndGame_Widget }

UIEndGameContinueText<localizes> : message = ""

XpLevelBands: []int = array{1250, 3900, 8100, 13800, 21100, 30000, 40500, 52700, 66400, 81900, 99000, 117700, 138300, 160300, 184200, 209700, 236400, 265800, 296400, 328800, 362350, 397600, 434600, 473400, 513900, 556100, 590100, 635800, 683300, 732500, 783500, 821500, 859000, 897500, 935000, 971500, 1050000, 1090500, 1138000, 1181500, 1220000, 1256000, 1298000, 1337500, 1383000, 1420500, 1470000, 1511500, 1550000, 1597500, 1639000, 1680500, 1720000, 1762500, 1796000, 1821900, 1860000, 1905500, 1942000, 1980500, 2024000, 2077500, 2112000, 2177500, 2244000, 2311500, 2380000, 2449500, 2520000, 2591500, 2664000, 2737500, 2812000, 2887500, 2964000, 3041500, 3120000, 3199500, 3280000, 3361500, 3444000, 3527500, 3612000, 3697500, 3784000, 3871500, 3960000, 4049500, 4140000, 4231500, 4324000, 4417500, 4512000, 4607500, 4704000, 4801500, 4900000, 4999500, 5100000, 5201500, 5304000, 5407500, 5512000, 5617500, 5724000, 5831500, 5940000, 6049500, 6160000, 6271500, 6384000, 6497500, 6612000, 6727500, 6844000, 6961500, 7080000, 7199500, 7320000, 7441500, 7564000, 7687500, 7812000, 7937500, 8064000, 8191500, 8320000, 8449500, 8580000, 8711500, 8844000, 8977500, 9112000, 9247500, 9384000, 9521500, 9660000, 9799500, 9940000, 10081500, 10224000, 10367500, 10512000, 10657500, 10804000, 10951500, 11100000, 11249500, 11400000, 11551500, 11704000, 11857500, 12012000, 12167500, 12324000, 12481500, 12640000, 12799500, 12960000, 13121500, 13284000, 13447500, 13612000, 13777500, 13944000, 14111500, 14280000, 14449500, 14620000, 14791500, 14964000, 15137500, 15312000, 15487500, 15664000, 15841500, 16020000, 16199500, 16380000, 16561500, 16744000, 16927500, 17112000, 17297500, 17484000, 17671500, 17860000, 18049500, 18240000, 18431500, 18624000, 18817500, 19012000, 19207500, 19404000, 19601500, 19800000, 19999500, 20200000, 20400000}

ui_endgmae := class():
    var CoreOP: ?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false

    var EndGameUIBG: EndGame_Widget_BG = EndGame_Widget_BG{}
    var BarOld: color_block = color_block:
        DefaultColor := MakeColorFromHex("#E1FF45FF")
    var BarNew: color_block = color_block:
        DefaultColor := MakeColorFromHex("#F4599AFF")
    BarOldMaxWidth: int = 504
    BarOldHeight: int = 42
    BarNewMaxWidth: int = 504
    BarNewHeight: int = 42

    FameEarnedText:text_block = text_block:
        DefaultTextColor := NamedColors.Black
        DefaultJustification := text_justification.Left

    GoalsEarnedText:text_block = text_block:
        DefaultTextColor := NamedColors.Black
        DefaultJustification := text_justification.Right

    FameEarnedTitleText:text_block = text_block:
        DefaultTextColor := NamedColors.Black
        DefaultJustification := text_justification.Left

    GoalsEarnedTitleText:text_block = text_block:
        DefaultTextColor := NamedColors.Black
        DefaultJustification := text_justification.Right

    CelebrityLevelText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultJustification := text_justification.Left

    TopOnePlayer:text_block = text_block:
        DefaultTextColor := NamedColors.Black
        DefaultJustification := text_justification.Left

    TopTwoPlayer:text_block = text_block:
        DefaultTextColor := NamedColors.Black
        DefaultJustification := text_justification.Left

    TopThreePlayer:text_block = text_block:
        DefaultTextColor := NamedColors.Black
        DefaultJustification := text_justification.Left

    TopOnePlayerScore:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultJustification := text_justification.Left

    TopTwoPlayerScore:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultJustification := text_justification.Left

    TopThreePlayerScore:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultJustification := text_justification.Left

    CelebrityLevelNumberText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultShadowOffset := option{vector2{X := 0.5, Y := 0.5}}
        DefaultShadowOpacity := 1.0
        DefaultShadowColor := NamedColors.Black
        DefaultJustification := text_justification.Right

    ContinueButton : button_quiet = button_quiet{DefaultText := UIEndGameContinueText}

    Initialize(RefCore: core_device, PlayerData:player_data):void={
        set CoreOP = option{ RefCore }
        set Canvas = CreateCanvas()
        set PlayerDataOP = option { PlayerData } 
        FameEarnedTitleText.SetText(S2M("Skill earned"))
        GoalsEarnedTitleText.SetText(S2M("$ Earned"))
        FameEarnedText.SetText(S2M("00000"))
        GoalsEarnedText.SetText(S2M("$00000"))
        CelebrityLevelText.SetText(S2M("Level: 00000"))
        CelebrityLevelNumberText.SetText(S2M("+00000"))
        TopOnePlayer.SetText(S2M(""))
        TopTwoPlayer.SetText(S2M(""))
        TopThreePlayer.SetText(S2M(""))
        TopOnePlayerScore.SetText(S2M(""))
        TopTwoPlayerScore.SetText(S2M(""))
        TopThreePlayerScore.SetText(S2M(""))
        ContinueButton.SetEnabled(true)
        BarNew.SetDesiredSize(vector2{X:=BarNewMaxWidth*1.0,Y:=BarNewHeight*1.0})
        BarOld.SetDesiredSize(vector2{X:=BarOldMaxWidth*1.0,Y:=BarOldHeight*1.0})
        ContinueButton.OnClick().Subscribe(CallbackContineueUIButtonClick)
    }

    CreateCanvas():canvas={
        canvas:
            Slots := array:
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(0, 0, 0, 0)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 0
                    Widget := EndGameUIBG
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(965, -(475-81), 258, 81)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := FameEarnedText
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(965, -414, 258, 81)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 1
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := FameEarnedTitleText
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(1380, -(476-79), 260, 79)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 2
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := GoalsEarnedText
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(1380, -414, 260, 79)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 2
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Center
                                VerticalAlignment := vertical_alignment.Center
                                Widget := GoalsEarnedTitleText
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(1100,-600, 400, 40)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 2
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := CelebrityLevelText
                canvas_slot:
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(728+357, -(367-BarOldHeight-37)-270, BarOldMaxWidth, BarOldHeight)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 3
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := BarNew
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := BarOld
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(565, -70, 800, 80)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 4
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := ContinueButton
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(388+210+420,-290-270, 534, 40)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 4
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := CelebrityLevelNumberText
                # Top three players
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(380+20,-587, 340, 30)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 4
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := TopOnePlayer
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := TopOnePlayerScore
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(380,-435, 534, 40)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 4
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := TopTwoPlayer
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := TopTwoPlayerScore
                canvas_slot: 
                    Anchors := anchors{}.BottomLeft()
                    Offsets := CreateMargin(380,-325, 534, 40)
                    Alignment := vector2{}.BottomLeft()
                    SizeToContent := false
                    ZOrder := 4
                    Widget := overlay:
                        Slots := array:
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := TopThreePlayer
                            overlay_slot: 
                                Padding := margin{}
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Bottom
                                Widget := TopThreePlayerScore
    }

    CallbackContineueUIButtonClick(WidgetMessage: widget_message):void={
        Print("CLIKC")
        Hide()
    }
    
    FillWithDataAndShowInteractive(OldCelebrityXP: int, Fame: int, Goals: int):void={
        loop:
            var Level: int = 0
            for (XpBand : XpLevelBands):
                if (OldCelebrityXP + Fame < XpBand):
                    var XPBandEnd: int = XpBand
                    var XPBandStart: int = 0
                    if (Level <> 0, PrevXPBand := XpLevelBands[Level - 1]). set XPBandStart = PrevXPBand

                    var OldBarXP: float = 0.0
                    var NewBarXP: float = 0.0
                    if (OldCelebrityXP >= XPBandStart):
                        set OldBarXP = (OldCelebrityXP - XPBandStart) * 1.0
                        OldBarWidth := BarOldMaxWidth * (OldBarXP / ((XPBandEnd - XPBandStart) * 1.0))
                        BarOld.SetDesiredSize(vector2{X:=OldBarWidth,Y:=BarOldHeight*1.0})
                    else:
                        BarOld.SetDesiredSize(vector2{X:=0.0,Y:=BarOldHeight*1.0})
                    
                    set NewBarXP = (OldCelebrityXP + Fame - XPBandStart) * 1.0
                    NewBarWidth := BarNewMaxWidth * (NewBarXP / ((XPBandEnd - XPBandStart) * 1.0))
                    BarNew.SetDesiredSize(vector2{X:=NewBarWidth,Y:=BarOldHeight*1.0})

                    CelebrityLevelText.SetText(S2M("Level: {Level}"))

                    #Print("OldXP: {OldCelebrityXP}, NewXP: {OldCelebrityXP + Fame }, Band: {XPBandStart} to {XPBandEnd}, LVL: {Level}, Bar Range: old {OldBarXP}, new {NewBarXP} out of {XPBandEnd - XPBandStart}")

                    break
                set Level += 1
                if (Core := CoreOP?, Agent := PlayerDataOP?.Agent) then Core.AccoladeManager.LevelUp.Award(Agent)
            break
            

        FameEarnedText.SetText(S2M("\n{Fame}"))
        GoalsEarnedText.SetText(S2M("\n$ {Goals}"))
        CelebrityLevelNumberText.SetText(S2M("+{Fame}"))

        if (Core := CoreOP?):
            if (Tuple := Core.TaggingSystem.SortedPlayers[0], Agent := Tuple(0)):
                #TopOnePlayer.SetText(A2M(Tuple(0)) + "\n{Tuple(1)}")
                TopOnePlayer.SetText(A2M(Agent))
                TopOnePlayerScore.SetText(S2M("\n{Tuple(1)}"))
            else:
                TopOnePlayer.SetText(S2M(""))
                TopOnePlayerScore.SetText(S2M(""))

            if (Tuple := Core.TaggingSystem.SortedPlayers[1]):
                TopTwoPlayer.SetText(A2M(Tuple(0)))
                TopTwoPlayerScore.SetText(S2M("\n{Tuple(1)}"))
                Core.AccoladeManager.Second.Award(Tuple(0))
            else:
                TopTwoPlayer.SetText(S2M(""))
                TopTwoPlayerScore.SetText(S2M(""))

            if (Tuple := Core.TaggingSystem.SortedPlayers[2]):
                TopThreePlayer.SetText(A2M(Tuple(0)))
                TopThreePlayerScore.SetText(S2M("\n{Tuple(1)}"))
                Core.AccoladeManager.Third.Award(Tuple(0))
            else:
                TopThreePlayer.SetText(S2M(""))
                TopThreePlayerScore.SetText(S2M(""))
                

        ShowInteractive()
    }

    ShowInteractive():void=
        if (PlayerUI := GetPlayerUI[PlayerDataOP?.Player?], IsOpen?). Hide()
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?], not IsOpen?):
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode := ui_input_mode.All})
            set IsOpen = true

    Hide():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?]):
            PlayerUI.RemoveWidget(Canvas)    
            set IsOpen = false 