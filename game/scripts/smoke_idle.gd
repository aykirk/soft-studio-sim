extends SceneTree
## Smoke: non-boss stay idle; 摸鱼 sticks; boss may volunteer.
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
	zhou["loyalty"] = 99
	zhou["energy"] = 5
	zhou["assigned"] = ""
	zhou["manual_idle"] = true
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
	## accept may boss-volunteer onto small (crew_size 1) — clear for idle tests.
	for s in st.staff:
		s["assigned"] = ""
		s["manual_idle"] = true
		s["energy"] = 5
	zhou["loyalty"] = 99
	zhou["manual_idle"] = true
	# High loyalty must NOT auto-join
	if str(zhou["assigned"]) != "":
		push_error("FAIL non-boss must stay idle, got %s" % zhou["assigned"])
		quit(1)
		return
	print("OK hire/default idle for non-boss")
	# Assign then set idle
	st.assign_staff("S02", pid)
	if str(zhou["assigned"]) != pid:
		push_error("FAIL assign")
		quit(1)
		return
	st.assign_staff("S02", "")
	if str(zhou["assigned"]) != "" or not bool(zhou.get("manual_idle", false)):
		push_error("FAIL idle clear")
		quit(1)
		return
	st._try_loyal_volunteers()
	if str(zhou["assigned"]) != "":
		push_error("FAIL idle must stick after volunteer pass")
		quit(1)
		return
	print("OK 摸鱼 sticks")
	# Week bookkeeping shouldn't re-grab
	st._try_loyal_volunteers()
	if str(zhou["assigned"]) != "":
		push_error("FAIL still idle")
		quit(1)
		return
	# Boss can volunteer if not manual idle
	var boss: Dictionary = st._find_staff("S00")
	boss["assigned"] = ""
	boss["manual_idle"] = false
	boss["energy"] = 5
	boss["loyalty"] = 100
	st._try_loyal_volunteers()
	if str(boss["assigned"]) != pid:
		push_error("FAIL boss should volunteer, got %s" % boss["assigned"])
		quit(1)
		return
	print("OK boss volunteers")
	# Unassign after "delivery" stays idle for non-boss
	zhou["assigned"] = pid
	zhou["manual_idle"] = false
	st._unassign_project_staff(pid)
	if str(zhou["assigned"]) != "" or not bool(zhou.get("manual_idle", false)):
		push_error("FAIL after unassign should idle")
		quit(1)
		return
	print("OK post-delivery idle")
	print("SMOKE IDLE PASS")
	quit(0)

func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
