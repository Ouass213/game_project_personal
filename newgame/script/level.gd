extends Node2D
@export var level_data:LevelSaveData=LevelSaveData.new()
@onready var mode:bool =get_parent().name == "Level_Editor"
var colors_group:Dictionary

func _ready() -> void:
	colors_group=level_data.data["colors_group"]
	print(level_data.data)
	for n:int in range(-50,51):
		var current_layer:CanvasLayer =CanvasLayer.new()
		if n <0:
			current_layer.name="B"+str(-n)
		elif n==0:
			current_layer.name="P"
		else:
			current_layer.name="F"+str(n)
		current_layer.layer=n
		current_layer.follow_viewport_enabled=true
		add_child(current_layer)
		for obj:Dictionary in level_data.data[current_layer.name]:
			var obj_node:Game_Object=get_custom_class(obj.get("type")).new()
			obj_node.set_save_data(obj)
			if obj_node.col_1_int!=-3:
				obj_node.current_col_group_1=colors_group.get(obj_node.col_1_int,ColorGroup.new())
			if obj_node.col_2_int!=-3:
				obj_node.current_col_group_2=colors_group.get(obj_node.col_2_int,ColorGroup.new())
			current_layer.add_child(obj_node)
func get_custom_class(clas_name:String)->Script:
	for clas:Dictionary in ProjectSettings.get_global_class_list():
		if clas["class"]==clas_name:
			return load(clas["path"])
	return null
