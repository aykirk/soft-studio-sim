extends SceneTree
const GameStateScript = preload("res://scripts/game_state.gd")
func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	var projects: Array = _j("res://data/projects.json").get("projects", [])
	var events: Array = _j("res://data/events.json").get("events", [])
	st.setup(projects, events, _j("res://data/staff.json"), true, _j("res://data/tech.json"))
	st.cash = 200
	if st.can_auto_assign():
		push_error("FAIL should be locked")
		quit(1)
		return
	st.grant_tech_for_test("T01")
	if not st.can_auto_assign():
		push_error("FAIL unlock norms")
		quit(1)
		return
	for t in st.staff_templates:
		if str(t["id"]) in ["S02", "S03"]:
			st._hire_template(t, false)
	## Medium project (crew_size 2): auto-assign fills to 2, not more.
	var pid := ""
	for p in st.projects_pool:
		if int(p.get("crew_size", st.project_suggested_crew(p))) == 2 and not bool(p.get("grey", false)):
			pid = str(p["id"])
			break
	if pid == "":
		push_error("FAIL no medium project")
		quit(1)
		return
	st.accept_project(pid)
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 4
	var n: int = st.auto_assign_all()
	var on: int = st.staff_on_project(pid).size()
	if on != 2 or n != 2:
		push_error("FAIL auto_assign crew want 2 got on=%d n=%d" % [on, n])
		quit(1)
		return
	## Extra idle staff must stay off the full project.
	var idle_ok := false
	for s in st.staff:
		if str(s["role"]) == "sales":
			continue
		if str(s["assigned"]) == "":
			idle_ok = true
			break
	if not idle_ok:
		push_error("FAIL expected leftover idle when crew full")
		quit(1)
		return
	print("SMOKE AUTO ASSIGN PASS n=", n, " on=", on)
	quit(0)
func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
