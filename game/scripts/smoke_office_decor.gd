extends SceneTree
## Smoke: buying props adds OfficeDecor overlays; working desks still show WorkMonitor.
## Run: Godot --path game --script res://scripts/smoke_office_decor.gd
## Headless OK for node checks; with display also dumps before/after PNGs.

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
	state.cash = 200
	state.state_changed.emit()
	await process_frame
	await process_frame
	var decor: Control = main.get("office_decor")
	if decor == null:
		push_error("FAIL missing office_decor")
		quit(1)
		return
	if decor.get_child_count() != 0:
		push_error("FAIL bare office should have no decor children, got %d" % decor.get_child_count())
		quit(1)
		return
	print("OK bare office has no decor")
	await _shot("office_bare.png")

	state.buy_prop("coffee")
	await process_frame
	await process_frame
	if not _has_decor_named(decor, "Decor_coffee"):
		push_error("FAIL coffee decor missing after buy")
		quit(1)
		return
	print("OK coffee decor visible")

	state.buy_prop("dual_monitor")
	await process_frame
	await process_frame
	if not _has_decor_named(decor, "Decor_dual_monitor"):
		push_error("FAIL dual_monitor decor missing after buy")
		quit(1)
		return
	print("OK dual_monitor decor visible")

	state.buy_prop("fish_tank")
	await process_frame
	await process_frame
	if not _has_decor_named(decor, "Decor_fish_tank"):
		push_error("FAIL fish_tank decor missing after buy")
		quit(1)
		return
	if decor.get_child_count() < 3:
		## Quiet props: one sprite each for coffee / dual_monitor / fish_tank (no washes).
		push_error("FAIL expected 3 prop sprites, got %d children" % decor.get_child_count())
		quit(1)
		return
	if decor.get_child_count() > 4:
		## Guard against decor creep (washes / duplicate stickers).
		push_error("FAIL decor too busy, got %d children" % decor.get_child_count())
		quit(1)
		return
	print("OK fish_tank decor + quiet overlays (%d nodes)" % decor.get_child_count())
	await _shot("office_decorated.png")

	## Working desks must still get WorkMonitor (existing feature).
	for t in state.staff_templates:
		if str(t["id"]) == "S02":
			state._hire_template(t, false)
			break
	var pid := ""
	for p in state.projects_pool:
		if int(p.get("stage", 1)) <= 1 and not bool(p.get("grey", false)):
			pid = str(p["id"])
			break
	if pid == "":
		push_error("FAIL no project")
		quit(1)
		return
	state.accept_project(pid)
	var boss_id := str(state.staff[0]["id"])
	state.assign_staff(boss_id, pid)
	await process_frame
	await process_frame
	var desks: Dictionary = main.get("desk_nodes")
	if not _has_work_monitor(desks.get(boss_id)):
		push_error("FAIL assigned desk lost WorkMonitor after decor")
		quit(1)
		return
	## Decor must survive assign refresh.
	if not _has_decor_named(decor, "Decor_fish_tank"):
		push_error("FAIL decor cleared after assign refresh")
		quit(1)
		return
	print("OK WorkMonitor + decor both present after assign")
	await _shot("office_decor_working.png")
	print("SMOKE OFFICE DECOR PASS")
	quit(0)


func _has_decor_named(decor: Control, name: String) -> bool:
	var pid := name.trim_prefix("Decor_")
	for c in decor.get_children():
		if c.has_meta("prop_id") and str(c.get_meta("prop_id")) == pid:
			return true
		if str(c.name).begins_with(name) or str(c.name).contains(name):
			return true
	return false


func _has_work_monitor(cell) -> bool:
	if cell == null or not (cell is Control):
		return false
	if cell.get_child_count() < 1:
		return false
	var stack = cell.get_child(0)
	return stack.get_node_or_null("WorkMonitor") != null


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
