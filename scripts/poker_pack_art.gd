extends RefCounted
const BOOST=preload("res://assets/packs/upgrade-standard.tres")
const DISPLAY_SCALE=2.0
static var wrappers={}
static func texture(kind: String) -> Texture2D:
    if kind=="boost":return BOOST
    var key="joker" if kind=="joker" else "hand-upgrade"
    if not wrappers.has(key):
        var image=Image.load_from_file("res://assets/packs/poker-"+key+".png")
        assert(image!=null and not image.is_empty())
        if image==null or image.is_empty():return null
        var print=CanvasTexture.new()
        print.diffuse_texture=ImageTexture.create_from_image(image.get_region(image.get_used_rect()))
        print.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
        print.texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
        wrappers[key]=print
    return wrappers[key]

static func shop_bounds(kind: String,box: Rect2) -> Rect2:
    var tex=texture(kind)
    if kind=="boost":return preload("res://scripts/pack_art.gd").fit(tex,Rect2(box.position+Vector2(18,15),Vector2(132,196)))
    var size=tex.get_size()*DISPLAY_SCALE
    return Rect2((box.position+Vector2(86,box.size.y/2)-size/2).round(),size)
