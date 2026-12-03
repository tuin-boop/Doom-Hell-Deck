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
 assert(s.DATA.size()==345 and 305 in s.BASE_IDS)
 assert(s.rarity(305)=="UNCOMMON" and s.available(m,305))
 assert(load("res://assets/jokers/porkchop.png").get_size()==Vector2(48,48))
 for owner in 2:
  m.round_scores[owner]=0
  m.round_scores[1-owner]=100
  m.hands[owner]=[2,2,20,8]
  s.stats[owner].last="team"
  for i in 5:
   s.slots[owner]=[305+i]
   s.editions[owner]={}
   var result: Dictionary=s.score(m,owner,[2,2],{"gain":35,"kind":"set"},false,false)
   assert(result.bonus==[12,15,17,20,12][i])
   assert(s.score(m,owner,[2,2],{"gain":35,"kind":"set"},true,false).bonus==0)
   assert(s.score(m,owner,[0,3],{"gain":35,"kind":"set"},false,false).bonus==0)
   assert(s.score(m,owner,[-1,0],{"gain":35,"kind":"set"},false,false).bonus==0)
  s.slots[owner]=[305]
  assert(s.score(m,owner,[2,2,2,20],{"gain":50,"kind":"team"},false,false).bonus==18)
  assert(s.score(m,owner,[2,-1],{"gain":10,"kind":"set"},false,false).bonus==6)
  s.slots[owner]=[305,12]
  assert(s.score(m,owner,[2,2],{"gain":35,"kind":"set"},false,false).bonus==12)
  s.slots[owner]=[305]
  s.editions[owner]={305:2}
  assert(s.score(m,owner,[2,2],{"gain":35,"kind":"set"},false,false).bonus==16)
  s.editions[owner]={}
  assert(preload("res://scripts/cpu_build.gd").value(m,owner)>0)
  var result: Dictionary=m.evaluate(owner,[0,1],-1)
  assert(not result.is_empty() and result.support_bonus==12)
 print("PASS: Porkchop base and variants, both seats, exclusions, Mime, Golden, CPU valuation and shared preview/God evaluation")
 quit()
