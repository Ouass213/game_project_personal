extends CharacterBody2D

const JUMP_VELOCITY :float= 1000.0
const ROTATION_SPEED:float=PI*6
const LEAVE_ROTATION_SPEED:float=PI
var was_on_floor :bool=false
var floor_angle:float
var current_slide_speed:float
func _physics_process(delta: float) -> void:
	velocity=get_real_velocity()
	if is_on_floor():
		floor_angle=get_floor_angle()
		if not was_on_floor:
			current_slide_speed=velocity.y
		if Input.is_action_pressed("jump"):
			velocity += get_floor_normal()*JUMP_VELOCITY
			velocity.x*=2
		else:
			apply_floor_snap()
			if abs(floor_angle)>=PI/5:
				velocity=get_floor_normal().rotated(PI/2)*current_slide_speed
			else:
				velocity.y=0
				velocity.x=0
		rotation=move_toward(rotation,floor_angle,ROTATION_SPEED*delta)
		was_on_floor=true
	else :
		velocity += get_gravity() * delta
		rotation=move_toward(rotation,0,LEAVE_ROTATION_SPEED*delta)
		velocity.x=move_toward(velocity.x,0,300*delta)
		was_on_floor=false
	move_and_slide()

func land_on_ground(_body: Node2D) -> void:
	pass

func leave_ground(_body: Node2D) -> void:
	pass
