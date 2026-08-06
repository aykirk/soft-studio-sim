extends SceneTree
## One-shot: load main, dump office bg verification PNG, exit.
## Run: Godot --path game --script res://scripts/smoke_office_bg_shot.gd


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("FAIL load main.tscn")
		quit(1)
		return
	var main := packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	## Skip title into play so OfficeBg texture is applied.
	if main.has_method("_start_from_title"):
		main.call("_start_from_title", true)
	await process_frame
	await process_frame
	await process_frame
	## Dismiss opening story modal so the stage itself is visible.
	if main.has_method("_dismiss_opening_intro"):
		main.call("_dismiss_opening_intro")
	await process_frame
	await process_frame
	## Hide chrome that covers the stage for a cleaner bg read.
	for n in ["Dim", "Margin"]:
		var node: Node = main.get_node_or_null(n)
		if node is CanvasItem:
			(node as CanvasItem).visible = false
	await process_frame
	await process_frame
	var tex := root.get_viewport().get_texture()
	if tex == null:
		push_error("FAIL no viewport texture")
		quit(1)
		return
	var img: Image = tex.get_image()
	if img == null:
		push_error("FAIL no image")
		quit(1)
		return
	var path := ProjectSettings.globalize_path("res://").path_join("..").path_join("tmp_office_bg_officey.png")
	img.save_png(path)
	print("saved ", path)
	var bg = main.get("office_bg")
	if bg == null or bg.texture == null:
		push_error("FAIL OfficeBg missing texture")
		quit(1)
		return
	print("OK OfficeBg texture=", bg.texture.resource_path)
	print("SMOKE OFFICE BG SHOT PASS")
	quit(0)
