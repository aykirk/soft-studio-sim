extends SceneTree
## Smoke: default office seeds keep body footprints apart; free coords persist.
## Run: Godot --path game --script res://scripts/smoke_desk_no_overlap.gd
## Headless asserts distances; with display also dumps tmp_office_no_overlap.png.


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
	var state = main.state
	if state == null:
		push_error("FAIL no state")
		quit(1)
		return
	state.cash = 9999
	## Hire as many templates as possible (boss already present).
	for t in state.staff_templates:
		var tid := str(t["id"])
		if state.hired_ids.has(tid):
			continue
		state._hire_template(t, false)
	if main.has_method("_dismiss_opening_intro"):
		main.call("_dismiss_opening_intro")
	state.state_changed.emit()
	await process_frame
	await process_frame
	await process_frame
	var n: int = state.staff.size()
	if n < 6:
		push_error("FAIL expected ≥6 staff for layout stress, got %d" % n)
		quit(1)
		return
	## Re-seed everyone from the full-N grid (simulates clean office layout).
	for s in state.staff:
		s.erase("desk_nx")
		s.erase("desk_ny")
	main._ensure_staff_office_positions()
	main._rebuild_office_desks()
	await process_frame
	await process_frame
	## Collect free-map anchors (seeded from grid).
	var anchors: Array = []
	for s in state.staff:
		if not s.has("desk_nx") or not s.has("desk_ny"):
			push_error("FAIL missing desk_nx/desk_ny")
			quit(1)
			return
		anchors.append(main._staff_office_anchor(s))
	if anchors.size() != n:
		push_error("FAIL anchor count %d != staff %d" % [anchors.size(), n])
		quit(1)
		return
	var min_dist: float = float(main.desk_min_center_distance())
	var thresh := min_dist
	for i in range(n):
		for j in range(i + 1, n):
			var a: Vector2 = anchors[i]
			var b: Vector2 = anchors[j]
			var d: float = a.distance_to(b)
			if d + 0.01 < thresh:
				push_error("FAIL seats %d/%d too close: dist=%.2f < %.2f" % [i, j, d, thresh])
				quit(1)
				return
			var ra: Rect2 = main.desk_body_rect_at(a, 0.0)
			var rb: Rect2 = main.desk_body_rect_at(b, 0.0)
			if ra.intersects(rb):
				push_error("FAIL body overlap seats %d/%d %s vs %s" % [i, j, ra, rb])
				quit(1)
				return
			var upper: Vector2 = a if a.y <= b.y else b
			var lower: Vector2 = b if a.y <= b.y else a
			if main.desk_body_rect_at(upper, 14.0).intersects(main.desk_body_rect_at(lower, 0.0)):
				push_error("FAIL sit-overlap seats %d/%d" % [i, j])
				quit(1)
				return
	## Live desk nodes should match unique anchors (no two cells on same pixel).
	var desks: Dictionary = main.desk_nodes
	if desks.size() != n:
		push_error("FAIL desk_nodes %d != staff %d" % [desks.size(), n])
		quit(1)
		return
	var seen: Dictionary = {}
	for sid in desks.keys():
		var cell: Control = desks[sid]
		var key := "%d,%d" % [int(round(cell.position.x)), int(round(cell.position.y))]
		if seen.has(key):
			push_error("FAIL duplicate desk cell position %s (%s and %s)" % [key, seen[key], sid])
			quit(1)
			return
		seen[key] = sid
	## Y-sort: max foot_y staff should have max z among non-dragged.
	var max_y := -9999.0
	var max_sid := ""
	for s in state.staff:
		var ay: float = main._staff_office_anchor(s).y
		if ay >= max_y:
			max_y = ay
			max_sid = str(s["id"])
	var max_z: int = (desks[max_sid] as Control).z_index
	for sid2 in desks.keys():
		if sid2 == max_sid:
			continue
		if (desks[sid2] as Control).z_index > max_z:
			push_error("FAIL y-sort: %s z > frontmost %s" % [sid2, max_sid])
			quit(1)
			return
	print("OK %d staff free-map seeds dist ≥ %.1f, y-sort ok" % [n, thresh])
	await _shot("office_no_overlap.png")
	## Also assert pure layout helper for 1..12 without scene size quirks.
	for count in [1, 2, 4, 6, 8, 10, 12]:
		var test_slots: Array = main._compute_desk_slot_px(count, Vector2(640, 400))
		if test_slots.size() != count:
			push_error("FAIL compute count %d got %d" % [count, test_slots.size()])
			quit(1)
			return
		for i in range(count):
			for j in range(i + 1, count):
				var d2: float = test_slots[i].distance_to(test_slots[j])
				if d2 + 0.01 < thresh:
					push_error("FAIL layout(%d) seats %d/%d dist=%.2f" % [count, i, j, d2])
					quit(1)
					return
				if main.desk_body_rect_at(test_slots[i]).intersects(main.desk_body_rect_at(test_slots[j])):
					push_error("FAIL layout(%d) body overlap %d/%d" % [count, i, j])
					quit(1)
					return
	print("OK layout helper 1..12 on 640x400")
	print("SMOKE DESK NO OVERLAP PASS")
	quit(0)


func _shot(name: String) -> void:
	await process_frame
	await process_frame
	var tex := root.get_viewport().get_texture()
	if tex == null:
		return
	var img: Image = tex.get_image()
	if img == null:
		return
	var path := ProjectSettings.globalize_path("res://").path_join("..").path_join("tmp_" + name)
	img.save_png(path)
	print("saved ", path)
