extends SceneTree
## Smoke: event choice risks can delay / ghost / resign.
const GameStateScript = preload("res://scripts/game_state.gd")

func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	st.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), false,
		_j("res://data/tech.json")
	)
	st.cash = 200
	st.reputation = 2
	## Hire a non-boss so resign can fire
	for t in st.staff_templates:
		if str(t.get("id", "")) == "S02":
			st._hire_template(t, false)
			break
	if st.staff.size() < 2:
		push_error("FAIL need hired staff for resign test")
		quit(1)
		return
	## Accept a normal project
	var pid := ""
	for p in st.projects_pool:
		if bool(p.get("grey", false)):
			continue
		pid = str(p["id"])
		break
	st.lead_board.clear()
	st.accept_project(pid)
	if st.active.is_empty():
		push_error("FAIL no active project")
		quit(1)
		return
	var a: Dictionary = st.active[0]
	var turns0: int = int(a["turns_left"])
	## Force delay risk
	st.rng.seed = 1
	st._apply_effect_risks(a, {"delay_chance": 1.0, "delay_weeks": 2})
	if int(a["turns_left"]) != turns0 + 2:
		push_error("FAIL delay not applied %d vs %d" % [a["turns_left"], turns0 + 2])
		quit(1)
		return
	print("OK delay_chance")
	## Ghost risk collapses project
	st._apply_effect_risks(a, {"ghost_chance": 1.0})
	if not st.active.is_empty():
		push_error("FAIL ghost did not collapse")
		quit(1)
		return
	print("OK ghost_chance")
	## Fresh project + resign
	st.accept_project(pid)
	a = st.active[0]
	for s in st.staff:
		if str(s.get("role", "")) != "boss":
			s["assigned"] = str(a["id"])
	var staff_n: int = st.staff.size()
	st._apply_effect_risks(a, {"resign_chance": 1.0})
	if st.staff.size() >= staff_n:
		push_error("FAIL resign did not remove staff")
		quit(1)
		return
	print("OK resign_chance")
	## Abandon
	st.active.clear()
	st.accept_project(pid)
	a = st.active[0]
	st._apply_effect_risks(a, {"abandon_chance": 1.0})
	if not st.active.is_empty():
		push_error("FAIL abandon did not collapse")
		quit(1)
		return
	print("OK abandon_chance")
	## Data: E04 choice_b must force resign
	var e04: Dictionary = {}
	for e in st.events_pool:
		if str(e.get("id", "")) == "E04":
			e04 = e
			break
	var fx: Dictionary = e04.get("choice_b", {}).get("effects", {})
	if float(fx.get("resign_chance", 0.0)) < 0.99:
		push_error("FAIL E04 choice_b missing resign_chance")
		quit(1)
		return
	print("OK E04 data risks")
	print("SMOKE EVENT RISKS PASS")
	quit(0)

func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
