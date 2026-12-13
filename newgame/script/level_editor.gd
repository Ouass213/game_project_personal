extends Node2D
#region Variables
@export_group("Parameters")
@export var col:Color =Color(0,0,0,1)
@export var zoom_speed :float =0.1
@export var pan_speed :float =1.0
@export var board_size:Rect2
@export var cell_size:Vector2i
@export_group("Nodes")
@export var camera:Camera2D 
@export var level:Node2D 
@export var select_box:ColorRect
@export var del_box:Area2D 
@export var select_shape:CollisionShape2D 
@export var verify_shape:CollisionShape2D 
@export var delete_button :Control
@export var create_button :Control
@export var edit_button:Control
@export var pan_button :Control
@export var multi_select_button :Button
@export var debug_label :Label
@export var edit_options : ScrollContainer
@export var choose_option : TabContainer
@export var canvas_layer:CanvasLayer
@export var color_panel: PackedScene
@export var scale_visuals:ReferenceRect
@export var size_button:Button
@export var scale_line_x:Line2D
@export var scale_line_y:Line2D
@export var scale_vertex_x: TextureButton
@export var scale_vertex_y: TextureButton
@onready var tree:SceneTree=get_tree()
var selected_nodes:Array[Node]
var keep_select:bool=false
var world_pos:Vector2
var current_obj:int =0
var begin_sel:Vector2
var create_drag :Array[Vector2]
var test:Vector2
var mode: int =1:set =set_mode
var touch_points:Dictionary={}
var start_dist: float
var start_zoom :Vector2
var node_selected:int=0
var first_node:Node2D
var node_property:Dictionary
var was_overlayed:bool=false
const selected_color : Color = Color(0,1,0)
const transparent_black:Color=Color(0,0,0,0.2)
const invisible :Color=Color(0,0,0,0)
const gr :Color=Color(0.5,0.5,0.5,1)
const world_limit:int=12800
const camera_min:float=0.3
const camera_max:float=10
const grid_size :int=96
const grid_line_width : float = -1.0
const grid_line_antilias: bool = 1
const black : Color = Color.BLACK
const selected:String="selected"
const UI_limit : int= 810
const clone_flag :int=0b0101
const object_group_name : String = "Game_object"
const in_selection_area :String = "in_select_area"
const recreate_flag : int = 0b0100
var selected_class:String = ""
var selected_node:Game_Object
var color_panel_node:Control
var current_layer:int=51
var multi_select:bool=false
func get_camera_rect() -> Rect2:
	var viewport_size :Vector2= camera.get_viewport().get_visible_rect().size
	var top_left:Vector2=camera_to_world_pos(Vector2.ZERO)
	var bottom_right:Vector2 = camera_to_world_pos(viewport_size)
	return Rect2(top_left, bottom_right - top_left)
#endregion
#create the grid 
func _draw() -> void:
	var p : Vector2 = get_global_mouse_position()
	draw_circle(p,6.0 , Color.RED)
	var local_clr : Color = black
	var local_width : float = grid_line_width
	var local_grid_size: int = grid_size
	var local_antialias : bool = grid_line_antilias
	var local_cam_pos : Vector2i = camera.get_screen_center_position().round()
	var camera_half_size :Vector2i = (get_camera_rect().size/2).round()
	var cam_start: Vector2i = local_cam_pos-camera_half_size
	var cam_end : Vector2i = local_cam_pos+ camera_half_size
	var start_drawing_position : Vector2i = Vector2i(cam_start.x-(cam_start.x % local_grid_size)-local_grid_size,cam_start.y-(cam_start.y% local_grid_size)-local_grid_size)
	var end_drawing_position : Vector2i = Vector2i(cam_end.x-(cam_end.x % grid_size)+local_grid_size,cam_end.y-(cam_end.y% grid_size)+local_grid_size)
	if end_drawing_position.y > 0 : end_drawing_position.y = 0
	for i: int in range(start_drawing_position.x, end_drawing_position.x+1, local_grid_size):
		draw_line(Vector2(i, start_drawing_position.y) ,Vector2(i, end_drawing_position.y), local_clr, local_width, local_antialias)
		draw_line(Vector2(i-local_grid_size/2.0, start_drawing_position.y) ,Vector2(i-local_grid_size/2.0, end_drawing_position.y), transparent_black, local_width, local_antialias)
	for i: int in range(start_drawing_position.y, end_drawing_position.y+1, local_grid_size):
		draw_line(Vector2(start_drawing_position.x,i),Vector2(end_drawing_position.x,i), local_clr, local_width, local_antialias)
		draw_line(Vector2(start_drawing_position.x,i-local_grid_size/2.0),Vector2(end_drawing_position.x,i-local_grid_size/2.0), transparent_black, local_width, local_antialias)


