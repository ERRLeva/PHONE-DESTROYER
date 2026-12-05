extends RigidBody3D

func _ready() -> void:
	mass = 0.22
	continuous_cd = true
	gravity_scale = 1.0
	linear_damp = 0.12
	angular_damp = 0.18
