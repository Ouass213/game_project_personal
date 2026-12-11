@abstract
extends VisibleOnScreenNotifier2D
class_name Game_Object
var sprite : Sprite2D = Sprite2D.new()
var selected:bool=false:
	set(val):
		if can_be_colored:
			if val:sprite.material.set_shader_parameter("only_green",1.0)
			else :sprite.material.set_shader_parameter("only_green",0.0)
		else:
			modulate=Color(0,1,0)if val else Color(1,1,1)
var col_1_signal: Signal
var col_1_set:bool
var col_1_int:int=-3
var col_2_signal: Signal
var col_2_set:bool
var col_2_int :int =-3
var default_col_group_1 : ColorGroup
var default_col_group_2:ColorGroup
@export var current_col_group_1:ColorGroup:
	set(col_group):
		if not is_node_ready():
			await ready
		if col_1_set:
			col_1_signal.disconnect(set_color_1)
		col_1_set=true
		col_1_signal=col_group.color_changed
		col_1_signal.connect(set_color_1)
		set_color_1(col_group.color)
		current_col_group_1=col_group
@export var current_col_group_2:ColorGroup:
	set(col_group):
		if not is_node_ready():
			await ready
		if col_2_set:
			col_2_signal.disconnect(set_color_2)
		col_2_set=true
		col_2_signal=col_group.color_changed
		col_2_signal.connect(set_color_2)
		set_color_2(col_group.color)
		current_col_group_2=col_group
var col_1 : Color :
	set(col):
		if not is_node_ready():
			await ready
		if can_be_colored and sprite.material!= null:
			sprite.material.set_shader_parameter("first_color" , col)
		col_1 = col
var col_2 : Color:
	set(col):
		if not is_node_ready():
			await ready
		if can_be_colored and sprite.material != null:
			sprite.material.set_shader_parameter("second_color" , col)
		col_2 = col
var child:Node2D
var can_be_colored : bool:
	set(val):
		if val :
			sprite.material = ShaderMaterial.new()
			sprite.material.shader = load("res://resource/block.gdshader")
			sprite.material.set_shader_parameter("first_color" , col_1)
			sprite.material.set_shader_parameter("second_color", col_2)
		else:
			sprite.material=null
		can_be_colored=val

var color_1 : Color = Color(1,1,1):set = set_color_1 
var color_2 : Color =Color(1,1,1): set = set_color_2
const groupname : String ="Game_object"
const AreaScript : String ="res://script/Object_area.gd"
#region Editable properties
var zone : Rect2=Rect2(0,0,0,0)
var SelectShape  : Shape2D
#endregion
func set_color_1(color: Color)-> void:
	if can_be_colored:
		col_1 =color
func set_color_2(color: Color)-> void:
	if can_be_colored:
		col_2 =color
func initialize() -> void :
	var scr_entered: Callable = Callable(self,"on_screen_entered")
	var scr_exited : Callable= Callable(self,"on_screen_exited")
	var selectBox : CollisionShape2D=CollisionShape2D.new()
	var selectArea :Area2D =Area2D.new()
	rect=zone
	game_object_ready()
	child=get_child(0)
	screen_entered.connect(scr_entered)
	screen_exited.connect(scr_exited)
	selectBox.shape=SelectShape
	selectArea.add_child(selectBox)
	selectArea.set_script(load(AreaScript))
	add_child(selectArea)
	selectArea.add_to_group(groupname)

func _ready() -> void:
	initialize()

func move(velocity : Vector2)->void :
	position += velocity
@abstract
func game_object_ready() -> void
@abstract func get_save_data() -> Dictionary[String ,Variant]
func set_save_data(data :Dictionary)->void:
	for p:String in data:
		if p != "type":
			set(p,data[p])
func on_screen_entered() -> void:
	child.show()

func on_screen_exited() -> void:
	child.hide()

func rotate_around(point:Vector2,angl:float)->void:
	var offset:Vector2=position-point
	position =point+offset.rotated(angl)
	rotation+=angl
