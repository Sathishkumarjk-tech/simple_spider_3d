extends Area3D

signal collected

@export var bob_amount: float = 0.15
@export var bob_speed: float = 3.0
@export var spin_speed: float = 2.0

var _base_y: float = 0.0
var _time: float = 0.0

func _ready() -> void:
	_base_y = position.y
	_time = randf() * TAU
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	position.y = _base_y + sin(_time * bob_speed) * bob_amount
	rotate_y(spin_speed * delta)

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		collected.emit()
		queue_free()
