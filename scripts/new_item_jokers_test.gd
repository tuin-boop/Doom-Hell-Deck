extends SceneTree
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.hide()
 g.set_process(false)
 var m=g.hell_meld
 m.start(g)
 m.modifier=-1
 m.relic=-1
 m.passive_joker=[-1,-1]
 m.enhancements.clear()
 m.boss=-1
 var s=m.support
 assert(s.DATA.size()==345 and s.BASE_IDS.size()==26)
 assert(s.rarity(310)=="RARE" and s.rarity_weight(310)==4)
 assert(s.rarity(315)=="UNCOMMON" and s.rarity(320)=="UNCOMMON")
 for base in [310,315,320]:
  assert(base in s.BASE_IDS and s.available(m,base))
  assert(ResourceLoader.exists("res://assets/jokers/"+s.DATA[base][0]+".png"))
  for tier in range(1,5):
   assert(s.base_id(base+tier)==base and s.VARIANT_TIER[base+tier]==tier)
 var combo={"gain":35,"kind":"set"}
 for owner in 2:
  m.round_scores[owner]=0
  m.round_scores[1-owner]=100
  m.hands[owner]=[0,0,20]
  s.begin_round()
  s.slots[owner]=[310]
  s.editions[owner]={}
  for play in 5:
   var before=s.stats[owner].duplicate(true)
   for preview in 3: assert(s.score(m,owner,[0,0],combo,false,false).bonus==(15 if play<3 else 0))
   assert(s.stats[owner]==before,"Previews must not use wishes")
   s.on_draw(owner)
   assert(s.stats[owner].round_plays==play,"Draw/pass must not use a wish")
   assert(s.score(m,owner,[0,0],combo,play==1,true).bonus==(15 if play<3 else 0))
  assert(s.progress(owner,310)=="WISHES 0/3")
  s.begin_round()
  assert(s.score(m,owner,[0,0],combo,false,false).bonus==15)
  for i in 5:
   s.slots[owner]=[310+i]
   s.stats[owner].last="type"
   assert(s.score(m,owner,[0,0,20],combo,false,false).bonus==[15,15,20,23,27][i])
   s.stats[owner].round_plays=3
   assert(s.score(m,owner,[0,0,20],combo,false,false).bonus==0)
   s.stats[owner].round_plays=0
  s.slots[owner]=[310,12]
  assert(s.score(m,owner,[0,0],combo,false,false).bonus==15,"Retired Mime must not score")
  s.slots[owner]=[315]
  for score in [0,100,101]:
   m.round_scores[owner]=score
   assert(s.score(m,owner,[0,0],combo,false,false).bonus==(10 if score<100 else 0))
   assert(s.score(m,owner,[0,0],combo,true,false).bonus==0)
  m.round_scores[owner]=0
  for i in 5:
   s.slots[owner]=[315+i]
   s.stats[owner].last="type"
   assert(s.score(m,owner,[0,0,20],combo,false,false).bonus==[10,13,15,18,22][i])
  s.begin_round()
  s.slots[owner]=[320]
  assert(s.score(m,owner,[0,0],combo,false,false).bonus==0)
  s.on_draw(owner)
  s.on_draw(owner)
  assert(s.score(m,owner,[0,0],combo,false,false).bonus==12,"Draws do not stack")
  assert(s.stats[owner].torch_ready,"Preview must not spend Torch")
  assert(s.score(m,owner,[0,0],combo,true,true).bonus==0)
  assert(s.stats[owner].torch_ready,"Extensions keep Torch ready")
  assert(s.score(m,owner,[0,0],combo,false,true).bonus==12)
  assert(not s.stats[owner].torch_ready)
  assert(s.score(m,owner,[0,0],combo,false,false).bonus==0)
  s.on_draw(owner)
  s.begin_round()
  assert(not s.stats[owner].torch_ready,"Torch resets each round")
  for i in 5:
   s.slots[owner]=[320+i]
   s.on_draw(owner)
   s.stats[owner].last="type"
   assert(s.score(m,owner,[0,0,20],combo,false,false).bonus==[12,15,17,20,24][i])
  for base in [310,315,320]:
   s.slots[owner]=[base]
   s.begin_round()
   if base==320:s.on_draw(owner)
   var before=s.stats[owner].duplicate(true)
   assert(preload("res://scripts/cpu_build.gd").value(m,owner)>0)
   assert(s.stats[owner]==before)
   var result:Dictionary=m.evaluate(owner,[0,0],-1)
   assert(not result.is_empty() and result.support_bonus=={310:15,315:10,320:12}[base])
  assert(s.rarity(325)=="RARE" and s.rarity_weight(325)==4)
  for base in [325,330,335]:
   assert(base in s.BASE_IDS and s.available(m,base))
   for tier in range(1,5):assert(s.base_id(base+tier)==base)
  s.slots[owner]=[325]
  for remaining in 7:
   m.hands[owner]=[0,0]
   for i in remaining:m.hands[owner].append(20)
   for extension in [false,true]:
    assert(s.score(m,owner,[0,0],combo,extension,false).bonus==mini(12,remaining*3))
  s.slots[owner]=[330]
  assert(s.score(m,owner,[0],combo,true,false).bonus==10)
  assert(s.score(m,owner,[0],combo,false,false).bonus==0)
  assert(s.score(m,owner,[0,0],combo,true,false).bonus==0)
  for i in 5:
   s.slots[owner]=[330+i]
   s.stats[owner].last="type"
   assert(s.score(m,owner,[0],combo,true,false).bonus==[10,13,15,18,22][i])
  s.slots[owner]=[335]
  for ids in [[10,11],[17,17],[8,8,11]]:
   assert(s.score(m,owner,ids,combo,false,false).bonus==8)
   assert(s.score(m,owner,ids,combo,true,false).bonus==0)
  for ids in [[0,0],[10,0],[-1,10]]:
   assert(s.score(m,owner,ids,combo,false,false).bonus==0)
  s.slots[owner]=[335,12]
  assert(s.score(m,owner,[10,11],combo,false,false).bonus==8)
  s.begin_round()
  s.slots[owner]=[310,340]
  for play in 5:
   var expected=15 if play<2 else 25 if play==2 else 0
   assert(s.score(m,owner,[0,0],combo,false,false).bonus==expected)
   s.on_draw(owner)
   assert(s.score(m,owner,[0,0],combo,false,true).bonus==expected)
  s.begin_round()
  assert(s.score(m,owner,[0,0],combo,false,false).bonus==15)
  for base in [325,330,335,340]:
   s.slots[owner]=[base]
   s.begin_round()
   if base==340:s.stats[owner].round_plays=2
   assert(preload("res://scripts/cpu_build.gd").value(m,owner)>0)
  # Saved-run support snapshots retain wish counts and a readied Torch.
  s.stats[owner].round_plays=2
  s.stats[owner].torch_ready=true
  var snapshot:Dictionary=m.run.snapshot(s,m.run.SUPPORT_KEYS)
  s.stats[owner]={}
  m.run.restore(s,snapshot,m.run.SUPPORT_KEYS)
  assert(s.stats[owner].round_plays==2 and s.stats[owner].torch_ready)
  for base in [310,320,340]:
   s.slots[owner]=[base]
   s.stats[owner].round_plays=4
   s.stats[owner].torch_ready=false
   var before=s.stats[owner].duplicate(true)
   assert(preload("res://scripts/cpu_build.gd").value(m,owner)>0,"Shop estimates must value future triggers")
   assert(s.stats[owner]==before)
 print("PASS: seven new Jokers, both seats, rarity, variants, wish limits/reset, Torch draw/consume/reset, Ogre conditions, Christmas cap, Dagger extensions, Undead counts, Cake timing, save snapshots, Mime and CPU/God scoring")
 quit()
