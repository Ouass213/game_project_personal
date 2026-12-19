@tool
extends Game_Object
class_name Player_spawn

var text :Texture2D=get_texture(ObjectTextures.TEXT_1)
var player:PackedScene=load("res://scene/player.tscn")
# Called when the node enters the scene tree for the first time.
func level_loaded()  -> void:
	var level : Node2D = get_tree().current_scene
	hide()
	var player_node:CharacterBody2D =player.instantiate()
	player_node.position=position
	level.add_child.call_deferred(player_node)
	level.camera.follow_node(player_node)

func game_object_ready() -> void:
	rect=Rect2(-64,-64,128,128)
	selection_shape=Shapes.ONEBYONEBLOCK
	sprite.centered=true
	sprite.texture=text
	sprite.region_enabled=true
	sprite.region_rect=Rect2(0,384,96,96)
	default_col_group_1=ColorGroup.new(Color.WHITE)
	default_col_group_2=ColorGroup.new(Color.WHITE)
	add_child(sprite)
	if get_tree().current_scene.is_in_group("level"):
		get_tree().current_scene.connect("loaded" , level_loaded)

func get_save_data() -> Dictionary[String ,Variant]:
	return {"type":"Player_spawn","position":{"var_type":"Vector2" ,"x":position.x,"y":position.y}}
