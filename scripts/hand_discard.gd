extends RefCounted
const LIMIT := 2
static func issue(m, owner: int, indices: Array) -> String:
	if m.side!=owner or m.round_over: return "Wait for your turn."
	if m.specials.active() or m.progression.active or m.progression.recap_open or m.profile.open or m.support.pending or m.support.library or m.guide or m.power_panel or m.round_intro: return "Return to the table first."
	if m.discard_uses[owner]>=LIMIT: return "No discards left this round."
	if m.dragging or m.sort_age<0.75 or not m.draw_flights.is_empty() or m.banner_age<m.reveal_duration(): return "Wait for the cards to settle."
	if indices.is_empty(): return "Select the cards you want to replace."
	var seen := {}
	for index in indices:
		if not index is int or index<0 or index>=m.hands[owner].size() or seen.has(index): return "Select cards currently in your hand."
		seen[index] = true
		if m.Traits.is_negative(m.hands[owner][index]): return "Negative cards cannot be discarded. Deselect Cursed, Leech-marked or Jinxed cards to discard other cards."
	if m.draw_pile(owner).size()<indices.size(): return "Only %d cards left in the deck. Select %d or fewer so every card can be replaced." % [m.draw_pile(owner).size(),m.draw_pile(owner).size()]
	return ""
static func perform(m, owner: int, indices: Array) -> bool:
	var reason := issue(m,owner,indices)
	if not reason.is_empty():
		if owner==0: m.message = reason
		return false
	var ordered := indices.duplicate()
	ordered.sort()
	for i in ordered.size():
		var slot: int = ordered[i]
		var id: int = m.hands[owner][slot]
		m.discarded.append(id)
		m.clearing.append({"id":id,"from":m.sorted_card_center(slot) if owner==0 else m.cpu_card(slot),"age":-i*0.06})
	ordered.reverse()
	for slot in ordered:
		m.ExtraPowers.remove(m,owner,slot)
		m.hands[owner].remove_at(slot)
	m.discard_uses[owner] += 1
	m.cancel_drag()
	m.selected.clear()
	m.play_warning.clear()
	m.sort_origins.clear()
	m.sort_age = 1.0
	m.lifts.clear()
	for i in indices.size():
		var slot: int = m.hands[owner].size()
		m.hands[owner].append(m.draw_pile(owner).pop_back())
		m.specials.dealt(m,owner,m.hands[owner][-1])
		m.overcharge_cards[owner].append(false)
		m.draw_flights.append({"owner":owner,"slot":slot,"id":m.hands[owner][-1],"age":-i*0.12})
		m.cue("BL_card1" if m.audio_random.randi_range(0,1)==0 else "BL_card3",0.70+i*0.12,1.0)
	m.cue("BL_cardSlide1",0.0,0.0)
	m.hint_signature = ""
	m.message = ("You" if owner==0 else "CPU")+" replaced %d card(s). %d discards left. Same turn; table unchanged." % [indices.size(),LIMIT-m.discard_uses[owner]]
	return true
static func cpu_choice(m,owner:=1) -> Array:
	if m.discard_uses[owner]>=LIMIT or m.draw_pile(owner).is_empty() or m.hands[owner].is_empty(): return []
	# A five-type table cannot be extended by a hand smaller than five.
	if not m.melds.is_empty() and m.melds[0].kind=="rainbow" and m.melds[0].ids.size()>=5 and m.hands[owner].size()<5: return []
	var identities: Array = m.base_ids(m.hands[owner])
	var choices: Array = []
	for i in identities.size():
		if identities[i]==m.JOKER: continue
		if m.Traits.is_negative(m.hands[owner][i]): continue
		var keep: int = identities.count(identities[i])*20
		var mark: int = m.Traits.kind(m.hands[owner][i])
		if mark in [0,1,2] or m.specials.is_card(m.hands[owner][i]): keep += 15
		choices.append({"index":i,"keep":keep})
	choices.sort_custom(func(a,b): return a.keep<b.keep if a.keep!=b.keep else a.index<b.index)
	var result: Array = []
	for i in mini(2,mini(choices.size(),m.draw_pile(owner).size())): result.append(choices[i].index)
	return result
