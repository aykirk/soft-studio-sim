extends Control
## Soft real-time office: clock runs, boosts mid-week, assign anytime.

const GameStateScript = preload("res://scripts/game_state.gd")

const CLIENT_TEX := {
	"创业公司": "res://assets/clients/cl_startup.png",
	"startup": "res://assets/clients/cl_startup.png",
	"传统企业": "res://assets/clients/cl_traditional.png",
	"traditional": "res://assets/clients/cl_traditional.png",
	"政府味甲方": "res://assets/clients/cl_gov.png",
	"gov_flavored": "res://assets/clients/cl_gov.png",
	"熟人单": "res://assets/clients/cl_buddy.png",
	"acquaintance": "res://assets/clients/cl_buddy.png",
	"大厂外包": "res://assets/clients/cl_bigtech.png",
	"bigtech": "res://assets/clients/cl_bigtech.png",
}

const ROLE_TEX := {
	"sales": "res://assets/chars/ch_sales_f0.png",
	"dev": "res://assets/chars/ch_dev_f0.png",
	"qa": "res://assets/chars/ch_qa_f0.png",
	"pm": "res://assets/chars/ch_pm_f0.png",
	"design": "res://assets/chars/ch_design_f0.png",
	"boss": "res://assets/chars/ch_dev_f0.png",
	"hybrid": "res://assets/chars/ch_dev_f0.png",
	"ai": "res://assets/chars/ch_dev_alt_purple.png",
}

const EVENT_TEX := {
	"E01": "res://assets/events/ev_change.png",
	"E02": "res://assets/events/ev_friday.png",
	"E03": "res://assets/events/ev_change.png",
	"E05": "res://assets/events/ev_change.png",
	"E06": "res://assets/events/ev_change.png",
	"E08": "res://assets/events/ev_payment.png",
	"E09": "res://assets/events/ev_ai.png",
	"E10": "res://assets/events/ev_ai.png",
	"E11": "res://assets/events/ev_ai.png",
	"E12": "res://assets/events/ev_ai.png",
	"E07": "res://assets/events/ev_friday.png",
	"E13": "res://assets/events/ev_payment.png",
	"E14": "res://assets/events/ev_payment.png",
	"E15": "res://assets/events/ev_payment.png",
	"E16": "res://assets/events/ev_payment.png",
	"E17": "res://assets/events/ev_payment.png",
	"E18": "res://assets/events/ev_payment.png",
}

const ACH_TEX := {
	"first_deal": "res://assets/achievements/ach_first_deal.png",
	"survive4": "res://assets/achievements/ach_survive4.png",
	"first_pay": "res://assets/achievements/ach_first_pay.png",
	"no_friday": "res://assets/achievements/ach_no_friday.png",
	"hire6": "res://assets/achievements/ach_hire6.png",
	"big_screen": "res://assets/achievements/ach_big_screen.png",
	"ai_glitch": "res://assets/achievements/ach_ai_glitch.png",
	"no_bankrupt": "res://assets/achievements/ach_no_bankrupt.png",
}

const ACH_META := [
	{"id": "first_deal", "zh": "接第一单", "en": "First Deal"},
	{"id": "survive4", "zh": "活过第 4 回合", "en": "Survive Turn 4"},
	{"id": "first_pay", "zh": "第一次回款", "en": "First Payment"},
	{"id": "no_friday", "zh": "拒绝周五上线", "en": "No Friday Ship"},
	{"id": "hire6", "zh": "招满 6 人", "en": "Team of Six"},
	{"id": "big_screen", "zh": "交付大屏项目", "en": "Big Screen"},
	{"id": "ai_glitch", "zh": "AI 浪潮来袭", "en": "AI Wave"},
	{"id": "no_bankrupt", "zh": "18 回合不破产", "en": "No Bankruptcy"},
]

## Desk body footprint for spacing / soft-push (labels may brush).
const DESK_BODY := Vector2(56.0, 64.0)
const DESK_GAP := 8.0
const DESK_SIT := 14.0
const DESK_ANCHOR_OFF := Vector2(36.0, 56.0)
## Chair fidget — kept small so drift stays local.
const DESK_DRIFT_MAX := 1.6
## Walkable office floor as fractions of OfficeStage (board above, prop bar below).
const DESK_SAFE_X := Vector2(0.08, 0.92)
const DESK_SAFE_Y := Vector2(0.40, 0.86)
## Drag staff freely on the map; project/idle drops still work.
const DESK_DRAG_THRESHOLD := 10.0
## Soft push radius so free-placed bodies rarely stack completely.
const DESK_PUSH_MIN := 40.0
const DESK_DROP_RADIUS := 56.0
## Idle stroll: short ground walks (px/sec), not room-crossing slides.
const WANDER_SPEED := 38.0
const WANDER_DIST_MIN := 34.0
const WANDER_DIST_MAX := 78.0
## Desk y-sort band (world canvas only). Modals use ModalLayer layer=20.
const DESK_Z_MAX := 1990
const DESK_Z_DRAG := 2000
const SIDE_PANEL_WIDTH := 320.0
## Type scale — keep chrome readable without wall-of-text.
const FS_HUD := 15
const FS_HINT := 12
const FS_TITLE := 13
const FS_BODY := 11
const FS_CAPTION := 10
const FS_BTN := 12
## Role color dots under desks (quick read without full label clutter).
const ROLE_DOT := {
	"sales": Color(0.95, 0.72, 0.28),
	"dev": Color(0.42, 0.78, 0.95),
	"qa": Color(0.55, 0.9, 0.55),
	"pm": Color(0.85, 0.6, 0.95),
	"design": Color(0.95, 0.55, 0.7),
	"boss": Color(0.95, 0.85, 0.4),
	"hybrid": Color(0.7, 0.85, 0.95),
	"ai": Color(0.75, 0.55, 0.98),
}

const PROP_ICONS := {
	"coffee": "res://assets/props/prop_coffee.png",
	"dual_monitor": "res://assets/props/prop_dual_monitor.png",
	"fish_tank": "res://assets/props/prop_fish_tank.png",
	"decor_plant": "res://assets/props/decor_plant.png",
	"decor_poster": "res://assets/props/decor_poster.png",
	"decor_light_strip": "res://assets/props/decor_light_strip.png",
	"decor_whiteboard": "res://assets/props/decor_whiteboard.png",
	"desk_tile": "res://assets/props/desk_tile.png",
	"desk_tile_busy": "res://assets/props/desk_tile_busy.png",
}

const UI_ICON_PATHS := {
	"week": "res://assets/ui/icon_week.png",
	"cert": "res://assets/ui/icon_cert.png",
	"lives": "res://assets/ui/icon_lives.png",
	"cash": "res://assets/ui/icon_cash_16.png",
	"rep": "res://assets/ui/icon_rep_16.png",
	"leads": "res://assets/ui/icon_tab_leads.png",
	"projects": "res://assets/ui/icon_tab_projects.png",
	"people": "res://assets/ui/icon_tab_people.png",
	"rnd": "res://assets/ui/icon_tab_rnd.png",
	"log": "res://assets/ui/icon_tab_log.png",
}

## Opening seed-cash gags live on GameState.BOSS_ORIGINS[*].funds (tied to founder type).

var state: RefCounted
var lang_zh := true
var unlocked_achievements: Dictionary = {}
var refused_friday := false
var got_payment := false
var accepted_any := false
var selected_staff_id: String = ""
var anim_frame := 0
var anim_tick := 0
var desk_nodes: Dictionary = {} # staff_id -> Control
## Default grid anchors used only to seed missing desk_nx/desk_ny.
var _desk_slot_px: Array = []
## Desk drag: press → drag past threshold → free place / project (assign) / idle.
var _desk_press_sid: String = ""
var _desk_drag_active := false
var _desk_drag_suppress_click := false
var _desk_drag_start_mouse := Vector2.ZERO
var _desk_drag_grab_offset := Vector2.ZERO
var _desk_drag_home_pos := Vector2.ZERO
var _desk_drag_home_anchor := Vector2.ZERO
var _back_tex_cache: Dictionary = {} # path|frame -> Texture2D
var phase_banner: PanelContainer
var _metrics_row: HBoxContainer
var _metric_labels: Dictionary = {} ## id -> Label
var phase_label: Label
var week_flash: ColorRect
var force_demo_start := false
var in_title := true
var last_was_demo := false
var side_tab: String = "leads"
var _side_tab_auto := true
var _side_panel_open := false
## Coach: 0=before start, 1–3=active steps, 4=done/skipped.
var coach_step := 0
var _last_office_phase := 1
var _night_phase_toasted := false
var _hint_urgent := false
var _collapse_tip_shown := false
var _office_drop_tray: PanelContainer
var _staff_card: PanelContainer
var _side_title: Label
var _mutter_cooldown := 0.0
## Idle wander: staff_id -> still-seconds; staff_id -> {from,to,t,dur}
var _idle_still: Dictionary = {}
var _wander_move: Dictionary = {}
## staff_id -> seconds until next work spark
var _work_fx_cd: Dictionary = {}
## staff_id -> msec until train highlight fades
var _train_glow_until: Dictionary = {}
var _ui_icon_cache: Dictionary = {}
## Opening fund gag index is stored on GameState (per rolled boss_origin).
var _opening_intro_active := false
## Unseen new leads — red badge on TabLeads.
var _leads_badge_count := 0
var _leads_badge: Control
var _leads_badge_label: Label

@onready var hud: Label = %Hud
@onready var hint: Label = %Hint
@onready var log_box: RichTextLabel = %Log
@onready var offers_box: VBoxContainer = %Offers
@onready var projects_box: VBoxContainer = %Projects
@onready var staff_box: VBoxContainer = %Staff
@onready var side_panel: PanelContainer = %SidePanel
@onready var side_rail: VBoxContainer = %SideRail
@onready var modal_layer: CanvasLayer = %ModalLayer
@onready var event_panel: PanelContainer = %EventPanel
@onready var event_title: Label = %EventTitle
@onready var event_body: Label = %EventBody
@onready var event_choices: VBoxContainer = %EventChoices
@onready var hire_box: VBoxContainer = %Hires
@onready var tech_box: VBoxContainer = %TechTree
@onready var lang_btn: Button = %LangBtn
@onready var ach_btn: Button = %AchBtn
@onready var ach_panel: PanelContainer = %AchPanel
@onready var ach_grid: GridContainer = %AchGrid
@onready var ach_close: Button = %AchClose
@onready var office_bg: TextureRect = %OfficeBg
@onready var icon_cash: TextureRect = %IconCash
@onready var icon_rep: TextureRect = %IconRep
@onready var office_stage: Control = %OfficeStage
@onready var office_decor: Control = %OfficeDecor
@onready var desks: Control = %Desks
@onready var board_host: PanelContainer = %BoardHost
@onready var board: VBoxContainer = %Board
@onready var prop_bar: HBoxContainer = %PropBar
@onready var micro_bar: PanelContainer = %MicroBar
@onready var micro_row: HBoxContainer = %MicroRow
@onready var client_portrait: TextureRect = %ClientPortrait
@onready var train_pick: PanelContainer = %TrainPick
@onready var train_list: VBoxContainer = %TrainList
@onready var week_bar: ProgressBar = %WeekBar
@onready var pause_btn: Button = %PauseBtn
@onready var speed1_btn: Button = %Speed1Btn
@onready var speed2_btn: Button = %Speed2Btn
@onready var speed3_btn: Button = %Speed3Btn
@onready var bailout_panel: PanelContainer = %BailoutPanel
@onready var bailout_title: Label = %BailoutTitle
@onready var bailout_body: Label = %BailoutBody
@onready var bailout_choices: VBoxContainer = %BailoutChoices
@onready var title_screen: ColorRect = %TitleScreen
@onready var brand_zh: Label = %BrandZh
@onready var brand_en: Label = %BrandEn
@onready var tagline: Label = %Tagline
@onready var btn_start_full: Button = %BtnStartFull
@onready var btn_start_demo: Button = %BtnStartDemo
@onready var btn_title_lang: Button = %BtnTitleLang
@onready var end_screen: ColorRect = %EndScreen
@onready var end_title: Label = %EndTitle
@onready var end_body: Label = %EndBody
@onready var end_stats: Label = %EndStats
@onready var btn_again: Button = %BtnAgain
@onready var btn_to_title: Button = %BtnTitle
@onready var btn_wishlist: Button = %BtnWishlist
@onready var tab_leads: Button = %TabLeads
@onready var tab_projects: Button = %TabProjects
@onready var tab_people: Button = %TabPeople
@onready var tab_rnd: Button = %TabRnd
@onready var tab_log: Button = %TabLog
@onready var page_leads: Control = %PageLeads
@onready var page_projects: Control = %PageProjects
@onready var page_people: Control = %PagePeople
@onready var page_rnd: Control = %PageRnd
@onready var page_log: Control = %PageLog


func _ready() -> void:
	_apply_chrome_textures()
	_ensure_metric_row()
	_style_action_buttons()
	_style_overlay_panels()
	## World desks y-sort up to ~2000; keep chrome above that within the default canvas.
	side_rail.z_index = 3000
	side_panel.z_index = 3000
	_ensure_side_panel_chrome()
	_build_micro_bar()
	_ensure_phase_banner()
	_ensure_week_flash()
	state = GameStateScript.new()
	state.state_changed.connect(_on_state_changed)
	state.clock_tick.connect(_on_clock_tick)
	state.message.connect(_on_message)
	state.event_raised.connect(_on_event)
	state.game_over.connect(_on_game_over)
	state.staff_assigned.connect(_on_staff_assigned)
	if state.has_signal("staff_assign_failed"):
		state.staff_assign_failed.connect(_on_staff_assign_failed)
	state.week_ended.connect(_on_week_ended)
	state.bailout_needed.connect(_on_bailout_needed)
	state.cash_warning.connect(_on_cash_warning)
	state.project_status.connect(_on_project_status)
	if state.has_signal("leads_arrived"):
		state.leads_arrived.connect(_on_leads_arrived)
	pause_btn.pressed.connect(func (): state.toggle_pause(); _refresh_speed_buttons())
	speed1_btn.pressed.connect(func (): state.set_time_scale(1.0); _refresh_speed_buttons())
	speed2_btn.pressed.connect(func (): state.set_time_scale(2.0); _refresh_speed_buttons())
	speed3_btn.pressed.connect(func (): state.set_time_scale(3.0); _refresh_speed_buttons())
	lang_btn.pressed.connect(_toggle_lang)
	ach_btn.pressed.connect(_toggle_ach_panel)
	ach_close.pressed.connect(func ():
		ach_panel.visible = false
		_set_modal_dim(false)
	)
	btn_start_full.pressed.connect(func (): _start_from_title(false))
	btn_start_demo.pressed.connect(func (): _start_from_title(true))
	btn_title_lang.pressed.connect(_toggle_lang)
	btn_again.pressed.connect(_on_end_again)
	btn_to_title.pressed.connect(_on_end_to_title)
	btn_wishlist.pressed.connect(func (): OS.shell_open("https://store.steampowered.com/search/?term=Studio%20Cashflow"))
	tab_leads.pressed.connect(func (): _on_side_tab_pressed("leads"))
	tab_projects.pressed.connect(func (): _on_side_tab_pressed("projects"))
	tab_people.pressed.connect(func (): _on_side_tab_pressed("people"))
	tab_rnd.pressed.connect(func (): _on_side_tab_pressed("rnd"))
	tab_log.pressed.connect(func (): _on_side_tab_pressed("log"))
	if office_stage:
		office_stage.gui_input.connect(_on_office_stage_gui_input)
	event_panel.visible = false
	ach_panel.visible = false
	train_pick.visible = false
	bailout_panel.visible = false
	end_screen.visible = false
	_set_modal_dim(false)
	_set_side_tab("leads", false)
	_collapse_side_panel()
	# Side pages share one MarginContainer rect — clip so hidden pages never bleed.
	for p in [page_leads, page_projects, page_people, page_rnd, page_log]:
		if p:
			p.clip_contents = true
			p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var anim := Timer.new()
	anim.wait_time = 0.45
	anim.timeout.connect(_tick_anim)
	anim.autostart = true
	add_child(anim)
	var args := OS.get_cmdline_user_args()
	if "--capture" in args:
		in_title = false
		title_screen.visible = false
		_load_and_start()
		var bot := preload("res://scripts/capture_bot.gd").new()
		add_child(bot)
		bot.begin(self)
	elif "--demo" in args or OS.has_feature("demo"):
		_start_from_title(true)
	else:
		_show_title_screen()


func _process(delta: float) -> void:
	if in_title or state == null or state.game_ended:
		return
	## Soft breath / sway — cheap, survives desk rebuilds (time + staff id phase).
	_tick_desk_life()
	_tick_staff_mutters(delta)
	_tick_idle_wander(delta)
	_tick_work_sparks(delta)
	# Hold clock while picking a desk → project (two-click assign) or dragging seats.
	if selected_staff_id != "" or _desk_drag_active:
		return
	state.tick(delta)


func _clear_staff_selection() -> void:
	if selected_staff_id == "":
		return
	selected_staff_id = ""
	_hint_urgent = false
	_refresh()


func _on_office_stage_gui_input(event: InputEvent) -> void:
	## Empty floor click clears staff pick (same as Esc). Desk/tray/board own STOP children.
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if mb.button_index != MOUSE_BUTTON_LEFT or not mb.pressed:
		return
	if in_title or state == null or state.game_ended:
		return
	if selected_staff_id == "" or _desk_drag_active or _desk_press_sid != "":
		return
	var hovered := get_viewport().gui_get_hovered_control()
	if hovered != null and _is_office_assign_hit_target(hovered):
		return
	_clear_staff_selection()
	accept_event()


func _is_office_assign_hit_target(ctrl: Control) -> bool:
	var n: Node = ctrl
	while n != null:
		if n == _office_drop_tray or n == _staff_card:
			return true
		if n is TextureButton and str(n.name) == "CharBtn":
			return true
		if desks != null and desks.is_ancestor_of(n) and n != desks:
			return true
		n = n.get_parent()
	return false


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and selected_staff_id != "" and not _desk_drag_active:
			_clear_staff_selection()
			get_viewport().set_input_as_handled()
			return
	if _desk_press_sid == "":
		return
	if event is InputEventMouseMotion:
		var g := get_global_mouse_position()
		if not _desk_drag_active and g.distance_to(_desk_drag_start_mouse) >= DESK_DRAG_THRESHOLD:
			_begin_desk_drag()
		if _desk_drag_active:
			_move_desk_drag(g)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if _desk_drag_active:
			_finish_desk_drag(get_global_mouse_position())
			_desk_drag_suppress_click = true
			get_viewport().set_input_as_handled()
		_end_desk_press()


func _on_state_changed() -> void:
	_update_office_bg()
	_check_achievements()
	_refresh()


func _on_clock_tick() -> void:
	_update_week_bar()
	_update_progress_bars_live()
	_refresh_speed_buttons()
	_refresh_hud_metrics()


func _load_tex(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var res := load(path)
		if res is Texture2D:
			return res
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path) or FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null:
			return ImageTexture.create_from_image(img)
	return null


func _apply_chrome_textures() -> void:
	_update_office_bg()
	icon_cash.texture = _load_tex("res://assets/ui/icon_cash.png")
	icon_rep.texture = _load_tex("res://assets/ui/icon_rep.png")
	if hud:
		hud.add_theme_font_size_override("font_size", FS_HUD)
	if hint:
		hint.add_theme_font_size_override("font_size", FS_HINT)
		hint.clip_text = true
		hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_side_tab_buttons()


func _ensure_metric_row() -> void:
	if _metrics_row != null or hud == null:
		return
	var top := hud.get_parent() as HBoxContainer
	if top == null:
		return
	## Fold legacy standalone icons into metric slots.
	icon_cash.visible = false
	icon_rep.visible = false
	_metrics_row = HBoxContainer.new()
	_metrics_row.name = "MetricsRow"
	_metrics_row.add_theme_constant_override("separation", 8)
	top.add_child(_metrics_row)
	top.move_child(_metrics_row, hud.get_index())
	var defs := [
		{"id": "week", "kind": "week", "tip_zh": "周次", "tip_en": "Week"},
		{"id": "cash", "kind": "cash", "tip_zh": "现金 (k)", "tip_en": "Cash (k)"},
		{"id": "rep", "kind": "rep", "tip_zh": "口碑", "tip_en": "Reputation"},
		{"id": "cert", "kind": "cert", "tip_zh": "资质", "tip_en": "Cert"},
		{"id": "lives", "kind": "lives", "tip_zh": "续命", "tip_en": "Bailouts"},
	]
	for d in defs:
		var slot := HBoxContainer.new()
		slot.name = "Metric_%s" % str(d["id"])
		slot.add_theme_constant_override("separation", 3)
		slot.tooltip_text = _t(str(d["tip_zh"]), str(d["tip_en"]))
		var ic := TextureRect.new()
		ic.custom_minimum_size = Vector2(18, 18)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var kind := str(d["kind"])
		if UI_ICON_PATHS.has(kind):
			ic.texture = _load_tex(str(UI_ICON_PATHS[kind]))
		elif kind == "cash" and icon_cash.texture != null:
			ic.texture = icon_cash.texture
		elif kind == "rep" and icon_rep.texture != null:
			ic.texture = icon_rep.texture
		else:
			ic.texture = _ui_icon(kind, 16)
		slot.add_child(ic)
		var lbl := Label.new()
		lbl.name = "Value"
		lbl.add_theme_font_size_override("font_size", FS_HUD)
		lbl.add_theme_color_override("font_color", Color(0.96, 0.94, 0.9))
		lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.1, 0.12, 1))
		lbl.add_theme_constant_override("outline_size", 3)
		slot.add_child(lbl)
		_metric_labels[str(d["id"])] = lbl
		_metrics_row.add_child(slot)
	## Hud keeps short speed / hold status only.
	hud.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	hud.custom_minimum_size = Vector2(64, 0)
	hud.clip_text = true


func _refresh_hud_metrics() -> void:
	if state == null:
		return
	var turn_total := int(state.max_turns)
	if _metric_labels.has("week"):
		(_metric_labels["week"] as Label).text = "%d/%d" % [state.turn, turn_total]
	if _metric_labels.has("cash"):
		(_metric_labels["cash"] as Label).text = "%dk" % int(state.cash)
	if _metric_labels.has("rep"):
		(_metric_labels["rep"] as Label).text = "%d" % int(state.reputation)
	if _metric_labels.has("cert"):
		(_metric_labels["cert"] as Label).text = "%d" % int(state.cert_level)
	if _metric_labels.has("lives"):
		(_metric_labels["lives"] as Label).text = "%d" % int(state.bailouts_left)
	if _metrics_row:
		for slot in _metrics_row.get_children():
			if slot is Control:
				var id := str(slot.name).replace("Metric_", "")
				match id:
					"week":
						slot.tooltip_text = _t("周次", "Week")
					"cash":
						slot.tooltip_text = _t("现金 (k)", "Cash (k)")
					"rep":
						slot.tooltip_text = _t("口碑", "Reputation")
					"cert":
						slot.tooltip_text = _t("资质", "Cert")
					"lives":
						slot.tooltip_text = _t("续命", "Bailouts")
	if hud:
		var flowing: bool = state.is_clock_running()
		var spd := 0.0 if not flowing else float(state.time_scale)
		var demo := " ·DEMO" if state.is_demo else ""
		if flowing:
			hud.text = "×%.0f%s" % [spd, demo]
		else:
			hud.text = _t("待命%s" % demo, "HOLD%s" % demo)
		hud.tooltip_text = _t(
			"周次 · 现金 · 口碑 · 资质 · 续命 · 倍速",
			"Week · cash · rep · cert · lives · speed"
		)


