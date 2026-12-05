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
	if player == null or phone == null or hud == null:
		push_error("Prototype scene is missing its player, smartphone, or HUD.")
		quit(1)
		return
	if player.get_node_or_null("PlayerCamera") == null:
		push_error("First-person camera is missing.")
		quit(1)
		return
	if phone.get_node_or_null("CollisionShape3D") == null:
		push_error("Smartphone physics collider is missing.")
		quit(1)
		return

	print("PHONE DESTROYER smoke test passed: apartment, player camera, phone physics, and HUD are present.")
	quit(0)
