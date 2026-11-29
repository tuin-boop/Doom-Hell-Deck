extends Node2D
const Timing = preload("res://scripts/hammer_timing.gd")
const DRAW_SIZE := Vector2(400,400)
const STRIKING_FACE := Vector3(-0.89,0.85,0)
const GRIP_POINT := Vector3(0,-1.1,0)
const READY_POSE := Vector3(0,-1.12,0.55)
const RAISED_POSE := Vector3(0,-1.12,-0.95)
const IMPACT_POSE := Vector3(0,-1.12,0)
var game
var view: SubViewport
var rig: Node3D
var body: Node3D
var camera: Camera3D
var elapsed := 99.0
var strike := Vector2.ZERO
func material(color: Color,metal := 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.metallic = metal
	result.roughness = 0.35 if metal>0 else 0.7
	return result
func box(size: Vector3,pos: Vector3,color: Color,metal := 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material(color,metal)
	part.position = pos
	body.add_child(part)
func cylinder(radius: float,height: float,pos: Vector3,color: Color,sideways := false) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = pos
	part.material_override = material(color,0.55)
	if sideways: part.rotation.z = PI/2
	body.add_child(part)
func _ready() -> void:
	z_index = 90
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	view = SubViewport.new()
	view.size = Vector2i(256,256)
	view.transparent_bg = true
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(view)
	rig = Node3D.new()
	view.add_child(rig)
	body = Node3D.new()
	body.position = -GRIP_POINT
	rig.add_child(body)
	# Solid, lit 3D geometry inspired by the supplied silver, purple and red hammer.
	box(Vector3(1.45,0.72,0.75),Vector3(0,0.85,0),Color("818b9d"),0.8)
	box(Vector3(0.48,0.78,0.8),Vector3(0,0.85,0),Color("67469b"),0.4)
	for side in [-1,1]:
		box(Vector3(0.13,0.87,0.88),Vector3(side*0.53,0.85,0),Color("bcc4d6"),0.8)
		cylinder(0.46,0.18,Vector3(side*0.8,0.85,0),Color("b2bbcc"),true)
	cylinder(0.12,1.9,Vector3(0,-0.35,0),Color("734229"))
	for wrap in 7:
		cylinder(0.15,0.15,Vector3(0,-0.06-wrap*0.17,0),Color("b22e42") if wrap%2==0 else Color("67263c"))
	cylinder(0.19,0.2,Vector3(0,-1.35,0),Color("e4a347"))
	cylinder(0.16,0.12,Vector3(0,-1.5,0),Color("a2afc0"))
	camera = Camera3D.new()
	view.add_child(camera)
	camera.position = Vector3(0,0,7)
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 46
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-30,-35,0)
	light.light_energy = 2.2
	view.add_child(light)
	var fill := WorldEnvironment.new()
	fill.environment = Environment.new()
	fill.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	fill.environment.ambient_light_color = Color.WHITE
	fill.environment.ambient_light_energy = 0.6
	view.add_child(fill)
func _process(_delta: float) -> void:
	var m = game.hell_meld
	elapsed = m.break_age
	visible = game.modal=="hell_meld" and elapsed<Timing.DURATION
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if visible else SubViewport.UPDATE_DISABLED
	if not visible: return
	strike = m.CENTER.get_center()
	# The arm raises the grip while the hammer pivots at that grip:
	# hold upright, draw the head back, swing forward, then recoil.
	var arm_lift := 0.0
	if elapsed<Timing.READY_HOLD:
		rig.rotation = READY_POSE
	elif elapsed<Timing.BACKSWING_END:
		var lift := smoothstep(Timing.READY_HOLD,Timing.BACKSWING_END,elapsed)
		rig.rotation = READY_POSE.lerp(RAISED_POSE,lift)
		arm_lift = 110*lift
	elif elapsed<Timing.WINDUP:
		rig.rotation = RAISED_POSE
		arm_lift = 110
	elif elapsed<Timing.HIT_AT:
		var swing := clampf((elapsed-Timing.WINDUP)/(Timing.HIT_AT-Timing.WINDUP),0,1)
		var drop := swing*swing
		rig.rotation = RAISED_POSE.lerp(IMPACT_POSE,drop)
		arm_lift = 110*(1-drop)
	elif elapsed<Timing.CLEAR_AT:
		rig.rotation = IMPACT_POSE
	else:
		var recoil := smoothstep(Timing.CLEAR_AT,Timing.DURATION,elapsed)
		rig.rotation = IMPACT_POSE.lerp(Vector3(0,-1.12,-0.25),recoil)
		arm_lift = 40*recoil
	# Calibrate the grip against the final metal-face contact pose. The arm
	# lift moves that grip; the head follows its 3D pivot, never a screen lerp.
	var final_face: Vector3 = Basis.from_euler(IMPACT_POSE)*(STRIKING_FACE-GRIP_POINT)
	position = strike-projected_offset(final_face)+Vector2(0,-arm_lift)
	queue_redraw()
func projected_offset(point: Vector3) -> Vector2:
	return (camera.unproject_position(point)-Vector2(view.size)/2)*DRAW_SIZE/Vector2(view.size)
func striking_face_offset() -> Vector2:
	return projected_offset(body.to_global(STRIKING_FACE))
func striking_face_screen_position() -> Vector2:
	return position+striking_face_offset()
func grip_screen_position() -> Vector2:
	return position+projected_offset(rig.to_global(Vector3.ZERO))
func head_center_screen_position() -> Vector2:
	return position+projected_offset(body.to_global(Vector3(0,0.85,0)))
func _draw() -> void:
	if not visible: return
	var fade_start: float = Timing.CLEAR_AT+0.25
	var fade := 1-clampf((elapsed-fade_start)/(Timing.DURATION-fade_start),0,1)
	if elapsed>=Timing.HIT_AT:
		var pulse := clampf((elapsed-Timing.HIT_AT)/0.5,0,1)
		var local: Vector2 = strike-position
		var flash := maxf(0,1-(elapsed-Timing.HIT_AT)/0.14)
		draw_circle(local,16+flash*38,Color(1,0.9,0.65,flash*0.7))
		draw_set_transform(local,0,Vector2(1,0.42))
		draw_arc(Vector2.ZERO,25+pulse*170,0,TAU,48,Color(1,0.72,0.25,(1-pulse)*0.85),4)
		draw_arc(Vector2.ZERO,15+pulse*115,0,TAU,40,Color(1,0.92,0.6,(1-pulse)*0.65),2)
		draw_set_transform(Vector2.ZERO)
		for i in 8:
			var direction := Vector2.from_angle(i*TAU/8+0.17)
			var crack := PackedVector2Array([local])
			for step in range(1,5):
				var point := local+direction*step*27+direction.orthogonal()*(8 if (step+i)%2 else -8)
				crack.append(point)
			draw_polyline(crack,Color(1,0.64,0.28,maxf(0,1-pulse*1.5)*0.8),2)
		for i in 16:
			var direction := Vector2.from_angle(i*TAU/16+0.1)
			var point := local+direction*(20+pulse*(105+(i%4)*20))+Vector2(0,pulse*pulse*55)
			draw_line(point-direction*9*(1-pulse),point,Color(1,0.85,0.45,1-pulse),3)
			draw_rect(Rect2(point-Vector2.ONE*2,Vector2.ONE*4),Color(1,0.95,0.7,1-pulse))
	draw_texture_rect(view.get_texture(),Rect2(-DRAW_SIZE/2,DRAW_SIZE),false,Color(1,1,1,fade))
