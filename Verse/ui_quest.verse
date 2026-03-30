using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Simulation }
using { /Verse.org/Random }
using { /Verse.org/Assets }
using { UserInterface.VerseWidgets.Quest_Widget }

ui_quest_slot := class:
    var Hidden: logic = false
    var Widget: stack_box = stack_box{Orientation := orientation.Vertical}
    var TitleText: text_block = text_block{}
    var DescriptionText: text_block = text_block{}
    var CounterText: text_block = text_block{}

ui_quest := class():
    var CoreOP: ?core_device = false
    var PlayerDataOP: ?player_data = false
    var Canvas:canvas = canvas{}
    var IsOpen:logic = false

    var TutorialQuestSlot: ui_quest_slot = ui_quest_slot{}
    var DailyQuestSlot: ui_quest_slot = ui_quest_slot{}
    var FactionQuestSlot: ui_quest_slot = ui_quest_slot{}

    FameAmountText:text_block = text_block:
        DefaultTextColor := NamedColors.White
        DefaultShadowOffset := option{vector2{X := 1.0, Y := 1.0}}
        DefaultShadowOpacity := 0.0
        DefaultJustification := text_justification.Right

    Initialize(RefCore: core_device, PlayerData:player_data):void={
        set CoreOP = option{ RefCore }
        set Canvas = CreateCanvas()
        set PlayerDataOP = option { PlayerData } 

        TutorialQuestSlot.TitleText.SetText(S2M(" Tutorial Quest"))
        DailyQuestSlot.TitleText.SetText(S2M(" Daily Quest"))
        FactionQuestSlot.TitleText.SetText(S2M(" Faction Quest"))

        Hide(TutorialQuestSlot)
        Hide(DailyQuestSlot)
        Hide(FactionQuestSlot)
    }

    CreateCanvas():canvas={
        canvas:
            Slots := array:
                canvas_slot: 
                    Anchors := anchors{}.TopLeft()
                    Offsets := CreateMargin(10, 300, 400, 500)
                    Alignment := vector2{}.TopLeft()
                    SizeToContent := true
                    ZOrder := 0
                    Widget := CreateWidgetSlots()
    }

    CreateWidgetSlots():widget={
        set TutorialQuestSlot = CreateSlot(MakeColorFromHex("#4A5271"), quest_title_bg_1)
        set DailyQuestSlot = CreateSlot(MakeColorFromHex("#849235"), quest_title_bg_2)
        set FactionQuestSlot = CreateSlot(MakeColorFromHex("#8C4060"), quest_title_bg_3)

        stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot: 
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Top
                    Distribution := false
                    Padding := CreateMargin(0,10,0,0)
                    Widget := TutorialQuestSlot.Widget
                stack_box_slot: 
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Top
                    Distribution := false
                    Padding := CreateMargin(0,10,0,0)
                    Widget := DailyQuestSlot.Widget
                stack_box_slot: 
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Top
                    Distribution := false
                    Padding := CreateMargin(0,10,0,0)
                    Widget := FactionQuestSlot.Widget
    }

    CreateSlot(MainColor: color, TilteBG: texture):ui_quest_slot={
        var NewQuestSlot: ui_quest_slot = ui_quest_slot:
            TitleText := text_block:
                DefaultText := S2M("NO TITLE")
                DefaultTextColor := MakeColorFromHex("#FFFFFF")
                DefaultShadowOffset := option{vector2{X:=2.0,Y:=2.0}}
                DefaultShadowColor := MakeColorFromHex("#000000")
                DefaultShadowOpacity := 0.75
            CounterText := text_block:
                DefaultText := S2M("9999 / INF ")
                DefaultTextColor := MainColor
                DefaultShadowOffset := option{vector2{X:=2.0,Y:=2.0}}
                DefaultShadowColor := MakeColorFromHex("#000000")
                DefaultShadowOpacity := 0.75
            DescriptionText := text_block:
                DefaultText := S2M("NO DESCRIPTION")
                DefaultTextColor := MakeColorFromHex("#FFFFFF")

        NewQuestSlot.TitleText.SetJustification(text_justification.Left)
        NewQuestSlot.CounterText.SetJustification(text_justification.Right)

        TextBackgroundColor := quest_widget_background_material{}
        set TextBackgroundColor.time_offset = GetRandomFloat(0.0, 99999.0)
        set TextBackgroundColor.bg_color = MainColor
        
        StackBox := stack_box:
            Orientation := orientation.Vertical
            Slots := array:
                stack_box_slot: 
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Fill
                    Distribution := false
                    Padding := CreateMargin(0,0,0,0)
                    Widget := overlay:
                        Slots := array:
                            overlay_slot:
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := texture_block:
                                    DefaultImage := TilteBG
                            overlay_slot:
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := NewQuestSlot.TitleText
                            overlay_slot:
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := NewQuestSlot.CounterText
                stack_box_slot: 
                    HorizontalAlignment := horizontal_alignment.Fill
                    VerticalAlignment := vertical_alignment.Top
                    Distribution := false
                    Padding := CreateMargin(0,0,0,0)
                    Widget := overlay:
                        Slots := array:
                            overlay_slot:
                                Padding := CreateMargin(0,0,0,0)
                                HorizontalAlignment := horizontal_alignment.Fill
                                VerticalAlignment := vertical_alignment.Fill
                                Widget := texture_block:
                                    DefaultImage := TilteBG 
                                    DefaultTint := MakeColorFromHex("#888888")
                                #Widget := material_block:
                                    #DefaultImage := TextBackgroundColor
                                    #DefaultDesiredSize := vector2{X:=512.0,Y:=48.0}
                            overlay_slot:
                                Padding := CreateMargin(5,5,5,10)
                                HorizontalAlignment := horizontal_alignment.Left
                                VerticalAlignment := vertical_alignment.Top
                                Widget := NewQuestSlot.DescriptionText

        set NewQuestSlot.Widget = StackBox
        return NewQuestSlot
    }

    Hide(UIQuestSlot: ui_quest_slot):void={
        UIQuestSlot.Widget.SetVisibility(widget_visibility.Collapsed)
        set UIQuestSlot.Hidden = true
    }

    Show(UIQuestSlot: ui_quest_slot):void={
        UIQuestSlot.Widget.SetVisibility(widget_visibility.Visible)
        set UIQuestSlot.Hidden = false
    }

    UpdateData(UIQuestSlot: ui_quest_slot, Description: string, Goal: int):void={
        UIQuestSlot.DescriptionText.SetText(S2M("{Description} "))
        UIQuestSlot.CounterText.SetText(S2M("0 / {Goal} "))
    }

    UpdateCounter(UIQuestSlot: ui_quest_slot, Value: int, Goal: int):void={
        UIQuestSlot.CounterText.SetText(S2M("{Clamp(Value, 0, Goal)} / {Goal} "))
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