func _img_px(img: Image, x: int, y: int, c: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	img.set_pixel(x, y, c)


func _img_rect(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			_img_px(img, xx, yy, c)


func _ui_icon(kind: String, px: int = 16) -> Texture2D:
	var key := "%s_%d" % [kind, px]
	if _ui_icon_cache.has(key):
		return _ui_icon_cache[key]
	## Prefer authored PNG from P3 pack when present.
	if UI_ICON_PATHS.has(kind):
		var tex_png := _load_tex(str(UI_ICON_PATHS[kind]))
		if tex_png != null:
			_ui_icon_cache[key] = tex_png
			return tex_png
	var img := Image.create(px, px, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ink := Color(0.95, 0.93, 0.88, 1)
	var accent := Color(0.95, 0.78, 0.35, 1)
	match kind:
		"overtime":
			accent = Color(1.0, 0.85, 0.35, 1)
			for i in range(3, 13):
				_img_px(img, i, 4 + (i % 3), accent)
				_img_px(img, i, 5 + (i % 3), accent)
			_img_rect(img, 7, 2, 2, 12, accent)
		"collect":
			accent = Color(0.95, 0.82, 0.35, 1)
			_img_rect(img, 3, 3, 10, 10, accent)
			_img_rect(img, 5, 5, 6, 6, Color(0.12, 0.12, 0.1, 1))
			_img_rect(img, 7, 6, 2, 4, accent)
		"train":
			accent = Color(0.65, 0.85, 1.0, 1)
			_img_rect(img, 3, 3, 10, 11, accent)
			_img_rect(img, 5, 5, 6, 2, Color(0.1, 0.12, 0.16, 1))
			_img_rect(img, 5, 8, 6, 2, Color(0.1, 0.12, 0.16, 1))
		"slack":
			accent = Color(0.7, 0.9, 0.95, 1)
			_img_rect(img, 4, 10, 8, 3, accent)
			_img_rect(img, 9, 4, 2, 2, accent)
			_img_rect(img, 11, 6, 2, 2, accent)
		"leads":
			_img_rect(img, 4, 2, 8, 12, ink)
			_img_rect(img, 6, 4, 4, 2, Color(0.15, 0.16, 0.18, 1))
			_img_rect(img, 6, 7, 4, 2, Color(0.15, 0.16, 0.18, 1))
			_img_rect(img, 6, 10, 4, 2, Color(0.15, 0.16, 0.18, 1))
		"projects":
			_img_rect(img, 2, 4, 5, 8, Color(0.55, 0.85, 1.0, 1))
			_img_rect(img, 8, 4, 5, 8, Color(0.95, 0.8, 0.45, 1))
		"people":
			_img_rect(img, 3, 3, 4, 4, Color(0.7, 0.85, 1.0, 1))
			_img_rect(img, 9, 3, 4, 4, Color(0.95, 0.75, 0.55, 1))
			_img_rect(img, 2, 8, 6, 5, Color(0.7, 0.85, 1.0, 1))
			_img_rect(img, 8, 8, 6, 5, Color(0.95, 0.75, 0.55, 1))
		"rnd":
			_img_rect(img, 7, 2, 2, 8, Color(0.7, 0.9, 1.0, 1))
			_img_rect(img, 5, 9, 6, 5, Color(0.55, 0.95, 0.75, 1))
		"log":
			_img_rect(img, 3, 3, 10, 2, ink)
			_img_rect(img, 3, 7, 10, 2, ink)
			_img_rect(img, 3, 11, 7, 2, ink)
		"ach":
			_img_rect(img, 6, 2, 4, 3, accent)
			_img_rect(img, 4, 5, 8, 6, accent)
			_img_rect(img, 7, 11, 2, 3, accent)
		"hire":
			_img_rect(img, 7, 3, 2, 10, Color(0.55, 0.95, 0.65, 1))
			_img_rect(img, 3, 7, 10, 2, Color(0.55, 0.95, 0.65, 1))
		"fire":
			_img_rect(img, 3, 3, 2, 2, Color(1.0, 0.55, 0.45, 1))
			_img_rect(img, 11, 3, 2, 2, Color(1.0, 0.55, 0.45, 1))
			_img_rect(img, 5, 5, 6, 6, Color(1.0, 0.55, 0.45, 1))
			_img_rect(img, 3, 11, 2, 2, Color(1.0, 0.55, 0.45, 1))
			_img_rect(img, 11, 11, 2, 2, Color(1.0, 0.55, 0.45, 1))
		"idle":
			_img_rect(img, 4, 5, 8, 6, Color(0.75, 0.85, 0.95, 1))
			_img_rect(img, 6, 3, 4, 2, Color(0.75, 0.85, 0.95, 1))
		"accept":
			_img_rect(img, 3, 8, 3, 2, Color(0.55, 0.95, 0.65, 1))
			_img_rect(img, 5, 10, 2, 2, Color(0.55, 0.95, 0.65, 1))
			_img_rect(img, 7, 3, 2, 9, Color(0.55, 0.95, 0.65, 1))
		"reject":
			_img_rect(img, 4, 4, 2, 8, Color(1.0, 0.55, 0.45, 1))
			_img_rect(img, 10, 4, 2, 8, Color(1.0, 0.55, 0.45, 1))
		"auto":
			_img_rect(img, 3, 7, 10, 2, accent)
			_img_rect(img, 11, 4, 2, 8, accent)
		"week":
			_img_rect(img, 3, 3, 10, 10, accent)
			_img_rect(img, 5, 2, 2, 2, ink)
			_img_rect(img, 9, 2, 2, 2, ink)
			_img_rect(img, 5, 7, 6, 2, Color(0.12, 0.12, 0.1, 1))
		"cert":
			_img_rect(img, 4, 2, 8, 12, Color(0.7, 0.85, 1.0, 1))
			_img_rect(img, 6, 5, 4, 2, Color(0.1, 0.12, 0.16, 1))
			_img_rect(img, 6, 8, 4, 2, Color(0.1, 0.12, 0.16, 1))
		"lives":
			_img_rect(img, 7, 2, 2, 5, Color(1.0, 0.55, 0.5, 1))
			_img_rect(img, 4, 5, 8, 8, Color(1.0, 0.45, 0.45, 1))
			_img_rect(img, 6, 7, 4, 4, Color(0.12, 0.1, 0.1, 1))
		_:
			_img_rect(img, 4, 4, 8, 8, ink)
	var tex := ImageTexture.create_from_image(img)
	_ui_icon_cache[key] = tex
	return tex


func _style_icon_button(b: Button, icon_kind: String = "") -> void:
	if b == null:
		return
	_apply_primary_btn_chrome(b)
	if icon_kind != "":
		b.icon = _ui_icon(icon_kind, 16)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 18)


func _apply_primary_btn_chrome(b: Button) -> void:
	## Design-ref raised amber bevel (texture).
	var pad := Vector4(10, 10, 6, 8)
	b.add_theme_stylebox_override("normal", _style_box_from("res://assets/ui/ui_btn_normal.png", pad))
	b.add_theme_stylebox_override("hover", _style_box_from("res://assets/ui/ui_btn_hover.png", pad))
	b.add_theme_stylebox_override("pressed", _style_box_from("res://assets/ui/ui_btn_pressed.png", pad))
	b.add_theme_font_size_override("font_size", FS_BTN)
	b.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
	b.add_theme_color_override("font_hover_color", Color(0.14, 0.12, 0.1))
	b.add_theme_color_override("font_pressed_color", Color(0.98, 0.96, 0.92))
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER


func _apply_ghost_btn_chrome(b: Button) -> void:
	## Dark purple-grey recessed bevel for close / secondary.
	var pad := Vector4(8, 8, 5, 6)
	var ghost_n := "res://assets/ui/ui_btn_ghost_normal.png"
	var ghost_h := "res://assets/ui/ui_btn_ghost_hover.png"
	var ghost_p := "res://assets/ui/ui_btn_ghost_pressed.png"
	if _load_tex(ghost_n) == null:
		b.add_theme_stylebox_override("normal", _bevel_flat_style("ghost", "normal", pad))
		b.add_theme_stylebox_override("hover", _bevel_flat_style("ghost", "hover", pad))
		b.add_theme_stylebox_override("pressed", _bevel_flat_style("ghost", "pressed", pad))
	else:
		b.add_theme_stylebox_override("normal", _style_box_from(ghost_n, pad))
		b.add_theme_stylebox_override("hover", _style_box_from(ghost_h, pad))
		b.add_theme_stylebox_override("pressed", _style_box_from(ghost_p, pad))
	b.add_theme_font_size_override("font_size", FS_BTN)
	b.add_theme_color_override("font_color", Color(0.92, 0.9, 0.95))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.95))
	b.add_theme_color_override("font_pressed_color", Color(0.85, 0.84, 0.9))
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER


## Side/modal row actions — same chrome as MicroBar; never stretch with tall labels.
func _style_compact_action_button(b: Button, icon_kind: String = "", min_size := Vector2(72, 36)) -> void:
	if b == null:
		return
	_style_icon_button(b, icon_kind)
	b.custom_minimum_size = min_size
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("h_separation", 4)
	b.add_theme_font_size_override("font_size", FS_BTN)


func _style_ghost_button(b: Button, min_size := Vector2(32, 28)) -> void:
	if b == null:
		return
	_apply_ghost_btn_chrome(b)
	b.custom_minimum_size = min_size
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_NONE


func _style_side_tab_buttons() -> void:
	var map := {
		tab_leads: "leads",
		tab_projects: "projects",
		tab_people: "people",
		tab_rnd: "rnd",
		tab_log: "log",
	}
	for b in map.keys():
		if b == null:
			continue
		_style_icon_button(b, str(map[b]))
		b.custom_minimum_size = Vector2(0, 52)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_font_size_override("font_size", FS_CAPTION)
	_apply_side_tab_accent_styles()


func _side_tab_flat_style(active: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	if active:
		sb.bg_color = Color(0.28, 0.2, 0.1, 0.94)
		sb.border_color = Color(0.95, 0.78, 0.35, 1.0)
		sb.set_border_width_all(2)
	else:
		sb.bg_color = Color(0.1, 0.12, 0.15, 0.82)
		sb.border_color = Color(0.32, 0.36, 0.42, 0.85)
		sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _apply_side_tab_accent_styles() -> void:
	var tabs := [tab_leads, tab_projects, tab_people, tab_rnd, tab_log]
	var ids := ["leads", "projects", "people", "rnd", "log"]
	for i in range(tabs.size()):
		var b: Button = tabs[i]
		if b == null:
			continue
		var on: bool = _side_panel_open and side_tab == str(ids[i])
		var sb := _side_tab_flat_style(on)
		b.add_theme_stylebox_override("normal", sb)
		var hov := _side_tab_flat_style(on)
		if not on:
			hov.border_color = Color(0.7, 0.58, 0.32, 0.95)
			hov.bg_color = Color(0.16, 0.14, 0.1, 0.9)
		b.add_theme_stylebox_override("hover", hov)
		b.add_theme_stylebox_override("pressed", _side_tab_flat_style(true))
		b.add_theme_color_override("font_color", Color(0.98, 0.94, 0.82) if on else Color(0.88, 0.9, 0.92))
		b.add_theme_color_override("font_hover_color", Color(0.98, 0.94, 0.82))
		b.add_theme_color_override("font_pressed_color", Color(0.98, 0.94, 0.82))


func _update_office_bg() -> void:
	var path := "res://assets/scene/sc_office_night.png" if state != null and int(state.phase) >= 2 else "res://assets/scene/sc_office.png"
	if state == null:
		path = "res://assets/scene/sc_office.png"
	office_bg.texture = _load_tex(path)
	if state != null and not in_title:
		var ph := int(state.phase)
		if ph >= 2 and _last_office_phase < 2 and not _night_phase_toasted:
			_night_phase_toasted = true
			_show_status_toast(
				_t("加班季节到了", "Crunch season"),
				_t("办公室入夜了——灯火通明，甲方也不睡觉。", "Office goes night — clients don't sleep either."),
				Color(0.55, 0.7, 0.95)
			)
		_last_office_phase = ph


func _style_box_from(path: String, pad := Vector4(8, 8, 5, 6)) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	var tex := _load_tex(path)
	if tex:
		sb.texture = tex
	## 9-slice keeps bevel rim/highlight when stretched.
	sb.texture_margin_left = 8
	sb.texture_margin_right = 8
	sb.texture_margin_top = 6
	sb.texture_margin_bottom = 8
	sb.content_margin_left = pad.x
	sb.content_margin_right = pad.y
	sb.content_margin_top = pad.z
	sb.content_margin_bottom = pad.w
	return sb


## Flat bevel fallback / accent faces (event choices): dark rim + thick bottom.
func _bevel_flat_style(kind: String, state: String, pad := Vector4(12, 12, 8, 10)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	var face := Color(0.91, 0.48, 0.17)
	var outline := Color(0.16, 0.11, 0.07)
	match kind:
		"warn":
			face = Color(0.92, 0.72, 0.22)
		"ok":
			face = Color(0.32, 0.62, 0.44)
		"danger":
			face = Color(0.78, 0.34, 0.3)
		"ghost":
			face = Color(0.23, 0.21, 0.28)
			outline = Color(0.12, 0.1, 0.14)
		_:
			pass
	var raised := state != "pressed"
	if state == "hover" and kind != "ghost":
		face = face.lightened(0.12)
	elif state == "hover" and kind == "ghost":
		face = face.lightened(0.1)
	if not raised:
		face = face.darkened(0.12)
	sb.bg_color = face
	sb.border_color = outline
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 4 if raised else 2
	sb.set_corner_radius_all(5)
	if raised and kind != "ghost":
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = 2
		sb.shadow_offset = Vector2(0, 2)
	elif kind == "ghost" and raised:
		## Slight inset feel via top-heavy border.
		sb.border_width_top = 3
		sb.border_width_bottom = 2
	sb.content_margin_left = pad.x
	sb.content_margin_right = pad.y
	sb.content_margin_top = pad.z
	sb.content_margin_bottom = pad.w
	return sb


func _style_action_buttons() -> void:
	for b in [lang_btn, ach_btn, pause_btn, speed1_btn, speed2_btn, speed3_btn]:
		if b == null:
			continue
		_apply_primary_btn_chrome(b)
	if ach_close:
		_style_ghost_button(ach_close, Vector2(32, 28))
		ach_close.text = "✕"


func _texture_panel_style(path: String, pad := Vector4(10, 10, 8, 8)) -> StyleBox:
	var tex := _load_tex(path)
	if tex == null:
		return _solid_panel_style(pad)
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = 8
	sb.texture_margin_right = 8
	sb.texture_margin_top = 8
	sb.texture_margin_bottom = 8
	sb.content_margin_left = pad.x
	sb.content_margin_right = pad.y
	sb.content_margin_top = pad.z
	sb.content_margin_bottom = pad.w
	return sb


## Dark translucent chrome — keep alpha high enough that office pixels don't wash out text.
func _solid_panel_style(pad := Vector4(10, 10, 8, 8), opaque := false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.1, 0.13, 1.0 if opaque else 0.92)
	sb.border_color = Color(0.36, 0.4, 0.48, 0.95)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = pad.x
	sb.content_margin_right = pad.y
	sb.content_margin_top = pad.z
	sb.content_margin_bottom = pad.w
	return sb


func _style_overlay_panels() -> void:
	var side_sb := _texture_panel_style("res://assets/ui/ui_frame.png", Vector4(6, 6, 6, 6))
	var chrome_sb := _solid_panel_style(Vector4(8, 8, 6, 6))
	## Dedicated modal chrome (warm header) — not the tiny ui_frame.
	var modal_sb := _modal_panel_style(Vector4(16, 16, 14, 14))
	if side_panel:
		side_panel.add_theme_stylebox_override("panel", side_sb)
		side_panel.modulate = Color.WHITE
		side_panel.self_modulate = Color.WHITE
	for p in [micro_bar, board_host]:
		if p == null:
			continue
		p.add_theme_stylebox_override("panel", chrome_sb)
		p.modulate = Color.WHITE
		p.self_modulate = Color.WHITE
	## BoardHost gets whiteboard texture when available.
	if board_host:
		var wb := _load_tex(str(PROP_ICONS.get("decor_whiteboard", "")))
		if wb != null:
			var wb_sb := StyleBoxTexture.new()
			wb_sb.texture = wb
			wb_sb.texture_margin_left = 4
			wb_sb.texture_margin_right = 4
			wb_sb.texture_margin_top = 4
			wb_sb.texture_margin_bottom = 4
			wb_sb.content_margin_left = 8
			wb_sb.content_margin_right = 8
			wb_sb.content_margin_top = 6
			wb_sb.content_margin_bottom = 6
			board_host.add_theme_stylebox_override("panel", wb_sb)
	for p in [event_panel, ach_panel, train_pick, bailout_panel]:
		if p == null:
			continue
		p.add_theme_stylebox_override("panel", modal_sb)
		p.modulate = Color.WHITE
		p.self_modulate = Color.WHITE
	var end_panel := find_child("EndPanel", true, false) as PanelContainer
	if end_panel:
		end_panel.add_theme_stylebox_override("panel", modal_sb)
	_style_modal_titles()
	if ach_close:
		ach_close.text = "✕"
		ach_close.tooltip_text = _t("关闭", "Close")
		_style_ghost_button(ach_close, Vector2(32, 28))
	for b in [btn_again, btn_to_title, btn_wishlist]:
		if b:
			_style_icon_button(b)


func _modal_panel_style(pad := Vector4(16, 16, 14, 14)) -> StyleBox:
	var tex := _load_tex("res://assets/ui/ui_modal_panel.png")
	if tex == null:
		return _texture_panel_style("res://assets/ui/ui_frame.png", pad)
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	## 9-slice: keep warm header band intact.
	sb.texture_margin_left = 10
	sb.texture_margin_right = 10
	sb.texture_margin_top = 14
	sb.texture_margin_bottom = 10
	sb.content_margin_left = pad.x
	sb.content_margin_right = pad.y
	sb.content_margin_top = pad.z
	sb.content_margin_bottom = pad.w
	return sb


func _style_modal_titles() -> void:
	for pair in [
		[event_title, Color(1.0, 0.92, 0.7)],
		[bailout_title, Color(1.0, 0.75, 0.55)],
		[end_title, Color(1.0, 0.92, 0.7)],
	]:
		var lbl: Label = pair[0]
		if lbl == null:
			continue
		lbl.add_theme_font_size_override("font_size", 18)
		lbl.add_theme_color_override("font_color", pair[1])
		lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.1, 0.12))
		lbl.add_theme_constant_override("outline_size", 3)
	if ach_panel:
		var at := ach_panel.find_child("AchTitle", true, false) as Label
		if at:
			at.add_theme_font_size_override("font_size", 18)
			at.add_theme_color_override("font_color", Color(1.0, 0.92, 0.7))
	if train_pick:
		var tt := train_pick.find_child("TrainTitle", true, false) as Label
		if tt:
			tt.add_theme_font_size_override("font_size", 16)
			tt.add_theme_color_override("font_color", Color(0.85, 0.92, 1.0))


func _style_modal_choice_button(b: Button, accent: String = "") -> void:
	if b == null:
		return
	## Event / bailout / train choices — accent bevel faces (design-ref chunky raised).
	var kind := "primary"
	match accent:
		"danger":
			kind = "danger"
		"warn":
			kind = "warn"
		"ok":
			kind = "ok"
		"ghost":
			kind = "ghost"
		"primary", "":
			kind = "primary"
		_:
			kind = "primary"
	var pad := Vector4(14, 14, 10, 12)
	if kind == "primary":
		_apply_primary_btn_chrome(b)
		## Roomier pad for two-line choice labels.
		var n := _style_box_from("res://assets/ui/ui_btn_normal.png", pad)
		var h := _style_box_from("res://assets/ui/ui_btn_hover.png", pad)
		var p := _style_box_from("res://assets/ui/ui_btn_pressed.png", pad)
		b.add_theme_stylebox_override("normal", n)
		b.add_theme_stylebox_override("hover", h)
		b.add_theme_stylebox_override("pressed", p)
	else:
		b.add_theme_stylebox_override("normal", _bevel_flat_style(kind, "normal", pad))
		b.add_theme_stylebox_override("hover", _bevel_flat_style(kind, "hover", pad))
		b.add_theme_stylebox_override("pressed", _bevel_flat_style(kind, "pressed", pad))
		b.add_theme_color_override("font_color", Color(0.98, 0.96, 0.92))
		b.add_theme_color_override("font_hover_color", Color(1.0, 0.98, 0.94))
		b.add_theme_color_override("font_pressed_color", Color(0.95, 0.93, 0.9))
	b.modulate = Color.WHITE
	b.custom_minimum_size = Vector2(0, maxf(b.custom_minimum_size.y, 52.0))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_size_override("font_size", FS_BTN)
	b.add_theme_constant_override("h_separation", 6)


func _build_micro_bar() -> void:
	for c in micro_row.get_children():
		c.queue_free()
	var title := Label.new()
	title.name = "MicroTitle"
	title.set_meta("micro_title", true)
	title.text = _t("加成", "Boosts")
	title.add_theme_font_size_override("font_size", FS_CAPTION)
	title.add_theme_color_override("font_color", Color(0.75, 0.8, 0.85))
	micro_row.add_child(title)
	var defs := [
		{
			"id": "overtime", "icon": "overtime",
			"zh": "加班", "en": "OT",
			"tip_zh": "加班：产出↑，不扣口碑；周末结算忠诚↓/秃头/病 · 与放羊互斥 · 每周1次",
			"tip_en": "OT: +output, no rep hit; weekend loyalty/bald/ailment · vs Slack · 1/week",
		},
		{
			"id": "collect", "icon": "collect",
			"zh": "催款", "en": "Chase",
			"tip_zh": "催款：加快待回款；仅成功才口碑−1并占本周次数 · 失败可再试",
			"tip_en": "Chase: speed pay; −rep + weekly use only on success · fail = retry",
		},
		{
			"id": "train", "icon": "train",
			"zh": "培训", "en": "Train",
			"tip_zh": "培训 4k：选1人 · 忠诚↑·技能/能力 · 本周产出+1 · 每周1人",
			"tip_en": "Train 4k: 1 person · loyalty/skill/ability · +1 output this week · 1/week",
		},
		{
			"id": "slack", "icon": "slack",
			"zh": "放羊", "en": "Slack",
			"tip_zh": "放羊：产出↓，周末回血+忠诚↑ · 与加班互斥 · 每周1次",
			"tip_en": "Slack: −pace; weekend heal+loyalty · vs OT · 1/week",
		},
	]
	for d in defs:
		var b := Button.new()
		b.custom_minimum_size = Vector2(84, 40)
		b.text = d["zh"] if lang_zh else d["en"]
		b.tooltip_text = d["tip_zh"] if lang_zh else d["tip_en"]
		b.set_meta("micro_id", d["id"])
		b.set_meta("zh", d["zh"])
		b.set_meta("en", d["en"])
		b.set_meta("tip_zh", d["tip_zh"])
		b.set_meta("tip_en", d["tip_en"])
		_style_icon_button(b, str(d["icon"]))
		b.pressed.connect(_on_boost.bind(str(d["id"])))
		micro_row.add_child(b)


func _refresh_micro_title() -> void:
	if micro_row == null:
		return
	for c in micro_row.get_children():
		if c is Label and bool(c.get_meta("micro_title", false)):
			var held := selected_staff_id != "" or _desk_drag_active
			if held:
				c.text = _t("加成·停", "Boost·hold")
				c.modulate = Color(1.0, 0.75, 0.45)
			else:
				c.text = _t("加成", "Boosts")
				c.modulate = Color.WHITE
			return


func _assign_ui_mode() -> String:
	## One primary assign surface at a time.
	if selected_staff_id == "" and not _desk_drag_active:
		return "none"
	if _side_panel_open and side_tab == "projects":
		return "sidebar"
	return "tray"


func _ensure_week_flash() -> void:
	week_flash = ColorRect.new()
	week_flash.name = "WeekFlash"
	week_flash.color = Color(1, 1, 1, 0)
	week_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	week_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	## Stay on world canvas (top chrome band); ModalLayer is reserved for blocking overlays.
	add_child(week_flash)


func _ensure_phase_banner() -> void:
	if phase_banner != null:
		return
	phase_banner = PanelContainer.new()
	phase_banner.name = "PhaseBanner"
	phase_banner.set_anchors_preset(Control.PRESET_TOP_WIDE)
	phase_banner.offset_left = 300
	phase_banner.offset_right = -280
	phase_banner.offset_top = 48
	phase_banner.offset_bottom = 92
	phase_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.12, 0.92)
	sb.border_color = Color(0.95, 0.75, 0.25, 1)
	sb.border_width_left = 4
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	phase_banner.add_theme_stylebox_override("panel", sb)
	phase_label = Label.new()
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phase_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phase_label.add_theme_font_size_override("font_size", FS_TITLE)
	phase_label.add_theme_color_override("font_color", Color(1, 0.92, 0.55))
	phase_banner.add_child(phase_label)
	## Top band only — keep below ModalLayer so End/Event always cover it.
	add_child(phase_banner)


func _refresh_speed_buttons() -> void:
	if state == null:
		return
	var held: bool = not state.is_clock_running()
	var paused: bool = state.clock_paused or float(state.time_scale) <= 0.001 or held
	pause_btn.text = "▶" if paused else "❚❚"
	var sc := float(state.time_scale)
	speed1_btn.modulate = Color(1.3, 1.2, 0.6) if sc == 1.0 and state.is_clock_running() else Color.WHITE
	speed2_btn.modulate = Color(1.3, 1.2, 0.6) if sc == 2.0 and state.is_clock_running() else Color.WHITE
	speed3_btn.modulate = Color(1.3, 1.2, 0.6) if sc == 3.0 and state.is_clock_running() else Color.WHITE


func _on_boost(action: String) -> void:
	if action == "train":
		_show_train_pick()
		return
	var ok: bool = state.use_boost(action)
	_refresh_boost_buttons()
	if action == "collect":
		if ok:
			_show_status_toast(
				_t("催款成功", "Chased!"),
				_t("待回款推进 · 口碑−1", "Payment nudged · −1 rep"),
				Color(0.45, 0.95, 0.65)
			)
			_flash_awaiting_payment_ui()
		else:
			_show_status_toast(
				_t("催款失败", "Chase failed"),
				_t("没有待回款 · 不扣口碑、可再试", "Nothing to chase · no cost, retry OK"),
				Color(0.62, 0.65, 0.68)
			)
	elif ok and (action == "overtime" or action == "slack"):
		## Rebuild so OT warm glow / slack coffee props apply immediately.
		_rebuild_office_desks()


func _refresh_boost_buttons() -> void:
	if micro_row == null or state == null:
		return
	for b in micro_row.get_children():
		if not b.has_meta("micro_id"):
			continue
		var id := str(b.get_meta("micro_id"))
		var blocked: bool = state.has_pending_event() or state.game_ended
		b.disabled = (not state.boost_available(id)) or blocked
		## Active week labels for OT / Slack until weekend clear.
		if id == "overtime" and state.boosts_used.has("overtime"):
			b.text = _t("加班中", "OT·on")
			b.modulate = Color(1.28, 1.12, 0.55)
			b.disabled = true
		elif id == "slack" and state.boosts_used.has("slack"):
			b.text = _t("摸鱼中", "Slack·on")
			b.modulate = Color(0.75, 1.05, 1.15)
			b.disabled = true
		else:
			b.text = str(b.get_meta("zh") if lang_zh else b.get_meta("en"))
			b.modulate = Color.WHITE
		## Mutual exclusion: dim the locked peer without active label.
		if id == "overtime" and state.boosts_used.has("slack") and not state.boosts_used.has("overtime"):
			b.modulate = Color(0.7, 0.72, 0.75)
		elif id == "slack" and state.boosts_used.has("overtime") and not state.boosts_used.has("slack"):
			b.modulate = Color(0.7, 0.72, 0.75)


func _flash_awaiting_payment_ui() -> void:
	## Pulse awaiting-payment cards / projects area after a successful chase.
	if side_tab != "projects" or not _side_panel_open:
		_set_side_tab("projects", true)
	if week_flash != null:
		week_flash.color = Color(0.45, 0.95, 0.65, 0.22)
		var wtw := create_tween()
		wtw.tween_property(week_flash, "color:a", 0.0, 0.45)
	if projects_box == null:
		return
	var pulsed := false
	for child in projects_box.get_children():
		if not (child is PanelContainer):
			continue
		var card := child as PanelContainer
		## Awaiting cards are PanelContainers; in-progress rows are VBoxContainers.
		var tw := card.create_tween()
		card.modulate = Color(1.35, 1.55, 1.25)
		tw.tween_property(card, "modulate", Color.WHITE, 0.55)
		pulsed = true
	if not pulsed and projects_box != null:
		var tw2 := projects_box.create_tween()
		projects_box.modulate = Color(1.25, 1.4, 1.2)
		tw2.tween_property(projects_box, "modulate", Color.WHITE, 0.5)

