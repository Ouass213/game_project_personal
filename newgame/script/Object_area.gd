extends Area2D
@onready var parent:Game_Object = get_parent()

func _ready() -> void:
	area_entered.connect(_area_entered)
func select(select_group:String) -> void:
	parent.add_to_group(select_group)
	parent.selected = true

func _area_entered(area:Area2D)->void:
	if area.name=="deletebox":if parent is not Player_spawn:parent.queue_free()
