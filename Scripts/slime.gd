extends Node2D

@onready var ray_cast_r: RayCast2D = $RayCastR
@onready var ray_cast_l: RayCast2D = $RayCastL
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var speed: float = 40.0
@export var idle_time := Vector2(1.0, 3.0)   # min, max seconds
@export var walk_time := Vector2(1.0, 2.5)

enum State { IDLE, WALK }
var state: State = State.IDLE
var direction := Vector2.ZERO

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if ray_cast_l.is_colliding():
		animated_sprite.flip_h = false
		direction = 1
	if ray_cast_r.is_colliding():
		animated_sprite.flip_h = true
		direction = -1
	
	position.x += direction * speed * delta
	