func _on_staff_assigned(staff_id: String, project_id: String) -> void:
	_idle_still.erase(staff_id)
	_wander_move.erase(staff_id)
	var line := _assign_success_line(staff_id, project_id)
	var accent := Color(1.0, 0.95, 0.45) if project_id != "" else Color(0.85, 0.9, 0.95)
	_spawn_speech_bubble(staff_id, line, accent)
	_update_phase_banner()
	if project_id != "":
		_advance_coach_after_assign()
		_on_message(_t(
			"已派活——时间在走，进度会自己涨。可用 ▶▶ 加速。",
			"Assigned — time is flowing. Use ▶▶ to speed up."
		))


func _on_staff_assign_failed(staff_id: String, reason_code: String, detail: Dictionary) -> void:
	var line := _assign_fail_line(staff_id, reason_code, detail)
	_spawn_speech_bubble(staff_id, line, Color(1.0, 0.55, 0.48))


func _assign_success_line(staff_id: String, project_id: String) -> String:
	var s := _staff_by_id(staff_id)
	var role := str(s.get("role", "")) if not s.is_empty() else ""
	if project_id == "":
		var idle_lines: Array = [
			{"zh": "那我先刷会儿手机…", "en": "Phone break it is…"},
			{"zh": "摸鱼批准了？谢老板", "en": "Slack approved? Thanks"},
			{"zh": "去接杯咖啡…", "en": "Grabbing coffee…"},
			{"zh": "终于能喘口气", "en": "Finally a breather"},
		]
		if role == "boss":
			idle_lines = [
				{"zh": "我…也摸一会儿？", "en": "I… slack too?"},
				{"zh": "先盯会儿群消息", "en": "Checking the chat…"},
			]
		var pick: Dictionary = idle_lines[randi() % idle_lines.size()]
		return _t(str(pick["zh"]), str(pick["en"]))
	var pname := ""
	for a in state.active:
		if str(a.get("id", "")) == project_id:
			var r: Dictionary = a.get("raw", {})
			pname = str(r["name"] if lang_zh else r.get("name_en", r.get("name", "")))
			break
	var short := pname.substr(0, mini(6, pname.length())) if pname != "" else ""
	var work_lines: Array = [
		{"zh": "收到，开干！", "en": "Got it — on it!"},
		{"zh": "这单我包了", "en": "I'll take this one"},
		{"zh": "马上进工位", "en": "Heading to the desk"},
		{"zh": "先拉个分支…", "en": "Branching now…"},
	]
	if short != "":
		work_lines.append({"zh": "上 %s！" % short, "en": "On %s!" % short})
	match role:
		"design":
			work_lines.append_array([
				{"zh": "我先出一版草图", "en": "Sketching a draft"},
				{"zh": "色板备好了", "en": "Palette ready"},
			])
		"qa":
			work_lines.append_array([
				{"zh": "用例先写上", "en": "Writing cases first"},
				{"zh": "我来找茬", "en": "Time to nitpick"},
			])
		"sales":
			work_lines.append_array([
				{"zh": "跟甲方对齐一下", "en": "Aligning with client"},
			])
		"boss":
			work_lines.append_array([
				{"zh": "老板亲自上阵…", "en": "Boss in the trenches…"},
				{"zh": "我先顶一顶", "en": "I'll cover this"},
			])
		"ai":
			work_lines.append_array([
				{"zh": "模型加载中…", "en": "Loading model…"},
				{"zh": "token 够用吗", "en": "Tokens enough?"},
			])
	if project_id.begins_with("rnd:"):
		work_lines = [
			{"zh": "去啃文档了", "en": "Diving into docs"},
			{"zh": "研发位就位", "en": "R&D seat claimed"},
			{"zh": "先搭个环境…", "en": "Spinning up env…"},
		]
	elif project_id.begins_with("gig:"):
		work_lines = [
			{"zh": "接个外快～", "en": "Side gig time~"},
			{"zh": "小单也是单", "en": "Small job, still a job"},
		]
	var w: Dictionary = work_lines[randi() % work_lines.size()]
	return _t(str(w["zh"]), str(w["en"]))


func _assign_fail_line(staff_id: String, reason_code: String, detail: Dictionary) -> String:
	var s := _staff_by_id(staff_id)
	var role := str(s.get("role", "")) if not s.is_empty() else ""
	match reason_code:
		"crew_full":
			var lines: Array = [
				{"zh": "人满了，插不进去…", "en": "Crew full — no seat…"},
				{"zh": "编制满了呀", "en": "Headcount maxed"},
				{"zh": "先撤人再叫我？", "en": "Free a seat first?"},
			]
			if detail.has("need"):
				lines.append({
					"zh": "满员了（%d/%d）" % [int(detail.get("on", 0)), int(detail["need"])],
					"en": "Full (%d/%d)" % [int(detail.get("on", 0)), int(detail["need"])],
				})
			var c: Dictionary = lines[randi() % lines.size()]
			return _t(str(c["zh"]), str(c["en"]))
		"awaiting_payment":
			return _t("这单结了，不用人了", "Job's done — no crew needed")
		"missing_project":
			return _t("项目呢？找不到…", "Project gone…?")
		"rnd_mismatch":
			var reason := str(detail.get("reason", ""))
			if reason != "":
				## Keep short for bubble.
				return reason.substr(0, mini(22, reason.length()))
			return _t("这活我不合适…", "Not a fit for me…")
		"rnd_busy":
			return _t("现在腾不出手", "Can't free up now")
		_:
			if role == "boss":
				return _t("嗯？派不动", "Hmm, can't assign")
			return _t("接不住这活…", "Can't take this…")


func _spawn_speech_bubble(staff_id: String, text: String, accent: Color = Color(0.95, 0.93, 0.85)) -> void:
	if office_stage == null or not desk_nodes.has(staff_id):
		return
	var cell: Control = desk_nodes[staff_id]
	## One bubble per person — replace older mutter.
	var old_name := "Speech_%s" % staff_id
	var prev := office_stage.get_node_or_null(old_name)
	if prev:
		prev.queue_free()
	var bubble := PanelContainer.new()
	bubble.name = old_name
	bubble.z_index = 60
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.12, 0.13, 0.16, 0.94)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.95)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	bubble.add_theme_stylebox_override("panel", sb)
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 12)
	lbl.add_theme_color_override("font_color", accent)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(lbl)
	office_stage.add_child(bubble)
	## Place above head; clamp into stage.
	bubble.reset_size()
	var bw: float = maxf(bubble.get_combined_minimum_size().x, 48.0)
	var pos := cell.position + Vector2(36.0 - bw * 0.5, -36.0)
	pos.x = clampf(pos.x, 4.0, maxf(4.0, office_stage.size.x - bw - 4.0))
	pos.y = maxf(4.0, pos.y)
	bubble.position = pos
	bubble.modulate.a = 0.0
	var tw := bubble.create_tween()
	tw.tween_property(bubble, "modulate:a", 1.0, 0.12)
	tw.tween_interval(1.6)
	tw.tween_property(bubble, "position:y", bubble.position.y - 14.0, 0.55)
	tw.parallel().tween_property(bubble, "modulate:a", 0.0, 0.55)
	tw.tween_callback(bubble.queue_free)


func _spawn_desk_bubble(staff_id: String, project_id: String) -> void:
	## Back-compat wrapper.
	_spawn_speech_bubble(staff_id, _assign_success_line(staff_id, project_id), Color(1.0, 0.95, 0.45))


func _mutter_lines_for(s: Dictionary) -> Array:
	var on_task := _staff_on_task(s)
	var role := str(s.get("role", ""))
	var energy := int(s.get("energy", 0))
	var lines: Array = []
	if on_task:
		lines = [
			{"zh": "再改一版…", "en": "One more revision…"},
			{"zh": "接口呢？", "en": "Where's the API?"},
			{"zh": "文档呢？", "en": "Docs?"},
			{"zh": "先上线再说", "en": "Ship first"},
			{"zh": "需求又变了？", "en": "Scope creep?"},
			{"zh": "编译中…", "en": "Compiling…"},
			{"zh": "测一下就行", "en": "Just a quick test"},
		]
		if role == "qa":
			lines.append_array([
				{"zh": "又是红的", "en": "Still red"},
				{"zh": "复现不了…", "en": "Can't repro…"},
			])
		elif role == "sales":
			lines.append_array([
				{"zh": "客户在催", "en": "Client pinging"},
				{"zh": "先稳住", "en": "Stall politely"},
			])
		elif role == "ai":
			lines.append_array([
				{"zh": "生成中…", "en": "Generating…"},
				{"zh": "可能是幻觉", "en": "Might be a hallucination"},
			])
		if energy <= 1:
			lines.append_array([
				{"zh": "好困…", "en": "So sleepy…"},
				{"zh": "咖啡呢", "en": "Need coffee"},
			])
	else:
		lines = [
			{"zh": "摸一会儿…", "en": "Slacking a bit…"},
			{"zh": "刷会手机", "en": "Phone break"},
			{"zh": "午饭吃啥", "en": "Lunch ideas?"},
			{"zh": "今天周几", "en": "What day is it"},
			{"zh": "有点无聊", "en": "Kinda bored"},
			{"zh": "老板看见了吗", "en": "Boss watching?"},
		]
		if role == "sales":
			lines.append_array([
				{"zh": "线索呢", "en": "Any leads?"},
				{"zh": "约个饭局", "en": "Book a lunch"},
			])
		elif role == "boss" or str(s.get("id", "")) == "S00":
			lines.append_array([
				{"zh": "回款呢…", "en": "Where's the payment…"},
				{"zh": "得撑住", "en": "Hang in there"},
				{"zh": "招人吗", "en": "Hire someone?"},
			])
		if state != null and state.owned_props.has("coffee"):
			lines.append({"zh": "再来杯", "en": "Another cup"})
		if energy <= 1:
			lines.append({"zh": "躺平一下", "en": "Need a nap"})
	return lines


func _tick_staff_mutters(delta: float) -> void:
	if state == null or in_title or state.game_ended:
		return
	if state.has_pending_event() or _opening_intro_active:
		return
	if desk_nodes.is_empty():
		return
	_mutter_cooldown = maxf(0.0, _mutter_cooldown - delta)
	if _mutter_cooldown > 0.0:
		return
	## ~one mutter every 4–7s, pick a random staff.
	if state.rng.randf() > 0.35:
		_mutter_cooldown = 1.2
		return
	var pool: Array = state.staff.duplicate()
	if pool.is_empty():
		return
	pool.shuffle()
	var s: Dictionary = pool[0]
	var sid := str(s.get("id", ""))
	if not desk_nodes.has(sid):
		return
	var lines: Array = _mutter_lines_for(s)
	if lines.is_empty():
		return
	var pick: Dictionary = lines[state.rng.randi() % lines.size()]
	var text := _t(str(pick.get("zh", "")), str(pick.get("en", "")))
	if text == "":
		return
	var accent := Color(0.85, 0.92, 1.0) if _staff_on_task(s) else Color(0.92, 0.88, 0.78)
	_spawn_speech_bubble(sid, text, accent)
	_mutter_cooldown = 4.0 + state.rng.randf() * 3.0


func _update_phase_banner() -> void:
	if phase_banner == null or state == null:
		return
	if state.has_pending_event() or _opening_intro_active:
		phase_banner.visible = false
		return
	## During coach: one voice only — Hint owns the teaching.
	if coach_step >= 1 and coach_step <= 3:
		phase_banner.visible = false
		return
	var text := ""
	var awaiting := 0
	for a in state.active:
		if a.get("awaiting_payment", false):
			awaiting += 1
	var lead_n: int = state.lead_board.size()
	if state.working_project_count() == 0 and awaiting == 0:
		if lead_n > 0:
			text = _t("点左侧「线索」接一单", "Open Leads and take a job")
		else:
			text = _t("暂无软件单 — 可先跑零工续命", "No software leads — gig for cash")
	elif not state.has_anyone_working() and awaiting == 0:
		if state.staff.size() <= 1:
			text = _t("点老板，再点高亮项目开干", "Click boss, then a highlighted project")
		else:
			text = _t("点员工，再点高亮项目派活", "Click staff, then a highlighted project")
	elif selected_staff_id != "":
		text = _t("已选人 — 点高亮项目（时间暂停）", "Staff selected — tap a highlighted job (held)")
	elif state.clock_paused or not state.is_clock_running():
		if state.has_anyone_working():
			text = _t("已暂停 — 点 ▶ 继续", "Paused — tap ▶")
		else:
			text = _t("待命中 — 派活后走时，或点 ▶ 空转", "On hold — assign to run, or ▶ to idle-advance")
	elif awaiting > 0 and not state.has_anyone_working():
		text = _t("有 %d 单待回款 · 可催款或接新单" % awaiting, "%d awaiting pay · chase or take new jobs" % awaiting)
	else:
		text = _t("时间在走中 · 可随时改派 / 用底部加成", "Time flowing · reassign or use boosts anytime")
	phase_label.text = text
	phase_banner.visible = true


func _on_project_status(phase: String, project_name: String, detail: String) -> void:
	var title := ""
	var color := Color(0.55, 0.9, 0.7)
	match phase:
		"delivered":
			title = _t("交付完成", "Delivered")
			color = Color(0.45, 0.85, 1.0)
		"paid":
			title = _t("回款到账", "Paid")
			color = Color(0.55, 0.95, 0.65)
		"failed":
			title = _t("项目翻车", "Failed")
			color = Color(0.95, 0.45, 0.4)
		"abandoned":
			if detail == "幻觉":
				title = _t("幻觉删库", "AI hallucinated")
				color = Color(0.55, 0.85, 1.0)
			else:
				title = _t("项目烂尾", "Shelved")
				color = Color(0.85, 0.7, 0.4)
		"ghosted":
			title = _t("客户跑路", "Client ghosted")
			color = Color(0.95, 0.5, 0.35)
		"followup":
			title = _t("二期机会", "Phase-2 lead")
			color = Color(0.7, 0.85, 1.0)
		_:
			title = phase
	var body := project_name if detail == "" else "%s\n%s" % [project_name, detail]
	_show_status_toast(title, body, color)
	if week_flash:
		week_flash.color = Color(color.r, color.g, color.b, 0.28)
		var tw := create_tween()
		tw.tween_property(week_flash, "color:a", 0.0, 0.55)


func _show_status_toast(title: String, body: String, accent: Color) -> void:
	var toast := PanelContainer.new()
	toast.name = "StatusToast"
	toast.z_index = 40
	toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast.offset_left = -200
	toast.offset_right = 200
	toast.offset_top = 88
	toast.offset_bottom = 88
	var chip := _load_tex("res://assets/ui/chip_toast.png")
	if chip != null:
		var sb_tex := StyleBoxTexture.new()
		sb_tex.texture = chip
		sb_tex.texture_margin_left = 6
		sb_tex.texture_margin_right = 6
		sb_tex.texture_margin_top = 4
		sb_tex.texture_margin_bottom = 4
		sb_tex.content_margin_left = 12
		sb_tex.content_margin_right = 14
		sb_tex.content_margin_top = 8
		sb_tex.content_margin_bottom = 8
		toast.add_theme_stylebox_override("panel", sb_tex)
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.1, 0.13, 0.94)
		sb.border_color = accent
		sb.border_width_left = 4
		sb.border_width_top = 1
		sb.border_width_right = 1
		sb.border_width_bottom = 1
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 12
		sb.content_margin_right = 14
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		toast.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	toast.add_child(row)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	row.add_child(v)
	var t := Label.new()
	t.text = title
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	t.add_theme_font_size_override("font_size", FS_TITLE)
	t.add_theme_color_override("font_color", accent)
	v.add_child(t)
	if body != "":
		var b := Label.new()
		b.text = body
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size", FS_BODY)
		b.add_theme_color_override("font_color", Color(0.9, 0.92, 0.94))
		v.add_child(b)
	# Replace previous toast if any (ModalLayer so desks never cover it).
	var host: Node = modal_layer if modal_layer != null else self
	var old := host.get_node_or_null("StatusToast")
	if old:
		## Must free now — queue_free keeps the name reserved until frame end.
		host.remove_child(old)
		old.free()
	host.add_child(toast)
	toast.modulate.a = 0.0
	var tw := toast.create_tween()
	tw.tween_property(toast, "modulate:a", 1.0, 0.15)
	tw.tween_interval(2.2)
	tw.tween_property(toast, "modulate:a", 0.0, 0.35)
	tw.tween_callback(toast.queue_free)


func _on_week_ended(_week_num: int) -> void:
	if week_flash:
		week_flash.color = Color(1, 1, 1, 0.35)
		var tw := create_tween()
		tw.tween_property(week_flash, "color:a", 0.0, 0.4)
	## Soft-complete coach after early weeks so auto-tabs can return.
	if coach_step > 0 and coach_step < 4 and state != null and int(state.turn) >= 3:
		coach_step = 4
	_train_glow_until.clear()
	_refresh_boost_buttons()


func _on_cash_warning(_cash_now: int) -> void:
	_refresh_speed_buttons()
	_hint_urgent = true
	hint.text = _t("现金告急：已暂停，想办法回款或等发薪续命", "Low cash: paused — collect or prepare bailout")
	hint.modulate = Color(1.0, 0.45, 0.35)


func _on_bailout_needed(deficit: int, lives_left: int) -> void:
	bailout_panel.visible = true
	event_panel.visible = false
	_set_modal_dim(true)
	bailout_title.text = _t("资金告急！续命", "Cash Crisis — Bailout")
	bailout_body.text = _t(
		"发薪后缺口 %dk。还可续命 %d 次。选一条路撑下去：" % [deficit, lives_left],
		"Payroll left you %dk short. %d bailout(s) left:" % [deficit, lives_left]
	)
	for c in bailout_choices.get_children():
		c.queue_free()
	var opts := [
		{"id": "loan", "zh": "信用卡透支 +60k（口碑-1）", "en": "Credit card +60k (-rep)", "accent": "warn"},
		{"id": "delay", "zh": "拖欠本周工资（全员疲惫、口碑-1）", "en": "Delay payroll (tired staff, -rep)", "accent": "warn"},
		{"id": "cut", "zh": "裁掉工资最高的人（回流现金）", "en": "Fire highest wage (cash back)", "accent": "danger"},
		{"id": "give_up", "zh": "放弃，公司倒闭", "en": "Give up — bankrupt", "accent": "danger"},
	]
	for o in opts:
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 52)
		b.text = o["zh"] if lang_zh else o["en"]
		_style_modal_choice_button(b, str(o["accent"]))
		b.pressed.connect(_choose_bailout.bind(str(o["id"])))
		bailout_choices.add_child(b)


func _choose_bailout(choice: String) -> void:
	bailout_panel.visible = false
	_set_modal_dim(false)
	state.resolve_bailout(choice)
	_refresh_speed_buttons()


func _show_train_pick() -> void:
	for c in train_list.get_children():
		c.queue_free()
	train_pick.visible = true
	_set_modal_dim(true)
	var title := train_pick.get_node("TrainV/TrainTitle") as Label
	if title:
		title.text = _t("培训谁？（4k）", "Train whom? (4k)")
	for s in state.staff:
		var b := Button.new()
		b.text = "%s [%s] %s · 忠%d · 能%d" % [
			s["name"],
			_role_label(str(s["role"]), s),
			_tier_label(int(s.get("level", 1))),
			state.staff_loyalty(s),
			int(s.get("output", 0)),
		]
		var sid := str(s["id"])
		_style_modal_choice_button(b)
		b.pressed.connect(func ():
			train_pick.visible = false
			_set_modal_dim(false)
			if state.use_boost("train", sid):
				_spawn_speech_bubble(sid, _t("学到了！", "Got it!"), Color(0.65, 0.92, 1.0))
				_train_glow_until[sid] = Time.get_ticks_msec() + 2600
				_refresh_boost_buttons()
				## Nudge desk highlight immediately.
				if desk_nodes.has(sid):
					var btn := _desk_char_button(desk_nodes[sid] as Control)
					if btn != null:
						btn.modulate = Color(1.2, 1.35, 1.5)
		)
		train_list.add_child(b)
	var cancel := Button.new()
	cancel.text = _t("取消", "Cancel")
	_style_modal_choice_button(cancel, "ghost")
	cancel.pressed.connect(func ():
		train_pick.visible = false
		_set_modal_dim(false)
	)
	train_list.add_child(cancel)


func _toggle_ach_panel() -> void:
	ach_panel.visible = not ach_panel.visible
	if ach_panel.visible:
		event_panel.visible = false
		_set_modal_dim(true)
		_rebuild_achievements()
	else:
		_set_modal_dim(false)


func _rebuild_achievements() -> void:
	for c in ach_grid.get_children():
		c.queue_free()
	var cell_tex := _load_tex("res://assets/ui/ui_ach_cell.png")
	for meta in ACH_META:
		var id := str(meta["id"])
		var unlocked: bool = unlocked_achievements.has(id)
		var wrap := PanelContainer.new()
		if cell_tex != null:
			var csb := StyleBoxTexture.new()
			csb.texture = cell_tex
			csb.texture_margin_left = 4
			csb.texture_margin_right = 4
			csb.texture_margin_top = 4
			csb.texture_margin_bottom = 4
			csb.content_margin_left = 6
			csb.content_margin_right = 6
			csb.content_margin_top = 6
			csb.content_margin_bottom = 6
			wrap.add_theme_stylebox_override("panel", csb)
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 4)
		wrap.add_child(cell)
		var icon := _make_icon(str(ACH_TEX[id]), 48)
		if not unlocked:
			icon.modulate = Color(0.35, 0.35, 0.4, 0.85)
			wrap.modulate = Color(0.75, 0.78, 0.82)
		else:
			wrap.modulate = Color(1.05, 1.02, 0.92)
		cell.add_child(icon)
		var lbl := Label.new()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.custom_minimum_size = Vector2(110, 0)
		lbl.add_theme_font_size_override("font_size", FS_CAPTION)
		if unlocked:
			lbl.text = str(meta["zh"] if lang_zh else meta["en"])
			lbl.add_theme_color_override("font_color", Color(0.95, 0.9, 0.75))
		else:
			lbl.text = "???"
			lbl.modulate = Color(0.7, 0.7, 0.75)
		cell.add_child(lbl)
		ach_grid.add_child(wrap)


func _set_side_tab(tab_id: String, from_user: bool = false) -> void:
	side_tab = tab_id
	if from_user:
		_side_tab_auto = false
	var pages := {
		"leads": page_leads,
		"projects": page_projects,
		"people": page_people,
		"rnd": page_rnd,
		"log": page_log,
	}
	for id in pages.keys():
		var p: Control = pages[id]
		var on: bool = (id == tab_id)
		p.visible = on
		p.mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE
	if from_user:
		_expand_side_panel()
	if tab_id == "leads" and _side_panel_open:
		_clear_leads_badge()
	_refresh_side_tab_labels()


func _on_side_tab_pressed(tab_id: String) -> void:
	## Same tab again collapses — office becomes the visual anchor.
	if _side_panel_open and side_tab == tab_id:
		_collapse_side_panel()
		_side_tab_auto = false
		_refresh_side_tab_labels()
		return
	_set_side_tab(tab_id, true)
	if tab_id == "leads":
		_clear_leads_badge()
	if coach_step == 1 and tab_id == "leads":
		## Opening the leads tab is enough to leave step 1 once they can see offers.
		pass


func _expand_side_panel() -> void:
	_side_panel_open = true
	if side_panel:
		side_panel.visible = true
		side_panel.custom_minimum_size = Vector2(SIDE_PANEL_WIDTH, 0)


func _collapse_side_panel() -> void:
	_side_panel_open = false
	if side_panel:
		side_panel.visible = false
		side_panel.custom_minimum_size = Vector2(0, 0)


func _ensure_side_panel_chrome() -> void:
	if side_panel == null:
		return
	if side_panel.get_node_or_null("SideRoot") != null:
		_side_title = side_panel.get_node_or_null("SideRoot/SideHeader/SideTitle") as Label
		return
	var pages := side_panel.get_node_or_null("SidePages") as Control
	if pages == null:
		return
	side_panel.remove_child(pages)
	var root := VBoxContainer.new()
	root.name = "SideRoot"
	root.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_theme_constant_override("separation", 4)
	var header := HBoxContainer.new()
	header.name = "SideHeader"
	header.add_theme_constant_override("separation", 6)
	_side_title = Label.new()
	_side_title.name = "SideTitle"
	_side_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_side_title.add_theme_font_size_override("font_size", 14)
	_side_title.add_theme_color_override("font_color", Color(0.95, 0.9, 0.75))
	header.add_child(_side_title)
	var close_btn := Button.new()
	close_btn.name = "SideClose"
	close_btn.text = "✕"
	close_btn.tooltip_text = _t("关闭面板", "Close panel")
	close_btn.focus_mode = Control.FOCUS_NONE
	_style_ghost_button(close_btn, Vector2(32, 28))
	close_btn.pressed.connect(func ():
		_collapse_side_panel()
		_side_tab_auto = false
		_refresh_side_tab_labels()
	)
	header.add_child(close_btn)
	root.add_child(header)
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(pages)
	side_panel.add_child(root)
	_refresh_side_title()


func _refresh_side_title() -> void:
	if _side_title == null:
		return
	match side_tab:
		"leads":
			_side_title.text = _t("线索", "Leads")
		"projects":
			_side_title.text = _t("项目", "Jobs")
		"people":
			_side_title.text = _t("人事", "Team")
		"rnd":
			_side_title.text = _t("研发", "R&D")
		"log":
			_side_title.text = _t("日志", "Log")
		_:
			_side_title.text = ""


func _refresh_side_tab_labels() -> void:
	tab_leads.text = _t("线索", "Leads")
	tab_projects.text = _t("项目", "Jobs")
	tab_people.text = _t("人事", "Team")
	tab_rnd.text = _t("研发", "R&D")
	tab_log.text = _t("日志", "Log")
	tab_leads.tooltip_text = _t("线索板", "Lead board")
	tab_projects.tooltip_text = _t("进行中项目", "Active jobs")
	tab_people.tooltip_text = _t("面试与在职", "Hire & roster")
	tab_rnd.tooltip_text = _t("科技树", "Tech tree")
	tab_log.tooltip_text = _t("经营日志", "Studio log")
	_refresh_side_title()
	if _side_title:
		_side_title.add_theme_font_size_override("font_size", FS_TITLE)
	var active_mod := Color(1.25, 1.15, 0.75)
	var idle_mod := Color(0.85, 0.88, 0.92)
	var closed_mod := Color(0.75, 0.78, 0.82)
	tab_leads.modulate = (active_mod if side_tab == "leads" else idle_mod) if _side_panel_open else closed_mod
	tab_projects.modulate = (active_mod if side_tab == "projects" else idle_mod) if _side_panel_open else closed_mod
	tab_people.modulate = (active_mod if side_tab == "people" else idle_mod) if _side_panel_open else closed_mod
	tab_rnd.modulate = (active_mod if side_tab == "rnd" else idle_mod) if _side_panel_open else closed_mod
	tab_log.modulate = (active_mod if side_tab == "log" else idle_mod) if _side_panel_open else closed_mod
	_apply_side_tab_accent_styles()
	_update_leads_badge()


