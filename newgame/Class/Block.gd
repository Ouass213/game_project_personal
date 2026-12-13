@tool
extends Game_Object
class_name Block

#region Editable properties
var text_id:ObjectTextures=ObjectTextures.TEXT_1
var texture:Texture2D
var shape_pos : Vector2 =Vector2.ZERO
@export var region:Rect2
@export var box :Variant
@export var centered :bool
@export var is_polygon:bool=false
#endregion object initialisation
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
	var body :CharacterBody2D=CharacterBody2D.new()
	var shape:Node2D
	if not is_polygon:
		shape =CollisionShape2D.new()
	else:
		shape =CollisionPolygon2D.new()
	shape.position = shape_pos
	sprite.centered=centered
	sprite.region_enabled=true if region else false
	sprite.region_rect=region
	sprite.texture=texture
	if not is_polygon:
		shape.shape=get_shape(box)
	else:
		shape.polygon=box
	body.collision_mask=0
	body.add_child(shape)
	body.add_child(sprite)
	add_child(body)

func get_save_data() -> Dictionary[String ,Variant]:
	return {"type":"Block",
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
