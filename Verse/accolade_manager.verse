using { /Fortnite.com/Devices }
using { /Verse.org/Simulation }
using { /UnrealEngine.com/Temporary/Diagnostics }

accolade_manager := class<concrete>:
    
    @editable LevelUp:accolades_device = accolades_device{}
    @editable SkillUpgrade:accolades_device = accolades_device{}
    @editable BootCollected:accolades_device = accolades_device{}
    @editable First:accolades_device = accolades_device{}
    @editable Second:accolades_device = accolades_device{}
    @editable Third:accolades_device = accolades_device{}
    @editable FiveMinutes:accolades_device = accolades_device{}

    StartXPTimer(PlayerData:player_data)<suspends>:void={
        race:
            PlayerData.RemovedEvent.Await()
            loop:
                Sleep(60.0 * 5)
                FiveMinutes.Award(PlayerData.Agent)
    }

    