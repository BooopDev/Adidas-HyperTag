using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }

spinner := class<concrete>:
    
    @editable LuckyWheelProp:creative_prop = creative_prop{}
    @editable ItemGranter:item_granter_device = item_granter_device{}
    @editable ConditionalButton:conditional_button_device = conditional_button_device{}
    @editable SlotsNumber:int = 12
    @editable LuckyWheelCost:int = 500
    @editable WinAudio:audio_player_device = audio_player_device{}
    @editable StartAudio:audio_player_device = audio_player_device{}
    @editable Timer:timer_device = timer_device{}
    LuckyWheelMI: Art.ItemWheel.MI_ItemWheel_Screen_material = Art.ItemWheel.MI_ItemWheel_Screen_material{}

    var WheelActive:logic = false
    var CurrentPlayer:?agent = false
    var CoreOP:?core_device = false

    Initialize(Core:core_device):void={
        set CoreOP = option{Core}
        LuckyWheelProp.SetMaterial(LuckyWheelMI)
        ConditionalButton.ActivatedEvent.Subscribe(OnButtonPressed)
        ConditionalButton.NotEnoughItemsEvent.Subscribe(OnButtonPressedFailed)
        ConditionalButton.SetItemCountRequired(0, LuckyWheelCost)
    }
        
    OnButtonPressed(Agent:agent):void={
        if (not WheelActive?, Core := CoreOP?, PlayerData := Core.NonSpectatorList()[Agent]):
            set CurrentPlayer = option{Agent}
            Core.PersistenceManager.RemoveGoals[Agent, LuckyWheelCost] or void
            PlayerData.WidgetManager.RoleUI.UpdateGoalsText()
            Core.PersistenceManager.UpdateGold(Agent)
            ConditionalButton.Disable()
            spawn {OnLuckyWheelActivated()}
    }

    OnButtonPressedFailed(Agent:agent):void={
        if (Core := CoreOP?):
            Core.PersistenceManager.UpdateGold(Agent)
    }

    OnLuckyWheelActivated()<suspends>:void={
        StartAudio.Play()
        set WheelActive = true
        var SpinSpeed:float = GetRandomFloat(0.5, 2.0)
        loop:
            set LuckyWheelMI.Rotation += SpinSpeed
            if (LuckyWheelMI.Rotation >= (SlotsNumber - 1) * 1.0):
                set LuckyWheelMI.Rotation = 0.0
            if (SpinSpeed > 0.0):
                set SpinSpeed -= GetRandomInt(1, 3) * 0.01 # Additional randomness 
            else:
                if (WinSlotIndex := Round[LuckyWheelMI.Rotation]):
                    spawn {FinishRotation(WinSlotIndex)}
                    break

            Sleep(0.01)
    }

    FinishRotation(WinSlotIndex:int)<suspends>:void={
        loop:
            if (LuckyWheelMI.Rotation > WinSlotIndex * 1.0):
                set LuckyWheelMI.Rotation -= 0.01
            else:
                set LuckyWheelMI.Rotation += 0.01

            if (WinSlotIndex * 1.0 >= LuckyWheelMI.Rotation - 0.1 and WinSlotIndex * 1.0 <= LuckyWheelMI.Rotation + 0.1):
                set LuckyWheelMI.WinSlot = (WinSlotIndex + 1) * 1.0
                Print("WinSlotIndex: {LuckyWheelMI.WinSlot}")
                OnRewardGranted(WinSlotIndex)
                Sleep(5.0)
                set LuckyWheelMI.WinSlot = 0.0
                break

            Sleep(0.01)
    }

    OnRewardGranted(WinSlotIndex:int):void={
        WinAudio.Play()
        Print("Index: {WinSlotIndex}")
        
        if (Player := CurrentPlayer?):
            Timer.Reset(Player)
            case (WinSlotIndex):
                3 =>
                    Timer.Start(Player)
                    ItemGranter.GrantItemIndex(Player, WinSlotIndex)
                9 =>
                    Timer.Start(Player)
                    ItemGranter.GrantItemIndex(Player, WinSlotIndex)
                10 => GiveCrowns(Player)
                11 => GiveGoals(Player)
                _ => ItemGranter.GrantItemIndex(Player, WinSlotIndex)
            
            set WheelActive = false
            set CurrentPlayer = false
            ConditionalButton.Enable()
    }

    GiveGoals(Agent:agent):void={
        if (Core := CoreOP?, PlayerData := Core.PlayerList[Agent], Core.PersistenceManager.IncrementGoals[Agent, 4000]):
            Core.PersistenceManager.UpdateGold(Agent)
            PlayerData.WidgetManager.RoleUI.UpdateGoalsText()
    }

    GiveCrowns(Agent:agent):void={
        if (Core := CoreOP?, PlayerData := Core.PlayerList[Agent], Core.PersistenceManager.IncrementCrowns[Agent, ?Amount := 1]):
            Core.PersistenceManager.UpdateGold(Agent)
            PlayerData.WidgetManager.RoleUI.UpdateCrownsText()
    }