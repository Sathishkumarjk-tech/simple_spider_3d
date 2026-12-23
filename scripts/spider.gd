extends CharacterBody3D

@export var speed: float = 6.0
@export var turn_speed: float = 10.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_dir.z -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_dir.z += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_dir.x += 1.0

	if input_dir != Vector3.ZERO:
		input_dir = input_dir.normalized()
		velocity.x = input_dir.x * speed
		velocity.z = input_dir.z * speed
		var target_angle := atan2(input_dir.x, input_dir.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
		_wiggle_legs(delta, true)
	else:
		velocity.x = move_toward(velocity.x, 0.0, speed)
		velocity.z = move_toward(velocity.z, 0.0, speed)
		_wiggle_legs(delta, false)

	move_and_slide()

func _wiggle_legs(delta: float, moving: bool) -> void:
	# Simple leg wiggle for a bit of life.
	var t := Time.get_ticks_msec() / 1000.0
	var swing := sin(t * 10.0) * 0.25 if moving else sin(t * 2.0) * 0.05
	for i in range(get_child_count()):
		var child := get_child(i)
		if child is Node3D and child.name.begins_with("Leg"):
			var base: float = child.get_meta("base_rot", child.rotation.z)
			if not child.has_meta("base_rot"):
				child.set_meta("base_rot", child.rotation.z)
			# Alternate legs for a simple walking feel.
			var dir := 1.0 if int(child.name.replace("Leg", "")) % 2 == 0 else -1.0
			child.rotation.z = base + swing * dir
