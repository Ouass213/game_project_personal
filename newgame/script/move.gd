extends Control
@export var move:Vector2
@onready var tree:SceneTree=get_tree()
const group:String ="selected"
const fun :String="move"
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var evt:InputEventScreenTouch=event
		if !evt.pressed:
			tree.call_group(group,fun,move)
