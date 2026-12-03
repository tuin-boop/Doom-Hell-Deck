extends SceneTree
const Meld=preload("res://scripts/hell_meld.gd")
const Roster=preload("res://scripts/monster_families.gd")
func _initialize() -> void:
	var m=Meld.new()
	m.next_round()
	m.support.pending=false
	m.support.slots=[[],[]]
	m.progression.active=false
	m.modifier=-1
	m.relic=-1
	m.boss=-1
	m.passive_joker=[-1,-1]
	m.enhancements.clear()
	var cards: Array=[6,7,6,16,6,16,16]
	for owner in 2:
		m.side=owner
		m.melds=[]
		m.hands[owner]=cards.duplicate()
		var combo=m.evaluate(owner,range(cards.size()))
		assert(combo.name=="FEYBOUND PACT REINFORCED" and combo.points==95)
		assert(m.evaluate(owner,m.best_move(owner).indices).name==combo.name)
		var caption=m.combo_caption(combo)
		assert(caption.label=="NAMED TEAM")
		assert(caption.recipe=="Recipe: Owlbear + Satyr + Orc")
		assert(caption.detail.contains("4 extra copies of these team members"))
	assert(Meld.pattern([6,16,7]).name=="FEYBOUND PACT" and Meld.pattern([6,16,7]).points==35)
	assert(not Meld.pattern([6,16,7,0]).get("name","").begins_with("FEYBOUND PACT"))
	var flush=Meld.pattern([6,6,6,16,16,16])
	flush.ids=[6,6,6,16,16,16]
	var family=m.combo_caption(flush)
	assert(family.label=="FAMILY COMBO" and family.recipe=="Families: 6× Feywild")
	assert(m.combo_caption({"name":"HEAVY ESCORT","kind":"team","ids":[8,0,7]}).recipe.contains("rank 6+"))
	assert(Roster.migrate_combo("WILD ALLIANCE REINFORCED")=="FEYBOUND PACT REINFORCED")
	assert(Roster.migrate_combo("HELL ROYALTY")=="FEYBOUND PACT")
	var pages=m.guide_pages()
	assert(pages.any(func(p):return p.title=="FEYBOUND PACT"))
	assert(not str(pages).contains("WILD ALLIANCE"))
	var quiz=preload("res://scripts/learning_menu.gd").new()
	quiz.sandbox=m
	quiz.build_bank()
	assert(quiz.recipe_for("FEYBOUND PACT").contains("families do not have to match"))
	print("PASS: screenshot recipe and 95 points, both seats/AI/God scoring, exact recipe and reinforcement captions, family/rank distinction, guide/quiz and old-name migration")
	quit()
