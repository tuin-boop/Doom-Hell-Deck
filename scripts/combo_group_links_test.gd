extends SceneTree
const Last=preload("res://scripts/last_combo.gd")
func _initialize() -> void: run.call_deferred()
func click(g,m,pos: Vector2) -> void:
 var event=InputEventMouseButton.new()
 event.pressed=true
 event.button_index=MOUSE_BUTTON_LEFT
 event.position=pos
 m.handle(g,event)
func run() -> void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.start(g)
 g.modal="hell_meld"
 m.support.pending=false
 m.support.library=false
 m.support.slots=[[],[]]
 m.progression.active=false
 m.round_intro=false
 m.power_panel=false
 m.modifier=-1
 m.relic=-1
 m.passive_joker=[-1,-1]
 m.side=1
 m.hands[1]=[2,18,17,16]
 m.melds.clear()
 assert(m.play(1,[0,1,2,3],-1))
 assert(m.last_play.name=="FOUR REALMS" and m.last_play.kind=="rainbow")
 var saved=m.last_play.duplicate(true)
 var state=[m.hands.duplicate(true),m.turns.duplicate(),m.round_scores.duplicate(),m.side,m.cpu_wait]
 var titles={"set":"IDENTICAL MONSTERS","pairs":"TWO ARMIES","type":"DAMAGE TYPE FLUSHES","run":"THE MONSTER MARCH","rainbow":"GRAND ALLIANCE","team":"NAMED TEAMS"}
 for family in titles:
  m.last_play=saved.duplicate(true)
  m.last_play.kind=family
  for pos in [Vector2(1200,220),Vector2(200,220)]:
   assert(Last.open(g,m))
   assert(m.guide_pages()[m.guide_page].title=="LAST PLAY / FOUR REALMS")
   click(g,m,pos)
   assert(m.guide and not m.guide_index)
   assert(m.guide_pages()[m.guide_page].title==titles[family],family)
   assert(m.last_play.kind==family)
   m.tick(g,0.5)
   assert(state==[m.hands,m.turns,m.round_scores,m.side,m.cpu_wait])
   click(g,m,Vector2(720,785))
   assert(not m.guide)
 m.run.enabled=false
 print("PASS: actual CPU Four Realms inspection opens Grand Alliance; all six group links work across the badge; guide pause and return preserve play state")
 quit()
