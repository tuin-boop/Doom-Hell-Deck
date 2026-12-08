extends SceneTree
class RecordedAudio extends "res://scripts/game_audio.gd":
    var calls=[]
    func play(key: String,_volume: float=-10.0,_pitch: float=1.0,_distinct: bool=false) -> bool:
        calls.append(key);return true
func _initialize():run.call_deferred()
func run():
    var g=load("res://scripts/main.gd").new();root.add_child(g);g.set_process(false);AudioServer.set_bus_mute(0,true)
    var old=g.audio;g.remove_child(old);old.queue_free();var audio=RecordedAudio.new();g.add_child(audio);g.audio=audio
    var p=g.poker;p.enter(g,true,101);p.help_open=false;p.leave_shop();p.side=0;p.travel.reset();p.clear_age=99
    assert(p.play(0,[0,1]));var committed=p.scores.duplicate();var state=p.rng.state
    var final=p.pending.result.events[-1];p.count_index=p.pending.result.events.size()-1;p.count_age=0
    assert(p.event_duration(final)==1.85)
    p.play_count_sound(g,final)
    assert(not "FX_victory" in audio.calls and "BL_coin1" in audio.calls and "BL_chips2" in audio.calls)
    p.tick(g,0.8);assert(p.phase=="counting" and p.shown_score(0)<p.scores[0])
    assert(p.scores==committed and p.rng.state==state)
    p.tick(g,1.1);assert(p.phase!="counting" and p.scores==committed)
    p.scores=[300,200];p.used=[[],[]];p.boss_id=-1;p.wins=[0,0];p.money=[10,10];p.plays=[4,4];p.settle_round()
    var money=p.money.duplicate();state=p.rng.state;p.shuffle_age=p.SHUFFLE_TIME;p.result_age=0
    assert(p.reward_coins_at_age()==0 and p.shown_result_score(0)==0)
    p.result_age=0.8;assert(p.shown_result_score(0)>0 and p.shown_result_score(0)<300)
    p.result_age=1.0;assert(p.View.shown_income(p,0)==2)
    p.result_age=2.21;assert(p.shown_result_score(0)==300 and p.shown_result_score(1)==200)
    p.result_age=4;assert(p.View.shown_income(p,0)==p.result.income[0])
    assert(p.money==money and p.rng.state==state and p.scores==[300,200])
    print("PASS: no per-hand victory stinger, retained coin/card cues, 1.85s point transfer, slower result tally and 4 gold/sec payout; no score/cash/RNG changes")
    quit()
