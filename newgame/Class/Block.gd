@tool
extends Game_Object
class_name Block

#region Editable properties

@export var texture:Texture2D
@export var region:Rect2
@export var box :Shape2D
@export var centered :bool
#endregion object initialisation
func game_object_ready() -> void:
	default_col_group_1=ColorGroup.new(Color.BLACK)
	default_col_group_2=ColorGroup.new(Color.WHITE)
	can_be_colored=true
	if current_col_group_1==null:
		current_col_group_1=default_col_group_1
	if current_col_group_2==null:
		current_col_group_2=default_col_group_2
	color_1 =col_1
	color_2 = col_2
	var body :CharacterBody2D=CharacterBody2D.new()
	var shape : CollisionShape2D=CollisionShape2D.new()
	sprite.centered=centered
	sprite.region_enabled=true if region else false
	sprite.region_rect=region
	sprite.texture=texture
	shape.shape=box
	body.collision_mask=0
	body.add_child(shape)
	body.add_child(sprite)
	add_child(body)

func get_save_data() -> Dictionary[String ,Variant]:
	return {"type":"Block","col_1_int":col_1_int,"col_2_int":col_2_int,"texture":texture,"region":region,"centered":centered,"SelectShape":SelectShape,"zone":zone,"box":box,"position":position,"rotation":rotation,"scale":scale}
