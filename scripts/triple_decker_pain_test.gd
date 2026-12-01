extends SceneTree
const Meld=preload("res://scripts/hell_meld.gd")
func _initialize() -> void:
 for ids in [[2,2,20,2],[20,2,2,2],[2,2,2,20]]:
  var result: Dictionary=Meld.pattern(ids)
  assert(result.name=="TRIPLE-DECKER PAIN" and result.kind=="team" and result.points==50)
 assert(Meld.pattern([2,20,2]).name=="PAIN SANDWICH")
 assert(Meld.pattern([2,20,2]).points==35)
 assert(Meld.pattern([2,20,2,2,2]).name=="TRIPLE-DECKER PAIN REINFORCED")
 assert(Meld.pattern([2,20,2,2,2]).points==65)
 assert(Meld.pattern([-1,20,2,2]).name=="TRIPLE-DECKER PAIN")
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
  m.hands[owner]=[2,20,2,2]
  var fresh: Dictionary=m.evaluate(owner,[0,1,2,3])
  assert(fresh.name=="TRIPLE-DECKER PAIN" and fresh.points==50 and fresh.base_gain==50)
  var best: Dictionary=m.best_move(owner)
  assert(best.indices.size()==4 and m.evaluate(owner,best.indices).name=="TRIPLE-DECKER PAIN")
  var old: Dictionary=m.card_pattern(owner,[2,20,2],"")
  old.ids=[2,20,2]
  m.melds=[old]
  m.hands[owner]=[2]
  var extension: Dictionary=m.evaluate(owner,[0])
  assert(extension.name=="TRIPLE-DECKER PAIN" and extension.points==50 and extension.base_gain==7)
  assert(m.play(owner,[0],0))
  assert(m.melds[0].name=="TRIPLE-DECKER PAIN" and m.round_scores[owner]==7)
 var guide=Meld.new().guide_pages()
 var pages=guide.filter(func(page):return page.title=="TRIPLE-DECKER PAIN")
 assert(pages.size()==1 and pages[0].ids.size()==4 and pages[0].family=="team")
 print("PASS: Triple-Decker Pain permutations, Wild, reinforced growth, unchanged Sandwich, both players, CPU/God search, extension preview/commit and Field Guide")
 quit()

