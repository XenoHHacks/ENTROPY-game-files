extends Area2D

@export var damage: int = 1

func _on_body_entered(body: Node2D) -> void:
	print("Damage!!")
	if body.has_method("take_damage"):
			body.take_damage(damage)

func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()

# func _physics_process(_delta: float) -> void:
# 	for body in get_overlapping_bodies():
# 		if body.has_method("take_damage"):
# 			body.take_damage(damage)