func select_object(path:String,properties:Dictionary)-> void:
	node_property=properties
	selected_class=path

func _ready() -> void:
	pass
	while true : 
		await tree.create_timer(0.5).timeout
		queue_redraw()

#region Input functions
#create an object
func create(used_properties:Dictionary,used_class:String) ->Game_Object:
	var new_obj :Game_Object= load(used_class).new()
	for property:String in used_properties:
		new_obj.set(property, used_properties[property])
	return new_obj
#translate the input position in the screen to the scene position
func camera_to_world_pos(input:Vector2)->Vector2:
	return (camera.get_viewport().get_canvas_transform()).affine_inverse()*input
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		world_pos=camera_to_world_pos(event.position)
		handle_touch(event)
	elif event is InputEventScreenDrag:
		world_pos=camera_to_world_pos(event.position)
		handle_drag(event)
#main touch input
func handle_touch(event:InputEventScreenTouch)->void:
	selected_nodes=get_tree().get_nodes_in_group(selected)
	select_shape.disabled=true
	if event.pressed:
		touch_points[event.index]= event.position
		if mode==2 and touch_points.size()==1:
			begin_sel=world_pos
			select_box.position=begin_sel
			if multi_select:
				select_box.size = Vector2.ZERO
				select_box.show()
			else:select_box.size=Vector2.ONE
			verify_shape.shape.size = select_box.size

		elif mode ==4 and touch_points.size()==1:
			del_box.process_mode=Node.PROCESS_MODE_INHERIT
			del_box.position=world_pos
	else:
		if not was_overlayed:
			if mode==2 and touch_points.size()==1:
				handle_selection(bool(node_selected),multi_select)
			elif mode ==4 and touch_points.size()==1:
				del_box.process_mode=Node.PROCESS_MODE_DISABLED
			touch_points.erase(event.index)
			create_drag.clear()
		else:was_overlayed=false
	if touch_points.size()==2:
		var touch_point_pos:Array=touch_points.values()
		start_dist =touch_point_pos[0].distance_to(touch_point_pos[1])
		start_zoom=camera.zoom
	elif touch_points.size() <2:
		start_dist =0

func handle_drag(event:InputEventScreenDrag) -> void:
	touch_points[event.index]=event.position
	if touch_points.size()==1:
		#drag the camera position
		if mode ==1:
			camera.position-=event.relative*pan_speed/camera.zoom
			limit_camera()
		else:
			#select object
			if mode==2:
				var current_pos:Vector2 =world_pos
				if multi_select:
					select_box.show()
					if begin_sel.x<current_pos.x:
						select_box.position.x=begin_sel.x
						select_box.size.x = current_pos.x-begin_sel.x
					else:
						select_box.position.x=current_pos.x
						select_box.size.x = begin_sel.x-current_pos.x
					if begin_sel.y<current_pos.y:
						select_box.position.y=begin_sel.y
						select_box.size.y = current_pos.y-begin_sel.y
					else:
						select_box.position.y=current_pos.y
						select_box.size.y = begin_sel.y-current_pos.y
					verify_shape.shape.size=select_box.size
				else:
					select_box.position=current_pos
			# create the selected object
			elif mode==3:
				test =((world_pos)/grid_size).floor()*grid_size+Vector2(48,48)
				if !create_drag.has(test):
					if selected_class != "":
						var tempopary_node :Game_Object = create(node_property,selected_class)
						tempopary_node.position=test
						level.get_child(current_layer).add_child(tempopary_node)
						create_drag.append(test)
			# delete objects
			else:
				if touch_points.size()==1:
					del_box.position=world_pos
	#zoom or dezoom
	elif touch_points.size() == 2:
		var touch_point_pos:Array=touch_points.values()
		var current_dist :float=touch_point_pos[0].distance_to(touch_point_pos[1])
		var zoom_factor :float= start_dist / current_dist 
		camera.zoom =start_zoom/zoom_factor
		limit_zoom()
