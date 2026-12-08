extends RefCounted
# Suits are readable aliases for the five existing damage types, not a new rule.
const ORDER := ["BULLET","FIRE","ROCKET","MELEE","ENERGY"]
const NAMES := {"BULLET":"SPADES","FIRE":"HEARTS","ROCKET":"DIAMONDS","MELEE":"CLUBS","ENERGY":"STARS"}
const INKS := {"BULLET":Color("805711"),"FIRE":Color("ae332c"),"ROCKET":Color("71399b"),"MELEE":Color("28663b"),"ENERGY":Color("1d6275")}
const PIXELS := {
	"FIRE":["0100010","1110111","1111111","1111111","0111110","0011100","0001000"],
	"ROCKET":["0001000","0011100","0111110","1111111","0111110","0011100","0001000"],
	"BULLET":["0001000","0011100","0111110","1111111","1111111","0101010","0011100"],
	"MELEE":["0011100","0011100","1101011","1111111","1101011","0001000","0011100"],
	"ENERGY":["0001000","0001000","1111111","0111110","0011100","0110110","0100010"]
}

static var suit_meshes={}
static func mesh_for(damage: String) -> ArrayMesh:
	if suit_meshes.has(damage):return suit_meshes[damage]
	var vertices=PackedVector3Array();var indices=PackedInt32Array()
	for y in 7:
		for x in 7:
			if PIXELS[damage][y][x]!="1":continue
			var start=vertices.size()
			for corner in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:vertices.append(Vector3(x+corner.x,y+corner.y,0))
			for index in [0,1,2,0,2,3]:indices.append(start+index)
	var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_INDEX]=indices
	var mesh=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	suit_meshes[damage]=mesh
	return mesh
static func draw(g,damage: String,center: Vector2,size: float,color: Color) -> void:
	if not PIXELS.has(damage):return
	g.draw_mesh(mesh_for(damage),null,Transform2D(0,Vector2.ONE*(size/7.0),0,center-Vector2.ONE*size/2),color)

static func corners(g,rect: Rect2,damage: String,rank: int,paper: bool) -> void:
	if not NAMES.has(damage): return
	var size:=clampf(rect.size.x*0.085,10,17)
	var color: Color=INKS[damage] if paper else INKS[damage].lightened(0.6)
	if paper:
		var font_size:=clampi(roundi(rect.size.x*0.085),11,17)
		var top:=rect.position+Vector2(11,45)
		g.draw_string(preload("res://scripts/card_typography.gd").face(),top-Vector2(3,0),str(rank),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("202824"))
		draw(g,damage,top+Vector2(2,size*0.8),size,color)
		var bottom:=rect.end-Vector2(14,52)
		g.draw_string(preload("res://scripts/card_typography.gd").face(),bottom-Vector2(3,4),str(rank),HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("202824"))
		draw(g,damage,bottom+Vector2(2,size*0.55),size,color)
	else:
		draw(g,damage,Vector2(rect.position.x+12,rect.position.y+42),size,color)
		draw(g,damage,rect.end-Vector2(13,16),size,color)
