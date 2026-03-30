using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

trail_class := class<unique>:
    @editable ID: int = 0
    @editable Switch: switch_device = switch_device{}
    @editable Vfx: visual_effect_powerup_device = visual_effect_powerup_device{}
    @editable VfxClear: visual_effect_powerup_device = visual_effect_powerup_device{}
    @editable PriceGoals: int = 0
    @editable PriceCrowns: int = 0
    @editable Barrier: barrier_device = barrier_device{}

trail_manager := class<concrete>:
    var CoreOP:?core_device = false

    @editable Trails: []trail_class = array{}

    Initialize(Core : core_device):void={
        if (CoreOP?.EnablePrint?) then Print("Trail Manager")
        set CoreOP = option{Core}
        for (Trail : Trails) {
            Trail.Switch.TurnedOnEvent.SubscribeAgent(TrailEnable, Trail)
            Trail.Switch.TurnedOffEvent.SubscribeAgent(TrailDisable, Trail)
        }
    }

    TrailEnable(Agent: agent, Trail: trail_class):void={
        # TODO: Does Agent own Trail? If not can they afford it? If so buy, or disable switch and return
        if (Core := CoreOP?, not Core.PersistenceManager.IsTrailUnlocked(Agent, Trail.ID)?){
            SaveData := Core.PersistenceManager.GetOrCreateSaveData(Agent)
            if (Trail.PriceGoals <> 0 and SaveData.Goals < Trail.PriceGoals):
                Core.AbilitiesManager.AbilityMessage.Show(Agent, S2M("Not Enough $ Or 👑 To Unlock"))
                Trail.Switch.SetState(Agent, false)
                return
            if (Trail.PriceCrowns <> 0 and SaveData.Crowns < Trail.PriceCrowns):
                Core.AbilitiesManager.AbilityMessage.Show(Agent, S2M("Not Enough $ Or 👑 To Unlock"))
                Trail.Switch.SetState(Agent, false)
                return

            if (Core.PersistenceManager.TrailPurchase[Agent, Trail]){}
            if (PlayerData := Core.PlayerList[Agent]):
                PlayerData.WidgetManager.RoleUI.UpdateGoalsText()
                PlayerData.WidgetManager.RoleUI.UpdateCrownsText()

            Trail.Barrier.AddToIgnoreList(Agent)

            Core.AbilitiesManager.AbilityMessage.Show(Agent, S2M("New Trail Purcahsed!"))
        }
        
        for (OtherTrail : Trails, OtherTrail <> Trail, OtherTrail.Switch.GetCurrentState[Agent]):
            OtherTrail.Switch.SetState(Agent, false)

        if (Core := CoreOP?, PlayerData := Core.PlayerList[Agent]):
            if (OldTrail := PlayerData.Trail?):
                OldTrail.VfxClear.Pickup(Agent)
            if (PlayerData.IsTagged?). Trail.Vfx.Pickup(Agent)
            set PlayerData.Trail = option { Trail }

        Print("On {Trail.ID}")
    }

    TrailDisable(Agent: agent, Trail: trail_class):void={
        if:
            Core := CoreOP?
            PlayerData := Core.PlayerList[Agent]
            CurrentTrail := PlayerData.Trail?
            CurrentTrail = Trail
            # TODO: Does agent own this trail?
        then:
            CurrentTrail.VfxClear.Pickup(Agent)
            if (DefaultTrail := Trails[0]):
                set PlayerData.Trail = option { DefaultTrail }
                if (PlayerData.IsTagged?). DefaultTrail.Vfx.Pickup(Agent)
                Print("All Cusom Trails Are Off {Trail.ID}")
            return
        Print("Off {Trail.ID}")
    }

    SetDefaultTrail(PlayerData: player_data):void={
        if (DefaultTrail := Trails[0]). set PlayerData.Trail = option { DefaultTrail }
    }

    LoadTrails(Agent: agent):void={
        if (Core := CoreOP?):
            SaveData := Core.PersistenceManager.GetOrCreateSaveData(Agent)
            for (Trail : Trails):
                if (UnlockedStatus := SaveData.Trails[Trail.ID], UnlockedStatus?):
                    Trail.Barrier.AddToIgnoreList(Agent)
    }