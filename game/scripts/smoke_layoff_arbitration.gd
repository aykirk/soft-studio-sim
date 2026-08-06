extends SceneTree
## Smoke: player layoff can force E18 arbitration; settle costs cash; pool skips E18.
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_layoff_arbitration.gd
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

	## E18 must exist and be manual/weight 0
	var e18: Dictionary = {}
	for e in st.events_pool:
		if str(e.get("id", "")) == "E18":
			e18 = e
			break
	if e18.is_empty():
		push_error("FAIL E18 missing from events.json")
		quit(1)
		return
	if float(e18.get("weight", 99)) > 0.0 or not bool(e18.get("manual_only", false)):
		push_error("FAIL E18 should be weight=0 and manual_only")
		quit(1)
		return
	if str(e18.get("trigger", "")) != "layoff":
		push_error("FAIL E18 trigger should be layoff")
		quit(1)
		return
	print("OK E18 data")

	## Hire someone fireable
	var hire_id := ""
	for t in st.staff_templates:
		var tid := str(t.get("id", ""))
		if tid == "S00" or str(t.get("role", "")) == "boss":
			continue
		if str(t.get("role", "")) == "ai":
			continue
		if st._hire_template(t, false):
			hire_id = tid
			break
	if hire_id == "":
		push_error("FAIL could not hire staff")
		quit(1)
		return

	## Force arbitration on fire
	st.layoff_arbitration_chance_override = 1.0
	var raised := [false]
	st.event_raised.connect(func(ev: Dictionary, _pid: String) -> void:
		raised[0] = str(ev.get("id", "")) == "E18"
	)
	if not st.fire_staff(hire_id):
		push_error("FAIL fire_staff failed")
		quit(1)
		return
	if not raised[0] or not st.has_pending_event():
		push_error("FAIL expected E18 pending after forced layoff")
		quit(1)
		return
	if str(st.pending_event.get("id", "")) != "E18":
		push_error("FAIL pending id %s" % st.pending_event.get("id", ""))
		quit(1)
		return
	print("OK fire forces E18")

	## Settle choice drops cash
	var cash0: int = int(st.cash)
	var settle_delta: int = int(st.pending_event.get("choice_a", {}).get("effects", {}).get("cash", 0))
	if settle_delta >= 0:
		push_error("FAIL choice_a should cost cash")
		quit(1)
		return
	st.resolve_event_choice("choice_a")
	if st.has_pending_event():
		push_error("FAIL event should clear after settle")
		quit(1)
		return
	if int(st.cash) != cash0 + settle_delta:
		push_error("FAIL cash %d expected %d" % [st.cash, cash0 + settle_delta])
		quit(1)
		return
	print("OK settle cash %d → %d" % [cash0, st.cash])

	## Deferred queue: simulate busy modal then flush next week
	st.layoff_arbitration_chance_override = 1.0
	var hire2 := ""
	for t in st.staff_templates:
		var tid := str(t.get("id", ""))
		if st.hired_ids.has(tid):
			continue
		if tid == "S00" or str(t.get("role", "")) in ["boss", "ai"]:
			continue
		if st._hire_template(t, false):
			hire2 = tid
			break
	if hire2 == "":
		push_error("FAIL need second hire for defer test")
		quit(1)
		return
	## Inject a fake pending so fire cannot run — instead queue via helpers
	st.pending_event = {"id": "E01", "title": "block", "choice_a": {"label": "x", "effects": {}}}
	st.pending_event_project_id = "x"
	## Direct queue path (fire_staff refuses while pending)
	st._maybe_trigger_layoff_arbitration({
		"name": "测试员", "name_en": "Tester", "role": "dev",
		"loyalty": 80, "level": 3, "hired_turn": 1,
	})
	if not st.pending_layoff_arbitration:
		push_error("FAIL expected deferred arbitration flag")
		quit(1)
		return
	## Clear blocker and flush via week-end path
	st.pending_event = {}
	st.pending_event_project_id = ""
	if not st._try_flush_layoff_arbitration():
		push_error("FAIL flush deferred arbitration")
		quit(1)
		return
	if str(st.pending_event.get("id", "")) != "E18":
		push_error("FAIL flushed event not E18")
		quit(1)
		return
	st.resolve_event_choice("choice_c")
	print("OK deferred flush")

	## Pool must not pick E18 even when forced
	st.pending_event = {}
	st.pending_event_project_id = ""
	st.cash = 200
	## Accept a project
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
	var saw_e18 := false
	for i in range(40):
		st.pending_event = {}
		st.pending_event_project_id = ""
		if st._try_raise_event(a, true):
			if str(st.pending_event.get("id", "")) == "E18":
				saw_e18 = true
				break
	if saw_e18:
		push_error("FAIL E18 appeared in normal project event pool")
		quit(1)
		return
	print("OK pool excludes E18")

	## Voluntary resign does not raise E18 at override (only fire_staff path)
	st.pending_event = {}
	st.pending_event_project_id = ""
	st.layoff_arbitration_chance_override = 1.0
	var hire3 := ""
	for t in st.staff_templates:
		var tid := str(t.get("id", ""))
		if st.hired_ids.has(tid):
			continue
		if tid == "S00" or str(t.get("role", "")) in ["boss", "ai"]:
			continue
		if st._hire_template(t, false):
			hire3 = tid
			break
	if hire3 == "":
		push_error("FAIL need third hire")
		quit(1)
		return
	var raised2 := [false]
	st.event_raised.connect(func(ev: Dictionary, _pid: String) -> void:
		if str(ev.get("id", "")) == "E18":
			raised2[0] = true
	)
	st._staff_resign(hire3, 2)
	if raised2[0] or st.has_pending_event():
		push_error("FAIL resign should not trigger arbitration")
		quit(1)
		return
	print("OK resign skips arbitration")

	print("SMOKE LAYOFF ARBITRATION PASS")
	quit(0)


func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
