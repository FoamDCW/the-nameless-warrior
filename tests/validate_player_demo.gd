extends SceneTree

const DEMO_SCENE := "res://scenes/player/player_demo.tscn"
const BOOTSTRAP_SCENE := "res://scenes/core/bootstrap.tscn"


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load(DEMO_SCENE) as PackedScene
	assert(packed != null, "Player demo scene must load")

	var demo := packed.instantiate()
	assert(demo is Node2D, "Player demo root must be Node2D")
	root.add_child(demo)
	current_scene = demo
	await process_frame

	assert(demo.get_node_or_null("Player") is CharacterBody2D, "Demo must contain the player actor")
	var hud := demo.get_node_or_null("DemoHUD/HUD") as Control
	assert(hud != null, "Demo HUD must exist")
	var back_button := hud.get_node_or_null("BackButton") as Button
	assert(back_button != null, "Demo must expose a back button")
	assert(back_button.pressed.get_connections().size() > 0, "Back button must have an action")
	assert(back_button.mouse_filter == Control.MOUSE_FILTER_STOP, "Back button must receive touch input")
	assert(hud.get_node_or_null("TouchControls") is Control, "Demo must attach touch controls")
	assert(hud.get_node_or_null("player_demo_title") is Label, "Demo title must exist")
	assert(hud.get_node_or_null("player_state_idle") is Label, "Live player state label must exist")

	var controls := hud.get_node("TouchControls")
	assert(controls.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Full-screen touch overlay must not block sibling HUD buttons")
	assert(controls.action_tapped.get_connections().size() > 0, "Touch dodge tap must be connected")
	var action_label := hud.get_node("player_demo_dodge_note") as Label
	var initial_feedback := action_label.text
	var dodge_button: Button
	for child in controls.find_children("*", "Button", true, false):
		if child is Button and child.text == "↻":
			dodge_button = child
			break
	assert(dodge_button != null, "Touch controls must contain a dodge button")
	assert(dodge_button.mouse_filter == Control.MOUSE_FILTER_STOP, "Dodge button must receive touch input")
	assert(dodge_button.button_down.get_connections().size() > 0, "Dodge button must react on press-down")

	## Exercise the same button-down callback used by a finger press.
	dodge_button.emit_signal("button_down")
	await process_frame
	assert(dodge_button.text == "✓", "Dodge button must show immediate press feedback")
	assert(action_label.text != initial_feedback, "Pressing the dodge button must update visible feedback")
	dodge_button.emit_signal("button_up")
	await process_frame
	assert(dodge_button.text == "↻", "Dodge button must return to its idle icon after release")

	var attack_button := controls.get_node_or_null("AttackButton") as Button
	assert(attack_button != null, "Touch controls must expose an attack button")
	assert(attack_button.mouse_filter == Control.MOUSE_FILTER_STOP, "Attack button must receive touch input")
	attack_button.emit_signal("button_down")
	assert(Input.is_action_pressed("attack"), "Attack button down must press the shared attack action")
	attack_button.emit_signal("button_up")
	assert(not Input.is_action_pressed("attack"), "Attack button up must release the shared attack action")

	var player := demo.get_node("Player")
	var attack_label := hud.get_node("player_demo_attack_hint") as Label
	var initial_attack_feedback := attack_label.text
	player.request_attack(0.1)
	var quick_feedback := attack_label.text
	assert(quick_feedback != initial_attack_feedback, "Quick attack must update demo feedback")
	player.request_attack(player.heavy_attack_hold_seconds)
	assert(attack_label.text != quick_feedback, "Heavy attack must display feedback distinct from quick attack")
	var feedback_timer := demo.get_node_or_null("AttackFeedbackTimer") as Timer
	assert(feedback_timer != null and not feedback_timer.is_stopped(), "Attack feedback reset timer must start after an attack")
	await create_timer(1.0).timeout
	assert(attack_label.text == initial_attack_feedback, "Attack feedback must return to neutral after release instead of staying stuck")
	assert(feedback_timer.is_stopped(), "Attack feedback timer must stop after resetting the HUD")

	## Exercise the actual back-button callback and verify the active scene changes.
	back_button.emit_signal("pressed")
	await process_frame
	await process_frame
	assert(current_scene != null, "Back action must leave a current scene")
	assert(current_scene.scene_file_path == BOOTSTRAP_SCENE, "Back action must return to the bootstrap scene")

	print("PLAYER_DEMO_TESTS_PASSED")
	quit(0)
