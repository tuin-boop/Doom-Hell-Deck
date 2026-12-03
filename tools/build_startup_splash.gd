extends SceneTree

# A window-shaped canvas keeps the engine's boot splash scaling from cropping
# the wide logo. Leave generous margins around the artwork at every edge.
func _init() -> void:
	var logo := Image.load_from_file("res://assets/presentation/ogre-and-odds-logo.png")
	assert(logo != null and not logo.is_empty())
	var scale_factor := minf(700.0 / logo.get_width(), 380.0 / logo.get_height())
	logo.resize(roundi(logo.get_width() * scale_factor), roundi(logo.get_height() * scale_factor), Image.INTERPOLATE_NEAREST)
	logo.convert(Image.FORMAT_RGBA8)
	var splash := Image.create(960, 627, false, Image.FORMAT_RGBA8)
	splash.fill(Color(0.018, 0.055, 0.047, 1))
	var offset := Vector2i((splash.get_width() - logo.get_width()) / 2, (splash.get_height() - logo.get_height()) / 2)
	splash.blend_rect(logo, Rect2i(Vector2i.ZERO, logo.get_size()), offset)
	assert(splash.save_png("res://assets/presentation/ogre-and-odds-startup.png") == OK)
	assert(offset.x >= 100 and offset.y >= 100)
	print("PASS: startup splash 960x627, centered logo ", logo.get_size(), ", margins ", offset)
	quit()
