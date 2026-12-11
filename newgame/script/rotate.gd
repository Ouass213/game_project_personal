extends Control
@export var angl:float
@onready var tree:SceneTree= get_tree()
const group:String="selected"
const fun:String="rotate_around"
func _ready() -> void:
	angl=deg_to_rad(angl)
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var evt :InputEventScreenTouch=event
		if ! evt.pressed:
			var first_node:Node2D=tree.get_first_node_in_group(group)
			var point:Vector2=first_node.position
			tree.call_group(group,fun,point,angl)
