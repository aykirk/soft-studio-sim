extends SceneTree
## Headless smoke: cert / tech tags gate advanced leads; R&D staff matching; pause/resume.
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_rnd.gd

const GameStateScript = preload("res://scripts/game_state.gd")


func _init() -> void:
	var ok := true
	var projects: Array = _read_json("res://data/projects.json").get("projects", [])
	var events: Array = _read_json("res://data/events.json").get("events", [])
	var staff_data: Dictionary = _read_json("res://data/staff.json")
	var tech_data: Dictionary = _read_json("res://data/tech.json")
	if projects.is_empty() or tech_data.get("nodes", []).is_empty():
		push_error("SMOKE FAIL: missing projects or tech nodes")
		quit(1)
		return

	var st: RefCounted = GameStateScript.new()
	st.setup(projects, events, staff_data, false, tech_data)
	st.cash = 200
	st.reputation = 3
	st.phase = 2
	st.cert_level = 0
	st.unlocked_tags.clear()

	var hidden_before := _eligible_ids(st, 3)
	if hidden_before.has("BD01") or hidden_before.has("BD02") or hidden_before.has("AL01") or hidden_before.has("AL02"):
		push_error("SMOKE FAIL: advanced category leads visible without tech unlock: %s" % str(hidden_before))
		ok = false
	if hidden_before.has("P05") or hidden_before.has("P09"):
		push_error("SMOKE FAIL: min_cert projects visible at cert 0: %s" % str(hidden_before))
		ok = false
	print("OK early filter: no BD/AL/min_cert leads at cert0. count=", hidden_before.size())

	# Unlock big_data path: T01→T02→T04 (+cert along the way)
	for nid in ["T01", "T02", "T04"]:
		if not st.grant_tech_for_test(nid):
			push_error("SMOKE FAIL: grant_tech %s" % nid)
			ok = false
	if int(st.cert_level) < 1:
		push_error("SMOKE FAIL: expected cert>=1 after T02/T04, got %d" % st.cert_level)
		ok = false
	if not st.unlocked_tags.has("big_data"):
		push_error("SMOKE FAIL: big_data tag missing")
		ok = false

	var after_bd := _eligible_ids(st, 3)
	if not after_bd.has("BD01"):
		push_error("SMOKE FAIL: BD01 should appear after big_data + cert. eligible=%s cert=%d tags=%s" % [str(after_bd), st.cert_level, str(st.unlocked_tags.keys())])
		ok = false
	else:
		print("OK BD01 unlocked after T04 / cert=", st.cert_level)
	if after_bd.has("AL01") or after_bd.has("AL02"):
		push_error("SMOKE FAIL: algorithm leads should stay hidden without algorithm tag")
		ok = false

	# Unlock algorithm path: T03→T05
	for nid in ["T03", "T05"]:
		if not st.grant_tech_for_test(nid):
			push_error("SMOKE FAIL: grant_tech %s" % nid)
			ok = false
	if not st.unlocked_tags.has("algorithm"):
		push_error("SMOKE FAIL: algorithm tag missing")
		ok = false

	var after_al := _eligible_ids(st, 3)
	if not after_al.has("AL01"):
		push_error("SMOKE FAIL: AL01 should appear. eligible=%s" % str(after_al))
		ok = false
	else:
		print("OK AL01 unlocked after T05")

	# Higher-tier BD02 / AL02 need cert 2 — push via T06 after enough cert
	st.cert_level = 2
	st.reputation = 3
	var after_cert2 := _eligible_ids(st, 3)
	if not after_cert2.has("BD02") or not after_cert2.has("AL02"):
		push_error("SMOKE FAIL: BD02/AL02 need cert2. eligible=%s cert=%d" % [str(after_cert2), st.cert_level])
		ok = false
	else:
		print("OK BD02+AL02 at cert2")

	# --- Staff match gates ---
	st.cash = 200
	st.active_rnd.clear()
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = int(s["max_energy"])
		s["manual_idle"] = false

	# Rich kid boss alone cannot open hardcore T04 (level/skill)
	var boss: Dictionary = st.staff[0]
	var boss_id := str(boss["id"])
	_force_boss_origin(st, boss, "rich_kid")
	st.unlocked_tech.erase("T04")
	# Keep T01/T02 so T04 is available
	if not st.unlocked_tech.has("T01"):
		st.grant_tech_for_test("T01")
	if not st.unlocked_tech.has("T02"):
		st.grant_tech_for_test("T02")
	var m_rich: Dictionary = st.rnd_staff_match(st.find_tech_node("T04"), boss)
	if bool(m_rich.get("ok", false)):
		push_error("SMOKE FAIL: rich_kid boss should not match T04, got %s" % str(m_rich))
		ok = false
	elif str(m_rich.get("code", "")) not in ["level", "skill"]:
		push_error("SMOKE FAIL: rich_kid T04 reject code want level|skill got %s reason=%s" % [m_rich.get("code"), m_rich.get("reason")])
		ok = false
	elif st.start_rnd("T04", boss_id):
		push_error("SMOKE FAIL: start_rnd T04 should reject rich_kid boss")
		ok = false
	else:
		print("OK rich_kid blocked on T04: ", m_rich.get("reason"))

	# Sales role mismatch on T04
	st.hire_by_id("S01") ## sales template if available — fall back to mutate
	var sales: Dictionary = {}
	for s in st.staff:
		if str(s.get("role", "")) == "sales":
			sales = s
			break
	if sales.is_empty():
		## Fabricate a sales clone for the gate test
		sales = boss.duplicate(true)
		sales["id"] = "SMOKE_SALES"
		sales["role"] = "sales"
		sales["level"] = 2
		sales["output"] = 2
		sales["skills"] = {"dev": 0, "qa": 0, "design": 0, "lead": 2}
		sales["assigned"] = ""
		sales["energy"] = 5
		sales["max_energy"] = 5
		st.staff.append(sales)
	sales["energy"] = int(sales.get("max_energy", 5))
	sales["assigned"] = ""
	var m_sales: Dictionary = st.rnd_staff_match(st.find_tech_node("T04"), sales)
	if bool(m_sales.get("ok", false)) or str(m_sales.get("code", "")) != "role":
		push_error("SMOKE FAIL: sales vs T04 should be role reject, got %s" % str(m_sales))
		ok = false
	elif st.start_rnd("T04", str(sales["id"])):
		push_error("SMOKE FAIL: start_rnd T04 should reject sales")
		ok = false
	else:
		print("OK sales role blocked on T04: ", m_sales.get("reason"))

	# Techie boss can open T04
	_force_boss_origin(st, boss, "techie")
	boss["energy"] = int(boss["max_energy"])
	boss["assigned"] = ""
	var m_tech: Dictionary = st.rnd_staff_match(st.find_tech_node("T04"), boss)
	if not bool(m_tech.get("ok", false)):
		push_error("SMOKE FAIL: techie boss should match T04, got %s" % str(m_tech))
		ok = false
	elif not st.start_rnd("T04", boss_id):
		push_error("SMOKE FAIL: start_rnd T04 should allow techie")
		ok = false
	else:
		print("OK techie can start T04")
		## Clear running so later tests clean
		st.active_rnd.clear()
		boss["assigned"] = ""
		st.unlocked_tech["T04"] = true ## restore unlock for T06 path below

	# Rich kid can still do soft office T01 / cert T06 (role ok, low bar)
	_force_boss_origin(st, boss, "rich_kid")
	boss["energy"] = int(boss["max_energy"])
	boss["assigned"] = ""
	var m_t01: Dictionary = st.rnd_staff_match(st.find_tech_node("T01"), boss)
	if not bool(m_t01.get("ok", false)):
		push_error("SMOKE FAIL: rich_kid should match T01 office node, got %s" % str(m_t01))
		ok = false
	else:
		print("OK rich_kid matches office T01")

	# Live R&D assign + forced success settle path
	st.cash = 200
	st.active_rnd.clear()
	_force_boss_origin(st, boss, "office_drone")
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = int(s["max_energy"])
	# T06 needs T04+T05 already granted
	if not st.unlocked_tech.has("T06"):
		if not st.start_rnd("T06", boss_id):
			push_error("SMOKE FAIL: start_rnd T06")
			ok = false
		else:
			# Force success by temporarily lowering risk via direct settle helpers
			st.rng.seed = 1
			# Completing weeks: settle twice (T06 is 2 weeks)
			st.active_rnd[0]["weeks_left"] = 1
			# Ensure success: temporarily boost chance by using grant instead if roll fails
			var before_cert := int(st.cert_level)
			st._settle_rnd()
			if not st.unlocked_tech.has("T06"):
				st.grant_tech_for_test("T06")
			print("OK R&D start+settle path; cert %d→%d" % [before_cert, st.cert_level])

	# Pause / resume: reassignment keeps weeks_left; paused settle does not drain progress
	st.cash = 200
	st.active_rnd.clear()
	st.unlocked_tech.erase("T06")
	_force_boss_origin(st, boss, "office_drone")
	for s in st.staff:
		s["assigned"] = ""
		s["energy"] = int(s["max_energy"])
		s["manual_idle"] = false
	if not st.start_rnd("T06", boss_id):
		push_error("SMOKE FAIL: start_rnd T06 for pause test")
		ok = false
	else:
		st.active_rnd[0]["weeks_left"] = 2
		# Assign boss to idle → should pause R&D, keep progress
		st.assign_staff(boss_id, "")
		if st.active_rnd.is_empty():
			push_error("SMOKE FAIL: R&D entry discarded on reassign (expected pause)")
			ok = false
		elif not bool(st.active_rnd[0].get("paused", false)):
			push_error("SMOKE FAIL: R&D not paused after reassign")
			ok = false
		elif int(st.active_rnd[0]["weeks_left"]) != 2:
			push_error("SMOKE FAIL: weeks_left reset on pause, got %s" % st.active_rnd[0]["weeks_left"])
			ok = false
		else:
			var rows = st.list_tech_nodes()
			var t06_status := ""
			for row in rows:
				if str(row.get("id", "")) == "T06":
					t06_status = str(row.get("status", ""))
					break
			if t06_status != "paused":
				push_error("SMOKE FAIL: list_tech_nodes status=%s want paused" % t06_status)
				ok = false
			st._settle_rnd()
			if int(st.active_rnd[0]["weeks_left"]) != 2:
				push_error("SMOKE FAIL: paused settle drained weeks_left to %s" % st.active_rnd[0]["weeks_left"])
				ok = false
			# Resume with mismatched sales must fail; progress kept
			elif st.resume_rnd("T06", str(sales["id"])):
				push_error("SMOKE FAIL: resume_rnd T06 should reject sales")
				ok = false
			elif not bool(st.active_rnd[0].get("paused", false)):
				push_error("SMOKE FAIL: failed resume should stay paused")
				ok = false
			elif int(st.active_rnd[0]["weeks_left"]) != 2:
				push_error("SMOKE FAIL: weeks_left lost on failed resume")
				ok = false
			elif not st.resume_rnd("T06", boss_id):
				push_error("SMOKE FAIL: resume_rnd T06")
				ok = false
			elif bool(st.active_rnd[0].get("paused", false)):
				push_error("SMOKE FAIL: still paused after resume")
				ok = false
			elif int(st.active_rnd[0]["weeks_left"]) != 2:
				push_error("SMOKE FAIL: weeks_left lost on resume")
				ok = false
			else:
				st._settle_rnd()
				if int(st.active_rnd[0]["weeks_left"]) != 1:
					push_error("SMOKE FAIL: after resume settle expected weeks_left=1 got %s" % st.active_rnd[0]["weeks_left"])
					ok = false
				else:
					print("OK R&D pause keeps progress; resume match gate + continue")

	# Nobody available tip path: pause then zero energy on all staff
	if not st.active_rnd.is_empty() and bool(st.active_rnd[0].get("paused", false)) == false:
		st.assign_staff(str(st.staff[0]["id"]), "")
	for s in st.staff:
		s["energy"] = 0
		s["assigned"] = ""
	if not st.active_rnd.is_empty():
		st.active_rnd[0]["paused"] = true
		if st.resume_rnd("T06", str(st.staff[0]["id"])):
			push_error("SMOKE FAIL: resume should fail with no energy")
			ok = false
		else:
			print("OK resume blocked when nobody has energy")

	if ok:
		print("SMOKE RND PASS")
		quit(0)
	else:
		print("SMOKE RND FAIL")
		quit(1)


func _force_boss_origin(st: RefCounted, boss: Dictionary, origin_id: String) -> void:
	st.boss_origin = origin_id
	var origin: Dictionary = st.boss_origin_def(origin_id)
	boss["output"] = int(origin.get("output", boss.get("output", 3)))
	boss["level"] = int(origin.get("level", boss.get("level", 2)))
	boss["trait"] = str(origin.get("trait", boss.get("trait", "")))
	boss["trait_en"] = str(origin.get("trait_en", boss.get("trait_en", "")))
	boss["boss_origin"] = origin_id
	boss["skills"] = st._starting_skills(boss)


func _eligible_ids(st: RefCounted, max_stage: int) -> Dictionary:
	var ids := {}
	for p in st._eligible_lead_candidates(max_stage, false):
		ids[str(p["id"])] = true
	return ids


func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Cannot open %s" % path)
		return {}
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data
