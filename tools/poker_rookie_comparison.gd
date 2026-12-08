extends SceneTree
class Audit extends "res://scripts/poker_mode.gd":
    func save() -> void:pass
    func save_profile() -> void:pass
func _initialize():run.call_deferred()
func game(g,seed_value: int,rookie: bool) -> Dictionary:
    var p=Audit.new();g.poker=p;p.begin(g,seed_value);p.help_open=false
    if not rookie:p.rival_rules_version=0;p.rival_style="";p.money[1]=8
    var rounds=0;var decisions=0
    while decisions<3000:
        if p.phase=="shop":p.shop_ai(0);p.leave_shop()
        elif p.phase=="play":
            p.travel.reset();p.clear_age=99
            var owner=p.side;var plan=p.AI.best(p.hands[owner],p.context(owner))
            var drop=p.AI.discard(p.hands[owner],p.context(owner),p.ai_discard_allowance(owner),plan)
            if not drop.is_empty():assert(p.discard(owner,drop))
            else:assert(p.play(owner,plan.indices));p.finish_count()
            decisions+=1
        elif p.phase in ["round_result","game_over"]:
            rounds+=1
            if p.phase=="game_over" or p.result.get("qualifier",false):return {"seed":seed_value,"rookie":rookie,"winner":p.result.winner,"wins":p.wins,"rounds":rounds,"decisions":decisions,"cpu_levels":p.levels[1]}
            p.shuffle_age=99;p.result_age=99;p.advance(g)
        else:assert(false,"Unexpected phase "+p.phase)
    assert(false,"Decision cap");return {}
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var cases=[];var old_wins=0;var new_wins=0
    for i in 8:
        var seed_value=2026120800+i*7919
        for rookie in [false,true]:
            var result=game(g,seed_value,rookie);cases.append(result)
            if result.winner==0:
                if rookie:new_wins+=1
                else:old_wins+=1
        print("Paired seed ",i+1,"/8 complete")
    var report={"paired_seeds":8,"old_player_wins":old_wins,"rookie_player_wins":new_wins,"cases":cases,"scope":"AI-controlled first-stage duels, no boss; small screening sample, not human win-rate estimate"}
    var f=FileAccess.open("res://reports/poker-rookie-comparison.json",FileAccess.WRITE);f.store_string(JSON.stringify(report,"  "));f.close()
    print("SCREENING: player opening-stage wins old ",old_wins,"/8 versus gentler rival ",new_wins,"/8. All games completed.")
    quit()
