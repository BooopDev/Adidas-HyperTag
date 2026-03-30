using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }


weapon_cooldown := class:
    
    @editable CooldownTracker:tracker_device = tracker_device{}
    @editable CooldownClassSelector:class_and_team_selector_device = class_and_team_selector_device{}
    @editable NoClassSelector:class_and_team_selector_device = class_and_team_selector_device{}
    @editable PlayerMarker:player_marker_device = player_marker_device{}
    var CoreOP:?core_device = false

    Initialize(Core:core_device):void={
        PlayerMarker.SecondItemValueReachedEvent.Subscribe(PlayerFiredEvent)
        set CoreOP = option{Core}
    }

    PlayerFiredEvent(Agent:agent):void={
        if:
            not CoreOP?.RoundManager.RoundInProgress?
            CooldownTracker.GetValue(Agent) < 33
        then:
            return

        CooldownTracker.SetValue(Agent, CooldownTracker.GetValue(Agent) - 33)
        if (CoreOP?.EnablePrint?) then Print("Fired")
    }

    CooldownLoop(PlayerData:player_data)<suspends>:void={
        CooldownTracker.SetValue(PlayerData.Agent, 100)

        race:
            loop:
                
                var Value:int = CooldownTracker.GetValue(PlayerData.Agent) + 1
                if (Value > 100) then set Value = 100

                CooldownTracker.SetValue(PlayerData.Agent, Value)
                if (Value < 33):
                    CooldownClassSelector.ChangeClass(PlayerData.Agent)
                else:
                    NoClassSelector.ChangeClass(PlayerData.Agent)

                Sleep(0.15)
            PlayerData.RemovedEvent.Await()
    }

    ResetCooldown(PlayerData:player_data):void={
        CooldownTracker.SetValue(PlayerData.Agent, 100)
    }

    ResetAllCooldowns():void={
        for (PlayerData:CoreOP?.PlayerList):
            ResetCooldown(PlayerData)
    }