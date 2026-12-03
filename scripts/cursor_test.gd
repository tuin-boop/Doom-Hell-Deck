extends SceneTree
const Profile=preload("res://scripts/hellatro_profile.gd")
const Cursors=preload("res://scripts/pixel_cursors.gd")
func _initialize()->void: run.call_deferred()
func run()->void:
 var cfg:=ConfigFile.new()
 cfg.set_value("profile","cursor_selected","baron")
 cfg.set_value("profile","coins",17)
 cfg.set_value("profile","purchased_jokers",[57])
 cfg.save("user://cursor-test.cfg")
 var profile=Profile.new()
 profile.path="user://cursor-test.cfg"
 profile.ensure_loaded()
 assert(profile.cursor_selected=="default" and profile.coins==17 and profile.purchased_jokers==[57])
 for old in ["baron","imp","doomguy"]:
  assert(not profile.cursor_unlocked(old) and not profile.equip_cursor(old))
 assert(profile.equip_cursor("default"))
 for state in Cursors.TEXTURES:
  var image: Image=Cursors.TEXTURES[state].get_image()
  assert(image.get_size()==Vector2i(32,32))
  var point:=Cursors.hotspot(state)
  assert(image.get_pixel(int(point.x),int(point.y)).a>0)
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.hide()
 g.set_process(false)
 var m=g.hell_meld
 m.start(g)
 g.modal="home"
 g.button_sound_regions=[{"rect":Rect2(10,10,80,40),"enabled":true}]
 var c=Cursors.new()
 assert(c.state_at(g,Vector2(20,20),false)=="hover")
 assert(c.state_at(g,Vector2(20,20),true)=="pressed")
 g.button_sound_regions[0].enabled=false
 assert(c.state_at(g,Vector2(20,20),false)=="drag")
 assert(c.state_at(g,Vector2(900,900),false)=="normal")
 g.button_sound_regions.clear()
 g.modal="hell_meld"
 m.round_intro=false
 m.side=0
 m.round_over=false
 m.guide=false
 m.power_panel=false
 m.progression.active=false
 m.progression.recap_open=false
 m.profile.open=false
 m.support.pending=false
 m.support.library=false
 m.melds.clear()
 m.hands[0]=[2,2,0]
 m.dragging=true
 m.drag_cards=[0,1]
 var random_state=m.random.state
 assert(c.state_at(g,m.CENTER.get_center(),true)=="valid")
 assert(m.random.state==random_state and m.hands[0]==[2,2,0] and m.melds.is_empty())
 m.drag_cards=[0]
 assert(c.state_at(g,m.CENTER.get_center(),true)=="invalid")
 assert(c.state_at(g,Vector2.ZERO,true)=="drag")
 if "--cursor-capture" in OS.get_cmdline_user_args():
  g.show()
  g.modal="options"
  g.frontend.cursors_open=true
  profile.apply_cursor()
  for frame in 5:
   g.queue_redraw()
   await process_frame
   await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://captures/new-cursors.png")
 print("PASS: six new cursor textures/hotspots, old selections migrate without losing coins, buttons, press and valid/invalid drops without RNG mutation")
 quit()
