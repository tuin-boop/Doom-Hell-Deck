extends SceneTree
const Meld=preload("res://scripts/hell_meld.gd")
func _initialize()->void:
 assert(Meld.pattern([1,15,0]).name=="FIRING LINE")
 assert(Meld.pattern([1,15,0]).points==25)
 assert(Meld.pattern([1,3,0,7]).name=="DOUBLE CROSSFIRE")
 assert(Meld.pattern([1,3,0,7]).points==40)
 assert(Meld.pattern([18,20,6,16,8,17]).name=="TRIPLE CROSSFIRE")
 assert(Meld.pattern([1,2]).name=="COVERING FIRE")
 var m=Meld.new()
 m.run.enabled=true
 m.run.stage=2
 assert(m.card_pattern(0,[1,3,0,7],"").name=="DOUBLE CROSSFIRE")
 assert(m.card_pattern(0,[1,3,0,7],"").points==45)
 var pages=m.guide_pages()
 for title in ["FIRING LINE","DOUBLE CROSSFIRE","TRIPLE CROSSFIRE","COVERING FIRE"]:
  assert(pages.any(func(page):return page.title==title))
 var old: Dictionary={"melds":[{"name":"BALANCED CROSSFIRE","points":40}],"last_play":{"name":"CROSSFIRE"},"discovered":{"CROSSFIRE":true,"TRIPLE CROSSFIRE":true}}
 m.run.restore(m,old,["melds","last_play","discovered"])
 assert(m.melds[0].name=="DOUBLE CROSSFIRE" and m.melds[0].points==40)
 assert(m.last_play.name=="FIRING LINE" and m.discovered.has("FIRING LINE") and m.discovered.has("TRIPLE CROSSFIRE"))
 print("PASS: Firing Line/Double Crossfire, unchanged Covering Fire/Triple Crossfire, points, stage bonus, guide and nested old-save names/discovery migration")
 quit()
