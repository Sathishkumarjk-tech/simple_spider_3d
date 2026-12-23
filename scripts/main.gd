extends Node3D

@export var fly_scene: PackedScene
@export var fly_count: int = 6
@export var spawn_area: Vector2 = Vector2(10.0, 10.0)

var score: int = 0

@onready var score_label: Label = $UI/ScoreLabel

func _ready() -> void:
	_update_score()
	# Connect any flies already placed in the scene.
	for child in get_children():
		if child.has_signal("collected"):
			child.collected.connect(_on_fly_collected)
	# Spawn flies if none were placed.
	var existing := 0
	for child in get_children():
		if child.has_signal("collected"):
			existing += 1
	for i in range(max(0, fly_count - existing)):
		_spawn_fly()

func _spawn_fly() -> void:
	if fly_scene == null:
		return
	var fly := fly_scene.instantiate()
	var x := randf_range(-spawn_area.x, spawn_area.x)
	var z := randf_range(-spawn_area.y, spawn_area.y)
	fly.position = Vector3(x, 1.0, z)
	add_child(fly)
	fly.collected.connect(_on_fly_collected)

func _on_fly_collected() -> void:
	score += 1
	_update_score()
	# Spawn a replacement so there's always something to chase.
	_spawn_fly()

func _update_score() -> void:
	if score_label:
		score_label.text = "Flies caught: %d" % score
