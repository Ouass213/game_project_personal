extends Game_Object
class_name Hazards

#region Editable properties
var text_id:ObjectTextures=ObjectTextures.TEXT_1
var texture:Texture2D
var shape_pos : Vector2 = Vector2.ZERO
@export var region:Rect2
@export var box :Variant
@export var centered :bool
@export var is_polygon:bool=false
#endregion object initialisation
#detect thing by mr spike
func area_detect_body(body:Node2D)-> void:
	print("thing detected by mr spike")
	if body is CharacterBody2D:
		if body.collision_layer ==2:
			print("omfg its the player its the player")
			body.kill()
func game_object_ready() -> void:
	texture=get_texture(text_id)
	default_col_group_1=ColorGroup.new(Color.BLACK)
	default_col_group_2=ColorGroup.new(Color.WHITE)
	can_be_colored=true
	if current_col_group_1==null:
		current_col_group_1=default_col_group_1
	if current_col_group_2==null:
		current_col_group_2=default_col_group_2
	color_1 =col_1
	color_2 = col_2
	var death_box :Area2D = Area2D.new()
	var shape:Node2D
	if not is_polygon:
		shape =CollisionShape2D.new()
	else:
		shape =CollisionPolygon2D.new()
	sprite.centered=centered
	sprite.region_enabled=true if region else false
	sprite.region_rect=region
	sprite.texture=texture
	if not is_polygon:
		shape.shape=get_shape(box)
	else:
		shape.polygon=box
	death_box.collision_mask = 2
	death_box.collision_layer = 0
	death_box.body_entered.connect(area_detect_body)
	death_box.add_child(sprite)
	death_box.add_child(shape)
	add_child(death_box)

func get_save_data() -> Dictionary[String ,Variant]:
	return {"type":"Hazards",
	"col_1_int":col_1_int,
	"col_2_int":col_2_int,
	"text_id":{"var_type":"ObjectTexture","id":text_id},
	"region":{"var_type":"Rect2","x":region.position.x,"y":region.position.y,"width":region.size.x,"height":region.size.y},
	"centered":centered,
	"zone":{"var_type":"Rect2","x":zone.position.x,"y":zone.position.y,"width":zone.size.x,"height":zone.size.y},
	"box":{"var_type":"Vec2Array","value":Array(box).map(func(Vector:Vector2)->Dictionary:return {"x":Vector.x,"y":Vector.y})} if is_polygon else {"var_type": "Shape","id":box},
	"position":{"var_type":"Vector2" ,"x":position.x,"y":position.y},
	"rotation":rotation,
	"scale":{"var_type":"Vector2" ,"x":scale.x,"y":scale.y},
	"is_polygon":is_polygon,
	"selection_shape":{"var_type":"Shape", "id":selection_shape},
	"shape_pos" : {"var_type": "Vector2" , "x":shape_pos.x , "y": shape_pos.y}
}
