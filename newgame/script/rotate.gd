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
			var total_pos:Vector2=Vector2.ZERO
			var n_nodes:int=0
			for n:Node2D in tree.get_nodes_in_group(group):
				total_pos+=n.global_position
				n_nodes+=1
			if n_nodes>0:
				var point:Vector2=total_pos/n_nodes
				tree.call_group(group,fun,point,angl)
			owner.update_scale_ui()
