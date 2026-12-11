extends Control

signal move_selected_obj
@export var move:Vector2
@onready var tree:SceneTree=get_tree()
const group:String ="selected"
const fun :String="move"
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var evt:InputEventScreenTouch=event
		if !evt.pressed:
			move_selected_obj.emit()
			tree.call_group(group,fun,move)
			owner.update_scale_ui()
