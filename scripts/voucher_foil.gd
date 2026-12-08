extends RefCounted
const SHADER=preload("res://assets/shaders/voucher_foil.gdshader")
static var surfaces={}
static func texture(g,source: Texture2D,color: Color,age: float) -> Texture2D:
    var key=source.get_instance_id()
    if not surfaces.has(key) or not is_instance_valid(surfaces[key].view):
        var view=SubViewport.new();view.size=Vector2i(384,768)
        view.disable_3d=true;view.transparent_bg=true
        view.render_target_update_mode=SubViewport.UPDATE_ONCE
        var material=ShaderMaterial.new();material.shader=SHADER;material.set_shader_parameter("source_art",source)
        var panel=ColorRect.new();panel.size=Vector2(view.size);panel.material=material;view.add_child(panel)
        g.card_finish.add_child(view)
        var print=CanvasTexture.new();print.diffuse_texture=view.get_texture();print.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
        surfaces[key]={"view":view,"material":material,"texture":print,"created":Engine.get_process_frames()}
    var entry=surfaces[key]
    entry.material.set_shader_parameter("age",age);entry.material.set_shader_parameter("glow_color",color)
    entry.view.render_target_update_mode=SubViewport.UPDATE_ONCE
    return source if Engine.get_process_frames()<=entry.created else entry.texture
