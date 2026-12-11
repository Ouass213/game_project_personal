extends Node2D
var exit :bool= false
var scene : String
@export var tchAnim :Curve
var icon:Vector2=Global.icon
var icon_file_number:int =Global.icon_file

func _process(delta:float)->void:
	if exit:
		modulate.v-= delta*2
		if modulate.v <= 0:
			pass
			get_tree().change_scene_to_file(scene)
