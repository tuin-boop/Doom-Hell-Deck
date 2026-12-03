extends SceneTree
func _initialize() -> void:
 assert(not FileAccess.file_exists("res://assets/runtime/DOOM2.WAD"),"Commercial IWAD must not be bundled")
 assert(ResourceLoader.exists("res://scripts/guided_tutorial.gd"))
 assert(ResourceLoader.exists("res://assets/models/ogre-guide.glb"))
 assert(ResourceLoader.exists("res://assets/jokers/helmet.png") and not ResourceLoader.exists("res://assets/jokers/helmet_doomguy.tres"))
 print("PASS: public package has training, 3D guide and current Helmet artwork; IWAD is excluded")
 quit()
