extends Node3D

const PLAYER_SCRIPT = preload("res://Scripts/player.gd")
const PHONE_SCRIPT = preload("res://Scripts/phone.gd")

var player: CharacterBody3D
var phone: RigidBody3D
var status_label: Label
var pickup_button: Button
var drop_button: Button
var throw_button: Button
var jump_button: Button

func _ready() -> void:
	_build_world()
	_build_player()
	_build_phone()
	_build_hud()

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.sky.sky_material = ProceduralSkyMaterial.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.76, 0.84)
	environment.ambient_light_energy = 0.65
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.name = "Window daylight"
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)

	_box("Ground floor and outdoor area", Vector3(0, -0.12, -10), Vector3(40, 0.24, 40), Color(0.34, 0.21, 0.13))
	_box("Ceiling", Vector3(0, 3.12, 0), Vector3(8, 0.18, 8), Color(0.91, 0.89, 0.83), false)
	_box("Back wall", Vector3(0, 1.5, 4), Vector3(8, 3, 0.18), Color(0.78, 0.75, 0.68))
	_box("Left wall", Vector3(-4, 1.5, 0), Vector3(0.18, 3, 8), Color(0.80, 0.77, 0.70))
	_box("Right wall", Vector3(4, 1.5, 0), Vector3(0.18, 3, 8), Color(0.80, 0.77, 0.70))
	_box("Front left wall", Vector3(-2.75, 1.5, -4), Vector3(2.5, 3, 0.18), Color(0.78, 0.75, 0.68))
	_box("Front right wall", Vector3(2.75, 1.5, -4), Vector3(2.5, 3, 0.18), Color(0.78, 0.75, 0.68))
	_box("Door lintel", Vector3(0, 2.65, -4), Vector3(3, 0.7, 0.18), Color(0.78, 0.75, 0.68))
	_box("Interior partition", Vector3(1.7, 1.5, 1.25), Vector3(0.14, 3, 3.3), Color(0.84, 0.81, 0.75))
	_box("Kitchen counter", Vector3(-2.55, 0.9, 2.55), Vector3(2.2, 0.18, 0.72), Color(0.88, 0.86, 0.81))
	_box("Sofa seat", Vector3(-2.55, 0.38, -1.45), Vector3(2.15, 0.55, 0.88), Color(0.48, 0.52, 0.55))
	_box("Sofa back", Vector3(-2.55, 0.86, -1.88), Vector3(2.15, 0.85, 0.18), Color(0.42, 0.47, 0.51))
	_box("Coffee table", Vector3(0, 0.42, -1.55), Vector3(1.5, 0.12, 0.8), Color(0.29, 0.19, 0.12))
	_box("Window", Vector3(-1.75, 1.9, 3.88), Vector3(1.9, 1.3, 0.035), Color(0.27, 0.51, 0.68), false)

	var lamp := OmniLight3D.new()
	lamp.name = "Warm ceiling lamp"
	lamp.position = Vector3(0, 2.65, 0)
	lamp.light_color = Color(1.0, 0.86, 0.68)
	lamp.light_energy = 2.0
	lamp.omni_range = 9.0
	add_child(lamp)

func _box(label: String, pos: Vector3, size: Vector3, color: Color, solid: bool = true) -> void:
	var body: StaticBody3D
	if solid:
		body = StaticBody3D.new()
		body.name = label
		body.position = pos
		add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	mesh_instance.material_override = material
	if solid:
		body.add_child(mesh_instance)
		var shape_node := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		shape_node.shape = shape
		body.add_child(shape_node)
	else:
		mesh_instance.position = pos
		add_child(mesh_instance)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 0.15, 2.7)
	player.set_script(PLAYER_SCRIPT)
	add_child(player)

