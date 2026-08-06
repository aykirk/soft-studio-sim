extends SceneTree
## Smoke: firing AI costs 0 severance; humans still pay ~1 week wage.
## Run: /tmp/Godot.app/Contents/MacOS/Godot --path game --headless --script res://scripts/smoke_ai_fire_severance.gd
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
	## Unlock AI hire (phase 2)
	st.turn = 10
	st.phase = 2
	st.layoff_arbitration_chance_override = 0.0

	## --- Human: severance deducted ---
	var human_id := ""
	var human_wage := 0
	for t in st.staff_templates:
		var tid := str(t.get("id", ""))
		if tid == "S00" or str(t.get("role", "")) in ["boss", "ai"]:
			continue
		if st._hire_template(t, false):
			human_id = tid
			human_wage = int(t.get("wage", 1))
			break
	if human_id == "":
		push_error("FAIL could not hire human")
		quit(1)
		return
	var human_sev: int = int(st.severance_for_staff(st._find_staff(human_id)))
	if human_sev != maxi(1, human_wage):
		push_error("FAIL human severance expected %d got %d" % [maxi(1, human_wage), human_sev])
		quit(1)
		return
	var cash_before_human: int = int(st.cash)
	if not st.fire_staff(human_id):
		push_error("FAIL fire human failed")
		quit(1)
		return
	if int(st.cash) != cash_before_human - human_sev:
		push_error("FAIL human fire cash %d expected %d" % [st.cash, cash_before_human - human_sev])
		quit(1)
		return
	print("OK human fire: cash %d → %d (−%dk severance)" % [cash_before_human, st.cash, human_sev])

	## --- AI: no severance ---
	var ai_tpl: Dictionary = {}
	for t in st.staff_templates:
		if str(t.get("id", "")) == "S20" or str(t.get("role", "")) == "ai":
			ai_tpl = t
			break
	if ai_tpl.is_empty():
		push_error("FAIL no AI template")
		quit(1)
		return
	if not st._hire_template(ai_tpl, false):
		push_error("FAIL hire AI failed")
		quit(1)
		return
	var ai_id: String = str(ai_tpl.get("id", ""))
	var ai_staff: Dictionary = st._find_staff(ai_id)
	if ai_staff.is_empty() or str(ai_staff.get("role", "")) != "ai":
		push_error("FAIL AI not on roster")
		quit(1)
		return
	if int(st.severance_for_staff(ai_staff)) != 0:
		push_error("FAIL AI severance should be 0")
		quit(1)
		return
	if not st.can_fire_staff(ai_id):
		push_error("FAIL can_fire_staff should allow AI even without severance cash")
		quit(1)
		return
	## Even with cash below human wage, AI fire must succeed with cash unchanged.
	st.cash = 0
	var cash_before_ai: int = int(st.cash)
	var msgs: Array = []
	st.message.connect(func(m: String) -> void:
		msgs.append(m)
	)
	if not st.fire_staff(ai_id):
		push_error("FAIL fire AI failed")
		quit(1)
		return
	if int(st.cash) != cash_before_ai:
		push_error("FAIL AI fire must not change cash (was %d now %d)" % [cash_before_ai, st.cash])
		quit(1)
		return
	if st.hired_ids.has(ai_id):
		push_error("FAIL AI should be removed from hired_ids")
		quit(1)
		return
	var hinted: bool = false
	for m in msgs:
		if str(m).find("无遣散费") >= 0 or str(m).find("数字人注销") >= 0:
			hinted = true
			break
	if not hinted:
		push_error("FAIL expected AI fire hint about no severance; got %s" % str(msgs))
		quit(1)
		return
	print("OK AI fire: cash stays %d (no severance); hint ok" % st.cash)

	## AI still skips E18 (chance 0 when override off)
	st.layoff_arbitration_chance_override = -1.0
	if float(st._layoff_arbitration_chance({"role": "ai", "loyalty": 90, "level": 3, "hired_turn": 1})) != 0.0:
		push_error("FAIL AI arbitration chance must stay 0")
		quit(1)
		return
	print("OK AI still skips E18")
	print("ALL PASS")
	quit(0)


func _j(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("missing %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed
