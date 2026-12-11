extends Node2D
@export var col:Color = Color(0.1,0.1,0.1)
@export var number :int
@onready var vbox :VBoxContainer=%VBoxContainer
@export var tabs:int
var last_tab:int
var itemSelector:PackedScene=preload("res://scene/IconSelector.tscn")
var icon:Vector2=Global.icon
var icon_file:int=Global.icon_file
var selected_icon:int = int(icon.x/768+icon.y/256)
var selected_tab:int=icon_file
var current_tab:int=icon_file
func _ready()-> void:
	RenderingServer.set_default_clear_color(Color(0,0,0))
	modulate.v=0 # Replace with function body.
	tabs=int(number/16.0)+1
	last_tab=number-16*tabs
	_setup_tab(icon_file)
	_set_icon(current_tab,selected_icon)

func _set_icon(tab:int,current_icon:int)->void:
	for i:int in range(3):
		var sprite:Sprite2D=get_node("CanvasLayer/SubViewportContainer/SubViewport/Sprite2D"+str(i+1))
		sprite.texture=load("res://texture/icon"+str(tab)+".png")
		sprite.region_rect.position=Vector2(i*96+current_icon/8.0,(current_icon%8)*96)

func _setup_tab(tab:int)->void:
	get_tree().call_group("icons","queue_free")
	for j:int in range(2):
		for i:int in range(8):
			if i+j*8<number and tab==tabs:
				vbox.get_child(j).add_child(itemSelector.instantiate())
				for k:int in range(3):
					var sprite:Sprite2D=vbox.get_child(j).get_child(-1).get_child(0).get_child(k)
					sprite.texture=load("res://texture/icon"+str(tab)+".png")
					sprite.region_rect.position.y=96*i
					sprite.region_rect.position.x+=96*j
					if tab==selected_tab and i+j*8==selected_icon:
						sprite.modulate=Color(0.5,0.5,0.5,1)
						sprite.add_to_group("choosed")
	
func _process(delta:float)->void:
	if modulate.v<1:
		RenderingServer.set_default_clear_color(Color(0.4*modulate))
		modulate.v += delta*2

func color1_changed(color: Color) -> void:
	%Sprite2D1.modulate=color

func color2_changed(color: Color) -> void:
	%Sprite2D2.modulate=color
