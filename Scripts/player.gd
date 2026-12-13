extends CharacterBody2D

const SPEED = 160.0
const JUMP_VELOCITY = -280.0
const ACCEL = 1100
const COYOTE_TIME = 0.25

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

@export var max_health: int = 7
@export var invincibility_time: float = 1.0
@export var attacking = false
@export var parrying = false

signal health_changed(new_health: int)
signal died

var stunned = false
var health: int = max_health
var can_take_damage = true
var _flash_tween: Tween
var _anim_before_hit: StringName
var coyote = COYOTE_TIME

# ----------------------------------------------------------|
func _physics_process(delta: float) -> void:
	# gravity
	if !is_on_floor():
		velocity += get_gravity() * delta

	# jump
	if is_on_floor():
		coyote = COYOTE_TIME
	else:
		coyote -= delta

	# jump only if coyote window is open
	if Input.is_action_just_pressed("up") and coyote > 0.0:
		velocity.y = JUMP_VELOCITY
		coyote = 0.0  # use it up so you can't jump again in the air
	
	# Get the input direction: -1, 0, 1
	var direction = Input.get_axis("left", "right")
	
	# Sprite Direction Flip
	if direction < 0:
		animated_sprite.flip_h = true
		$AttackArea.scale.x = abs($AttackArea.scale.x) * -1
	elif direction > 0:
		animated_sprite.flip_h = false
		$AttackArea.scale.x = abs($AttackArea.scale.x) * 1
	
	# Animations
	if !attacking:
		if is_on_floor():
			if direction == 0:
				animated_sprite.play("idle")
			else:
				animated_sprite.play("walk")
		elif is_instance_valid("CollisionShape2D"):
			animated_sprite.play("hit")
		elif not is_instance_valid("CollisionShape2D"):
			animated_sprite.play("death")
		
	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, direction * SPEED, ACCEL * delta)
	
	move_and_slide()
# ----------------------------------------------------------
func _input(event: InputEvent) -> void:
	if !attacking and !stunned:
		if Input.is_action_just_pressed("attack"):
			attack()
		elif Input.is_action_just_pressed("heavy_attack"):
			heavy_attack()
		elif Input.is_action_just_pressed("thrust"):
			thrust()
		elif Input.is_action_just_pressed("ENTROPY"):
			ENTROPY()
		elif Input.is_action_just_pressed("parry"):
			parry()
		elif Input.is_action_just_pressed("interact"):
			interact()
	if event is InputEventKey:
		if event.is_action("left"):
			if event.pressed and not event.echo:
				print("left")
			elif event.is_released():
				print("left (released)")
		if event.is_action("right"):
			if event.pressed and not event.echo:
				print("right")
			elif event.is_released():
				print("right (released)")
		if event.is_action("down"):
			if event.pressed and not event.echo:
				print("down")
			elif event.is_released():
				print("down (released)")
		if event.is_action("up"):
			if event.pressed and not event.echo:
				print("up")
			elif event.is_released():
				print("up (released)")
# ----------------------------------------------------------|
func _ready() -> void:
	health = max_health
	
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://Shaders/flash.gdshader")
	$AnimatedSprite2D.material = mat
	
	$AnimatedSprite2D.animation_finished.connect(_on_sprite_animation_finished)
# ------------------------------------------------
func take_damage(amount: int) -> void:
	if parrying == false: 
		if can_take_damage == true:
			health -= amount
			health_changed.emit(health)
			print(health)
		
			if health <= 0:
				die()
			else:
				flash()
	else:
		var overlapping_objects = $AttackArea.get_overlapping_areas()
	
		for area in overlapping_objects:
			var parent = area.get_parent()
			if parent == self:
				continue
			if parent.has_method("take_damage"):
				if can_take_damage == true:
					parent.take_damage(7)
				if parent.has_method("stun"):
					parent.stun()
					return
# -----------------------------------------------
func attack():
	var overlapping_objects = $AttackArea.get_overlapping_areas()
	
	for area in overlapping_objects:
		var parent = area.get_parent()
		if parent == self:
				continue
		if parent.has_method("take_damage"):
			parent.take_damage(2)
			print("Light Attack!")
	
	attacking = true
	animated_sprite.play("light")
