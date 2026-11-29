extends RefCounted
static func has_play(m, owner: int) -> bool:
	var key: int = hash([m.hands[owner],m.melds,m.support.slots[owner],m.run.stage])
	if m.final_play_cache.has(owner) and m.final_play_cache[owner].key==key: return m.final_play_cache[owner].legal
	var indices := find_play(m,owner,[],0)
	var legal := not indices.is_empty()
	m.final_play_cache[owner] = {"key":key,"legal":legal,"indices":indices}
	return legal
static func first_move(m, owner: int) -> Array:
	has_play(m,owner)
	return m.final_play_cache[owner].indices.duplicate()
static func find_play(m, owner: int, chosen: Array, first: int) -> Array:
	if not chosen.is_empty() and not m.evaluate(owner,chosen).is_empty(): return chosen.duplicate()
	var seen := {}
	for i in range(first,m.hands[owner].size()):
		var id: int = m.hands[owner][i]
		if seen.has(id): continue
		seen[id] = true
		var found := find_play(m,owner,chosen+[i],i+1)
		if not found.is_empty(): return found
	return []
static func label(m, owner: int) -> String:
	if m.turns[owner]!=9: return "DRAW / PASS"
	if not m.last_draw_used[owner]: return "LAST DRAW"
	return "FINISH TURN"
static func can_press(m, owner: int) -> bool:
	return m.turns[owner]!=9 or not m.last_draw_used[owner] or m.draw_flights.is_empty()
static func help(m, owner: int) -> String:
	if m.turns[owner]!=9: return "Draw at least one card, refill to three if low, clear the table and pass."
	if not m.last_draw_used[owner]: return "Your final turn: draw once and clear the table WITHOUT ending your turn. Then play one final combo. Remaining discards still work."
	return "Last Draw used. Play your final combo, use a remaining discard, or choose Finish Turn. Select cards and right-click if you want to check them."
