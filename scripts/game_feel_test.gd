extends SceneTree
const FX=preload("res://scripts/game_feel.gd")
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.hide()
 AudioServer.set_bus_mute(0,true)
 var fx=g.game_feel
 fx.set_process(false)
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 m.support.pending=false
 m.support.slots=[[],[]]
 m.progression.enabled=true
 var p=m.progression
 p.open_shop(m)
 var rng: int=m.random.state
 var state: Dictionary=m.run.snapshot(m,m.run.MELD_KEYS)
 var funds: Array=p.credits.duplicate()
 fx.tick(g,0.01)
 assert(fx.reward_age==0 and p.credits==funds)
 fx.tick(g,1)
 assert(p.credits==funds and fx.reward_age==1)
 m.support.slots[0]=[2]
 p.apply_edition=2
 p.upgrade_target=2
 assert(p.confirm_upgrade(m))
 assert(p.upgrade_before_edition==0 and m.support.edition_of(0,2)==2)
 var levels: Array=m.support.edition_levels.duplicate(true)
 fx.tick(g,0.01)
 assert(fx.is_flipping() and fx.surfaces.size()==2)
 assert(fx.surfaces[0].get_child(0).edition==0 and fx.surfaces[1].get_child(0).edition==2)
 var click:=InputEventMouseButton.new()
 click.button_index=MOUSE_BUTTON_LEFT
 click.pressed=true
 click.position=Vector2(200,805)
 g._unhandled_input(click)
 assert(g.modal=="hell_meld","Clicks must not hit shop controls underneath the flip")
 fx.tick(g,1)
 fx.tick(g,1.3)
 assert(not fx.is_flipping() and fx.surfaces.is_empty())
 assert(m.support.edition_levels==levels and p.credits==funds)
 fx.start_flip(g,m,2,0,0)
 var escape:=InputEventKey.new()
 escape.pressed=true
 escape.keycode=KEY_ESCAPE
 g._unhandled_input(escape)
 assert(not fx.is_flipping() and g.modal=="hell_meld","Escape skips the flip without leaving the shop")
 m.announcement={"owner":0,"gain":250,"support_events":[{"id":2,"amount":35,"total":250}]}
 m.banner_age=1.69
 assert(FX.impact(m,0,2)==0)
 m.banner_age=1.7+m.JOKER_HIT
 assert(FX.impact(m,0,2)>1 and FX.impact(m,1,2)==0)
 m.banner_age=2+m.JOKER_HIT
 assert(FX.heat(m,0)>0 and FX.heat(m,1)==0)
 m.announcement.gain=20
 assert(FX.heat(m,0)==0)
 g.modal="learning"
 fx.tick(g,0.1)
 assert(fx.transition_age==0)
 assert(m.random.state==rng and p.credits==funds)
 for key in ["scores","round_scores","turns","hands","stock","cpu_stock"]:assert(m.get(key)==state[key])
 print("PASS: cosmetic rewards without extra chips, old/new upgrade faces, existing edition levels, cleanup, beat-timed Joker kick, big-score heat, transitions and unchanged scores/turns/hands/RNG")
 quit()
