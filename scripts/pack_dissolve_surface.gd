extends Node
const SHADER=preload("res://assets/shaders/pack_dissolve.gdshader")
var noise_grid: ImageTexture
var surfaces={}
func _ready() -> void:
    var image=Image.create(25,37,false,Image.FORMAT_RF)
    for y in 37:
        for x in 25:image.set_pixel(x,y,Color(preload("res://scripts/pack_opening_fx.gd").field(Vector2(x/24.0,y/36.0)),0,0,1))
    noise_grid=ImageTexture.create_from_image(image)
    for path in ["res://assets/packs/joker-standard.tres","res://assets/packs/upgrade-standard.tres"]:
        prepare(load(path))
func prepare(texture: Texture2D) -> Dictionary:
    var key=texture.get_instance_id()
    if surfaces.has(key):return surfaces[key]
    var viewport=SubViewport.new();viewport.size=Vector2i(320,480)
    viewport.disable_3d=true;viewport.transparent_bg=true
    viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
    var material=ShaderMaterial.new();material.shader=SHADER
    var source=texture.diffuse_texture if texture is CanvasTexture else texture
    if texture is AtlasTexture:
        source=texture.atlas
        material.set_shader_parameter("source_region",Vector4(texture.region.position.x/source.get_width(),texture.region.position.y/source.get_height(),texture.region.size.x/source.get_width(),texture.region.size.y/source.get_height()))
    material.set_shader_parameter("source_art",source)
    material.set_shader_parameter("noise_grid",noise_grid)
    var panel=ColorRect.new();panel.size=Vector2(320,480);panel.material=material
    viewport.add_child(panel);add_child(viewport)
    var entry={"viewport":viewport,"material":material,"texture":viewport.get_texture()}
    surfaces[key]=entry
    return entry
func wrapper(texture: Texture2D,cutoff: float,color: Color) -> Texture2D:
    var entry=prepare(texture)
    entry.material.set_shader_parameter("cutoff",cutoff)
    entry.material.set_shader_parameter("edge_color",color)
    entry.viewport.render_target_update_mode=SubViewport.UPDATE_ONCE
    return entry.texture
