extends SceneTree
const AI = preload("res://scripts/ai_autoplay.gd")
func _initialize(): run.call_deferred()
func type_code(g,m,code: String) -> void:
 for letter in code:
  var key:=InputEventKey.new()
  key.pressed=true
  key.unicode=letter.unicode_at(0)
  m.handle(g,key)
func run() -> void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.profile.path="user://ai-autoplay-test-profile.cfg"
 m.profile.loaded=false
 m.run.path="user://ai-autoplay-test-run.cfg"
 m.start(g)
 assert(not m.autoplay.enabled)
 type_code(g,m,"johnromeroai")
 assert(m.autoplay.enabled and m.support.pending,"Cheat toggles during the opening draft")
 var ticks:=0
 while not m.round_over and ticks<1500:
  m.tick(g,0.35)
  ticks+=1
 assert(m.round_over and m.turns==[10,10],"Both sides complete ten real turns through normal animation timing")
 assert(m.autoplay.actions[0]>0 and m.autoplay.actions[1]>0)
 type_code(g,m,"JOHNROMEROAI")
 assert(not m.autoplay.enabled,"Typing the code again returns control")
 # Manual side never auto-plays after toggling off.
 m.progression.active=false
 m.support.pending=false
 m.round_over=false
 m.finished=false
 m.side=0
 m.turns=[0,0]
 m.hands=[[0,0],[2,2]]
 m.melds=[]
 m.draw_flights.clear()
 m.flights.clear()
 m.banner_age=99
 m.cpu_wait=0
 m.round_intro=false
 var before: Array=m.turns.duplicate()
 m.tick(g,2)
 assert(m.turns==before and m.side==0)
 type_code(g,m,"johnromeroai")
 m.guide=true
 m.tick(g,5)
 assert(m.turns==before,"Guide pauses AI takeover")
 m.guide=false
 m.tick(g,2)
 assert(m.turns[0]==1)
 # Already-paid packs resolve without purchasing a second copy of that pack type.
 for kind in 3:
  m.progression.active=true
  m.round_number=5
  m.round_over=false
  m.finished=false
  m.support.pending=false
  m.round_intro=false
  m.support.slots[0]=[0]
  m.support.editions[0]={0:0}
  m.support.edition_levels[0]={}
  m.progression.pack_kind=-1
  m.progression.apply_edition=-1
  m.progression.upgrade_target=-1
  m.progression.pack_swap=-1
  m.progression.packs_bought=[]
  m.progression.credits[0]=30
  assert(m.progression.open_pack(m,kind,0))
  m.progression.credits[0]=0
  m.progression.pack_age=9
  m.autoplay.phase=""
  for tick in 16: m.autoplay.manage(g,m,0.5)
  assert(not m.progression.active and m.progression.pack_kind<0)
  assert(m.progression.credits[0]==0 and m.progression.packs_bought==[kind],"No refund or duplicate paid pack")
 # Stage card shop and stage transition are hands-free too.
 m.progression.active=false
 m.support.pending=false
 m.round_intro=false
 m.round_over=true
 m.finished=true
 m.result_winner=0
 var stage: int=m.run.stage
 m.specials.shop={}
 m.run.continue_stage(g,m)
 assert(m.specials.active())
 m.autoplay.phase=""
 for tick in 7: m.autoplay.manage(g,m,0.5)
 assert(not m.specials.active() and m.run.stage==stage+1)
 assert(m.specials.shop.bought[0].size() in [1,2] and m.specials.shop.supply[0]>=0)
 # A run loss stops automation instead of deleting/replacing the run with a new one.
 m.support.pending=false
 m.progression.active=false
 m.round_intro=false
 m.round_over=true
 m.finished=true
 m.result_winner=1
 m.banner_age=99
 m.boss=-1
 m.result_age=m.finale.duration(m)+1
 m.autoplay.phase=""
 m.autoplay.manage(g,m,2.1)
 assert(not m.autoplay.enabled and m.finished and m.result_winner==1)
 m.run.enabled=false
 print("PASS: JOHNROMEROAI toggle in draft, actual animated AI-vs-AI round, ten turns each, manual takeover, guide pause, paid-pack recovery/quota, stage shopping/continuation and stop on defeat")
 quit()
