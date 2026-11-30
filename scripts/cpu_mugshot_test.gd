extends SceneTree
const Mugshot = preload("res://scripts/cpu_mugshot.gd")
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var g=load("res://scripts/main.gd").new()
	root.add_child(g)
	g.set_process(false)
	AudioServer.set_bus_mute(0,true)
	var m=g.hell_meld
	m.run.path="user://cpu-mugshot-test.cfg"
	m.start(g)
	m.support.pending=false
	m.progression.active=false
	m.round_intro=false
	m.round_over=false
	m.guide=false
	var rng: int=m.random.state
	var seen: Dictionary={}
	var portraits_seen: Dictionary={}
	m.cpu_mugshot.cosmetic_rng.seed=5027
	for i in 300:
		var previous: String=m.cpu_name
		m.cpu_mugshot.new_identity(m)
		assert(m.cpu_name.length()<=5)
		if m.cpu_portrait=="baron":
			assert(m.cpu_name!=previous)
			seen[m.cpu_name]=true
		elif m.cpu_portrait=="tuin": assert(m.cpu_name=="TUIN" and Mugshot.display_name(m)=="TUIN")
		else: assert(m.cpu_name=="IMP" and Mugshot.display_name(m)=="IMP")
		assert(Mugshot.PORTRAITS.has(m.cpu_portrait))
		portraits_seen[m.cpu_portrait]=true
	assert(seen.size()==10 and portraits_seen.size()==3 and m.random.state==rng,"All three opponents and all Baron names appear without consuming card/gameplay RNG")
	var looks: Dictionary={}
	for i in 30:
		m.cpu_mugshot.frame=0
		m.cpu_mugshot.timer=0
		m.cpu_mugshot.tick(m,0.01)
		assert(m.cpu_mugshot.frame in [1,2])
		looks[m.cpu_mugshot.frame]=true
		m.cpu_mugshot.tick(m,2)
		assert(m.cpu_mugshot.frame==0 and m.cpu_mugshot.timer>0)
	assert(looks.size()==2)
	var name: String=m.cpu_name
	var portrait: String=m.cpu_portrait
	m.next_round()
	assert(m.cpu_name==name and m.cpu_portrait==portrait,"Rounds preserve the opponent")
	m.run.save_run(m)
	m.cpu_name="OTHER"
	assert(m.run.resume(g,m) and m.cpu_name==name and m.cpu_portrait==portrait,"Resume restores the saved opponent")
	if "--mugshot-capture" in OS.get_cmdline_user_args():
		g.modal="hell_meld"
		m.support.pending=false
		m.progression.active=false
		m.round_intro=false
		m.draw_flights.clear()
		m.banner_age=99
		for identity in Mugshot.PORTRAITS:
			m.cpu_portrait=identity
			m.cpu_name="GORE" if identity=="baron" else identity.to_upper()
			for frame in 3:
				m.cpu_mugshot.frame=frame
				g.queue_redraw()
				for wait_frame in 2:
					await process_frame
					await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://captures/cpu-%s-look-%d.png" % [identity,frame])
	m.run.enabled=false
	for path in [m.run.path,m.run.path+".tmp"]:
		if FileAccess.file_exists(path): DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("PASS: ten short random names, cosmetic RNG isolation, three mugshot frames, occasional glances, round persistence and saved-run identity")
	quit()
