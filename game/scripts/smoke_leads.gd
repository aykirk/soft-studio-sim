extends SceneTree
## Smoke: lead board does not dry up after accepting many jobs / late weeks.
const GameStateScript = preload("res://scripts/game_state.gd")

func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	st.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), false,
		_j("res://data/tech.json")
	)
	st.cash = 500
	st.reputation = 3
	st.cert_level = 0
	st.phase = 2
	var pool0: int = st.projects_pool.size()
	# Accept until we'd have emptied the old pool
	var accepted := 0
	var ids: Array = []
	for p in st.projects_pool.duplicate():
		ids.append(str(p["id"]))
	for pid in ids:
		if accepted >= 12:
			break
		if bool(st._find_pool_project(pid).get("grey", false)):
			continue
		# Clear active so we can accept many (simulate finished jobs)
		st.active.clear()
		st.lead_board.clear()
		st.accept_project(pid)
		accepted += 1
		# Finish immediately
		if not st.active.is_empty():
			var a: Dictionary = st.active[0]
			st._unassign_project_staff(str(a["id"]))
			st.active.clear()
	if st.projects_pool.size() < pool0:
		# Pool must not shrink below catalog (templates stay / restore)
		st._sync_pool_from_catalog()
	if st.projects_pool.size() < pool0:
		push_error("FAIL pool shrunk permanently %d < %d" % [st.projects_pool.size(), pool0])
		quit(1)
		return
	print("OK pool retained after ", accepted, " accepts")
	# Starve board + cooldowns like late game
	st.lead_board.clear()
	st.lead_cooldown.clear()
	for p in st.projects_catalog:
		st.lead_cooldown[str(p["id"])] = 3
	st.weeks_board_empty = 2
	st.turn = 14
	st._ensure_lead_board_fed()
	if st.lead_board.is_empty():
		push_error("FAIL board still empty after ensure")
		quit(1)
		return
	print("OK starved board recovered size=", st.lead_board.size())
	# Simulate many week refills with empty start
	var empty_weeks := 0
	for w in range(10):
		st.turn = 10 + w
		st._age_lead_board()
		st._tick_lead_cooldowns()
		st._add_leads(1)
		st._ensure_lead_board_fed()
		if st.lead_board.is_empty():
			empty_weeks += 1
	if empty_weeks > 1:
		push_error("FAIL too many empty weeks: %d" % empty_weeks)
		quit(1)
		return
	print("OK 10-week refill empty_weeks=", empty_weeks)
	print("SMOKE LEADS PASS")
	quit(0)

func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
