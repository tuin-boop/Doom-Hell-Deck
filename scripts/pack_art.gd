extends RefCounted
## Keep tall wrapper art intact in shop slots and when breaking it into pieces.
static func fit(texture: Texture2D, box: Rect2) -> Rect2:
	var size:=texture.get_size()
	size*=minf(box.size.x/size.x,box.size.y/size.y)
	return Rect2(box.get_center()-size/2,size)

static func piece_uvs(texture: Texture2D, uvs: PackedVector2Array) -> PackedVector2Array:
	var result:=uvs.duplicate()
	if texture is AtlasTexture:
		for i in result.size(): result[i]=(texture.region.position+result[i]*texture.region.size)/texture.atlas.get_size()
	return result

static func draw_piece(g, texture: Texture2D, points: PackedVector2Array, uvs: PackedVector2Array) -> void:
	var source: Texture2D=texture.atlas if texture is AtlasTexture else texture
	g.draw_polygon(points,PackedColorArray([Color.WHITE]),piece_uvs(texture,uvs),source)
