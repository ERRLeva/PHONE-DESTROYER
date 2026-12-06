extends CharacterBody3D

const MOVE_SPEED := 3.8
const LOOK_SENSITIVITY := 0.004
const GRAVITY := 18.0
const JUMP_VELOCITY := 6.5
const REACH := 2.8
const THROW_IMPULSE := 4.5

var camera: Camera3D
var held_phone: RigidBody3D
var pitch := 0.0
var touch_look_id := -1
var move_touch_id := -1
var move_touch_origin := Vector2.ZERO
var move_touch_current := Vector2.ZERO

func _ready() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.8
	capsule.radius = 0.32
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)

	camera = Camera3D.new()
	camera.name = "PlayerCamera"
	camera.position = Vector3(0, 1.58, 0)
	camera.current = true
	add_child(camera)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_view(event.relative)
	elif event is InputEventScreenTouch:
		if event.pressed:
			var screen_size := get_viewport().get_visible_rect().size
			# Movement is only controlled from the dedicated lower-left zone.
			# Camera look is only controlled from the right half of the screen.
			var in_move_zone: bool = event.position.x <= screen_size.x * 0.45 and event.position.y >= screen_size.y * 0.42
			var in_look_zone: bool = event.position.x >= screen_size.x * 0.55
			if in_move_zone and move_touch_id == -1:
				move_touch_id = event.index
				move_touch_origin = event.position
				move_touch_current = event.position
			elif in_look_zone and touch_look_id == -1:
				touch_look_id = event.index
		else:
			if event.index == move_touch_id:
				move_touch_id = -1
			if event.index == touch_look_id:
				touch_look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_touch_id:
			move_touch_current = event.position
		elif event.index == touch_look_id:
			_rotate_view(event.relative)
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_SPACE:
			jump()

func _rotate_view(delta: Vector2) -> void:
	rotate_y(-delta.x * LOOK_SENSITIVITY)
	pitch = clampf(pitch - delta.y * LOOK_SENSITIVITY, deg_to_rad(-78), deg_to_rad(78))
	camera.rotation.x = pitch

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if move_touch_id != -1:
		var drag := (move_touch_current - move_touch_origin) / 70.0
		input_vector = Vector2(clampf(drag.x, -1, 1), clampf(drag.y, -1, 1))
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	velocity.x = direction.x * MOVE_SPEED
	velocity.z = direction.z * MOVE_SPEED
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif velocity.y < 0.0:
		velocity.y = -0.15
	move_and_slide()

	if held_phone != null and is_instance_valid(held_phone):
		var target := camera.global_position + -camera.global_basis.z * 0.62 + camera.global_basis.x * 0.25 - camera.global_basis.y * 0.20
		held_phone.global_position = held_phone.global_position.lerp(target, delta * 15.0)
		held_phone.global_rotation = held_phone.global_rotation.lerp(camera.global_rotation, delta * 12.0)

func jump() -> void:
	if is_on_floor():
		velocity.y = JUMP_VELOCITY

func try_pickup() -> bool:
	if held_phone != null:
		return false
	var query := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position + -camera.global_basis.z * REACH
	)
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var candidate := hit.collider as RigidBody3D
	if candidate == null or candidate.get_script() != preload("res://Scripts/phone.gd"):
		return false
	held_phone = candidate
	held_phone.freeze = true
	return true

func release_phone(throw_object: bool) -> void:
	if held_phone == null or not is_instance_valid(held_phone):
		held_phone = null
		return
	var released := held_phone
	held_phone = null
	released.freeze = false
	if throw_object:
		released.apply_central_impulse(-camera.global_basis.z * THROW_IMPULSE)
