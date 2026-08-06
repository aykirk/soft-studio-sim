extends SceneTree
## Smoke: assigned desk cells show WorkMonitor; idle do not.
## Run: Godot --path game --headless --script res://scripts/smoke_office_work.gd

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
	## Skip title: force a fresh run like other bots.
	if main.has_method("_start_from_title"):
		main.call("_start_from_title", true)
	await process_frame
	await process_frame
	var state = main.get("state")
	if state == null:
		push_error("FAIL no state")
		quit(1)
		return
	## Hire two more + accept a medium project (crew_size 2).
	state.cash = 200
	for t in state.staff_templates:
		if str(t["id"]) == "S02":
			state._hire_template(t, false)
			break
	var pid := ""
	for p in state.projects_pool:
		if int(p.get("crew_size", state.project_suggested_crew(p))) == 2 and not bool(p.get("grey", false)):
			pid = str(p["id"])
			break
	if pid == "":
		push_error("FAIL no project")
		quit(1)
		return
	state.accept_project(pid)
	## Clear assignments first.
	for s in state.staff:
		s["assigned"] = ""
		s["energy"] = 4
	state.state_changed.emit()
	await process_frame
	var desks: Dictionary = main.get("desk_nodes")
	if desks.is_empty():
		push_error("FAIL no desk_nodes after idle refresh")
		quit(1)
		return
	for sid in desks.keys():
		var cell: Control = desks[sid]
		if cell.get_node_or_null("CharBtn") != null or _has_work_monitor(cell):
			## CharBtn lives under stack; monitor must be absent while idle.
			if _has_work_monitor(cell):
				push_error("FAIL idle desk %s still has WorkMonitor" % sid)
				quit(1)
				return
	print("OK idle desks have no WorkMonitor")
	## Assign boss + hired.
	var boss_id := str(state.staff[0]["id"])
	state.assign_staff(boss_id, pid)
	state.assign_staff("S02", pid)
	await process_frame
	await process_frame
	desks = main.get("desk_nodes")
	for sid in [boss_id, "S02"]:
		if not desks.has(sid):
			push_error("FAIL missing desk %s" % sid)
			quit(1)
			return
		if not _has_work_monitor(desks[sid]):
			push_error("FAIL assigned %s missing WorkMonitor" % sid)
			quit(1)
			return
	print("OK assigned desks show WorkMonitor")
	## Unassign → overlay gone.
	state.assign_staff("S02", "")
	await process_frame
	desks = main.get("desk_nodes")
	if _has_work_monitor(desks["S02"]):
		push_error("FAIL idle after unassign still has WorkMonitor")
		quit(1)
		return
	print("OK unassign clears WorkMonitor")
	print("SMOKE OFFICE WORK PASS")
	quit(0)


func _has_work_monitor(cell: Control) -> bool:
	if cell == null or cell.get_child_count() < 1:
		return false
	var stack := cell.get_child(0)
	return stack.get_node_or_null("WorkMonitor") != null
