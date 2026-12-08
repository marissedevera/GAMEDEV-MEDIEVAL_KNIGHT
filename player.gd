extends CharacterBody2D

const PROJECTILE = preload("res://projectile.tscn")

const WEAPONS = {
	"sword": {"type": "melee", "damage": 15, "range": 80.0, "cooldown": 0.4},
	"bow": {"type": "ranged", "damage": 10, "speed": 500.0, "cooldown": 0.5, "color": Color.WHITE},
	"fire_staff": {"type": "magic", "damage": 20, "speed": 350.0, "cooldown": 0.8, "color": Color(1, 0.4, 0.1)},
}

@export var speed: float = 200.0
@export var max_health: int = 100

var slots: Array[String] = ["sword", "bow"]
var current_slot := 0
var cooldown_left := 0.0

var health: int
var is_dead := false
var attacking := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	health = max_health
	add_to_group("player")
	sprite.animation_finished.connect(_on_animation_finished)
	sprite.play("idle")
	print("Equipped: ", slots)

func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_Q:
			current_slot = 1 - current_slot
			print("Switched to slot ", current_slot + 1, ": ", slots[current_slot])
		elif event.keycode == KEY_E:
			var names := WEAPONS.keys()
			var i := names.find(slots[current_slot])
			slots[current_slot] = names[(i + 1) % names.size()]
			print("Slot ", current_slot + 1, " is now: ", slots[current_slot])

func _physics_process(delta: float) -> void:
	if is_dead:
		return

	cooldown_left -= delta
	if (Input.is_key_pressed(KEY_SPACE) or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)) and cooldown_left <= 0.0:
		attack()

	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): dir.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): dir.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): dir.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): dir.y += 1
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

func attack() -> void:
	var w: Dictionary = WEAPONS[slots[current_slot]]
	cooldown_left = w["cooldown"]
	var aim := (get_global_mouse_position() - global_position).normalized()
	sprite.flip_h = aim.x < 0
	attacking = true
	sprite.play("attack")

	if w["type"] == "melee":
		for enemy in get_tree().get_nodes_in_group("enemies"):
			var to_enemy: Vector2 = enemy.global_position - global_position
			if to_enemy.length() <= w["range"] and to_enemy.normalized().dot(aim) > 0.3:
				enemy.take_damage(w["damage"])
	else:
		var p = PROJECTILE.instantiate()
		p.direction = aim
		p.speed = w["speed"]
		p.damage = w["damage"]
		p.color = w["color"]
		get_parent().add_child(p)
		p.global_position = global_position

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
