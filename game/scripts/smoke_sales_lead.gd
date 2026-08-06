extends SceneTree
const GameStateScript = preload("res://scripts/game_state.gd")
func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	st.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), true,
		_j("res://data/tech.json")
	)
	st.cash = 200
	for t in st.staff_templates:
		if str(t["id"]) == "S01":
			st._hire_template(t, false)
			break
	var sales: Dictionary = st._find_staff("S01")
	sales["loyalty"] = 90
	sales["energy"] = 5
	sales["skills"] = {"dev": 0, "qa": 0, "design": 0, "lead": 3}
	if st.lead_board.is_empty():
		st._add_leads(2, true, 1)
	# Locked without T07
	if st.can_sales_auto_accept():
		push_error("FAIL sales auto should be locked")
		quit(1)
		return
	if st._try_sales_auto_accept():
		push_error("FAIL auto-accept before unlock")
		quit(1)
		return
	st.grant_tech_for_test("T01")
	st.grant_tech_for_test("T07")
	if not st.can_sales_auto_accept():
		push_error("FAIL sales_ops unlock")
		quit(1)
		return
	var before: int = st.active.size()
	var pick: Dictionary = st._best_sales_lead_on_board()
	if pick.is_empty():
		push_error("FAIL no lead to pick")
		quit(1)
		return
	st.accept_project(str(pick["id"]), "S01")
	if st.active.size() <= before:
		push_error("FAIL accept did not add project")
		quit(1)
		return
	if int(sales["loyalty"]) < 90:
		push_error("FAIL loyalty should bump")
		quit(1)
		return
	st._add_leads(2, true, 1)
	var hit := false
	for i in range(40):
		while st.working_project_count() >= GameStateScript.MAX_ACTIVE_PROJECTS:
			st.active.pop_back()
		if st.lead_board.is_empty():
			st._add_leads(2, true, 1)
		st.rng.seed = i * 97 + 3
		if st._try_sales_auto_accept():
			hit = true
			break
	if not hit:
		push_error("FAIL never auto-accepted in 40 tries")
		quit(1)
		return
	print("SMOKE SALES LEAD PASS")
	quit(0)
func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
