using { UserInterface.VerseWidgets.Ability_Widget }
using { UserInterface.VerseWidgets.Ability_Widget.Icons }
using { UserInterface.VerseWidgets.Ability_Widget.Materials }
using { Meshes }
using { StylizedProjectileVFX_Pack.Effects.IceProjectile }
using { MaterialLibrary.BlackHole }
using { /Fortnite.com }
using { /Fortnite.com/Characters }
using { /Fortnite.com/Devices }
using { /Fortnite.com/Playspaces }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /UnrealEngine.com/Temporary/SpatialMath }
using { /UnrealEngine.com/Temporary/UI }
using { /Verse.org/Colors }
using { /Verse.org/Random }
using { /Verse.org/Simulation }
using { /Verse.org/Simulation/Tags }
using { /Verse.org/Assets }

# ! Depricated
ability_type := enum<persistable>{
    None,                # No ability
    SpeedBuff,           # Temporary speed boost
    SprintRush,          # Short speed boost on sprint 
    Shockwave,           # Push everyone away including yourself
    RocketJump,          # Fly up then forward
    DoubleJump,          # Can do extra jump when in air
    RootArea,            # Slow everyone down around you
    Cloak,               # Invisiblity for limited time
    ForwardLeap          # Fly forward on use
}

ability_type_v2 := enum{
    None,                # No ability
    SpeedBuff,           # Temporary speed boost
    SprintRush,          # Short speed boost on sprint 
    Shockwave,           # Push everyone away including yourself
    RocketJump,          # Fly up then forward
    DoubleJump,          # Can do extra jump when in air
    RootArea,            # Slow everyone down around you
    Cloak,               # Invisiblity for limited time
    ForwardLeap,         # Fly forward on use
    Bubble,
    Ice, # Ice Blast
    BubbleTrap,
    IceTrap,
    Moon, # Low Gravity
    SuperDash,
    Staircase # Portable Staircase
}

AbilityIDMap: [int]ability_type_v2 = map{
    0 => ability_type_v2.SpeedBuff,
    1 => ability_type_v2.SprintRush,
    2 => ability_type_v2.Shockwave,
    3 => ability_type_v2.RocketJump,
    4 => ability_type_v2.DoubleJump,
    5 => ability_type_v2.RootArea,
    6 => ability_type_v2.Cloak,
    7 => ability_type_v2.ForwardLeap,
    8 => ability_type_v2.Bubble,
    9 => ability_type_v2.Ice,
    10 => ability_type_v2.BubbleTrap,
    11 => ability_type_v2.IceTrap,
    12 => ability_type_v2.Moon,
    13 => ability_type_v2.SuperDash,
    14 => ability_type_v2.Staircase
}

GetAbilityTypeID(AbilityType: ability_type_v2)<transacts>:?int={
    for (Index -> Ability : AbilityIDMap, Ability = AbilityType). return option { Index }
    return false
}

GetAbilityTypeFromID(ID: int)<transacts>:?ability_type_v2={
    for (Index -> Ability : AbilityIDMap, Index = ID). return option { Ability }
    return false
}

ability_vfx := class {
    @editable Add: visual_effect_powerup_device = visual_effect_powerup_device{}
    @editable Clear: visual_effect_powerup_device = visual_effect_powerup_device{}
}

ability_SpeedBuff := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 25.0
    @editable Cooldown_2: float = 15.0
    @editable Cooldown_3: float = 12.0
    @editable MoveMod_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_3: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_SprintRush := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 8.0
    @editable Cooldown_2: float = 4.0
    @editable Cooldown_3: float = 3.0
    @editable MoveMod_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_3: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_RocketJump := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 25.0
    @editable Cooldown_2: float = 20.0
    @editable Cooldown_3: float = 17.0
    @editable MoveMod_Up_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Forward_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Up_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Forward_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Up_3: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Forward_3: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_SuperDash := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 20.0
    @editable Cooldown_2: float = 18.0
    @editable Cooldown_3: float = 15.0
    @editable MoveMod_Up_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Forward_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Up_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Forward_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Up_3: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_Forward_3: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_DoubleJump := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 3.0
    @editable Cooldown_2: float = 2.0
    @editable Cooldown_3: float = 1.5
    @editable MoveMod_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_3: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_ForwardLeap := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 15.0
    @editable Cooldown_2: float = 10.0
    @editable Cooldown_3: float = 8.0
    @editable MoveMod_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_3: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_RootArea := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 20.0
    @editable Cooldown_2: float = 15.0
    @editable Cooldown_3: float = 12.0
    @editable Distance_1: float = 1500.0
    @editable Distance_2: float = 2000.0
    @editable Distance_3: float = 2250.0
    @editable MoveMod_1: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_2: movement_modulator_device = movement_modulator_device{}
    @editable MoveMod_3: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable VfxYourself: ability_vfx = ability_vfx{}
    @editable VfxOthers: ability_vfx = ability_vfx{}
}

ability_Shockwave := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 25.0
    @editable Cooldown_2: float = 20.0
    @editable Cooldown_3: float = 17.0
    @editable ExpBarrel_1: explosive_device =explosive_device{}
    @editable ExpBarrel_2: explosive_device =explosive_device{}
    @editable ExpBarrel_3: explosive_device =explosive_device{}
    var ExplosiveBarrelInUse: logic = false
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
    @editable AudioPlayer: audio_player_device = audio_player_device{}
}

ability_Cloak := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 25.0
    @editable Cooldown_2: float = 20.0
    @editable Cooldown_3: float = 17.0
    @editable Duration_1: float = 5.0
    @editable Duration_2: float = 8.0
    @editable Duration_3: float = 10.0
    @editable Analytics: analytics_device = analytics_device{}
}

