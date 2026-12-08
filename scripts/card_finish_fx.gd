extends Node
const SHADER = preload("res://assets/shaders/card_finish.gdshader")
var finishes: Array[Texture2D] = []
var negative_art := {}
var played_art := {}
var effect_textures := {}
var outlined_art := {}
var smooth_prints := {}
var helmet_art: Texture2D
var animated_art := {}
const HOVER_RENDER_SCALE := 4.0
var hover_viewport: SubViewport
var hover_face
var hover_key := ""
var hover_frame := -1
var hover_mesh := ArrayMesh.new()
var pack_surface: Node
var inspector_surface: Node

func _ready() -> void:
	if DisplayServer.get_name()=="headless": return
	pack_surface=preload("res://scripts/pack_dissolve_surface.gd").new()
	add_child(pack_surface)
	inspector_surface=preload("res://scripts/poker_inspector_surface.gd").new()
	add_child(inspector_surface)
	for kind in 4: finishes.append(make_surface(kind,Vector2i(128,192)))
	for kind in [5,6,8,9,10,11,12]: effect_textures[kind]=make_surface(kind,Vector2i(192,192) if kind>=10 else Vector2i(128,192))

func make_surface(kind: int,size: Vector2i,source: Texture2D=null,smooth_source:=false) -> Texture2D:
	# Shader samplers need the underlying image/animation, not a CanvasTexture wrapper.
	while source is CanvasTexture: source=(source as CanvasTexture).diffuse_texture
	var viewport := SubViewport.new()
	viewport.size=size
	viewport.disable_3d=true
	viewport.transparent_bg=true
	# Compile and render each effect during startup, rather than on the first
	# pack burst or enhanced card. Afterwards hidden surfaces stop rendering.
	viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
	var material := ShaderMaterial.new()
	material.shader=SHADER
	material.set_shader_parameter("finish",13 if kind==14 else kind)
	material.set_shader_parameter("key_blue",kind==14)
	material.set_shader_parameter("detailed_print",smooth_source)
	if source!=null:
		material.set_shader_parameter("source_art",source)
		if smooth_source: material.set_shader_parameter("print_art",source)
		material.set_shader_parameter("art_pixel_size",Vector2.ONE/source.get_size())
	var panel := ColorRect.new()
	panel.size=Vector2(size)
	panel.material=material
	viewport.add_child(panel)
	add_child(viewport)
	if kind!=13: enable_visible_updates.call_deferred(viewport)
	return viewport.get_texture()

func enable_visible_updates(viewport: SubViewport) -> void:
	await RenderingServer.frame_post_draw
	if is_instance_valid(viewport):viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE

func pack_wrapper(texture: Texture2D,cutoff: float,color: Color) -> Texture2D:
	return pack_surface.wrapper(texture,cutoff,color) if pack_surface!=null else texture

func helmet(texture: Texture2D) -> Texture2D:
	if finishes.is_empty(): return texture
	helmet_art=animated_portrait(texture)
	return helmet_art

func animated_portrait(texture: Texture2D) -> Texture2D:
	if finishes.is_empty(): return texture
	var key: int=texture.get_instance_id()
	if not animated_art.has(key):
		var size:=texture.get_size()+Vector2(4,4)
		size*=minf(1.0,100.0/maxf(size.x,size.y))
		animated_art[key]=make_surface(14,Vector2i(size).max(Vector2i.ONE),texture)
	return animated_art[key]

func outline(texture: Texture2D) -> Texture2D:
	if finishes.is_empty(): return texture
	var key:=texture.get_rid().get_id()
	if not outlined_art.has(key):
		var size:=texture.get_size()+Vector2(4,4)
		size*=minf(1.0,192.0/maxf(size.x,size.y))
		outlined_art[key]={"texture":make_surface(13,Vector2i(size).max(Vector2i.ONE),texture),"frame":Engine.get_process_frames()}
	var entry: Dictionary=outlined_art[key]
	return texture if Engine.get_process_frames()<=entry.frame else entry.texture

func smooth_print(texture: Texture2D) -> Texture2D:
	var key: int=texture.get_instance_id()
	if not smooth_prints.has(key):
		var canvas:=CanvasTexture.new()
		canvas.diffuse_texture=texture
		canvas.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		smooth_prints[key]=canvas
	return smooth_prints[key]

