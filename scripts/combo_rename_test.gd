extends SceneTree
const Meld=preload("res://scripts/hell_meld.gd")
func _initialize()->void:
 assert(Meld.pattern([1,15,0]).name=="WARBAND")
 assert(Meld.pattern([1,15,0]).points==25)
 assert(Meld.pattern([1,3,0,7]).name=="TWIN ALLIANCE")
 assert(Meld.pattern([1,3,0,7]).points==40)
 assert(Meld.pattern([18,20,6,16,8,17]).name=="TRIPLE ALLIANCE")
 assert(Meld.pattern([1,2]).is_empty())
 var m=Meld.new()
 m.run.enabled=true
 m.run.stage=2
 assert(m.card_pattern(0,[1,3,0,7],"").name=="TWIN ALLIANCE")
 assert(m.card_pattern(0,[1,3,0,7],"").points==45)
 var pages=m.guide_pages()
 for title in ["WARBAND","TWIN ALLIANCE","TRIPLE ALLIANCE"]:
  assert(pages.any(func(page):return page.title==title))
 assert(not pages.any(func(page):return page.title=="BORDER GUARD"))
 var old: Dictionary={"melds":[{"name":"BALANCED CROSSFIRE","points":40}],"last_play":{"name":"CROSSFIRE"},"discovered":{"CROSSFIRE":true,"TRIPLE ALLIANCE":true}}
 m.run.restore(m,old,["melds","last_play","discovered"])
 assert(m.melds[0].name=="TWIN ALLIANCE" and m.melds[0].points==40)
 assert(m.last_play.name=="WARBAND" and m.discovered.has("WARBAND") and m.discovered.has("TRIPLE ALLIANCE"))
 print("PASS: Warband/Twin Alliance, Triple Alliance rename, removed Border Guard, points, stage bonus, guide and nested old-save names/discovery migration")
 quit()
