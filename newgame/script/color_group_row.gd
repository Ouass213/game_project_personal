extends HBoxContainer
const button_number : int = 4
var button_scene : PackedScene = load("res://scene/Color_group_button.tscn")
 
func setup(first_color_group : int,but_group : ButtonGroup,selected_btn_group : int) -> void:
	for i : int in range(button_number):
		var button : Button =  button_scene.instantiate()
		var current_color_grp : int = first_color_group +i
		button.color_group =current_color_grp
		button.text = str(current_color_grp)
		button.button_group = but_group
		if selected_btn_group == current_color_grp:
			button.button_pressed=true
		add_child(button)
		