ability_Bubble := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 12.0
    @editable Cooldown_2: float = 10.0
    @editable Cooldown_3: float = 8.0
    @editable Duration_1: float = 2.0
    @editable Duration_2: float = 2.0
    @editable Duration_3: float = 2.0
    @editable MoveMod_1: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_Ice := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 2.0
    @editable Cooldown_2: float = 2.0
    @editable Cooldown_3: float = 2.0
    @editable SphereRadius_1: float = 0.5
    @editable SphereRadius_2: float = 1.0
    @editable SphereRadius_3: float = 1.5
    @editable GrindPowerup_1: grind_powerup_device = grind_powerup_device{}
    @editable GrindPowerup_2: grind_powerup_device = grind_powerup_device{}
    @editable GrindPowerup_3: grind_powerup_device = grind_powerup_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_BubbleTrap := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 2.0
    @editable Cooldown_2: float = 2.0
    @editable Cooldown_3: float = 2.0
    @editable Duration_1: float = 8.0
    @editable Duration_2: float = 10.0
    @editable Duration_3: float = 12.0
    @editable MoveMod_1: movement_modulator_device = movement_modulator_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_IceTrap := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 2.0
    @editable Cooldown_2: float = 2.0
    @editable Cooldown_3: float = 2.0
    @editable Duration_1: float = 8.0
    @editable Duration_2: float = 10.0
    @editable Duration_3: float = 12.0
    @editable GrindPowerup_1: grind_powerup_device = grind_powerup_device{}
    @editable GrindPowerup_2: grind_powerup_device = grind_powerup_device{}
    @editable GrindPowerup_3: grind_powerup_device = grind_powerup_device{}
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_Moon := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 16.0
    @editable Cooldown_2: float = 16.0
    @editable Cooldown_3: float = 16.0
    @editable Duration_1: float = 8.0
    @editable Duration_2: float = 8.0
    @editable Duration_3: float = 8.0
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
}

ability_Staircase := class<concrete> {
    Levels: int = 3
    @editable Cooldown_1: float = 15.0
    @editable Cooldown_2: float = 12.0
    @editable Cooldown_3: float = 10.0
    @editable Duration_1: float = 5.0
    @editable Duration_2: float = 7.0
    @editable Duration_3: float = 9.0
    @editable Analytics: analytics_device = analytics_device{}
    @editable Vfx: ability_vfx = ability_vfx{}
    @editable StairProp:creative_prop_asset = DefaultCreativePropAsset
}

abilities := class<concrete>{
    @editable SpeedBuff: ability_SpeedBuff = ability_SpeedBuff{}
    @editable SprintRush: ability_SprintRush = ability_SprintRush{}
    @editable RocketJump: ability_RocketJump = ability_RocketJump{}
    @editable DoubleJump: ability_DoubleJump = ability_DoubleJump{}
    @editable ForwardLeap: ability_ForwardLeap = ability_ForwardLeap{}
    @editable RootArea: ability_RootArea = ability_RootArea{}
    @editable Shockwave: ability_Shockwave = ability_Shockwave{}
    @editable Cloak: ability_Cloak = ability_Cloak{}
    @editable Bubble: ability_Bubble = ability_Bubble{}
    @editable Ice: ability_Ice = ability_Ice{}
    @editable IceTrap: ability_IceTrap = ability_IceTrap{}
    @editable BubbleTrap: ability_BubbleTrap = ability_BubbleTrap{}
    @editable Moon: ability_Moon = ability_Moon{}
    @editable SuperDash: ability_SuperDash = ability_SuperDash{}
    @editable Staircase: ability_Staircase = ability_Staircase{}
}

remote_trigger := class<concrete>{
    @editable RootProp: creative_prop = creative_prop{}
    @editable TriggerProp: creative_prop = creative_prop{}
    @editable Volume: volume_device = volume_device{}
    var Busy: logic = false
}

remote_trigger_trap := class<concrete>{
    @editable RootProp: creative_prop = creative_prop{}
    @editable Volume: volume_device = volume_device{}
    var Busy: logic = false
}
    
