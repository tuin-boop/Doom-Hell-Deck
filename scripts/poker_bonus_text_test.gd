extends SceneTree
const Bonus=preload("res://scripts/poker_bonus_text.gd")
const Mode=preload("res://scripts/poker_mode.gd")
func _initialize():
    var p=Mode.new()
    p.progress=[{5:3,1:1.48},{5:8,1:2.12}]
    p.jokers=[[5,1,7],[5]]
    p.discarded_since=[2,0]
    p.plays=[2,4]
    assert(Bonus.joker(p,5,0).contains("+12 Mult"))
    assert(Bonus.joker(p,5,1).contains("+32 Mult"))
    assert(Bonus.joker(p,1,0).contains("×1.48"))
    assert(Bonus.joker(p,7,0).contains("+4 Mult"))
    assert(Bonus.joker(p,320,0).contains("+8 Mult"))
    assert(Bonus.joker(p,320,1).contains("+0 Mult"))
    assert(Bonus.joker(p,20,0).contains("+4 Mult"))
    assert(Bonus.joker(p,310,1).contains("0 / 3"))
    assert(Bonus.joker(p,5,-1).is_empty())
    p.joker_boosts[0][5]=3
    assert(Bonus.joker(p,5,0,3).contains("Stamped: +6 Mult"))
    assert(Bonus.joker(p,5,0,3).contains("×1.5 Mult"))
    assert(Bonus.card({}).is_empty())
    assert(Bonus.card({"enhancement":"mult","stamp_level":2}).contains("+12 Mult"))
    for kind in ["chips","mult","glass","gold","steel","echo"]:
        assert(not Bonus.card({"enhancement":kind}).is_empty())
    var c={"rank":12,"suit":3,"enhancement":"chips","stamp_level":2}
    var info=Bonus.card_details(c)
    assert(info.heading=="Q OF CLUBS / FOIL")
    assert(info.body.contains("+10 Chips") and info.body.contains("Bronze + Silver (2/3)"))
    assert(info.bonus.contains("+30 Chips") and info.bonus.contains("+8 Mult"))
    var plain=Bonus.card_details({"rank":14,"suit":1})
    assert(plain.body.contains("+11 Chips") and plain.body.contains("No enhancements or stamps"))
    var help=preload("res://scripts/ui_help.gd").new()
    help.pin_card_info(info)
    assert(help.pinned_top and help.sections[0].rainbow)
    var at=help.tooltip_position(535,240,Vector2(100,800))
    assert(at==Vector2(452.5,28) and at==help.tooltip_position(535,240,Vector2(1300,600)))
    help.reset();assert(not help.pinned_top and help.body.is_empty())
    help.free()
    assert(p.progress[0][5]==3 and p.progress[1][5]==8)
    print("PASS: live stored bonuses, both owners, discard banks, wishes, editions, stacked stamps and every card enhancement; hover does not grow bonuses")
    quit()