# ------------------------------------------------
func heavy_attack():
	var overlapping_objects = $AttackArea.get_overlapping_areas()
	
	for area in overlapping_objects:
		var parent = area.get_parent()
		if parent == self:
				continue
		if parent.has_method("take_damage"):
			parent.take_damage(5)
			print("Heavy Attack!")
	
	attacking = true
	animated_sprite.play("heavy")
# ------------------------------------------------
func thrust():
	var overlapping_objects = $AttackArea.get_overlapping_areas()
	
	for area in overlapping_objects:
		var parent = area.get_parent()
		if parent == self:
				continue
		if parent.is_parrying == false:
			if parent.has_method("take_damage"):
				parent.take_damage(7)
				print("Thrust!")
		else:
			stun()
			return
	
	attacking = true
	animated_sprite.play("thrust")
# ------------------------------------------------
func ENTROPY():
	var overlapping_objects = $ENTROPY_AOE.get_overlapping_areas()
	
	for area in overlapping_objects:
		var parent = area.get_parent()
		if parent == self:
			continue
		if not ("is_block_broken" in parent):
			continue
		if parent.is_block_broken == true:
			if parent.has_method("die"):
				parent.die()
				print("ENTROPY")
		else:
			if parent.has_method("parry"):
				parent.parry()
			die()
			animated_sprite.play("death")
	
	attacking = true
	animated_sprite.play("ENTROPY")
# ------------------------------------------------
func parry():
	parrying = true
	animated_sprite.play("parry")
# ------------------------------------------------
func stun():
	stunned = true
	iframes(0.8)
	animated_sprite.play("hit")
	flash()
# ------------------------------------------------
func iframes(time : float):
	can_take_damage = false
	await get_tree().create_timer(time).timeout
	can_take_damage = true
# ------------------------------------------------
func flash() -> void:
	var sprite: AnimatedSprite2D = $AnimatedSprite2D
	var mat := sprite.material as ShaderMaterial

	# pure white flash
	if _flash_tween:
		_flash_tween.kill()
	mat.set_shader_parameter("flash_amount", 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_property(mat, "shader_parameter/flash_amount", 0.0, 0.5)

	# het hit once then go back to idle
	if sprite.animation != &"hit":
		_anim_before_hit = sprite.animation
	sprite.play(&"hit")
	await sprite.animation_finished
	if is_instance_valid(self) and sprite.animation == &"hit":
		sprite.play(_anim_before_hit)
# ----------------------------------------------
func heal(amount: int) -> void:
	health = min(health + amount, max_health)
	health_changed.emit(health)
# -----------------------------------------------
func _on_timer_timeout() -> void:
	Engine.time_scale = 1
	get_tree().reload_current_scene()
# ----------------------------------------------
func _on_sprite_animation_finished():
	if attacking:
		attacking = false
	if stunned:
		stunned = false
	if parrying:
		parrying = false
# ------------------------------------------------
func die():
	died.emit()
	print("You Died.")
	Engine.time_scale = 0.5
	get_node("CollisionShape2D").queue_free()
	animated_sprite.play("death")
	timer.start()
	flash()
	hitstop(0.1)
	await get_tree().create_timer(0.5).timeout
	flash()
# --------------------------------------------------
func _on_land():
	animated_sprite.scale = Vector2(1.3, 0.7)
	var t = create_tween()
	t.tween_property(animated_sprite, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_ELASTIC)
# ---------------------------------------------------------------------------------------------------
func hitstop(duration):
	Engine.time_scale = 0.05
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
# ----------------------------------------------------------------------
func interact():
	var overlapping_objects = $AttackArea.get_overlapping_areas()
	
	for area in overlapping_objects:
		var parent = area.get_parent()
		if parent == self:
			continue
		if parent.name == ("Door"):
			if parent.is_open == false:
				if parent.has_method("open"):
					parent.open()
					print("Successful Interaction")
			else:
				if parent.has_method("close"):
					parent.close()
					print("Successful Interaction")
		elif parent.name == ("Lever"):
			parent.flip()
			Global._on_level_completed()
	print("Interaction Failed.")