abilities_manager := class():
    @editable InputJump: input_trigger_device = input_trigger_device{}
    @editable InputSprint: input_trigger_device = input_trigger_device{}
    @editable InputUse: input_trigger_device = input_trigger_device{}

    @editable AbilityMessage:hud_message_device = hud_message_device{}

    @editable DevUpgradeAbiltyButton: button_device = button_device{}

    @editable UpgradeAbiltyButton: []button_device = array{}

    @editable Abilities: abilities = abilities{}
    
    @editable AudioAbilityUsedLocal: audio_player_device = audio_player_device{}
    @editable AudioAbilityUsed: audio_player_device = audio_player_device{}
    @editable AudioAbilityReadyLocal: audio_player_device = audio_player_device{}

    @editable UpgradeAbiltyBeacon: []beacon_device = array{}

    AbilityUsedEvent:event(player) = event(player){}
    AbilityUpgradedEvent:event(player) = event(player){}
    AbilityChangedEvent:event(player) = event(player){}
    AbilityUnlockedEvent:event(player) = event(player){}

    @editable AnalyticsAbilityUpgraded: analytics_device = analytics_device{}

    @editable TriggerEnableUseInput: trigger_device = trigger_device{}
    @editable TriggerDisableUseInput: trigger_device = trigger_device{}

    @editable RemoteTriggers: []remote_trigger = array{}
    @editable RemoteTriggerTraps: []remote_trigger_trap = array{}

    @editable ResetClass:class_and_team_selector_device = class_and_team_selector_device{}
    @editable Class10:class_and_team_selector_device = class_and_team_selector_device{}
    @editable Class11:class_and_team_selector_device = class_and_team_selector_device{}

    var CoreOP:?core_device = false

    Initialize(Core:core_device):void={
        set CoreOP = option{Core}
        if (CoreOP?.EnablePrint?) then Print("Ability System")

        DevUpgradeAbiltyButton.InteractedWithEvent.Subscribe(DevUgradeAbilityButtonPressed)
        
        for (UAButton : UpgradeAbiltyButton):
            UAButton.InteractedWithEvent.Subscribe(DevUgradeAbilityButtonPressed)

        # TODO: Add and remove players from different input handlers based on selected ability
        InputUse.PressedEvent.Subscribe(HandleInputUse)
        InputJump.PressedEvent.Subscribe(HandleInputJump)
        InputSprint.PressedEvent.Subscribe(HandleInputSprint)

        TriggerEnableUseInput.TriggeredEvent.Subscribe(HideUseTrigger)
        TriggerDisableUseInput.TriggeredEvent.Subscribe(ShowUseTrigger)
    }
    
    HandleInputUse(Agent: agent):void={ spawn. HandleInputUseAsync(Agent) }
    HandleInputJump(Agent: agent):void={ spawn. HandleInputJumpAsync(Agent) }
    HandleInputSprint(Agent: agent):void={ spawn. HandleInputSprintAsync(Agent) }

    HandleInputUseAsync(Agent: agent)<suspends>:void={
        if:
            Player := player[Agent]
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
            not PlayerData.AbilityInUseLock?
        then:
            case (PlayerData.ActiveAbility):
                ability_type_v2.ForwardLeap => spawn. ImplForwardLeap(Player, PlayerData) 
                ability_type_v2.RocketJump => spawn. ImplRocketJump(Player, PlayerData) 
                ability_type_v2.SpeedBuff => spawn. ImplSpeedBuff(Player, PlayerData) 
                ability_type_v2.Cloak => spawn. ImplCloak(Player, PlayerData) 
                ability_type_v2.Shockwave => spawn. ImplShockwave(Player, PlayerData)
                ability_type_v2.RootArea => spawn. ImplRootArea(Player, PlayerData)
                ability_type_v2.Bubble => spawn. ImplBubble(Player, PlayerData)
                ability_type_v2.Ice => spawn. ImplIce(Player, PlayerData)
                ability_type_v2.IceTrap => spawn. ImplIceTrap(Player, PlayerData)
                ability_type_v2.BubbleTrap => spawn. ImplBubbleTrap(Player, PlayerData)
                ability_type_v2.Moon => spawn. ImplMoon(Player, PlayerData)
                ability_type_v2.SuperDash => spawn. ImplSuperDash(Player, PlayerData) 
                ability_type_v2.Staircase => spawn. ImplStaircase(Player, PlayerData)
                _ => {}
    }

    HandleInputJumpAsync(Agent: agent)<suspends>:void={
        if:
            Player := player[Agent]
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
            not PlayerData.AbilityInUseLock?
        then:
            case (PlayerData.ActiveAbility):
                ability_type_v2.DoubleJump => spawn. ImplDoubleJump(Player, PlayerData) 
                _ => {}
    }

    HandleInputSprintAsync(Agent: agent)<suspends>:void={
        if:
            Player := player[Agent]
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
            not PlayerData.AbilityInUseLock?
        then:
            case (PlayerData.ActiveAbility):
                ability_type_v2.SprintRush => spawn. ImplSprintRush(Player, PlayerData) 
                _ => {}
    }

    AbilityLevelIncrease(PlayerData: player_data):void={
        MaxLevel := AbilityLevelGetMax(PlayerData)
        set PlayerData.AbilityLevel = Clamp(PlayerData.AbilityLevel + 1, 1, MaxLevel)
        PlayerData.WidgetManager.AbilityUI.UpdateLevel(PlayerData)
        if (CoreOP?.EnablePrint?). Print("Ability level increased to {PlayerData.AbilityLevel}")
    }
    
    AbilityLevelReset(PlayerData: player_data):void={
        set PlayerData.AbilityLevel = 1
        PlayerData.WidgetManager.AbilityUI.UpdateLevel(PlayerData)
        set PlayerData.WidgetManager.AbilityUI.LevelAvailable = 1
    }

    AbilityLevelResetEveryone():void={
        if (Core := CoreOP?):
            for (Player : Core.PlayerList):
                AbilityLevelReset(Player)
    }
    
    SetActiveAbility(Agent: agent, AbilityType: ability_type_v2):void={
        if:
            Player := player[Agent]
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
        then:
            set PlayerData.ActiveAbility = AbilityType
            PlayerData.WidgetManager.AbilityUI.UpdateLevel(PlayerData)
            if (AbilityType = ability_type_v2.None):
                PlayerData.WidgetManager.AbilityUI.Hide()
            else:
                PlayerData.WidgetManager.AbilityUI.Show()
                AbilityChangedEvent.Signal(Player)

            PlayerData.WidgetManager.AbilityUI.AbilityIcon.SetImage(GetAbilityTexture(AbilityType))
    }

    GetAbilityTexture(Ability: ability_type_v2):texture={
        Icon := case (Ability):
            ability_type_v2.ForwardLeap => widget_ability_icon_foward_leap
            ability_type_v2.RocketJump => widget_ability_icon_rocket_jump
            ability_type_v2.SpeedBuff => widget_ability_icon_speed_boost
            ability_type_v2.Cloak => widget_ability_icon_cloak
            ability_type_v2.Shockwave => widget_ability_icon_shock_wave
            ability_type_v2.RootArea => widget_ability_icon_root
            ability_type_v2.DoubleJump => widget_ability_icon_double_jump
            ability_type_v2.SprintRush => widget_ability_icon_sprint_rush
            ability_type_v2.Bubble => widget_ability_icon_gravity_lift
            ability_type_v2.Ice => widget_ability_icon_ice_blast
            ability_type_v2.IceTrap => widget_ability_icon_cloak
            ability_type_v2.BubbleTrap => widget_ability_icon_rocket_jump
            ability_type_v2.Moon => widget_ability_icon_low_gravity
            ability_type_v2.SuperDash => widget_ability_icon_super_dash
            ability_type_v2.Staircase => widget_ability_icon_stairs
            ability_type_v2.None => widget_ability_icon_rocket_jump
        return Icon
    }

    GetCooldownMultiplier(PlayerData: player_data):float={
        SaveData := CoreOP?.PersistenceManager.GetOrCreateSaveData(PlayerData.Agent) or player_save_data{}
        if (SaveData.FactionIndex = 3) then 0.9 else 1.0
    }

    ImplForwardLeap(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.ForwardLeap.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                Abilities.ForwardLeap.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 0.5, Abilities.ForwardLeap.Vfx.Clear)
                Abilities.ForwardLeap.MoveMod_1.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.ForwardLeap.Cooldown_1 * CooldownMultiplier)
            2 =>
                Abilities.ForwardLeap.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 0.5, Abilities.ForwardLeap.Vfx.Clear)
                Abilities.ForwardLeap.MoveMod_2.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.ForwardLeap.Cooldown_2 * CooldownMultiplier)
            3 =>
                Abilities.ForwardLeap.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 0.5, Abilities.ForwardLeap.Vfx.Clear)
                Abilities.ForwardLeap.MoveMod_3.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.ForwardLeap.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    # TODO: Reimplement to use succession of smaller jumps? UP -> Forward -> Up -> Forward -> etc
    ImplRocketJump(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.RocketJump.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                Sleep(0.1)
                Abilities.RocketJump.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.RocketJump.Vfx.Clear)
                Abilities.RocketJump.MoveMod_Up_1.Activate(Player)
                Sleep(0.5)
                Abilities.RocketJump.MoveMod_Forward_1.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.RocketJump.Cooldown_1 * CooldownMultiplier)
            2 =>
                Sleep(0.1)
                Abilities.RocketJump.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.RocketJump.Vfx.Clear)
                Abilities.RocketJump.MoveMod_Up_2.Activate(Player)
                Sleep(0.5)
                Abilities.RocketJump.MoveMod_Forward_2.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.RocketJump.Cooldown_2 * CooldownMultiplier)
            3 =>
                Sleep(0.1)
                Abilities.RocketJump.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.RocketJump.Vfx.Clear)
                Abilities.RocketJump.MoveMod_Up_3.Activate(Player)
                Sleep(0.5)
                Abilities.RocketJump.MoveMod_Forward_3.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.RocketJump.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplSuperDash(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.SuperDash.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                Sleep(0.1)
                Abilities.SuperDash.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.SuperDash.Vfx.Clear)
                Abilities.SuperDash.MoveMod_Up_1.Activate(Player)
                Sleep(1.5)
                Abilities.SuperDash.MoveMod_Forward_1.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SuperDash.Cooldown_1 * CooldownMultiplier)
            2 =>
                Sleep(0.1)
                Abilities.SuperDash.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.SuperDash.Vfx.Clear)
                Abilities.SuperDash.MoveMod_Up_2.Activate(Player)
                Sleep(1.5)
                Abilities.SuperDash.MoveMod_Forward_2.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SuperDash.Cooldown_2 * CooldownMultiplier)
            3 =>
                Sleep(0.1)
                Abilities.SuperDash.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.SuperDash.Vfx.Clear)
                Abilities.SuperDash.MoveMod_Up_3.Activate(Player)
                Sleep(1.5)
                Abilities.SuperDash.MoveMod_Forward_3.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SuperDash.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplStaircase(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.Staircase.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                Abilities.Staircase.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.Staircase.Vfx.Clear)
                spawn {SpawnStaircase(PlayerData.FortChar, Abilities.Staircase.Duration_1)}
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Staircase.Cooldown_1 * CooldownMultiplier)
            2 =>
                Abilities.Staircase.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.Staircase.Vfx.Clear)
                spawn {SpawnStaircase(PlayerData.FortChar, Abilities.Staircase.Duration_2)}
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Staircase.Cooldown_2 * CooldownMultiplier)
            3 =>
                Abilities.Staircase.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.5, Abilities.Staircase.Vfx.Clear)
                spawn {SpawnStaircase(PlayerData.FortChar, Abilities.Staircase.Duration_3)}
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Staircase.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    SpawnStaircase(FortChar:fort_character, Duration:float)<suspends>:void={
        Transform := FortChar.GetTransform()
        SpawnLocation := Transform.Translation + (Transform.Forward() * 720.0) + (Transform.Down() * 150.0)
        SpawnRotation := Transform.Rotation.RotateBy(MakeRotationFromYawPitchRollDegrees(90.0, 0.0, 0.0))
        SpawnResult := SpawnProp(Abilities.Staircase.StairProp, SpawnLocation, SpawnRotation)

        DissolveMaterial := MaterialLibrary.MI_Stairs_material{}

        if (Prop := SpawnResult(0)?):
            Prop.SetMaterial(DissolveMaterial)


        Steps := Int[Duration / 0.033] or 0
        for (Index := 0..Steps):
            Sleep(0.033)
            set DissolveMaterial.DissolveAmount = Index / (Steps * 1.0)

        if (Prop := SpawnResult(0)?):
            Prop.Dispose()
        else:
            Debug.LogError("Failed to spawn staircase prop")
    }

    ImplSpeedBuff(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.SpeedBuff.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                Abilities.SpeedBuff.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 3.0, Abilities.SpeedBuff.Vfx.Clear)
                Abilities.SpeedBuff.MoveMod_1.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SpeedBuff.Cooldown_1 * CooldownMultiplier)
            2 =>
                Abilities.SpeedBuff.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 3.25, Abilities.SpeedBuff.Vfx.Clear)
                Abilities.SpeedBuff.MoveMod_2.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SpeedBuff.Cooldown_2 * CooldownMultiplier)
            3 =>
                Abilities.SpeedBuff.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 3.75, Abilities.SpeedBuff.Vfx.Clear)
                Abilities.SpeedBuff.MoveMod_3.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SpeedBuff.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplCloak(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.Cloak.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                PlayerData.FortChar.Hide()
                Sleep(Abilities.Cloak.Duration_1)
                PlayerData.FortChar.Show()
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Cloak.Cooldown_1 * CooldownMultiplier)
            2 =>
                PlayerData.FortChar.Hide()
                Sleep(Abilities.Cloak.Duration_2)
                PlayerData.FortChar.Show()
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Cloak.Cooldown_2 * CooldownMultiplier)
            3 =>
                PlayerData.FortChar.Hide()
                Sleep(Abilities.Cloak.Duration_3)
                PlayerData.FortChar.Show()
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Cloak.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")

        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplShockwave(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.Shockwave.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        loop. if (Abilities.Shockwave.ExplosiveBarrelInUse?). Sleep(0.1) else break
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        Abilities.Shockwave.AudioPlayer.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                set Abilities.Shockwave.ExplosiveBarrelInUse = true
                if(Abilities.Shockwave.ExpBarrel_1.TeleportTo[PlayerData.FortChar.GetTransform()]){}
                Sleep(0.2)
                Abilities.Shockwave.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 2.0, Abilities.Shockwave.Vfx.Clear)
                Abilities.Shockwave.ExpBarrel_1.Explode(Player)
                Sleep(0.2)
                Abilities.Shockwave.ExpBarrel_1.Reset()
                set Abilities.Shockwave.ExplosiveBarrelInUse = false
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Shockwave.Cooldown_1 - 0.4 * CooldownMultiplier)
            2 =>
                set Abilities.Shockwave.ExplosiveBarrelInUse = true
                if(Abilities.Shockwave.ExpBarrel_2.TeleportTo[PlayerData.FortChar.GetTransform()]){}
                Sleep(0.2)
                Abilities.Shockwave.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 2.0, Abilities.Shockwave.Vfx.Clear)
                Abilities.Shockwave.ExpBarrel_2.Explode(Player)
                Sleep(0.2)
                Abilities.Shockwave.ExpBarrel_2.Reset()
                set Abilities.Shockwave.ExplosiveBarrelInUse = false
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Shockwave.Cooldown_2 - 0.4 * CooldownMultiplier)
            3 =>
                set Abilities.Shockwave.ExplosiveBarrelInUse = true
                if(Abilities.Shockwave.ExpBarrel_3.TeleportTo[PlayerData.FortChar.GetTransform()]){}
                Sleep(0.2)
                Abilities.Shockwave.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 2.0, Abilities.Shockwave.Vfx.Clear)
                Abilities.Shockwave.ExpBarrel_3.Explode(Player)
                Sleep(0.2)
                Abilities.Shockwave.ExpBarrel_3.Reset()
                set Abilities.Shockwave.ExplosiveBarrelInUse = false
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Shockwave.Cooldown_3 - 0.4 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplRootArea(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.RootArea.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        MyPosition := PlayerData.FortChar.GetTransform().Translation
        case (PlayerData.AbilityLevel):
            1 =>
                if (Core := CoreOP?):
                    Abilities.RootArea.VfxYourself.Add.Pickup(Player)
                    DelayedClear(Player, 1.5 + 0.5, Abilities.RootArea.VfxYourself.Clear)
                    for(OtherPlayer : Core.PlayerList, OtherPlayer.Player? <> Player):
                        OtherPlayerPosition := OtherPlayer.FortChar.GetTransform().Translation 
                        if (Distance(MyPosition, OtherPlayerPosition) < Abilities.RootArea.Distance_1):
                            Abilities.RootArea.MoveMod_1.Activate(OtherPlayer.Agent)
                            Abilities.RootArea.VfxOthers.Add.Pickup(OtherPlayer.Agent)
                            DelayedClear(OtherPlayer.Agent, 1.5, Abilities.RootArea.VfxOthers.Clear)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.RootArea.Cooldown_1 * CooldownMultiplier)
            2 =>
                if (Core := CoreOP?):
                    Abilities.RootArea.VfxYourself.Add.Pickup(Player)
                    DelayedClear(Player, 2.0 + 0.5, Abilities.RootArea.VfxYourself.Clear)
                    for(OtherPlayer : Core.PlayerList, OtherPlayer.Player? <> Player):
                        OtherPlayerPosition := OtherPlayer.FortChar.GetTransform().Translation 
                        if (Distance(MyPosition, OtherPlayerPosition) < Abilities.RootArea.Distance_2):
                            Abilities.RootArea.MoveMod_2.Activate(OtherPlayer.Agent)
                            Abilities.RootArea.VfxOthers.Add.Pickup(OtherPlayer.Agent)
                            DelayedClear(OtherPlayer.Agent, 2.0, Abilities.RootArea.VfxOthers.Clear)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.RootArea.Cooldown_2 * CooldownMultiplier)
            3 =>
                if (Core := CoreOP?):
                    Abilities.RootArea.VfxYourself.Add.Pickup(Player)
                    DelayedClear(Player, 3.0 + 0.5, Abilities.RootArea.VfxYourself.Clear)
                    for(OtherPlayer : Core.PlayerList, OtherPlayer.Player? <> Player):
                        OtherPlayerPosition := OtherPlayer.FortChar.GetTransform().Translation 
                        if (Distance(MyPosition, OtherPlayerPosition) < Abilities.RootArea.Distance_3):
                            Abilities.RootArea.MoveMod_3.Activate(OtherPlayer.Agent)
                            Abilities.RootArea.VfxOthers.Add.Pickup(OtherPlayer.Agent)
                            DelayedClear(OtherPlayer.Agent, 3.0, Abilities.RootArea.VfxOthers.Clear)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.RootArea.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplBubble(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.Bubble.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                if (Core := CoreOP?). RemoteTriggerFire(PlayerData, false, 0.5, ImplRemoteBubble, 1)
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Bubble.Cooldown_1 - 0.2 * CooldownMultiplier)
            2 =>
                if (Core := CoreOP?). RemoteTriggerFire(PlayerData, false, 1.0, ImplRemoteBubble, 2)
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Bubble.Cooldown_2 - 0.2 * CooldownMultiplier)
            3 =>
                if (Core := CoreOP?). RemoteTriggerFire(PlayerData, false, 1.5, ImplRemoteBubble, 3)
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Bubble.Cooldown_3 - 0.2 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
    }

    ImplIce(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.Ice.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                if (Core := CoreOP?). RemoteTriggerFire(PlayerData, false, Abilities.Ice.SphereRadius_1, ImplRemoteIce, 1)
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Ice.Cooldown_1 - 0.2 * CooldownMultiplier)
            2 =>
                if (Core := CoreOP?). RemoteTriggerFire(PlayerData, false, Abilities.Ice.SphereRadius_2, ImplRemoteIce, 2)
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Ice.Cooldown_2 - 0.2 * CooldownMultiplier)
            3 =>
                if (Core := CoreOP?). RemoteTriggerFire(PlayerData, false, Abilities.Ice.SphereRadius_3, ImplRemoteIce, 3)
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Ice.Cooldown_3 - 0.2 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
    }

    ImplIceTrap(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.IceTrap.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                if (Core := CoreOP?). spawn { RemoteTriggerTrap(PlayerData, Abilities.IceTrap.Duration_1, ImplRemoteIce, 1) }
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.IceTrap.Duration_1 + Abilities.IceTrap.Cooldown_1 - 0.2 * CooldownMultiplier)
            2 =>
                if (Core := CoreOP?). spawn { RemoteTriggerTrap(PlayerData, Abilities.IceTrap.Duration_2, ImplRemoteIce, 1) }
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.IceTrap.Duration_2 + Abilities.IceTrap.Cooldown_2 - 0.2 * CooldownMultiplier)
            3 =>
                if (Core := CoreOP?). spawn { RemoteTriggerTrap(PlayerData, Abilities.IceTrap.Duration_3, ImplRemoteIce, 1) }
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.IceTrap.Duration_3 + Abilities.IceTrap.Cooldown_3 - 0.2 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
    }

    ImplBubbleTrap(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.BubbleTrap.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                if (Core := CoreOP?). spawn { RemoteTriggerTrap(PlayerData, Abilities.BubbleTrap.Duration_1, ImplRemoteBubble, 1) }
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.BubbleTrap.Duration_1 + Abilities.BubbleTrap.Cooldown_1 - 0.2 * CooldownMultiplier)
            2 =>
                if (Core := CoreOP?). spawn { RemoteTriggerTrap(PlayerData, Abilities.BubbleTrap.Duration_2, ImplRemoteBubble, 1) }
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.BubbleTrap.Duration_2 + Abilities.BubbleTrap.Cooldown_2 - 0.2 * CooldownMultiplier)
            3 =>
                if (Core := CoreOP?). spawn { RemoteTriggerTrap(PlayerData, Abilities.BubbleTrap.Duration_3, ImplRemoteBubble, 1) }
                Sleep(0.2)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.BubbleTrap.Duration_3 + Abilities.BubbleTrap.Cooldown_3 - 0.2 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
    }

    ImplRemoteBubble(Agent: agent, AbilityLevel: int)<suspends>:void={
        Abilities.DoubleJump.Vfx.Add.Pickup(Agent)
        Class10.ChangeClass(Agent)
        Sleep(0.1)
        case (AbilityLevel):
            1 => Abilities.DoubleJump.MoveMod_1.Activate(Agent)
            2 => Abilities.DoubleJump.MoveMod_2.Activate(Agent)
            3 => Abilities.DoubleJump.MoveMod_3.Activate(Agent)
            _ => {}
        Sleep(3.0)
        Abilities.DoubleJump.Vfx.Clear.Pickup(Agent)
        Sleep(1.0)
        ResetClass.ChangeClass(Agent)
    }

    ImplRemoteIce(Agent: agent, AbilityLevel: int)<suspends>:void={
        Abilities.Ice.Vfx.Add.Pickup(Agent)
        case (AbilityLevel):
            1 => 
                Abilities.Ice.GrindPowerup_1.Pickup(Agent)
                Sleep(Abilities.Ice.GrindPowerup_1.GetDuration())
            2 => 
                Abilities.Ice.GrindPowerup_2.Pickup(Agent)
                Sleep(Abilities.Ice.GrindPowerup_2.GetDuration())
            3 => 
                Abilities.Ice.GrindPowerup_3.Pickup(Agent)
                Sleep(Abilities.Ice.GrindPowerup_3.GetDuration())
            _ => {}
        Abilities.Ice.Vfx.Clear.Pickup(Agent)
    }

    ImplDoubleJump(Player: player, PlayerData: player_data)<suspends>:void={
        if (not PlayerData.FortChar.IsInAir[]). return
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.DoubleJump.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)

        case (PlayerData.AbilityLevel):
            1 =>
                Sleep(0.1)
                Abilities.DoubleJump.Vfx.Add.Pickup(Player)
                Abilities.DoubleJump.MoveMod_1.Activate(Player)
                loop. if (not PlayerData.FortChar.IsOnGround[]). Sleep(0.1) else break
                Abilities.DoubleJump.Vfx.Clear.Pickup(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.DoubleJump.Cooldown_1 * CooldownMultiplier)
            2 =>
                Sleep(0.1)
                Abilities.DoubleJump.Vfx.Add.Pickup(Player)
                Abilities.DoubleJump.MoveMod_2.Activate(Player)
                loop. if (not PlayerData.FortChar.IsOnGround[]). Sleep(0.1) else break
                Abilities.DoubleJump.Vfx.Clear.Pickup(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.DoubleJump.Cooldown_2 * CooldownMultiplier)
            3 =>
                Sleep(0.1)
                Abilities.DoubleJump.Vfx.Add.Pickup(Player)
                Abilities.DoubleJump.MoveMod_3.Activate(Player)
                loop. if (not PlayerData.FortChar.IsOnGround[]). Sleep(0.1) else break
                Abilities.DoubleJump.Vfx.Clear.Pickup(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.DoubleJump.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplSprintRush(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.SprintRush.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                Abilities.SprintRush.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 0.75, Abilities.SprintRush.Vfx.Clear)
                Abilities.SprintRush.MoveMod_1.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SprintRush.Cooldown_1 * CooldownMultiplier)
            2 =>
                Abilities.SprintRush.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.0, Abilities.SprintRush.Vfx.Clear)
                Abilities.SprintRush.MoveMod_2.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SprintRush.Cooldown_2 * CooldownMultiplier)
            3 =>
                Abilities.SprintRush.Vfx.Add.Pickup(Player)
                DelayedClear(Player, 1.0, Abilities.SprintRush.Vfx.Clear)
                Abilities.SprintRush.MoveMod_3.Activate(Player)
                PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.SprintRush.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
        #AbilityMessage.Show(Player, S2M("Ability Ready!"))
    }

    ImplMoon(Player: player, PlayerData: player_data)<suspends>:void={
        set PlayerData.AbilityInUseLock = true
        CooldownMultiplier := GetCooldownMultiplier(PlayerData)
        Abilities.Moon.Analytics.Submit(Player)
        AbilityUsedEvent.Signal(Player)
        AudioAbilityUsed.Play(Player)
        AudioAbilityUsedLocal.Play(Player)
        case (PlayerData.AbilityLevel):
            1 =>
                Abilities.Moon.Vfx.Add.Pickup(Player)
                DelayedClear(Player, Abilities.Moon.Duration_1, Abilities.Moon.Vfx.Clear)
                Class11.ChangeClass(PlayerData.Agent)
                spawn {PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Moon.Duration_1 + Abilities.Moon.Cooldown_1 * CooldownMultiplier)}
                Sleep(Abilities.Moon.Duration_1)
                ResetClass.ChangeClass(PlayerData.Agent)
                Sleep(Abilities.Moon.Cooldown_1 * CooldownMultiplier)
            2 =>
                Abilities.Moon.Vfx.Add.Pickup(Player)
                DelayedClear(Player, Abilities.Moon.Duration_2, Abilities.Moon.Vfx.Clear)
                Class11.ChangeClass(PlayerData.Agent)
                spawn {PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Moon.Duration_2 + Abilities.Moon.Cooldown_2 * CooldownMultiplier)}
                Sleep(Abilities.Moon.Duration_2)
                ResetClass.ChangeClass(PlayerData.Agent)
                Sleep(Abilities.Moon.Cooldown_2 * CooldownMultiplier)
            3 =>
                Abilities.Moon.Vfx.Add.Pickup(Player)
                DelayedClear(Player, Abilities.Moon.Duration_3, Abilities.Moon.Vfx.Clear)
                Class11.ChangeClass(PlayerData.Agent)
                spawn {PlayerData.WidgetManager.AbilityUI.CountdownLoop(Abilities.Moon.Duration_3 + Abilities.Moon.Cooldown_3 * CooldownMultiplier)}
                Sleep(Abilities.Moon.Duration_3)
                ResetClass.ChangeClass(PlayerData.Agent)
                Sleep(Abilities.Moon.Cooldown_3 * CooldownMultiplier)
            _ => Debug.LogError("Ability: Unreacheable case reached")
        set PlayerData.AbilityInUseLock = false
    }
    
    AbilityLevelGetMax(PlayerData: player_data):int={
        MaxLevel := case (PlayerData.ActiveAbility):
            ability_type_v2.ForwardLeap => Abilities.ForwardLeap.Levels
            ability_type_v2.RocketJump => Abilities.RocketJump.Levels
            ability_type_v2.SpeedBuff => Abilities.SpeedBuff.Levels
            ability_type_v2.Cloak => Abilities.Cloak.Levels
            ability_type_v2.Shockwave => Abilities.Shockwave.Levels
            ability_type_v2.RootArea => Abilities.RootArea.Levels
            ability_type_v2.DoubleJump => Abilities.DoubleJump.Levels
            ability_type_v2.SprintRush => Abilities.SprintRush.Levels
            ability_type_v2.Bubble => Abilities.Bubble.Levels
            ability_type_v2.Ice => Abilities.Ice.Levels
            ability_type_v2.IceTrap => Abilities.IceTrap.Levels
            ability_type_v2.Moon => Abilities.Moon.Levels
            ability_type_v2.BubbleTrap => Abilities.BubbleTrap.Levels
            _ => 
                Debug.LogError("Unhandle ability in AbilityLevelGetMax")
                1
        return MaxLevel
    }

    ###############################
    # Dev Menu ####################
    ###############################
    DevCycleAbilityLevel(Agent:agent, PlayerData: player_data):void={
        AbilityLevelIncrease(PlayerData)
    }
    
    DevUgradeAbilityButtonPressed(Agent: agent):void={
        if:
            Player := player[Agent]
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
        then:
            Visibility := PlayerData.WidgetManager.AbilityUI.UpgradeIcon.GetVisibility()
            if (PlayerData.AbilityLevel = 3):
                AbilityMessage.Show(Agent, S2M("Already Maximum Level!"))
                return
            if (Visibility <> widget_visibility.Visible):
                AbilityMessage.Show(Agent, S2M("Not Enough Skill Points!"))
                return
            AbilityLevelIncrease(PlayerData)
            AbilityUpgradedEvent.Signal(Player)
            AnalyticsAbilityUpgraded.Submit(Player)
            for (Beacon : UpgradeAbiltyBeacon):
                Beacon.RemoveFromShowList(Agent)
    }

    ShowUseTrigger(AgentOP: ?agent):void={
        if:
            Agent := AgentOP?
            Core := CoreOP?
            Player := player[Agent]
            PlayerData := Core.PlayerList[Agent]
        then:
            case (PlayerData.ActiveAbility):
                ability_type_v2.DoubleJump => return
                ability_type_v2.SprintRush => return
                ability_type_v2.None => return
                _ => PlayerData.WidgetManager.AbilityUI.ShowUseTrigger()
    }

    HideUseTrigger(AgentOP: ?agent):void={
        if:
            Agent := AgentOP?
            Core := CoreOP?
            Player := player[Agent]
            PlayerData := Core.PlayerList[Agent]
        then:
            PlayerData.WidgetManager.AbilityUI.HideUseTrigger()
    }


    DelayedClear(Agent: agent, Time: float, VFXClear: visual_effect_powerup_device):void={
        spawn { DelayedClearImp(Agent, Time, VFXClear) }
    }

    DelayedClearImp(Agent: agent, Time: float, VFXClear: visual_effect_powerup_device)<suspends>:void={
        Sleep(Time)
        VFXClear.Pickup(Agent)
    }

