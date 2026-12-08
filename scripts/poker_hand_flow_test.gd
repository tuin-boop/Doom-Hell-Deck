extends SceneTree
const R=preload("res://scripts/poker_rules.gd")
const AI=preload("res://scripts/poker_ai.gd")
var permutations=[]
func _initialize():run.call_deferred()
func permute(prefix: Array,rest: Array):
    if rest.is_empty():permutations.append(prefix);return
    for i in rest.size():
        var next=rest.duplicate();next.remove_at(i)
        permute(prefix+[rest[i]],next)
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false)
    AudioServer.set_bus_mute(0,true)
    var p=g.poker
    p.path="user://hand-flow.cfg";p.profile_path="user://hand-flow-record.cfg"
    p.enter(g,true,888);p.help_open=false;p.leave_shop();p.side=0
    var fixtures=[
        [[2,5,8,11,14],[0,1,2,3,0],0,16],
        [[7,7,9,11,14],[0,1,2,3,0],1,48],
        [[7,7,2,2,14],[0,1,2,3,0],2,76],
        [[7,7,7,2,14],[0,1,2,3,0],3,153],
        [[2,3,4,5,6],[0,1,2,3,0],4,200],
        [[2,5,8,11,14],[1,1,1,1,1],5,284],
        [[7,7,7,2,2],[0,1,2,3,0],6,260],
        [[7,7,7,7,14],[0,1,2,3,0],7,616],
        [[2,3,4,5,6],[1,1,1,1,1],8,960],
        [[10,11,12,13,14],[2,2,2,2,2],8,1208],
        [[7,7,7,7,7],[0,1,2,3,0],9,1860],
        [[7,7,7,2,2],[1,1,1,1,1],10,2310],
        [[7,7,7,7,7],[1,1,1,1,1],11,3120]
    ]
    permute([],[0,1,2,3,4])
    var checks=0
    for fixture in fixtures:
        for order in permutations:
            var cards=[]
            for i in order:cards.append(R.card(fixture[0][i],fixture[1][i],100+i))
            p.hands=[cards+[R.card(14,3,200),R.card(10,2,201),R.card(9,1,202)],cards.duplicate(true)]
            p.jokers=[[],[]];p.editions=[{},{}];p.progress=[{},{}]
            p.levels=[[],[]]
            for seat in 2:
                for kind in R.NAMES.size():p.levels[seat].append(1)
            p.boss_id=-1;p.plays=[0,0];p.scores=[0,0];p.used=[[],[]]
            p.pending={};p.outgoing={};p.clear_age=99;p.phase="play";p.side=0;p.selected=[]
            p.hand_motion.reset();p.hand_motion.sync(p,false,true)
            for i in 5:
                var click=InputEventMouseButton.new();click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
                click.position=p.hand_motion.rect(p,i).get_center();p.handle(g,click)
                click.pressed=false;p.handle(g,click)
                p.hand_motion.tick(p,0.12)
            assert(p.selected.size()==5)
            assert(p.preview(p.selected).kind==fixture[2] and p.preview(p.selected).score==fixture[3],str(fixture))
            for repeat in 2:
                p.sort_hand();p.hand_motion.tick(p,0.10)
                assert(p.selected.size()==5 and p.preview(p.selected).kind==fixture[2])
            assert(p.play(0,p.selected))
            assert(p.pending.cards.size()==5 and p.pending.result.kind==fixture[2] and p.pending.result.score==fixture[3])
            if fixture[0]==[10,11,12,13,14]:assert(p.pending.result.name=="ROYAL FLUSH")
            p.finish_count()
            # The CPU uses the same identities and scoring path.
            assert(p.play(1,[0,1,2,3,4]))
            assert(p.pending.result.kind==fixture[2] and p.pending.result.score==fixture[3])
            checks+=1
    p.phase="play";p.side=0;p.clear_age=99;p.pending={};p.preview_key=""
    p.hands[0]=[R.card(7,0,0),R.card(7,1,1),R.card(7,2,2),R.card(2,0,3),R.card(2,1,4),R.card(14,3,5),R.card(10,2,6),R.card(9,1,7)]
    assert(p.preview([3,4]).name=="PAIR")
    assert(p.preview([0,1,2]).name=="THREE OF A KIND")
    assert(p.preview([0,1,2,3,4]).name=="FULL HOUSE")
    assert(AI.best(p.hands[0],p.context(0)).result.name=="FULL HOUSE")
    print("PASS: ",checks," shuffled fixtures: every category, all 120 card orders, actual clicks, selection retention through sorts, matching preview/played score for both seats, Royal Flush naming and Full House AI selection")
    quit()
