extends SceneTree
## Smoke: overtime → bald + ailment; side gig boss-only; raise / resign.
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
	# Hire a human
	for t in st.staff_templates:
		if str(t["id"]) == "S02":
			st._hire_template(t, false)
			break
	var zhou: Dictionary = st._find_staff("S02")
	zhou["assigned"] = "dummy_job"
	zhou["energy"] = 4
	# Two overtime ticks → bald
	st._tick_overtime_consequences(zhou)
	st._tick_overtime_consequences(zhou)
	if not bool(zhou.get("bald", false)):
		push_error("FAIL expected bald after 2 OT")
		quit(1)
		return
	print("OK bald after OT=", zhou["overtime_count"])
	# More OT → ailment
	st._tick_overtime_consequences(zhou)
	st._tick_overtime_consequences(zhou)
	if str(zhou.get("ailment", "")) == "":
		push_error("FAIL expected ailment")
		quit(1)
		return
	print("OK ailment=", zhou["ailment"], " label=", st.ailment_label(zhou))
	# AI skips bald/ailment
	for t in st.staff_templates:
		if str(t["id"]) == "S20":
			st._hire_template(t, false)
			break
	var ai: Dictionary = st._find_staff("S20")
	ai["assigned"] = "dummy"
	for _i in range(5):
		st._tick_overtime_consequences(ai)
	if bool(ai.get("bald", false)) or str(ai.get("ailment", "")) != "":
		push_error("FAIL AI should skip bald/ailment")
		quit(1)
		return
	print("OK AI immune")
	# Gig boss-only
	st.lead_board.clear()
	st.active.clear()
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = 5
	if st.start_side_gig("didi", "S02"):
		push_error("FAIL non-boss should not gig")
		quit(1)
		return
	if not st.start_side_gig("didi", "S00"):
		push_error("FAIL boss should gig")
		quit(1)
		return
	print("OK gig boss-only")
	# Bald texture path exists
	var path := "res://assets/chars/ch_dev_bald_f0.png"
	if not ResourceLoader.exists(path) and not FileAccess.file_exists(path):
		push_error("FAIL missing bald asset %s" % path)
		quit(1)
		return
	print("OK bald asset present")

	# --- Raise / quit ---
	st.active.clear()
	for s in st.staff:
		s["assigned"] = ""
	zhou = st._find_staff("S02")
	var wage0 := int(zhou["wage"])
	if not st._bump_skill(zhou, st._primary_skill_key(zhou)):
		# Force a skill bump path: lower skill then bump
		var sk: Dictionary = zhou["skills"]
		var pk: String = str(st._primary_skill_key(zhou))
		sk[pk] = mini(4, int(sk.get(pk, 0)))
		zhou["skills"] = sk
		st._bump_skill(zhou, pk)
	if not bool(zhou.get("raise_pending", false)):
		push_error("FAIL skill bump should request raise")
		quit(1)
		return
	print("OK raise_pending after skill")
	if not st.can_approve_raise("S02"):
		push_error("FAIL can_approve_raise")
		quit(1)
		return
	if not st.approve_raise("S02"):
		push_error("FAIL approve_raise")
		quit(1)
		return
	if bool(zhou.get("raise_pending", false)) or int(zhou["wage"]) <= wage0:
		push_error("FAIL raise should clear pending and bump wage")
		quit(1)
		return
	print("OK approve raise wage=", zhou["wage"])

	# AI does not ask for raise
	ai = st._find_staff("S20")
	st._mark_raise_pending(ai, "test", "test")
	if bool(ai.get("raise_pending", false)):
		push_error("FAIL AI should skip raise")
		quit(1)
		return
	print("OK AI no raise ask")

	# Resign path
	st._mark_raise_pending(zhou, "再练级", "leveled again")
	zhou["raise_weeks"] = 3
	zhou["loyalty"] = 20
	st.rng.seed = 1
	var before_n: int = st.staff.size()
	st._staff_resign("S02", 3)
	if st.staff.size() != before_n - 1 or not st._find_staff("S02").is_empty():
		push_error("FAIL resign should remove staff")
		quit(1)
		return
	print("OK resign removes staff")

	# Boss cannot resign
	st._staff_resign("S00", 5)
	if st._find_staff("S00").is_empty():
		push_error("FAIL boss must stay")
		quit(1)
		return
	print("OK boss immune to resign")

	# Resolve: week1 soft reminder only
	for t in st.staff_templates:
		if str(t["id"]) == "S03":
			st._hire_template(t, false)
			break
	var s3: Dictionary = st._find_staff("S03")
	st._mark_raise_pending(s3, "练级", "level")
	st._resolve_pending_raises()
	if not bool(s3.get("raise_pending", false)) or int(s3.get("raise_weeks", 0)) != 1:
		push_error("FAIL week1 should remind not quit")
		quit(1)
		return
	print("OK raise week1 grace")

	print("SMOKE OT BALD AILMENT GIG RAISE PASS")
	quit(0)

func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
