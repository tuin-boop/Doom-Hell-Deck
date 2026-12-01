extends SceneTree
const Check=preload("res://scripts/table_completion.gd")
func _initialize()->void: run.call_deferred()
func fixture(g,ids: Array):
 var m=load("res://scripts/hell_meld.gd").new()
 m.next_round()
 m.support.pending=false
 m.support.slots=[[],[]]
 m.modifier=-1
 m.relic=-1
 m.boss=-1
 m.passive_joker=[-1,-1]
 m.hands=[[],[]]
 m.stock=[]
 m.cpu_stock=[]
 m.discarded=[]
 m.melds=[m.card_pattern(0,ids,"")]
 m.melds[0].ids=ids.duplicate()
 m.banner_age=99
 m.scores=[30,20]
 m.round_scores=[30,20]
 return m
func search(m):
 var c=Check.new()
 c.prepare(m)
 for i in 2000:
  c.search_step(m)
  if c.searched: break
 assert(c.searched,"Small fixture search must finish")
 return c
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.hide()
 AudioServer.set_bus_mute(0,true)
 var m=fixture(g,[0,2,19,8])
 m.stock=[1]
 assert(search(m).growable,"Unheld Bullet evolves Walking Arsenal to Apocalypse")
 m.stock=[0]
 assert(not search(m).growable,"An extra Fire cannot upgrade this table")
 m.discarded=[1]
 assert(not search(m).growable,"Unrecoverable discards cannot extend")
 m.stock=[m.specials.token(0,16,0,500)]
 assert(search(m).growable,"Salvage keeps discarded Bullet available")
 m=fixture(g,[19,16,14,0,18,4])
 m.stock=[1,3]
 m.cpu_stock=[17,8]
 assert(search(m).growable,"Multi-card, cross-deck evolution into Double Apocalypse")
 m=fixture(g,[19,19])
 m.stock=[0]
 m.support.slots[1]=[48]
 assert(search(m).growable,"Opponent Recruiter can form a named team")
 m=fixture(g,[0,0])
 m.stock=[m.JOKER]
 assert(search(m).growable,"A new Wild keeps an extension alive")
 m=fixture(g,[0,0])
 var c=m.table_completion
 var state: int=m.random.state
 var side: int=m.side
 var turns: Array=m.turns.duplicate()
 var last: Dictionary=m.last_play.duplicate(true)
 assert(c.tick(g,m,0.01) and c.active)
 assert(m.scores==[30,20] and m.round_scores==[30,20])
 assert(not m.draw_one(side))
 assert(c.tick(g,m,Check.DURATION))
 assert(m.melds.is_empty() and m.discarded==[0,0])
 assert(m.side==side and m.turns==turns and m.scores==[30,20])
 assert(m.last_play==last and m.random.state==state)
 assert(not c.tick(g,m,1) and m.discarded==[0,0])
 print("PASS: future draws, multi-card evolutions, both decks, Wild, recoverable discards, true dead ends, dissolve exactly once, unchanged scores/turn/last combo/RNG")
 quit()
