extends SceneTree
## Smoke: project crew_size caps assign / auto-assign; understaff slows pace.
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_crew_size.gd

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

	# --- Small project: crew_size 1, reject 2nd assignee ---
	var small_id := ""
	for p in st.projects_pool:
		if int(p.get("crew_size", 0)) == 1 and not bool(p.get("grey", false)):
			small_id = str(p["id"])
			break
	if small_id == "":
		push_error("FAIL no small project")
		quit(1)
		return
	if st.project_suggested_crew({"id": small_id}) != 1:
		## Prefer raw from pool
		pass
	var small_raw := {}
	for p in st.projects_pool:
		if str(p["id"]) == small_id:
			small_raw = p
			break
	if st.project_suggested_crew(small_raw) != 1:
		push_error("FAIL small suggested crew != 1")
		quit(1)
		return
	st.accept_project(small_id)
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 4
	var boss_id := str(st.staff[0]["id"])
	st.assign_staff(boss_id, small_id)
	if st.staff_on_project(small_id).size() != 1:
		push_error("FAIL boss not on small")
		quit(1)
		return
	st.assign_staff("S02", small_id)
	if str(_find(st, "S02").get("assigned", "")) == small_id:
		push_error("FAIL small project accepted 2nd staff (should refuse)")
		quit(1)
		return
	print("OK small full refuse")

	# --- Large project needs 3; understaff pace < 1 ---
	st._unassign_project_staff(small_id)
	## Drop small from active so parallel room exists
	for i in range(st.active.size() - 1, -1, -1):
		if str(st.active[i]["id"]) == small_id:
			st.active.remove_at(i)
	var large_id := ""
	for p in st.projects_pool:
		if int(p.get("crew_size", 0)) >= 3 and not bool(p.get("grey", false)):
			large_id = str(p["id"])
			break
	if large_id == "":
		push_error("FAIL no large project")
		quit(1)
		return
	st.reputation = 5
	st.accept_project(large_id)
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 4
	st.assign_staff(boss_id, large_id)
	var a_large := {}
	for row in st.active:
		if str(row["id"]) == large_id:
			a_large = row
			break
	var pace1: float = st.project_crew_pace_mult(a_large)
	if pace1 >= 0.99:
		push_error("FAIL understaffed large should slow pace, got %s" % pace1)
		quit(1)
		return
	st.assign_staff("S02", large_id)
	st.assign_staff("S03", large_id)
	if st.staff_on_project(large_id).size() != 3:
		push_error("FAIL large should take 3, got %d" % st.staff_on_project(large_id).size())
		quit(1)
		return
	st.assign_staff("S04", large_id)
	if str(_find(st, "S04").get("assigned", "")) == large_id:
		push_error("FAIL large accepted 4th staff")
		quit(1)
		return
	var pace_full: float = st.project_crew_pace_mult(a_large)
	if pace_full < 0.99:
		push_error("FAIL full crew pace should be 1, got %s" % pace_full)
		quit(1)
		return
	print("OK large crew + understaff pace")

	# --- Auto-assign respects crew ---
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 4
	## Clear actives except one medium
	st.active.clear()
	var mid_id := ""
	for p in st.projects_pool:
		if int(p.get("crew_size", 0)) == 2 and not bool(p.get("grey", false)):
			mid_id = str(p["id"])
			break
	st.accept_project(mid_id)
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 4
	var n: int = st.auto_assign_all()
	var on_mid: int = st.staff_on_project(mid_id).size()
	if on_mid != 2:
		push_error("FAIL auto_assign mid crew want 2 got %d (joined=%d)" % [on_mid, n])
		quit(1)
		return
	if n != 2:
		push_error("FAIL auto_assign should join exactly 2, got %d" % n)
		quit(1)
		return
	print("OK auto_assign respects crew_size")
	print("SMOKE CREW SIZE PASS")
	quit(0)


func _find(st, sid: String) -> Dictionary:
	for s in st.staff:
		if str(s["id"]) == sid:
			return s
	return {}


func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
