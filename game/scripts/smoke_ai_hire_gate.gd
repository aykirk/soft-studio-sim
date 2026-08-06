extends SceneTree
## Smoke: AI avatar stays out of hire pool until phase 2 (mid/late).
const GameStateScript = preload("res://scripts/game_state.gd")


func _init() -> void:
	## --- Full campaign: early weeks ---
	var st: RefCounted = GameStateScript.new()
	st.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), false,
		_j("res://data/tech.json")
	)
	if st.phase != 1 or st.turn != 1:
		push_error("FAIL expected start phase=1 turn=1")
		quit(1)
		return
	if st.ai_hire_unlocked():
		push_error("FAIL AI should be locked at start")
		quit(1)
		return
	if _pool_has_ai(st.available_hires()):
		push_error("FAIL early available_hires must exclude ai")
		quit(1)
		return
	## Force many interview rolls — never pick AI while locked
	for i in range(24):
		st.interview_cache.clear()
		st.interview_turn = -1
		st.rng.seed = 1000 + i
		var cands: Array = st.interview_candidates()
		if _pool_has_ai(cands):
			push_error("FAIL interview showed ai while locked (seed %d)" % (1000 + i))
			quit(1)
			return
	st.hire_by_id("S20")
	if st.hired_ids.has("S20"):
		push_error("FAIL hire_by_id must refuse locked AI")
		quit(1)
		return
	print("OK early full campaign: no AI in hire pool")

	## Unlock via phase (full: turn>=10 → phase 2)
	st.turn = 10
	st.phase = 2
	st.interview_cache.clear()
	st.interview_turn = -1
	if not st.ai_hire_unlocked():
		push_error("FAIL AI should unlock at phase 2")
		quit(1)
		return
	if not _pool_has_ai(st.available_hires()):
		push_error("FAIL phase 2 available_hires should include ai")
		quit(1)
		return
	var saw_ai := false
	for i in range(40):
		st.interview_cache.clear()
		st.interview_turn = -1
		st.rng.seed = 2000 + i
		if _pool_has_ai(st.interview_candidates()):
			saw_ai = true
			break
	if not saw_ai:
		## Pool includes AI; weighted pick may miss — assert pool is enough
		print("OK phase2 pool has AI (interview RNG miss is ok)")
	else:
		print("OK phase2 interview can show AI")
	st.cash = 200
	st.hire_by_id("S20")
	if not st.hired_ids.has("S20"):
		push_error("FAIL hire_by_id should succeed after unlock")
		quit(1)
		return
	print("OK hire AI after phase unlock")

	## --- Demo: still locked early; unlocks mid-demo (phase at turn 6) ---
	var demo: RefCounted = GameStateScript.new()
	demo.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), true,
		_j("res://data/tech.json")
	)
	if demo.ai_hire_unlocked() or _pool_has_ai(demo.available_hires()):
		push_error("FAIL demo early must lock AI")
		quit(1)
		return
	demo.turn = 6
	demo.phase = 2
	if not demo.ai_hire_unlocked() or not _pool_has_ai(demo.available_hires()):
		push_error("FAIL demo late (phase 2) should allow AI")
		quit(1)
		return
	print("OK demo: AI appears in latter segment (phase 2 / ~week 6)")
	print("ALL OK smoke_ai_hire_gate")
	quit(0)


func _pool_has_ai(pool: Array) -> bool:
	for t in pool:
		if str(t.get("role", "")) == "ai":
			return true
	return false


func _j(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("missing %s" % path)
		return {}
	var data = JSON.parse_string(f.get_as_text())
	return data if typeof(data) == TYPE_DICTIONARY else {}
