extends RefCounted
const Crisp=preload("res://scripts/crisp_poker_face.gd")
const Editions=preload("res://scripts/joker_editions.gd")
const INK=Color("202824")
static var base: Texture2D
static var portraits={}
static var regions={}

static func bounds(box: Rect2) -> Rect2:
    var width=minf(box.size.x,roundf(box.size.y*57.0/79.0))
    var height=minf(box.size.y,roundf(width*79.0/57.0))
    return Rect2((box.get_center()-Vector2(width,height)/2).round(),Vector2(width,height))

static func base_texture() -> Texture2D:
    if base==null:
        base=Crisp.sharp(ImageTexture.create_from_image(Image.load_from_file("res://assets/poker/crisp/joker_base.png")))
    return base

static func draw(g,p,id: int,box: Rect2,visual_edition: int,edition: int,angle: float) -> void:
    if id==356:
        preload("res://scripts/torn_joker_face.gd").draw(g,box,edition,angle)
        return
    var pose=Transform2D(angle,box.get_center())
    var rect=Rect2(-box.size/2,box.size)
    g.draw_set_transform_matrix(pose)
    # The supplied face owns the silhouette and both vertical JOKER labels.
    var shadow=StyleBoxFlat.new();shadow.bg_color=Color(0,0,0,0.24)
    shadow.set_corner_radius_all(roundi(box.size.x*0.08))
    g.draw_style_box(shadow,Rect2(rect.position+Vector2(3,5),rect.size))
    preload("res://scripts/card_render_filter.gd").face(g,base_texture(),rect)
    Editions.surface(g,rect,visual_edition,g.clock)
    preload("res://scripts/joker_rarity_lines.gd").draw(g,rect,g.hell_meld.support.rarity(id),base_texture())
    var texture=g.hell_meld.support.texture_for(g,g.hell_meld,id)
    if texture is CanvasTexture:texture=texture.diffuse_texture
    if texture!=null:
        var key=texture.get_instance_id()
        if not portraits.has(key):
            portraits[key]=Crisp.sharp(texture)
            var image=texture.get_image()
            regions[key]=Rect2(image.get_used_rect()) if image!=null else Rect2(Vector2.ZERO,texture.get_size())
        var source: Rect2=regions[key]
        var area=Rect2(rect.position+box.size*Vector2(0.24,0.26),box.size*Vector2(0.52,0.48))
        var size=source.size*minf(area.size.x/maxf(1,source.size.x),area.size.y/maxf(1,source.size.y))
        var art_box=Rect2((area.get_center()-size/2).round(),size.round())
        for offset in [Vector2(-1,-1),Vector2(0,-1),Vector2(1,-1),Vector2(-1,0),Vector2(1,0),Vector2(-1,1),Vector2(0,1),Vector2(1,1)]:
            g.draw_texture_rect_region(preload("res://scripts/card_render_filter.gd").card(portraits[key]),Rect2(art_box.position+offset,art_box.size),source,Color.BLACK)
        g.draw_texture_rect_region(preload("res://scripts/card_render_filter.gd").card(portraits[key]),art_box,source)
    if box.size.x>=80:
        var title=preload("res://scripts/poker_jokers.gd").title(id)
        var font_size=maxi(10,roundi(box.size.x*0.105))
        while font_size>7 and g.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>box.size.x*0.70:font_size-=1
        var width=g.font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
        g.draw_string(g.font,Vector2(-width/2,rect.position.y+box.size.y*0.17),title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,INK)
        if edition>0:
            var label=preload("res://scripts/poker_jokers.gd").EDITIONS[edition]
            var label_size=maxi(9,roundi(box.size.x*0.085))
            while label_size>8 and g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size).x>box.size.x*0.72:label_size-=1
            width=g.font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size).x
            g.draw_string(g.font,Vector2(-width/2,rect.position.y+box.size.y*0.89),label,HORIZONTAL_ALIGNMENT_LEFT,-1,label_size,INK)
    # Preserve the edition frame/particles without printing a second edition name.
    Editions.draw(g,rect,visual_edition,g.clock,Color.WHITE," ",false)
    g.draw_set_transform(Vector2.ZERO)
