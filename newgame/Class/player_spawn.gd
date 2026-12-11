@tool
extends Game_Object
class_name Player_spawn

var text :Texture2D=load("res://texture/object.png")
var player:PackedScene=load("res://scene/player.tscn")
# Called when the node enters the scene tree for the first time.
func game_object_ready() -> void:
	rect=Rect2(-64,-64,128,128)
	SelectShape=RectangleShape2D.new()
	SelectShape.size=Vector2(96,96)
	sprite.centered=true
	sprite.texture=text
	sprite.region_enabled=true
	sprite.region_rect=Rect2(0,384,96,96)
	default_col_group_1=ColorGroup.new(Color.WHITE)
	default_col_group_2=ColorGroup.new(Color.WHITE)
	add_child(sprite)
	if get_tree().current_scene.is_in_group("level"):
		var player_node:CharacterBody2D =player.instantiate()
		player_node.position=position
		get_tree().current_scene.add_child.call_deferred(player_node)
func get_save_data() -> Dictionary[String ,Variant]:
	return {"type":"Player_spawn","position":position}
