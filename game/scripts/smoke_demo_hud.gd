extends SceneTree
## Smoke: side panel collapses by default; coach starts after opening.
## Run: Godot --path game --headless --script res://scripts/smoke_demo_hud.gd


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("SMOKE FAIL: load main.tscn")
		quit(1)
		return
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	main.call("_start_from_title", true)
	await process_frame
	await process_frame

	if bool(main.get("_opening_intro_active")):
		main.call("_dismiss_opening_intro")
		await process_frame
		await process_frame

	var panel: Control = main.get("side_panel")
	if panel == null:
		push_error("FAIL no side_panel")
		quit(1)
		return
	if panel.visible:
		push_error("FAIL side panel should be collapsed after opening")
		quit(1)
		return
	print("OK panel collapsed")

	var step: int = int(main.get("coach_step"))
	if step < 1 or step > 3:
		push_error("FAIL coach_step expected 1..3 got %d" % step)
		quit(1)
		return
	print("OK coach_step=", step)

	main.call("_on_side_tab_pressed", "leads")
	await process_frame
	if not panel.visible:
		push_error("FAIL panel should open on tab")
		quit(1)
		return
	print("OK panel opens on tab")

	main.call("_on_side_tab_pressed", "leads")
	await process_frame
	if panel.visible:
		push_error("FAIL retap should collapse")
		quit(1)
		return
	print("OK retap collapses")
	print("SMOKE DEMO HUD PASS")
	quit(0)
