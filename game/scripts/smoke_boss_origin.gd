extends SceneTree
## Smoke: boss_origin rolls vary (incl. kept_man); rich > mid > tech cash; tech output > mid > rich.
## Run: Godot --path game --headless --script res://scripts/smoke_boss_origin.gd


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var GS = load("res://scripts/game_state.gd")
	if GS == null:
		push_error("SMOKE FAIL: load game_state.gd")
		quit(1)
		return

	var projects: Array = _read_json("res://data/projects.json").get("projects", [])
	var events: Array = _read_json("res://data/events.json").get("events", [])
	var staff_data: Dictionary = _read_json("res://data/staff.json")
	var tech_data: Dictionary = _read_json("res://data/tech.json")

	var seen: Dictionary = {}
	var rich_cash := -1
	var tech_cash := -1
	var mid_cash := -1
	var rich_out := -1
	var tech_out := -1
	var mid_out := -1
	var rich_lv := -1
	var tech_lv := -1
	var mid_lv := -1
	var rich_skill := -1
	var tech_skill := -1
	var kept_label_ok := false

	for i in 80:
		var st = GS.new()
		st.setup(projects, events, staff_data, true, tech_data)
		var oid := str(st.boss_origin)
		if oid == "":
			push_error("SMOKE FAIL: empty boss_origin on roll %d" % i)
			quit(1)
			return
		seen[oid] = int(seen.get(oid, 0)) + 1
		var def: Dictionary = st.boss_origin_def()
		if int(st.cash) != int(def.get("cash", -999)):
			push_error("SMOKE FAIL: cash mismatch for %s" % oid)
			quit(1)
			return
		var boss: Dictionary = {}
		for s in st.staff:
			if str(s.get("id", "")) == "S00" or str(s.get("role", "")) == "boss":
				boss = s
				break
		if boss.is_empty():
			push_error("SMOKE FAIL: no boss staff")
			quit(1)
			return
		if int(boss.get("output", -1)) != int(def.get("output", -2)):
			push_error("SMOKE FAIL: boss output not applied for %s" % oid)
			quit(1)
			return
		if int(boss.get("level", -1)) != int(def.get("level", -2)):
			push_error("SMOKE FAIL: boss level not applied for %s" % oid)
			quit(1)
			return
		if str(boss.get("boss_origin", "")) != oid:
			push_error("SMOKE FAIL: staff.boss_origin missing")
			quit(1)
			return
		var story: Dictionary = st.opening_fund_story()
		if story.is_empty():
			push_error("SMOKE FAIL: no opening fund story for %s" % oid)
			quit(1)
			return
		match oid:
			"rich_kid":
				rich_cash = int(st.cash)
				rich_out = int(boss["output"])
				rich_lv = int(boss["level"])
				rich_skill = int(boss.get("skills", {}).get("dev", 0))
			"techie":
				tech_cash = int(st.cash)
				tech_out = int(boss["output"])
				tech_lv = int(boss["level"])
				tech_skill = int(boss.get("skills", {}).get("dev", 0))
			"office_drone", "kept_man":
				mid_cash = int(st.cash)
				mid_out = int(boss["output"])
				mid_lv = int(boss["level"])
				if oid == "kept_man":
					var zh_label: String = st.boss_origin_label(true)
					if zh_label != "吃软饭的创业男":
						push_error("SMOKE FAIL: kept_man zh label got '%s'" % zh_label)
						quit(1)
						return
					kept_label_ok = true
					## Mid stats should match office_drone band.
					if mid_cash != 50 or mid_out != 3 or mid_lv != 2:
						push_error("SMOKE FAIL: kept_man stats not mid-band cash=%d out=%d lv=%d" % [mid_cash, mid_out, mid_lv])
						quit(1)
						return

	if not seen.has("kept_man"):
		push_error("SMOKE FAIL: never rolled kept_man in 80 tries: %s" % str(seen))
		quit(1)
		return
	if not kept_label_ok:
		push_error("SMOKE FAIL: kept_man label check skipped")
		quit(1)
		return
	if seen.size() < 3:
		push_error("SMOKE FAIL: expected multiple origins in 80 rolls, got %s" % str(seen))
		quit(1)
		return
	print("OK rolled origins: ", seen)

	if rich_cash < 0 or tech_cash < 0 or mid_cash < 0:
		push_error("SMOKE FAIL: missing rich/tech/mid in rolls: %s" % str(seen))
		quit(1)
		return
	if not (rich_cash > mid_cash and mid_cash > tech_cash):
		push_error("SMOKE FAIL: cash order rich(%d) > mid(%d) > tech(%d)" % [rich_cash, mid_cash, tech_cash])
		quit(1)
		return
	if not (tech_out > mid_out and mid_out > rich_out):
		push_error("SMOKE FAIL: output order tech(%d) > mid(%d) > rich(%d)" % [tech_out, mid_out, rich_out])
		quit(1)
		return
	if not (tech_lv > mid_lv and mid_lv > rich_lv):
		push_error("SMOKE FAIL: level order tech(%d) > mid(%d) > rich(%d)" % [tech_lv, mid_lv, rich_lv])
		quit(1)
		return
	if not (tech_skill > rich_skill):
		push_error("SMOKE FAIL: tech skill %d should > rich skill %d" % [tech_skill, rich_skill])
		quit(1)
		return
	print("OK cash rich=", rich_cash, " > mid=", mid_cash, " > tech=", tech_cash)
	print("OK out tech=", tech_out, " > mid=", mid_out, " > rich=", rich_out,
		" (lv ", tech_lv, "/", mid_lv, "/", rich_lv, ")")
	print("OK kept_man label + mid-band stats")
	quit(0)


func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Missing %s" % path)
		return {}
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data
