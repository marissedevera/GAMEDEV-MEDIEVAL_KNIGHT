extends CharacterBody2D

@export var speed: float = 200.0
@export var max_health: int = 100

var health: int
var is_dead := false
var attacking := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	health = max_health
	add_to_group("player")
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")

func _physics_process(_delta: float) -> void:
	if is_dead:
		return

	if Input.is_key_pressed(KEY_SPACE) and not attacking:
		attacking = true
		sprite.play("attack")

	var dir := Vector2.ZERO
	dir.x = Input.get_axis("ui_left", "ui_right")
	dir.y = Input.get_axis("ui_up", "ui_down")
	if Input.is_key_pressed(KEY_A): dir.x -= 1
	if Input.is_key_pressed(KEY_D): dir.x += 1
	if Input.is_key_pressed(KEY_W): dir.y -= 1
	if Input.is_key_pressed(KEY_S): dir.y += 1
	dir = dir.normalized()

	velocity = dir * speed
	move_and_slide()

	if attacking:
		return

	if dir != Vector2.ZERO:
		if dir.x != 0:
			sprite.flip_h = dir.x < 0
		sprite.play("walk")
	else:
		sprite.play("idle")

func _on_animation_finished() -> void:
	if sprite.animation == "attack":
		attacking = false

func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	print("Player health: ", health)
	if health <= 0:
		is_dead = true
		velocity = Vector2.ZERO
		sprite.play("dead")