func _on_leads_arrived(count: int) -> void:
	if count <= 0 or in_title:
		return
	## Already looking at leads — no need to nag.
	if _side_panel_open and side_tab == "leads":
		_clear_leads_badge()
		return
	_leads_badge_count = mini(_leads_badge_count + count, 9)
	_update_leads_badge()
	_pulse_leads_badge_once()


func _clear_leads_badge() -> void:
	_leads_badge_count = 0
	_update_leads_badge()


func _ensure_leads_badge() -> void:
	if tab_leads == null:
		return
	if _leads_badge != null and is_instance_valid(_leads_badge):
		return
	## Sit on the tab without stealing clicks from the button.
	var host := Control.new()
	host.name = "LeadsBadgeHost"
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tab_leads.add_child(host)
	var dot := Panel.new()
	dot.name = "LeadsBadge"
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.custom_minimum_size = Vector2(16, 16)
	dot.size = Vector2(16, 16)
	dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	dot.offset_left = -18
	dot.offset_top = 2
	dot.offset_right = -2
	dot.offset_bottom = 18
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.92, 0.28, 0.28, 1.0)
	sb.border_color = Color(0.98, 0.9, 0.9, 1.0)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(8)
	dot.add_theme_stylebox_override("panel", sb)
	host.add_child(dot)
	var lbl := Label.new()
	lbl.name = "Count"
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	lbl.add_theme_color_override("font_outline_color", Color(0.2, 0.05, 0.05))
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dot.add_child(lbl)
	_leads_badge = dot
	_leads_badge_label = lbl
	_leads_badge.pivot_offset = Vector2(8, 8)


func _update_leads_badge() -> void:
	_ensure_leads_badge()
	if _leads_badge == null:
		return
	var show := _leads_badge_count > 0 and not in_title
	_leads_badge.visible = show
	if _leads_badge_label:
		if _leads_badge_count >= 2:
			_leads_badge_label.text = str(mini(_leads_badge_count, 9))
		else:
			_leads_badge_label.text = ""
	if show and tab_leads:
		tab_leads.tooltip_text = _t(
			"线索板 · %d 条新线索" % _leads_badge_count,
			"Leads · %d new" % _leads_badge_count
		)


func _pulse_leads_badge_once() -> void:
	if _leads_badge == null or not _leads_badge.visible:
		return
	_leads_badge.scale = Vector2(1.35, 1.35)
	var tw := _leads_badge.create_tween()
	tw.tween_property(_leads_badge, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _maybe_auto_side_tab() -> void:
	if not _side_tab_auto or state == null:
		return
	## First two weeks: keep office focus (no auto panel hopping).
	if int(state.turn) < 3 or coach_step < 4:
		return
	if not _side_panel_open:
		return
	if state.has_in_progress_work():
		if side_tab != "projects":
			_set_side_tab("projects", false)
	elif state.lead_board.size() > 0 or state.side_gigs_available():
		if side_tab != "leads":
			_set_side_tab("leads", false)


func _coach_hint_text() -> String:
	match coach_step:
		1:
			return _t("① 点左侧闪动的「线索」接一单", "① Tap the flashing Leads tab, accept a job")
		2:
			if selected_staff_id != "" or _desk_drag_active:
				if _assign_ui_mode() == "sidebar":
					return _t("② 点侧栏项目上岗（个人操作看信息卡）", "② Tap a sidebar job (card = personal)")
				return _t("② 点派活区项目上岗（个人操作看信息卡）", "② Tap assign-bar job (card = personal)")
			return _t("② 点员工，再点项目上岗", "② Click staff, then a project")
		3:
			return _t("③ 有人开工后，时间自己走", "③ Once someone works, time flows")
		_:
			return ""


func _begin_coach() -> void:
	coach_step = 1
	_side_tab_auto = false
	_collapse_side_panel()
	_pulse_leads_tab()


func _pulse_leads_tab() -> void:
	if tab_leads == null:
		return
	var base := Color(0.85, 0.88, 0.92)
	var hot := Color(1.45, 1.25, 0.55)
	tab_leads.modulate = hot
	var tw := create_tween()
	for _i in range(5):
		tw.tween_property(tab_leads, "modulate", hot, 0.22)
		tw.tween_property(tab_leads, "modulate", base, 0.22)
	tw.tween_callback(func ():
		if not _side_panel_open:
			_refresh_side_tab_labels()
	)


func _advance_coach_after_accept() -> void:
	if coach_step == 1:
		coach_step = 2


func _advance_coach_after_assign() -> void:
	if coach_step <= 2:
		coach_step = 3


func _advance_coach_when_working() -> void:
	if coach_step == 3 and state != null and state.has_anyone_working():
		coach_step = 4
		if not _collapse_tip_shown:
			_collapse_tip_shown = true
			_show_status_toast(
				_t("上手了", "You're set"),
				_t("再点同一页签可收起面板", "Retap the same side tab to collapse"),
				Color(0.55, 0.9, 0.7)
			)


func _apply_quiet_hud() -> void:
	## Week 1 / before first work: soften board/props only — keep MicroBar readable.
	var quiet := false
	if state != null and not in_title:
		quiet = int(state.turn) <= 1 and not state.has_anyone_working() and coach_step < 4
	## Selecting staff: hide props so DropTray owns the bottom of the office.
	var picking := selected_staff_id != "" or _desk_drag_active
	var m := Color(1, 1, 1, 0.55) if quiet else Color.WHITE
	if board_host:
		board_host.modulate = m
	if prop_bar:
		if picking:
			prop_bar.modulate = Color(1, 1, 1, 0.22)
			prop_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		else:
			prop_bar.modulate = m
			prop_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	if micro_bar:
		micro_bar.modulate = Color.WHITE
	_refresh_micro_title()


func _show_title_screen() -> void:
	in_title = true
	_opening_intro_active = false
	title_screen.visible = true
	end_screen.visible = false
	event_panel.visible = false
	bailout_panel.visible = false
	ach_panel.visible = false
	train_pick.visible = false
	_set_modal_dim(false)
	_ensure_title_city_bg()
	if state:
		state.clock_paused = true
		state.time_scale = 0.0
	_refresh_title_copy()


func _ensure_title_city_bg() -> void:
	## P4: night city mood behind title copy (not a playable map).
	if title_screen == null:
		return
	var bg := title_screen.get_node_or_null("TitleCityBg") as TextureRect
	if bg == null:
		bg = TextureRect.new()
		bg.name = "TitleCityBg"
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_screen.add_child(bg)
		title_screen.move_child(bg, 0)
	bg.texture = _load_tex("res://assets/scene/sc_city_night.png")
	## Stronger wash so brand text never sits on the bright office block.
	title_screen.color = Color(0.04, 0.06, 0.1, 0.58)
	_ensure_title_copy_card()


func _ensure_title_copy_card() -> void:
	## Dark plate under brand + buttons for contrast on city bg.
	if title_screen == null:
		return
	var center := title_screen.get_node_or_null("TitleCenter") as CenterContainer
	if center == null:
		return
	var existing := center.get_node_or_null("TitleCard") as PanelContainer
	if existing != null:
		_style_title_copy_contrast()
		return
	var title_v := center.get_node_or_null("TitleV") as VBoxContainer
	if title_v == null:
		return
	center.remove_child(title_v)
	var card := PanelContainer.new()
	card.name = "TitleCard"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.09, 0.12, 0.92)
	sb.border_color = Color(0.95, 0.72, 0.32, 1.0)
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 4
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 28
	sb.content_margin_right = 28
	sb.content_margin_top = 22
	sb.content_margin_bottom = 20
	card.add_theme_stylebox_override("panel", sb)
	card.add_child(title_v)
	center.add_child(card)
	_style_title_copy_contrast()


func _style_title_copy_contrast() -> void:
	if brand_zh:
		brand_zh.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
		brand_zh.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
		brand_zh.add_theme_constant_override("outline_size", 8)
		brand_zh.add_theme_font_size_override("font_size", 44)
	if brand_en:
		brand_en.add_theme_color_override("font_color", Color(0.85, 0.9, 0.95))
		brand_en.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
		brand_en.add_theme_constant_override("outline_size", 5)
	if tagline:
		tagline.add_theme_color_override("font_color", Color(0.95, 0.82, 0.5))
		tagline.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
		tagline.add_theme_constant_override("outline_size", 4)
	for b in [btn_start_full, btn_start_demo, btn_title_lang]:
		if b:
			_style_icon_button(b)


func _refresh_title_copy() -> void:
	_ensure_title_copy_card()
	brand_zh.text = "回款日之前"
	brand_en.text = "Studio Cashflow"
	tagline.text = _t(
		"一人接小单，回款再扩招 —— 休闲养成你的软件工作室。",
		"Solo small jobs, cash in, then hire — a cozy studio life sim."
	)
	btn_start_full.text = _t("开始经营（18 周）", "Start (18 weeks)")
	btn_start_demo.text = _t("试玩 DEMO（9 周）", "Play DEMO (9 weeks)")
	btn_title_lang.text = _t("Language / 语言", "中文 / English")
	_style_title_copy_contrast()
	if OS.has_feature("demo"):
		btn_start_full.visible = false
		btn_start_demo.text = _t("开始试玩（9 周）", "Start DEMO (9 weeks)")


func _start_from_title(demo: bool) -> void:
	force_demo_start = demo
	in_title = false
	title_screen.visible = false
	end_screen.visible = false
	unlocked_achievements.clear()
	refused_friday = false
	got_payment = false
	accepted_any = false
	selected_staff_id = ""
	_side_tab_auto = true
	_clear_leads_badge()
	log_box.clear()
	_load_and_start()
	_set_side_tab("leads", false)
	_collapse_side_panel()
	coach_step = 0
	_night_phase_toasted = false
	_last_office_phase = 1
	_show_opening_intro()


func _reset_run_flags() -> void:
	unlocked_achievements.clear()
	refused_friday = false
	got_payment = false
	accepted_any = false
	selected_staff_id = ""
	_idle_still.clear()
	_wander_move.clear()
	_work_fx_cd.clear()
	_train_glow_until.clear()


func _load_and_start() -> void:
	var projects: Array = _read_json("res://data/projects.json").get("projects", [])
	var events: Array = _read_json("res://data/events.json").get("events", [])
	var staff_data: Dictionary = _read_json("res://data/staff.json")
	var tech_data: Dictionary = _read_json("res://data/tech.json")
	var demo := _detect_demo()
	last_was_demo = demo
	selected_staff_id = ""
	_idle_still.clear()
	_wander_move.clear()
	_work_fx_cd.clear()
	_train_glow_until.clear()
	state.setup(projects, events, staff_data, demo, tech_data)
	if demo:
		_on_message("DEMO：先当你自己，接小单全栈干完。回款后再招人。")
	else:
		_on_message("你是老板兼全栈。先接小业务 → 交付回款 → 再招团队做大项目。")
	_refresh()
	_refresh_speed_buttons()


func _show_opening_intro() -> void:
	## Modal gag: founder archetype + where seed cash came from — reuses EventPanel.
	if state == null:
		return
	var story: Dictionary = state.opening_fund_story()
	if story.is_empty():
		return
	_opening_intro_active = true
	var cash := int(state.cash)
	var origin: Dictionary = state.boss_origin_def()
	var blurb := str(origin.get("blurb_zh" if lang_zh else "blurb_en", ""))
	var fund := (str(story["zh"]) if lang_zh else str(story["en"])) % cash
	var body := blurb + "\n\n" + fund if blurb != "" else fund
	_on_message(body)
	_apply_opening_intro_ui()
	state.clock_paused = true
	_refresh_boost_buttons()
	_refresh_speed_buttons()


func _apply_opening_intro_ui() -> void:
	if not _opening_intro_active or state == null:
		return
	var story: Dictionary = state.opening_fund_story()
	if story.is_empty():
		return
	var cash := int(state.cash)
	var origin_name: String = state.boss_origin_label(lang_zh)
	var origin: Dictionary = state.boss_origin_def()
	var blurb := str(origin.get("blurb_zh" if lang_zh else "blurb_en", ""))
	var fund := (str(story["zh"]) if lang_zh else str(story["en"])) % cash
	bailout_panel.visible = false
	ach_panel.visible = false
	train_pick.visible = false
	event_panel.visible = true
	_set_modal_dim(true)
	event_title.text = _t("工作室开张了 · %s" % origin_name, "Studio Opening · %s" % origin_name)
	event_body.text = blurb + "\n\n" + fund if blurb != "" else fund
	client_portrait.visible = false
	var art_node := event_panel.find_child("EventArt", true, false) as TextureRect
	if art_node:
		art_node.texture = _load_tex("res://assets/events/ev_payment.png")
		art_node.visible = true
	_polish_event_art_node()
	for c in event_choices.get_children():
		c.queue_free()
	var go := Button.new()
	go.custom_minimum_size = Vector2(0, 44)
	go.text = _t("先干活再说", "Time to hustle")
	_style_modal_choice_button(go, "ok")
	go.pressed.connect(_dismiss_opening_intro)
	event_choices.add_child(go)


func _dismiss_opening_intro() -> void:
	_opening_intro_active = false
	event_panel.visible = false
	## Close intro dim; reopen if a blocking modal follows immediately.
	_set_modal_dim(false)
	if state and state.has_pending_event():
		_set_modal_dim(true)
	elif state and state.pending_bailout:
		_set_modal_dim(true)
	elif state:
		state.clock_paused = false
	_begin_coach()
	_refresh_boost_buttons()
	_refresh_speed_buttons()
	_refresh()


func _detect_demo() -> bool:
	if force_demo_start:
		return true
	if OS.has_feature("demo"):
		return true
	if "--demo" in OS.get_cmdline_user_args():
		return true
	if ProjectSettings.has_setting("game/demo_mode") and bool(ProjectSettings.get_setting("game/demo_mode")):
		return true
	return false


func _read_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("Missing %s" % path)
		return {}
	var data = JSON.parse_string(f.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data


func _toggle_lang() -> void:
	lang_zh = not lang_zh
	lang_btn.text = "EN" if lang_zh else "中文"
	ach_btn.text = "%d" % unlocked_achievements.size()
	ach_btn.tooltip_text = _t("成就", "Achievements")
	for b in micro_row.get_children():
		if b.has_meta("zh"):
			b.text = b.get_meta("zh") if lang_zh else b.get_meta("en")
		if b.has_meta("tip_zh"):
			b.tooltip_text = b.get_meta("tip_zh") if lang_zh else b.get_meta("tip_en")
	_refresh_boost_buttons()
	if ach_panel.visible:
		_rebuild_achievements()
	if in_title:
		_refresh_title_copy()
	else:
		_refresh_side_tab_labels()
		_refresh()
		if _opening_intro_active:
			_apply_opening_intro_ui()


func _t(zh: String, en: String) -> String:
	return zh if lang_zh else en


func _on_message(text: String) -> void:
	log_box.append_text(text + "\n")
	if "接单：" in text or "Accept" in text:
		accepted_any = true
	if "回款" in text or "payment" in text.to_lower() or "Cash in" in text:
		got_payment = true


func _unlock(id: String, zh: String, en: String) -> void:
	if unlocked_achievements.has(id):
		return
	unlocked_achievements[id] = true
	var label := zh if lang_zh else en
	_on_message("🏅 成就：%s" % label)
	if ach_panel.visible:
		_rebuild_achievements()
	ach_btn.text = "%d" % unlocked_achievements.size()
	ach_btn.tooltip_text = _t("成就", "Achievements")


func _check_achievements() -> void:
	if state == null:
		return
	if accepted_any:
		_unlock("first_deal", "接第一单", "First Deal")
	if int(state.turn) >= 4:
		_unlock("survive4", "活过第 4 回合", "Survive Turn 4")
	if got_payment:
		_unlock("first_pay", "第一次回款", "First Payment")
	if refused_friday:
		_unlock("no_friday", "拒绝周五上线", "No Friday Ship")
	if state.staff.size() >= 6:
		_unlock("hire6", "招满 6 人", "Team of Six")
	for a in state.active:
		var tags: Array = a["raw"].get("tags", [])
		if "大屏" in tags or "可视化" in tags:
			_unlock("big_screen", "交付大屏项目", "Big Screen Delivery")
			break
	if int(state.phase) >= 2:
		_unlock("ai_glitch", "AI 浪潮来袭", "AI Wave")
	if int(state.turn) > int(state.max_turns) and int(state.cash) > 0:
		_unlock("no_bankrupt", "18 回合不破产", "No Bankruptcy")


func _on_event(event: Dictionary, project_id: String) -> void:
	if not state._event_is_valid(event):
		# Hollow event (legacy clear-on-shared-dict bug) — skip without softlock.
		push_warning("Skipped invalid event for project %s" % project_id)
		event_panel.visible = false
		_set_modal_dim(false)
		state.discard_pending_event()
		return
	event_panel.visible = true
	_set_modal_dim(true)
	state.clock_paused = true
	_refresh_boost_buttons()
	_refresh_speed_buttons()
	event_title.text = str(event.get("title" if lang_zh else "title_en", event.get("title", "")))
	var body: String = str(event.get("body" if lang_zh else "body_en", event.get("body", "")))
	if body.length() > 320:
		body = body.substr(0, 318) + "…"
	event_body.text = body
	var art_id := str(event.get("id", ""))
	var art_path := str(EVENT_TEX.get(art_id, "res://assets/events/ev_change.png"))
	var art_node := event_panel.find_child("EventArt", true, false) as TextureRect
	if art_node:
		art_node.texture = _load_tex(art_path)
	_polish_event_art_node()
	var a: Dictionary = {}
	if state.has_method("_find_active"):
		a = state._find_active(project_id)
	if a.is_empty():
		for ap in state.active:
			if ap["id"] == project_id:
				a = ap
				break
	if not a.is_empty():
		client_portrait.texture = _load_tex(_client_path(a["raw"]))
		client_portrait.visible = true
	else:
		client_portrait.visible = false
	for c in event_choices.get_children():
		c.queue_free()
	var added := 0
	for key in ["choice_a", "choice_b", "choice_c"]:
		if not event.has(key):
			continue
		var choice: Dictionary = event[key]
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 56)
		var label := str(choice.get("label" if lang_zh else "label_en", choice.get("label", key)))
		var blurb := _choice_effect_blurb(choice.get("effects", {}))
		b.text = label if blurb == "" else "%s\n%s" % [label, blurb]
		## First option = primary amber; others warn/danger accents.
		var accent := "primary" if key == "choice_a" else ("warn" if key == "choice_b" else "danger")
		_style_modal_choice_button(b, accent)
		b.pressed.connect(_choose_event.bind(key))
		event_choices.add_child(b)
		added += 1
	if added == 0:
		var skip := Button.new()
		skip.text = _t("继续", "Continue")
		skip.custom_minimum_size = Vector2(0, 44)
		_style_modal_choice_button(skip, "ok")
		skip.pressed.connect(func ():
			event_panel.visible = false
			_set_modal_dim(false)
			state.discard_pending_event()
			_refresh_boost_buttons()
			_refresh_speed_buttons()
		)
		event_choices.add_child(skip)


func _polish_event_art_node() -> void:
	var art_node := event_panel.find_child("EventArt", true, false) as TextureRect if event_panel else null
	if art_node == null:
		return
	art_node.custom_minimum_size = Vector2(120, 84)
	art_node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art_node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art_node.visible = art_node.texture != null
	if client_portrait:
		client_portrait.custom_minimum_size = Vector2(64, 64)
		client_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _set_modal_dim(on: bool) -> void:
	## Shared dim for blocking overlays (event / intro / bailout / end).
	var dim := find_child("Dim", false, false) as ColorRect
	if dim == null:
		return
	dim.color = Color(0.04, 0.05, 0.07, 0.58) if on else Color(0.08, 0.1, 0.14, 0.28)


func _set_event_dim(on: bool) -> void:
	_set_modal_dim(on)


func _choice_effect_blurb(effects: Dictionary) -> String:
	if effects.is_empty():
		return ""
	var bits: PackedStringArray = []
	if effects.has("cash"):
		bits.append("%+dk" % int(effects["cash"]))
	if effects.has("reputation"):
		bits.append(_t("口碑%+d" % int(effects["reputation"]), "rep%+d" % int(effects["reputation"])))
	if effects.has("duration_delta"):
		var d := int(effects["duration_delta"])
		if d != 0:
			bits.append(_t("工期%+d周" % d, "dur%+dw" % d))
	if effects.has("quality_risk"):
		bits.append(_t("风险%+d" % int(effects["quality_risk"]), "risk%+d" % int(effects["quality_risk"])))
	if float(effects.get("ghost_chance", 0.0)) > 0.0:
		bits.append(_t("或跑路", "may ghost"))
	if float(effects.get("resign_chance", 0.0)) > 0.0:
		bits.append(_t("或离职", "may quit"))
	if float(effects.get("delay_chance", 0.0)) > 0.0:
		bits.append(_t("或延期", "may slip"))
	if bits.is_empty():
		return ""
	return " · ".join(bits)


func _choose_event(key: String) -> void:
	if state.has_pending_event() and str(state.pending_event.get("id", "")) == "E02" and key == "choice_b":
		refused_friday = true
	event_panel.visible = false
	_set_modal_dim(false)
	state.resolve_event_choice(key)
	_refresh_boost_buttons()
	_refresh_speed_buttons()


func _on_game_over(won: bool, reason: String) -> void:
	state.clock_paused = true
	state.time_scale = 0.0
	_refresh_boost_buttons()
	if won or int(state.cash) > 0:
		_unlock("no_bankrupt", "18 周不破产" if not state.is_demo else "DEMO 活过收官", "No Bankruptcy")
	_on_message(("胜利：" if won else "失败：") + reason)
	_show_end_screen(won, reason)


func _show_end_screen(won: bool, reason: String) -> void:
	end_screen.visible = true
	_set_modal_dim(true)
	var is_demo := bool(state.is_demo)
	if won:
		end_title.text = _t("撑过了回款窗口", "You made it past payday") if is_demo else _t("经营收官 · 未破产", "Season clear · Still solvent")
		end_title.add_theme_color_override("font_color", Color(0.55, 0.92, 0.7))
	else:
		end_title.text = _t("资金链断了", "Cashflow collapsed")
		end_title.add_theme_color_override("font_color", Color(0.95, 0.55, 0.5))
	var tip := ""
	if is_demo:
		tip = _t(
			"\n\n完整版会有更多甲方、夜景与 AI 冲击。欢迎加入愿望单。",
			"\n\nFull game: more clients, night shift, AI. Wishlist appreciated."
		)
	end_body.text = reason + tip
	end_stats.text = _t(
		"第 %d 周 · 现金 %dk · 口碑 %d · 成就 %d" % [state.turn, state.cash, state.reputation, unlocked_achievements.size()],
		"Week %d · Cash %dk · Rep %d · Ach %d" % [state.turn, state.cash, state.reputation, unlocked_achievements.size()]
	)
	btn_again.text = _t("再玩一局", "Play Again")
	btn_to_title.text = _t("回标题", "Title")
	btn_wishlist.text = _t("愿望单", "Wishlist")
	btn_wishlist.visible = is_demo or not won


func _on_end_again() -> void:
	end_screen.visible = false
	_set_modal_dim(false)
	_reset_run_flags()
	log_box.clear()
	force_demo_start = last_was_demo
	_load_and_start()
	_show_opening_intro()


func _on_end_to_title() -> void:
	end_screen.visible = false
	_set_modal_dim(false)
	_reset_run_flags()
	log_box.clear()
	force_demo_start = false
	_opening_intro_active = false
	_show_title_screen()


func _make_icon(path: String, size: int = 32) -> TextureRect:
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(size, size)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.texture = _load_tex(path)
	return tr


func _refresh() -> void:
	_refresh_hud_metrics()
	if ach_btn:
		ach_btn.icon = _ui_icon("ach", 16)
		ach_btn.expand_icon = true
		ach_btn.add_theme_constant_override("icon_max_width", 16)
		ach_btn.text = "%d" % unlocked_achievements.size()
		ach_btn.tooltip_text = _t("成就", "Achievements")
		ach_btn.add_theme_font_size_override("font_size", FS_BTN)
	if ach_close:
		ach_close.text = "✕"
		ach_close.tooltip_text = _t("关闭", "Close")
	var side_close := side_panel.get_node_or_null("SideRoot/SideHeader/SideClose") as Button if side_panel else null
	if side_close:
		side_close.tooltip_text = _t("关闭面板", "Close panel")
	if _hint_urgent:
		pass
	elif selected_staff_id == "":
		var coach := _coach_hint_text()
		if coach != "":
			hint.text = coach
			hint.modulate = Color(0.55, 0.95, 0.75)
		elif coach_step >= 4 and state.has_anyone_working():
			hint.text = _t("点页签可收面板", "Retap tab to collapse")
			hint.modulate = Color(0.75, 0.8, 0.85)
		elif state.has_anyone_working():
			hint.text = _t("点员工改派 · 拖可摆位", "Reassign · drag to place")
			hint.modulate = Color(0.92, 0.78, 0.45)
		else:
			hint.text = _t("开页签 · 点员工派活", "Open tab · assign staff")
			hint.modulate = Color(0.92, 0.78, 0.45)
	else:
		var coach2 := _coach_hint_text()
		if coach2 != "":
			hint.text = coach2
		elif _assign_ui_mode() == "sidebar":
			hint.text = _t("停表 · 点侧栏项目 · Esc", "Held · sidebar job · Esc")
		else:
			hint.text = _t("停表 · 点派活区 · Esc", "Held · assign bar · Esc")
		hint.modulate = Color(0.45, 0.95, 0.7)
	_advance_coach_when_working()
	_rebuild_offers()
	_rebuild_projects()
	_rebuild_hires()
	_rebuild_tech()
	_rebuild_office_desks()
	_rebuild_office_decor()
	_rebuild_board()
	_rebuild_props()
	_rebuild_office_drop_tray()
	_rebuild_staff_card()
	_update_week_bar()
	_update_phase_banner()
	_refresh_boost_buttons()
	_refresh_speed_buttons()
	_maybe_auto_side_tab()
	_refresh_side_tab_labels()
	_apply_quiet_hud()


