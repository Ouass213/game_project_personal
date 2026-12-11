extends Control
@onready var root_node:Node=get_node("/root/IconSetup")
@onready var icon:int=get_index()

#select icon
func _on_icon_released() -> void:
	root_node.selected_icon=icon
	root_node.selected_tab=root_node.current_tab
	modulate=Color(0.5,0.5,0.5,1)
	get_tree().set_group("choosed","modulate",Color.WHITE)
	get_tree().call_group("choosed","remove_from_group","choosed")
	root_node._set_icon(root_node.selected_tab,icon)
	add_to_group("choosed")
