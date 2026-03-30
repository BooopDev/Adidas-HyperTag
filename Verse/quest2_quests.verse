using { /Fortnite.com }
using { /Fortnite.com/Devices }
using { /UnrealEngine.com/Temporary }
using { /UnrealEngine.com/Temporary/Diagnostics }
using { /Verse.org/Random }
using { /Verse.org/Simulation }

quest2 := class<unique>:
    DescriptionText: tuple(string, string)
    Target: tuple(int, int)
    RewardAmountCurrency: ?tuple(int, int)
    RewardAmountXP: ?tuple(int, int)
    RewardAmountRep: ?tuple(int, int)


quest2_database := class:
    Event_Stop_All_Quests:event(?player) = event(?player){}
    Event_Stop_All_Faction_Quests:event(?player) = event(?player){}

    Event_Earned_SkillScore:event(tuple(?player, int)) = event(tuple(?player, int)){}
    Event_PlayerTaggedARunner:event(tuple(?player,?player)) = event(tuple(?player,?player)){} # X tagged Y
    Event_Scored_Point:event(?player) = event(?player){}
    Event_Picked_Grenade:event(agent) = event(agent){}
    Event_Picked_Grappler:event(agent) = event(agent){}

    #AbilityChangedEvent1:event(player) = event(player){}
    #AbilityChangedEvent2:event(player) = event(player){}

    TutorialQuests: []quest2 = array{
        quest2:
            DescriptionText := ("Earn 500 Skill Score by being\nclose to a runner or tagging them","")
            Target := (500,0)
            RewardAmountCurrency :=  option { (250,0) }
            RewardAmountXP := option { (250,0) }
            RewardAmountRep := option { (500,0) }
        quest2:
            DescriptionText := ("Use your ability three times during a round","")
            Target := (3,0)
            RewardAmountCurrency :=  option { (250,0) }
            RewardAmountXP := option { (250,0) }
            RewardAmountRep := option { (500,0) }
        quest2:
            DescriptionText := ("Upgrade your ability at an upgrade station one time.","")
            Target := (1,0)
            RewardAmountCurrency :=  option { (250,0) }
            RewardAmountXP := option { (250,0) }
            RewardAmountRep := option { (500,0) }
        quest2:
            DescriptionText := ("Earn 2000 Skill Score by being\nclose to a runner or tagging them.","")
            Target := (2000,0)
            RewardAmountCurrency :=  option { (250,0) }
            RewardAmountXP := option { (250,0) }
            RewardAmountRep := option { (500,0) }
        quest2:
            DescriptionText := ("Use two different abilities during a round.","")
            Target := (2,0)
            RewardAmountCurrency :=  option { (250,0) }
            RewardAmountXP := option { (250,0) }
            RewardAmountRep := option { (500,0) }
    }

    FactionQuests: []quest2 = array:
        quest2:
            DescriptionText := ("Use faction ability [times] times","Use faction ability [times] times")
            Target := (10, 18)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Use an ability in\n[faction] district","Use an ability in\n[faction] district")
            Target := (12, 20)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Replenish grapple in\n[faction] district","Replenish grapple in\n[faction] district")
            Target := (7, 12)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Pick up a grenade in\n[faction] district","Pick up a grenade in\n[faction] district")
            Target := (7, 12)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Upgrade your ability [times] times\nin [faction] district","Upgrade your ability [times] times\nin [faction] district")
            Target := (2, 3)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Earn [amount] Skill Score in\n[faction] district","Earn [amount] Skill Score in\n[faction] district")
            Target := (5000, 8000)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Stay as a runner or close to\none for [amount] minutes in\n[faction] district","Stay as a runner or close to\none for [amount] minutes in\n[faction] district")
            Target := (60*2, 60*3)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Tag a runner [amount] times\nin [faction] district","Tag a runner [amount] times\nin [faction] district")
            Target := (2, 4)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }


    DailyQuests: []quest2 = array:
        #START  Earn X Skill Score in the Y district
        quest2:
            DescriptionText := ("Earn 5000 Skill Score in\nthe Downtown district","Earn 8000 Skill Score in\nthe Downtown district")
            Target := (5000, 8000)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Earn 5000 Skill Score in\nthe Financial district","Earn 8000 Skill Score in\nthe Financial district")
            Target := (5000, 8000)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Earn 5000 Skill Score in\nthe Rebel district","Earn 8000 Skill Score in\nthe Rebel district")
            Target := (5000, 8000)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Earn 5000 Skill Score in\nthe Shopping district","Earn 8000 Skill Score\nin the Shopping district")
            Target := (5000, 8000)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        #END    Earn X Skill Score in the Y district
        quest2:
            DescriptionText := ("Earn 10000 Skill Score","Earn 15000 Skill Score")
            Target := (10000, 15000)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Tag 3 runners","Tag 5 runners")
            Target := (3, 5)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Upgrade your ability 3 time","Upgrade your ability 5 time")
            Target := (3, 5)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Replenish grapple as a Runner\n7 times","Replenish grapple as a Runner\n12 times")
            Target := (7, 12)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Pick up a grenade as a Runner\n7 times","Pick up a grenade as a Runner\n12 times")
            Target := (7, 12)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }
        quest2:
            DescriptionText := ("Stay as a runner or close to one\nfor 4 minutes","Stay as a runner or close to one\nfor 7 minutes")
            Target := (4*60, 7*60)
            RewardAmountCurrency := option { (250, 500) }
            RewardAmountXP := option { (500,1000) }
            RewardAmountRep := option { (500,1000) }