func surface(g,bounds: Rect2,kind: int,strength:=0.5,tint:=Color.WHITE) -> void:
	if finishes.is_empty(): return
	var color: Color=tint
	color.a*=strength
	g.draw_texture_rect(finishes[clampi(kind,0,3)],bounds,false,color)

func portrait(texture: Texture2D,played:=false,detailed_print:=false) -> Texture2D:
	if finishes.is_empty(): return texture
	var key := str(texture.get_rid().get_id())+("/print" if detailed_print else "")
	var cache: Dictionary=played_art if played else negative_art
	if not cache.has(key):
		# A negative finish keeps original art; only the small render surface changes.
		var size := texture.get_size()
		size*=minf(1.0,(256.0 if detailed_print else 192.0)/maxf(size.x,size.y))
		cache[key]=make_surface(7 if played else 4,Vector2i(size).max(Vector2i.ONE),texture,detailed_print)
	return cache[key]

func effect(g,bounds: Rect2,kind: int,strength:=0.5,tint:=Color.WHITE) -> void:
	if not effect_textures.has(kind) or strength<=0: return
	var color: Color=tint
	color.a*=strength
	g.draw_texture_rect(effect_textures[kind],bounds,false,color)

func hover_card(g,m,id: int,rect: Rect2,joker:=false,owner:=-1,edition:=0,level:=-1,chosen:=false,electric:=false,resting_angle:=0.0) -> bool:
	if finishes.is_empty() or g.has_method("is_card_face_proxy") or not rect.has_point(g.get_global_mouse_position()): return false
	if hover_viewport==null:
		hover_viewport=SubViewport.new()
		hover_viewport.disable_3d=true
		hover_viewport.transparent_bg=true
		hover_viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		hover_face=preload("res://scripts/card_face_canvas.gd").new()
		hover_face.scale=Vector2.ONE*HOVER_RENDER_SCALE
		hover_viewport.add_child(hover_face)
		add_child(hover_viewport)
	var key:=str([m.get_instance_id(),joker,id,owner,edition,level,rect.size,chosen,electric,preload("res://scripts/monster_families.gd").original_16bit,preload("res://scripts/monster_families.gd").art_hidden])
	if key!=hover_key:
		hover_key=key
		hover_frame=Engine.get_process_frames()
		hover_face.game=g
		hover_face.meld=m
		hover_face.card_id=id
		hover_face.joker=joker
		hover_face.card_owner=owner
		hover_face.edition=edition
		hover_face.level=level
		hover_face.face_size=rect.size
		hover_face.chosen=chosen
		hover_face.electric=electric
		hover_viewport.size=Vector2i((rect.size+hover_face.MARGIN*2)*HOVER_RENDER_SCALE)
	hover_face.queue_redraw()
	if Engine.get_process_frames()<=hover_frame: return false
	var texture:=hover_viewport.get_texture()
	var size: Vector2=Vector2(hover_viewport.size)/HOVER_RENDER_SCALE
	var pointer: Vector2=(g.get_global_mouse_position()-rect.get_center())/rect.size
	g.draw_set_transform(Vector2.ZERO)
	# Shared mesh vertices keep pale card stock free of seams between tiles.
	var vertices:=PackedVector3Array()
	var coordinates:=PackedVector2Array()
	var indices:=PackedInt32Array()
	for y in 13:
		for x in 9:
			var uv:=Vector2(x/8.0,y/12.0)
			var point:=rect.get_center()+preload("res://scripts/card_tilt.gd").project((uv-Vector2(0.5,0.5))*size,rect.size,pointer,resting_angle)
			vertices.append(Vector3(point.x,point.y,0))
			coordinates.append(uv)
	for y in 12:
		for x in 8:
			var corner:=y*9+x
			indices.append_array(PackedInt32Array([corner,corner+1,corner+10,corner,corner+10,corner+9]))
	var arrays:=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_TEX_UV]=coordinates
	arrays[Mesh.ARRAY_INDEX]=indices
	hover_mesh.clear_surfaces()
	hover_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	# Filter the supersampled face while projecting it; nearest sampling makes
	# small footer glyphs skip columns as the perspective moves.
	g.draw_mesh(hover_mesh,smooth_print(texture))
	return true
