extends CharacterBody2D

@export var speed: float = 60.0
@export var max_health: int = 30
@export var attack_range: float = 40.0
@export var damage: int = 5

var health: int
var target: Node2D = null
var is_dead := false
var attacking := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	target = get_tree().get_first_node_in_group("player")
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")

func _physics_process(_delta: float) -> void:
	if is_dead or attacking:
		return
	if target == null:
		sprite.play("idle")
		return

	var to_target := target.global_position - global_position
	if to_target.length() > attack_range:
		var dir := to_target.normalized()
		velocity = dir * speed
		sprite.flip_h = dir.x < 0
		sprite.play("walk")
		move_and_slide()
	else:
		velocity = Vector2.ZERO
		attacking = true
		sprite.play("attack")

func _on_animation_finished() -> void:
	if sprite.animation == "attack":
		if target and target.has_method("take_damage") \
		and global_position.distance_to(target.global_position) <= attack_range + 10:
			target.take_damage(damage)
		attacking = false
	elif sprite.animation == "dead":
		queue_free()

func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	if health <= 0:
		is_dead = true
		velocity = Vector2.ZERO
		sprite.play("dead")
