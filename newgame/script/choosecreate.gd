extends Control
enum object_classes {Block, Player_spawn , Hazards}
@export var type:object_classes
@export var properties:Dictionary
@onready  var root_node:Node2D=get_node("/root/Level_Editor")
@onready var tree:SceneTree= get_tree()
var choosed : Control
var group_name:  String = "id_choosed"
var original_color:Color=Color.WHITE
var choosed_color:Color=Color(0.5,0.5,0.5)
var object_paths:PackedStringArray=PackedStringArray(["res://Class/Block.gd","res://Class/player_spawn.gd", "res://Class/hazards.gd"])
var object_path:String
#allow to selesct the object you wanna create 
func _gui_input(event:InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed==false:
			object_path=object_paths[type]
			choosed = tree.get_first_node_in_group(group_name)
			root_node.select_object(object_path,properties)
			if choosed != null:
				choosed.set_modulate(original_color)
				choosed.remove_from_group(group_name)
			set_modulate(choosed_color)
			add_to_group(group_name)
