extends Control
## Application entry point. Launches the first playable Spin board.

const SPIN_SCENE := "res://scenes/spin/spin_game_screen.tscn"


func _ready() -> void:
	print("CORE_BOOTSTRAP_READY")
	print("SPIN_GAME_FOUNDATION_READY")
	call_deferred("_launch_spin_scene")


func _launch_spin_scene() -> void:
	var result: Error = SceneRouter.change_to(SPIN_SCENE)
	if result != OK:
		push_error("Unable to launch the Spin game screen. Error: " + str(result))
