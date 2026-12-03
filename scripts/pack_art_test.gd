extends SceneTree
const Art=preload("res://scripts/pack_art.gd")
const Progression=preload("res://scripts/hellatro_progression.gd")
func _initialize() -> void:
	var box:=Rect2(945,270,230,345)
	var p=Progression.new()
	for kind in 3:
		for tier in 3:
			var texture: Texture2D=Progression.PACK_ART[kind][tier]
			assert(texture is AtlasTexture and texture.atlas!=null)
			assert(texture.get_size()==Vector2(512,1024))
			assert(texture.region==Rect2(tier*512,0,512,1024))
			var fit:=Art.fit(texture,box)
			assert(box.encloses(fit) and fit.get_center().is_equal_approx(box.get_center()))
			assert(is_equal_approx(fit.size.x/fit.size.y,0.5))
			# Every rupture fragment samples just this tier, never its neighboring covers.
			var uv:=Art.piece_uvs(texture,PackedVector2Array([Vector2.ZERO,Vector2.ONE]))
			assert(uv[0].is_equal_approx(Vector2(tier/3.0,0)))
			assert(uv[1].is_equal_approx(Vector2((tier+1)/3.0,1)))
			assert(p.pack_cost(kind,tier)==[[5,9,13],[4,6,9],[4,6,10]][kind][tier])
	print("PASS: all nine medieval covers load, fit without stretching, rupture UVs stay on the selected tier, prices unchanged")
	quit()
