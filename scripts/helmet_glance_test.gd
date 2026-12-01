extends SceneTree
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 var m=g.hell_meld
 m.profile.path="user://helmet-glance-profile.cfg"
 m.profile.loaded=true
 m.profile.best_run=0
 m.start(g)
 m.profile.best_run=0
 m.scores=[2999,5000]
 m.run.banked=0
 var s=m.support
 assert(not s.available(m,57) and not s.available(m,256))
 m.scores[0]=3000
 assert(not s.available(m,57),"Score alone does not bypass the permanent shop")
 m.profile.purchased_jokers=[57]
 assert(s.available(m,57))
 m.profile.best_run=3000
 m.scores=[0,0]
 assert(s.available(m,57),"Previous best permanently unlocks the Joker for both seats")
 m.run.stage=6
 m.run.enabled=true
 assert(s.available(m,259))
 var animation=s.HELMET_TEXTURE
 assert(animation.frames==22)
 assert(animation.get_frame_texture(0)==animation.get_frame_texture(0))
 for i in 10: assert(animation.get_frame_texture(12+i)==animation.get_frame_texture(10-i))
 for i in animation.frames: assert(animation.get_frame_texture(i).get_width()<=96)
 assert(s.tooltip_sections(57,-1,0)[1].text.contains("5 coins"))
 print("PASS: purchased Helmet unlock, variant gate, compact 12-frame/22-step ping-pong resource")
 quit()
