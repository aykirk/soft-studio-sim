extends SceneTree
## Smoke: free office placement (desk_nx/desk_ny), y-sort, project/idle drop metas.
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_desk_drag.gd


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
	for t in state.staff_templates:
		var tid := str(t["id"])
		if state.hired_ids.has(tid):
			continue
		state._hire_template(t, false)
	state.state_changed.emit()
	await process_frame
	await process_frame
	if state.staff.size() < 3:
		push_error("FAIL need ≥3 staff, got %d" % state.staff.size())
		quit(1)
		return
	var id0 := str(state.staff[0]["id"])
	var id1 := str(state.staff[1]["id"])
	var id2 := str(state.staff[2]["id"])
	## Free coords seeded.
	for s in state.staff:
		if not s.has("desk_nx") or not s.has("desk_ny"):
			push_error("FAIL missing desk_nx/desk_ny on %s" % s.get("id", "?"))
			quit(1)
			return
	var a0: Vector2 = main._staff_office_anchor(state.staff[0])
	var target := Vector2(a0.x + 80.0, a0.y + 40.0)
	if not main.set_staff_office_pos(id0, target, false):
		push_error("FAIL set_staff_office_pos")
		quit(1)
		return
	main._rebuild_office_desks()
	await process_frame
	await process_frame
	var a0b: Vector2 = main._staff_office_anchor(main._staff_by_id(id0))
	if a0b.distance_to(main._clamp_office_anchor(target)) > 2.0:
		push_error("FAIL free place not persisted: %s vs %s" % [a0b, target])
		quit(1)
		return
	## Soft push when dropping on top of another.
	var a1: Vector2 = main._staff_office_anchor(main._staff_by_id(id1))
	main.set_staff_office_pos(id2, a1, true)
	var a1_after: Vector2 = main._staff_office_anchor(main._staff_by_id(id1))
	var a2_after: Vector2 = main._staff_office_anchor(main._staff_by_id(id2))
	if a1_after.distance_to(a2_after) < 20.0:
		push_error("FAIL soft push too weak: dist=%.1f" % a1_after.distance_to(a2_after))
		quit(1)
		return
	## Y-sort: lower foot → higher z_index (use normalized band so stage size quirks don't matter).
	var s0: Dictionary = main._staff_by_id(id0)
	var s1: Dictionary = main._staff_by_id(id1)
	s0["desk_nx"] = 0.50
	s0["desk_ny"] = 0.45
	s1["desk_nx"] = 0.50
	s1["desk_ny"] = 0.82
	main._layout_desks()
	await process_frame
	var z0: int = (main.desk_nodes[id0] as Control).z_index
	var z1: int = (main.desk_nodes[id1] as Control).z_index
	if z1 <= z0:
		push_error("FAIL y-sort: front z=%d should be > back z=%d (stage=%s)" % [z1, z0, main._office_stage_size()])
		quit(1)
		return
	## Swap helper still works (positions + order).
	var nx0 := float(main._staff_by_id(id0)["desk_nx"])
	var ny0 := float(main._staff_by_id(id0)["desk_ny"])
	if not main.swap_staff_desk_seats(id0, id2):
		push_error("FAIL swap")
		quit(1)
		return
	if is_equal_approx(float(main._staff_by_id(id0)["desk_nx"]), nx0) and is_equal_approx(float(main._staff_by_id(id0)["desk_ny"]), ny0):
		push_error("FAIL swap did not exchange coords")
		quit(1)
		return
	if main.swap_staff_desk_seats(id0, id0):
		push_error("FAIL self-swap should be false")
		quit(1)
		return
	if main.swap_staff_desk_seats(id0, "NOPE"):
		push_error("FAIL missing id should be false")
		quit(1)
		return
	## Drop-meta targets exist on project buttons when active.
	if not state.active.is_empty():
		main._set_side_tab("projects", true)
		main._rebuild_projects()
		await process_frame
		var found_pid := false
		var found_idle := false
		for n in _walk(main.projects_box):
			if n is Control:
				var c := n as Control
				if c.has_meta("desk_drop_pid"):
					found_pid = true
				if c.has_meta("desk_drop_idle"):
					found_idle = true
		if not found_idle:
			push_error("FAIL missing desk_drop_idle meta")
			quit(1)
			return
		var has_live := false
		for a in state.active:
			if not a.get("awaiting_payment", false):
				has_live = true
				break
		if has_live and not found_pid:
			push_error("FAIL missing desk_drop_pid on live project")
			quit(1)
			return
	print("OK free place + y-sort + soft push + drop metas")
	print("SMOKE DESK DRAG PASS")
	quit(0)


func _walk(node: Node) -> Array:
	var out: Array = [node]
	for c in node.get_children():
		out.append_array(_walk(c))
	return out
