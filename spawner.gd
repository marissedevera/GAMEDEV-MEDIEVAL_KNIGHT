extends Node

const ZOMBIE = preload("res://zombie.tscn")

@export var spawn_distance: float = 700.0
@export var start_interval: float = 3.0
@export var min_interval: float = 0.6
@export var max_alive: int = 25

var timer := 1.0
var elapsed := 0.0

func _process(delta: float) -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player == null or player.is_dead:
		return

	elapsed += delta
	var interval: float = max(min_interval, start_interval - elapsed * 0.03)

	timer -= delta
	if timer <= 0.0:
		timer = interval
		spawn(player)

func spawn(player: Node2D) -> void:
	var alive := 0
	for e in get_tree().get_nodes_in_group("enemies"):
		if not e.is_dead:
			alive += 1
	if alive >= max_alive:
		return

	var z = ZOMBIE.instantiate()
	z.max_health = 30 + int(elapsed / 30.0) * 5
	get_parent().add_child(z)
	var angle := randf() * TAU
	z.global_position = player.global_position + Vector2.RIGHT.rotated(angle) * spawn_distance
