extends CharacterBody2D
signal player_dead()
signal transform_changed(pos : Vector2)
const JUMP_VELOCITY :float= 1000.0
const ROTATION_SPEED:float=PI*1.5
const LEAVE_ROTATION_SPEED:float=PI
var was_on_floor :bool=false
var current_slide_speed:float
var floor_angle:float
var floor_normal:Vector2

func _ready() -> void:
	velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	velocity=get_real_velocity()
	if is_on_floor():
		floor_normal=get_floor_normal()
		floor_angle=floor_normal.rotated(PI/2).angle()
		if not was_on_floor:
			current_slide_speed=velocity.y
		if Input.is_action_pressed("jump"):
			var jump_vector:Vector2=floor_normal*JUMP_VELOCITY
			if not (jump_vector.normalized().distance_squared_to(up_direction)>2):
				floor_angle=-floor_angle
			if velocity.y>0:
				velocity.y=jump_vector.y
			else:
				velocity +=jump_vector
		else:
			apply_floor_snap()
			velocity=velocity.slide(floor_normal).normalized()*move_toward(velocity.length(),0,abs(sin(floor_angle))*300*delta)
			if velocity.length()<10:
				velocity=Vector2.ZERO
			if rotation!=floor_angle:
				rotation=move_toward(rotation,rotation+angle_difference(rotation,floor_angle),ROTATION_SPEED*delta)
		was_on_floor=true
	else :
		velocity += get_gravity() * delta
		if not was_on_floor:
			rotation=rotate_toward(rotation,0,LEAVE_ROTATION_SPEED*delta)
			apply_floor_snap()
		velocity.x=move_toward(velocity.x,0,300*delta)
		was_on_floor=false
	move_and_slide()

func _notification(what : int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		transform_changed.emit(self.global_position)



func land_on_ground(_body: Node2D) -> void:
	pass

func leave_ground(_body: Node2D) -> void:
	pass

func kill()-> void:
	player_dead.emit()
	self.queue_free()