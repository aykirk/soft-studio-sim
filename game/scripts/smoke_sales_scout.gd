extends SceneTree
## Smoke: hired sales may scout extra leads; none without sales; forced high chance yields extras.
const GameStateScript = preload("res://scripts/game_state.gd")

func _init() -> void:
	var st: RefCounted = GameStateScript.new()
	st.setup(
		_j("res://data/projects.json").get("projects", []),
		_j("res://data/events.json").get("events", []),
		_j("res://data/staff.json"), true,
		_j("res://data/tech.json")
	)
	st.cash = 300
	st.reputation = 2
	st.lead_cooldown.clear()

	# --- No sales: forced 100% scout chance must still yield 0 bonus ---
	st.sales_scout_chance_override = 1.0
	st.rng.seed = 42
	var none_bonus: int = st._roll_sales_scout_extra_leads()
	if none_bonus != 0:
		push_error("FAIL no-sales scout bonus=%d expected 0" % none_bonus)
		quit(1)
		return
	print("OK no sales → scout bonus 0")

	# --- Hire sales ---
	for t in st.staff_templates:
		if str(t["id"]) == "S01":
			st._hire_template(t, false)
			break
	var sales: Dictionary = st._find_staff("S01")
	if sales.is_empty() or str(sales.get("role", "")) != "sales":
		push_error("FAIL could not hire sales S01")
		quit(1)
		return
	# Not idle required: mark assigned and still scout
	sales["assigned"] = "FAKE_PROJ"
	sales["energy"] = 0

	# --- Force 0%: no extras ---
	st.sales_scout_chance_override = 0.0
	st.rng.seed = 7
	if st._roll_sales_scout_extra_leads() != 0:
		push_error("FAIL sales + 0% chance should not scout")
		quit(1)
		return
	print("OK sales + 0% → scout bonus 0")

	# --- Force 100%: must get at least +1 (cap respects team size) ---
	st.sales_scout_chance_override = 1.0
	st.rng.seed = 99
	var hit: int = st._roll_sales_scout_extra_leads()
	if hit < 1:
		push_error("FAIL sales + 100% chance scout=%d expected >=1" % hit)
		quit(1)
		return
	if hit > GameStateScript.SALES_SCOUT_BONUS_CAP:
		push_error("FAIL scout bonus %d over cap" % hit)
		quit(1)
		return
	print("OK sales + 100% → scout bonus=", hit)

	# --- Week refill: board grows more with forced scout than without ---
	st.lead_board.clear()
	st.sales_scout_chance_override = 0.0
	st.turn = 3
	st._add_leads(2 if st._has_role("sales") else 1)
	var base_size: int = st.lead_board.size()

	st.lead_board.clear()
	st.sales_scout_chance_override = 1.0
	var inbound := 2 if st._has_role("sales") else 1
	inbound += st._roll_sales_scout_extra_leads()
	st._add_leads(inbound)
	var scout_size: int = st.lead_board.size()
	if scout_size <= base_size:
		push_error("FAIL scout week board %d not > base %d" % [scout_size, base_size])
		quit(1)
		return
	print("OK week refill base=", base_size, " with_scout=", scout_size)

	# Cap with two sales
	var clone: Dictionary = sales.duplicate(true)
	clone["id"] = "SMOKE_SALES_2"
	clone["name"] = "拓客分身"
	clone["assigned"] = ""
	st.staff.append(clone)
	st.sales_scout_chance_override = 1.0
	st.rng.seed = 1
	var stacked: int = st._roll_sales_scout_extra_leads()
	if stacked != GameStateScript.SALES_SCOUT_BONUS_CAP:
		push_error("FAIL two sales @100%% bonus=%d want cap %d" % [stacked, GameStateScript.SALES_SCOUT_BONUS_CAP])
		quit(1)
		return
	print("OK two sales @100% capped at ", stacked)

	print("SMOKE SALES SCOUT PASS")
	quit(0)

func _j(p: String) -> Dictionary:
	var d = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if typeof(d) == TYPE_DICTIONARY else {}
