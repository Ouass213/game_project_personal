@tool
extends Resource
class_name ColorGroup 
signal color_changed(col : Color)
@export var color : Color:
	set(col):
		color_changed.emit(col)
		color=col
@export var color_copy : bool :
	set(value):
		color_copy = value
		notify_property_list_changed()
var connected_signal:Signal
var copied_color: int
var h_modifier : float = 0.0
var s_modifier : float = 0.0
var v_modifier : float = 0.0
# change the hsv modifier of this ColorGroup and connect this ColorGroup to  another ColorGroup
func change_hsv(copied_col : ColorGroup ,h_mod:float,s_mod:float,v_mod:float,col_group_int:int)->  void :
	color_copy = true 
	connected_signal = copied_col.color_changed
	h_modifier = h_mod
	s_modifier = s_mod
	v_modifier = v_mod
	copied_color=col_group_int
	if not connected_signal.is_connected(transform_color):
		connected_signal.connect(transform_color)
		transform_color(copied_col.color)
#does the opposite of the last block of code
func distransform(col : Color)-> void:
	if color_copy :
		if connected_signal.is_connected(transform_color):
			connected_signal.disconnect(transform_color)
		h_modifier = 0.0
		s_modifier = 0.0
		v_modifier = 0.0
		color_copy = false
	change_color(col)
#Nothing , don't worry :) 
func _get_property_list() -> Array[Dictionary]:
	var properties : Array[Dictionary] = []
	properties.append({
		"name" : "connected_color",
		"Type": TYPE_SIGNAL if color_copy else TYPE_NIL
	})
	if color_copy:
		properties.append({
			"name" : "copied_color",
			"type" : TYPE_INT,
			"value" : 0 , 
			"usage" : PROPERTY_USAGE_DEFAULT,
			"hint" : PROPERTY_HINT_RANGE
		})
		properties.append({
			"name" : "h_modifier",
			"type" : TYPE_FLOAT,
			"usage": PROPERTY_USAGE_DEFAULT,
			"hint" : PROPERTY_HINT_RANGE
		})
		properties.append({
			"name" : "s_modifier",
			"type" : TYPE_FLOAT,
			"usage": PROPERTY_USAGE_DEFAULT,
			"hint" : PROPERTY_HINT_RANGE
		})
		properties.append({
			"name" : "v_modifier",
			"type" : TYPE_FLOAT,
			"usage": PROPERTY_USAGE_DEFAULT,
			"hint" : PROPERTY_HINT_RANGE
		})
	return properties
#transform the color the connected color group send to use it 
func transform_color(col:Color) -> void:
	var output_h : float = col.h +h_modifier
	if output_h >= 1:
		output_h -= 1
	elif output_h <= 0:
		output_h += 1
	var output_s : float = col.s + s_modifier
	if output_s >= 1:
		output_s = 1
	elif output_s <= 0:
		output_s = 0
	var output_v : float = col.v + v_modifier
	if output_v >= 1:
		output_v = 1
	elif output_v <= 0:
		output_v = 0
	var output_color : Color = Color.from_hsv(output_h,output_s,output_v)
	change_color(output_color)
#initialise the object (this is very bod arganised ik)
func _init(col:Color = Color(1,1,1),copied_col : int = 0, h_mod : float = 0.0, s_mod : float =0.0 , v_mod : float = 0.0 ) ->void:
	color = col
	if copied_col != 0:
		color_copy = true
		copied_color = copied_col
		h_modifier = h_mod
		s_modifier = s_mod
		v_modifier = v_mod
#change the color (obviously)
func change_color(new_color : Color) -> void:
	color=new_color
