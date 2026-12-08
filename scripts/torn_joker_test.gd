extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
const J=preload("res://scripts/poker_jokers.gd")
func _initialize():run.call_deferred()
func cards(ranks: Array) -> Array:
    var result=[]
    for i in ranks.size():result.append(R.card(ranks[i],i%4,i))
    return result
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    assert(J.title(356)=="TORN JOKER" and 356 in J.IDS)
    assert(g.hell_meld.support.is_active(356) and g.hell_meld.support.rarity(356)=="RARE")
    for ranks in [[7,7],[7,7,3,5,9],[7,7,7],[7,7,8,8],[7,7,7,8,8],[14]]:
        var hand=cards(ranks)
        var normal=S.score(hand,[],{})
        var boosted=S.score(hand,[],{"jokers":[356]})
        assert(boosted.score==normal.score*(1.5 if R.evaluate(hand).scoring.size()==2 else 1))
    var debuffed=S.score(cards([7,7]),[],{"jokers":[356],"boss":{"kind":"suit","suit":0}})
    var baseline=S.score(cards([7,7]),[],{"boss":{"kind":"suit","suit":0}})
    assert(debuffed.score==baseline.score)
    var state=g.poker.rng.state
    var offers=[]
    for seed in range(1,60):
        g.poker.rng.seed=seed
        for item in g.poker.make_offers(g):
            if item.type=="joker":offers.append(item.id)
            elif item.type=="pack" and item.kind=="joker":
                for choice in item.options:offers.append(choice.id)
    assert(356 in offers)
    g.poker.rng.state=state
    print("PASS: Rare Torn Joker, pair and filler triggers, other hands/debuff exclusions, shop/pack availability")
    quit()
