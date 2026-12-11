extends VisibleOnScreenEnabler2D
var select:bool
@export var scl:Vector2
@onready var parent :Node2D= get_parent()
var root_node:Node2D

func _ready() -> void:
	if parent!=null:
		if !parent.mode:
			root_node=parent
			$Selectbox.queue_free()
		else:
			root_node = get_node("/root/Level_Editor")
	else:
		root_node=parent
		$Selectbox.queue_free()
#delete object
func requeue_free()->void:
	root_node.create_drag.erase(position)
	queue_free()
#move the object
func move_in_editor(value:Vector2)->void:
	var limit_scl:Vector2=scl/2
	var final_pos:Vector2=position+value
	var initial_pos:Vector2=position
	var moved:bool=false
	var create_drag:Array[Vector2] =root_node.create_drag
	if final_pos.x>=-12800+limit_scl.x and final_pos.x<=12800+limit_scl.x:
		position.x=final_pos.x
		moved=true
	if final_pos.y<=limit_scl.y and final_pos.y>=-12800+limit_scl.y:
		position.y=final_pos.y
		moved=true
	if moved:
		create_drag[create_drag.find(initial_pos)]=position
#render optimisation
func _on_screen_entered()->void:
	$StaticBody2D.show()
func _on_screen_exited()->void:
	$StaticBody2D.hide()
#handle selection and deletion
func selectbox_entered(area: Area2D) -> void:
	if area.name=="deletebox":
		requeue_free()
	elif area.name=="selectArea":
		modulate=Color(0,1,0,1)
		add_to_group("selected")
#allow the object to rotate around another object
func rotate_around(point:Vector2,angl:float)->void:
	var offset:Vector2=position-point
	position =point+offset.rotated(angl)
	rotation+=angl
