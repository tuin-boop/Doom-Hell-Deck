extends SceneTree
## Real run progression/shopping/combat; skip only rendering, sound and save I/O.
const AI=preload("res://scripts/poker_ai.gd")
const J=preload("res://scripts/poker_jokers.gd")
class Simulation extends "res://scripts/poker_mode.gd":
    func save() -> void:pass
    func save_profile() -> void:pass
    func queue_sound(_sound: String,_delay: float=0.0,_volume: float=-10.0,_pitch: float=1.0) -> void:pass

var start=0
var count=5
var cap=25
var label="current"
var started=Time.get_ticks_msec()
var output: FileAccess

func _initialize():
    var args=OS.get_cmdline_user_args()
    for i in range(0,args.size(),2):
        match args[i]:
            "--start":start=int(args[i+1])
            "--games":count=int(args[i+1])
            "--label":label=args[i+1]
    run.call_deferred()

func build(p) -> Array:
    var result=[]
    for id in p.jokers[0]:result.append({"id":id,"name":J.title(id),"edition":J.EDITIONS[p.editions[0].get(id,0)],"stamps":p.joker_boosts[0].get(id,0),"progress":p.progress[0].get(id,0)})
    return result

func duel(p) -> Dictionary:
    return {"stage":p.stage,"round":p.round_number,"rival":p.opponent,"theme":p.rival_style,"winner":p.result.winner,"scores":p.scores.duplicate(),"cpu_jokers":p.jokers[1].duplicate(),"player_jokers":p.jokers[0].duplicate(),"cpu_levels":p.levels[1].duplicate(),"player_levels":p.levels[0].duplicate()}

func game(g,index: int) -> Dictionary:
    var p=Simulation.new();g.poker=p;p.begin(g,2026120701+index*7919);p.help_open=false
    var turns=0;var rounds=0;var duels_won=0;var duels_lost=0;var boss_wins=0
    var max_hand=0.0;var bosses=[];var purchases=0;var duels=[]
    while p.phase!="game_over" and p.stage<=cap:
        assert(turns<20000,"Run stuck: "+str(index))
        if p.phase=="shop":
            var safety=0
            while p.shop_counts[0]<2 and safety<4:
                safety+=1
                var before=p.shop_counts[0]
                p.purchase_age=99;p.shop_ai(0);p.purchase_age=99
                if p.shop_counts[0]==before:break
            purchases+=p.shop_counts[0]
            assert(p.pack_state.is_empty())
            p.leave_shop();p.help_open=false
            if p.boss_intro:p.acknowledge_boss()
            p.travel.reset()
            continue
        if p.phase=="play":
            turns+=1
            var owner=p.side;var context=p.context(owner)
            var plan=AI.best(p.hands[owner],context)
            assert(not plan.indices.is_empty())
            var drop=AI.discard(p.hands[owner],context,p.ai_discard_allowance(owner),plan)
            if not drop.is_empty() and not p.piles[owner].is_empty():assert(p.discard(owner,drop))
            else:
                assert(p.play(owner,plan.indices))
                if owner==0:max_hand=maxf(max_hand,p.pending.result.score)
                p.finish_count()
            p.travel.reset();p.sound_cues.clear();p.outgoing={};p.clear_age=99
            continue
        if p.phase in ["round_result","stage_result"]:
            rounds+=1
            if p.solo_boss:
                boss_wins+=1
                bosses.append({"stage":p.stage,"target":p.boss_target,"score":p.scores[0],"plays":p.plays[0],"won":true,"build":build(p)})
                p.boss_defeat_age=99
            else:
                duels.append(duel(p))
                if p.result.winner==0:duels_won+=1
                elif p.result.winner==1:duels_lost+=1
            p.advance(g)
            continue
        assert(false,"Unexpected phase: "+p.phase)
    var reason="stage_cap" if p.stage>cap else "boss" if p.solo_boss else "cpu"
    if p.phase=="game_over":
        rounds+=1
        if p.solo_boss:bosses.append({"stage":p.stage,"target":p.boss_target,"score":p.scores[0],"plays":p.plays[0],"won":false,"build":build(p)})
        else:duels_lost+=1;duels.append(duel(p))
    return {"index":index,"seed":2026120701+index*7919,"stage_reached":p.stage,"bosses_defeated":boss_wins,"loss_to":reason,"score":p.run_score,"highest_hand":max_hand,"rounds":rounds,"duel_rounds_won":duels_won,"duel_rounds_lost":duels_lost,"decisions":turns,"purchases":purchases,"money":p.money[0],"build":build(p),"levels":p.levels[0],"boss_attempts":bosses,"duels":duels}

func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    output=FileAccess.open("res://reports/poker-progression-"+label+"-"+str(start)+".jsonl",FileAccess.WRITE)
    assert(output!=null)
    for index in range(start,start+count):
        var result=game(g,index)
        output.store_line(JSON.stringify(result));output.flush()
        if (index-start+1)%5==0:print("PROGRESS ",start," ",index-start+1,"/",count," elapsed ",snappedf((Time.get_ticks_msec()-started)/1000.0,0.1),"s")
    output.close()
    print("PASS: ",count," complete Poker runs; current shop, no starting Joker, CPU duels and solo bosses; shard ",start)
    quit()
