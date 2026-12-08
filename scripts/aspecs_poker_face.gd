extends RefCounted
const Roster=preload("res://scripts/monster_families.gd")
const Crisp=preload("res://scripts/crisp_poker_face.gd")
const VARIANTS=["LIGHT","DARK"]
static var prints={}
static var regions={}

static func texture(name: String,variant: int=-1) -> Texture2D:
    if variant<0:variant=Roster.aspecs_variant
    var key="%s/%s" % [["light","dark"][clampi(variant,0,1)],name]
    if not prints.has(key):
        # Load the supplied PNG unchanged; crop only transparent padding at draw time.
        var image=Image.load_from_file("res://assets/poker/aspecs/"+key+".png")
        assert(image!=null and not image.is_empty(),"Missing Aspecs card: "+key)
        regions[key]=Rect2(image.get_used_rect())
        prints[key]=Crisp.sharp(ImageTexture.create_from_image(image))
    return prints[key]

static func name_for(rank: int,suit: int) -> String:
    return "%s-%s" % [{11:"J",12:"Q",13:"K",14:"A"}.get(rank,str(rank)),["P","H","D","C"][suit]]

static func face(rank: int,suit: int) -> Texture2D:return texture(name_for(rank,suit))

static func paint(g,name: String,box: Rect2,opacity: float=1.0,variant: int=-1) -> void:
    if variant<0:variant=Roster.aspecs_variant
    var print=texture(name,variant)
    var key="%s/%s" % [["light","dark"][variant],name]
    preload("res://scripts/card_render_filter.gd").region(g,print,box,regions[key],Color(1,1,1,opacity))

static func draw(g,rank: int,suit: int,size: Vector2,pose: Transform2D,opacity: float=1.0) -> void:
    g.draw_set_transform_matrix(pose)
    paint(g,name_for(rank,suit),Rect2(-size/2,size),opacity)

static func back(g,box: Rect2,variant: int=-1) -> void:paint(g,"BACK",box,1.0,variant)
