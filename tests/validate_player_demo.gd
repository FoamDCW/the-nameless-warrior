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
	var back_button := hud.get_node_or_null("BackButton") as Button
	assert(back_button != null, "Demo must expose a back button")
	assert(back_button.pressed.get_connections().size() > 0, "Back button must have an action")
	assert(hud.get_node_or_null("TouchControls") is Control, "Demo must attach touch controls")
	assert(hud.get_node_or_null("player_demo_title") is Label, "Demo title must exist")
	assert(hud.get_node_or_null("player_state_idle") is Label, "Live player state label must exist")

	var controls := hud.get_node("TouchControls")
	assert(controls.mouse_filter == Control.MOUSE_FILTER_PASS, "Touch overlay must pass GUI events to child buttons and underlying HUD")
	assert(controls.action_tapped.get_connections().size() > 0, "Touch dodge tap must be connected")
	var action_label := hud.get_node("player_demo_dodge_note") as Label
	var initial_feedback := action_label.text
	var dodge_button: Button
	for child in controls.find_children("*", "Button", true, false):
		if child is Button and child.text == "↻":
			dodge_button = child
			break
	assert(dodge_button != null, "Touch controls must contain a dodge button")

	## Send a real touchscreen press through Godot's input pipeline at the
	## center of the rendered dodge button instead of manually emitting a signal.
	var touch_press := InputEventScreenTouch.new()
	touch_press.index = 0
	touch_press.position = dodge_button.get_global_rect().get_center()
	touch_press.pressed = true
	Input.parse_input_event(touch_press)
	await process_frame
	assert(action_label.text != initial_feedback, "A touchscreen press on the dodge button must update visible feedback")

	var touch_release := InputEventScreenTouch.new()
	touch_release.index = 0
	touch_release.position = touch_press.position
	touch_release.pressed = false
	Input.parse_input_event(touch_release)
	await process_frame

	demo.queue_free()
	await process_frame
	print("PLAYER_DEMO_TESTS_PASSED")
	quit(0)