func _update_week_bar() -> void:
	if week_bar and state:
		week_bar.value = float(state.week_t)
		week_bar.tooltip_text = _t("本周进度", "Week progress")


func _update_progress_bars_live() -> void:
	var bars: Array = []
	_collect_progress_bars(projects_box, bars)
	for bar in bars:
		var pb := bar as ProgressBar
		if pb == null:
			continue
		var pid := str(pb.get_meta("pid", ""))
		var kind := str(pb.get_meta("kind", "dev"))
		for a in state.active:
			if str(a["id"]) != pid:
				continue
			var target := pb.value
			match kind:
				"dev":
					target = float(a["progress_dev"])
				"design":
					target = float(a["progress_design"])
				"qa":
					target = float(a["progress_qa"])
			pb.value = clampf(target, 0.0, pb.max_value)
			var parent := pb.get_parent()
			if parent != null and parent.get_child_count() >= 3:
				var num := parent.get_child(2)
				if num is Label:
					(num as Label).text = "%.0f/%.0f" % [pb.value, pb.max_value]
			break


func _collect_progress_bars(node: Node, out: Array) -> void:
	if node is ProgressBar and node.has_meta("pid"):
		out.append(node)
	for c in node.get_children():
		_collect_progress_bars(c, out)


func _clear(box: VBoxContainer) -> void:
	for c in box.get_children():
		c.queue_free()


func _client_path(p: Dictionary) -> String:
	var key := str(p.get("client_type", ""))
	if CLIENT_TEX.has(key):
		return CLIENT_TEX[key]
	var key_en := str(p.get("client_type_en", ""))
	if CLIENT_TEX.has(key_en):
		return CLIENT_TEX[key_en]
	return "res://assets/clients/cl_traditional.png"


func _staff_tex_path(s: Dictionary, frame: int = 0) -> String:
	var sprite := str(s.get("sprite", ""))
	var bald: bool = bool(s.get("bald", false))
	if sprite == "":
		var role_path := str(ROLE_TEX.get(str(s["role"]), "res://assets/chars/ch_dev_f0.png"))
		sprite = role_path.get_file().get_basename()
	if sprite.ends_with("_f0") or sprite.ends_with("_f1"):
		var base := sprite.substr(0, sprite.length() - 3)
		var fr := clampi(frame, 0, 1)
		if bald:
			var bald_path := "res://assets/chars/%s_bald_f%d.png" % [base, fr]
			if ResourceLoader.exists(bald_path):
				return bald_path
		return "res://assets/chars/%s_f%d.png" % [base, fr]
	if bald:
		var bp := "res://assets/chars/%s_bald.png" % sprite
		if ResourceLoader.exists(bp):
			return bp
	return "res://assets/chars/%s.png" % sprite


func _staff_back_tex_path(s: Dictionary, frame: int) -> String:
	## Map front sprite basename → authored back frame (P2).
	var front := _staff_tex_path(s, frame)
	var base := front.get_file().get_basename()
	## ch_dev_f0 → ch_dev_back_f0; ch_dev_bald_f0 → ch_dev_bald_back_f0
	## ch_dev_alt_purple → ch_dev_alt_purple_back_f0
	var back := ""
	if base.ends_with("_f0") or base.ends_with("_f1"):
		var stem := base.substr(0, base.length() - 3)
		var fr := base.substr(base.length() - 1, 1)
		back = "res://assets/chars/%s_back_f%s.png" % [stem, fr]
	else:
		back = "res://assets/chars/%s_back_f%d.png" % [base, clampi(frame, 0, 1)]
	if ResourceLoader.exists(back) or FileAccess.file_exists(ProjectSettings.globalize_path(back)):
		return back
	return ""


func _staff_desk_texture(s: Dictionary, frame: int, facing_away: bool) -> Texture2D:
	var path := _staff_tex_path(s, frame)
	var front := _load_tex(path)
	if front == null or not facing_away:
		return front
	var back_path := _staff_back_tex_path(s, frame)
	if back_path != "":
		var authored := _load_tex(back_path)
		if authored != null:
			return authored
	var key := "%s|back" % path
	if _back_tex_cache.has(key):
		return _back_tex_cache[key]
	## Prefer raw PNG — imported CompressedTexture2D often cannot decompress via get_image().
	var img: Image = null
	var abs_path := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_path):
		img = Image.load_from_file(abs_path)
	if img == null:
		var src: Image = front.get_image()
		if src != null:
			img = src.duplicate()
	if img == null:
		return front
	img.convert(Image.FORMAT_RGBA8)
	var w: int = img.get_width()
	var h: int = img.get_height()
	if w < 8 or h < 12:
		return front
	## Sample hair from the top cap, then paint over the face so the sprite reads as back-of-head.
	var hair: Color = img.get_pixel(clampi(int(w * 0.5), 0, w - 1), mini(2, h - 1))
	if hair.a < 0.4:
		hair = img.get_pixel(clampi(int(w * 0.5), 0, w - 1), mini(3, h - 1))
	var face_y0: int = maxi(2, int(h * 0.12))
	var face_y1: int = mini(h - 1, int(h * 0.38))
	var face_x0: int = maxi(1, int(w * 0.25))
	var face_x1: int = mini(w - 2, int(w * 0.75))
	for y in range(face_y0, face_y1 + 1):
		for x in range(face_x0, face_x1 + 1):
			var p: Color = img.get_pixel(x, y)
			if p.a < 0.35:
				continue
			var is_skin: bool = p.r > 0.55 and p.g > 0.35 and p.b > 0.25 and p.r > p.b
			var is_eye: bool = p.r < 0.25 and p.g < 0.25 and p.b < 0.25
			var is_paper: bool = p.r > 0.85 and p.g > 0.85 and p.b > 0.8
			if is_skin or is_eye or is_paper:
				img.set_pixel(x, y, hair)
	var out: ImageTexture = ImageTexture.create_from_image(img)
	_back_tex_cache[key] = out
	return out


func _rebuild_offers() -> void:
	_clear(offers_box)
	var title := Label.new()
	title.text = _t("线索板（跨周挂着）", "Lead board (carries over)")
	offers_box.add_child(title)
	if state._has_role("sales"):
		var tip := Label.new()
		if state.can_sales_auto_accept():
			tip.text = _t(
				"商务在岗：每周可能多拓线索；也可能主动谈下单",
				"Sales on staff: may scout extra leads; may auto-close"
			)
			tip.add_theme_color_override("font_color", Color(0.75, 0.88, 0.7))
		else:
			tip.text = _t(
				"商务在岗：每周可能多拓线索；主动接单需科研「商务线索作战手册」",
				"Sales on staff: may scout extra leads; auto-close needs Sales Lead Playbook"
			)
			tip.add_theme_color_override("font_color", Color(0.75, 0.7, 0.55))
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.add_theme_font_size_override("font_size", 11)
		offers_box.add_child(tip)
	var offers: Array = state.current_offers()
	if offers.is_empty():
		var empty := Label.new()
		empty.text = _t("暂无软件单", "No software leads")
		empty.add_theme_font_size_override("font_size", 12)
		offers_box.add_child(empty)
	for p in offers:
		var row := HBoxContainer.new()
		row.add_child(_make_icon(_client_path(p), 36))
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name: String = str(p["name"] if lang_zh else p.get("name_en", p["name"]))
		var hang := int(p.get("_weeks_left", 1))
		var is_grey := bool(p.get("_grey", false) or p.get("grey", false))
		if is_grey:
			var seal_pct := int(round(float(p.get("_seal_risk", p.get("seal_risk", 0.25))) * 100.0))
			lbl.text = "%s\n%dk / %d周 · %s单 · 建议%d人\n%s\n⚠ %s" % [
				name,
				int(p["pay_amount"]),
				int(p["duration"]),
				state.project_size_label(p, lang_zh),
				state.project_suggested_crew(p),
				_t("还挂 %d 周" % hang, "%d wk left" % hang),
				_t("灰产·查封风险约%d%%" % seal_pct, "Grey · ~%d%% raid risk" % seal_pct),
			]
			lbl.add_theme_color_override("font_color", Color(1.0, 0.72, 0.45))
		else:
			var cat := str(p.get("category", ""))
			var cat_mark := ""
			if cat == "big_data":
				cat_mark = _t(" · 大数据", " · Big data")
			elif cat == "algorithm":
				cat_mark = _t(" · 算法", " · Algorithm")
			lbl.text = "%s%s\n%dk / %d周 · %s单 · 建议%d人 · %s" % [
				name,
				cat_mark,
				int(p["pay_amount"]),
				int(p["duration"]),
				state.project_size_label(p, lang_zh),
				state.project_suggested_crew(p),
				_t("还挂 %d 周" % hang, "%d wk left" % hang),
			]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(lbl)
		var acc := Button.new()
		acc.text = _t("接", "OK")
		_style_compact_action_button(acc, "accept", Vector2(52, 36))
		if is_grey:
			acc.text = _t("赌", "Risk")
			acc.modulate = Color(1.15, 0.85, 0.55)
			acc.tooltip_text = _t("灰产风险单", "Grey / risky lead")
		acc.pressed.connect(func ():
			if state.accept_project(p["id"]):
				_advance_coach_after_accept()
				_set_side_tab("projects", true)
		)
		row.add_child(acc)
		var rej := Button.new()
		rej.text = _t("拒", "No")
		_style_compact_action_button(rej, "reject", Vector2(52, 36))
		rej.pressed.connect(func (): state.reject_project(p["id"]))
		row.add_child(rej)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _texture_panel_style("res://assets/ui/card_bg.png", Vector4(8, 8, 6, 6)))
		card.add_child(row)
		offers_box.add_child(card)
	_rebuild_side_gigs()


func _rebuild_side_gigs() -> void:
	var gigs: Array = state.list_side_gigs()
	var active_n: int = state.active_gigs.size()
	if gigs.is_empty() and active_n == 0:
		return
	var sep := Label.new()
	sep.text = _t("—— 零工养活公司 ——", "—— Side gigs ——")
	sep.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sep.add_theme_color_override("font_color", Color(0.95, 0.78, 0.45))
	sep.add_theme_font_size_override("font_size", 13)
	offers_box.add_child(sep)
	if active_n > 0:
		for g in state.active_gigs:
			var running := Label.new()
			running.text = _t(
				"进行中：%s（周末结算）" % g.get("label", ""),
				"Running: %s (pays weekend)" % g.get("label", "")
			)
			running.add_theme_font_size_override("font_size", 12)
			running.add_theme_color_override("font_color", Color(0.55, 0.9, 0.7))
			offers_box.add_child(running)
	if gigs.is_empty():
		return
	var tip := Label.new()
	tip.text = _t("没有软件单时，只能老板亲自跑零工续命。", "No software work? Only the boss can gig.")
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.add_theme_font_size_override("font_size", 11)
	tip.add_theme_color_override("font_color", Color(0.75, 0.78, 0.7))
	offers_box.add_child(tip)
	var boss_ok := false
	for st in state.staff:
		if (str(st.get("role", "")) == "boss" or str(st.get("id", "")) == "S00") and str(st.get("assigned", "")) == "" and int(st.get("energy", 0)) > 0:
			boss_ok = true
			break
	for g in gigs:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var gname: String = str(g["zh"] if lang_zh else g.get("en", g["zh"]))
		var blurb: String = str(g["blurb_zh"] if lang_zh else g.get("blurb_en", ""))
		lbl.text = "%s\n+%dk / 周 · 精力-%d\n%s" % [gname, int(g["pay"]), int(g["energy"]), blurb]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(lbl)
		var go := Button.new()
		go.text = _t("老板干", "Boss go")
		_style_compact_action_button(go, "", Vector2(76, 36))
		go.disabled = not boss_ok
		var gid := str(g["id"])
		go.pressed.connect(func (): state.start_side_gig(gid, "S00"))
		row.add_child(go)
		offers_box.add_child(row)


func _rebuild_tech() -> void:
	if tech_box == null or state == null:
		return
	_clear(tech_box)
	tech_box.add_theme_constant_override("separation", 8)

	# Compact header: title + cert pips
	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 8)
	var head := Label.new()
	head.text = _t("科技树", "Tech tree")
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_theme_font_size_override("font_size", 15)
	head.add_theme_color_override("font_color", Color(0.95, 0.88, 0.55))
	head_row.add_child(head)
	var cert_wrap := HBoxContainer.new()
	cert_wrap.add_theme_constant_override("separation", 4)
	var cert_lbl := Label.new()
	cert_lbl.text = _t("资质", "Cert")
	cert_lbl.add_theme_font_size_override("font_size", 11)
	cert_lbl.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
	cert_wrap.add_child(cert_lbl)
	for i in range(3):
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(12, 12)
		pip.color = Color(0.95, 0.78, 0.35) if i < int(state.cert_level) else Color(0.28, 0.3, 0.34)
		cert_wrap.add_child(pip)
	head_row.add_child(cert_wrap)
	tech_box.add_child(head_row)

	# Unlock chips (short labels, not raw ids)
	var tag_keys: Array = state.unlocked_tags.keys()
	if not tag_keys.is_empty():
		var chip_row := HFlowContainer.new()
		chip_row.add_theme_constant_override("h_separation", 4)
		chip_row.add_theme_constant_override("v_separation", 4)
		for k in tag_keys:
			chip_row.add_child(_tech_chip(_unlock_tag_label(str(k)), Color(0.22, 0.38, 0.32), Color(0.65, 0.92, 0.78)))
		tech_box.add_child(chip_row)

	var nodes: Array = state.list_tech_nodes()
	if nodes.is_empty():
		var empty := Label.new()
		empty.text = _t("（科技树数据未加载）", "(tech data missing)")
		tech_box.add_child(empty)
		return

	var last_tier := -1
	var tier_box: VBoxContainer = null
	for n in nodes:
		var tier := int(n.get("tier", 1))
		if tier != last_tier:
			last_tier = tier
			var tier_head := Label.new()
			tier_head.text = _t("第 %d 层" % tier, "Tier %d" % tier)
			tier_head.add_theme_font_size_override("font_size", 11)
			tier_head.add_theme_color_override("font_color", Color(0.78, 0.68, 0.5))
			tech_box.add_child(tier_head)
			tier_box = VBoxContainer.new()
			tier_box.add_theme_constant_override("separation", 6)
			tech_box.add_child(tier_box)
		if tier_box == null:
			continue
		tier_box.add_child(_make_tech_card(n))


func _unlock_tag_label(tag: String) -> String:
	match tag:
		"norms":
			return _t("一键派活", "Auto-assign")
		"sales_ops":
			return _t("商务接单", "Sales close")
		"components":
			return _t("组件库", "Components")
		"qa_auto":
			return _t("自动测试", "QA auto")
		"big_data":
			return _t("大数据", "Big data")
		"algorithm":
			return _t("算法", "Algorithm")
		"certified":
			return _t("软企资质", "Certified")
		_:
			return tag


func _tech_chip(text: String, bg: Color, fg: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	panel.add_theme_stylebox_override("panel", sb)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 10)
	l.add_theme_color_override("font_color", fg)
	panel.add_child(l)
	return panel


func _make_tech_card(n: Dictionary) -> PanelContainer:
	var status := str(n.get("status", "locked"))
	var rewards: Dictionary = n.get("rewards", {})
	var name: String = str(n["name"] if lang_zh else n.get("name_en", n["name"]))
	var blurb: String = str(n["blurb_zh"] if lang_zh else n.get("blurb_en", ""))

	var card := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	match status:
		"done":
			sb.bg_color = Color(0.12, 0.22, 0.16, 1.0)
			sb.border_color = Color(0.4, 0.85, 0.55, 1.0)
		"running":
			sb.bg_color = Color(0.24, 0.2, 0.1, 1.0)
			sb.border_color = Color(0.95, 0.8, 0.35, 1.0)
		"locked":
			sb.bg_color = Color(0.14, 0.15, 0.17, 1.0)
			sb.border_color = Color(0.35, 0.37, 0.4, 1.0)
		_:
			sb.bg_color = Color(0.16, 0.18, 0.22, 1.0)
			sb.border_color = Color(0.55, 0.7, 0.95, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	card.add_theme_stylebox_override("panel", sb)
	card.tooltip_text = blurb

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 4)
	card.add_child(root)

	# Title row: status glyph + name
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 6)
	var badge := Label.new()
	match status:
		"done":
			badge.text = "✓"
			badge.add_theme_color_override("font_color", Color(0.55, 0.95, 0.65))
		"running":
			badge.text = "◎"
			badge.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
		"paused":
			badge.text = "‖"
			badge.add_theme_color_override("font_color", Color(0.85, 0.75, 0.55))
		"locked":
			badge.text = "锁"
			badge.add_theme_color_override("font_color", Color(0.55, 0.58, 0.62))
		_:
			badge.text = "◇"
			badge.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	badge.add_theme_font_size_override("font_size", 14)
	title_row.add_child(badge)
	var title := Label.new()
	title.text = name
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.custom_minimum_size = Vector2(0, 20)
	title.tooltip_text = name
	title.add_theme_font_size_override("font_size", 13)
	match status:
		"locked":
			title.add_theme_color_override("font_color", Color(0.6, 0.62, 0.66))
		"done":
			title.add_theme_color_override("font_color", Color(0.75, 0.95, 0.8))
		_:
			title.add_theme_color_override("font_color", Color(0.95, 0.94, 0.9))
	title_row.add_child(title)
	root.add_child(title_row)

	# Compact stats chips
	var stats := HBoxContainer.new()
	stats.add_theme_constant_override("separation", 4)
	stats.add_child(_tech_chip("%dk" % int(n.get("cost", 0)), Color(0.2, 0.22, 0.28), Color(0.9, 0.85, 0.55)))
	stats.add_child(_tech_chip("%d%s" % [int(n.get("weeks", 1)), _t("周", "w")], Color(0.2, 0.22, 0.28), Color(0.75, 0.85, 0.95)))
	stats.add_child(_tech_chip("%.0f%%" % (float(n.get("risk", 0.2)) * 100.0), Color(0.28, 0.18, 0.16), Color(1.0, 0.7, 0.55)))
	var cert_r := int(rewards.get("cert", 0))
	var rep_r := int(rewards.get("reputation", 0))
	if cert_r > 0:
		stats.add_child(_tech_chip(_t("资质+%d" % cert_r, "C+%d" % cert_r), Color(0.28, 0.24, 0.12), Color(0.95, 0.82, 0.4)))
	if rep_r > 0:
		stats.add_child(_tech_chip(_t("口碑+%d" % rep_r, "R+%d" % rep_r), Color(0.16, 0.26, 0.22), Color(0.65, 0.92, 0.75)))
	var tag := str(rewards.get("unlock_tag", ""))
	if tag != "":
		stats.add_child(_tech_chip(_unlock_tag_label(tag), Color(0.18, 0.22, 0.32), Color(0.7, 0.82, 1.0)))
	root.add_child(stats)

	var req_txt: String = state.rnd_req_summary(n, lang_zh)
	if req_txt != "" and status != "done":
		var req_lbl := Label.new()
		req_lbl.text = req_txt
		req_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
		req_lbl.clip_text = true
		req_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		req_lbl.custom_minimum_size = Vector2(0, 16)
		req_lbl.tooltip_text = req_txt
		req_lbl.add_theme_font_size_override("font_size", 10)
		req_lbl.add_theme_color_override("font_color", Color(0.72, 0.78, 0.88))
		root.add_child(req_lbl)

	# Action row — fixed height so select/deselect never reflows the card.
	var action := HBoxContainer.new()
	action.custom_minimum_size = Vector2(0, 36)
	action.add_theme_constant_override("separation", 6)
	var st := Label.new()
	st.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	st.add_theme_font_size_override("font_size", 11)
	st.autowrap_mode = TextServer.AUTOWRAP_OFF
	st.clip_text = true
	st.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	st.custom_minimum_size = Vector2(80, 28)
	var match_block := false
	var match_reason := ""
	var match_code := ""
	if (status == "available" or status == "paused") and selected_staff_id != "":
		var sel := _find_selected_staff()
		if not sel.is_empty():
			var m: Dictionary = state.rnd_staff_match(n, sel)
			if not bool(m.get("ok", false)):
				match_block = true
				match_reason = str(m.get("reason", ""))
				match_code = str(m.get("code", ""))
			else:
				match_code = "ok"
	match status:
		"done":
			st.text = _t("已完成", "Done")
			st.add_theme_color_override("font_color", Color(0.55, 0.85, 0.65))
		"running":
			st.text = _t("进行中 · 剩 %d 周" % int(n.get("weeks_left", 1)), "Running · %d wk" % int(n.get("weeks_left", 1)))
			st.add_theme_color_override("font_color", Color(0.95, 0.82, 0.4))
		"paused":
			if match_block:
				st.text = _rnd_match_short(match_code)
				st.tooltip_text = match_reason
				st.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45))
			else:
				st.text = _t("已暂停 · 剩 %d 周" % int(n.get("weeks_left", 1)), "Paused · %d wk" % int(n.get("weeks_left", 1)))
				st.add_theme_color_override("font_color", Color(0.9, 0.72, 0.45))
		"locked":
			st.text = _t("需完成前置", "Need prereqs")
			st.add_theme_color_override("font_color", Color(0.55, 0.58, 0.62))
		_:
			if match_block:
				st.text = _rnd_match_short(match_code)
				st.tooltip_text = match_reason
				st.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45))
			elif match_code == "ok":
				st.text = _t("✓ 匹配可派", "✓ Match")
				st.add_theme_color_override("font_color", Color(0.55, 0.95, 0.7))
			else:
				st.text = _t("可派人研发", "Ready to assign")
				st.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
	action.add_child(st)
	if status == "available":
		var go := Button.new()
		go.text = _t("派", "Go")
		_style_compact_action_button(go, "people", Vector2(52, 36))
		go.disabled = match_block
		if match_block:
			go.tooltip_text = match_reason
		else:
			go.tooltip_text = _t("派人研发", "Assign to R&D")
		var nid := str(n.get("id", ""))
		go.pressed.connect(_on_rnd_assign.bind(nid))
		action.add_child(go)
	elif status == "paused":
		var go := Button.new()
		go.text = _t("续", "Go")
		_style_compact_action_button(go, "overtime", Vector2(52, 36))
		go.disabled = match_block
		if match_block:
			go.tooltip_text = match_reason
		else:
			go.tooltip_text = _t("继续研发", "Resume R&D")
		var nid := str(n.get("id", ""))
		go.pressed.connect(_on_rnd_assign.bind(nid))
		action.add_child(go)
	root.add_child(action)
	return card


func _rnd_match_short(code: String) -> String:
	match code:
		"role":
			return _t("✗ 岗位不符", "✗ Role mismatch")
		"level":
			return _t("✗ 等级不够", "✗ Level low")
		"skill":
			return _t("✗ 技能不够", "✗ Skill low")
		"empty":
			return _t("先点员工", "Pick staff first")
		_:
			return _t("✗ 不可派", "✗ Can't assign")


func _find_selected_staff() -> Dictionary:
	if state == null or selected_staff_id == "":
		return {}
	for s in state.staff:
		if str(s.get("id", "")) == selected_staff_id:
			return s
	return {}


func _on_rnd_assign(node_id: String) -> void:
	var sid := selected_staff_id
	if sid == "":
		_on_message(_t("先点办公室里的员工，再点「派人 / 继续」", "Click a staff sprite first, then Assign / Resume"))
		return
	var node: Dictionary = state.find_tech_node(node_id)
	if not node.is_empty():
		var sel := _find_selected_staff()
		var m: Dictionary = state.rnd_staff_match(node, sel)
		if not bool(m.get("ok", false)):
			var reason := str(m.get("reason", _t("人员与研发不匹配", "Staff does not match R&D")))
			_on_message(reason)
			_on_staff_assign_failed(sid, "rnd_mismatch", {"reason": reason})
			return
	if state.start_rnd(node_id, sid):
		selected_staff_id = ""
	else:
		_on_staff_assign_failed(sid, "rnd_busy", {})


