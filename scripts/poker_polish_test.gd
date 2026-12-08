extends SceneTree
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://poker-polish.cfg";p.profile_path="user://poker-polish-record.cfg"
    p.enter(g,true,17);p.help_open=false
    # The offer grid, its label and all five owned slots have separate space.
    assert(p.offers[0].size()==4)
    for i in 5:
        for slot in 4:assert(not p.View.owned_joker_rect(p,0,i).intersects(p.View.offer_rect(slot)))
    p.money=[50,50]
    p.offers[0][0]={"type":"joker","id":25,"edition":0,"cost":5}
    assert(p.buy(0,0))
    assert(p.receipt.joker_slot==0 and p.receipt.title.contains("ADDED TO YOUR ROW"))
    assert(p.guide_info().text.contains("row"))
    var cash=p.money[0]
    assert(not p.buy(0,0) and p.money[0]==cash)
    p.offers[0][3]={"type":"level","kind":2,"cost":3}
    assert(p.buy(0,3) and p.levels[0][2]==2)
    assert(p.receipt.title.contains("LEVEL 2") and p.receipt.detail.contains("Chips"))
    assert(p.guide_info().text.contains("level 2"))
    p.leave_shop();p.side=0
    p.travel.reset()
    var ranks=[7,2,7,5,2,9,14,11]
    p.hands[0]=[]
    for i in ranks.size():p.hands[0].append(p.Rules.card(ranks[i],i%4,100+i))
    p.selected=[];p.hand_motion.reset();p.hand_motion.sync(p,false,true)
    var before=p.hand_motion.rect(p,0).position
    p.selected=[0,1,2,4]
    p.hand_motion.sync(p)
    assert(p.hand_motion.rect(p,0).position==before)
    p.hand_motion.tick(p,0.12)
    var middle=p.hand_motion.rect(p,0).position
    assert(middle.y<before.y and middle.y>before.y-p.View.SELECTION_LIFT)
    p.hand_motion.tick(p,1)
    assert(p.hand_motion.rect(p,0).position.y==before.y-p.View.SELECTION_LIFT)
    var chosen=[];var old={}
    for index in p.selected:chosen.append(p.hands[0][index].uid)
    for i in p.hands[0].size():old[p.hands[0][i].uid]=p.hand_motion.rect(p,i).position
    var rng_state=p.rng.state
    p.sort_hand()
    var preserved=[]
    for index in p.selected:preserved.append(p.hands[0][index].uid)
    chosen.sort();preserved.sort();assert(chosen==preserved and p.selected.size()==4)
    assert(p.preview(p.selected).kind==2)
    var moved=false
    for i in p.hands[0].size():
        assert(p.hand_motion.rect(p,i).position==old[p.hands[0][i].uid])
        if p.hand_motion.rect(p,i).position.x!=p.View.hand_rect(i,8).position.x:moved=true
    assert(moved)
    p.hand_motion.tick(p,0.2)
    for i in p.selected:assert(p.hand_motion.rect(p,i).position.y<=728.01)
    p.hand_motion.tick(p,1)
    for i in p.hands[0].size():
        assert(p.hand_motion.rect(p,i)==p.View.hand_rect(i,8,i in p.selected))
        assert(p.hand_hit(p.hand_motion.rect(p,i).get_center())==i)
    # Rapid repeated sorts preserve identity and finish exactly at their targets.
    for turn in 12:p.sort_hand();p.hand_motion.tick(p,0.035)
    p.hand_motion.tick(p,1)
    preserved=[]
    for index in p.selected:preserved.append(p.hands[0][index].uid)
    preserved.sort();assert(preserved==chosen and p.rng.state==rng_state)
    # Selection descends smoothly as well; guide layout stays inside its panel.
    var index=p.selected[0];before=p.hand_motion.rect(p,index).position
    p.selected.erase(index);p.hand_motion.sync(p);p.hand_motion.tick(p,0.1)
    assert(p.hand_motion.rect(p,index).position.y>before.y and p.hand_motion.rect(p,index).position.y<746)
    var head=g.get_node("TipHead")
    assert(head.speech.CHATTER_COOLDOWN_MSEC==180000)
    p.prepare_shop(g);p.money[0]=10
    p.offers[0][2]={"type":"card","card":p.Rules.card(4,2,-1),"cost":4}
    assert(p.buy(0,2) and p.receipt.title.contains("52 → 53"))
    assert(p.guide_info().text.contains("next round"))
    var tips=[]
    for mode in ["shop","play"]:
        p.phase=mode;p.receipt={};p.purchase_age=99;p.selected=[];p.boss_id=-1
        for t in [0,23,45,67]:
            p.age=t
            var info=p.guide_info()
            var box=p.View.guide_box(p)
            var size=16
            var lines=head.speech.wrapped_lines(g.font,info.text,box.size.x-28,size)
            assert(48+24+(lines.size()-1)*(size+5)<box.size.y-6,info.text)
            tips.append(info.text)
    assert(tips.size()==8)
    p.paused=true;assert(not p.guide_allowed())
    print("PASS: Poker purchase receipts, shop spacing, Ogre tips, smooth selection, UID-preserving sorts, moving hitboxes and cosmetic RNG isolation")
    quit()