#limit the camera pan and zoom
func limit_camera()->void:
	if camera.position.y>0:
		camera.position.y =0
	elif camera.position.y<-world_limit:
		camera.position.y = -world_limit
	if camera.position.x < -world_limit:
		camera.position.x = -world_limit
	elif camera.position.x >world_limit:
		camera.position.x =world_limit

func limit_zoom()->void:
	if camera.zoom.x <camera_min:
		camera.zoom=Vector2.ONE*camera_min
	if camera.zoom.x > camera_max:
		camera.zoom=Vector2.ONE*camera_max
#endregion

#region Mode buttons
#select mode
func on_pan_button_released(event:InputEvent)->void:
	if event is InputEventScreenTouch:
		var evt:InputEventScreenTouch= event
		if not evt.pressed:
			set_mode(1)
func _on_edit_button_released(event:InputEvent)->void: 
	if event is InputEventScreenTouch:
		var evt:InputEventScreenTouch= event
		if not evt.pressed:
			set_mode(2)
func _on_create_button_released(event:InputEvent)->void:
	if event is InputEventScreenTouch:
		var evt:InputEventScreenTouch= event
		if not evt.pressed:
			set_mode(3)

func _on_delete_button_released(event:InputEvent) -> void:
	if event is InputEventScreenTouch:
		var evt:InputEventScreenTouch= event
		if not evt.pressed:
			set_mode(4)

#select the objects
func handle_selection(any_node_selected:bool,multi:bool) -> void :
	if any_node_selected :
		if multi:
			tree.call_group(in_selection_area,  "select" , selected)
			update_scale_ui()
		else:
			deselect()
			tree.get_first_node_in_group(in_selection_area).select(selected)
			update_scale_ui()
	select_box.hide()
func scale_x_value_changed(old_value: float, new_value: float, base_vector:Vector2) -> void:
	var scale_offset:float=new_value/old_value
	var points :PackedVector2Array = scale_line_x.points
	var theta : float = base_vector.angle()
	var center_pos :Vector2 =  scale_visuals.position
	points[1]=scale_vertex_x.position+Vector2(48,48)
	scale_line_x.points = points
	for obj:Game_Object in tree.get_nodes_in_group(selected):
		obj.transform = obj.transform.translated(-center_pos).rotated(-theta).scaled(Vector2(scale_offset , 1)).rotated(theta).translated(center_pos)

func scale_y_value_changed(old_value: float, new_value: float,base_vector:Vector2) -> void:
	var scale_offset:float=new_value/old_value
	var points :PackedVector2Array = scale_line_y.points
	var theta : float = base_vector.angle()
	var center_pos :Vector2 =  scale_visuals.position
	points[1]=scale_vertex_y.position+Vector2(48,48)
	scale_line_y.points = points
	for obj:Game_Object in tree.get_nodes_in_group(selected):
		obj.transform = obj.transform.translated(-center_pos).rotated(-theta).scaled(Vector2(scale_offset , 1)).rotated(theta).translated(center_pos)

#endregion
#region Other buttons

func verify_area_entered(area: Area2D) -> void:
	if area.is_in_group(object_group_name):
		node_selected+=1
		area.add_to_group(in_selection_area)

func verify_area_exited(area: Area2D) -> void:
	if area.is_in_group(object_group_name):
		node_selected-=1
		area.remove_from_group(in_selection_area)

