extends SceneTree
## Smoke: crew_size=1 allows role rotation when a track is done (QA → Dev → …).
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_crew_rotation.gd

const GameStateScript = preload("res://scripts/game_state.gd")


func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	var projects: Array = _j("res://data/projects.json").get("projects", [])
	var events: Array = _j("res://data/events.json").get("events", [])
	st.setup(projects, events, _j("res://data/staff.json"), true, _j("res://data/tech.json"))
	st.cash = 400
	st.grant_tech_for_test("T01")
	for t in st.staff_templates:
		if str(t["id"]) in ["S02", "S03", "S04"]:
			st._hire_template(t, false)

	var small_id := ""
	var small_raw := {}
	for p in st.projects_pool:
		if int(p.get("crew_size", 0)) == 1 and not bool(p.get("grey", false)):
			if int(p.get("req_design", 0)) > 0 and int(p.get("req_dev", 0)) > 0 and int(p.get("req_qa", 0)) > 0:
				small_id = str(p["id"])
				small_raw = p
				break
	if small_id == "":
		push_error("FAIL no small 3-track project")
		quit(1)
		return

	st.accept_project(small_id)
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 6
		s["manual_idle"] = true

	# --- Still-useful occupant blocks 2nd assignee (cap intact) ---
	st.assign_staff("S03", small_id) # QA
	if st.staff_on_project(small_id).size() != 1:
		push_error("FAIL QA not on small")
		quit(1)
		return
	st.assign_staff("S02", small_id) # Dev while QA still useful
	if str(_find(st, "S02").get("assigned", "")) == small_id:
		push_error("FAIL should refuse 2nd while QA still useful")
		quit(1)
		return
	print("OK refuse while occupant still useful")

	# --- QA fills track → auto step-down ---
	var a := _active(st, small_id)
	a["progress_qa"] = float(small_raw["req_qa"])
	var n_rel: int = st._release_phase_done_crew(small_id)
	if n_rel < 1 or str(_find(st, "S03").get("assigned", "")) != "":
		push_error("FAIL QA should auto-release after qa full (n=%d assigned=%s)" % [
			n_rel, str(_find(st, "S03").get("assigned", ""))
		])
		quit(1)
		return
	if not st.staff_useful_on_project(a, _find(st, "S02")):
		push_error("FAIL dev should still be useful")
		quit(1)
		return
	print("OK QA auto-release when track full")

	# --- Dev can take the freed seat and push progress ---
	st.assign_staff("S02", small_id)
	if str(_find(st, "S02").get("assigned", "")) != small_id:
		push_error("FAIL dev should assign after QA left")
		quit(1)
		return
	var before_dev := float(a["progress_dev"])
	st._apply_work_delta(1.0)
	a = _active(st, small_id)
	if float(a["progress_dev"]) <= before_dev:
		push_error("FAIL dev should advance progress_dev")
		quit(1)
		return
	print("OK dev advances after rotation")

	# --- Design → Dev chain via swap-on-assign (no prior release call) ---
	st._unassign_project_staff(small_id)
	for i in range(st.active.size() - 1, -1, -1):
		if str(st.active[i]["id"]) == small_id:
			st.active.remove_at(i)
	st.accept_project(small_id)
	a = _active(st, small_id)
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 6
		s["manual_idle"] = true
	st.assign_staff("S04", small_id) # PM
	a["progress_design"] = float(small_raw["req_design"])
	## Full crew + done PM: assigning Dev should swap
	if not st.project_has_crew_slot(small_id, "S02"):
		push_error("FAIL slot should open for useful Dev when PM done")
		quit(1)
		return
	st.assign_staff("S02", small_id)
	if str(_find(st, "S04").get("assigned", "")) == small_id:
		push_error("FAIL PM should be bumped when Dev assigned")
		quit(1)
		return
	if str(_find(st, "S02").get("assigned", "")) != small_id:
		push_error("FAIL Dev should be on project after swap")
		quit(1)
		return
	print("OK design-done swap for Dev")

	# --- Auto-assign rotates onto bottleneck after QA done ---
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 6
		s["manual_idle"] = false
	st.assign_staff("S03", small_id)
	a = _active(st, small_id)
	a["progress_qa"] = float(small_raw["req_qa"])
	a["progress_design"] = 0.0
	a["progress_dev"] = 0.0
	var joined: int = st.auto_assign_all()
	if str(_find(st, "S03").get("assigned", "")) == small_id:
		push_error("FAIL auto_assign should release done QA")
		quit(1)
		return
	var on_dev := false
	for s in st.staff:
		if str(s.get("assigned", "")) == small_id and str(s.get("role", "")) in ["dev", "boss", "ai", "hybrid", "pm", "design"]:
			on_dev = true
			break
	if not on_dev:
		push_error("FAIL auto_assign should put useful role on small (joined=%d)" % joined)
		quit(1)
		return
	print("OK auto_assign rotates after QA done")

	print("SMOKE CREW ROTATION PASS")
	quit(0)


func _find(st, sid: String) -> Dictionary:
	for s in st.staff:
		if str(s["id"]) == sid:
			return s
	return {}


func _active(st, pid: String) -> Dictionary:
	for a in st.active:
		if str(a["id"]) == pid:
			return a
	return {}


func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
