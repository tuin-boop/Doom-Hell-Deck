extends RefCounted
# Self-contained integer tokens survive existing hand/stock/table/save pipelines.
# Ordinary cards and Romero retain their original IDs. A mark changes one copy.
const OFFSET := 32768
const NAMES := ["GOLDEN", "AMETHYST", "PRISMATIC", "CURSED", "LEECH-MARKED"]
const COLORS := [Color("ffda65"), Color("c38aff"), Color("83f8f3"), Color("ad73d5"), Color("ff687e")]
const HELP := [
	"+4 points when this card is played.",
	"+8 points when this card starts a new combo. No bonus on extensions.",
	"Can match another damage type to complete a Flush (3+ cards). Its monster and printed rank stay the same. The Flush type locks on the table.",
	"Loses half this card's equal share of the base points earned by this play, rounded up. Other cards and Joker bonuses stay intact. Cannot be discarded.",
	"Your opponent gains 4 points when you play this card. Your own score is unchanged. Cannot be discarded."
]

static func make_card(monster: int, mark: int, serial: int) -> int:
	assert(monster>=0 and monster<32 and mark>=0 and mark<NAMES.size())
	return OFFSET+(serial*8+mark)*32+monster

static func base(id: int) -> int:
	return (id-16777216)%32 if id>=16777216 else ((id-OFFSET)%32 if id>=OFFSET else id)

static func kind(id: int) -> int:
	return int((id-OFFSET)/32)%8 if id>=OFFSET and id<16777216 else -1

static func is_negative(id: int) -> bool:
	return kind(id) in [3,4] or (id>=16777216 and int((id-16777216)/32)%32==29)

static func bases(ids: Array) -> Array:
	return ids.map(func(id): return base(id))

static func seed_deck(deck: Array, rng: RandomNumberGenerator) -> void:
	# Three or four of 69 cards, never stage-scaled into a deck full of traits.
	var positions: Array = []
	for i in deck.size():
		if deck[i]>=0 and deck[i]<OFFSET: positions.append(i)
	for serial in mini(positions.size(),rng.randi_range(3,4)):
		var slot: int = positions.pop_at(rng.randi_range(0,positions.size()-1))
		var roll := rng.randi_range(0,99)
		var mark := 0 if roll<30 else (1 if roll<60 else (2 if roll<85 else (3 if roll<93 else 4)))
		deck[slot] = make_card(deck[slot],mark,serial)

static func score(ids: Array, base_gain: int, extension: bool) -> Dictionary:
	var bonus := 0
	var curse_count := 0
	var rival := 0
	for id in ids:
		match kind(id):
			0: bonus += 4
			1: bonus += 0 if extension else 8
			3: curse_count += 1
			4: rival += 4
	var loss := mini(base_gain,ceili(base_gain*0.5/maxi(1,ids.size()))*curse_count)
	return {"bonus":bonus,"loss":loss,"rival":rival}

static func draw(g, id: int, rect: Rect2, time: float) -> void:
	var mark := kind(id)
	if mark<0: return
	var tint: Color = COLORS[mark]
	var area := rect.grow(-5)
	g.draw_rect(area,Color(tint,0.10 if mark!=3 else 0.18))
	# Flowing ribbons stay inside the frame; portrait and labels draw above them.
	for ribbon in 7:
		var polygon := PackedVector2Array()
		for edge in 2:
			for step in 25:
				var u: float = (step if edge==0 else 24-step)/24.0
				var wave := sin(u*TAU+time*0.8+ribbon*1.7)*0.055+sin(u*11-time*0.6+ribbon)*0.025
				var v := clampf(ribbon/7.0+wave+edge*0.075,0,1)
				polygon.append(area.position+Vector2(u*area.size.x,v*area.size.y))
		var ink := Color.from_hsv(fposmod(time*0.09+ribbon/7.0,1),0.65,1) if mark==2 else tint
		g.draw_colored_polygon(polygon,Color(ink,0.16 if mark!=3 else 0.23))
	if mark in [0,1,2]:
		for spark in 9:
			var u := fposmod(spark*0.618+sin(time*0.3+spark)*0.035,1)
			var v := fposmod(spark*0.37-time*0.055,1)
			var point := area.position+Vector2(u,v)*area.size
			var glow := pow(maxf(0,sin(time*2.1+spark*2.7)),5)
			g.draw_line(point-Vector2(3,0),point+Vector2(3,0),Color(tint,glow),1)
			g.draw_line(point-Vector2(0,3),point+Vector2(0,3),Color(tint,glow),1)
	elif mark==4:
		for vein in 4:
			var line := PackedVector2Array()
			for step in 17:
				var v := step/16.0
				line.append(area.position+Vector2(clampf(vein/4.0+0.12+sin(v*17+vein+time*0.6)*0.045,0,1)*area.size.x,v*area.size.y))
			g.draw_polyline(line,Color(tint,0.35+sin(time*2)*0.12),1.5)
	g.draw_rect(rect.grow(-2),tint,false,2)
