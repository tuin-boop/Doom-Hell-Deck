extends SceneTree
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.hide()
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 m.support.pending=false
 m.progression.active=false
 m.round_intro=false
 m.round_over=false
 m.boss=-1
 m.announcement.clear()
 var t=g.screen_theme
 var rng: int=m.random.state
 var hands: Array=m.hands.duplicate(true)
 var scores: Array=m.scores.duplicate()
 t.update(g,10)
 assert(t.colors[0].is_equal_approx(t.GREEN[0]))
 m.progression.active=true
 t.update(g,10)
 assert(t.colors[0].is_equal_approx(t.SHOP[0]))
 m.progression.active=false
 m.boss=0
 t.update(g,10)
 assert(t.colors[0].is_equal_approx(t.BOSS[0]))
 m.round_over=true
 m.round_award_owner=0
 m.banner_age=99
 t.update(g,10)
 assert(t.colors[0].is_equal_approx(t.VICTORY[0]))
 g.modal="unlock_shop"
 t.update(g,10)
 assert(t.active(g) and t.colors[0].is_equal_approx(t.VICTORY[0]))
 g.modal="hell_meld"
 m.round_over=false
 m.boss=-1
 m.announcement={"owner":0,"gain":250,"support_events":[{"id":2,"amount":60}]}
 m.banner_age=1.7+m.JOKER_HIT
 assert(t.score_reaction(g)>0.5)
 t.update(g,0.1)
 var time: float=t.flow_time
 assert(t.pulse>0 and t.pulse<=1)
 m.announcement.gain=20
 assert(t.score_reaction(g)==0)
 t.update(g,2)
 assert(t.pulse<0.001 and t.flow_time>time)
 assert(m.random.state==rng and m.hands==hands and m.scores==scores)
 print("PASS: play/shop/boss/victory/vault palettes, continuous flow time, bounded big-score beats, decay and unchanged gameplay/RNG")
 quit()