func _rebuild_projects() -> void:
	_clear(projects_box)
	var title := Label.new()
	title.text = _t("项目", "Jobs")
	title.add_theme_font_size_override("font_size", FS_TITLE)
	projects_box.add_child(title)
	var auto_btn := Button.new()
	var auto_unlocked: bool = state.can_auto_assign()
	if auto_unlocked:
		auto_btn.text = _t("一键派活", "Auto-assign")
		auto_btn.tooltip_text = _t("空闲员工自动上岗", "Seat idle staff automatically")
	else:
		auto_btn.text = _t("派活·锁", "Auto·lock")
		auto_btn.tooltip_text = _t("需科研「工位规范手册」", "Needs Desk Norms R&D")
	_style_icon_button(auto_btn, "auto")
	auto_btn.custom_minimum_size = Vector2(0, 36)
	auto_btn.pressed.connect(func ():
		selected_staff_id = ""
		state.auto_assign_all()
	)
	var can_auto := false
	for a in state.active:
		if not a.get("awaiting_payment", false):
			can_auto = true
			break
	auto_btn.disabled = (not auto_unlocked) or (not can_auto) or state.has_pending_event() or state.game_ended
	projects_box.add_child(auto_btn)
	## Personal actions (idle / fire) live on the staff info card — not here.
	if state.active.is_empty():
		var empty := Label.new()
		empty.text = _t("（无进行中）", "(none)")
		projects_box.add_child(empty)
		return
	for a in state.active:
		var r: Dictionary = a["raw"]
		var wrap := VBoxContainer.new()
		var row := HBoxContainer.new()
		row.add_child(_make_icon(_client_path(r), 28))
		var name: String = str(r["name"] if lang_zh else r.get("name_en", r["name"]))
		if a.get("awaiting_payment", false):
			var card := PanelContainer.new()
			var csb := StyleBoxFlat.new()
			var grey_wait := bool(r.get("grey", false))
			csb.bg_color = Color(0.22, 0.12, 0.1, 1.0) if grey_wait else Color(0.12, 0.22, 0.18, 1.0)
			csb.border_color = Color(0.95, 0.55, 0.35, 1) if grey_wait else Color(0.45, 0.85, 0.65, 1)
			csb.set_border_width_all(2)
			csb.set_corner_radius_all(6)
			csb.content_margin_left = 8
			csb.content_margin_right = 8
			csb.content_margin_top = 6
			csb.content_margin_bottom = 6
			card.add_theme_stylebox_override("panel", csb)
			var cv := VBoxContainer.new()
			card.add_child(cv)
			var head := HBoxContainer.new()
			head.add_child(_make_icon(_client_path(r), 28))
			var lbl := Label.new()
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.text = name
			lbl.add_theme_color_override("font_color", Color(0.85, 0.98, 0.9))
			head.add_child(lbl)
			cv.add_child(head)
			var st := Label.new()
			var delay := int(a["payment_delay"])
			var pay := int(r["pay_amount"])
			if delay <= 0:
				st.text = _t("✓ 已交付 · 本周回款 %dk" % pay, "✓ Delivered · pay %dk this week" % pay)
			else:
				st.text = _t("✓ 已交付 · 待回款 %dk（还 %d 周）" % [pay, delay], "✓ Delivered · %dk in %d wk" % [pay, delay])
			st.add_theme_font_size_override("font_size", 12)
			st.add_theme_color_override("font_color", Color(0.55, 0.92, 0.7))
			cv.add_child(st)
			var tip := Label.new()
			tip.text = _t("人手已释放 · 可用「催款」加速", "Staff freed · use Chase to speed pay")
			tip.add_theme_font_size_override("font_size", 11)
			tip.add_theme_color_override("font_color", Color(0.7, 0.78, 0.72))
			cv.add_child(tip)
			projects_box.add_child(card)
			continue
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.text = name
		var pid := str(a["id"])
		b.set_meta("desk_drop_pid", pid)
		b.pressed.connect(_on_project_clicked.bind(pid))
		if _assign_ui_mode() == "sidebar":
			b.modulate = Color(1.15, 1.2, 0.75)
		row.add_child(b)
		wrap.add_child(row)
		wrap.add_child(_project_crew_block(pid))
		wrap.add_child(_progress_bar(float(a["progress_dev"]), float(r["req_dev"]), _t("开发", "Dev"), pid, "dev"))
		if int(r["req_design"]) > 0:
			wrap.add_child(_progress_bar(float(a["progress_design"]), float(r["req_design"]), _t("设计", "Design"), pid, "design"))
		if int(r["req_qa"]) > 0:
			wrap.add_child(_progress_bar(float(a["progress_qa"]), float(r["req_qa"]), _t("测试", "QA"), pid, "qa"))
		var meta := Label.new()
		meta.text = _t("剩余%d周 风险%d" % [int(a["turns_left"]), int(a["quality_risk"])], "Left %d risk %d" % [int(a["turns_left"]), int(a["quality_risk"])])
		meta.add_theme_font_size_override("font_size", 12)
		wrap.add_child(meta)
		projects_box.add_child(wrap)


func _project_crew_block(project_id: String) -> Control:
	var wrap := VBoxContainer.new()
	wrap.add_theme_constant_override("separation", 4)
	var head := Label.new()
	head.add_theme_font_size_override("font_size", 11)
	var crew: Array = state.staff_on_project(project_id)
	var a: Dictionary = {}
	for row in state.active:
		if str(row.get("id", "")) == project_id:
			a = row
			break
	var need: int = state.project_suggested_crew(a.get("raw", {}) if not a.is_empty() else {})
	var size_l: String = state.project_size_label(a.get("raw", {}) if not a.is_empty() else {}, lang_zh)
	var on_n: int = crew.size()
	if crew.is_empty():
		head.text = _t("在岗 0/%d · %s单 · 暂无人" % [need, size_l], "Crew 0/%d · %s · none" % [need, size_l])
		head.add_theme_color_override("font_color", Color(0.85, 0.65, 0.45))
		wrap.add_child(head)
		return wrap
	if on_n >= need:
		head.text = _t("在岗 %d/%d · %s单 · 编制已满" % [on_n, need, size_l], "Crew %d/%d · %s · full" % [on_n, need, size_l])
		head.add_theme_color_override("font_color", Color(0.55, 0.88, 0.95))
	else:
		head.text = _t("在岗 %d/%d · %s单 · 人手不足" % [on_n, need, size_l], "Crew %d/%d · %s · short" % [on_n, need, size_l])
		head.add_theme_color_override("font_color", Color(0.95, 0.78, 0.45))
	wrap.add_child(head)
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 4)
	flow.add_theme_constant_override("v_separation", 4)
	for s in crew:
		var nm := str(s["name"] if lang_zh else s.get("name_en", s["name"]))
		var role := _role_label(str(s["role"]), s)
		var chip := _tech_chip(nm, Color(0.18, 0.24, 0.3), Color(0.85, 0.92, 0.98))
		chip.tooltip_text = "%s · %s · %s" % [nm, role, _tier_label(int(s.get("level", 1)))]
		flow.add_child(chip)
	wrap.add_child(flow)
	return wrap


func _progress_bar(cur: float, need: float, label: String, project_id: String = "", kind: String = "dev") -> Control:
	var row := HBoxContainer.new()
	var l := Label.new()
	l.custom_minimum_size = Vector2(36, 0)
	l.text = label
	l.add_theme_font_size_override("font_size", 11)
	row.add_child(l)
	var bar := ProgressBar.new()
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.max_value = maxf(need, 1.0)
	bar.value = clampf(cur, 0.0, bar.max_value)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 14)
	if project_id != "":
		bar.set_meta("pid", project_id)
		bar.set_meta("kind", kind)
	row.add_child(bar)
	var n := Label.new()
	n.text = "%.0f/%.0f" % [cur, need]
	n.add_theme_font_size_override("font_size", 11)
	row.add_child(n)
	return row


func _on_project_clicked(project_id: String) -> void:
	if selected_staff_id == "":
		_on_message(_t("先点办公室里的员工", "Click a staff sprite first"))
		return
	_hint_urgent = false
	var sid := selected_staff_id
	if state.assign_staff(sid, project_id):
		selected_staff_id = ""
	_rebuild_office_drop_tray()
	_rebuild_staff_card()
	_apply_quiet_hud()


func _rebuild_board() -> void:
	for c in board.get_children():
		c.queue_free()
	var t := Label.new()
	t.text = _t("白板", "Board")
	t.add_theme_font_size_override("font_size", 12)
	t.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	t.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
	t.add_theme_constant_override("outline_size", 3)
	board.add_child(t)
	## Progress readout only — assign happens via DropTray or Projects sidebar.
	for a in state.active:
		if a.get("awaiting_payment", false):
			continue
		var r: Dictionary = a["raw"]
		var name: String = str(r["name"] if lang_zh else r.get("name_en", r["name"]))
		var pct := 0.0
		var need := float(r["req_dev"])
		if need > 0.0:
			pct = clampf(float(a["progress_dev"]) / need, 0.0, 1.0)
		var crew_n: int = state.staff_on_project(str(a["id"])).size()
		var line := Label.new()
		line.text = "%s  %d%% · %d" % [
			name.substr(0, mini(8, name.length())),
			int(pct * 100),
			crew_n,
		]
		line.add_theme_font_size_override("font_size", 12)
		line.add_theme_color_override("font_color", Color(0.9, 0.95, 0.7))
		line.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
		line.add_theme_constant_override("outline_size", 3)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		board.add_child(line)
	var await_n := 0
	for a2 in state.active:
		if a2.get("awaiting_payment", false):
			await_n += 1
	if await_n > 0:
		var foot := Label.new()
		foot.text = _t("另有 %d 单待回款" % await_n, "%d awaiting pay" % await_n)
		foot.add_theme_font_size_override("font_size", 10)
		foot.add_theme_color_override("font_color", Color(0.55, 0.9, 0.7))
		foot.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
		foot.add_theme_constant_override("outline_size", 2)
		board.add_child(foot)


func _rebuild_office_drop_tray() -> void:
	if office_stage == null:
		return
	if _office_drop_tray == null:
		_office_drop_tray = PanelContainer.new()
		_office_drop_tray.name = "OfficeDropTray"
		_office_drop_tray.z_index = 50
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.1, 0.14, 0.92)
		sb.border_color = Color(0.95, 0.8, 0.4, 1)
		sb.border_width_left = 4
		sb.border_width_top = 1
		sb.border_width_right = 1
		sb.border_width_bottom = 1
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		_office_drop_tray.add_theme_stylebox_override("panel", sb)
		office_stage.add_child(_office_drop_tray)
	while _office_drop_tray.get_child_count() > 0:
		var old: Node = _office_drop_tray.get_child(0)
		_office_drop_tray.remove_child(old)
		old.free()
	var show_tray := state != null and not in_title and _assign_ui_mode() == "tray"
	_office_drop_tray.visible = show_tray
	if not show_tray:
		return
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	_office_drop_tray.add_child(root)
	var head := Label.new()
	head.text = _t("派活 · Esc取消", "Assign · Esc")
	head.add_theme_font_size_override("font_size", FS_CAPTION)
	head.add_theme_color_override("font_color", Color(0.95, 0.9, 0.7))
	root.add_child(head)
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 6)
	root.add_child(row)
	var any_job := false
	for a in state.active:
		if a.get("awaiting_payment", false):
			continue
		any_job = true
		var r: Dictionary = a["raw"]
		var nm: String = str(r["name"] if lang_zh else r.get("name_en", r["name"]))
		var b := Button.new()
		b.custom_minimum_size = Vector2(120, 44)
		b.text = nm.substr(0, mini(10, nm.length()))
		b.modulate = Color(1.12, 1.18, 0.8)
		var pid := str(a["id"])
		b.set_meta("desk_drop_pid", pid)
		b.pressed.connect(_on_project_clicked.bind(pid))
		row.add_child(b)
	var idle := Button.new()
	idle.custom_minimum_size = Vector2(88, 40)
	idle.text = _t("摸鱼", "Idle")
	idle.set_meta("desk_drop_idle", true)
	_style_icon_button(idle, "idle")
	idle.pressed.connect(func ():
		if selected_staff_id == "":
			return
		state.assign_staff(selected_staff_id, "")
		selected_staff_id = ""
		_rebuild_office_drop_tray()
		_apply_quiet_hud()
		_refresh_micro_title()
	)
	row.add_child(idle)
	if not any_job:
		var tip := Label.new()
		tip.text = _t("先去线索接一单", "Accept a lead first")
		tip.add_theme_font_size_override("font_size", 11)
		tip.add_theme_color_override("font_color", Color(0.85, 0.7, 0.55))
		root.add_child(tip)
	## Fixed footprint so project count / tip line don't jump the office chrome.
	_office_drop_tray.custom_minimum_size = Vector2(480, 118)
	_office_drop_tray.clip_contents = true
	_office_drop_tray.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_office_drop_tray.offset_left = -240
	_office_drop_tray.offset_right = 240
	_office_drop_tray.offset_top = -214
	_office_drop_tray.offset_bottom = -96


func _staff_status_line(s: Dictionary) -> String:
	var gig_l: String = state.staff_gig_label(str(s["id"]))
	var rnd_l: String = state.staff_rnd_label(str(s["id"]))
	var asg := str(s.get("assigned", ""))
	if rnd_l != "":
		return _t("研发 · %s" % rnd_l, "R&D · %s" % rnd_l)
	if gig_l != "":
		return gig_l
	if asg != "" and not asg.begins_with("gig:") and not asg.begins_with("rnd:"):
		for a in state.active:
			if str(a.get("id", "")) == asg:
				var r: Dictionary = a.get("raw", {})
				var nm: String = str(r["name"] if lang_zh else r.get("name_en", r.get("name", asg)))
				return _t("赶工 · %s" % nm, "Busy · %s" % nm)
		return _t("赶工", "Busy")
	return _t("摸鱼 / 空闲", "Idle")


func _rebuild_staff_card() -> void:
	if office_stage == null:
		return
	if _staff_card == null:
		_staff_card = PanelContainer.new()
		_staff_card.name = "StaffInfoCard"
		_staff_card.z_index = 55
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.09, 0.11, 0.15, 0.94)
		sb.border_color = Color(0.55, 0.78, 0.95, 1)
		sb.border_width_left = 4
		sb.border_width_top = 1
		sb.border_width_right = 1
		sb.border_width_bottom = 1
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		_staff_card.add_theme_stylebox_override("panel", sb)
		office_stage.add_child(_staff_card)
	while _staff_card.get_child_count() > 0:
		var old: Node = _staff_card.get_child(0)
		_staff_card.remove_child(old)
		old.free()
	var show_card := state != null and not in_title and selected_staff_id != "" and not _desk_drag_active
	_staff_card.visible = show_card
	if not show_card:
		return
	var s := _find_selected_staff()
	if s.is_empty():
		_staff_card.visible = false
		return
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	_staff_card.add_child(root)
	var head_row := HBoxContainer.new()
	head_row.add_theme_constant_override("separation", 4)
	root.add_child(head_row)
	var head := Label.new()
	head.text = _t("员工信息", "Staff card")
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_theme_font_size_override("font_size", 11)
	head.add_theme_color_override("font_color", Color(0.7, 0.85, 0.95))
	head_row.add_child(head)
	var card_close := Button.new()
	card_close.text = "✕"
	card_close.tooltip_text = _t("关闭", "Close")
	card_close.focus_mode = Control.FOCUS_NONE
	_style_ghost_button(card_close, Vector2(32, 28))
	card_close.pressed.connect(func ():
		call_deferred("_clear_staff_selection")
	)
	head_row.add_child(card_close)
	var name_l := Label.new()
	name_l.text = "%s · %s" % [str(s["name"]), _role_label(str(s.get("role", "")), s)]
	name_l.add_theme_font_size_override("font_size", 14)
	name_l.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88))
	name_l.clip_text = true
	name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_l.custom_minimum_size = Vector2(160, 20)
	root.add_child(name_l)
	var meta := Label.new()
	meta.text = _t(
		"精力 %d · %s" % [int(s.get("energy", 0)), _staff_status_line(s)],
		"Energy %d · %s" % [int(s.get("energy", 0)), _staff_status_line(s)]
	)
	meta.add_theme_font_size_override("font_size", 12)
	meta.add_theme_color_override("font_color", Color(0.85, 0.88, 0.8))
	meta.clip_text = true
	meta.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	meta.custom_minimum_size = Vector2(160, 18)
	meta.tooltip_text = meta.text
	root.add_child(meta)
	var tip := Label.new()
	tip.text = _t("派活看项目区", "Assign via jobs")
	tip.add_theme_font_size_override("font_size", FS_CAPTION)
	tip.add_theme_color_override("font_color", Color(0.65, 0.72, 0.78))
	root.add_child(tip)
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 36)
	row.add_theme_constant_override("separation", 6)
	root.add_child(row)
	var idle := Button.new()
	idle.text = _t("摸鱼", "Idle")
	idle.set_meta("desk_drop_idle", true)
	_style_compact_action_button(idle, "idle", Vector2(76, 36))
	var sid := selected_staff_id
	idle.pressed.connect(func ():
		if selected_staff_id == "" or selected_staff_id != sid:
			return
		state.assign_staff(sid, "")
		selected_staff_id = ""
		_refresh()
	)
	row.add_child(idle)
	if state.can_fire_staff(sid):
		var fire_btn := Button.new()
		var sev: int = int(state.severance_for_staff(s))
		if str(s.get("role", "")) == "ai":
			fire_btn.text = _t("注销", "Off")
		else:
			fire_btn.text = _t("裁 −%dk" % sev, "Fire −%dk" % sev)
		_style_compact_action_button(fire_btn, "fire", Vector2(100, 36))
		fire_btn.modulate = Color(1.0, 0.78, 0.72)
		fire_btn.clip_text = true
		fire_btn.pressed.connect(func ():
			if state.fire_staff(sid):
				selected_staff_id = ""
				_refresh()
		)
		row.add_child(fire_btn)
	else:
		var note := Label.new()
		note.custom_minimum_size = Vector2(120, 36)
		note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if str(s.get("role", "")) == "boss" or str(s.get("id", "")) == "S00":
			note.text = _t("不能裁自己", "Can't fire self")
		else:
			note.text = _t("暂不可裁", "Can't lay off")
		note.add_theme_font_size_override("font_size", 11)
		note.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
		note.clip_text = true
		row.add_child(note)
	## Top-right of office — clear of DropTray / desks / center play.
	_staff_card.custom_minimum_size = Vector2(200, 168)
	_staff_card.clip_contents = true
	_staff_card.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_staff_card.offset_left = -212
	_staff_card.offset_right = -10
	_staff_card.offset_top = 10
	_staff_card.offset_bottom = 178


func _rebuild_props() -> void:
	for c in prop_bar.get_children():
		c.queue_free()
	for pid in ["coffee", "dual_monitor", "fish_tank"]:
		var def: Dictionary = state.PROP_DEFS[pid]
		var b := Button.new()
		b.custom_minimum_size = Vector2(96, 40)
		var owned: bool = state.owned_props.has(pid)
		var label := str(def["zh"] if lang_zh else def["en"])
		var effect := str(def["effect_zh"] if lang_zh else def.get("effect_en", ""))
		if owned:
			b.text = "✓"
			b.disabled = true
			b.tooltip_text = "%s\n%s" % [label, effect]
		else:
			b.text = "%dk" % int(def["cost"])
			b.tooltip_text = "%s\n%s" % [label, effect]
			b.pressed.connect(func (): state.buy_prop(pid))
		b.icon = _load_tex(str(PROP_ICONS[pid]))
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 22)
		_style_icon_button(b)
		prop_bar.add_child(b)


## Room décor overlays from owned props (permanent furniture — not one-shot buffs).
func _rebuild_office_decor() -> void:
	if office_decor == null:
		return
	## Free immediately so re-added nodes keep stable names (queue_free leaves ghosts).
	while office_decor.get_child_count() > 0:
		var old: Node = office_decor.get_child(0)
		office_decor.remove_child(old)
		old.free()
	if state == null:
		return
	var sz := office_stage.size
	if sz.x < 10.0:
		sz = Vector2(640, 400)
	## P1 ambient decor — always on (not purchase-gated).
	_add_decor_prop("decor_plant", Vector2(sz.x * 0.02, sz.y * 0.38), Vector2(36, 48), Color(1.0, 1.0, 1.0, 0.95), "_L")
	_add_decor_prop("decor_plant", Vector2(sz.x * 0.78, sz.y * 0.42), Vector2(32, 44), Color(0.95, 1.0, 0.95, 0.9), "_R")
	_add_decor_prop("decor_poster", Vector2(sz.x * 0.42, sz.y * 0.06), Vector2(48, 34), Color(1.0, 0.98, 0.94, 0.92))
	_add_decor_prop("decor_light_strip", Vector2(sz.x * 0.28, sz.y * 0.01), Vector2(72, 12), Color(1.0, 0.95, 0.8, 0.85))
	## Purchased props — near iso desks / edge furniture.
	if state.owned_props.has("dual_monitor"):
		_add_decor_prop("dual_monitor", Vector2(sz.x * 0.74, sz.y * 0.14), Vector2(52, 32), Color(0.98, 0.99, 1.0, 0.88))
	if state.owned_props.has("coffee"):
		_add_decor_prop("coffee", Vector2(sz.x * 0.05, sz.y * 0.46), Vector2(32, 42), Color(1.0, 0.98, 0.94, 0.9))
	if state.owned_props.has("fish_tank"):
		_add_decor_prop("fish_tank", Vector2(sz.x * 0.85, sz.y * 0.48), Vector2(44, 34), Color(0.95, 0.99, 1.0, 0.88))


func _add_decor_prop(pid: String, pos: Vector2, sz: Vector2, mod: Color = Color.WHITE, suffix: String = "") -> void:
	var spr := TextureRect.new()
	spr.set_meta("prop_id", pid)
	spr.name = "Decor_%s%s" % [pid, suffix]
	spr.texture = _load_tex(str(PROP_ICONS[pid]))
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spr.position = pos
	spr.size = sz
	spr.modulate = mod
	office_decor.add_child(spr)


func _staff_on_task(s: Dictionary) -> bool:
	return str(s.get("assigned", "")) != ""


func _staff_desk_typing(s: Dictionary) -> bool:
	return _staff_on_task(s) and int(s.get("energy", 0)) > 0


func _desk_char_button(cell: Control) -> TextureButton:
	if cell == null or cell.get_child_count() < 1:
		return null
	var first := cell.get_child(0)
	if first is TextureButton:
		return first as TextureButton
	for c in first.get_children():
		if c is TextureButton:
			return c as TextureButton
	return null


func _desk_work_monitor(cell: Control) -> TextureRect:
	if cell == null or cell.get_child_count() < 1:
		return null
	var stack := cell.get_child(0)
	if stack == null:
		return null
	return stack.get_node_or_null("WorkMonitor") as TextureRect


func _apply_desk_char_modulate(btn: TextureButton, s: Dictionary) -> void:
	if btn == null:
		return
	var sid := str(s["id"])
	## Brief train halo (2–3s).
	if _train_glow_until.has(sid) and Time.get_ticks_msec() < int(_train_glow_until[sid]):
		btn.modulate = Color(1.2, 1.35, 1.5)
		return
	if sid == selected_staff_id:
		btn.modulate = Color(1.2, 1.15, 0.7)
	elif _staff_on_task(s):
		## At-desk warm cast; AI keeps a cyan tint on top of work pose.
		if str(s.get("role", "")) == "ai":
			btn.modulate = Color(0.7, 1.08, 1.12)
		elif int(s.get("energy", 0)) <= 0:
			btn.modulate = Color(0.78, 0.8, 0.82)
		elif state != null and state.boosts_used.has("overtime"):
			## OT week: warm amber / sweat cast while working.
			btn.modulate = Color(1.22, 1.08, 0.72)
		elif state != null and state.boosts_used.has("slack"):
			## Slack week: cooler, flatter work pose.
			btn.modulate = Color(0.88, 0.92, 0.98)
		else:
			btn.modulate = Color(1.05, 1.02, 0.96)
	elif str(s.get("role", "")) == "ai":
		btn.modulate = Color(0.45, 0.9, 1.0)
	elif state != null and state.boosts_used.has("slack"):
		## Slack idle: lazy / coffee lounge tint.
		btn.modulate = Color(0.82, 0.88, 0.95)
	else:
		## Idle cooler / flatter vs warm busy pose.
		btn.modulate = Color(0.78, 0.84, 0.92)


func _work_monitor_modulate(s: Dictionary, frame: int) -> Color:
	if int(s.get("energy", 0)) <= 0:
		return Color(0.72, 0.84, 1.0, 0.5)
	## Soft screen spill while typing — keep below character contrast.
	if frame == 1:
		return Color(1.22, 1.3, 1.42, 0.78)
	return Color(1.06, 1.16, 1.28, 0.68)


func _office_stage_size() -> Vector2:
	var sz := office_stage.size if office_stage != null else Vector2.ZERO
	## Headless / pre-layout stages can be tiny; keep a playable fallback.
	if sz.x < 64.0 or sz.y < 64.0:
		return Vector2(640, 400)
	return sz


## Unique default pixel anchors for n staff inside the walkable band.
## Used to seed desk_nx/desk_ny once; free placement overrides afterward.
func _compute_desk_slot_px(n: int, stage: Vector2) -> Array:
	var out: Array = []
	if n <= 0:
		return out
	var min_dx := DESK_BODY.x + DESK_GAP + DESK_DRIFT_MAX * 2.0
	var min_dy := DESK_BODY.y + DESK_GAP + DESK_SIT + DESK_DRIFT_MAX * 2.0
	var left := stage.x * DESK_SAFE_X.x
	var right := stage.x * DESK_SAFE_X.y
	var top := stage.y * DESK_SAFE_Y.x
	var bottom := stage.y * DESK_SAFE_Y.y
	var avail_w := maxf(1.0, right - left)
	var avail_h := maxf(1.0, bottom - top)
	var cx := (left + right) * 0.5
	var cy := (top + bottom) * 0.5
	var rows := 1
	while rows < n:
		var cols_try := ceili(float(n) / float(rows))
		var need_w := float(maxi(cols_try - 1, 0)) * min_dx + DESK_BODY.x
		var need_h := float(maxi(rows - 1, 0)) * min_dy + DESK_BODY.y
		if need_w <= avail_w and need_h <= avail_h:
			break
		rows += 1
	var cols := ceili(float(n) / float(rows))
	var step_x := min_dx
	var step_y := min_dy
	if cols > 1:
		step_x = maxf(min_dx, (avail_w - DESK_BODY.x) / float(cols - 1))
	if rows > 1:
		step_y = maxf(min_dy, (avail_h - DESK_BODY.y) / float(rows - 1))
	var grid_w := float(maxi(cols - 1, 0)) * step_x
	var grid_h := float(maxi(rows - 1, 0)) * step_y
	var origin := Vector2(cx - grid_w * 0.5, cy - grid_h * 0.5)
	for idx in range(n):
		var r: int = int(idx / cols)
		var c: int = idx % cols
		var row_n: int = cols if r < rows - 1 else (n - r * cols)
		var row_origin_x := origin.x + float(cols - row_n) * step_x * 0.5
		var stag := step_x * 0.18 if (r % 2 == 1 and cols > 1 and row_n > 1) else 0.0
		var x := row_origin_x + float(c) * step_x + stag
		if stag > 0.0 and c == row_n - 1:
			x = minf(x, row_origin_x + float(maxi(row_n - 1, 0)) * step_x)
		var y := origin.y + float(r) * step_y
		out.append(Vector2(x, y))
	return out


func _clamp_office_anchor(anchor: Vector2, stage: Vector2 = Vector2.ZERO) -> Vector2:
	if stage.x < 1.0:
		stage = _office_stage_size()
	return Vector2(
		clampf(anchor.x, stage.x * DESK_SAFE_X.x, stage.x * DESK_SAFE_X.y),
		clampf(anchor.y, stage.y * DESK_SAFE_Y.x, stage.y * DESK_SAFE_Y.y)
	)


func _staff_has_office_pos(s: Dictionary) -> bool:
	return s.has("desk_nx") and s.has("desk_ny")


func _write_staff_office_pos(s: Dictionary, anchor: Vector2, stage: Vector2 = Vector2.ZERO) -> void:
	if stage.x < 1.0:
		stage = _office_stage_size()
	anchor = _clamp_office_anchor(anchor, stage)
	s["desk_nx"] = clampf(anchor.x / maxf(stage.x, 1.0), 0.0, 1.0)
	s["desk_ny"] = clampf(anchor.y / maxf(stage.y, 1.0), 0.0, 1.0)


