extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g=load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m=g.hell_meld
	var p=m.progression
	p.enabled=true
	for value in range(0,5001):
		var restored:=0
		var digits: Array=m.chip_stacks.counts(value)
		for i in digits.size(): restored+=digits[i]*m.chip_stacks.VALUES[i]
		assert(restored==value)
	for owner in 2:
		p.credits=[0,0]
		p.combo_chips=[0,0]
		assert(p.chip_reward(owner,{"base_gain":9})==0)
		assert(p.chip_reward(owner,{"base_gain":10})==1)
		assert(p.chip_reward(owner,{"base_gain":40})==2)
		assert(p.chip_reward(owner,{"base_gain":75})==3)
		assert(p.credits==[0,0],"Preview must not award chips")
		assert(p.award_chips(owner,{"base_gain":75})==3)
		assert(p.award_chips(owner,{"base_gain":75})==2)
		assert(p.award_chips(owner,{"base_gain":75})==0)
		assert(p.credits[owner]==5 and p.credits[1-owner]==0)
	for owner in 2:
		m.next_round()
		p.enabled=true
		p.active=false
		p.credits=[0,0]
		p.combo_chips=[0,0]
		m.support.pending=false
		m.round_intro=false
		m.hands=[[0,0],[0,0]]
		m.support.slots=[[],[]]
		m.modifier=-1
		m.relic=-1
		m.boss=-1
		m.side=owner
		m.banner_age=99
		var state: int=m.random.state
		var preview: Dictionary=m.evaluate(owner,[0,1])
		assert(preview.chips==1 and p.credits==[0,0])
		assert(m.random.state==state)
		assert(m.play(owner,[0,1],-1))
		assert(p.credits[owner]==1 and p.combo_chips[owner]==1)
		assert(m.announcement.chips==1)
	p.credits=[0,0]
	p.combo_chips=[5,5]
	p.funded_round=0
	m.round_number=1
	p.open_shop(m)
	assert(p.credits[0]==5 and p.combo_chips==[0,0])
	assert(p.credits[1]>=0 and p.credits[1]<=5)
	assert(p.pack_cost(0,0)==5 and p.pack_cost(0,2)==13)
	assert(p.open_pack(m,0,0))
	assert(p.credits[0]==0)
	assert(not p.choose_pack(m,0),"Cannot choose before reveal")
	p.pack_age=5
	assert(p.choose_pack(m,0))
	assert(not p.open_pack(m,0,0),"Cannot buy a pack twice here")
	p.credits=[23,17]
	p.combo_chips=[4,3]
	m.run.enabled=true
	m.run.path="user://chip-economy-save.cfg"
	m.run.save_run(m)
	p.credits=[0,0]
	p.combo_chips=[0,0]
	assert(m.run.resume(g,m))
	assert(p.credits==[23,17] and p.combo_chips==[4,3])
	assert(p.chip_reward(0,{"base_gain":100})==1)
	m.run.enabled=false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.run.path))
	print("PASS: 5,001 denomination balances, symmetric chip tiers/cap, actual player/CPU plays, pure previews, allowance, prices, reveal gating, purchases and saved earnings")
	quit()
