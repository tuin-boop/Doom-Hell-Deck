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
 assert(s.DATA.size()==345 and 300 in s.BASE_IDS)
 assert(s.rarity(300)=="UNCOMMON" and s.available(m,300))
 assert(load("res://assets/jokers/gnome.png").get_size()==Vector2(30,39))
 for owner in 2:
  m.round_scores[owner]=0
  m.round_scores[1-owner]=100
  m.hands[owner]=[1,1,3,8]
  s.stats[owner].last="team"
  for i in 5:
   s.slots[owner]=[300+i]
   s.editions[owner]={}
   var result: Dictionary=s.score(m,owner,[1,1],{"gain":35,"kind":"set"},false,false)
   assert(result.bonus==[8,11,13,16,8][i])
   assert(s.score(m,owner,[1,1],{"gain":35,"kind":"set"},true,false).bonus==0)
   assert(s.score(m,owner,[0,3],{"gain":35,"kind":"set"},false,false).bonus==0)
   assert(s.score(m,owner,[-1,0],{"gain":35,"kind":"set"},false,false).bonus==0)
  s.slots[owner]=[300,12]
  assert(s.score(m,owner,[1,1],{"gain":35,"kind":"set"},false,false).bonus==8)
  s.slots[owner]=[300]
  s.editions[owner]={300:2}
  assert(s.score(m,owner,[1,1],{"gain":35,"kind":"set"},false,false).bonus==11)
  s.editions[owner]={}
  assert(preload("res://scripts/cpu_build.gd").value(m,owner)>0)
  var result: Dictionary=m.evaluate(owner,[0,1],-1)
  assert(not result.is_empty() and result.support_bonus==8)
 print("PASS: Gnome base and variants, both seats, exclusions, Mime, Golden, CPU valuation and shared preview/God evaluation")
 quit()
