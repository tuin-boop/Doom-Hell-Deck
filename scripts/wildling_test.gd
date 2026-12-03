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
 assert(s.DATA.size()==345 and 295 in s.BASE_IDS)
 assert(s.rarity(295)=="UNCOMMON" and s.available(m,295))
 assert(s.WILDLING_TEXTURE.frames==59)
 assert(s.WILDLING_TEXTURE.get_frame_texture(0).get_size()==Vector2(76,102))
 assert(load("res://assets/jokers/wildling.png").get_size()==Vector2(50,44))
 for owner in 2:
  m.round_scores[owner]=0
  m.round_scores[1-owner]=100
  m.hands[owner]=[0,0,20,2]
  s.stats[owner].last="set"
  for i in 5:
   s.slots[owner]=[295+i]
   s.editions[owner]={}
   var result: Dictionary=s.score(m,owner,[0,0,20],{"gain":20,"kind":"type"},false,false)
   assert(result.bonus==[8,11,13,16,20][i])
   assert(s.score(m,owner,[0,0,20],{"gain":20,"kind":"type"},true,false).bonus==0)
   assert(s.score(m,owner,[0,2,14],{"gain":20,"kind":"type"},false,false).bonus==0)
   assert(s.score(m,owner,[-1,0,2],{"gain":20,"kind":"type"},false,false).bonus==0)
  s.slots[owner]=[295]
  assert(s.score(m,owner,[4,2,14],{"gain":20,"kind":"type"},false,false).bonus==0,"Bog Dwellers do not activate Wild Pack")
  assert("Wildlings cards" in s.DATA[295][2])
  s.slots[owner]=[295,12]
  assert(s.score(m,owner,[0,0,20],{"gain":20,"kind":"type"},false,false).bonus==8)
  s.slots[owner]=[295]
  s.editions[owner]={295:2}
  assert(s.score(m,owner,[0,0,20],{"gain":20,"kind":"type"},false,false).bonus==11)
  s.editions[owner]={}
  assert(preload("res://scripts/cpu_build.gd").value(m,owner)>0)
  var result: Dictionary=m.evaluate(owner,[0,1,2],-1)
  assert(not result.is_empty() and result.support_bonus==8)
 print("PASS: Wildling base and variants, both seats, exclusions, Mime, Golden, CPU valuation and shared preview/God evaluation")
 quit()
