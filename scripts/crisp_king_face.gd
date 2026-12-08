extends RefCounted
const Suits=preload("res://scripts/card_suits.gd")
const Rules=preload("res://scripts/poker_rules.gd")
static var portrait: Texture2D
static var source: Rect2
static var portraits={}
static var sources={}

static func draw(g,original: Texture2D,suit: int,size: Vector2,pose: Transform2D,opacity: float,rank: int=13) -> void:
    if not portraits.has(rank):
        var name={11:"jack",12:"queen",13:"king"}[rank]
        var image=Image.load_from_file("res://assets/poker/crisp/ogre_"+name+".png")
        sources[rank]=Rect2(image.get_used_rect())
        portraits[rank]=preload("res://scripts/crisp_poker_face.gd").sharp(ImageTexture.create_from_image(image))
    portrait=portraits[rank];source=sources[rank]
    # Work in the deck's native 57 × 79 coordinates; original art stays unchanged.
    var scale=size/Vector2(57,79)
    var local=Transform2D.IDENTITY.scaled(scale);local.origin=-size/2
    g.draw_set_transform_matrix(pose*local)
    var tint=Color(1,1,1,opacity)
    # Keep only the original paper edge, so fades never reveal the old face below.
    if preload("res://scripts/card_render_filter.gd").enabled:
        g.draw_set_transform_matrix(pose)
        preload("res://scripts/card_render_filter.gd").face(g,original,Rect2(-size/2,size),tint)
        g.draw_set_transform_matrix(pose*local)
    else:
        for edge in [Rect2(0,0,57,2),Rect2(0,77,57,2),Rect2(0,2,3,75),Rect2(54,2,3,75)]:
            g.draw_texture_rect_region(preload("res://scripts/card_render_filter.gd").card(original),edge,edge,tint)
    g.draw_rect(Rect2(3,2,51,75),tint)
    preload("res://scripts/crisp_card_index.gd").draw(g,rank,suit,size,pose,opacity)
    g.draw_set_transform_matrix(pose*local)
    var area=Rect2(11,10,35,59)
    var printed=source.size*minf(area.size.x/source.size.x,area.size.y/source.size.y)
    g.draw_texture_rect_region(preload("res://scripts/card_render_filter.gd").card(portrait),Rect2(area.get_center()-printed/2,printed),source,tint)
    g.draw_set_transform_matrix(pose)
