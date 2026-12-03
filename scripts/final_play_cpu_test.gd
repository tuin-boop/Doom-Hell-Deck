extends SceneTree
func _initialize() -> void: run.call_deferred()
func setup(m) -> void:
	m.next_round()
	m.support.pending = false
	m.support.slots = [[],[]]
	m.progression.active = false
	m.round_intro = false
	m.draw_flights.clear()
	m.banner_age = 99
	m.side = 1
	m.turns = [10,9]
	m.final_turn_seen[1] = true
	m.boss = -1
	m.modifier = -1
	m.relic = -1
	m.passive_joker = [-1,-1]
	m.cpu_wait = 0
func run() -> void:
	var g = load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m = g.hell_meld
	m.start(g)
	g.modal = "hell_meld"
	setup(m)
	m.hands[1] = [0]
	m.stock = [0,8]
	m.melds = [{"ids":[0,1,2,5,8],"kind":"rainbow","name":"GRAND ALLIANCE","points":65}]
	m.tick(g,0.01)
	assert(m.last_draw_used[1] and m.turns[1]==9 and not m.round_over and m.melds.is_empty())
	m.draw_flights.clear()
	m.tick(g,1.2)
	assert(m.round_over and m.turns[1]==10 and not m.announcement.is_empty())
	setup(m)
	m.hands[1] = [8]
	m.stock.clear()
	m.discard_uses[1] = 2
	m.tick(g,0.01)
	assert(m.last_draw_used[1] and not m.round_over)
	m.tick(g,1.2)
	assert(m.round_over and m.turns[1]==10 and "Final turn finished" in m.message)
	setup(m)
	m.last_draw_used[1] = true
	m.hands[1] = [1,8,7]
	m.stock = [1,1]
	m.tick(g,0.01)
	assert(m.discard_uses[1]==1 and m.turns[1]==9 and not m.round_over)
	m.draw_flights.clear()
	m.tick(g,1.2)
	assert(m.round_over and not m.announcement.is_empty() and not m.melds.is_empty())
	m.run.enabled = false
	print("PASS: live CPU final-turn controller uses Last Draw, plays its combo, uses remaining discards, and finishes safely when the deck cannot help")
	quit()
