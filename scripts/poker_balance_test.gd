extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
const J=preload("res://scripts/poker_jokers.gd")
const AI=preload("res://scripts/poker_ai.gd")
func _initialize():run.call_deferred()
func cards(ranks: Array,suits: Array=[]) -> Array:
    var result=[]
    for i in ranks.size():result.append(R.card(ranks[i],suits[i] if not suits.is_empty() else i%4,i))
    return result
func run():
    var high_pair=cards([14,14],[0,1])
    var low_full=cards([2,2,2,3,3],[0,1,2,0,1])
    for level in range(1,11):
        var levels=[];levels.resize(R.NAMES.size());levels.fill(level)
        var pair=S.score(high_pair,cards([2,3,4,5,6,7]),{"jokers":[330],"levels":levels},null,false)
        var full=S.score(low_full,cards([4,5,6]),{"levels":levels},null,false)
        assert(full.score>pair.score,"A standard Dagger pair must not beat even the lowest plain Full House: "+str([level,pair.score,full.score]))
    # Playing a random third suit alongside a pair must not fake Clown Gnome's trigger.
    var filler=cards([8,8,3],[0,1,2])
    assert(S.score(filler,[],{"jokers":[28]}).score==S.score(filler,[],{}).score)
    var full=cards([8,8,8,13,13],[1,2,3,0,1])
    assert(S.score(full,[],{"jokers":[28]}).score>S.score(full,[],{}).score)
    var rally=S.score(full,[],{"jokers":[56]})
    assert(rally.events.filter(func(e):return e.kind=="retrigger").size()==5)
    assert(S.score(full,[],{"jokers":[290]}).mult==12)
    # Every standard Joker has the option of the complete Full House. Exceptions
    # must be explicit specializations, not accidental subset-only triggers.
    var hand=cards([13,13,8,8,8,2,4,6],[0,1,1,2,3,0,2,3])
    for id in J.IDS:
        var plan=AI.best(hand,{"jokers":[id],"behind":true,"discarded":1,"last_kind":0,"round_play":3,"total_play":4})
        assert(plan.result.kind==6,"Full House fixture was downgraded by "+J.title(id)+": "+plan.result.name)
    # Discard planning stays willing to improve an ordinary upgraded pair.
    var levels=[];levels.resize(R.NAMES.size());levels.fill(3)
    var pair_hand=cards([14,14,3,5,7,9,11,13],[0,1,2,3,0,1,2,3])
    var ctx={"jokers":[330],"levels":levels}
    var plan=AI.best(pair_hand,ctx)
    assert(plan.value>350 and not AI.discard(pair_hand,ctx,4,plan).is_empty())
    for id in J.IDS:
        for edition in 5:
            var input={"jokers":[id],"editions":{id:edition},"round_play":3,"last_kind":0,"behind":true,"discarded":2}
            var random_a=RandomNumberGenerator.new();random_a.seed=9182
            var random_b=RandomNumberGenerator.new();random_b.seed=9182
            var traced=S.score(full,[],input,random_a,true)
            var silent=S.score(full,[],input,random_b,false)
            assert(traced.score==silent.score and traced.cash==silent.cash)
    # A shop already saved before the patch receives the new prices too.
    var mode=preload("res://scripts/poker_mode.gd").new()
    mode.path="user://balance-saved-shop.cfg";mode.profile_path="user://balance-saved-profile.cfg"
    mode.phase="shop";mode.alive=true
    for owner in 2:
        mode.levels[owner].resize(R.NAMES.size());mode.levels[owner].fill(1)
        mode.offers[owner]=[{"type":"joker","id":330,"cost":5,"edition":0},{"type":"joker","id":325,"cost":8,"edition":0}]
    mode.save();assert(mode.load_run())
    for owner in 2:assert(mode.offers[owner][0].cost==3 and mode.offers[owner][1].cost==6)
    print("PASS: Dagger versus Full House levels 1–10, no Clown filler exploit, all 26 Jokers prefer the complete Full House fixture, level-aware discards, all 130 edition traces")
    quit()
