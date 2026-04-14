extends Node3D

func _ready() -> void:
	var engine := ProjectSettings.get_setting("physics/3d/physics_engine", "unknown")
	print("[Main] Godot Jolt Playground booted. physics_engine=%s" % engine)
	print("[Main] Scaffold live — two rigid bodies on a static floor. Slap/kick logic next.")
