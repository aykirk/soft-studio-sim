extends SceneTree
## Smoke: new run shows seed-cash opening intro tied to boss_origin; dismiss + restart works.
## Run: Godot --path game --headless --script res://scripts/smoke_opening_funds.gd


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("SMOKE FAIL: load main.tscn")
		quit(1)
		return
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	if not main.has_method("_start_from_title"):
		push_error("SMOKE FAIL: missing _start_from_title")
		quit(1)
		return
	main.call("_start_from_title", true)
	await process_frame
	await process_frame

	var st = main.get("state")
	var cash := int(st.cash)
	var origin := str(st.boss_origin)
	if origin == "":
		push_error("SMOKE FAIL: boss_origin empty")
		quit(1)
		return
	var def: Dictionary = st.boss_origin_def()
	var expected_cash := int(def.get("cash", -1))
	if cash != expected_cash:
		push_error("SMOKE FAIL: cash %d != origin cash %d (origin=%s)" % [cash, expected_cash, origin])
		quit(1)
		return

	if not bool(main.get("_opening_intro_active")):
		push_error("SMOKE FAIL: opening intro not armed")
		quit(1)
		return
	var panel: PanelContainer = main.get("event_panel")
	if panel == null or not panel.visible:
		push_error("SMOKE FAIL: EventPanel not visible for opening intro")
		quit(1)
		return
	var body: Label = main.get("event_body")
	var body_text := str(body.text) if body else ""
	var title: Label = main.get("event_title")
	var title_text := str(title.text) if title else ""
	var origin_label: String = st.boss_origin_label(true)
	if origin_label == "" or not (origin_label in title_text):
		push_error("SMOKE FAIL: title missing origin label '%s': %s" % [origin_label, title_text])
		quit(1)
		return
	if not (("%dk" % cash) in body_text or str(cash) in body_text):
		push_error("SMOKE FAIL: intro body missing cash amount: %s" % body_text)
		quit(1)
		return
	print("OK opening intro origin=", origin, " cash=", cash, "k title=", title_text, " body=", body_text.substr(0, 48), "…")

	if main.has_method("_dismiss_opening_intro"):
		main.call("_dismiss_opening_intro")
	await process_frame
	if panel.visible or bool(main.get("_opening_intro_active")):
		push_error("SMOKE FAIL: intro did not dismiss")
		quit(1)
		return
	print("OK dismiss opening intro")

	## New run again (end-again path) should re-show.
	main.call("_start_from_title", false)
	await process_frame
	await process_frame
	if not bool(main.get("_opening_intro_active")) or not panel.visible:
		push_error("SMOKE FAIL: second new run did not show intro")
		quit(1)
		return
	print("OK second new run shows intro again origin=", str(main.get("state").boss_origin))
	quit(0)
