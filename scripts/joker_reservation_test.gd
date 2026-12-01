extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 g.hide()
 AudioServer.set_bus_mute(0,true)
 var m=g.hell_meld
 m.start(g)
 m.round_number=5
 m.run.enabled=false
 m.support.slots=[[],[]]
 var p=m.progression
 p.enabled=true
 p.active=true
 p.pack_kind=-1
 p.credits=[0,0]
 p.offers=[{"id":3,"edition":4,"price":12,"sold":false},{"id":2,"edition":0,"price":9,"sold":false},{"id":0,"edition":0,"price":7,"sold":false}]
 var rng: int=m.random.state
 assert(p.reserve(m,0))
 assert(p.credits==[0,0] and m.random.state==rng)
 assert(p.reservations[0].id==3 and p.reservations[0].edition==4)
 p.credits[0]=100
 for i in 5:
  assert(p.reroll(m))
  assert(p.offers.size()==3)
  assert(p.offers[0].id==3 and p.offers[0].edition==4 and p.offers[0].price==12)
  assert(p.offers.filter(func(item):return m.support.base_id(item.id)==3).size()==1)
 m.round_number+=1
 p.open_shop(m)
 assert(p.offers[0].id==3 and p.offers[0].price==12)
 m.run.enabled=true
 m.run.path="user://reservation-test.cfg"
 m.run.save_run(m)
 p.reservations=[{},{}]
 assert(m.run.resume(g,m))
 assert(p.reservations[0].id==3 and p.offers[0].edition==4)
 p.credits[0]=12
 m.support.slots[0]=[]
 assert(p.buy(m,0))
 assert(p.credits[0]==0 and p.reservations[0].is_empty())
 assert(m.support.edition_of(0,3)==4)
 assert(not p.reserve(m,0)) # Sold offers cannot be held.
 p.offers=[{"id":2,"edition":1,"price":11,"sold":false},{"id":0,"edition":0,"price":7,"sold":false}]
 assert(p.reserve(m,0) and p.reserve(m,1))
 assert(p.reservations[0].id==0)
 assert(p.reserve(m,1) and p.reservations[0].is_empty())
 m.support.slots[1]=[]
 p.reservations[1]={"id":3,"edition":4,"price":12,"sold":false}
 p.credits[1]=5
 assert(preload("res://scripts/cpu_build.gd").reserved_purchase(m,1))
 assert(p.credits[1]==5 and m.support.slots[1].is_empty())
 p.credits[1]=12
 assert(not preload("res://scripts/cpu_build.gd").reserved_purchase(m,1))
 assert(p.credits[1]==0 and m.support.slots[1].has(3) and p.reservations[1].is_empty())
 p.reset()
 assert(p.reservations==[{},{}])
 print("PASS: free reservation, locked price/edition, rerolls, later shops, real save/resume, buy/release/replace, sold guard, CPU saving/purchase and new-run reset")
 quit()
