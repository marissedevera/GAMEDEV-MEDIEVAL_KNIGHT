extends Area2D

var direction := Vector2.RIGHT
var speed := 500.0
var damage := 10
var color := Color.WHITE

func _ready() -> void:
	$Sprite2D.modulate = color
	body_entered.connect(_on_body_entered)
	get_tree().create_timer(2.0).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	position += direction * speed * delta

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("enemies") and body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
