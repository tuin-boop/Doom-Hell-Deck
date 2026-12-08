extends RefCounted
static var mask: ArrayMesh

static func silhouette(image: Image) -> ArrayMesh:
    if mask!=null:return mask
    var vertices=PackedVector3Array();var uv=PackedVector2Array();var indices=PackedInt32Array()
    var size=Vector2(image.get_size())
    # One quad per opaque scanline run clips the shared finish to the torn paper.
    for y in image.get_height():
        var x=0
        while x<image.get_width():
            if image.get_pixel(x,y).a<0.5:x+=1;continue
            var start=x
            while x<image.get_width() and image.get_pixel(x,y).a>=0.5:x+=1
            var first=vertices.size()
            for point in [Vector2(start,y),Vector2(x,y),Vector2(x,y+1),Vector2(start,y+1)]:
                vertices.append(Vector3(point.x/size.x,point.y/size.y,0));uv.append(point/size)
            indices.append_array(PackedInt32Array([first,first+1,first+2,first,first+2,first+3]))
    var arrays=[];arrays.resize(Mesh.ARRAY_MAX)
    arrays[Mesh.ARRAY_VERTEX]=vertices;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_INDEX]=indices
    mask=ArrayMesh.new();mask.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    return mask

static func draw(g,box: Rect2,edition: int,angle: float) -> void:
    var texture=g.hell_meld.support.texture_for(g,g.hell_meld,356)
    var raw=texture.diffuse_texture if texture is CanvasTexture else texture
    var rect=Rect2(-box.size/2,box.size)
    g.draw_set_transform(box.get_center(),angle)
    preload("res://scripts/card_render_filter.gd").face(g,texture,rect)
    if edition>0 and not g.card_finish.finishes.is_empty():
        var kind={1:0,2:1,3:2,4:0}[edition]
        var transform=Transform2D.IDENTITY.scaled(box.size);transform.origin=rect.position
        g.draw_mesh(silhouette(raw.get_image()),g.card_finish.finishes[kind],transform,Color(1,0.87,0.48,0.6) if edition==4 else Color(1,1,1,0.65))
    preload("res://scripts/joker_rarity_lines.gd").draw(g,rect,"RARE",texture)
    if box.size.x>=80:
        var font_size=maxi(10,roundi(box.size.x*0.105))
        var label="TORN JOKER"
        while font_size>9 and g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>box.size.x*0.70:font_size-=1
        var width=g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
        g.draw_string(g.font,Vector2(-width/2,rect.position.y+box.size.y*0.16),label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("202824"))
        label=preload("res://scripts/poker_jokers.gd").EDITIONS[edition] if edition>0 else "RARE"
        font_size=maxi(9,roundi(box.size.x*0.085))
        while font_size>8 and g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>box.size.x*0.72:font_size-=1
        width=g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
        g.draw_string(g.font,Vector2(-width/2,rect.position.y+box.size.y*0.25),label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("202824"))
    g.draw_set_transform(Vector2.ZERO)
