extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var is_open = false

func _ready() -> void:
	sprite.play("closed")

func open():
	is_open = true
	sprite.play("open")
	$StaticBody2D/CollisionShape2D.disabled = true

func close():
	is_open = false
	sprite.play("closed")
	$StaticBody2D/CollisionShape2D.disabled = false
