extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const S=preload("res://scripts/poker_scoring.gd")
func _initialize():run.call_deferred()
func run():
    assert(R.BASE_CHIPS.slice(0,9)==[5,10,20,30,30,35,40,60,100])
    for level in range(1,101):
        var previous=Vector2.ZERO
        for kind in R.NAMES.size():
            var value=R.base_values(kind,level)
            assert(value.x>=previous.x and value.y>=previous.y and value.x*value.y>previous.x*previous.y)
            var next=R.base_values(kind,level+1);assert(next.x>value.x and next.y>value.y)
            previous=value
    var full=[]
    for i in 5:full.append(R.card([8,8,8,4,4][i],i%4,i))
    var levels=[];levels.resize(R.NAMES.size());levels.fill(1)
    var one=S.score(full,[],{"levels":levels})
    assert(one.kind==6 and one.events[0].chips==40 and one.events[0].mult==4)
    levels[6]=2
    var two=S.score(full,[],{"levels":levels})
    assert(two.events[0].chips==75 and two.events[0].mult==7 and two.score>one.score)
    # A saved hand level remains the same number; its starting values use the new curve.
    var p=load("res://scripts/poker_mode.gd").new();p.phase="shop";p.alive=true
    for owner in 2:p.levels[owner].resize(R.NAMES.size());p.levels[owner].fill(1)
    p.levels[0][6]=5;p.save();assert(p.load_run() and p.levels[0][6]==5)
    assert(R.base_values(6,p.levels[0][6])==Vector2(180,16))
    print("PASS: reference starting Chips, all twelve hand tiers/levels 1–100 ordered by base reward, every level raises Chips and Mult, actual Full House trace and saved levels")
    quit()
