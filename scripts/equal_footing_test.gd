extends SceneTree
const Meld=preload("res://scripts/hell_meld.gd")
func _initialize() -> void:
 for ids in [[20,7,19,17],[17,19,7,20]]:
  var combo: Dictionary=Meld.pattern(ids)
  assert(combo.name=="EQUAL FOOTING" and combo.kind=="set" and combo.points==30)
 assert(Meld.pattern([20,7,19]).is_empty())
 assert(Meld.pattern([20,7,19,19]).is_empty())
 assert(Meld.pattern([20,7,19,16],"set").is_empty())
 assert(Meld.pattern([20,7,19,17,6]).points==45)
 assert(Meld.pattern([2,2,2,2]).points==60)
 assert(Meld.pattern([-1,7,19,17],"set").name=="EQUAL FOOTING")
 for owner in 2:
  var m=Meld.new()
  m.next_round()
  m.support.pending=false
  m.support.slots=[[],[]]
  m.modifier=-1
  m.relic=-1
  m.boss=-1
  m.passive_joker=[-1,-1]
  m.enhancements.clear()
  m.side=owner
  m.hands[owner]=[20,7,19,17]
  var rng: int=m.random.state
  var preview: Dictionary=m.evaluate(owner,[0,1,2,3])
  assert(preview.points==30 and preview.base_gain==30 and m.random.state==rng)
  var best: Dictionary=m.best_move(owner)
  assert(best.indices.size()==4 and m.evaluate(owner,best.indices).name=="EQUAL FOOTING")
  m.boss=0
  assert(m.play(owner,[0,1,2,3],0))
  assert(m.boss_progress[owner].get("set",false))
  m.boss_progress=[{},{}]
  m.side=owner
  m.hands[owner]=[6]
  var extended: Dictionary=m.evaluate(owner,[0])
  assert(extended.points==45 and extended.base_gain==7)
  assert(m.play(owner,[0],0) and m.boss_progress[owner].is_empty())
 var pages=Meld.new().guide_pages().filter(func(page):return page.title=="EQUAL FOOTING")
 assert(pages.size()==1 and pages[0].family=="set" and pages[0].ids.size()==4)
 print("PASS: Equal Footing ranks, distinct requirement, 3-card rejection, Wild, 30/45 base, stronger identical sets, both owners, CPU/God search, pure previews, boss and extension rules, guide")
 quit()



