extends Node
## Auto-drive soft clock and dump screenshots.
## Run: Godot --path game -- --capture

signal finished

var main: Node
var out_dir: String = ""
var frame_i: int = 0


func begin(p_main: Node) -> void:
	main = p_main
	var game_root := ProjectSettings.globalize_path("res://").trim_suffix("/")
	out_dir = game_root.path_join("..").path_join("steam").path_join("artwork").path_join("capture")
	DirAccess.make_dir_recursive_absolute(out_dir)
	DirAccess.make_dir_recursive_absolute(out_dir.path_join("trailer_frames"))
	print("Capture output: ", out_dir)
	call_deferred("_run")


func _shot(name: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var img: Image = get_viewport().get_texture().get_image()
	if img == null:
		push_error("No viewport image")
		return
	var path := out_dir.path_join(name)
	var err := img.save_png(path)
	print("saved ", path, " err=", err)
	var tf := out_dir.path_join("trailer_frames").path_join("%03d_%s.png" % [frame_i, name.get_basename()])
	img.save_png(tf)
	frame_i += 1


func _advance_week() -> void:
	var st = main.state
	if st.has_pending_event():
		if str(st.pending_event.get("id", "")) == "E02":
			st.resolve_event_choice("choice_b")
		else:
			st.resolve_event_choice("choice_a")
		await get_tree().process_frame
	if st.pending_bailout:
		st.resolve_bailout("loan")
		await get_tree().process_frame
	st.advance_week_for_test()
	await get_tree().process_frame
	if st.has_pending_event():
		await _shot("shot_event_auto.png")
		if str(st.pending_event.get("id", "")) == "E02":
			st.resolve_event_choice("choice_b")
		else:
			st.resolve_event_choice("choice_a")
		await get_tree().process_frame
	if st.pending_bailout:
		st.resolve_bailout("loan")
		await get_tree().process_frame


func _run() -> void:
	var st = main.state
	await get_tree().create_timer(0.4).timeout
	await _shot("shot_01_boot.png")

	var offers: Array = st.current_offers()
	if offers.size() > 0:
		st.accept_project(str(offers[0]["id"]))
		await get_tree().process_frame
	offers = st.current_offers()
	if offers.size() > 0:
		st.accept_project(str(offers[0]["id"]))
		await get_tree().process_frame

	if st.active.size() > 0:
		var pid := str(st.active[0]["id"])
		for s in st.staff:
			st.assign_staff(str(s["id"]), pid)
	st.set_time_scale(3.0)
	main._refresh()
	await get_tree().create_timer(0.25).timeout
	await _shot("shot_02_assigned.png")

	for i in range(5):
		if st.game_ended:
			break
		st.use_boost("overtime" if i % 2 == 0 else "slack")
		await _advance_week()
		await get_tree().create_timer(0.1).timeout

	main._refresh()
	await get_tree().create_timer(0.2).timeout
	await _shot("shot_04_midgame.png")

	st.phase = 2
	st.turn = maxi(int(st.turn), 7)
	main._update_office_bg()
	main._refresh()
	await get_tree().create_timer(0.2).timeout
	await _shot("shot_05_night.png")

	main.ach_panel.visible = true
	main._rebuild_achievements()
	await get_tree().create_timer(0.25).timeout
	await _shot("shot_06_achievements.png")
	main.ach_panel.visible = false

	var hires: Array = st.interview_candidates()
	if hires.size() > 0 and int(st.cash) > 20:
		st.hire_by_id(str(hires[0]["id"]))
		main._refresh()
		await get_tree().create_timer(0.2).timeout
		await _shot("shot_07_hire.png")

	if not st.owned_props.has("coffee") and int(st.cash) >= 8:
		st.buy_prop("coffee")
		main._refresh()

	await _shot("shot_08_final.png")

	var marker := FileAccess.open(out_dir.path_join("DONE.txt"), FileAccess.WRITE)
	if marker:
		marker.store_string("capture complete frames=%d\n" % frame_i)
	print("CAPTURE_DONE")
	finished.emit()
	await get_tree().create_timer(0.3).timeout
	get_tree().quit()
