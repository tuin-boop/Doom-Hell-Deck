extends SceneTree
func _initialize():run.call_deferred()
func sorted_correctly(p, suit: bool) -> void:
    for i in range(1,p.hands[0].size()):
        var a=p.hands[0][i-1];var b=p.hands[0][i]
        if suit and a.suit!=b.suit:assert(a.suit<b.suit)
        else:assert(a.rank>=b.rank)
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://sort-check.cfg";p.profile_path="user://sort-record.cfg"
    p.enter(g,true,101);p.help_open=false;p.leave_shop();p.side=0
    p.travel.reset()
    p.hands[0]=[]
    var ranks=[14,13,12,8,6,4,3,2];var suits=[0,2,2,1,1,2,0,3]
    for i in 8:p.hands[0].append(p.Rules.card(ranks[i],suits[i],100+i))
    p.selected=[1,2];var chosen=[101,102]
    var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
    click.position=p.View.SORT_SUIT.get_center();p.handle(g,click)
    assert(p.sort_by_suit and p.sort_enabled);sorted_correctly(p,true)
    var after=[]
    for i in p.selected:after.append(p.hands[0][i].uid)
    after.sort();assert(after==chosen)
    var order=p.hands[0].duplicate(true)
    p.handle(g,click);assert(p.hands[0]==order and p.sort_by_suit)
    p.hand_motion.tick(p,1)
    for i in p.selected:assert(p.hand_motion.rect(p,i).position.distance_to(p.View.hand_rect(i,p.hands[0].size(),true).position)<2)
    assert(p.load_run() and p.sort_by_suit and p.sort_enabled);sorted_correctly(p,true)
    assert(p.discard(0,[0,3]));sorted_correctly(p,true)
    assert(p.play(0,[0]));sorted_correctly(p,true)
    p.finish_count();p.side=0;p.clear_age=99
    p.travel.tick(p,2)
    click.position=p.View.SORT_RANK.get_center();p.handle(g,click)
    assert(not p.sort_by_suit);sorted_correctly(p,false)
    order=p.hands[0].duplicate(true);p.handle(g,click);assert(p.hands[0]==order)
    assert(p.load_run() and not p.sort_by_suit and p.sort_enabled)
    sorted_correctly(p,false)
    assert(p.discard(0,[0]));sorted_correctly(p,false)
    print("PASS: separate suit/rank button clicks, suit groups with descending ranks, repeat clicks stay in mode, selected UID/raised positions preserved, refill and save/resume ordering")
    quit()
