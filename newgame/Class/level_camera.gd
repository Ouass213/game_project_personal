extends Camera2D

class_name LevelCamera

var following : bool = false
var node_following : Node2D

func following_node_transform_changed(pos : Vector2)-> void:
    self.position = pos

func follow_node(node : Node2D)-> void:
    if node!= null:
        node_following = node
        following = true
        node.set_notify_transform(true)
        node.connect("transform_changed" , following_node_transform_changed)

func unfollow_node() -> void:
    node_following.disconnect("transform_changed", following_node_transform_changed)
    following = false
    node_following = null