func del_selected_pressed(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var evt:InputEventScreenTouch=event
		if not evt.pressed:
			for node:Game_Object in get_tree().get_nodes_in_group("selected") as Array[Game_Object]:
				if node is not Player_spawn:node.queue_free()

func deselect() -> void:
	tree.set_group(selected,"selected",false)
	tree.call_group(selected,"remove_from_group",selected)
	
func deselect_button_pressed(event:InputEvent)->void:
	if event is InputEventScreenTouch :
		var evt :InputEventScreenTouch = event 
		if !evt.pressed:
			size_button.button_pressed=false
			deselect()
#endregion
func set_mode(mod:int)->void:
	match mod:
		1:
			pan_button.modulate=gr
		2:
			edit_button.modulate=gr
			multi_select_button.process_mode=Node.PROCESS_MODE_ALWAYS
			multi_select_button.show()
			edit_options.show()
			edit_options.process_mode=Node.PROCESS_MODE_ALWAYS
		3:
			create_button.modulate=gr
			choose_option.show()
			choose_option.process_mode=Node.PROCESS_MODE_INHERIT
		4:
			delete_button.modulate=gr
#region If conbination
	if mod !=1:
		pan_button.modulate=Color.WHITE
	if mod!=2:
		edit_button.modulate=Color.WHITE
		multi_select_button.hide()
		keep_select=false
		multi_select_button.process_mode=Node.PROCESS_MODE_DISABLED
		edit_options.hide()
		edit_options.process_mode=Node.PROCESS_MODE_DISABLED
	if mod!=3:
		create_button.modulate=Color.WHITE
		choose_option.hide()
		choose_option.process_mode=Node.PROCESS_MODE_DISABLED
	if mod !=4:
		delete_button.modulate=Color.WHITE
	mode=mod
#Change the object color if the value changed
func obj_color_changed(color : Color,color_channel: int) -> void:
	for node:Node in selected_nodes:
		if node.can_be_colored:
			if color_channel ==1 :
				node.set_color_1(color)
			else: 
				node.set_color_2(color)
#endregion


func change_color_input(event: InputEvent) -> void:
	var input_pressed:bool=false
	if event is InputEventMouseButton :
		var evt :InputEventMouseButton=event
		input_pressed =(evt.button_mask==1 and not evt.pressed)
	elif event is InputEventScreenTouch:
		var evt :InputEventScreenTouch =event
		input_pressed= not evt.pressed
	if input_pressed:
		color_panel_node=color_panel.instantiate()
		color_panel_node.color_panel_closed.connect(close_color_panel)
		color_panel_node.new_colors_group = level.colors_group
		var first_selected:Game_Object=tree.get_first_node_in_group(selected)
		if first_selected != null:
			color_panel_node.current_button_1 = first_selected.col_1_int
			color_panel_node.current_button_2=first_selected.col_2_int
		canvas_layer.add_child(color_panel_node)
		set_process_input(false)
		del_box.process_mode=Node.PROCESS_MODE_DISABLED
		touch_points.clear()
		create_drag.clear()
		select_box.hide()
		was_overlayed=true

func close_color_panel()->void:
	level.colors_group=color_panel_node.new_colors_group.duplicate()
	if color_panel_node.changed_1 :
		tree.set_group(selected,"current_col_group_1",level.colors_group.get(color_panel_node.current_button_1,ColorGroup.new(Color.WHITE)))
		tree.set_group(selected,"col_1_int",color_panel_node.current_button_1)
	if color_panel_node.changed_2:
		tree.set_group(selected,"current_col_group_2",level.colors_group.get(color_panel_node.current_button_2,ColorGroup.new(Color.WHITE)))
		tree.set_group(selected,"col_2_int",color_panel_node.current_button_2)
	color_panel_node.queue_free()
	set_process_input(true)


func save_data() -> void:
	var level_data:Dictionary={}
	for n:int in range(101):
		var layer:CanvasLayer=level.get_child(n)
		var obj_in_layer:Array[Dictionary]
		for obj:Game_Object in layer.get_children():
			obj_in_layer.append(obj.get_save_data())
		level_data[str(layer.name)]=obj_in_layer
	level_data["colors_group"]={}
	for col_group:String in level.colors_group:
		var col_group_dic:Dictionary={}
		var color_copy:bool=level.colors_group[col_group].color_copy
		col_group_dic["color_copy"]=color_copy
		if color_copy:
			col_group_dic["copied_color"]=level.colors_group[col_group].copied_color
			col_group_dic["h_mod"]=level.colors_group[col_group].h_modifier
			col_group_dic["s_mod"]=level.colors_group[col_group].s_modifier
			col_group_dic["v_mod"]=level.colors_group[col_group].v_modifier
		else:
			col_group_dic["value"]=level.colors_group[col_group].color.to_html(false)
		level_data["colors_group"][col_group]=col_group_dic
	var file:FileAccess=FileAccess.open("user://test.json",FileAccess.WRITE)
	if file:
		var json_text:String=JSON.stringify(level_data, "\t")
		file.store_string(json_text)
	file.close()

func get_layer(n:int)->CanvasLayer:
	if n>=0 and n <=100:
		return level.get_child(n)
	return 

func _on_spin_box_value_changed(value: float) -> void:
	for objet:Node in get_layer(current_layer).get_children():
		objet.modulate.a=0.5
		objet.selectBox.disabled=true
	current_layer=int(value)+50
	for objet :Node in get_layer(current_layer).get_children():
		objet.modulate.a=1
		objet.selectBox.disabled=false


func _level_loaded() -> void:
	for i:int in range(101):
		if i != current_layer:
			for node:Node in get_layer(i).get_children():
				node.modulate.a=0.5
				node.selectBox.disabled=true



func toggle_multi_select(toggled_on: bool) -> void:
	multi_select=toggled_on


func toggle_size_button(toggled_on: bool) -> void:
	if !tree.get_node_count_in_group(selected) and toggled_on:
		size_button.set_pressed_no_signal(false)
	else:
		scale_visuals.visible=toggled_on
		scale_vertex_x.disabled=not toggled_on
		scale_vertex_y.disabled=not toggled_on


func update_scale_ui() -> void:
	var sel_count:int =tree.get_node_count_in_group(selected)
	if sel_count==1:
		var object : Game_Object  = tree.get_first_node_in_group(selected)
		scale_visuals.global_position=object.global_position
		var base_x :Vector2= (Vector2(48,0)*object.scale).rotated(object.rotation)
		var base_y: Vector2= (Vector2(0,48)*object.scale).rotated(object.rotation)
		scale_line_x.points = PackedVector2Array([Vector2(0,0),base_x])
		scale_vertex_x.position=base_x-Vector2(48,48)
		scale_vertex_x.base_vector=base_x
		scale_line_y.points=PackedVector2Array([Vector2(0,0),base_y])
		scale_vertex_y.position=base_y-Vector2(48,48)
		scale_vertex_y.base_vector=base_y
	elif sel_count>1:
		var min_x:float=INF
		var min_y:float=INF
		var max_x:float=-INF
		var max_y:float=-INF
		var objects_angles : Dictionary[float,int] = {}
		var objects_positions : Array[Vector2] = []
		var sum : Vector2 = Vector2(0,0) 
		var count : int =0
		for obj:Game_Object in tree.get_nodes_in_group(selected):
			var obj_pos:Vector2=obj.global_position
			sum += obj_pos
			count += 1
			objects_positions.append(obj_pos)
			if obj.rotation in objects_angles:
				objects_angles[obj.rotation]+=1
			else:
				objects_angles[obj.rotation]=1
		var center:Vector2=sum/count
		var most_appearance : int = objects_angles.values().max()
		var angle :float = objects_angles.find_key(most_appearance)
		for pos : Vector2 in objects_positions:
			var obj_pos : Vector2 = (pos-center).rotated(-angle)
			if obj_pos.x>max_x:
				max_x=obj_pos.x
			if obj_pos.x<min_x:
				min_x=obj_pos.x
			if obj_pos.y>max_y:
				max_y=obj_pos.y
			if obj_pos.y<min_y:
				min_y=obj_pos.y
		var base_x : Vector2 =Vector2(max_x*cos(angle),max_x*sin(angle))
		var base_y : Vector2 = Vector2(-max_y*sin(angle),max_y*cos(angle))
		scale_visuals.global_position=center
		scale_line_x.points = PackedVector2Array([Vector2(0,0),base_x])
		scale_vertex_x.position=base_x-Vector2(48,48)
		scale_vertex_x.base_vector=base_x
		scale_line_y.points=PackedVector2Array([Vector2(0,0),base_y])
		scale_vertex_y.position=base_y+Vector2(-48,-48)
		scale_vertex_y.base_vector=base_y
