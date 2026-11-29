extends SceneTree
const Meld = preload("res://scripts/hell_meld.gd")
func _initialize() -> void:
	var m = Meld.new()
	var j = m.support
	m.hands = [[1,3,0,0],[1,3,0,0]]
	for owner in 2:
		j.slots[owner] = [2,12]
		var result: Dictionary = j.score(m,owner,[1,3],{"gain":10,"kind":"set"},false)
		assert(result.bonus==16 and result.events[0].amount==8 and result.events[1].amount==8,"Cowboy +8 and Mime +8 example must be true")
		assert(j.score(m,owner,[0,0],{"gain":10,"kind":"set"},false).bonus==0,"No matching Bullet cards means neither Joker gives points")
		assert(j.tooltip_sections(12,owner,0)[-1].text.contains("COWBOY DOOMGUY"))
		j.slots[owner] = [12,2]
		assert(j.score(m,owner,[1,3],{"gain":10,"kind":"set"},false).bonus==8)
		assert("first in your row" in j.tooltip_sections(12,owner,0)[-1].text)
		j.slots[owner] = [3,12]
		assert(j.score(m,owner,[1,3],{"gain":10,"kind":"set"},false).bonus==5,"Mime must not copy Lucky Imp's preview or roll")
		assert("gives +0" in j.tooltip_sections(12,owner,0)[-1].text)
		j.slots[owner] = [2,104]
		var sections: Array = j.tooltip_sections(104,owner,0)
		assert(sections[0].text==j.DATA[12][2] and "VARIANT" in sections[1].text)
		assert("COWBOY DOOMGUY" in sections[-1].text)
	print("PASS: Mime's +8 example, zero bonus, first-slot warning, Lucky Imp exclusion, both owners and variant help")
	quit()
