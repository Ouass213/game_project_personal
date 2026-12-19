extends Node2D
signal loaded
@onready var mode:bool =get_parent().name == "Level_Editor"
var colors_group:Dictionary
var camera : LevelCamera
var camera_exist : bool = false
func load_level_data(path:String)->Dictionary:
	var file:FileAccess=FileAccess.open(path,FileAccess.READ)
	if not FileAccess.file_exists(path):
		return { "B1": [], "B10": [], "B11": [], "B12": [], "B13": [], "B14": [], "B15": [], "B16": [], "B17": [], "B18": [], "B19": [], "B2": [], "B20": [], "B21": [], "B22": [], "B23": [], "B24": [], "B25": [], "B26": [], "B27": [], "B28": [], "B29": [], "B3": [], "B30": [], "B31": [], "B32": [], "B33": [], "B34": [], "B35": [], "B36": [], "B37": [], "B38": [], "B39": [], "B4": [], "B40": [], "B41": [], "B42": [], "B43": [], "B44": [], "B45": [], "B46": [], "B47": [], "B48": [], "B49": [], "B5": [], "B50": [], "B6": [], "B7": [], "B8": [], "B9": [], "F1": [], "F10": [], "F11": [], "F12": [], "F13": [], "F14": [], "F15": [], "F16": [], "F17": [], "F18": [], "F19": [], "F2": [], "F20": [], "F21": [], "F22": [], "F23": [], "F24": [], "F25": [], "F26": [], "F27": [], "F28": [], "F29": [], "F3": [], "F30": [], "F31": [], "F32": [], "F33": [], "F34": [], "F35": [], "F36": [], "F37": [], "F38": [], "F39": [], "F4": [], "F40": [], "F41": [], "F42": [], "F43": [], "F44": [], "F45": [], "F46": [], "F47": [], "F48": [], "F49": [], "F5": [], "F50": [], "F6": [], "F7": [], "F8": [], "F9": [], "P": [{ "position": { "var_type": "Vector2", "x": 528.0, "y": -240.0 }, "type": "Player_spawn" }], "colors_group": { "-1": { "color_copy": false, "value": "ffffff" }, "-2": { "color_copy": false, "value": "000000" }, "-3": { "color_copy": false, "value": "ffffff" } } }
	var json:String=file.get_as_text()
	var json_obj:JSON=JSON.new()
	json_obj.parse(json)
	return json_obj.data
	
func _ready() -> void:
	var level_data:Dictionary=load_level_data("user://test.json")
	#load_level_data("user://test.json")
	for col_group:String in level_data["colors_group"]:
		if not level_data["colors_group"][col_group]["color_copy"]:
			colors_group[col_group]=ColorGroup.new(level_data["colors_group"][col_group]["value"])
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
		for obj:Dictionary in level_data[current_layer.name]:
			var obj_node:Game_Object=get_custom_class(obj.get("type")).new()
			obj_node.set_save_data(obj)
			if obj_node.col_1_int!=-3:
				obj_node.current_col_group_1=colors_group.get(obj_node.col_1_int,ColorGroup.new())
			if obj_node.col_2_int!=-3:
				obj_node.current_col_group_2=colors_group.get(obj_node.col_2_int,ColorGroup.new())
			current_layer.add_child(obj_node)
	if mode ==false :
		camera = LevelCamera.new()
		add_child(camera)
		camera_exist = true
	loaded.emit()
func get_custom_class(clas_name:String)->Script:
	for clas:Dictionary in ProjectSettings.get_global_class_list():
		if clas["class"]==clas_name:
			return load(clas["path"])
	return null
