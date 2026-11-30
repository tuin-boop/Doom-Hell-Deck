extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g=load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m=g.hell_meld
	m.profile.path="user://chip-rounds-profile.cfg"
	m.run.path="user://chip-rounds-run.cfg"
	var earnings: Array=[0,0]
	var capped: Array=[0,0]
	var total_ticks:=0
	for trial in 100:
		m.start(g)
		m.run.enabled=false
		m.random.seed=100000+trial
		m.next_round()
		m.support.slots=[[2,3],[2,3]]
		m.support.pending=false
		m.round_intro=false
		m.progression.enabled=true
		m.progression.active=false
		m.progression.credits=[5,5]
		m.progression.combo_chips=[0,0]
		m.autoplay.enabled=true
		m.side=trial%2
		var ticks:=0
		while not m.round_over and ticks<1500:
			m.tick(g,0.4)
			ticks+=1
		assert(m.round_over and m.turns==[10,10],"Stalled round: %d" % trial)
		total_ticks+=ticks
		for owner in 2:
			assert(m.progression.combo_chips[owner]>=0 and m.progression.combo_chips[owner]<=5)
			assert(m.progression.credits[owner]==5+m.progression.combo_chips[owner],"Currency must equal allowance plus earned chips")
			earnings[owner]+=m.progression.combo_chips[owner]
			if m.progression.combo_chips[owner]==5: capped[owner]+=1
		if (trial+1)%25==0: print("Chip audit: ",trial+1,"/100 rounds")
	print("PASS: 100 animated AI-vs-AI rounds, 2,000 equal turns, no stalls, no chip overflows; earnings=",earnings," capped rounds=",capped," ticks=",total_ticks)
	quit()
