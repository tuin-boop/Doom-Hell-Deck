extends SceneTree
const Suits=preload("res://scripts/card_suits.gd")
func _initialize() -> void:
	assert(Suits.ORDER.size()==5 and Suits.NAMES.size()==5)
	var unique: Array=[]
	for type in Suits.ORDER:
		assert(not unique.has(Suits.NAMES[type]))
		unique.append(Suits.NAMES[type])
		assert(Suits.PIXELS[type].size()==7)
		for row in Suits.PIXELS[type]: assert(row.length()==7)
	var m=load("res://scripts/hell_meld.gd").new()
	m.next_round()
	m.support.pending=false
	m.round_intro=false
	m.progression.active=false
	m.sort_age=1
	m.draw_flights.clear()
	m.hands[0]=[0,1,2,5,8]
	m.selected=[0,3]
	m.overcharge_cards[0]=[true,false,true,false,true]
	m.overcharge_ready[0]=true
	var rng: int=m.random.state
	m.sort_hand("type")
	assert(m.hands[0]==[1,0,8,2,5],"Cards group by Spades, Hearts, Diamonds, Clubs, Stars")
	assert(m.selected==[1,4],"Selection must follow its original cards")
	assert(m.overcharge_cards[0]==[false,true,true,true,false],"Charge must follow each original card")
	assert(m.random.state==rng)
	for id in [0,1,2,5,8]:
		var flush: Dictionary=m.card_pattern(0,[id,id,id],"type")
		assert(not flush.is_empty() and flush.kind=="type" and flush.points==20)
	var hearts: Dictionary=m.card_pattern(0,[0,7,18],"")
	assert(hearts.kind=="type" and hearts.points==20)
	var higher: Dictionary=m.card_pattern(0,[0,0,0],"")
	assert(higher.kind=="set" and higher.points==30)
	var wild: int=m.Traits.make_card(1,2,100)
	var rainbow: Dictionary=m.card_pattern(0,[0,7,wild],"type")
	assert(rainbow.get("prism_type","")=="FIRE")
	assert(m.card_data(wild).type=="BULLET", "Wild matching must not change the printed suit")
	print("PASS: five unique suit aliases, sorting, selection/charge preservation, unchanged RNG, all five Flushes, higher combo priority and Prismatic behavior")
	quit()
