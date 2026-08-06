extends SceneTree
## Smoke: EndPanel/EventPanel sit on ModalLayer above desk y-sort z_index.
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --script res://scripts/smoke_modal_above_desks.gd
## Headless: asserts CanvasLayer + z caps. With display: also samples EndPanel pixels.


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("FAIL load main.tscn")
		quit(1)
		return
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	main.call("_start_from_title", true)
	await process_frame
	await process_frame
	if main.has_method("_dismiss_opening_intro"):
		main.call("_dismiss_opening_intro")
	await process_frame
	await process_frame

	var modal: CanvasLayer = main.get("modal_layer") as CanvasLayer
	if modal == null:
		push_error("FAIL ModalLayer missing")
		quit(1)
		return
	if modal.layer < 10:
		push_error("FAIL ModalLayer.layer=%d expected ≥10" % modal.layer)
		quit(1)
		return

	for name in ["EventPanel", "AchPanel", "TrainPick", "BailoutPanel", "TitleScreen", "EndScreen"]:
		var n: Node = main.find_child(name, true, false)
		if n == null:
			push_error("FAIL missing %s" % name)
			quit(1)
			return
		if not modal.is_ancestor_of(n):
			push_error("FAIL %s not under ModalLayer (parent=%s)" % [name, n.get_parent().name if n.get_parent() else "?"])
			quit(1)
			return

	var state = main.state
	if state == null:
		push_error("FAIL no state")
		quit(1)
		return
	## Pack staff so sprites sit under the end panel area.
	for t in state.staff_templates:
		var tid := str(t["id"])
		if state.hired_ids.has(tid):
			continue
		state._hire_template(t, false)
	state.state_changed.emit()
	await process_frame
	await process_frame
	main._ensure_staff_office_positions()
	## Park one desk near screen center (under EndPanel).
	var sid0 := str(state.staff[0]["id"])
	main.set_staff_office_pos(sid0, Vector2(main._office_stage_size().x * 0.5, main._office_stage_size().y * 0.72), false)
	main._rebuild_office_desks()
	await process_frame
	await process_frame

	var desks: Dictionary = main.desk_nodes
	var max_z := -1
	for sid in desks.keys():
		max_z = maxi(max_z, (desks[sid] as Control).z_index)
	var z_drag: int = int(main.get_script().get_script_constant_map().get("DESK_Z_DRAG", 2000))
	if max_z > z_drag:
		push_error("FAIL desk z_index %d exceeds DESK_Z_DRAG %d" % [max_z, z_drag])
		quit(1)
		return
	if int(main.side_panel.z_index) <= max_z:
		push_error("FAIL SidePanel z=%d should be > desk max z=%d" % [main.side_panel.z_index, max_z])
		quit(1)
		return
	if int(main.side_rail.z_index) <= max_z:
		push_error("FAIL SideRail z=%d should be > desk max z=%d" % [main.side_rail.z_index, max_z])
		quit(1)
		return

	## Y-sort still works among desks.
	var id_a := str(state.staff[0]["id"])
	var id_b := str(state.staff[1]["id"])
	var sa: Dictionary = main._staff_by_id(id_a)
	var sb: Dictionary = main._staff_by_id(id_b)
	sa["desk_nx"] = 0.50
	sa["desk_ny"] = 0.45
	sb["desk_nx"] = 0.50
	sb["desk_ny"] = 0.82
	main._layout_desks()
	await process_frame
	var za: int = (desks[id_a] as Control).z_index
	var zb: int = (desks[id_b] as Control).z_index
	if zb <= za:
		push_error("FAIL y-sort broken: front z=%d back z=%d" % [zb, za])
		quit(1)
		return

	## Show EndScreen over parked desks.
	main.call("_show_end_screen", false, "放弃挣扎，公司倒闭")
	main.title_screen.visible = false
	await process_frame
	await process_frame
	await process_frame

	var end_panel := main.find_child("EndPanel", true, false) as Control
	if end_panel == null or not end_panel.is_visible_in_tree():
		push_error("FAIL EndPanel not visible")
		quit(1)
		return

	var tex := root.get_viewport().get_texture()
	var img: Image = tex.get_image() if tex != null else null
	if img == null:
		print("OK (headless) ModalLayer.layer=%d desk_max_z=%d side_z=%d y-sort ok" % [
			modal.layer, max_z, main.side_panel.z_index
		])
		print("SMOKE MODAL ABOVE DESKS PASS")
		quit(0)
		return

	var gr: Rect2 = end_panel.get_global_rect()
	## Sample interior of panel body (avoid button row / chrome).
	var bright := 0
	var samples := 0
	for u in [0.35, 0.50, 0.65]:
		for v in [0.28, 0.40, 0.52]:
			var px := int(gr.position.x + gr.size.x * u)
			var py := int(gr.position.y + gr.size.y * v)
			if px < 0 or py < 0 or px >= img.get_width() or py >= img.get_height():
				continue
			var c: Color = img.get_pixel(px, py)
			samples += 1
			## Staff sprites are saturated mid-tones; panel fill is dark charcoal.
			var lum := c.r * 0.3 + c.g * 0.59 + c.b * 0.11
			var sat := maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b))
			if lum > 0.45 and sat > 0.18:
				bright += 1
	if samples < 6:
		push_error("FAIL too few panel samples (%d)" % samples)
		quit(1)
		return
	if bright > 0:
		push_error("FAIL %d/%d EndPanel samples look like sprites on top of UI" % [bright, samples])
		quit(1)
		return

	var shot := ProjectSettings.globalize_path("res://").path_join("..").path_join("tmp_modal_above_desks.png")
	img.save_png(shot)
	print("OK ModalLayer.layer=%d desk_max_z=%d side_z=%d samples=%d shot=%s" % [
		modal.layer, max_z, main.side_panel.z_index, samples, shot
	])
	print("SMOKE MODAL ABOVE DESKS PASS")
	quit(0)
