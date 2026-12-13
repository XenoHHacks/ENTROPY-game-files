extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var is_flipped = false

func _ready():
	sprite.play("not_flipped")

func flip():
	is_flipped = !is_flipped
	sprite.play("flip")
	
	await get_tree().create_timer(1).timeout
	
	if is_flipped:
		sprite.play("flipped")
	else:
		sprite.play("not_flipped")
