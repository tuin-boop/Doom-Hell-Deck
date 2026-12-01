extends SceneTree
func _initialize()->void: run.call_deferred()
func run()->void:
 var g=load("res://scripts/main.gd").new()
 root.add_child(g)
 g.set_process(false)
 var m=g.hell_meld
 m.start(g)
 m.modifier=-1
 m.relic=-1
 m.passive_joker=[-1,-1]
 m.enhancements.clear()
 m.boss=-1
 var s=m.support
 assert(s.TERMINATOR_TEXTURE.frames==12)
 for frame in 12:
  assert(s.TERMINATOR_TEXTURE.get_frame_texture(frame).get_width()==192)
  assert(is_equal_approx(s.TERMINATOR_TEXTURE.get_frame_duration(frame),0.15))
 assert(s.DATA.size()==295 and s.BASE_IDS.size()==59 and 290 in s.BASE_IDS)
 for owner in 2:
  m.round_scores[owner]=0
  m.round_scores[1-owner]=100
  m.hands[owner]=[1,8,2,5]
  for index in 5:
   var id: int=[290,291,292,293,294][index]
   s.slots[owner]=[id]
   s.editions[owner]={}
   s.stats[owner].last="set"
   var result: Dictionary=s.score(m,owner,[1,8,2,5],{"gain":35,"kind":"rainbow"},false,false)
   assert(result.bonus==[12,15,17,20,24][index],"Both seats get the same base/variant trigger")
   assert(result.events[0].id==id)
   assert(s.score(m,owner,[1,8,2,5],{"gain":35,"kind":"rainbow"},true,false).bonus==0)
   assert(s.score(m,owner,[0,8,2,5],{"gain":35,"kind":"rainbow"},false,false).bonus==0)
   assert(s.score(m,owner,[0,1,2,5],{"gain":35,"kind":"rainbow"},false,false).bonus==0)
  s.slots[owner]=[290]
  s.editions[owner]={290:2}
  assert(s.score(m,owner,[1,8,2,5],{"gain":35,"kind":"rainbow"},false,false).bonus==16)
  s.editions[owner]={}
  s.slots[owner]=[290,12]
  assert(s.score(m,owner,[1,8,2,5],{"gain":35,"kind":"rainbow"},false,false).bonus==24,"Mime can copy its fixed bonus")
  s.slots[owner]=[290]
  var valuation: float=preload("res://scripts/cpu_build.gd").value(m,owner)
  assert(valuation>0,"CPU build evaluation sees the bonus")
  var actual: Dictionary=m.evaluate(owner,[0,1,2,3],-1)
  assert(not actual.is_empty() and actual.support_bonus==12,"Normal evaluation and God advice share the scoring rule")
 print("PASS: Terminator base/4 variants, both owners, new combos only, both damage types required, Golden, Mime, CPU valuation and normal preview")
 quit()