# Remote trigger ###################################################
    RemoteTriggerFire(PlayerData: player_data, SoloTarget: logic, Scale: float, Action:type{_(A: agent, Level: int)<suspends>:void}, AbilityLevel: int)<suspends>:void={
        FlyTime: float = 1.0

        # Find non busy trigger
        var FreeTrigger: remote_trigger = remote_trigger{}
        loop: 
            for (RemoteTrigger : RemoteTriggers, not RemoteTrigger.Busy?):
                set RemoteTrigger.Busy = true
                set FreeTrigger = RemoteTrigger
                break
            Sleep(0.1)

        PlayerRotation := PlayerData.FortChar.GetViewRotation()
        PlayerLocation := PlayerData.FortChar.GetViewLocation()

        # Replace Mesh
        case (PlayerData.ActiveAbility):
            ability_type_v2.Ice => {
                FreeTrigger.TriggerProp.SetMesh(StylizedProjectileVFX_Pack.Effects.IceProjectile.SM_Ice_Projectile_Sphere)
                FreeTrigger.TriggerProp.SetMaterial(StylizedProjectileVFX_Pack.Effects.IceProjectile.MI_Ice_Sphere)
            }
            _ => {
                FreeTrigger.TriggerProp.SetMesh(Meshes.Sphere_3C25CA30)
                FreeTrigger.TriggerProp.SetMaterial(MaterialLibrary.BlackHole.M_Blackhole)
            }

        # Fire trigger
        if (FreeTrigger.RootProp.TeleportTo[PlayerLocation, PlayerRotation]){}
        var NewTransform: transform = FreeTrigger.RootProp.GetTransform()
        set NewTransform.Scale = vector3{X:=Scale,Y:=Scale,Z:=Scale}
        if (FreeTrigger.RootProp.TeleportTo[NewTransform]){}
        Sleep(0.01)
        TargetLocation := PlayerLocation + (PlayerRotation.GetLocalForward() * 3000.0)
        spawn { FreeTrigger.RootProp.MoveTo(TargetLocation, PlayerRotation, FlyTime) }

        # !TODO: ADD FILTERING TO NOT AFFECT BOTS 
        # TODO: ^ IMPORTANT!
        var Agents: [agent]logic = map{}
        race: 
            loop:
                CaughtAgent := FreeTrigger.Volume.AgentEntersEvent.Await()
                if (CaughtAgent <> PlayerData.Agent, not Agents[CaughtAgent]):
                     if (set Agents[CaughtAgent] = true){}
                     spawn {Action(CaughtAgent, AbilityLevel)}
                     if (SoloTarget?). break
            loop:
                CaughtAgent := FreeTrigger.Volume.AgentExitsEvent.Await()
                if (CaughtAgent <> PlayerData.Agent, not Agents[CaughtAgent]):
                     if (set Agents[CaughtAgent] = true){}
                     spawn {Action(CaughtAgent, AbilityLevel)}
                     if (SoloTarget?). break
            Sleep(FlyTime + 0.25)

        #Print("Caught agents")
        #for (A -> I : Agents). Print("> Caught agents: " + A2M(A))

        # Cleanup
        if (FreeTrigger.RootProp.TeleportTo[vector3{X:=0.0,Y:=0.0,Z:=0.0}, PlayerRotation]){}
        set FreeTrigger.Busy = false
    }

    RemoteTriggerTrap(PlayerData: player_data, Duration: float, Action:type{_(A: agent, Level: int)<suspends>:void}, AbilityLevel: int)<suspends>:void={

        # Find non busy trigger
        var FreeTrigger: remote_trigger_trap = remote_trigger_trap{}
        loop: 
            for (RemoteTrigger : RemoteTriggerTraps, not RemoteTrigger.Busy?):
                if (not PlayerData.FortChar.IsInAir[]):
                    set RemoteTrigger.Busy = true
                    set FreeTrigger = RemoteTrigger
                    break
            Sleep(0.1)

        PlayerLocation := PlayerData.FortChar.GetTransform().Translation

        # Fire trigger
        var PropTransform: transform = FreeTrigger.RootProp.GetTransform()
        if (FreeTrigger.RootProp.TeleportTo[PlayerLocation, PropTransform.Rotation]){}
        #var NewTransform: transform = FreeTrigger.RootProp.GetTransform()
        #set NewTransform.Scale = vector3{X:=Scale,Y:=Scale,Z:=Scale}
        #if (FreeTrigger.RootProp.TeleportTo[NewTransform]){}
        Sleep(0.01)

        var Agents: [agent]logic = map{}

        # Find all agents already in volume
        AgentsInVolume := FreeTrigger.Volume.GetAgentsInVolume()
        for (CaughtAgent : AgentsInVolume):
            if (CaughtAgent <> PlayerData.Agent):
                if (set Agents[CaughtAgent] = true){}
                spawn {Action(CaughtAgent, AbilityLevel)}

        # Find all agents Entrying/Exiting volume
        race: 
            loop:
                CaughtAgent := FreeTrigger.Volume.AgentEntersEvent.Await()
                if (CaughtAgent <> PlayerData.Agent, not Agents[CaughtAgent]):
                     if (set Agents[CaughtAgent] = true){}
                     spawn {Action(CaughtAgent, AbilityLevel)}
            loop:
                CaughtAgent := FreeTrigger.Volume.AgentExitsEvent.Await()
                if (CaughtAgent <> PlayerData.Agent, not Agents[CaughtAgent]):
                     if (set Agents[CaughtAgent] = true){}
                     spawn {Action(CaughtAgent, AbilityLevel)}
            Sleep(Duration + 0.25)

        Print("Caught agents")
        for (A -> I : Agents). Print("> Caught agents: " + A2M(A))

        # Cleanup
        if (FreeTrigger.RootProp.TeleportTo[vector3{X:=0.0,Y:=0.0,Z:=0.0}, PropTransform.Rotation]){}
        set FreeTrigger.Busy = false
    }


    # ! TODO
    # * Make sure Ice and Bubble impls use corsrect devices, default impl uses random devices internally