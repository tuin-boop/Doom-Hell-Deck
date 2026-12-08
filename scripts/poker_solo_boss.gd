extends RefCounted
const TARGETS=[1500,3500,8000,18000,40000,85000,175000,350000]
const DECREES=[0,5,6,1,2,3,4,8,9]
static func target(stage: int) -> int:
    if stage<=TARGETS.size():return TARGETS[maxi(0,stage-1)]
    return mini(9000000000000000,roundi(350000*pow(1.85,mini(37,stage-8))/1000)*1000)
static func decree(stage: int) -> int:return DECREES[(maxi(1,stage)-1)%DECREES.size()]
static func prepare(p,g) -> void:
    p.solo_boss=true;p.boss_target=target(p.stage)
    p.prepare_shop(g)
static func settle(p) -> void:
    var victory=p.scores[0]>=p.boss_target
    var income=[8 if victory else 0,0]
    p.money[0]+=income[0]
    p.result={"winner":0 if victory else 1,"scores":[p.scores[0],p.boss_target],"penalties":[0,0],"income":income,"boss":p.boss().name,"round":p.round_number,"solo_boss":true,"target":p.boss_target}
    p.phase="stage_result" if victory else "game_over"
    if not victory:
        p.alive=false;p.autoplay=false
        p.pending_score={"score":p.run_score,"stage":p.stage,"date":Time.get_date_string_from_system()}
    preload("res://scripts/poker_defeat.gd").prepare(p.result)
    p.best_score=maxi(p.best_score,p.run_score);p.highest_stage=maxi(p.highest_stage,p.stage)
    p.save_profile();p.cpu_wait=1
    if victory:preload("res://scripts/poker_boss_victory.gd").begin(p)
    else:p.boss_defeat_age=99;p.begin_shuffle()
    p.save()