func _build_phone() -> void:
	phone = RigidBody3D.new()
	phone.name = "Prototype smartphone"
	phone.position = Vector3(0, 0.95, 0.25)
	phone.mass = 0.22
	phone.continuous_cd = true
	phone.set_script(PHONE_SCRIPT)
	add_child(phone)

	var body_mesh := MeshInstance3D.new()
	var body_box := BoxMesh.new()
	body_box.size = Vector3(0.105, 0.20, 0.018)
	body_mesh.mesh = body_box
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.045, 0.055, 0.07)
	body_material.metallic = 0.55
	body_material.roughness = 0.28
	body_mesh.material_override = body_material
	phone.add_child(body_mesh)

	var screen_mesh := MeshInstance3D.new()
	var screen_box := BoxMesh.new()
	screen_box.size = Vector3(0.091, 0.178, 0.002)
	screen_mesh.mesh = screen_box
	screen_mesh.position.z = -0.010
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.025, 0.10, 0.16)
	screen_material.metallic = 0.25
	screen_material.roughness = 0.12
	screen_mesh.material_override = screen_material
	phone.add_child(screen_mesh)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.12, 0.22, 0.035)
	collision.shape = shape
	phone.add_child(collision)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Mobile HUD"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -250
	panel.offset_top = 18
	panel.offset_right = -18
	panel.offset_bottom = 220
	layer.add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var heading := Label.new()
	heading.text = "PHONE DESTROYER"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(heading)
	status_label = Label.new()
	status_label.text = "Подойди к смартфону."
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(status_label)
	pickup_button = _make_button("ВЗЯТЬ")
	drop_button = _make_button("ОТПУСТИТЬ")
	throw_button = _make_button("БРОСИТЬ")
	column.add_child(pickup_button)
	column.add_child(drop_button)
	column.add_child(throw_button)
	pickup_button.pressed.connect(_on_pickup)
	drop_button.pressed.connect(_on_drop)
	throw_button.pressed.connect(_on_throw)
	jump_button = _make_button("ПРЫЖОК")
	jump_button.name = "JumpButton"
	jump_button.anchor_left = 1.0
	jump_button.anchor_top = 1.0
	jump_button.anchor_right = 1.0
	jump_button.anchor_bottom = 1.0
	jump_button.offset_left = -178
	jump_button.offset_top = -104
	jump_button.offset_right = -24
	jump_button.offset_bottom = -34
	jump_button.custom_minimum_size = Vector2(154, 70)
	layer.add_child(jump_button)
	jump_button.pressed.connect(_on_jump)

	# Visible hint for the dedicated movement touch zone (lower-left).
	var move_zone := PanelContainer.new()
	move_zone.name = "MovementZone"
	move_zone.anchor_left = 0.0
	move_zone.anchor_top = 1.0
	move_zone.anchor_right = 0.0
	move_zone.anchor_bottom = 1.0
	move_zone.offset_left = 22
	move_zone.offset_top = -164
	move_zone.offset_right = 164
	move_zone.offset_bottom = -22
	move_zone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var zone_style := StyleBoxFlat.new()
	zone_style.bg_color = Color(0.12, 0.16, 0.20, 0.42)
	zone_style.border_color = Color(0.78, 0.86, 0.92, 0.7)
	zone_style.set_border_width_all(2)
	zone_style.set_corner_radius_all(71)
	move_zone.add_theme_stylebox_override("panel", zone_style)
	var move_hint := Label.new()
	move_hint.text = "ДВИЖЕНИЕ"
	move_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	move_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	move_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	move_zone.add_child(move_hint)
	layer.add_child(move_zone)

	_update_buttons()

func _make_button(caption: String) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	return button

func _update_buttons() -> void:
	if player == null:
		return
	var carrying: bool = player.get("held_phone") != null
	pickup_button.visible = not carrying
	drop_button.visible = carrying
	throw_button.visible = carrying

func _on_jump() -> void:
	player.jump()

func _on_pickup() -> void:
	if player.try_pickup():
		status_label.text = "Смартфон в руках."
	else:
		status_label.text = "Посмотри на смартфон и подойди ближе."
	_update_buttons()

func _on_drop() -> void:
	player.release_phone(false)
	status_label.text = "Смартфон отпущен."
	_update_buttons()

func _on_throw() -> void:
	player.release_phone(true)
	status_label.text = "Игровой бросок выполнен."
	_update_buttons()
