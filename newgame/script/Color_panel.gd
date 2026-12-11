extends Control
signal color_panel_closed
#region Variable
@export var next_tab_button : Button
@export var previous_tab_button : Button
@export var selected_group_button : Button
@export var picker_button : Button
@export var original_color_1 : Color 
@export var original_color_2 : Color 
@export var current_button_1 : int = -3
@export var color_palette : VBoxContainer 
@export var current_button_2 : int = -3
@onready var tree : SceneTree = get_tree()
@export var color_editor : PackedScene 
var wanted_color_groups : Array[int]
var copied_color_groups : Dictionary[int,int]
var color_editor_node : Control
var previous_enabled : bool 
var next_enabled : bool 
var changed_1:bool=false
var changed_2:bool=false 
var button_rows : PackedScene = load("res://scene/color_group_row.tscn")
var current_color_channel : int = 1
var but_group : ButtonGroup= ButtonGroup.new()
const group_name : String = "color_group"
var col_picker : ColorPicker 
const btn_grp_name : String = "button_group"
const last_tab_color_group : int = 993
var first_color_group : int = 1 
var current_color_group : int
var new_colors_group:Dictionary= {-3: ColorGroup.new(Color.WHITE),-2: ColorGroup.new(Color.BLACK),-1: ColorGroup.new(Color.WHITE)}
signal object_color_changed(color_group : Color, color_channel: int)
#endregion 
#@onready var root_node : Node2D =get_tree().root.get_child(0)


#initialize panel
func _ready() -> void:
	tree.set_group(group_name,btn_grp_name, but_group)
	but_group.pressed.connect(on_color_button_pressed)
	#connect("object_color_changed",root_node.obj_color_changed)
	setup_tab(1)
	for node: Button in tree.get_nodes_in_group(group_name):
		if node.color_group == current_button_1 and node != selected_group_button:
			node.button_pressed=true
			break
#Setup the actual tab (first if the panel is just open)
func setup_tab(first_col_group : int) -> void:
	if color_palette.get_child(1) != null:
		color_palette.get_child(1).queue_free()
		color_palette.get_child(0).queue_free()
	previous_enabled = first_col_group != 1
	previous_tab_button.visible = previous_enabled
	previous_tab_button.disabled = not previous_enabled
	next_enabled = first_col_group!= last_tab_color_group
	next_tab_button.visible = next_enabled 
	next_tab_button.disabled = not next_enabled
	var selected_col_grp: int = current_color_group
	for i : int in [0,4]:
		var current_row: HBoxContainer = button_rows.instantiate()
		current_row.setup(first_col_group + i,but_group,selected_col_grp)
		color_palette.add_child(current_row)
	selected_group_button.button_pressed = (first_col_group<= selected_col_grp) and (selected_col_grp <= first_col_group+7)
#change the color if the color if it is selectioned 
func on_color_button_pressed(button : BaseButton) -> void:
	object_color_changed.emit(object_color_changed,current_color_channel)
	var col_group : int = button.color_group
	var col : Color = get_color(col_group)
	change_selected_button(col_group)
	picker_button.modulate = col
	if current_color_channel == 1:
		original_color_1 = col
		current_button_1 = col_group
		changed_1=true
	else: 
		original_color_2 = col
		current_button_2 = col_group
		changed_2=true
	current_color_group = col_group
	picker_button.disabled=col_group < 0
#change tab
func color_1_toggled(toggled_on:bool) -> void:
	var leading_button_id : int
	if toggled_on :
		current_color_channel = 1
		leading_button_id = current_button_1
		change_selected_button(current_button_1)
	else:
		current_color_channel= 2
		leading_button_id= current_button_2
		change_selected_button(current_button_2)
	for node: Button in tree.get_nodes_in_group(group_name):
		if node.color_group == leading_button_id and node != selected_group_button:
			node.button_pressed=true
			break

func color_changed(color : Color) -> void:
	set_color(current_color_group, color)
	change_selected_button(current_color_group)

func change_selected_button(group:int ) -> void:
	selected_group_button.color_group = group
	var next_text : String
	match group:
		-3:
			next_text= "Default"
		-2:
			next_text="Black"
		-1:
			next_text="White"
		_:
			next_text = str(group)
	selected_group_button.text = next_text

func previous_tab() -> void:
	first_color_group -= 8
	setup_tab(first_color_group)

func next_tab() -> void:
	first_color_group += 8
	setup_tab(first_color_group)

func get_color(key:int) -> Color:
	if new_colors_group.has(key):
		return new_colors_group[key].color
	else :
		return Color.WHITE 

func set_color(key : int , cl : Color) -> void:
	if !new_colors_group.has(key):
		new_colors_group[key] = ColorGroup.new(cl)
	new_colors_group[key].change_color(cl)

func get_color_group(key: int) -> ColorGroup:
	return new_colors_group.get(key)

func col_editor_closed() -> void:
	var previous_copied_color : int
	if  new_colors_group.has(current_color_group):
		previous_copied_color = new_colors_group[current_color_group].copied_color
	else: 
		previous_copied_color =0
	var new_color : Color = color_editor_node.col
	set_color(current_color_group,new_color)
	if new_colors_group.has(current_color_group):
		var hsv_toggled : bool = color_editor_node.hsv_modifier_toggle
		if hsv_toggled:
			var copied_color:int = color_editor_node.copied_color
			if new_colors_group.has(copied_color):
				if (not get_color_group(copied_color).color_copy) and copied_color!=current_color_group:
					var h_md : float = color_editor_node.h_modifier_value
					var s_md : float = color_editor_node.s_modifier_value
					var v_md : float = color_editor_node.v_modifier_value
					new_colors_group[current_color_group].change_hsv(get_color_group(copied_color),h_md,s_md,v_md,copied_color)
					copied_color_groups[current_color_group]= copied_color
					if not (copied_color in wanted_color_groups):
						wanted_color_groups.append(copied_color)
		else:
			new_colors_group[current_color_group].distransform(new_color)
			copied_color_groups.erase(current_color_group)
		picker_button.modulate = new_colors_group[current_color_group].color
	if not copied_color_groups.values().has(previous_copied_color):
		wanted_color_groups.erase(previous_copied_color)
	else :
		picker_button.modulate=Color.WHITE
	color_editor_node.queue_free()

#activated when the color_button is pressed 
func color_button_pressed() -> void:
	color_editor_node =color_editor.instantiate()
	color_editor_node.col = get_color(current_color_group)
	color_editor_node.color_editor_closed.connect(col_editor_closed)
	add_child(color_editor_node)
	if new_colors_group.has(current_color_group):
		if get_color_group(current_color_group).color_copy:
			color_editor_node.h_modifier_edit.value=get_color_group(current_color_group).h_modifier
			color_editor_node.s_modifier_edit.value=get_color_group(current_color_group).s_modifier
			color_editor_node.v_modifier_edit.value=get_color_group(current_color_group).v_modifier
			color_editor_node.copy_color_edit.value=get_color_group(current_color_group).copied_color
			color_editor_node.hsv_modifier_check.button_pressed=true


func close_panel() -> void:
	color_panel_closed.emit()
