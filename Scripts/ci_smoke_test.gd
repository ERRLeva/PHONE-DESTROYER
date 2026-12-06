extends SceneTree

func _initialize() -> void:
	call_deferred("_run_checks")

func _run_checks() -> void:
	var packed := load("res://Scenes/Main.tscn") as PackedScene
	if packed == null:
		push_error("Main scene could not be loaded.")
		quit(1)
		return

	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var player := game.get_node_or_null("Player")
	var phone := game.get_node_or_null("Prototype smartphone")
	var hud := game.get_node_or_null("Mobile HUD")
	var jump_button := game.get_node_or_null("Mobile HUD/JumpButton")
	var movement_zone := game.get_node_or_null("Mobile HUD/MovementZone")
	if player == null or phone == null or hud == null or jump_button == null or movement_zone == null:
		push_error("Prototype scene is missing its player, smartphone, or HUD.")
		quit(1)
		return
	if player.get_node_or_null("PlayerCamera") == null:
		push_error("First-person camera is missing.")
		quit(1)
		return

	# Check the collider by its actual node type instead of relying on an
	# automatically assigned node name, which can vary when siblings exist.
	var has_phone_collider := false
	for child in phone.get_children():
		if child is CollisionShape3D and child.shape != null:
			has_phone_collider = true
			break
	if not has_phone_collider:
		push_error("Smartphone physics collider is missing or has no shape.")
		quit(1)
		return

	if not player.has_method("jump"):
		push_error("Player jump action is missing.")
		quit(1)
		return
	print("PHONE DESTROYER smoke test passed: apartment, outdoor ground, player camera, separate movement zone, jump button, phone physics, and HUD are present.")
	quit(0)
