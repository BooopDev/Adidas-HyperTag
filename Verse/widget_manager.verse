using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /Fortnite.com/UI }
using { /Verse.org/Simulation }

widget_manager := class():
    var CoreOP: ?core_device = false
    var FameStatUI: ui_fame_stat = ui_fame_stat{}
    var RoleUI: ui_role = ui_role{}
    var AbilityUI: ui_ability_stat = ui_ability_stat{}
    var EndGameUI: ui_endgmae = ui_endgmae{}
    var ShopUI: ui_shop = ui_shop{}
    var ScoreboardUI: ui_scoreboard = ui_scoreboard{}
    var QuestUI: ui_quest = ui_quest{}

    DowntownShopUI : ui_downtown_shop = ui_downtown_shop{}
    FinancialShopUI : ui_financial_shop = ui_financial_shop{}
    RebelShopUI : ui_rebel_shop = ui_rebel_shop{}
    ShoppingShopUI : ui_shopping_shop = ui_shopping_shop{}

    Initialize(Core : core_device, PlayerData: player_data):void={
        if (Core.EnablePrint?) then Print("Widget Manager (one per player)")
        set CoreOP = option{Core}
        
        FameStatUI.Initialize(Core, PlayerData)
        RoleUI.Initialize(Core, PlayerData)
        AbilityUI.Initialize(Core, PlayerData)
        EndGameUI.Initialize(Core, PlayerData)
        ShopUI.Initialize(Core, PlayerData)
        ScoreboardUI.Initialize(Core, PlayerData)

        DowntownShopUI.Initialize(Core, PlayerData)
        FinancialShopUI.Initialize(Core, PlayerData)
        RebelShopUI.Initialize(Core, PlayerData)
        ShoppingShopUI.Initialize(Core, PlayerData)

        QuestUI.Initialize(Core, PlayerData)
        QuestUI.Show()

        RoleUI.Show()
        if (CoreOP?.RoundManager.RoundInProgress?):
            FameStatUI.Show()
            ScoreboardUI.Show()
    }
    