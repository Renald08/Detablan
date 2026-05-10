extends Area2D
signal hit
@export var speed = 400
@export var invisible_duration = 3.0
@export var skill_cooldown = 13.0
@onready var skill_bar = get_node("/root/Main/HUD/Control/skillcooldown")
var screen_size
var is_invisible = false
var invisible_timer = 0.0
var cooldown_timer = 0.0

func _ready():
	screen_size = get_viewport_rect().size
	hide()

func _activate_invisibility():
	is_invisible = true
	invisible_timer = invisible_duration
	cooldown_timer = skill_cooldown
	$AnimatedSprite2D.modulate.a = 0.25
	$CollisionShape2D.set_deferred(&"disabled", true)

func _deactivate_invisibility():
	is_invisible = false
	$AnimatedSprite2D.modulate.a = 1.0
	$CollisionShape2D.set_deferred(&"disabled", false)

func reset_skill():
	is_invisible = false
	invisible_timer = 0.0
	cooldown_timer = 0.0
	$AnimatedSprite2D.modulate.a = 1.0
	skill_bar.value = 0

func _process(delta):
	if is_invisible:
		invisible_timer -= delta
		if invisible_timer <= 0:
			_deactivate_invisibility()

	if cooldown_timer > 0:
		cooldown_timer -= delta
		skill_bar.value = cooldown_timer
	else:
		skill_bar.value = 0

	if Input.is_action_just_pressed("skill_invisible") and cooldown_timer <= 0 and not is_invisible:
		_activate_invisibility()

	var velocity = Vector2.ZERO
	if Input.is_action_pressed(&"move_right"):
		velocity.x += 1
	if Input.is_action_pressed(&"move_left"):
		velocity.x -= 1
	if Input.is_action_pressed(&"move_down"):
		velocity.y += 1
	if Input.is_action_pressed(&"move_up"):
		velocity.y -= 1

	if velocity.length() > 0:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)

	if velocity.x != 0:
		$AnimatedSprite2D.animation = &"right"
		$AnimatedSprite2D.flip_v = false
		$Trail.rotation = 0
		$AnimatedSprite2D.flip_h = velocity.x < 0
	elif velocity.y != 0:
		$AnimatedSprite2D.animation = &"up"
		rotation = PI if velocity.y > 0 else 0.0

func start(pos):
	position = pos
	rotation = 0
	show()
	$CollisionShape2D.disabled = false

func _on_body_entered(_body):
	if is_invisible:
		return
	reset_skill()
	hide()
	hit.emit()
	$CollisionShape2D.set_deferred(&"disabled", true)