func _staff_office_anchor(s: Dictionary) -> Vector2:
	var sz := _office_stage_size()
	if _staff_has_office_pos(s):
		return _clamp_office_anchor(
			Vector2(float(s["desk_nx"]) * sz.x, float(s["desk_ny"]) * sz.y),
			sz
		)
	return _clamp_office_anchor(sz * Vector2(0.5, 0.62), sz)


## Seed missing desk_nx/desk_ny from the default grid (once per staff).
## Fresh roster (everyone missing) gets the full non-overlap grid in one pass.
## Later hires pick the freest remaining slot + soft push.
func _ensure_staff_office_positions() -> void:
	if state == null:
		return
	var sz := _office_stage_size()
	_desk_slot_px = _compute_desk_slot_px(state.staff.size(), sz)
	var missing: Array = []
	for i in range(state.staff.size()):
		if not _staff_has_office_pos(state.staff[i]):
			missing.append(i)
	if missing.is_empty():
		return
	if missing.size() == state.staff.size():
		for i in range(state.staff.size()):
			var a: Vector2 = _desk_slot_px[i] if i < _desk_slot_px.size() else sz * Vector2(0.5, 0.62)
			_write_staff_office_pos(state.staff[i], a, sz)
		return
	for i in missing:
		var s: Dictionary = state.staff[i]
		var best: Vector2 = _desk_slot_px[i] if i < _desk_slot_px.size() else sz * Vector2(0.5, 0.62)
		var best_score := -1.0
		var candidates: Array = _desk_slot_px.duplicate()
		if candidates.is_empty():
			candidates.append(best)
		for cand_v in candidates:
			var cand: Vector2 = cand_v
			var md := 1.0e9
			for other in state.staff:
				if str(other["id"]) == str(s["id"]):
					continue
				if not _staff_has_office_pos(other):
					continue
				md = minf(md, cand.distance_to(_staff_office_anchor(other)))
			if md > best_score:
				best_score = md
				best = cand
		_write_staff_office_pos(s, best, sz)
		_soft_push_office(str(s["id"]))


func _desk_anchor_for_index(i: int) -> Vector2:
	if state != null and i >= 0 and i < state.staff.size():
		return _staff_office_anchor(state.staff[i])
	if i >= 0 and i < _desk_slot_px.size():
		return _desk_slot_px[i]
	var fallback := _compute_desk_slot_px(maxi(i + 1, 1), _office_stage_size())
	if i >= 0 and i < fallback.size():
		return fallback[i]
	return _office_stage_size() * 0.5


func _desk_cell_pos(anchor: Vector2, sit: float, drift: Vector2 = Vector2.ZERO) -> Vector2:
	return Vector2(
		anchor.x - DESK_ANCHOR_OFF.x + drift.x,
		anchor.y - DESK_ANCHOR_OFF.y + sit + drift.y
	)


func _anchor_from_cell_pos(cell_pos: Vector2, sit: float) -> Vector2:
	return Vector2(
		cell_pos.x + DESK_ANCHOR_OFF.x,
		cell_pos.y + DESK_ANCHOR_OFF.y - sit
	)


## Body AABB at seat (excludes name label). Used by smoke / overlap checks.
func desk_body_rect_at(anchor: Vector2, sit: float = 0.0) -> Rect2:
	var top_left := Vector2(
		anchor.x - DESK_BODY.x * 0.5,
		anchor.y - DESK_BODY.y * 0.5 + sit
	)
	return Rect2(top_left, DESK_BODY)


func desk_min_center_distance() -> float:
	return minf(DESK_BODY.x + DESK_GAP, DESK_BODY.y + DESK_GAP)


## Foot Y → draw order (lower on screen = in front). Dragged sprite stays on top.
## Cap stays inside the world canvas; modals live on ModalLayer (layer 20) above desks.
func _ysort_desk_cells() -> void:
	if state == null:
		return
	for s in state.staff:
		var sid := str(s["id"])
		if not desk_nodes.has(sid):
			continue
		var cell: Control = desk_nodes[sid]
		if _desk_drag_active and sid == _desk_press_sid:
			cell.z_index = DESK_Z_DRAG
			continue
		var foot_y := _staff_office_anchor(s).y
		cell.z_index = clampi(int(foot_y), 0, DESK_Z_MAX)


## Nudge overlapping staff apart after a free drop (gentle; y-sort still handles rest).
func _soft_push_office(placed_id: String) -> void:
	if state == null or placed_id == "":
		return
	var sz := _office_stage_size()
	var placed: Dictionary = {}
	for s in state.staff:
		if str(s["id"]) == placed_id:
			placed = s
			break
	if placed.is_empty():
		return
	var pa := _staff_office_anchor(placed)
	for s in state.staff:
		var sid := str(s["id"])
		if sid == placed_id:
			continue
		var oa := _staff_office_anchor(s)
		var delta := oa - pa
		var dist := delta.length()
		if dist >= DESK_PUSH_MIN:
			continue
		var dir := delta
		if dist < 0.5:
			## Identical feet — pick a stable horizontal separation.
			dir = Vector2(1.0, 0.15)
			dist = 0.01
		else:
			dir = delta / dist
		var need := DESK_PUSH_MIN - dist
		var push := dir * (need * 0.55)
		_write_staff_office_pos(s, oa + push, sz)
		_write_staff_office_pos(placed, pa - push * 0.35, sz)
		pa = _staff_office_anchor(placed)


func _rebuild_office_desks() -> void:
	_cancel_desk_drag(false)
	for c in desks.get_children():
		c.queue_free()
	desk_nodes.clear()
	_ensure_staff_office_positions()
	var sz := _office_stage_size()
	_desk_slot_px = _compute_desk_slot_px(state.staff.size(), sz)
	for i in range(state.staff.size()):
		var s: Dictionary = state.staff[i]
		var anchor: Vector2 = _staff_office_anchor(s)
		var cell := VBoxContainer.new()
		var on_task := _staff_on_task(s)
		## On-task staff sit lower into the chair / desk row.
		var sit := DESK_SIT if on_task else 0.0
		cell.position = _desk_cell_pos(anchor, sit)
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		var typing := _staff_desk_typing(s)
		var frame := _staff_anim_frame(s, typing)
		## Stack: busy desk glow + screen + worker (+ coffee when idle).
		var stack := Control.new()
		stack.name = "DeskStack"
		stack.custom_minimum_size = Vector2(80, 86)
		stack.mouse_filter = Control.MOUSE_FILTER_STOP
		## P2 desk+chair tile under the character (busy variant has tiny monitor hint).
		var desk_tex := TextureRect.new()
		desk_tex.name = "DeskTile"
		desk_tex.texture = _load_tex(str(PROP_ICONS["desk_tile_busy" if on_task else "desk_tile"]))
		desk_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		desk_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		desk_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		desk_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		desk_tex.position = Vector2(8, 38)
		desk_tex.size = Vector2(64, 44)
		desk_tex.modulate = Color(1.0, 1.0, 1.0, 0.95)
		stack.add_child(desk_tex)
		## Role color disc under feet — readable at a glance.
		var dot := ColorRect.new()
		dot.name = "RoleDot"
		dot.size = Vector2(14, 6)
		dot.position = Vector2(33, 72)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dot.color = ROLE_DOT.get(str(s.get("role", "dev")), Color(0.7, 0.75, 0.8))
		stack.add_child(dot)
		if on_task:
			var glow := ColorRect.new()
			glow.name = "BusyGlow"
			glow.position = Vector2(8, 18)
			glow.size = Vector2(64, 48)
			glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if state.boosts_used.has("overtime"):
				glow.color = Color(1.0, 0.72, 0.28, 0.22)
			elif state.boosts_used.has("slack"):
				glow.color = Color(0.45, 0.55, 0.7, 0.12)
			else:
				glow.color = Color(0.35, 0.75, 0.95, 0.18)
			stack.add_child(glow)
			var mon := TextureRect.new()
			mon.name = "WorkMonitor"
			mon.texture = _load_tex(str(PROP_ICONS["dual_monitor"]))
			mon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			mon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			mon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if state.owned_props.has("dual_monitor"):
				mon.position = Vector2(10, 2)
				mon.size = Vector2(56, 30)
				mon.modulate = _work_monitor_modulate(s, frame) * Color(1.06, 1.07, 1.1)
			else:
				mon.position = Vector2(12, 4)
				mon.size = Vector2(50, 28)
				mon.modulate = _work_monitor_modulate(s, frame)
			stack.add_child(mon)
		var btn := TextureButton.new()
		btn.name = "CharBtn"
		btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		btn.offset_top = 10.0 if on_task else 0.0
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		btn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		btn.texture_normal = _staff_desk_texture(s, frame, on_task)
		_apply_desk_char_modulate(btn, s)
		var sid := str(s["id"])
		var selected := (sid == selected_staff_id)
		if selected:
			btn.modulate = btn.modulate * Color(1.15, 1.12, 0.9)
		btn.button_down.connect(_on_desk_button_down.bind(sid))
		btn.pressed.connect(_on_desk_clicked.bind(sid))
		stack.add_child(btn)
		if not on_task and _show_idle_coffee(s):
			var cup := TextureRect.new()
			cup.name = "IdleCoffee"
			cup.texture = _load_tex(str(PROP_ICONS["coffee"]))
			cup.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			cup.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			cup.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			cup.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cup.position = Vector2(52, 44)
			cup.size = Vector2(18, 24)
			cup.modulate = Color(1.0, 1.0, 1.0, 0.92)
			stack.add_child(cup)
		cell.add_child(stack)
		var name_l := Label.new()
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var status := _t("摸鱼", "Idle") if not on_task else _t("赶工", "Busy")
		var gig_l: String = state.staff_gig_label(str(s["id"]))
		var rnd_l: String = state.staff_rnd_label(str(s["id"]))
		var asg := str(s.get("assigned", ""))
		if rnd_l != "":
			status = _t("研发·%s" % rnd_l, "R&D·%s" % rnd_l)
		elif gig_l != "":
			status = gig_l
		elif asg != "" and not asg.begins_with("gig:") and not asg.begins_with("rnd:"):
			status = _t("赶工", "Busy")
		elif not on_task and _show_idle_coffee(s):
			if state.boosts_used.has("slack"):
				status = _t("摸鱼·咖啡", "Slack·coffee")
			elif str(s.get("role", "")) == "boss" or str(s.get("id", "")) == "S00":
				status = _t("喝咖啡", "Coffee")
			else:
				status = _t("摸鱼", "Idle")
		## OT week: label busy staff as crunching.
		if on_task and state.boosts_used.has("overtime") and asg != "" and not asg.begins_with("gig:") and not asg.begins_with("rnd:"):
			status = _t("加班中", "OT")
		elif on_task and state.boosts_used.has("slack") and asg != "" and not asg.begins_with("gig:") and not asg.begins_with("rnd:"):
			status = _t("摸鱼赶工", "Slack-work")
		## Default: name only. Selected / busy: second line with status.
		if selected or on_task:
			name_l.text = "%s\n%s E%d" % [s["name"], status, int(s["energy"])]
		else:
			name_l.text = str(s["name"])
		name_l.add_theme_font_size_override("font_size", 11 if selected else 10)
		name_l.add_theme_color_override("font_color", Color(0.98, 0.95, 0.88) if selected else Color(0.92, 0.9, 0.85))
		name_l.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
		name_l.add_theme_constant_override("outline_size", 3)
		name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(name_l)
		desks.add_child(cell)
		desk_nodes[sid] = cell
	_ysort_desk_cells()
	# Reposition after layout
	call_deferred("_layout_desks")


func owned_coffee_idle(s: Dictionary) -> bool:
	return str(s["assigned"]) == "" and state.owned_props.has("coffee")


## Coffee cup while idle: owned coffee prop, or whole office during slack week.
func _show_idle_coffee(s: Dictionary) -> bool:
	if str(s.get("assigned", "")) != "":
		return false
	if state == null:
		return false
	return state.owned_props.has("coffee") or state.boosts_used.has("slack")


func _staff_phase(sid: String) -> float:
	## Stable per-person offset so motion isn't synchronized.
	return float(sid.hash() % 997) * 0.017


func _staff_anim_frame(s: Dictionary, typing: bool) -> int:
	if typing:
		## OT: faster typing cycle; Slack: slower spark-like typing.
		if state != null and state.boosts_used.has("overtime"):
			return int(Time.get_ticks_msec() / 220) % 2
		if state != null and state.boosts_used.has("slack"):
			return int(Time.get_ticks_msec() / 720) % 2
		return anim_frame
	if _staff_on_task(s):
		## Exhausted at desk: rare glance, mostly still back.
		var sid := str(s["id"])
		var cycle := (anim_tick + int(sid.hash()) % 5) % 10
		return 1 if cycle >= 8 else 0
	## Idle: mostly f0 with occasional look / fidget (2 of ~7 ticks).
	var sid2 := str(s["id"])
	var period := 6 + int(sid2.hash()) % 4
	## Slack week: idlers fidget less (lazier).
	if state != null and state.boosts_used.has("slack"):
		period += 3
	var slot := (anim_tick + int(sid2.hash()) % period) % period
	if slot >= period - 2:
		return anim_frame
	return 0


func _layout_desks() -> void:
	var sz := _office_stage_size()
	if office_stage != null and (office_stage.size.x < 64.0 or office_stage.size.y < 64.0):
		return
	_ensure_staff_office_positions()
	_desk_slot_px = _compute_desk_slot_px(state.staff.size(), sz)
	for s in state.staff:
		var sid := str(s["id"])
		if not desk_nodes.has(sid):
			continue
		if _desk_drag_active and sid == _desk_press_sid:
			continue
		var cell: Control = desk_nodes[sid]
		var sit := DESK_SIT if _staff_on_task(s) else 0.0
		cell.position = _desk_cell_pos(_staff_office_anchor(s), sit)
	_ysort_desk_cells()
	_tick_desk_life()


func _tick_desk_life() -> void:
	if state == null or desks == null or desk_nodes.is_empty():
		return
	var sz := _office_stage_size()
	if office_stage != null and (office_stage.size.x < 64.0 or office_stage.size.y < 64.0):
		return
	_ensure_staff_office_positions()
	if _desk_slot_px.size() != state.staff.size():
		_desk_slot_px = _compute_desk_slot_px(state.staff.size(), sz)
	var t := Time.get_ticks_msec() * 0.001
	for s in state.staff:
		var sid := str(s["id"])
		if not desk_nodes.has(sid):
			continue
		var cell: Control = desk_nodes[sid]
		## Dragged sprite follows the pointer — don't fight it with fidget.
		if _desk_drag_active and sid == _desk_press_sid:
			continue
		var on_task := _staff_on_task(s)
		var sit := DESK_SIT if on_task else 0.0
		var anchor: Vector2 = _staff_office_anchor(s)
		var walking := _wander_move.has(sid)
		var walk_u := 0.0
		var walk_steps := 3.0
		if walking:
			var wv: Dictionary = _wander_move[sid]
			walk_u = clampf(float(wv.get("t", 0.0)) / maxf(float(wv.get("dur", 1.0)), 0.01), 0.0, 1.0)
			walk_steps = maxf(2.0, float(wv.get("steps", 3.0)))
			## Gentle ease — mostly linear so it reads as walking, not a hover tween.
			var e := walk_u * walk_u * (3.0 - 2.0 * walk_u)
			e = lerpf(walk_u, e, 0.35)
			anchor = (wv["from"] as Vector2).lerp(wv["to"] as Vector2, e)
		var phase := _staff_phase(sid)
		## Standing: tiny fidget. Walking: foot-plant bob (keeps soles on the floor).
		var drift := Vector2.ZERO
		if walking:
			## Vertical bob only — no lateral slide that looks like skating.
			drift.y = -absf(sin(walk_u * PI * walk_steps)) * 2.4
		else:
			var amp := minf(DESK_DRIFT_MAX, 1.2 if on_task else 1.6)
			drift = Vector2(
				sin(t * 0.32 + phase) * amp,
				cos(t * 0.27 + phase * 1.4) * (amp * 0.55)
			)
		cell.position = _desk_cell_pos(anchor, sit, drift)
		var btn := _desk_char_button(cell)
		if btn != null:
			## Pivot near feet so breath doesn't float the sprite.
			var pw: float = maxf(btn.size.x, 1.0)
			var ph: float = maxf(btn.size.y, 1.0)
			btn.pivot_offset = Vector2(pw * 0.5, ph * 0.88)
			if walking:
				## Front-facing walk cycle; squash on footfalls.
				var step_wave := sin(walk_u * PI * walk_steps)
				btn.texture_normal = _staff_desk_texture(s, 1 if step_wave > 0.15 else 0, false)
				btn.scale = Vector2(1.0, 1.0 - absf(step_wave) * 0.04)
				btn.rotation = step_wave * 0.04
			else:
				var breath := sin(t * 2.35 + phase) * (0.010 if on_task else 0.016)
				btn.scale = Vector2(1.0 + breath * 0.35, 1.0 + breath)
				var sway := sin(t * 1.15 + phase * 0.8) * (0.018 if on_task else 0.032)
				if _staff_desk_typing(s) and anim_frame == 1:
					sway += 0.012
				btn.rotation = sway
				btn.texture_normal = _staff_desk_texture(s, _staff_anim_frame(s, _staff_desk_typing(s)), on_task)
		var stack := cell.get_child(0) as Control
		if stack != null:
			var glow := stack.get_node_or_null("BusyGlow") as ColorRect
			if glow != null:
				var ga := 0.12 + (0.08 if on_task else 0.0) + sin(t * 2.8 + phase) * 0.04
				if state.boosts_used.has("overtime"):
					## Warm amber OT aura + slight sweat pulse.
					ga = 0.16 + sin(t * 4.2 + phase) * 0.06
					glow.color = Color(1.0, 0.72, 0.28, clampf(ga, 0.12, 0.32))
				elif state.boosts_used.has("slack"):
					ga = 0.08 + sin(t * 1.4 + phase) * 0.03
					glow.color = Color(0.45, 0.55, 0.7, clampf(ga, 0.06, 0.16))
				else:
					glow.color = Color(0.35, 0.75, 0.95, clampf(ga, 0.1, 0.28))
			var cup := stack.get_node_or_null("IdleCoffee") as TextureRect
			if cup != null:
				## Occasional sip: cup rises toward face on sine peaks.
				var sip_wave := sin(t * 0.55 + phase * 1.7)
				var sip := maxf(0.0, sip_wave - 0.72) * 28.0
				cup.position = Vector2(52.0, 44.0 - sip)
				cup.rotation = -sip * 0.012
			var mon := stack.get_node_or_null("WorkMonitor") as TextureRect
			if mon != null and _staff_desk_typing(s):
				## Micro pulse so the glow isn't a frozen sticker.
				var pulse_spd := 5.5
				if state.boosts_used.has("overtime"):
					pulse_spd = 9.0
				elif state.boosts_used.has("slack"):
					pulse_spd = 2.8
				var pulse := 1.0 + sin(t * pulse_spd + phase) * 0.03
				mon.scale = Vector2(pulse, pulse)
				mon.pivot_offset = Vector2(mon.size.x * 0.5, mon.size.y * 0.5)
			## Keep train halo / OT-Slack modulate fresh without full rebuild.
			var life_btn := _desk_char_button(cell)
			if life_btn != null and not walking:
				_apply_desk_char_modulate(life_btn, s)
				if sid == selected_staff_id:
					life_btn.modulate = life_btn.modulate * Color(1.15, 1.12, 0.9)
	_ysort_desk_cells()


func _tick_work_sparks(delta: float) -> void:
	if state == null or office_stage == null or in_title:
		return
	if state.has_pending_event() or state.pending_bailout:
		return
	for s in state.staff:
		var sid := str(s["id"])
		if not _staff_desk_typing(s):
			_work_fx_cd.erase(sid)
			continue
		if not desk_nodes.has(sid):
			continue
		var cd := float(_work_fx_cd.get(sid, 0.0)) - delta
		if cd > 0.0:
			_work_fx_cd[sid] = cd
			continue
		_spawn_work_spark(s)
		## Stagger so the office doesn't strobe in sync.
		var base_cd := 0.85 + fmod(_staff_phase(sid) * 11.0, 0.95) + randf() * 0.45
		if state.boosts_used.has("overtime"):
			base_cd *= 0.42 ## Faster sparks while crunching.
		elif state.boosts_used.has("slack"):
			base_cd *= 2.35 ## Lazy sparks.
		_work_fx_cd[sid] = base_cd


func _work_spark_pool(s: Dictionary) -> Array:
	var asg := str(s.get("assigned", ""))
	var role := str(s.get("role", "dev"))
	if asg.begins_with("rnd:"):
		return [
			{"t": "论文", "c": Color(0.75, 0.9, 1.0)},
			{"t": "实验", "c": Color(0.7, 0.95, 0.85)},
			{"t": "原型", "c": Color(0.95, 0.85, 0.55)},
			{"t": "数据", "c": Color(0.65, 0.85, 1.0)},
		]
	if asg.begins_with("gig:"):
		return [
			{"t": "外快", "c": Color(0.95, 0.85, 0.45)},
			{"t": "交付", "c": Color(0.7, 0.95, 0.7)},
		]
	match role:
		"design":
			return [
				{"t": "PPT", "c": Color(1.0, 0.65, 0.55)},
				{"t": "色板", "c": Color(0.95, 0.55, 0.75)},
				{"t": "UI", "c": Color(0.85, 0.7, 1.0)},
				{"t": "草图", "c": Color(0.95, 0.8, 0.55)},
				{"t": "Figma", "c": Color(0.7, 0.85, 1.0)},
			]
		"qa":
			return [
				{"t": "用例", "c": Color(0.6, 0.95, 0.65)},
				{"t": "assert", "c": Color(0.7, 0.9, 0.55)},
				{"t": "bug!", "c": Color(1.0, 0.55, 0.45)},
				{"t": "回归", "c": Color(0.55, 0.9, 0.75)},
				{"t": "✓", "c": Color(0.55, 0.95, 0.6)},
			]
		"sales":
			return [
				{"t": "报价", "c": Color(0.95, 0.8, 0.4)},
				{"t": "合同", "c": Color(0.9, 0.75, 0.5)},
				{"t": "CRM", "c": Color(0.85, 0.7, 0.45)},
				{"t": "跟进", "c": Color(1.0, 0.85, 0.55)},
			]
		"pm":
			return [
				{"t": "PRD", "c": Color(0.85, 0.7, 1.0)},
				{"t": "排期", "c": Color(0.8, 0.75, 0.95)},
				{"t": "里程碑", "c": Color(0.75, 0.7, 1.0)},
				{"t": "验收", "c": Color(0.7, 0.85, 0.95)},
			]
		"ai":
			return [
				{"t": "token", "c": Color(0.75, 0.65, 1.0)},
				{"t": "prompt", "c": Color(0.85, 0.7, 1.0)},
				{"t": "LLM", "c": Color(0.7, 0.8, 1.0)},
				{"t": "推理", "c": Color(0.8, 0.75, 0.95)},
			]
		"boss":
			return [
				{"t": "{ }", "c": Color(0.55, 0.85, 1.0)},
				{"t": "PPT", "c": Color(1.0, 0.7, 0.5)},
				{"t": "拍板", "c": Color(0.95, 0.85, 0.45)},
				{"t": "催款", "c": Color(0.7, 0.95, 0.7)},
				{"t": "SQL", "c": Color(0.6, 0.9, 0.85)},
			]
		_:
			## Dev / hybrid default — code & data.
			return [
				{"t": "{ }", "c": Color(0.55, 0.9, 1.0)},
				{"t": "fn()", "c": Color(0.65, 0.85, 1.0)},
				{"t": "SQL", "c": Color(0.55, 0.95, 0.8)},
				{"t": "API", "c": Color(0.7, 0.8, 1.0)},
				{"t": "git", "c": Color(0.95, 0.7, 0.55)},
				{"t": "log", "c": Color(0.75, 0.85, 0.7)},
				{"t": "DB", "c": Color(0.5, 0.9, 0.85)},
			]


