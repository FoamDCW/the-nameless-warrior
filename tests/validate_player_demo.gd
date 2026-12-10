extends SceneTree

const DEMO_SCENE := "res://scenes/player/player_demo.tscn"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load(DEMO_SCENE) as PackedScene
	assert(packed != null, "Player demo scene must load")

	var demo := packed.instantiate()
	assert(demo is Node2D, "Player demo root must be Node2D")
	root.add_child(demo)
	await process_frame

	assert(demo.get_node_or_null("Player") is CharacterBody2D, "Demo must contain the player actor")
	var hud := demo.get_node_or_null("DemoHUD/HUD") as Control
	assert(hud != null, "Demo HUD must exist")
	assert(hud.get_node_or_null("BackButton") is Button, "Demo must expose a back button")
	assert(hud.get_node_or_null("TouchControls") is Control, "Demo must attach touch controls")
	assert(hud.get_node_or_null("player_demo_title") is Label, "Demo title must exist")
	assert(hud.get_node_or_null("player_state_idle") is Label, "Live player state label must exist")

	demo.queue_free()
	await process_frame
	print("PLAYER_DEMO_TESTS_PASSED")
	quit(0)
