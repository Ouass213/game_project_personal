extends TouchScreenButton
@onready var root_node : Node = get_tree().root.get_child(1)
@onready var tchAnim : Curve = root_node.tchAnim
var x :float = 0 
var exit:float=false
@export var next_scene:String
# Called when the node enters the sce


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta:float)->void:
	exit= root_node.exit
	if is_pressed() and not exit:
		if x<1:
			x += delta *4
			scale = Vector2(1-tchAnim.sample(x)/2,1-tchAnim.sample(x)/2)
	else:
		scale = Vector2(1,1)
		x=0

func released()->void:
	if !exit:
		root_node.scene=next_scene
		root_node.exit=true
