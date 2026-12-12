extends TextureButton
signal scale_value_changed(old:float,new:float,b_vect : Vector2)
var base_vector:Vector2=Vector2(0,48)
var value:float=1:
	set(val):
		scale_value_changed.emit(value,val , base_vector)
		value=val
@export var debug_label:Label
var drag:bool=false
func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.index==0:
			drag=event.pressed
	elif event is InputEventScreenDrag and not disabled:
		if drag and event.index==0:
			var normalized_base:Vector2 =base_vector.normalized()
			var vel:Vector2=normalized_base*(event.relative.length()*cos(normalized_base.angle_to(event.relative)))
			var new_value : float  = value+(vel.length()/base_vector.length())*sign(cos(normalized_base.angle_to(event.relative)))
			if new_value> 0.1:
				position+=vel
				value = new_value

