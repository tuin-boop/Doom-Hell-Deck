extends SceneTree
func _initialize():
    var rules=preload("res://scripts/poker_rules.gd")
    var roster=preload("res://scripts/monster_families.gd")
    var deck=rules.deck()
    assert(deck.size()==52)
    var seen={}
    var last_strength=0
    for rank in range(2,15):
        var id=rules.monster_for_rank(rank)
        assert(not seen.has(id));seen[id]=true
        assert(roster.DATA[id].cost>=last_strength)
        last_strength=roster.DATA[id].cost
        for suit in 4:
            var card=deck[suit*13+rank-2]
            assert(card.rank==rank and card.suit==suit and card.monster==id)
    assert(roster.DATA[rules.monster_for_rank(2)].name=="SLIME")
    assert(roster.DATA[rules.monster_for_rank(14)].name=="PURPLE WORM")
    var pair=[rules.card(13,0,0),rules.card(13,1,1)]
    assert(rules.evaluate(pair).kind==1)
    var wheel=[]
    for rank in [14,2,3,4,5]:wheel.append(rules.card(rank,0,rank))
    assert(rules.evaluate(wheel).kind==8)
    print("PASS: all 52 cards share consistent rank portraits, 13 unique monsters grow in strength, pair and Ace-low straight unchanged")
    quit()
