extends SceneTree
## Smoke: MAX_ACTIVE_PROJECTS — accept 5 non-payment jobs, reject the 6th.
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_max_active_projects.gd
const GameStateScript = preload("res://scripts/game_state.gd")


func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	st.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), true,
		_j("res://data/tech.json")
	)
	st.cash = 500
	st.reputation = 5
	st.lead_board.clear()
	st.active.clear()

	var ids: Array = []
	for p in st.projects_pool:
		if bool(p.get("grey", false)):
			continue
		ids.append(str(p["id"]))
	if ids.size() < GameStateScript.MAX_ACTIVE_PROJECTS + 1:
		push_error("FAIL need at least %d pool projects" % (GameStateScript.MAX_ACTIVE_PROJECTS + 1))
		quit(1)
		return

	var msgs: Array = []
	st.message.connect(func (t: String): msgs.append(t))

	for i in range(GameStateScript.MAX_ACTIVE_PROJECTS):
		var before: int = st.working_project_count()
		st.accept_project(ids[i])
		if st.working_project_count() != before + 1:
			push_error("FAIL accept #%d did not add (working=%d)" % [i + 1, st.working_project_count()])
			quit(1)
			return

	if st.working_project_count() != GameStateScript.MAX_ACTIVE_PROJECTS:
		push_error("FAIL expected %d working, got %d" % [GameStateScript.MAX_ACTIVE_PROJECTS, st.working_project_count()])
		quit(1)
		return

	var before6: int = st.working_project_count()
	st.accept_project(ids[GameStateScript.MAX_ACTIVE_PROJECTS])
	if st.working_project_count() != before6:
		push_error("FAIL 6th accept should be rejected")
		quit(1)
		return
	var blocked := false
	for m in msgs:
		if "并行项目已满" in str(m) or "Pipeline full" in str(m):
			blocked = true
			break
	if not blocked:
		push_error("FAIL expected full-pipeline message")
		quit(1)
		return

	## Awaiting payment does not count toward the cap.
	st.active[0]["awaiting_payment"] = true
	var before_pay: int = st.working_project_count()
	if before_pay != GameStateScript.MAX_ACTIVE_PROJECTS - 1:
		push_error("FAIL awaiting_payment should free a slot (working=%d)" % before_pay)
		quit(1)
		return
	st.accept_project(ids[GameStateScript.MAX_ACTIVE_PROJECTS])
	if st.working_project_count() != before_pay + 1:
		push_error("FAIL should accept after one job enters payment")
		quit(1)
		return

	## Sales auto-accept must also respect the cap.
	while st.working_project_count() < GameStateScript.MAX_ACTIVE_PROJECTS:
		var fill_id := ""
		for pid in ids:
			var already := false
			for a in st.active:
				if str(a["id"]) == pid:
					already = true
					break
			if not already:
				fill_id = pid
				break
		if fill_id == "":
			break
		st.accept_project(fill_id)
	if st.working_project_count() < GameStateScript.MAX_ACTIVE_PROJECTS:
		push_error("FAIL could not refill to cap before sales check")
		quit(1)
		return
	if st._try_sales_auto_accept():
		push_error("FAIL sales auto-accept must refuse when at cap")
		quit(1)
		return

	print("SMOKE MAX_ACTIVE_PROJECTS PASS (cap=%d)" % GameStateScript.MAX_ACTIVE_PROJECTS)
	quit(0)


func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
