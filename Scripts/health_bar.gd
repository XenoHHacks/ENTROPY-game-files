extends AnimatedSprite2D

@onready var health_bar: AnimatedSprite2D = $"."

@onready var player: CharacterBody2D = $"../.."

func _ready() -> void:
	health_bar.play("7")

func _process(_delta: float) -> void:
	if player.health == 7:
		health_bar.play("7")
	elif player.health == 6:
		health_bar.play("6")
	elif player.health == 5:
		health_bar.play("5")
	elif player.health == 4:
		health_bar.play("4")
	elif player.health == 3:
		health_bar.play("3")
	elif player.health == 2:
		health_bar.play("2")
	elif player.health == 1:
		health_bar.play("1")
	else:
		health_bar.play("death")
