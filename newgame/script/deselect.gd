extends TouchScreenButton

func _on_released() -> void:
	get_tree().set_group("selected","modulate",Color.WHITE)
	get_tree().call_group("selected","remove_from_group","selected")
