extends Control
signal color_editor_closed
@export var copy_color : HBoxContainer
@export var copy_color_edit : SpinBox
@export var col_picker : ColorPicker 
@export var h_modifier : HBoxContainer
@export var s_modifier : HBoxContainer
@export var v_modifier : HBoxContainer
@export var h_modifier_edit : SpinBox
@export var s_modifier_edit : SpinBox
@export var v_modifier_edit : SpinBox
@export var hsv_modifier_check : CheckButton
var col : Color 
var copied_color : int = 0
var h_modifier_value : float
var s_modifier_value : float
var v_modifier_value : float
var hsv_modifier_toggle:bool = false
func _ready() -> void:
	col_picker.color = col

func color_changed(color:Color) -> void :
	col = color

func close_tab() -> void:
	color_editor_closed.emit()

func hsv_modifier_toggled(toggled_on:bool)-> void :
	col_picker.visible = not toggled_on 
	copy_color.visible = toggled_on
	h_modifier.visible =toggled_on
	s_modifier.visible =toggled_on
	v_modifier.visible =toggled_on
	if toggled_on==false:
		copy_color_edit.value = 0
		h_modifier_edit.value = 0.0
		s_modifier_edit.value = 0.0
		v_modifier_edit.value = 0.0
	else:
		copy_color_edit.value=1
	hsv_modifier_toggle = toggled_on

func hue_changed(value:float) ->void:
	h_modifier_value = value

func saturation_changed(value: float) -> void:
	s_modifier_value = value

func value_changed(value : float) ->void:
	v_modifier_value = value

func copied_color_changed(value: float)-> void:
	copied_color = int(value)
