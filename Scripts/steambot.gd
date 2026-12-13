extends CharacterBody2D

@export var speed: float = 40.0
@export var max_block = 5

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

signal block_changed(new_block: int)
signal block_broken

var block_meter: int = max_block
var is_block_broken = false
var is_parrying = false
var is_stunned = false
var is_dying = false

# ------------------------------------------------------------
func _ready() -> void:
	block_meter = max_block
# -------------------------------------------------------------
func _physics_process(delta: float) -> void:

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	var direction = Input.get_axis("left", "right")
	if direction < 0:
		sprite.flip_h = true
	elif direction > 0:
		sprite.flip_h = false
		speed = 60.0


	velocity.x = speed
	move_and_slide()
# -------------------------------------------------------------
func take_damage(amount: int) -> void:
	block_meter = max(block_meter - amount, 0)
	block_changed.emit(block_meter)
	
	if block_meter <= 0:
		block_broken.emit()
		is_block_broken = true
		stun()
# -------------------------------------------------------------
func parry():
	sprite.play("parry")
	is_parrying = true
	await get_tree().create_timer(0.5).timeout
	is_parrying = false
	sprite.play("idle")
# -------------------------------------------------------------
func stun():
	is_stunned = true
	sprite.play("stunned")
	await get_tree().create_timer(1.2).timeout
	is_stunned = false
# -------------------------------------------------------------
func die():
	sprite.play("death")
	is_dying = true
	timer.start()
# ------------------------------------------------------------
func _on_timer_timeout() -> void:
		if is_dying == true:
			queue_free()
# ------------------------------------------------------------
