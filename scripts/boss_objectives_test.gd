extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
func fresh(boss: int):
	var m = Meld.new()
	m.next_round()
	m.boss = boss
	m.support.pending = false
	m.support.slots = [[],[]]
	m.progression.enabled = false
	m.modifier = -1
	m.relic = -1
	m.passive_joker = [-1,-1]
	m.enhancements.clear()
	return m
func _initialize() -> void:
	for owner in 2:
		var overlap=fresh(2)
		overlap.hands[owner]=[19,19,19]
		overlap.side=owner
		overlap.melds.clear()
		var combo: Dictionary=overlap.evaluate(owner,[0,1,2])
		assert(combo.kind=="set" and combo.points==30 and combo.boss_families.has("set") and combo.boss_families.has("type"),"Three Arachnotrons score as a Set and satisfy both Set and Flush goals")
		assert(overlap.boss_progress[owner].is_empty(),"Preview never completes goals")
		var score_before: int=overlap.scores[owner]
		assert(overlap.play(owner,[0,1,2],-1))
		assert(overlap.boss_progress[owner].get("set",false) and overlap.boss_progress[owner].get("type",false))
		assert(overlap.scores[owner]-score_before==combo.gain,"Award score once, never Set plus Flush base")
		var gate=fresh(1)
		gate.hands[owner]=[19,19,19]
		gate.side=owner
		gate.cheat_hints=owner==0
		var move: Dictionary=gate.best_move(owner)
		assert(move.indices.size()==3,"CPU and God find the triple that completes the Type objective")
		if owner==0: assert(move.plan.boss_goal and "TYPE COMBO" in move.plan.reason)
		var wild=fresh(0)
		wild.hands[owner]=[0,2,-1]
		var resolved: Dictionary=wild.evaluate(owner,[0,1,2])
		assert(resolved.kind=="team" and not resolved.boss_families.has("run"),"Romero cannot change identity just to collect an extra objective")
	var examples := {"set":[0,0],"run":[1,2,5],"type":[0,7,18],"team":[19,21],"pairs":[0,0,2,2]}
	for boss in 3:
		var m = fresh(boss)
		for owner in 2:
			for family in m.Rules.BOSSES[boss].goals:
				m.melds.clear()
				m.hands[owner] = examples[family].duplicate()
				m.side = owner
				var indices: Array = range(m.hands[owner].size())
				assert(m.evaluate(owner,indices).kind==family)
				assert(not m.boss_progress[owner].get(family,false),"Previews must not finish an objective")
				assert(m.play(owner,indices,-1))
				assert(m.boss_progress[owner].get(family,false))
			assert(m.Challenge.complete(m,owner))
		m.round_scores = [101,100]
		m.scores = [501,600]
		m.Challenge.settle(m)
		assert(m.round_scores==[101,100] and m.boss_losses==[0,0])
		var failed = fresh(boss)
		failed.round_scores = [101,100]
		failed.scores = [501,600]
		failed.boss_progress[0][failed.Rules.BOSSES[boss].goals[0]] = true
		failed.Challenge.settle(failed)
		var expected_loss := 15 if boss<2 else 20
		assert(failed.round_scores==[101-expected_loss,70] and failed.scores==[501-expected_loss,570])
		failed.Challenge.settle(failed)
		assert(failed.round_scores==[101-expected_loss,70],"Never deduct twice")
		failed.next_round()
		assert(failed.boss_progress==[{},{}] and not failed.boss_settled)
	var flip = fresh(0)
	flip.round_scores = [120,100]
	flip.scores = [120,100]
	flip.boss_progress[1] = {"set":true,"run":true}
	flip.turns = [9,10]
	flip.end_action(0)
	assert(flip.result_winner==1 and flip.round_scores==[84,100])
	assert(flip.scores==[84,130],"Settle before deciding the winner and adding the win bonus")
	flip.finish_round(0,"again")
	assert(flip.scores==[84,130])
	for owner in 2:
		var extension = fresh(0)
		extension.side = owner
		extension.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
		extension.hands[owner] = [0]
		assert(extension.play(owner,[0],0))
		assert(not extension.boss_progress[owner].get("set",false) and extension.boss_fx.is_empty())
		assert(extension.round_scores[owner]==10,"Extensions still score their half base points")
		var converted = fresh(2)
		converted.side = owner
		converted.melds = [{"ids":[0,0],"kind":"set","name":"IMP MISCHIEF","points":10}]
		converted.hands[owner] = [2,2]
		assert(converted.play(owner,[0,1],0) and converted.melds[0].kind=="pairs")
		assert(not converted.boss_progress[owner].get("pairs",false),"Changing a Set to Armies by extension still must not count")
	var cpu = fresh(0)
	cpu.boss_progress[1].set = true
	cpu.hands[1] = [0,0,0,1,2,5]
	assert(cpu.evaluate(1,cpu.best_move(1).indices).kind=="run","CPU pursues its missing objective")
	var zero = fresh(0)
	zero.round_scores = [-5,0]
	zero.Challenge.settle(zero)
	assert(zero.boss_losses==[0,0])
	for boss in 3:
		var goals: Array = Meld.Rules.BOSSES[boss].goals
		for count in range(goals.size()+1):
			var partial = fresh(boss)
			partial.round_scores = [100,100]
			partial.scores = [100,100]
			for i in count: partial.boss_progress[0][goals[i]] = true
			partial.Challenge.settle(partial)
			assert(partial.round_scores[0]==100-int(30*(goals.size()-count)/goals.size()))
	var two_of_three = fresh(2)
	two_of_three.round_scores = [100,100]
	two_of_three.scores = [100,100]
	two_of_three.boss_progress[0] = {"set":true,"pairs":true}
	two_of_three.Challenge.settle(two_of_three)
	assert(two_of_three.boss_losses[0]==10 and two_of_three.round_scores[0]==90)
	print("PASS: both-player new-combo objectives, extension/conversion exclusion with scoring intact, committed-only progress, proportional settlement, winner reversal, idempotence, reset and CPU goals")
	quit()