func _spawn_work_spark(s: Dictionary) -> void:
	if office_stage == null:
		return
	## Soft cap so a packed office doesn't flood the stage.
	var living := 0
	for c in office_stage.get_children():
		if str(c.name).begins_with("WorkSpark") or c.name == "WorkSpark":
			living += 1
			if living >= 10:
				return
	var sid := str(s["id"])
	if not desk_nodes.has(sid):
		return
	var pool: Array = _work_spark_pool(s)
	if state != null and state.boosts_used.has("overtime"):
		## Sweat / crunch chips mixed into normal work sparks.
		pool = pool.duplicate()
		pool.append({"t": "汗", "c": Color(1.0, 0.88, 0.4)})
		pool.append({"t": "肝", "c": Color(1.0, 0.7, 0.35)})
	elif state != null and state.boosts_used.has("slack"):
		pool = pool.duplicate()
		pool.append({"t": "…", "c": Color(0.7, 0.78, 0.85)})
		pool.append({"t": "咖", "c": Color(0.85, 0.75, 0.55)})
	if pool.is_empty():
		return
	var pick: Dictionary = pool[randi() % pool.size()]
	var cell: Control = desk_nodes[sid]
	var chip := PanelContainer.new()
	chip.name = "WorkSpark"
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.z_index = 58
	var sb := StyleBoxFlat.new()
	var accent: Color = pick.get("c", Color(0.85, 0.9, 1.0))
	sb.bg_color = Color(0.08, 0.1, 0.14, 0.88)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.95)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	chip.add_theme_stylebox_override("panel", sb)
	var lbl := Label.new()
	lbl.text = str(pick.get("t", "..."))
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", accent)
	lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.06, 0.08))
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chip.add_child(lbl)
	office_stage.add_child(chip)
	chip.reset_size()
	var bw: float = maxf(chip.get_combined_minimum_size().x, 28.0)
	var origin := cell.position + Vector2(28.0 + randf_range(-10.0, 18.0), 8.0 + randf_range(-4.0, 6.0))
	origin.x = clampf(origin.x, 4.0, maxf(4.0, office_stage.size.x - bw - 4.0))
	origin.y = maxf(4.0, origin.y)
	chip.position = origin
	chip.modulate.a = 0.0
	chip.scale = Vector2(0.85, 0.85)
	var rise := randf_range(36.0, 58.0)
	var drift_x := randf_range(-18.0, 22.0)
	var tw := chip.create_tween()
	tw.set_parallel(true)
	tw.tween_property(chip, "modulate:a", 1.0, 0.12)
	tw.tween_property(chip, "scale", Vector2.ONE, 0.14)
	tw.tween_property(chip, "position", origin + Vector2(drift_x, -rise), 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.set_parallel(false)
	tw.tween_property(chip, "modulate:a", 0.0, 0.35)
	tw.tween_callback(chip.queue_free)


func _on_desk_clicked(staff_id: String) -> void:
	if _desk_drag_suppress_click:
		_desk_drag_suppress_click = false
		return
	_hint_urgent = false
	if selected_staff_id == staff_id:
		selected_staff_id = ""
	else:
		selected_staff_id = staff_id
		var s: Dictionary = {}
		for st in state.staff:
			if st["id"] == staff_id:
				s = st
				break
		if not s.is_empty():
			if _assign_ui_mode() == "sidebar":
				_on_message(_t("选中 %s — 点侧栏项目上岗 · 个人看信息卡" % s["name"], "Selected %s — sidebar job · card for personal" % s["name"]))
			else:
				_on_message(_t("选中 %s — 点派活区上岗 · 个人看信息卡" % s["name"], "Selected %s — assign bar · card for personal" % s["name"]))
	_refresh()


## --- Desk drag / free place (coords persist on staff desk_nx/desk_ny) ---------

func staff_desk_index(staff_id: String) -> int:
	if state == null:
		return -1
	for i in range(state.staff.size()):
		if str(state.staff[i]["id"]) == staff_id:
			return i
	return -1


## Swap two staff free-map positions (and array order for index helpers). Public for smoke.
func swap_staff_desk_seats(id_a: String, id_b: String) -> bool:
	if state == null or id_a == "" or id_b == "" or id_a == id_b:
		return false
	var ia := staff_desk_index(id_a)
	var ib := staff_desk_index(id_b)
	if ia < 0 or ib < 0:
		return false
	_ensure_staff_office_positions()
	var sa: Dictionary = state.staff[ia]
	var sb: Dictionary = state.staff[ib]
	var ax := float(sa.get("desk_nx", 0.5))
	var ay := float(sa.get("desk_ny", 0.5))
	sa["desk_nx"] = float(sb.get("desk_nx", 0.5))
	sa["desk_ny"] = float(sb.get("desk_ny", 0.5))
	sb["desk_nx"] = ax
	sb["desk_ny"] = ay
	var tmp: Dictionary = state.staff[ia]
	state.staff[ia] = state.staff[ib]
	state.staff[ib] = tmp
	return true


## Place staff at an absolute office-stage anchor (clamped). Public for smoke.
func set_staff_office_pos(staff_id: String, anchor: Vector2, soft_push: bool = true) -> bool:
	if state == null or staff_id == "":
		return false
	var found := false
	for s in state.staff:
		if str(s["id"]) == staff_id:
			_write_staff_office_pos(s, anchor)
			found = true
			break
	if not found:
		return false
	if soft_push:
		_soft_push_office(staff_id)
	if desk_nodes.has(staff_id):
		var cell: Control = desk_nodes[staff_id]
		var sit := 0.0
		for s2 in state.staff:
			if str(s2["id"]) == staff_id:
				sit = DESK_SIT if _staff_on_task(s2) else 0.0
				break
		cell.position = _desk_cell_pos(_staff_office_anchor(
			_staff_by_id(staff_id)
		), sit)
	_ysort_desk_cells()
	return true


func _staff_by_id(staff_id: String) -> Dictionary:
	if state == null:
		return {}
	for s in state.staff:
		if str(s["id"]) == staff_id:
			return s
	return {}


func _on_desk_button_down(staff_id: String) -> void:
	if in_title or state == null or state.game_ended or state.has_pending_event():
		return
	if not desk_nodes.has(staff_id):
		return
	_desk_press_sid = staff_id
	_desk_drag_active = false
	_desk_drag_start_mouse = get_global_mouse_position()
	var cell: Control = desk_nodes[staff_id]
	_desk_drag_home_pos = cell.position
	var s := _staff_by_id(staff_id)
	_desk_drag_home_anchor = _staff_office_anchor(s) if not s.is_empty() else Vector2.ZERO
	_desk_drag_grab_offset = _desk_drag_start_mouse - cell.global_position


func _begin_desk_drag() -> void:
	if _desk_press_sid == "" or not desk_nodes.has(_desk_press_sid):
		return
	_desk_drag_active = true
	selected_staff_id = _desk_press_sid
	var cell: Control = desk_nodes[_desk_press_sid]
	cell.z_index = DESK_Z_DRAG
	cell.modulate = Color(1.0, 1.0, 1.0, 0.72)
	var btn := _desk_char_button(cell)
	if btn != null:
		var pw: float = maxf(btn.size.x, 1.0)
		var ph: float = maxf(btn.size.y, 1.0)
		btn.pivot_offset = Vector2(pw * 0.5, ph * 0.88)
		btn.scale = Vector2(1.14, 1.14)
		btn.rotation = 0.0
	_rebuild_office_drop_tray()
	_rebuild_staff_card()
	_move_desk_drag(get_global_mouse_position())


func _move_desk_drag(global_pos: Vector2) -> void:
	if not _desk_drag_active or not desk_nodes.has(_desk_press_sid):
		return
	var cell: Control = desk_nodes[_desk_press_sid]
	var parent: Control = cell.get_parent() as Control
	if parent == null:
		return
	var local := parent.get_global_transform_with_canvas().affine_inverse() * (global_pos - _desk_drag_grab_offset)
	var s := _staff_by_id(_desk_press_sid)
	var sit := DESK_SIT if (not s.is_empty() and _staff_on_task(s)) else 0.0
	var anchor := _clamp_office_anchor(_anchor_from_cell_pos(local, sit))
	cell.position = _desk_cell_pos(anchor, sit)


func _finish_desk_drag(global_pos: Vector2) -> void:
	var sid := _desk_press_sid
	if sid == "" or not desk_nodes.has(sid):
		_cancel_desk_drag(true)
		return
	## Prefer explicit rect hits (works even if side tab / disabled idle).
	var drop := _desk_drop_at_point(global_pos)
	if drop.is_empty():
		var cell: Control = desk_nodes[sid]
		var prev_filter := cell.mouse_filter
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var hovered := get_viewport().gui_get_hovered_control()
		cell.mouse_filter = prev_filter
		drop = _desk_drop_target_from(hovered)
	if str(drop.get("kind", "")) == "project":
		var pid := str(drop.get("pid", ""))
		_cancel_desk_drag(false)
		if state.assign_staff(sid, pid):
			selected_staff_id = ""
		else:
			selected_staff_id = sid
			_rebuild_office_drop_tray()
			_rebuild_staff_card()
		return
	if str(drop.get("kind", "")) == "idle":
		_cancel_desk_drag(false)
		if state.assign_staff(sid, ""):
			selected_staff_id = ""
		else:
			selected_staff_id = sid
		return
	## Free place on the office floor — persist coords; clear select so clock resumes.
	var cell2: Control = desk_nodes[sid]
	var s := _staff_by_id(sid)
	var sit := DESK_SIT if (not s.is_empty() and _staff_on_task(s)) else 0.0
	var anchor := _clamp_office_anchor(_anchor_from_cell_pos(cell2.position, sit))
	if not s.is_empty():
		_write_staff_office_pos(s, anchor)
		_soft_push_office(sid)
	cell2.modulate = Color(1, 1, 1, 1)
	var btn := _desk_char_button(cell2)
	if btn != null:
		btn.scale = Vector2.ONE
		btn.rotation = 0.0
		if not s.is_empty():
			_apply_desk_char_modulate(btn, s)
	_desk_drag_active = false
	_desk_press_sid = ""
	_desk_drag_grab_offset = Vector2.ZERO
	selected_staff_id = ""
	_layout_desks()
	_rebuild_office_drop_tray()
	_update_phase_banner()


func _tick_idle_wander(delta: float) -> void:
	if state == null or in_title or state.game_ended:
		return
	if state.has_pending_event() or state.pending_bailout:
		return
	_ensure_staff_office_positions()
	var sz := _office_stage_size()
	## Advance in-progress walks.
	var done: Array = []
	for sid in _wander_move.keys():
		var wv: Dictionary = _wander_move[sid]
		wv["t"] = float(wv.get("t", 0.0)) + delta
		_wander_move[sid] = wv
		if float(wv["t"]) >= float(wv.get("dur", 1.0)):
			done.append(sid)
	for sid2 in done:
		var fin: Dictionary = _wander_move[sid2]
		var s2 := _staff_by_id(str(sid2))
		if not s2.is_empty():
			_write_staff_office_pos(s2, fin["to"] as Vector2, sz)
			_soft_push_office(str(sid2))
		_wander_move.erase(sid2)
		_idle_still[sid2] = 0.0
	## Start new walks for idle staff who stood still long enough.
	for s in state.staff:
		var sid := str(s["id"])
		if _staff_on_task(s):
			_idle_still.erase(sid)
			_wander_move.erase(sid)
			continue
		if _wander_move.has(sid):
			continue
		if sid == selected_staff_id:
			_idle_still[sid] = 0.0
			continue
		if _desk_drag_active and sid == _desk_press_sid:
			continue
		var still := float(_idle_still.get(sid, 0.0)) + delta
		_idle_still[sid] = still
		## Stagger waits so the office doesn't sync-march.
		var wait := 7.5 + fmod(_staff_phase(sid) * 17.0, 6.5)
		if still < wait:
			continue
		var from_a := _staff_office_anchor(s)
		var to_a := _pick_idle_wander_target(sid, from_a, sz)
		var dist := to_a.distance_to(from_a)
		if dist < WANDER_DIST_MIN:
			_idle_still[sid] = wait * 0.35
			continue
		## Pace by distance so long hops don't look like flying.
		var dur := clampf(dist / WANDER_SPEED, 1.1, 2.6)
		var steps := clampf(dist / 22.0, 2.0, 5.0)
		_wander_move[sid] = {"from": from_a, "to": to_a, "t": 0.0, "dur": dur, "steps": steps}
		_idle_still[sid] = 0.0
		## Occasional walk mutter — keep rare so assign bubbles stay clear.
		if randf() < 0.22:
			var walk_lines: Array = [
				{"zh": "走走…", "en": "Stretch legs…"},
				{"zh": "去窗边透透气", "en": "Window break"},
				{"zh": "换个地儿站", "en": "Moving spots"},
			]
			var wl: Dictionary = walk_lines[randi() % walk_lines.size()]
			_spawn_speech_bubble(sid, _t(str(wl["zh"]), str(wl["en"])), Color(0.8, 0.88, 0.95))


func _pick_idle_wander_target(staff_id: String, from: Vector2, stage: Vector2) -> Vector2:
	var best := from
	var best_score := -1.0
	for _i in range(12):
		## Prefer short, mostly sideways strolls on the iso floor.
		var ang := randf() * TAU
		var dist := randf_range(WANDER_DIST_MIN, WANDER_DIST_MAX)
		var offset := Vector2(cos(ang) * dist, sin(ang) * dist * 0.55)
		var cand := _clamp_office_anchor(from + offset, stage)
		var d := cand.distance_to(from)
		if d < WANDER_DIST_MIN * 0.85 or d > WANDER_DIST_MAX * 1.15:
			continue
		var clear := 999.0
		for s in state.staff:
			var oid := str(s["id"])
			if oid == staff_id:
				continue
			clear = minf(clear, cand.distance_to(_staff_office_anchor(s)))
		## Reward clearance; slight bias to shorter walks (less "fly").
		var score := clear + (WANDER_DIST_MAX - d) * 0.25
		if score > best_score:
			best_score = score
			best = cand
	if best_score < 0.0:
		var ang2 := _staff_phase(staff_id) * TAU
		var step := Vector2(cos(ang2), sin(ang2) * 0.55) * ((WANDER_DIST_MIN + WANDER_DIST_MAX) * 0.5)
		best = _clamp_office_anchor(from + step, stage)
	return best


func _desk_drop_at_point(global_pos: Vector2) -> Dictionary:
	var targets: Array = []
	_collect_desk_drop_targets(projects_box, targets)
	_collect_desk_drop_targets(board, targets)
	if _office_drop_tray != null:
		_collect_desk_drop_targets(_office_drop_tray, targets)
	if _staff_card != null:
		_collect_desk_drop_targets(_staff_card, targets)
	## Last child wins when overlapping (buttons over labels).
	for i in range(targets.size() - 1, -1, -1):
		var c: Control = targets[i]
		if c.get_global_rect().has_point(global_pos):
			return _desk_drop_target_from(c)
	return {}


func _collect_desk_drop_targets(node: Node, out: Array) -> void:
	if node == null:
		return
	if node is Control:
		var c := node as Control
		if c.has_meta("desk_drop_pid") or c.has_meta("desk_drop_idle"):
			out.append(c)
	for child in node.get_children():
		_collect_desk_drop_targets(child, out)


func _desk_drop_target_from(ctrl: Control) -> Dictionary:
	var n: Node = ctrl
	while n != null:
		if n is Control:
			var c := n as Control
			if c.has_meta("desk_drop_pid"):
				return {"kind": "project", "pid": str(c.get_meta("desk_drop_pid"))}
			if c.has_meta("desk_drop_idle") and bool(c.get_meta("desk_drop_idle")):
				return {"kind": "idle"}
		n = n.get_parent()
	return {}


func _desk_slot_index_near(global_pos: Vector2, exclude_sid: String) -> int:
	## Kept for callers; nearest staff by foot position (not used for seat snap).
	if state == null or desks == null:
		return -1
	var best := -1
	var best_d := DESK_DROP_RADIUS
	for i in range(state.staff.size()):
		var sid := str(state.staff[i]["id"])
		if sid == exclude_sid:
			continue
		var center := Vector2.ZERO
		if desk_nodes.has(sid):
			var other: Control = desk_nodes[sid]
			center = other.get_global_rect().get_center()
		else:
			var anchor: Vector2 = _staff_office_anchor(state.staff[i])
			center = desks.get_global_transform_with_canvas() * anchor
		var d := global_pos.distance_to(center)
		if d < best_d:
			best_d = d
			best = i
	return best


func _snap_desk_drag_home() -> void:
	if not desk_nodes.has(_desk_press_sid):
		return
	var cell: Control = desk_nodes[_desk_press_sid]
	cell.position = _desk_drag_home_pos
	cell.z_index = 0
	cell.modulate = Color(1, 1, 1, 1)
	var btn := _desk_char_button(cell)
	if btn != null:
		btn.scale = Vector2.ONE
		btn.rotation = 0.0
		for st in state.staff:
			if str(st["id"]) == _desk_press_sid:
				_apply_desk_char_modulate(btn, st)
				break


func _cancel_desk_drag(restore_visual: bool) -> void:
	if restore_visual and _desk_drag_active:
		_snap_desk_drag_home()
	_desk_drag_active = false
	_desk_press_sid = ""
	_desk_drag_grab_offset = Vector2.ZERO
	_desk_drag_home_pos = Vector2.ZERO
	_desk_drag_home_anchor = Vector2.ZERO
	_ysort_desk_cells()
	_rebuild_office_drop_tray()


func _end_desk_press() -> void:
	## Release without an active drag — click path handles selection via pressed.
	if not _desk_drag_active:
		_desk_press_sid = ""
		return
	## Active drag should already have finished in _finish_desk_drag.
	_desk_press_sid = ""
	_desk_drag_active = false


func _tick_anim() -> void:
	if state == null or in_title:
		return
	anim_frame = 1 - anim_frame
	anim_tick += 1
	for s in state.staff:
		var sid := str(s["id"])
		if not desk_nodes.has(sid):
			continue
		var cell: Control = desk_nodes[sid]
		var btn := _desk_char_button(cell)
		if btn == null:
			continue
		var on_task := _staff_on_task(s)
		var typing := _staff_desk_typing(s)
		var frame := _staff_anim_frame(s, typing)
		btn.texture_normal = _staff_desk_texture(s, frame, on_task)
		var mon := _desk_work_monitor(cell)
		if mon != null:
			var base := _work_monitor_modulate(s, frame)
			if state.owned_props.has("dual_monitor"):
				mon.modulate = base * Color(1.04, 1.05, 1.08)
			else:
				mon.modulate = base


func _rebuild_roster() -> void:
	if state.staff.size() <= 1:
		return
	var sep := Label.new()
	sep.text = _t("在职", "Roster")
	sep.add_theme_font_size_override("font_size", 12)
	sep.add_theme_color_override("font_color", Color(0.85, 0.72, 0.55))
	hire_box.add_child(sep)
	for s in state.staff:
		var sid := str(s["id"])
		var card := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.14, 0.16, 0.2, 1.0)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 6
		sb.content_margin_right = 6
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		card.add_theme_stylebox_override("panel", sb)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)
		var path := _staff_tex_path(s, 0)
		row.add_child(_make_icon(path, 28))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		col.add_theme_constant_override("separation", 0)
		var nm := str(s["name"] if lang_zh else s.get("name_en", s["name"]))
		var title := Label.new()
		title.text = nm
		title.add_theme_font_size_override("font_size", 12)
		title.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
		col.add_child(title)
		var sub := Label.new()
		var bits: PackedStringArray = [
			_role_label(str(s["role"]), s),
			_tier_label(int(s.get("level", 1))),
			_t("能%d" % int(s.get("output", 0)), "P%d" % int(s.get("output", 0))),
			_t("忠%d" % state.staff_loyalty(s), "L%d" % state.staff_loyalty(s)),
			"%dk" % int(s["wage"]),
		]
		if str(s.get("role", "")) == "boss" or str(s.get("id", "")) == "S00":
			bits.insert(0, state.boss_origin_label(lang_zh))
		if state.staff_will_volunteer(s):
			bits.append("★")
		if bool(s.get("bald", false)):
			bits.append(_t("光头", "Bald"))
		var ail: String = state.ailment_label(s, lang_zh)
		if ail != "":
			bits.append(ail)
		if bool(s.get("raise_pending", false)):
			bits.append(_t("求加薪", "Wants raise"))
		sub.text = " · ".join(bits)
		sub.add_theme_font_size_override("font_size", 10)
		sub.add_theme_color_override("font_color", Color(0.7, 0.75, 0.8))
		var tip: String = state.staff_skills_summary(s)
		if str(s.get("role", "")) == "boss" or str(s.get("id", "")) == "S00":
			var o: Dictionary = state.boss_origin_def()
			var blurb := str(o.get("blurb_zh" if lang_zh else "blurb_en", ""))
			if blurb != "":
				tip = blurb + "\n" + tip
		sub.tooltip_text = tip
		col.add_child(sub)
		row.add_child(col)
		if state.can_approve_raise(sid):
			var rb := Button.new()
			rb.text = _t("加薪", "Raise")
			_style_compact_action_button(rb, "", Vector2(56, 36))
			rb.modulate = Color(0.75, 0.95, 0.8)
			rb.tooltip_text = _t("涨薪 +%dk" % state.raise_bump_amount(s), "+%dk wage" % state.raise_bump_amount(s))
			rb.pressed.connect(func ():
				state.approve_raise(sid)
			)
			row.add_child(rb)
		if state.can_fire_staff(sid):
			var b := Button.new()
			if str(s.get("role", "")) == "ai":
				b.text = _t("注", "Off")
				b.tooltip_text = _t("数字人注销：无遣散费", "Deactivate avatar: no severance")
			else:
				b.text = _t("裁", "Fire")
				b.tooltip_text = _t("遣散费 %dk" % state.severance_for_staff(s), "Severance %dk" % state.severance_for_staff(s))
			_style_compact_action_button(b, "fire", Vector2(52, 36))
			b.modulate = Color(1.0, 0.78, 0.72)
			b.pressed.connect(func ():
				if state.fire_staff(sid):
					if selected_staff_id == sid:
						selected_staff_id = ""
			)
			row.add_child(b)
		hire_box.add_child(card)


func _rebuild_hires() -> void:
	_clear(hire_box)
	hire_box.add_theme_constant_override("separation", 8)
	if page_people:
		page_people.clip_contents = true
	var title := Label.new()
	title.text = _t("面试", "Interview")
	title.add_theme_font_size_override("font_size", FS_TITLE)
	title.tooltip_text = _t("面试（三选一）", "Interview (pick 1)")
	hire_box.add_child(title)
	if state.staff.size() <= 1 and state.reputation < 1:
		var tip := Label.new()
		tip.text = _t("先接小单回款再招人更稳", "Cash a solo job before hiring")
		tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip.add_theme_font_size_override("font_size", FS_CAPTION)
		tip.add_theme_color_override("font_color", Color(0.85, 0.8, 0.55))
		hire_box.add_child(tip)
	# Interview first so roster never covers candidates
	if not state.ai_hire_unlocked():
		var ai_tip := Label.new()
		ai_tip.text = _t("AI 数字人：中期解锁", "AI Avatar: unlocks mid-game")
		ai_tip.tooltip_text = _t("完整局约第 10 周 / Demo 约第 6 周", "Full ~week 10 / Demo ~week 6")
		ai_tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ai_tip.add_theme_font_size_override("font_size", FS_CAPTION)
		ai_tip.add_theme_color_override("font_color", Color(0.55, 0.58, 0.65))
		hire_box.add_child(ai_tip)
	var cands: Array = state.interview_candidates()
	if cands.is_empty():
		var empty := Label.new()
		empty.text = _t("暂无候选人", "No candidates")
		hire_box.add_child(empty)
	else:
		for t in cands:
			var card := PanelContainer.new()
			var csb := StyleBoxFlat.new()
			csb.bg_color = Color(0.15, 0.17, 0.22, 1.0)
			csb.set_corner_radius_all(6)
			csb.content_margin_left = 8
			csb.content_margin_right = 8
			csb.content_margin_top = 6
			csb.content_margin_bottom = 6
			card.add_theme_stylebox_override("panel", csb)
			var body := VBoxContainer.new()
			body.add_theme_constant_override("separation", 4)
			card.add_child(body)
			var row := HBoxContainer.new()
			var sprite := str(t.get("sprite", ""))
			var path: String
			if sprite != "":
				path = "res://assets/chars/%s.png" % sprite
			else:
				path = str(ROLE_TEX.get(str(t["role"]), "res://assets/chars/ch_dev_f0.png"))
			var icon := _make_icon(path, 40)
			if str(t.get("role", "")) == "ai":
				icon.modulate = Color(0.55, 1.05, 1.15)
			row.add_child(icon)
			var info := Label.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var trait_name := str(t["trait"] if lang_zh else t.get("trait_en", t.get("trait", "")))
			var nm := str(t["name"] if lang_zh else t.get("name_en", t["name"]))
			var role_txt := _role_label(str(t["role"]), t)
			var tier_txt := _tier_label(int(t.get("level", 1)))
			info.text = "%s\n%s · %s · %dk" % [nm, role_txt, tier_txt, int(t["wage"])]
			info.tooltip_text = "「%s」" % trait_name
			info.autowrap_mode = TextServer.AUTOWRAP_OFF
			info.clip_text = true
			info.add_theme_font_size_override("font_size", FS_BODY)
			row.add_child(info)
			var b := Button.new()
			b.text = _t("录用", "Hire")
			_style_compact_action_button(b, "hire", Vector2(72, 36))
			var tid := str(t["id"])
			b.pressed.connect(_try_hire.bind(tid))
			row.add_child(b)
			body.add_child(row)
			if str(t.get("role", "")) == "ai":
				var warn := Label.new()
				warn.text = _t("⚠ 幻觉风险", "⚠ Hallucination")
				warn.add_theme_font_size_override("font_size", FS_CAPTION)
				warn.add_theme_color_override("font_color", Color(1.0, 0.55, 0.4))
				body.add_child(warn)
			hire_box.add_child(card)
	_rebuild_roster()


func _try_hire(template_id: String) -> void:
	if state == null:
		return
	var result: Dictionary = state.hire_by_id(template_id)
	## Defer UI so it lands after state_changed → _refresh.
	call_deferred("_present_hire_result", result)


func _present_hire_result(result: Dictionary) -> void:
	var ok := bool(result.get("ok", false))
	if ok:
		var body := str(result.get("zh", "")) if lang_zh else str(result.get("en", result.get("zh", "")))
		if body == "":
			body = str(result.get("name", ""))
		_show_status_toast(_t("录用成功", "Hired!"), body, Color(0.55, 0.95, 0.7))
		_pulse_hire_flash(Color(0.45, 0.95, 0.65))
		var sid := str(result.get("id", ""))
		if sid != "":
			_hire_cheer_bubble(sid)
	else:
		var reason := str(result.get("zh", "")) if lang_zh else str(result.get("en", result.get("zh", "")))
		if reason == "":
			reason = _t("录用失败", "Hire failed")
		var title := _t("录用失败", "Hire failed")
		match str(result.get("code", "")):
			"cash":
				title = _t("现金不够", "Not enough cash")
			"locked":
				title = _t("尚未解锁", "Still locked")
			"already":
				title = _t("已在职", "Already hired")
		_show_status_toast(title, reason, Color(1.0, 0.55, 0.48))
		_pulse_hire_flash(Color(1.0, 0.45, 0.4))


func _pulse_hire_flash(accent: Color) -> void:
	if week_flash == null:
		return
	week_flash.color = Color(accent.r, accent.g, accent.b, 0.32)
	var tw := create_tween()
	tw.tween_property(week_flash, "color:a", 0.0, 0.5)


func _hire_cheer_bubble(staff_id: String) -> void:
	if desk_nodes.has(staff_id):
		_spawn_speech_bubble(staff_id, _t("报到！", "Reporting in!"), Color(0.55, 0.95, 0.7))


func _tier_label(level: int) -> String:
	match clampi(level, 1, 3):
		1:
			return _t("初级", "Junior")
		3:
			return _t("高级", "Senior")
		_:
			return _t("中级", "Mid")


func _role_label(role: String, s: Dictionary = {}) -> String:
	match role:
		"boss":
			return _t("老板", "Boss")
		"sales":
			return _t("商务", "Sales")
		"pm":
			return _t("产品", "PM")
		"dev":
			return _t("开发", "Dev")
		"qa":
			return _t("测试", "QA")
		"design":
			return _t("设计", "Design")
		"ai":
			return _t("AI数字人", "AI Avatar")
		"hybrid":
			var tracks: Array = s.get("hybrid_tracks", [])
			if tracks.is_empty():
				return _t("全能", "Hybrid")
			var parts: PackedStringArray = []
			for tr in tracks:
				parts.append(_role_label(str(tr)))
			return "+".join(parts)
		_:
			return role
