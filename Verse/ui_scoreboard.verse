using { UserInterface.VerseWidgets.Scoreboard_Widget }
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

ui_scoreboard_slot := class:
    var Widget: ?stack_box_slot = false

    var Score:text_block = text_block:
        DefaultTextColor := MakeColorFromHex("#000000")
        DefaultJustification := text_justification.Right

    var Name:text_block = text_block:
        DefaultTextColor := MakeColorFromHex("#000000")
        DefaultJustification := text_justification.Right

    var Background: color_block = color_block:
        DefaultColor := MakeColorFromHex("#FF0000FF")

    var LeftPlug: texture_block = texture_block:
        DefaultImage := scoreboad_left_plug
        DefaultDesiredSize := vector2{X:=16.0, Y:=32.0}

    var RightPlug: texture_block = texture_block:
        DefaultImage := scoreboad_right_plug
        DefaultDesiredSize := vector2{X:=16.0, Y:=32.0}

ui_scoreboard := class:
    var CoreOP: ?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false

    var Slots: []ui_scoreboard_slot = array{}

    Initialize(RefCore: core_device, PlayerData:player_data):void={
        set CoreOP = option { RefCore } 
        set Canvas = CreateCanvas()
        set PlayerDataOP = option { PlayerData } 
        spawn { UpdateLoop() }
    }

    UpdateLoop()<suspends>:void={
    if (Core := CoreOP?, PlayerData := PlayerDataOP?):
        sync:
            PlayerData.RemovedEvent.Await()
            loop:
                for (ID := 0..2):
                    if (Slot := Slots[ID], Tuple := Core.TaggingSystem.SortedPlayers[ID]):
                        Slot.Name.SetText(A2M(Tuple(0)))
                        Slot.Score.SetText(S2M("{Tuple(1)}"))
                    else if(Slot := Slots[ID]):
                        Slot.Name.SetText(S2M(""))
                            Slot.Score.SetText(S2M(""))
                Sleep(0.51)

    <#
            if (Tuple := Core.RoundManager.TopThreePlayers[0]):
                #TopOnePlayer.SetText(A2M(Tuple(0)) + "\n{Tuple(1)}")
                TopOnePlayer.SetText(A2M(Tuple(0)))
                TopOnePlayerScore.SetText(S2M("\n{Tuple(1)}"))
            else:
                TopOnePlayer.SetText(S2M(""))
                TopOnePlayerScore.SetText(S2M(""))
                #>
    }

    CreateCanvas():canvas={
        canvas:
            Slots := array:
                canvas_slot {
                Anchors := anchors{}.BottomRight()
                Offsets := CreateMargin(-50,-200,0,0)
                Alignment := vector2{}.BottomRight()
                SizeToContent := true
                ZOrder := 0
                Widget := overlay:
                    Slots := array:
                        overlay_slot {
                        Padding := margin{}
                        HorizontalAlignment := horizontal_alignment.Fill
                        VerticalAlignment := vertical_alignment.Fill
                        Widget := stack_box:
                            Orientation := orientation.Vertical
                            Slots := array:
                                GenerateRow("#F4599AFF", "#FFFFFFFF")
                                GenerateRow("#E1FF45FF", "#000000FF")
                                GenerateRow("#6D7FBBFF", "#FFFFFFFF")
                        }
                }


    } 

    GenerateRow(StrColor: string, StrTextColro: string):stack_box_slot={
        Color := MakeColorFromHex(StrColor)
        TextColor := MakeColorFromHex(StrTextColro)
        var NewSlot: ui_scoreboard_slot = ui_scoreboard_slot{}
        NewSlot.Score.SetText(S2M(""))
        NewSlot.Name.SetText(S2M(""))
        NewSlot.Background.SetColor(Color)
        NewSlot.LeftPlug.SetTint(Color)
        NewSlot.RightPlug.SetTint(Color)
        NewSlot.Name.SetTextColor(TextColor)
        NewSlot.Score.SetTextColor(TextColor)

        StackBoxSlot := stack_box_slot:
            Padding := CreateMargin(0,5,0,5)
            HorizontalAlignment := horizontal_alignment.Right
            VerticalAlignment := vertical_alignment.Fill
            Widget := overlay:
                Slots := array:
                    overlay_slot{ # BG color
                    Padding := CreateMargin(14,0,14,0)
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Widget := NewSlot.Background
                    }
                    overlay_slot{ 
                    Padding := CreateMargin(0,0,0,0)
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Widget := stack_box:
                        Orientation := orientation.Horizontal
                            Slots := array:
                                stack_box_slot{ # Left plug
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := NewSlot.LeftPlug
                                }
                                stack_box_slot{ # Score
                                Padding := CreateMargin(10.0,0.0,30.0,0.0)
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Center
                                Widget := NewSlot.Score
                                }
                                stack_box_slot{ # Name
                                Padding := CreateMargin(0.0,0.0,10.0,0.0)
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Center
                                Distribution := option {1.0}
                                Widget := NewSlot.Name
                                }
                                stack_box_slot{ # Right plug
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Right
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := NewSlot.RightPlug
                                }

                    }

        set NewSlot.Widget = option { StackBoxSlot }
        set Slots += array { NewSlot }

        return StackBoxSlot
    }

    Show():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?], not IsOpen?):
            PlayerUI.AddWidget(Canvas, player_ui_slot{InputMode := ui_input_mode.None})
            set IsOpen = true

    Hide():void=
        if(PlayerUI := GetPlayerUI[PlayerDataOP?.Player?]):
            PlayerUI.RemoveWidget(Canvas)    
            set IsOpen = false 