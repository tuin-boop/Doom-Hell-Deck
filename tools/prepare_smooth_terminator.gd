extends SceneTree
# Run after import_terminator_animation.py, then reimport the project textures.
func _initialize()->void:
 for frame in 12:
  var source:=ProjectSettings.globalize_path("res://art/originals/terminator-animation/source-frames/%02d.png"%frame)
  var image:=Image.load_from_file(source)
  image.convert(Image.FORMAT_RGBA8)
  # Key the background before filtering so blue never bleeds into the outline.
  for y in image.get_height():
   for x in image.get_width():
    var color:=image.get_pixel(x,y)
    if color.b>0.45 and color.b>maxf(color.r,color.g)*1.6: image.set_pixel(x,y,Color.TRANSPARENT)
  image.resize(192,192,Image.INTERPOLATE_LANCZOS)
  image.save_png(ProjectSettings.globalize_path("res://assets/jokers/terminator_animation/%02d.png"%frame))
 print("Prepared transparent 192px Terminator animation frames from the original GIF")
 quit()
