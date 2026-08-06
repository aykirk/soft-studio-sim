extends SceneTree
## Smoke: company cash events selectable + cash deltas apply.
## Run: Godot --path game --headless --script res://scripts/smoke_cash_events.gd
const GameStateScript = preload("res://scripts/game_state.gd")

const CASH_IDS := ["E13", "E14", "E15", "E16", "E17"]

func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	st.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), false,
		_j("res://data/tech.json")
	)
	## Data presence + bilingual + cash effects
	var by_id: Dictionary = {}
	for e in st.events_pool:
		by_id[str(e.get("id", ""))] = e
	for eid in CASH_IDS:
		if not by_id.has(eid):
			push_error("FAIL missing event %s" % eid)
			quit(1)
			return
		var e: Dictionary = by_id[eid]
		if str(e.get("title_en", "")) == "" or str(e.get("body_en", "")) == "":
			push_error("FAIL %s missing EN fields" % eid)
			quit(1)
			return
		var has_cash := false
		for ck in ["choice_a", "choice_b", "choice_c"]:
			if not e.has(ck):
				continue
			if e[ck].get("effects", {}).has("cash"):
				has_cash = true
				if str(e[ck].get("label_en", "")) == "":
					push_error("FAIL %s %s missing label_en" % [eid, ck])
					quit(1)
					return
		if not has_cash:
			push_error("FAIL %s has no cash effect" % eid)
			quit(1)
			return
	print("OK cash event data")

	## Need an active project (events attach to projects; cash still applies)
	st.cash = 100
	st.reputation = 2
	st.phase = 2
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

	## Force-pick each cash event into pending and resolve choice_a cash delta
	for eid in CASH_IDS:
		var e: Dictionary = by_id[eid]
		st.pending_event = e.duplicate(true)
		st.pending_event_project_id = str(a["id"])
		var fx: Dictionary = e.get("choice_a", {}).get("effects", {})
		var delta: int = int(fx.get("cash", 0))
		var before: int = int(st.cash)
		st.resolve_event_choice("choice_a")
		if int(st.cash) != before + delta:
			push_error("FAIL %s cash %d -> %d expected %d" % [eid, before, st.cash, before + delta])
			quit(1)
			return
		if st.has_pending_event():
			push_error("FAIL %s still pending" % eid)
			quit(1)
			return
		print("OK %s choice_a cash %+d" % [eid, delta])

	## min_reputation gates E13 when rep low
	st.reputation = 0
	st.phase = 2
	st.boss_origin = "office_drone"
	var pool_low: Array = []
	for raw_e in st.events_pool:
		var e2: Dictionary = raw_e
		if not st._event_is_valid(e2):
			continue
		if int(e2.get("unlock_phase", 1)) > int(st.phase):
			continue
		if int(st.reputation) < int(e2.get("min_reputation", -999)):
			continue
		pool_low.append(str(e2.get("id", "")))
	if "E13" in pool_low:
		push_error("FAIL E13 should require min_reputation")
		quit(1)
		return
	st.reputation = 1
	var pool_ok: Array = []
	for raw_e in st.events_pool:
		var e3: Dictionary = raw_e
		if not st._event_is_valid(e3):
			continue
		if int(e3.get("unlock_phase", 1)) > int(st.phase):
			continue
		if int(st.reputation) < int(e3.get("min_reputation", -999)):
			continue
		pool_ok.append(str(e3.get("id", "")))
	if not ("E13" in pool_ok):
		push_error("FAIL E13 should appear at reputation>=1")
		quit(1)
		return
	print("OK E13 min_reputation gate")

	## origin_weight: rich_kid boosts E13 vs techie
	st.boss_origin = "rich_kid"
	var w_rich: float = float(st._event_roll_weight(by_id["E13"]))
	st.boss_origin = "techie"
	var w_tech: float = float(st._event_roll_weight(by_id["E13"]))
	if w_rich <= w_tech:
		push_error("FAIL E13 origin_weight rich_kid should outweigh techie (%s vs %s)" % [w_rich, w_tech])
		quit(1)
		return
	st.boss_origin = "techie"
	var w_loan_tech: float = float(st._event_roll_weight(by_id["E17"]))
	st.boss_origin = "rich_kid"
	var w_loan_rich: float = float(st._event_roll_weight(by_id["E17"]))
	if w_loan_tech <= w_loan_rich:
		push_error("FAIL E17 origin_weight techie should outweigh rich_kid")
		quit(1)
		return
	print("OK origin_weight")

	## Forced raise can select a cash event from pool
	st.reputation = 2
	st.phase = 2
	st.boss_origin = "office_drone"
	st.turns_since_event = 9
	st.rng.seed = 42
	var raised := false
	for _i in range(40):
		st.pending_event = {}
		st.pending_event_project_id = ""
		st.clock_paused = false
		if st._try_raise_event(a, true):
			var rid := str(st.pending_event.get("id", ""))
			if rid in CASH_IDS:
				raised = true
				var before2: int = int(st.cash)
				var delta2: int = int(st.pending_event.get("choice_b", {}).get("effects", {}).get("cash", 0))
				st.resolve_event_choice("choice_b")
				if int(st.cash) != before2 + delta2:
					push_error("FAIL raised %s cash mismatch" % rid)
					quit(1)
					return
				print("OK force-raise hit %s" % rid)
				break
	if not raised:
		## Not a hard fail if RNG never hits cash ids among many events — verify pool inclusion instead
		var in_pool := false
		st.pending_event = {}
		## Shrink pool to only cash events and force raise
		st.events_pool = []
		for eid in CASH_IDS:
			st.events_pool.append(by_id[eid])
		if st._try_raise_event(a, true):
			in_pool = str(st.pending_event.get("id", "")) in CASH_IDS
		if not in_pool:
			push_error("FAIL cash-only pool did not raise")
			quit(1)
			return
		print("OK cash-only pool raise %s" % st.pending_event.get("id", ""))
		st.resolve_event_choice("choice_a")

	print("SMOKE CASH EVENTS PASS")
	quit(0)


func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
