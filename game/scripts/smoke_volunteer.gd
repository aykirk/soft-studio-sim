extends SceneTree
## Smoke: non-boss never auto-volunteers; low loyalty idle; boss may join.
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
		if str(t["id"]) == "S02":
			st._hire_template(t, false)
			break
	var zhou: Dictionary = st._find_staff("S02")
	zhou["loyalty"] = 80
	zhou["assigned"] = ""
	zhou["manual_idle"] = true
	zhou["energy"] = 4
	var pid := ""
	for p in st.projects_pool:
		if int(p.get("stage", 1)) <= 1 and not bool(p.get("grey", false)):
			pid = str(p["id"])
			break
	if pid == "":
		push_error("no project")
		quit(1)
		return
	st.accept_project(pid)
	if str(zhou["assigned"]) != "":
		push_error("FAIL high-loyalty non-boss must NOT volunteer, got %s" % zhou["assigned"])
		quit(1)
		return
	print("OK non-boss no auto-volunteer")
	for t in st.staff_templates:
		if str(t["id"]) == "S06":
			st._hire_template(t, false)
			break
	var chen: Dictionary = st._find_staff("S06")
	chen["loyalty"] = 40
	chen["assigned"] = ""
	chen["manual_idle"] = true
	var n: int = st._try_loyal_volunteers()
	if str(chen["assigned"]) != "":
		push_error("FAIL low loyalty should not volunteer")
		quit(1)
		return
	print("OK low loyalty idle; joined_this_pass=", n)
	print("SMOKE VOLUNTEER PASS")
	quit(0)

func _j(path: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if typeof(d) == TYPE_DICTIONARY else {}
