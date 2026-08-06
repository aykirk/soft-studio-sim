extends RefCounted
class_name GameState
## Soft real-time week clock: time flows, boosts mid-week, settle at week end.

signal state_changed
signal clock_tick ## light UI update (progress / week bar)
signal event_raised(event: Dictionary, project_id: String)
signal message(text: String)
signal game_over(won: bool, reason: String)
signal staff_assigned(staff_id: String, project_id: String)
## reason_code: missing_project | awaiting_payment | crew_full | not_found
signal staff_assign_failed(staff_id: String, reason_code: String, detail: Dictionary)
signal week_ended(turn_number: int)
signal bailout_needed(deficit: int, lives_left: int)
signal cash_warning(cash_now: int)
## phase: "delivered" | "failed" | "paid" | "abandoned" | "ghosted" | "followup"
signal project_status(phase: String, project_name: String, detail: String)
## Fired when a lead is newly pushed onto the board (UI red badge).
signal leads_arrived(count: int)

const DIFF := {"低": 0.06, "中": 0.14, "高": 0.26}
const CHANGE_W := {"低": 0.08, "中": 0.14, "高": 0.26}
## Real-time length of one in-game week (cozy: give players time to act).
const WEEK_DURATION_SEC := 32.0
## Global work throughput (<1 = projects advance slower, less frantic).
const WORK_PACE := 0.55
const STARTING_CASH := 50
## Boss founder archetypes: cash vs coding chops (leisure comedy).
## Rolled once per new run; drives starting cash + S00 combat stats.
const BOSS_ORIGINS := [
	{
		"id": "rich_kid",
		"weight": 1,
		"cash": 90,
		"output": 1,
		"level": 1,
		"zh": "富二代",
		"en": "Rich Kid",
		"trait": "会花钱不会写码",
		"trait_en": "Cash-rich, code-poor",
		"blurb_zh": "家里有矿，IDE 开不开都行——反正外包能外包。",
		"blurb_en": "Family money on tap; IDE optional — just outsource it.",
		"funds": [
			{
				"zh": "启动资金 %dk：说好给媳妇的彩礼……她说「开工作室比摆酒席靠谱」，于是彩礼进了云服务器押金。技术？雇人写嘛。",
				"en": "Seed cash %dk: was bride-price. She said a studio beats a banquet — cloud deposit paid. Code? Hire someone."
			},
			{
				"zh": "启动资金 %dk：爸妈养老钱「暂借」。承诺三个月回本——你连 for 循环都写不利索，但 PPT 很会做。",
				"en": "Seed cash %dk: 'temporarily' borrowed from Mom & Dad. Promised 3-month ROI — can't write a for-loop, but the pitch deck slaps."
			},
		],
	},
	{
		"id": "office_drone",
		"weight": 1,
		"cash": 50,
		"output": 3,
		"level": 2,
		"zh": "普通打工人",
		"en": "Office Drone",
		"trait": "全栈扛把子",
		"trait_en": "Full-stack founder",
		"blurb_zh": "不穷不富，会一点全栈——典型的「先干了再说」。",
		"blurb_en": "Neither rich nor ace — classic 'ship first, panic later'.",
		"funds": [
			{
				"zh": "启动资金 %dk：年终奖 + 搬家退的押金拼出来的。不浪漫，但够交一个月房租和域名。",
				"en": "Seed cash %dk: year-end bonus + deposit refund. Unromantic, but covers rent and a domain."
			},
			{
				"zh": "启动资金 %dk：跟前同事拼单买的二手显示器还在——钱包和技术都刚好够撑开局。",
				"en": "Seed cash %dk: still using the second-hand monitor you split with a coworker. Wallet and skills: just enough."
			},
		],
	},
	{
		"id": "kept_man",
		"weight": 1,
		"cash": 50,
		"output": 3,
		"level": 2,
		"zh": "吃软饭的创业男",
		"en": "Kept Man Founder",
		"trait": "对象养的全栈",
		"trait_en": "Partner-sponsored full-stack",
		"blurb_zh": "能力中等，钱包靠对象——工作室是「试水」，感情是续命。",
		"blurb_en": "Average chops; wallet on partner support — studio is a trial run, love is the runway.",
		"funds": [
			{
				"zh": "启动资金 %dk：对象把工资卡往桌上一拍：「你先试水，我养你。」云服务器押金比约会还甜。",
				"en": "Seed cash %dk: partner slid over their paycheck card — 'try the studio, I've got you.' Cloud deposit sweeter than date night."
			},
			{
				"zh": "启动资金 %dk：丈母娘「赞助创业」到账。条件只有一条：别在家族群晒加班截图。",
				"en": "Seed cash %dk: mother-in-law 'startup grant' cleared. One rule: no overtime screenshots in the family chat."
			},
			{
				"zh": "启动资金 %dk：对象年终奖拆一半给你开工作室。你承诺先养活域名，她负责养活你。",
				"en": "Seed cash %dk: half her year-end bonus funds the studio. You keep the domain alive; she keeps you alive."
			},
		],
	},
	{
		"id": "techie",
		"weight": 1,
		"cash": 30,
		"output": 5,
		"level": 3,
		"zh": "技术出身",
		"en": "Techie",
		"trait": "前厂技术骨干",
		"trait_en": "Ex-FAANG workhorse",
		"blurb_zh": "代码能飞，银行卡余额也快飞了——靠手艺吃饭。",
		"blurb_en": "Code flies; bank balance also flies — skill pays the rent.",
		"funds": [
			{
				"zh": "启动资金 %dk：前东家「优化」赔付刚到账。离职证明还烫手，工位已经支起来了。一人全栈，外包江湖欢迎你。",
				"en": "Seed cash %dk: layoff package just cleared. Exit letter still warm; desk already up. Solo full-stack — welcome."
			},
			{
				"zh": "启动资金 %dk：三张信用卡轮着套现的当代艺术。账单下个月才来——技术债和金融债一起还。",
				"en": "Seed cash %dk: cycling three credit cards as contemporary art. Statements next month — tech debt meets real debt."
			},
		],
	},
]
const FULL_CAMPAIGN_WEEKS := 18
const DEMO_CAMPAIGN_WEEKS := 9
## Idle staff at or above this loyalty may auto-join an open project.
const LOYALTY_VOLUNTEER_MIN := 75
const OVERTIME_BALD_AT := 2
const OVERTIME_AILMENT_AT := 4

const AILMENT_DEFS := [
	{"id": "wrist", "zh": "腱鞘炎", "en": "Wrist strain", "out_mult": 0.90, "max_e_pen": 1},
	{"id": "neck", "zh": "颈椎病", "en": "Neck strain", "out_mult": 0.92, "max_e_pen": 1},
	{"id": "eyes", "zh": "干眼症", "en": "Dry eyes", "out_mult": 0.93, "max_e_pen": 0},
	{"id": "stomach", "zh": "胃病", "en": "Stomach bug", "out_mult": 0.88, "max_e_pen": 1},
	{"id": "insomnia", "zh": "失眠", "en": "Insomnia", "out_mult": 0.90, "max_e_pen": 1},
]

const PROP_DEFS := {
	"coffee": {
		"cost": 8,
		"zh": "咖啡机",
		"en": "Coffee Machine",
		"effect_zh": "回血+1，全员效率+8%",
		"effect_en": "+heal, +8% output",
	},
	"dual_monitor": {
		"cost": 12,
		"zh": "双屏工位",
		"en": "Dual Monitors",
		"effect_zh": "技术岗效率+18%，其他+8%",
		"effect_en": "Tech +18%, others +8%",
	},
	"fish_tank": {
		"cost": 10,
		"zh": "鱼缸",
		"en": "Fish Tank",
		"effect_zh": "体力上限+1，周忠诚+2，效率+5%",
		"effect_en": "+max energy, +loyalty/wk, +5% out",
	},
}

## Side hustles when no software work is on the board.
const SIDE_GIG_DEFS := {
	"didi": {
		"zh": "跑滴滴",
		"en": "Ride-hail",
		"pay": 6,
		"energy": 1,
		"blurb_zh": "晚高峰跑几单，给工作室续命",
		"blurb_en": "Evening rides to keep the lights on",
	},
	"food": {
		"zh": "送外卖",
		"en": "Food delivery",
		"pay": 5,
		"energy": 1,
		"blurb_zh": "雨天暴增，膝盖报警",
		"blurb_en": "Rain surge; knees complain",
	},
	"errand": {
		"zh": "代取快递",
		"en": "Parcel runs",
		"pay": 4,
		"energy": 1,
		"blurb_zh": "小区门口蹲点，稳赚小钱",
		"blurb_en": "Lobby waiting, steady pennies",
	},
}

var cash: int = STARTING_CASH
var reputation: int = 0
var phase: int = 1
var turn: int = 1
var max_turns: int = FULL_CAMPAIGN_WEEKS
var is_demo: bool = false
## Rolled founder archetype id (see BOSS_ORIGINS).
var boss_origin: String = ""
## Index into that origin's funds[] for the opening gag.
var opening_fund_idx: int = -1

var projects_pool: Array = []
## Master catalog — never emptied; used to refill pool / recycle templates.
var projects_catalog: Array = []
var events_pool: Array = []
var staff_templates: Array = []
var staff: Array = []
var active: Array = []
var hired_ids: Dictionary = {}
var pending_event: Dictionary = {}
var pending_event_project_id: String = ""
## Layoff → labor arbitration: deferred if another modal is already up.
var pending_layoff_arbitration: bool = false
var pending_layoff_arbitration_ctx: Dictionary = {}
## Smoke / debug: >=0 forces roll chance (1.0 = always). -1 = normal formula.
var layoff_arbitration_chance_override: float = -1.0
## Smoke / debug: >=0 forces per-sales scout chance (1.0 = always). -1 = normal.
var sales_scout_chance_override: float = -1.0
## Persistent lead board: [{id, weeks_left}, ...] — hangs across weeks
var lead_board: Array = []
## Rejected / recently finished project_id -> weeks until eligible again
var lead_cooldown: Dictionary = {}
## Consecutive week-starts with an empty lead board (cozy anti-starve).
var weeks_board_empty: int = 0
## [{id, staff_id, pay, energy_cost, label}] — settle at week end
var active_gigs: Array = []
## [{node_id, staff_id, weeks_left, label, risk, paused}] — R&D in flight; paused keeps weeks_left
var active_rnd: Array = []
var tech_nodes: Array = []
## Completed tech node ids
var unlocked_tech: Dictionary = {}
## Tags unlocked by R&D (e.g. big_data, algorithm)
var unlocked_tags: Dictionary = {}
## Company certification / 资质 0–3
var cert_level: int = 0
var rng := RandomNumberGenerator.new()

var owned_props: Dictionary = {}
var turns_since_event: int = 99
var interview_cache: Array = []
var interview_turn: int = -1

## Soft clock
var clock_paused: bool = false
var time_scale: float = 1.0 ## 0 = paused via scale; also clock_paused
var week_t: float = 0.0 ## 0..1 within current week
var boost_mult: float = 1.0
var boosts_used: Dictionary = {} ## action_id -> true this week
var pending_week_settle: bool = false ## event interrupted week-end settle
var game_ended: bool = false
var _energy_drain_accum: Dictionary = {} ## staff_id -> float
var last_wages_paid: int = 0
var bailouts_left: int = 4 ## 续命次数（透支/拖欠等）
var pending_bailout: bool = false
var low_cash_warned: bool = false
## When false, week clock freezes if nobody is assigned (player can arrange freely).
## ▶ / 倍速会打开；全员空闲时自动关上。
var run_while_idle: bool = false

const LEAD_BOARD_MAX := 4
const LEAD_COOLDOWN_WEEKS := 2
## Per hired sales: chance to scout +1 extra lead at week start (stacks, capped).
const SALES_SCOUT_CHANCE := 0.40
const SALES_SCOUT_BONUS_CAP := 2
## Non-awaiting-payment projects that may run at once (sales auto-accept respects this too).
const MAX_ACTIVE_PROJECTS := 5


func setup(projects: Array, events: Array, staff_data: Dictionary, demo: bool = false, tech_data: Dictionary = {}) -> void:
	rng.randomize()
	is_demo = demo
	projects_catalog = projects.duplicate(true)
	projects_pool = projects_catalog.duplicate(true)
	events_pool = events.duplicate(true)
	staff_templates = staff_data.get("templates", [])
	tech_nodes = tech_data.get("nodes", []).duplicate(true)
	hired_ids.clear()
	staff.clear()
	active.clear()
	owned_props.clear()
	boss_origin = ""
	opening_fund_idx = -1
	cash = STARTING_CASH
	reputation = 0
	cert_level = 0
	phase = 1
	turn = 1
	max_turns = DEMO_CAMPAIGN_WEEKS if is_demo else FULL_CAMPAIGN_WEEKS
	turns_since_event = 99
	pending_event = {}
	pending_event_project_id = ""
	pending_layoff_arbitration = false
	pending_layoff_arbitration_ctx = {}
	layoff_arbitration_chance_override = -1.0
	sales_scout_chance_override = -1.0
	lead_board.clear()
	lead_cooldown.clear()
	weeks_board_empty = 0
	active_gigs.clear()
	active_rnd.clear()
	unlocked_tech.clear()
	unlocked_tags.clear()
	interview_cache.clear()
	interview_turn = -1
	week_t = 0.0
	boost_mult = 1.0
	boosts_used.clear()
	clock_paused = false
	time_scale = 1.0
	pending_week_settle = false
	game_ended = false
	_energy_drain_accum.clear()
	last_wages_paid = 0
	bailouts_left = 4
	pending_bailout = false
	low_cash_warned = false
	run_while_idle = false
	for t in staff_templates:
		if t["id"] in staff_data.get("starting_staff_ids", []):
			_hire_template(t, false)
	_roll_and_apply_boss_origin()
	_seed_opening_leads()
	message.emit(_t_setup())
	state_changed.emit()


func _t_setup() -> String:
	var origin_tag := boss_origin_label(true)
	if is_demo:
		return "【DEMO】人设「%s」。先接小单全栈干完→回款→再扩招。休闲养成，别急。" % origin_tag
	return "开局人设「%s」。先接小业务练手，回款后再招人做大项目。派活后时间才走。" % origin_tag


func boss_origin_def(origin_id: String = "") -> Dictionary:
	var oid := origin_id if origin_id != "" else boss_origin
	for o in BOSS_ORIGINS:
		if str(o.get("id", "")) == oid:
			return o
	return {}


func boss_origin_label(zh: bool = true) -> String:
	var o := boss_origin_def()
	if o.is_empty():
		return "老板" if zh else "Boss"
	return str(o["zh"] if zh else o["en"])


func opening_fund_story() -> Dictionary:
	var o := boss_origin_def()
	if o.is_empty():
		return {}
	var funds: Array = o.get("funds", [])
	if funds.is_empty() or opening_fund_idx < 0 or opening_fund_idx >= funds.size():
		return {}
	return funds[opening_fund_idx]


func _roll_and_apply_boss_origin() -> void:
	var origin := _pick_weighted_boss_origin()
	if origin.is_empty():
		boss_origin = "office_drone"
		origin = boss_origin_def("office_drone")
	boss_origin = str(origin["id"])
	cash = int(origin.get("cash", STARTING_CASH))
	var funds: Array = origin.get("funds", [])
	opening_fund_idx = rng.randi() % funds.size() if not funds.is_empty() else -1
	for s in staff:
		if not _is_boss_staff(s):
			continue
		s["output"] = int(origin.get("output", s.get("output", 3)))
		s["level"] = int(origin.get("level", s.get("level", 2)))
		s["trait"] = str(origin.get("trait", s.get("trait", "")))
		s["trait_en"] = str(origin.get("trait_en", s.get("trait_en", "")))
		s["boss_origin"] = boss_origin
		s["skills"] = _starting_skills(s)
		break


func _pick_weighted_boss_origin() -> Dictionary:
	var total := 0.0
	for o in BOSS_ORIGINS:
		total += float(o.get("weight", 1))
	if total <= 0.0:
		return BOSS_ORIGINS[0] if not BOSS_ORIGINS.is_empty() else {}
	var roll := rng.randf() * total
	var acc := 0.0
	for o in BOSS_ORIGINS:
		acc += float(o.get("weight", 1))
		if roll <= acc:
			return o
	return BOSS_ORIGINS.back()


func set_time_scale(scale: float) -> void:
	time_scale = clampf(scale, 0.0, 3.0)
	if time_scale <= 0.001:
		clock_paused = true
		run_while_idle = false
	elif not has_pending_event() and not pending_bailout:
		clock_paused = false
		# Explicit speed = player wants the calendar to move even while arranging.
		if not has_anyone_working():
			run_while_idle = true
	clock_tick.emit()


func toggle_pause() -> void:
	if has_pending_event() or pending_bailout:
		return
	if clock_paused or time_scale <= 0.001:
		clock_paused = false
		if time_scale <= 0.001:
			time_scale = 1.0
		# ▶ while idle: allow week to advance (leads / 回款账期).
		if not has_anyone_working():
			run_while_idle = true
	else:
		clock_paused = true
		run_while_idle = false
	clock_tick.emit()


func is_clock_running() -> bool:
	return (
		not game_ended
		and not clock_paused
		and time_scale > 0.001
		and not has_pending_event()
		and not pending_week_settle
		and not pending_bailout
		and _time_should_flow()
	)


func _has_awaiting_payment() -> bool:
	for a in active:
		if a.get("awaiting_payment", false):
			return true
	return false


func has_in_progress_work() -> bool:
	for a in active:
		if not a.get("awaiting_payment", false):
			return true
	return false


## Time flows when people are working, or only awaiting pay, or player forced ▶ while idle.
func _time_should_flow() -> bool:
	if has_anyone_working():
		return true
	# Pure payment wait — calendar must tick or cash never arrives.
	if _has_awaiting_payment() and not has_in_progress_work():
		return true
	return run_while_idle


## Called every frame from main.
func tick(delta: float) -> void:
	if not is_clock_running():
		return
	var step := delta * time_scale / WEEK_DURATION_SEC
	if step <= 0.0:
		return
	_apply_work_delta(step)
	week_t = minf(1.0, week_t + step)
	_check_low_cash_warning()
	clock_tick.emit()
	if week_t >= 1.0:
		_begin_week_end()


func _weekly_wage_bill() -> int:
	var w := 0
	for s in staff:
		w += int(s["wage"])
	return w


func _check_low_cash_warning() -> void:
	var bill := _weekly_wage_bill()
	if bill <= 0:
		return
	if cash >= bill + 8:
		low_cash_warned = false
		return
	if low_cash_warned:
		return
	low_cash_warned = true
	clock_paused = true
	message.emit("⚠ 现金告急（%dk），下周发薪要 %dk。先催款/接单，或等发薪后续命。" % [cash, bill])
	cash_warning.emit(cash)


## Test / capture: instantly finish current week.
func advance_week_for_test() -> void:
	if game_ended:
		return
	if has_pending_event():
		return
	var remain := 1.0 - week_t
	if remain > 0.0:
		_apply_work_delta(remain)
	week_t = 1.0
	_begin_week_end()


func _apply_work_delta(week_frac: float) -> void:
	for a in active:
		if a.get("awaiting_payment", false):
			continue
		## Understaffed projects crawl — casual soft penalty, not a hard fail.
		var crew_pace := project_crew_pace_mult(a)
		for s in staff:
			if s["assigned"] != a["id"]:
				continue
			if int(s["energy"]) <= 0:
				continue
			var out := _effective_output(s) * boost_mult * WORK_PACE * week_frac * crew_pace
			var trait_name := str(s.get("trait", ""))
			if trait_name == "坑货概率" or trait_name == "Chaos intern":
				if rng.randf() < 0.02 * week_frac * 10.0:
					out = -0.3 * week_frac * 10.0
			match s["role"]:
				"dev":
					a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) + out)
				"qa":
					a["progress_qa"] = maxf(0.0, float(a["progress_qa"]) + out)
				"pm", "design":
					a["progress_design"] = maxf(0.0, float(a["progress_design"]) + out)
				"boss":
					# Full-stack founder: covers all tracks (casual solo early game).
					a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) + out)
					a["progress_design"] = maxf(0.0, float(a["progress_design"]) + out * 0.8)
					a["progress_qa"] = maxf(0.0, float(a["progress_qa"]) + out * 0.8)
				"hybrid":
					_apply_hybrid_tracks(a, s, out)
				"ai":
					# Fast codegen; no QA track — cheap speed with quality risk.
					a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) + out)
					a["progress_design"] = maxf(0.0, float(a["progress_design"]) + out * 0.5)
				"sales":
					pass
				_:
					a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) + out * 0.5)
			# Drain ~1 energy over ~1.25 working weeks (gentler burnout).
			var sid := str(s["id"])
			_energy_drain_accum[sid] = float(_energy_drain_accum.get(sid, 0.0)) + week_frac
			if float(_energy_drain_accum[sid]) >= 1.25:
				_energy_drain_accum[sid] = 0.0
				s["energy"] = maxi(0, int(s["energy"]) - 1)
	## Role track full → step off so small crews can rotate (QA done → slot for dev).
	_release_phase_done_crew()


func _begin_week_end() -> void:
	week_t = 1.0
	clock_paused = true
	# Payment delays tick
	for a in active.duplicate():
		if not a.get("awaiting_payment", false):
			continue
		a["payment_delay"] = int(a["payment_delay"]) - 1
		if int(a["payment_delay"]) <= 0:
			_resolve_payment(a)

	# Duration tick + delivery / event
	for a in active.duplicate():
		if a.get("awaiting_payment", false):
			continue
		a["turns_left"] = int(a["turns_left"]) - 1

	# AI hallucination can scrap a project before delivery checks.
	_try_ai_hallucination()

	## Deferred layoff arbitration before normal project events.
	if _try_flush_layoff_arbitration():
		turns_since_event = 0
		pending_week_settle = true
		state_changed.emit()
		return

	var force_ev := _should_force_event()
	for a in active.duplicate():
		if a.get("awaiting_payment", false):
			continue
		if _try_raise_event(a, force_ev):
			turns_since_event = 0
			pending_week_settle = true
			state_changed.emit()
			return
		force_ev = false
		if _project_done(a):
			_resolve_delivery(a)
		elif _try_project_collapse(a):
			pass
		elif int(a["turns_left"]) <= -2:
			_collapse_project(a, "烂尾", "严重延期，项目烂尾：%s。甲方不认账。" % a["raw"]["name"], -2, 0)

	# Awaiting payment: client may ghost before paying
	for a in active.duplicate():
		if not a.get("awaiting_payment", false):
			continue
		if int(a.get("payment_delay", 0)) > 0 and _roll_client_ghost(a, true):
			_collapse_project(a, "跑路", "客户跑路：%s 账期还没到人就失联了。" % a["raw"]["name"], -2, 0)

	turns_since_event += 1
	_finish_week_bookkeeping()


func _finish_week_bookkeeping() -> void:
	pending_week_settle = false
	_settle_side_gigs()
	_settle_rnd()
	## Resolve raises asked in prior weeks before this week's growth marks new ones.
	_resolve_pending_raises()
	# Overtime quality risk
	if boosts_used.has("overtime"):
		for a in active:
			if not a.get("awaiting_payment", false):
				a["quality_risk"] = int(a["quality_risk"]) + 1
		_apply_overtime_energy_end()
		_apply_overtime_staff_growth()
	if boosts_used.has("slack"):
		for s in staff:
			var heal := 1
			if owned_props.has("coffee"):
				heal += 1
			s["energy"] = mini(int(s["max_energy"]), int(s["energy"]) + heal)
		_apply_slack_staff_growth()

	_pay_wages()
	for s in staff:
		if str(s["assigned"]) == "":
			var heal2 := 1
			if owned_props.has("coffee"):
				heal2 += 1
			s["energy"] = mini(int(s["max_energy"]), int(s["energy"]) + heal2)
		if int(s.get("train_pending", 0)) > 0:
			s["train_pending"] = int(s["train_pending"]) - 1
	_apply_prop_weekly_tick()

	boost_mult = 1.0
	boosts_used.clear()
	_energy_drain_accum.clear()
	week_t = 0.0
	turn += 1
	interview_cache.clear()
	interview_turn = -1
	_age_lead_board()
	_tick_lead_cooldowns()
	## Base: 1/week; hired sales still bump baseline to 2. Late campaign nudges barren boards.
	var inbound := 2 if _has_role("sales") else 1
	if turn >= (7 if is_demo else 12) and inbound < 2 and rng.randf() < 0.55:
		inbound = 2
	## Extra scout leads: each hired sales may dig up +1 (stacks, capped).
	inbound += _roll_sales_scout_extra_leads()
	_add_leads(inbound)
	_ensure_lead_board_fed()
	if turn >= (6 if is_demo else 10):
		phase = 2

	week_ended.emit(turn - 1)
	message.emit("—— 第 %d 周开始 ——" % turn)

	if cash < 0:
		if bailouts_left > 0:
			pending_bailout = true
			clock_paused = true
			message.emit("资金链断裂边缘！还可续命 %d 次。" % bailouts_left)
			bailout_needed.emit(-cash, bailouts_left)
			state_changed.emit()
			return
		game_ended = true
		game_over.emit(false, "资金链在回款前断裂（续命已用尽）")
		state_changed.emit()
		return
	if turn > max_turns:
		game_ended = true
		var msg := "DEMO 结束，现金 %dk。完整版敬请加入愿望单！" % cash if is_demo else "%d 周结束，现金 %dk" % [max_turns, cash]
		game_over.emit(cash > 0, msg)
		state_changed.emit()
		return

	clock_paused = false
	if time_scale <= 0.001:
		time_scale = 1.0
	_try_sales_auto_accept()
	_try_loyal_volunteers()
	# New week: hold calendar until someone is assigned (unless only awaiting pay).
	if not has_anyone_working() and not (_has_awaiting_payment() and not has_in_progress_work()):
		run_while_idle = false
		message.emit("本周待命 — 派活后时间才会走（或点 ▶ 空转一周）")
	state_changed.emit()


## 资金告急续命：loan 透支 / delay 拖欠工资 / give_up 认栽
func resolve_bailout(choice: String) -> void:
	if not pending_bailout or game_ended:
		return
	match choice:
		"loan":
			cash += 60
			reputation = maxi(-5, reputation - 1)
			bailouts_left -= 1
			message.emit("老板信用卡透支 +60k（口碑-1）。剩余续命 %d。" % bailouts_left)
		"delay":
			cash += last_wages_paid
			for s in staff:
				s["energy"] = maxi(0, int(s["energy"]) - 2)
			reputation = maxi(-5, reputation - 1)
			bailouts_left -= 1
			message.emit("本周工资先欠着 +%dk，全员疲惫。剩余续命 %d。" % [last_wages_paid, bailouts_left])
		"cut":
			# 开掉当前工资最高且非唯一员工
			if staff.size() <= 2:
				message.emit("人太少，裁不了——改选透支或拖欠。")
				return
			var best_i := 0
			var best_w := -1
			for i in range(staff.size()):
				if int(staff[i]["wage"]) > best_w:
					best_w = int(staff[i]["wage"])
					best_i = i
			var gone: Dictionary = staff[best_i]
			var gid := str(gone["id"])
			staff.remove_at(best_i)
			hired_ids.erase(gid)
			cash += best_w * 2
			bailouts_left -= 1
			message.emit("忍痛裁掉 %s，省下现金流 +%dk。剩余续命 %d。" % [gone["name"], best_w * 2, bailouts_left])
		"give_up":
			pending_bailout = false
			game_ended = true
			game_over.emit(false, "放弃挣扎，公司倒闭")
			state_changed.emit()
			return
		_:
			return
	pending_bailout = false
	if cash < 0:
		if bailouts_left > 0:
			pending_bailout = true
			bailout_needed.emit(-cash, bailouts_left)
			state_changed.emit()
			return
		game_ended = true
		game_over.emit(false, "资金链在回款前断裂（续命已用尽）")
		state_changed.emit()
		return
	clock_paused = false
	if time_scale <= 0.001:
		time_scale = 1.0
	low_cash_warned = false
	if _try_flush_layoff_arbitration():
		state_changed.emit()
		return
	state_changed.emit()


func _apply_overtime_energy_end() -> void:
	for s in staff:
		if str(s["assigned"]) == "":
			continue
		var loss := 1
		var trait_name := str(s.get("trait", ""))
		if trait_name == "肝" or trait_name == "Crunch tolerant":
			loss = 0 if rng.randf() < 0.5 else 1
		s["energy"] = maxi(0, int(s["energy"]) - loss)


## Mid-week boosts (not end-turn gates). Once each per week.
## overtime ↔ slack are mutually exclusive for the week.
func use_boost(action: String, target_staff_id: String = "") -> bool:
	if has_pending_event():
		message.emit("请先处理当前事件")
		return false
	if game_ended:
		return false
	if boosts_used.has(action) and action != "train":
		message.emit("本周已经用过这个了")
		return false
	if action == "overtime" and boosts_used.has("slack"):
		message.emit("本周已放羊，不能再加班")
		return false
	if action == "slack" and boosts_used.has("overtime"):
		message.emit("本周已加班，不能再放羊")
		return false
	match action:
		"overtime":
			boost_mult = 1.25
			boosts_used["overtime"] = true
			message.emit("加成：加班中（产出↑；周末结算忠诚/秃头/病）")
		"collect":
			## Fail: no reputation hit, does not consume weekly use (retry OK).
			if not _try_collect_payment():
				message.emit("没有待回款可催")
				return false
			boosts_used["collect"] = true
			reputation = maxi(-5, reputation - 1)
			message.emit("加成：催款成功（口碑−1）")
		"train":
			var s := _find_staff(target_staff_id)
			if s.is_empty():
				for cand in staff:
					s = cand
					if str(cand["assigned"]) != "":
						break
			if s.is_empty():
				message.emit("没人可培训")
				return false
			if cash < 4:
				message.emit("培训费不够（4k）")
				return false
			if boosts_used.has("train"):
				message.emit("本周已培训过")
				return false
			cash -= 4
			s["train_pending"] = int(s.get("train_pending", 0)) + 1
			boosts_used["train"] = true
			_apply_train_growth(s)
		"slack":
			boost_mult = 0.55
			boosts_used["slack"] = true
			message.emit("加成：放羊（进度慢，周末回血+忠诚）")
		_:
			message.emit("未知加成")
			return false
	state_changed.emit()
	return true


func boost_available(action: String) -> bool:
	if boosts_used.has(action):
		return false
	## overtime ↔ slack mutual exclusion
	if action == "overtime" and boosts_used.has("slack"):
		return false
	if action == "slack" and boosts_used.has("overtime"):
		return false
	return true


func _hire_template(t: Dictionary, pay_signing: bool) -> bool:
	if hired_ids.has(t["id"]):
		return false
	if pay_signing and cash < int(t["wage"]):
		## Caller (hire_by_id) emits the detailed cash message.
		return false
	if pay_signing:
		cash -= int(t["wage"])
	hired_ids[t["id"]] = true
	var max_e := int(t["energy"])
	if owned_props.has("fish_tank"):
		max_e += 1
	var entry := {
		"id": t["id"],
		"name": t["name"],
		"name_en": t.get("name_en", t["name"]),
		"role": t["role"],
		"sprite": str(t.get("sprite", "")),
		"level": int(t.get("level", 1)),
		"output": int(t["output"]),
		"wage": int(t["wage"]),
		"energy": max_e,
		"max_energy": max_e,
		"trait": str(t.get("trait", "")),
		"trait_en": str(t.get("trait_en", "")),
		"assigned": "",
		"manual_idle": str(t.get("role", "")) != "boss" and str(t.get("id", "")) != "S00",
		"train_pending": 0,
		"loyalty": _starting_loyalty(t),
		"skills": _starting_skills(t),
		"overtime_count": 0,
		"bald": false,
		"ailment": "",
		"raise_pending": false,
		"raise_weeks": 0,
		"hired_turn": turn,
	}
	if t.has("hybrid_tracks"):
		entry["hybrid_tracks"] = (t["hybrid_tracks"] as Array).duplicate()
	staff.append(entry)
	## Success copy is owned by hire_by_id / UI toast — keep log light.
	message.emit("入职：%s" % str(t.get("name", "")))
	state_changed.emit()
	return true


## Hire pool gate: templates may set unlock_phase (same scale as events / AI leads).
## phase 2 unlocks at turn >= 10 (full) / turn >= 6 (demo) — mid/late campaign.
func hire_template_unlocked(t: Dictionary) -> bool:
	return int(t.get("unlock_phase", 1)) <= phase


## True when AI avatar templates can enter the interview pool.
func ai_hire_unlocked() -> bool:
	for t in staff_templates:
		if str(t.get("role", "")) != "ai":
			continue
		if hire_template_unlocked(t):
			return true
	return false


func available_hires() -> Array:
	var out: Array = []
	for t in staff_templates:
		if hired_ids.has(t["id"]):
			continue
		if not hire_template_unlocked(t):
			continue
		out.append(t)
	return out


func interview_candidates() -> Array:
	if interview_turn == turn and not interview_cache.is_empty():
		return interview_cache
	var pool: Array = available_hires()
	interview_cache = _weighted_interview_pick(pool, mini(3, pool.size()))
	interview_turn = turn
	return interview_cache


## level 1/2/3 → junior/mid/senior (UI maps via lang).
func staff_tier_key(level: int) -> String:
	match clampi(level, 1, 3):
		1:
			return "junior"
		3:
			return "senior"
		_:
			return "mid"


func _interview_weight(t: Dictionary) -> float:
	var lv := int(t.get("level", 1))
	var role := str(t.get("role", ""))
	var w := 1.0
	if phase >= 2:
		if lv >= 3:
			w = 1.6
		elif role == "hybrid":
			w = 1.4
		elif role == "ai":
			w = 1.15
		elif lv == 1:
			w = 0.85
	else:
		# Early studio: juniors/mids common; seniors rare. AI gated by unlock_phase.
		if lv >= 3:
			w = 0.35
		elif role == "hybrid":
			w = 0.55
		elif lv == 1:
			w = 1.35
	return w


func _weighted_interview_pick(pool: Array, count: int) -> Array:
	var remaining: Array = pool.duplicate()
	var picked: Array = []
	for _i in range(count):
		if remaining.is_empty():
			break
		var total := 0.0
		var weights: Array = []
		for t in remaining:
			var w := _interview_weight(t)
			weights.append(w)
			total += w
		if total <= 0.0:
			remaining.shuffle()
			picked.append(remaining.pop_front())
			continue
		var roll := rng.randf() * total
		var acc := 0.0
		var idx := 0
		for j in range(remaining.size()):
			acc += float(weights[j])
			if roll <= acc:
				idx = j
				break
		picked.append(remaining[idx])
		remaining.remove_at(idx)
	return picked


func _apply_hybrid_tracks(a: Dictionary, s: Dictionary, out: float) -> void:
	var tracks: Array = s.get("hybrid_tracks", [])
	if tracks.is_empty():
		a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) + out * 0.65)
		return
	var share := out * 0.65
	for track in tracks:
		match str(track):
			"dev":
				a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) + share)
			"qa":
				a["progress_qa"] = maxf(0.0, float(a["progress_qa"]) + share)
			"pm", "design":
				a["progress_design"] = maxf(0.0, float(a["progress_design"]) + share)
			_:
				a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) + share * 0.5)


## Weekly check: assigned AI may hallucinate and scrap the project.
func _try_ai_hallucination() -> void:
	for s in staff:
		if str(s.get("role", "")) != "ai":
			continue
		var pid := str(s.get("assigned", ""))
		if pid == "" or pid.begins_with("gig:") or pid.begins_with("rnd:"):
			continue
		var a := _find_active(pid)
		if a.is_empty() or a.get("awaiting_payment", false):
			continue
		var chance := 0.10
		for other in staff:
			if str(other.get("assigned", "")) != pid:
				continue
			match str(other.get("role", "")):
				"qa":
					chance -= 0.04
				"boss":
					chance -= 0.02
		chance = maxf(0.03, chance)
		if rng.randf() >= chance:
			continue
		var pname := str(a["raw"]["name"])
		_collapse_project(
			a,
			"幻觉",
			"数字人幻觉：把生产库当测试环境清了，项目报废：%s。" % pname,
			-2,
			0
		)
		# One scrap per week settle is enough drama.
		return


func hire_by_id(id: String) -> Dictionary:
	for t in staff_templates:
		if str(t["id"]) != id:
			continue
		if hired_ids.has(id):
			var msg := "已经入职过了：%s" % str(t.get("name", id))
			message.emit(msg)
			return {"ok": false, "code": "already", "zh": msg, "en": "Already on payroll: %s" % str(t.get("name_en", t.get("name", id)))}
		if not hire_template_unlocked(t):
			var locked_zh := "数字人招聘尚未解锁——工作室进入中期后再说" if str(t.get("role", "")) == "ai" else "该候选人尚未解锁"
			var locked_en := "AI hire unlocks mid-game" if str(t.get("role", "")) == "ai" else "Candidate not unlocked yet"
			message.emit(locked_zh)
			return {"ok": false, "code": "locked", "zh": locked_zh, "en": locked_en}
		var wage := int(t.get("wage", 0))
		if cash < wage:
			var cash_zh := "现金不足：签约需 %dk（现有 %dk）" % [wage, cash]
			var cash_en := "Need %dk to sign (have %dk)" % [wage, cash]
			message.emit(cash_zh)
			return {"ok": false, "code": "cash", "zh": cash_zh, "en": cash_en, "need": wage, "have": cash}
		if _hire_template(t, true):
			interview_cache.clear()
			interview_turn = -1
			var nm := str(t.get("name", id))
			var nm_en := str(t.get("name_en", nm))
			var trait_zh := str(t.get("trait", ""))
			var trait_en := str(t.get("trait_en", trait_zh))
			return {
				"ok": true,
				"code": "ok",
				"id": id,
				"name": nm,
				"name_en": nm_en,
				"role": str(t.get("role", "")),
				"wage": wage,
				"zh": "入职：%s「%s」· 签约 −%dk" % [nm, trait_zh, wage],
				"en": "Joined: %s 「%s」· sign −%dk" % [nm_en, trait_en, wage],
			}
		message.emit("录用失败")
		return {"ok": false, "code": "fail", "zh": "录用失败", "en": "Hire failed"}
	message.emit("找不到该候选人")
	return {"ok": false, "code": "missing", "zh": "找不到该候选人", "en": "Candidate not found"}


## One week wage for humans; AI digital avatars cost 0 (no severance).
func severance_for_staff(s: Dictionary) -> int:
	if str(s.get("role", "")) == "ai":
		return 0
	return maxi(1, int(s.get("wage", 1)))


## Voluntary layoff: pay 1 week severance (0 for AI), -1 rep. Cannot fire the boss.
## Player-initiated only — may roll labor arbitration (E18). Voluntary resign does not.
func fire_staff(staff_id: String) -> bool:
	if game_ended or has_pending_event() or pending_bailout:
		message.emit("现在不方便谈裁员")
		return false
	var idx := -1
	for i in range(staff.size()):
		if str(staff[i]["id"]) == staff_id:
			idx = i
			break
	if idx < 0:
		return false
	var s: Dictionary = staff[idx]
	if str(s.get("role", "")) == "boss" or str(s["id"]) == "S00":
		message.emit("你裁不掉自己——工作室还得有人撑着")
		return false
	if staff.size() <= 1:
		message.emit("只剩一人了，裁不了")
		return false
	var is_ai := str(s.get("role", "")) == "ai"
	var severance := severance_for_staff(s)
	if severance > 0 and cash < severance:
		message.emit("遣散费不够（需要 %dk，约一周工资）" % severance)
		return false
	## Snapshot before removal — arbitration needs name / loyalty / tenure.
	var snap := {
		"id": str(s.get("id", "")),
		"name": str(s.get("name", "")),
		"name_en": str(s.get("name_en", s.get("name", ""))),
		"role": str(s.get("role", "")),
		"loyalty": int(s.get("loyalty", 60)),
		"level": int(s.get("level", 1)),
		"hired_turn": int(s.get("hired_turn", turn)),
	}
	_cancel_gig_for_staff(staff_id)
	_pause_rnd_for_staff(staff_id)
	if severance > 0:
		cash -= severance
	reputation = maxi(-5, reputation - 1)
	var sname := str(s["name"])
	hired_ids.erase(staff_id)
	staff.remove_at(idx)
	interview_cache.clear()
	interview_turn = -1
	if is_ai:
		message.emit("数字人注销：%s（无遣散费，口碑-1）" % sname)
	else:
		message.emit("主动裁员：%s 领走遣散费 %dk（口碑-1）。下周工资轻松一点。" % [sname, severance])
	_maybe_trigger_layoff_arbitration(snap)
	state_changed.emit()
	return true


## Base ~30%; loyalty / tenure / senior bumps. AI never files.
func _layoff_arbitration_chance(snap: Dictionary) -> float:
	if layoff_arbitration_chance_override >= 0.0:
		return clampf(layoff_arbitration_chance_override, 0.0, 1.0)
	if str(snap.get("role", "")) == "ai":
		return 0.0
	var chance := 0.30
	var loy := int(snap.get("loyalty", 60))
	if loy >= 75:
		chance += 0.10
	elif loy >= 60:
		chance += 0.05
	elif loy < 35:
		chance -= 0.05
	var tenure := maxi(0, turn - int(snap.get("hired_turn", turn)))
	if tenure >= 6:
		chance += 0.08
	elif tenure >= 3:
		chance += 0.04
	## Senior / backbone
	if int(snap.get("level", 1)) >= 3:
		chance += 0.08
	elif int(snap.get("level", 1)) >= 2:
		chance += 0.03
	return clampf(chance, 0.15, 0.55)


func _maybe_trigger_layoff_arbitration(snap: Dictionary) -> void:
	var chance := _layoff_arbitration_chance(snap)
	if chance <= 0.0:
		return
	if chance < 1.0 and rng.randf() >= chance:
		return
	if has_pending_event() or pending_bailout:
		pending_layoff_arbitration = true
		pending_layoff_arbitration_ctx = snap.duplicate(true)
		message.emit("仲裁函先压着——手头事忙完再看 / Arbitration notice queued.")
		return
	_raise_layoff_arbitration(snap)


func _find_event_by_id(eid: String) -> Dictionary:
	for raw_e in events_pool:
		if typeof(raw_e) != TYPE_DICTIONARY:
			continue
		if str(raw_e.get("id", "")) == eid:
			return raw_e
	return {}


func _raise_layoff_arbitration(snap: Dictionary) -> bool:
	var raw := _find_event_by_id("E18")
	if raw.is_empty() or not _event_is_valid(raw):
		return false
	var e: Dictionary = raw.duplicate(true)
	var nm := str(snap.get("name", "前同事"))
	var nm_en := str(snap.get("name_en", nm))
	e["body"] = str(e.get("body", "")).replace("{name}", nm)
	e["body_en"] = str(e.get("body_en", "")).replace("{name}", nm_en)
	pending_event = e
	pending_event_project_id = ""
	pending_layoff_arbitration = false
	pending_layoff_arbitration_ctx = {}
	clock_paused = true
	turns_since_event = 0
	event_raised.emit(pending_event, "")
	return true


## Pop deferred arbitration when the modal lane is free.
func _try_flush_layoff_arbitration() -> bool:
	if not pending_layoff_arbitration:
		return false
	if game_ended or has_pending_event() or pending_bailout:
		return false
	var ctx: Dictionary = pending_layoff_arbitration_ctx.duplicate(true)
	if not _raise_layoff_arbitration(ctx):
		## Keep flag so a later week can retry if E18 data was missing momentarily.
		pending_layoff_arbitration = true
		pending_layoff_arbitration_ctx = ctx
		return false
	return true


func can_fire_staff(staff_id: String) -> bool:
	if game_ended or has_pending_event() or pending_bailout:
		return false
	var s := _find_staff(staff_id)
	if s.is_empty():
		return false
	if str(s.get("role", "")) == "boss" or str(s["id"]) == "S00":
		return false
	if staff.size() <= 1:
		return false
	var sev := severance_for_staff(s)
	return sev <= 0 or cash >= sev


## After skill/level/output growth: staff may politely ask for a raise (not AI/boss).
func _mark_raise_pending(s: Dictionary, reason_zh: String = "", reason_en: String = "") -> void:
	_ensure_staff_growth_fields(s)
	var role := str(s.get("role", ""))
	if role == "boss" or str(s.get("id", "")) == "S00":
		return
	## Digital agents don't ask for raises the same way.
	if role == "ai":
		return
	var was_pending := bool(s.get("raise_pending", false))
	s["raise_pending"] = true
	if was_pending:
		return
	s["raise_weeks"] = 0
	var nm := str(s["name"])
	var nm_en := str(s.get("name_en", nm))
	var why_zh := reason_zh if reason_zh != "" else "变强了"
	var why_en := reason_en if reason_en != "" else "grew"
	message.emit("%s %s，想谈谈加薪（人事里点「加薪」） / %s %s — asks for a raise (Team → Raise)." % [nm, why_zh, nm_en, why_en])
	state_changed.emit()


func raise_bump_amount(s: Dictionary) -> int:
	var wage := int(s.get("wage", 1))
	## +1~2 typically, or ~20% rounded (whichever feels fair, capped cozy).
	var pct := maxi(1, int(round(float(wage) * 0.2)))
	return clampi(pct, 1, 2)


func can_approve_raise(staff_id: String) -> bool:
	if game_ended or has_pending_event() or pending_bailout:
		return false
	var s := _find_staff(staff_id)
	if s.is_empty():
		return false
	if str(s.get("role", "")) == "boss" or str(s.get("id", "")) == "S00":
		return false
	if str(s.get("role", "")) == "ai":
		return false
	return bool(s.get("raise_pending", false))


func approve_raise(staff_id: String) -> bool:
	if not can_approve_raise(staff_id):
		message.emit("现在不用加薪 / No raise needed right now.")
		return false
	var s := _find_staff(staff_id)
	var bump := raise_bump_amount(s)
	s["wage"] = int(s["wage"]) + bump
	s["raise_pending"] = false
	s["raise_weeks"] = 0
	_adjust_loyalty(s, 10)
	var nm := str(s["name"])
	var nm_en := str(s.get("name_en", nm))
	message.emit("给 %s 加薪 +%dk（周薪 %dk，忠诚↑） / Raised %s +%dk (wage %dk, loyalty↑)." % [
		nm, bump, int(s["wage"]), nm_en, bump, int(s["wage"])
	])
	state_changed.emit()
	return true


func _resolve_pending_raises() -> void:
	## Copy ids first — resign mutates staff array.
	var ids: PackedStringArray = []
	for s in staff:
		if bool(s.get("raise_pending", false)):
			ids.append(str(s["id"]))
	for sid in ids:
		var s := _find_staff(sid)
		if s.is_empty():
			continue
		var role := str(s.get("role", ""))
		if role == "boss" or sid == "S00" or role == "ai":
			s["raise_pending"] = false
			s["raise_weeks"] = 0
			continue
		s["raise_weeks"] = int(s.get("raise_weeks", 0)) + 1
		var weeks := int(s["raise_weeks"])
		var loy := staff_loyalty(s)
		## Cozy: first ignored week is a soft reminder only.
		if weeks <= 1:
			message.emit("%s 还在等加薪（已 %d 周） / %s still waiting on a raise (%d wk)." % [
				s["name"], weeks, s.get("name_en", s["name"]), weeks
			])
			continue
		## 12–25%: stacks with ignored weeks + low loyalty.
		var chance := 0.12 + float(weeks - 1) * 0.04
		if loy < 50:
			chance += 0.05
		if loy < 30:
			chance += 0.04
		chance = clampf(chance, 0.12, 0.25)
		if rng.randf() < chance:
			_staff_resign(sid, weeks)
		else:
			message.emit("%s 叹气：加薪再拖一周…（风险↑） / %s sighs — raise still pending (risk↑)." % [
				s["name"], s.get("name_en", s["name"])
			])


## Quit like fire but no severance; light rep ding. Cannot resign boss.
func _staff_resign(staff_id: String, weeks_waited: int = 1) -> void:
	var idx := -1
	for i in range(staff.size()):
		if str(staff[i]["id"]) == staff_id:
			idx = i
			break
	if idx < 0:
		return
	var s: Dictionary = staff[idx]
	if str(s.get("role", "")) == "boss" or str(s["id"]) == "S00":
		return
	_cancel_gig_for_staff(staff_id)
	## Free from active projects.
	s["assigned"] = ""
	var sname := str(s["name"])
	var sname_en := str(s.get("name_en", sname))
	hired_ids.erase(staff_id)
	staff.remove_at(idx)
	interview_cache.clear()
	interview_turn = -1
	## Optional light reputation hit (cozy, not punishing).
	if weeks_waited >= 3:
		reputation = maxi(-5, reputation - 1)
		message.emit("%s 因加薪无望离职了（等了 %d 周，口碑-1） / %s quit over unpaid raise (%d wk, rep-1)." % [
			sname, weeks_waited, sname_en, weeks_waited
		])
	else:
		message.emit("%s 礼貌离职：想加点薪水没谈拢（无遣散费） / %s left politely — raise never came (no severance)." % [
			sname, sname_en
		])
	state_changed.emit()


func current_offers() -> Array:
	## Project dicts on the lead board, with `_weeks_left` for UI.
	var out: Array = []
	var keep: Array = []
	for lead in lead_board:
		var p := _find_pool_project(str(lead["id"]))
		if p.is_empty():
			continue
		keep.append(lead)
		var view: Dictionary = p.duplicate(true)
		view["_weeks_left"] = int(lead["weeks_left"])
		view["_grey"] = bool(p.get("grey", false))
		view["_seal_risk"] = float(p.get("seal_risk", 0.0))
		out.append(view)
	lead_board = keep
	return out


func _seed_opening_leads() -> void:
	# Solo open: two small (stage 1) leads only.
	_add_leads(2, true, 1)


func _find_pool_project(project_id: String) -> Dictionary:
	for p in projects_pool:
		if str(p["id"]) == project_id:
			return p
	return {}


func _lead_board_ids() -> Dictionary:
	var ids := {}
	for lead in lead_board:
		ids[str(lead["id"])] = true
	return ids


func _offer_stage_cap() -> int:
	## Bad reputation locks premium work; rebuild trust for mid/late stages.
	if reputation < 0:
		return 1
	if reputation >= 2 or staff.size() >= 4:
		return 3
	if reputation >= 1 or staff.size() >= 2:
		return 2
	return 1


func _eligible_lead_candidates(max_stage: int = -1, include_grey: bool = false, relax: int = 0) -> Array:
	if max_stage < 0:
		max_stage = _offer_stage_cap()
	if relax >= 1:
		max_stage = maxi(max_stage, 3)
	var on_board := _lead_board_ids()
	var active_ids := {}
	for a in active:
		active_ids[str(a["id"])] = true
	var offers: Array = []
	for p in projects_pool:
		var pid := str(p["id"])
		if active_ids.has(pid) or on_board.has(pid):
			continue
		if relax < 4 and lead_cooldown.has(pid) and int(lead_cooldown[pid]) > 0:
			continue
		var is_grey := bool(p.get("grey", false))
		if is_grey and not include_grey:
			continue
		if (not is_grey) and include_grey:
			continue
		if not is_grey and relax < 3 and int(p.get("reputation_need", 0)) > reputation:
			continue
		if not is_grey and relax < 2 and int(p.get("min_cert", 0)) > cert_level:
			continue
		if not is_grey and relax < 2 and not _lead_tag_unlocked(p):
			continue
		if not is_grey and int(p.get("stage", 2)) > max_stage:
			continue
		if not is_grey and relax < 3 and phase < 2 and ("AI" in p.get("tags", [])):
			continue
		offers.append(p)
	return offers


func _lead_tag_unlocked(p: Dictionary) -> bool:
	var need := str(p.get("need_tag", ""))
	if need == "":
		return true
	return unlocked_tags.has(need)


func _grey_channel_open() -> bool:
	## Grey is a spicy side path — rare unless reputation is bad or the board is starving.
	if reputation <= -2:
		return true
	if reputation <= 0 and lead_board.is_empty() and cash < 20 and not has_in_progress_work():
		return true
	## Last resort only after multiple empty weeks.
	if lead_board.is_empty() and weeks_board_empty >= 2:
		return true
	return false


func _roll_lead_lifetime() -> int:
	return 3 if rng.randf() < 0.55 else 2


func _sync_pool_from_catalog() -> void:
	## Restore any catalog templates permanently removed by older accept logic.
	var have: Dictionary = {}
	for p in projects_pool:
		have[str(p["id"])] = true
	for p in projects_catalog:
		var pid := str(p["id"])
		if not have.has(pid):
			projects_pool.append(p.duplicate(true))
			have[pid] = true


func _pick_candidates_relaxed(max_stage: int, want_n: int) -> Array:
	## Soften filters stepwise until we can fill the board.
	## Grey jobs only enter at the last relax steps (not every open channel).
	_sync_pool_from_catalog()
	var out: Array = []
	for relax in range(0, 5):
		out = _eligible_lead_candidates(max_stage, false, relax)
		if out.size() >= want_n:
			break
		## Only mix grey when truly stuck (relax 4) or channel open at relax 3+.
		if relax >= 4 or (relax >= 3 and _grey_channel_open()):
			var greys := _eligible_lead_candidates(max_stage, true, relax)
			for g in greys:
				out.append(g)
			if out.size() >= want_n:
				break
	if out.is_empty():
		out = _spawn_recycled_similar_leads(maxi(1, want_n))
	return out


func _spawn_recycled_similar_leads(count: int) -> Array:
	## Cozy refill: clone finished/catalog work as "熟客单" when nothing else is eligible.
	var spawned: Array = []
	var sources: Array = projects_catalog.duplicate()
	sources.shuffle()
	var on_board := _lead_board_ids()
	var active_ids := {}
	for a in active:
		active_ids[str(a["id"])] = true
	for src in sources:
		if spawned.size() >= count:
			break
		if bool(src.get("grey", false)):
			continue
		var base_id := str(src["id"])
		if active_ids.has(base_id):
			continue
		var rid := "R_%s_%d_%d" % [base_id, turn, rng.randi() % 900 + 100]
		if on_board.has(rid):
			continue
		var copy: Dictionary = src.duplicate(true)
		copy["id"] = rid
		copy["name"] = "%s · 熟客单" % str(src.get("name", "项目"))
		copy["name_en"] = "%s · Repeat" % str(src.get("name_en", src.get("name", "Job")))
		copy["reputation_need"] = mini(int(src.get("reputation_need", 0)), maxi(0, reputation))
		copy["min_cert"] = 0
		copy["need_tag"] = ""
		copy["stage"] = mini(int(src.get("stage", 1)), maxi(1, _offer_stage_cap()))
		copy["recycled"] = true
		copy["pitch"] = "老客户又来了：「上次挺好，再帮我们做一版？」"
		copy["pitch_en"] = "A familiar client: \"Last time was fine — another round?\""
		projects_pool.append(copy)
		spawned.append(copy)
	return spawned


func _add_leads(count: int, silent: bool = false, max_stage: int = -1) -> void:
	if count <= 0:
		return
	var room := LEAD_BOARD_MAX - lead_board.size()
	if room <= 0:
		return
	var n := mini(count, room)
	var candidates := _pick_candidates_relaxed(max_stage, n)
	## Occasional grey flavor — uncommon even when channel is open.
	var grey_chance := 0.12 if reputation <= -1 else 0.05
	if reputation <= -2:
		grey_chance = 0.20
	if _grey_channel_open() and rng.randf() < grey_chance and n > 0:
		var greys := _eligible_lead_candidates(max_stage, true, 2)
		if not greys.is_empty():
			greys.shuffle()
			_push_lead(greys[0], silent)
			n -= 1
			candidates = _pick_candidates_relaxed(max_stage, n)
	## Prefer legitimate work when filling remaining slots.
	var legit: Array = []
	var grey_rest: Array = []
	for p in candidates:
		if bool(p.get("grey", false)):
			grey_rest.append(p)
		else:
			legit.append(p)
	candidates = legit if not legit.is_empty() else grey_rest
	if candidates.is_empty() or n <= 0:
		return
	candidates.shuffle()
	var added := 0
	var seen: Dictionary = {}
	for p in candidates:
		if added >= n:
			break
		var pid := str(p["id"])
		if seen.has(pid):
			continue
		seen[pid] = true
		_push_lead(p, silent)
		added += 1


## After aging/refill: never leave the board empty for multiple weeks while game runs.
func _ensure_lead_board_fed() -> void:
	if game_ended:
		return
	if lead_board.is_empty():
		weeks_board_empty += 1
	else:
		weeks_board_empty = 0
		return
	var need := 1
	if weeks_board_empty >= 2 or turn >= (6 if is_demo else 10):
		need = 2
	_add_leads(need, false, -1)
	if lead_board.is_empty():
		## Last resort: clear cooldowns and recycle.
		lead_cooldown.clear()
		_sync_pool_from_catalog()
		var emergency := _spawn_recycled_similar_leads(2)
		for p in emergency:
			_push_lead(p, false)
	if not lead_board.is_empty():
		weeks_board_empty = 0
		message.emit("线索回暖：新单又挂上板了 / Leads returned to the board.")


func _push_lead(p: Dictionary, silent: bool = false) -> void:
	if lead_board.size() >= LEAD_BOARD_MAX:
		return
	if _lead_board_ids().has(str(p["id"])):
		return
	var life := _roll_lead_lifetime()
	if bool(p.get("grey", false)):
		life = mini(life, 2)
	lead_board.append({
		"id": str(p["id"]),
		"weeks_left": life,
	})
	leads_arrived.emit(1)
	if silent:
		return
	if bool(p.get("grey", false)):
		message.emit("⚠ 灰产线索：%s（暴利，有查封风险）" % p["name"])
	else:
		message.emit("新线索：%s（挂板 %d 周）" % [p["name"], life])


func _age_lead_board() -> void:
	var kept: Array = []
	for lead in lead_board:
		var left := int(lead["weeks_left"]) - 1
		if left <= 0:
			var p := _find_pool_project(str(lead["id"]))
			var pname := str(p.get("name", lead["id"])) if not p.is_empty() else str(lead["id"])
			message.emit("线索过期：%s" % pname)
			continue
		lead["weeks_left"] = left
		kept.append(lead)
	lead_board = kept


func _tick_lead_cooldowns() -> void:
	var next: Dictionary = {}
	for pid in lead_cooldown.keys():
		var left := int(lead_cooldown[pid]) - 1
		if left > 0:
			next[pid] = left
	lead_cooldown = next


func _remove_from_lead_board(project_id: String) -> void:
	var kept: Array = []
	for lead in lead_board:
		if str(lead["id"]) != project_id:
			kept.append(lead)
	lead_board = kept


## After a job leaves active: short cooldown then template can return as a lead.
func _recycle_finished_project(project_id: String, weeks: int = 2) -> void:
	if project_id == "":
		return
	lead_cooldown[project_id] = maxi(int(lead_cooldown.get(project_id, 0)), weeks)
	_sync_pool_from_catalog()


func accept_project(project_id: String, sales_staff_id: String = "") -> bool:
	if working_project_count() >= MAX_ACTIVE_PROJECTS:
		message.emit("并行项目已满（最多 %d 个） / Pipeline full (max %d active)" % [MAX_ACTIVE_PROJECTS, MAX_ACTIVE_PROJECTS])
		return false
	for i in range(projects_pool.size()):
		var p: Dictionary = projects_pool[i]
		if p["id"] != project_id:
			continue
		## Keep template in pool — eligibility skips active ids. (Old bug: remove_at emptied late game.)
		active.append({
			"id": p["id"],
			"raw": p.duplicate(true),
			"progress_design": 0.0,
			"progress_dev": 0.0,
			"progress_qa": 0.0,
			"quality_risk": 0,
			"turns_left": int(p["duration"]),
			"payment_delay": int(p["payment_delay"]),
			"awaiting_payment": false,
		})
		_remove_from_lead_board(project_id)
		lead_cooldown.erase(project_id)
		var sales_s := _find_staff(sales_staff_id) if sales_staff_id != "" else {}
		if not sales_s.is_empty():
			_adjust_loyalty(sales_s, 3)
			if bool(p.get("grey", false)):
				message.emit("%s 摸到灰产线索并接了：%s — 暴利但危险。" % [sales_s["name"], p["name"]])
			else:
				message.emit("%s 主动谈下了单：%s" % [sales_s["name"], p["name"]])
		elif bool(p.get("grey", false)):
			message.emit("接了灰产单：%s — 暴利，但可能被查封。做完之前别声张。" % p["name"])
		else:
			message.emit("接单：%s" % p["name"])
		if reputation < 0 and int(p.get("stage", 1)) <= 1:
			message.emit("口碑偏糟：高级正规单暂时不会找上门。")
		_try_loyal_volunteers()
		state_changed.emit()
		return true
	return false


func reject_project(project_id: String) -> void:
	var p := _find_pool_project(project_id)
	if p.is_empty():
		return
	if p.get("reject_cost", "") == "商务心情差":
		for s in staff:
			if s["role"] == "sales":
				s["energy"] = maxi(0, int(s["energy"]) - 1)
	_remove_from_lead_board(project_id)
	lead_cooldown[project_id] = LEAD_COOLDOWN_WEEKS
	message.emit("拒单：%s（%d 周内不再出现）" % [p["name"], LEAD_COOLDOWN_WEEKS])
	state_changed.emit()


func assign_staff(staff_id: String, project_id: String) -> bool:
	if project_id != "":
		var target := _find_active(project_id)
		if target.is_empty():
			message.emit("项目不存在或已结束")
			staff_assign_failed.emit(staff_id, "missing_project", {})
			return false
		if target.get("awaiting_payment", false):
			message.emit("已交付待回款，不能再派人——人手已释放，可接新单或催款")
			staff_assign_failed.emit(staff_id, "awaiting_payment", {})
			return false
		## Free anyone whose track is already full (rotation), then soft-cap check.
		_release_phase_done_crew(project_id)
		## Soft crew cap: refuse overfill — unless a done occupant can be swapped out.
		if not project_has_crew_slot(project_id, staff_id):
			var need := project_suggested_crew(target.get("raw", {}))
			var on := staff_on_project(project_id).size()
			message.emit("编制已满（在岗 %d / 建议 %d）——先撤人再派，或换个项目" % [on, need])
			staff_assign_failed.emit(staff_id, "crew_full", {"need": need, "on": on})
			return false
		_ensure_crew_slot_for(project_id, staff_id)
	for s in staff:
		if s["id"] == staff_id:
			_cancel_gig_for_staff(staff_id)
			_pause_rnd_for_staff(staff_id)
			s["assigned"] = project_id
			## Manual 摸鱼 sticks — volunteers / week-start won't re-grab until player assigns again.
			s["manual_idle"] = project_id == ""
			if project_id == "":
				message.emit("%s 去摸鱼了 / %s is idle (slacking)." % [s["name"], s.get("name_en", s["name"])])
			else:
				var a := _find_active(project_id)
				var pname := str(a.get("raw", {}).get("name", project_id)) if not a.is_empty() else project_id
				var need2 := project_suggested_crew(a.get("raw", {}))
				var on2 := staff_on_project(project_id).size()
				var under := ""
				if on2 < need2:
					under = "（人手不足 %d/%d，进度偏慢）" % [on2, need2]
				message.emit("%s → %s · 在岗 %d/%d%s" % [s["name"], pname, on2, need2, under])
			if not has_anyone_working():
				run_while_idle = false
			staff_assigned.emit(staff_id, project_id)
			state_changed.emit()
			return true
	staff_assign_failed.emit(staff_id, "not_found", {})
	return false


## Suggested headcount from project raw (crew_size, else size/difficulty).
func project_suggested_crew(raw: Dictionary) -> int:
	if raw.is_empty():
		return 1
	if raw.has("crew_size"):
		return clampi(int(raw["crew_size"]), 1, 4)
	match str(raw.get("size", "")):
		"小":
			return 1
		"中":
			return 2
		"大":
			return 3
	match str(raw.get("difficulty", "中")):
		"低":
			return 1
		"高":
			return 3
		_:
			return 2


func project_size_label(raw: Dictionary, zh: bool = true) -> String:
	var n := project_suggested_crew(raw)
	if zh:
		return {1: "小", 2: "中"}.get(n, "大")
	return {1: "S", 2: "M"}.get(n, "L")


func project_has_crew_slot(project_id: String, staff_id: String = "") -> bool:
	if project_id == "" or project_id.begins_with("gig:") or project_id.begins_with("rnd:"):
		return true
	var a := _find_active(project_id)
	if a.is_empty():
		return false
	var need := project_suggested_crew(a.get("raw", {}))
	var on_useful := 0
	var on_done := 0
	for s in staff:
		if str(s.get("assigned", "")) != project_id:
			continue
		if staff_id != "" and str(s.get("id", "")) == staff_id:
			## Already on this project — re-assign is fine.
			return true
		if staff_useful_on_project(a, s):
			on_useful += 1
		else:
			on_done += 1
	## Free seat under suggested crew.
	if on_useful + on_done < need:
		return true
	## Full of still-productive people — no room.
	if on_useful >= need:
		return false
	## Occupied by phase-done roles: allow rotation if newcomer can still push a track.
	if on_done > 0 and staff_id != "":
		var newcomer := _find_staff(staff_id)
		if not newcomer.is_empty() and staff_useful_on_project(a, newcomer):
			return true
	return false


## Remaining work on a progress track (0 = done / not required).
func project_track_remaining(a: Dictionary, track: String) -> float:
	var r: Dictionary = a.get("raw", {})
	match track:
		"design":
			var need_d := float(r.get("req_design", 0))
			if need_d <= 0.0:
				return 0.0
			return maxf(0.0, need_d - float(a.get("progress_design", 0.0)))
		"dev":
			var need_v := float(r.get("req_dev", 0))
			if need_v <= 0.0:
				return 0.0
			return maxf(0.0, need_v - float(a.get("progress_dev", 0.0)))
		"qa":
			var need_q := float(r.get("req_qa", 0))
			if need_q <= 0.0:
				return 0.0
			return maxf(0.0, need_q - float(a.get("progress_qa", 0.0)))
		_:
			return 0.0


## True if this staff role can still push an unfinished track on the project.
func staff_useful_on_project(a: Dictionary, s: Dictionary) -> bool:
	if a.is_empty() or a.get("awaiting_payment", false):
		return false
	if _project_done(a):
		return false
	var role := str(s.get("role", ""))
	match role:
		"dev", "ai":
			return project_track_remaining(a, "dev") > 0.0
		"qa":
			return project_track_remaining(a, "qa") > 0.0
		"pm", "design":
			return project_track_remaining(a, "design") > 0.0
		"boss":
			return (
				project_track_remaining(a, "dev") > 0.0
				or project_track_remaining(a, "design") > 0.0
				or project_track_remaining(a, "qa") > 0.0
			)
		"hybrid":
			var tracks: Array = s.get("hybrid_tracks", [])
			if tracks.is_empty():
				return project_track_remaining(a, "dev") > 0.0
			for t in tracks:
				var tr := str(t)
				if tr in ["pm", "design"]:
					tr = "design"
				if project_track_remaining(a, tr) > 0.0:
					return true
			return false
		"sales":
			return false
		_:
			return project_track_remaining(a, "dev") > 0.0


func _phase_stepdown_verb(role: String) -> String:
	match role:
		"qa":
			return "测完"
		"pm", "design":
			return "需求做完"
		"dev", "ai":
			return "开发做完"
		"boss", "hybrid":
			return "这边告一段落"
		_:
			return "做完了"


## Auto-release staff whose role track is already full (casual rotation, not mass clear).
## project_id empty = all active projects.
func _release_phase_done_crew(project_id: String = "") -> int:
	var released := 0
	for s in staff:
		var pid := str(s.get("assigned", ""))
		if pid == "" or pid.begins_with("gig:") or pid.begins_with("rnd:"):
			continue
		if project_id != "" and pid != project_id:
			continue
		var a := _find_active(pid)
		if a.is_empty() or a.get("awaiting_payment", false):
			continue
		if staff_useful_on_project(a, s):
			continue
		## Still useful filter already excludes unfinished; skip only if project fully done
		## (delivery unassign handles that) — but mid-week full progress should free seats.
		s["assigned"] = ""
		s["manual_idle"] = false
		var pname := str(a.get("raw", {}).get("name", pid))
		var verb := _phase_stepdown_verb(str(s.get("role", "")))
		message.emit("%s %s，下「%s」了" % [s["name"], verb, pname])
		staff_assigned.emit(str(s["id"]), "")
		released += 1
	if released > 0 and not has_anyone_working():
		run_while_idle = false
	return released


## If at capacity, bump one phase-done occupant so newcomer can take the seat.
func _ensure_crew_slot_for(project_id: String, staff_id: String) -> bool:
	var a := _find_active(project_id)
	if a.is_empty():
		return false
	var need := project_suggested_crew(a.get("raw", {}))
	var on := staff_on_project(project_id)
	## Already on project counts as occupying — no bump needed for re-assign.
	for s in on:
		if str(s.get("id", "")) == staff_id:
			return true
	if on.size() < need:
		return true
	for s in on:
		if staff_useful_on_project(a, s):
			continue
		var bumped_id := str(s.get("id", ""))
		s["assigned"] = ""
		s["manual_idle"] = false
		var pname := str(a.get("raw", {}).get("name", project_id))
		var verb := _phase_stepdown_verb(str(s.get("role", "")))
		message.emit("%s %s，下「%s」了（换人上岗）" % [s["name"], verb, pname])
		staff_assigned.emit(bumped_id, "")
		return true
	return on.size() < need


## Soft understaffing pace: full crew = 1.0; half ≈ 0.75; solo on large ≈ 0.67.
func project_crew_pace_mult(a: Dictionary) -> float:
	var need := project_suggested_crew(a.get("raw", {}))
	if need <= 1:
		return 1.0
	var on := staff_on_project(str(a.get("id", ""))).size()
	if on <= 0:
		return 1.0
	if on >= need:
		return 1.0
	return 0.55 + 0.45 * (float(on) / float(need))


func project_is_understaffed(project_id: String) -> bool:
	var a := _find_active(project_id)
	if a.is_empty() or a.get("awaiting_payment", false):
		return false
	var on := staff_on_project(project_id).size()
	return on > 0 and on < project_suggested_crew(a.get("raw", {}))


func _cancel_gig_for_staff(staff_id: String) -> void:
	var kept: Array = []
	for g in active_gigs:
		if str(g["staff_id"]) == staff_id:
			message.emit("取消零工：%s（未结算）" % g.get("label", ""))
			continue
		kept.append(g)
	active_gigs = kept


## Staff left an active R&D slot — keep weeks_left, mark paused (do not scrap progress).
func _pause_rnd_for_staff(staff_id: String) -> void:
	for r in active_rnd:
		if str(r.get("staff_id", "")) != staff_id:
			continue
		if bool(r.get("paused", false)):
			continue
		r["paused"] = true
		message.emit("研发暂停：%s（进度保留，可继续）" % r.get("label", ""))


func buy_prop(prop_id: String) -> void:
	if not PROP_DEFS.has(prop_id):
		return
	if owned_props.has(prop_id):
		message.emit("已经买过了")
		return
	var cost := int(PROP_DEFS[prop_id]["cost"])
	if cash < cost:
		message.emit("买不起（需要 %dk）" % cost)
		return
	cash -= cost
	owned_props[prop_id] = true
	if prop_id == "fish_tank":
		for s in staff:
			s["max_energy"] = int(s["max_energy"]) + 1
			s["energy"] = mini(int(s["max_energy"]), int(s["energy"]) + 1)
			_adjust_loyalty(s, 3)
	elif prop_id == "coffee":
		for s in staff:
			_adjust_loyalty(s, 2)
			s["energy"] = mini(int(s["max_energy"]), int(s["energy"]) + 1)
	elif prop_id == "dual_monitor":
		for s in staff:
			if str(s.get("role", "")) in ["dev", "boss", "ai", "hybrid", "qa", "pm", "design"]:
				_adjust_loyalty(s, 1)
	var tip := str(PROP_DEFS[prop_id].get("effect_zh", ""))
	message.emit("采购：%s -%dk（%s）" % [PROP_DEFS[prop_id]["zh"], cost, tip])
	state_changed.emit()


func has_anyone_working() -> bool:
	if not active_gigs.is_empty():
		return true
	for r in active_rnd:
		if not bool(r.get("paused", false)):
			return true
	for s in staff:
		if str(s["assigned"]) != "":
			return true
	return false


func working_project_count() -> int:
	var n := 0
	for a in active:
		if not a.get("awaiting_payment", false):
			n += 1
	return n


func side_gigs_available() -> bool:
	## No in-progress software work and no software leads — keep the studio alive with gigs.
	if game_ended or has_pending_event() or pending_bailout:
		return false
	if has_in_progress_work():
		return false
	return lead_board.is_empty()


func list_side_gigs() -> Array:
	var out: Array = []
	if not side_gigs_available():
		return out
	var busy := {}
	for g in active_gigs:
		busy[str(g["id"])] = true
		busy["staff:" + str(g["staff_id"])] = true
	for gid in SIDE_GIG_DEFS.keys():
		if busy.has(str(gid)):
			continue
		var def: Dictionary = SIDE_GIG_DEFS[gid]
		var row: Dictionary = def.duplicate(true)
		row["id"] = str(gid)
		out.append(row)
	return out


func start_side_gig(gig_id: String, staff_id: String = "") -> bool:
	if not side_gigs_available():
		message.emit("手头有软件活或线索，先做正经单吧")
		return false
	if not SIDE_GIG_DEFS.has(gig_id):
		return false
	for g in active_gigs:
		if str(g["id"]) == gig_id:
			message.emit("这单零工已经在跑了")
			return false
	# Resolve staff: only boss may run side gigs.
	var s: Dictionary = {}
	if staff_id != "":
		s = _find_staff(staff_id)
		if not s.is_empty() and not _is_boss_staff(s):
			message.emit("零工只能老板亲自上——员工还是专心写代码吧")
			return false
	else:
		s = _pick_gig_staff("")
	if s.is_empty():
		message.emit("老板没空或不在，零工得你亲自上")
		return false
	if not _is_boss_staff(s):
		message.emit("零工只能老板亲自上——员工还是专心写代码吧")
		return false
	if int(s["energy"]) <= 0:
		message.emit("%s 太累了，先休息" % s["name"])
		return false
	if str(s["assigned"]) != "":
		message.emit("%s 手头有事，抽不开身跑零工" % s["name"])
		return false
	for g in active_gigs:
		if str(g["staff_id"]) == str(s["id"]):
			message.emit("%s 已经在跑零工了" % s["name"])
			return false
	var def: Dictionary = SIDE_GIG_DEFS[gig_id]
	var pay := int(def["pay"])
	if rng.randf() < 0.25:
		pay += 1
	s["assigned"] = "gig:%s" % gig_id
	active_gigs.append({
		"id": gig_id,
		"staff_id": str(s["id"]),
		"pay": pay,
		"energy_cost": int(def["energy"]),
		"label": str(def["zh"]),
	})
	run_while_idle = false
	message.emit("零工：%s 去%s，预计本周 +%dk" % [s["name"], def["zh"], pay])
	staff_assigned.emit(str(s["id"]), str(s["assigned"]))
	state_changed.emit()
	return true


func _is_boss_staff(s: Dictionary) -> bool:
	return str(s.get("role", "")) == "boss" or str(s.get("id", "")) == "S00"


func _pick_gig_staff(staff_id: String) -> Dictionary:
	if staff_id != "":
		var s := _find_staff(staff_id)
		if not s.is_empty() and _is_boss_staff(s) and str(s["assigned"]) == "" and int(s["energy"]) > 0:
			return s
		return {}
	for s in staff:
		if not _is_boss_staff(s):
			continue
		if str(s["assigned"]) != "":
			continue
		if int(s["energy"]) <= 0:
			continue
		return s
	return {}


func _settle_side_gigs() -> void:
	if active_gigs.is_empty():
		return
	for g in active_gigs:
		var pay := int(g.get("pay", 0))
		var cost := int(g.get("energy_cost", 1))
		cash += pay
		var s := _find_staff(str(g.get("staff_id", "")))
		if not s.is_empty():
			s["energy"] = maxi(0, int(s["energy"]) - cost)
			if str(s["assigned"]).begins_with("gig:"):
				s["assigned"] = ""
			message.emit("零工到账：%s %s +%dk（精力-%d）" % [s["name"], g.get("label", ""), pay, cost])
		else:
			message.emit("零工到账：%s +%dk" % [g.get("label", ""), pay])
	active_gigs.clear()


func staff_gig_label(staff_id: String) -> String:
	for g in active_gigs:
		if str(g["staff_id"]) == staff_id:
			return str(g.get("label", "零工"))
	return ""


func staff_rnd_label(staff_id: String) -> String:
	var s := _find_staff(staff_id)
	if s.is_empty():
		return ""
	var asg := str(s.get("assigned", ""))
	if not asg.begins_with("rnd:"):
		return ""
	var nid := asg.substr(4)
	for r in active_rnd:
		if str(r.get("node_id", "")) != nid:
			continue
		if bool(r.get("paused", false)):
			return ""
		return str(r.get("label", "研发"))
	return ""


func find_tech_node(node_id: String) -> Dictionary:
	for n in tech_nodes:
		if str(n.get("id", "")) == node_id:
			return n
	return {}


func tech_prereqs_met(node: Dictionary) -> bool:
	var prereqs: Array = node.get("prereqs", [])
	for pid in prereqs:
		if not unlocked_tech.has(str(pid)):
			return false
	return true


## UI / tests: list tech tree rows with status.
func list_tech_nodes() -> Array:
	var out: Array = []
	var busy_nodes := {}
	for r in active_rnd:
		busy_nodes[str(r["node_id"])] = r
	for n in tech_nodes:
		var nid := str(n.get("id", ""))
		var row: Dictionary = n.duplicate(true)
		var done := unlocked_tech.has(nid)
		var running: Dictionary = busy_nodes.get(nid, {})
		var locked := not tech_prereqs_met(n)
		var status := "locked"
		if done:
			status = "done"
		elif not running.is_empty():
			status = "paused" if bool(running.get("paused", false)) else "running"
		elif not locked:
			status = "available"
		row["status"] = status
		row["weeks_left"] = int(running.get("weeks_left", 0))
		row["staff_id"] = str(running.get("staff_id", ""))
		row["paused"] = bool(running.get("paused", false))
		row["success_hint"] = int(round(_rnd_success_chance(n, {}) * 100.0)) if status == "available" else 0
		out.append(row)
	return out


## Human-readable staffing gate for a tech node (zh/en).
func rnd_req_summary(node: Dictionary, zh: bool = true) -> String:
	var bits: PackedStringArray = []
	var roles: Array = node.get("require_roles", [])
	if not roles.is_empty():
		var role_bits: PackedStringArray = []
		for r in roles:
			role_bits.append(_rnd_role_label(str(r), zh))
		bits.append(("岗位 " if zh else "Roles ") + "/".join(role_bits))
	var min_lv := int(node.get("min_level", 1))
	if min_lv > 1:
		bits.append(("等级≥%d" if zh else "Lv≥%d") % min_lv)
	var min_sk: Variant = node.get("min_skill", {})
	if typeof(min_sk) == TYPE_DICTIONARY:
		for k in min_sk.keys():
			var need := int(min_sk[k])
			if need <= 0:
				continue
			bits.append("%s≥%d" % [_rnd_skill_label(str(k), zh), need])
	return " · ".join(bits)


## Staff vs tech matching. Codes: ok | empty | role | level | skill
func rnd_staff_match(node: Dictionary, s: Dictionary) -> Dictionary:
	if s.is_empty():
		return {"ok": false, "code": "empty", "reason": "没有指定研发人员"}
	_ensure_staff_growth_fields(s)
	var role := str(s.get("role", ""))
	var req_roles: Array = node.get("require_roles", [])
	if not req_roles.is_empty():
		var role_ok := false
		for r in req_roles:
			if str(r) == role:
				role_ok = true
				break
		if not role_ok:
			var need_bits: PackedStringArray = []
			for r in req_roles:
				need_bits.append(_rnd_role_label(str(r), true))
			return {
				"ok": false,
				"code": "role",
				"reason": "岗位不符：需要 %s（当前是 %s）" % ["/".join(need_bits), _rnd_role_label(role, true)],
			}
	var min_lv := int(node.get("min_level", 1))
	var have_lv := int(s.get("level", 1))
	if have_lv < min_lv:
		return {
			"ok": false,
			"code": "level",
			"reason": "等级不够：需要 Lv.%d（当前 Lv.%d）" % [min_lv, have_lv],
		}
	var min_sk: Variant = node.get("min_skill", {})
	if typeof(min_sk) == TYPE_DICTIONARY:
		var skills: Dictionary = s.get("skills", {})
		for k in min_sk.keys():
			var need := int(min_sk[k])
			if need <= 0:
				continue
			var have := int(skills.get(str(k), 0))
			if have < need:
				return {
					"ok": false,
					"code": "skill",
					"reason": "技能不够：%s 需 ≥%d（当前 %d）" % [_rnd_skill_label(str(k), true), need, have],
				}
	return {"ok": true, "code": "ok", "reason": ""}


func _rnd_role_label(role: String, zh: bool = true) -> String:
	match role:
		"boss":
			return "老板" if zh else "Boss"
		"sales":
			return "商务" if zh else "Sales"
		"pm":
			return "产品" if zh else "PM"
		"dev":
			return "开发" if zh else "Dev"
		"qa":
			return "测试" if zh else "QA"
		"design":
			return "设计" if zh else "Design"
		"ai":
			return "AI数字人" if zh else "AI"
		"hybrid":
			return "全能" if zh else "Hybrid"
		_:
			return role


func _rnd_skill_label(key: String, zh: bool = true) -> String:
	match key:
		"dev":
			return "开发技" if zh else "Dev"
		"qa":
			return "测试技" if zh else "QA"
		"design":
			return "设计技" if zh else "Design"
		"lead":
			return "商务技" if zh else "Lead"
		_:
			return key


func start_rnd(node_id: String, staff_id: String = "") -> bool:
	if game_ended or has_pending_event() or pending_bailout:
		message.emit("现在不方便做研发")
		return false
	var node := find_tech_node(node_id)
	if node.is_empty():
		message.emit("未知研发节点")
		return false
	if unlocked_tech.has(node_id):
		message.emit("这项研发已经完成了")
		return false
	if not tech_prereqs_met(node):
		message.emit("前置研发还没完成")
		return false
	for r in active_rnd:
		if str(r["node_id"]) != node_id:
			continue
		if bool(r.get("paused", false)):
			return resume_rnd(node_id, staff_id)
		message.emit("这项研发已经在进行中")
		return false
	var cost := int(node.get("cost", 0))
	if cash < cost:
		message.emit("研发经费不够（需要 %dk）" % cost)
		return false
	var s := _pick_rnd_staff(staff_id, node)
	if s.is_empty():
		message.emit("没人空得出来做研发（要有空闲且精力>0，且岗位/能力匹配）")
		return false
	var match := rnd_staff_match(node, s)
	if not bool(match.get("ok", false)):
		message.emit(str(match.get("reason", "人员与研发不匹配")))
		return false
	_cancel_gig_for_staff(str(s["id"]))
	_pause_rnd_for_staff(str(s["id"]))
	cash -= cost
	var weeks := maxi(1, int(node.get("weeks", 1)))
	var label := str(node.get("name", node_id))
	s["assigned"] = "rnd:%s" % node_id
	s["manual_idle"] = false
	active_rnd.append({
		"node_id": node_id,
		"staff_id": str(s["id"]),
		"weeks_left": weeks,
		"label": label,
		"risk": float(node.get("risk", 0.2)),
		"paused": false,
	})
	run_while_idle = false
	message.emit("研发启动：%s → %s（-%dk，约 %d 周）" % [s["name"], label, cost, weeks])
	staff_assigned.emit(str(s["id"]), str(s["assigned"]))
	state_changed.emit()
	return true


## Resume paused R&D without re-charging; weeks_left preserved. Allows swapping staff.
func resume_rnd(node_id: String, staff_id: String = "") -> bool:
	if game_ended or has_pending_event() or pending_bailout:
		message.emit("现在不方便做研发")
		return false
	var entry: Dictionary = {}
	for r in active_rnd:
		if str(r.get("node_id", "")) == node_id:
			entry = r
			break
	if entry.is_empty():
		message.emit("没有可继续的研发")
		return false
	if not bool(entry.get("paused", false)):
		message.emit("这项研发已经在进行中")
		return false
	if unlocked_tech.has(node_id):
		message.emit("这项研发已经完成了")
		return false
	var node := find_tech_node(node_id)
	var s := _pick_rnd_staff(staff_id, node)
	if s.is_empty():
		message.emit("没人可续研发（先招人，或点选空闲且精力>0、能力匹配的员工）")
		return false
	if not node.is_empty():
		var match := rnd_staff_match(node, s)
		if not bool(match.get("ok", false)):
			message.emit(str(match.get("reason", "人员与研发不匹配")))
			return false
	_cancel_gig_for_staff(str(s["id"]))
	_pause_rnd_for_staff(str(s["id"]))
	entry["paused"] = false
	entry["staff_id"] = str(s["id"])
	s["assigned"] = "rnd:%s" % node_id
	s["manual_idle"] = false
	var left := int(entry.get("weeks_left", 1))
	run_while_idle = false
	message.emit("继续研发：%s → %s（剩 %d 周）" % [s["name"], entry.get("label", node_id), left])
	staff_assigned.emit(str(s["id"]), str(s["assigned"]))
	state_changed.emit()
	return true


func _pick_rnd_staff(staff_id: String, node: Dictionary = {}) -> Dictionary:
	if staff_id != "":
		var s := _find_staff(staff_id)
		if s.is_empty():
			return {}
		# Reassign from project/gig/idle if they have energy (side effects after match).
		if int(s["energy"]) <= 0:
			return {}
		return s
	# Auto-pick: prefer idle staff who match the node.
	if not node.is_empty():
		var fallback: Dictionary = {}
		for s in staff:
			if int(s.get("energy", 0)) <= 0:
				continue
			if not bool(rnd_staff_match(node, s).get("ok", false)):
				continue
			if str(s.get("assigned", "")) == "":
				return s
			if fallback.is_empty():
				fallback = s
		return fallback
	return _pick_gig_staff("")

func _rnd_success_chance(node: Dictionary, s: Dictionary) -> float:
	var risk := float(node.get("risk", 0.2))
	var chance := 1.0 - risk
	if not s.is_empty():
		chance += float(s.get("output", 0)) * 0.04
		chance += float(int(s.get("level", 1)) - 1) * 0.05
		match str(s.get("role", "")):
			"dev", "boss":
				chance += 0.08
			"pm", "hybrid":
				chance += 0.06
			"qa", "design":
				chance += 0.03
			"ai":
				chance += 0.10
				chance -= 0.05 ## 数字人偶发胡说
			"sales":
				chance -= 0.04
		## Skill headroom above node mins.
		var min_sk: Variant = node.get("min_skill", {})
		if typeof(min_sk) == TYPE_DICTIONARY:
			var skills: Dictionary = s.get("skills", {})
			for k in min_sk.keys():
				var need := int(min_sk[k])
				var have := int(skills.get(str(k), 0))
				chance += float(maxi(0, have - need)) * 0.03
		## Boss origin: rich kid struggles on hard tech; techie thrives.
		if _is_boss_staff(s):
			var focus := str(node.get("focus", ""))
			var hard := focus in ["data", "algo", "eng"] or int(node.get("tier", 1)) >= 2
			var oid := str(s.get("boss_origin", boss_origin))
			if oid == "rich_kid":
				if hard:
					chance -= 0.14
				elif focus == "sales" or focus == "office":
					chance += 0.03
			elif oid == "techie":
				if hard or focus in ["data", "algo", "eng", "qa"]:
					chance += 0.10
	return clampf(chance, 0.28, 0.92)


func _settle_rnd() -> void:
	if active_rnd.is_empty():
		return
	var kept: Array = []
	for r in active_rnd:
		var node_id := str(r.get("node_id", ""))
		var sid := str(r.get("staff_id", ""))
		var s := _find_staff(sid)
		var expect_asg := "rnd:%s" % node_id
		## Paused, or staff reassigned / fired → no progress this week (keep weeks_left).
		if bool(r.get("paused", false)) or s.is_empty() or str(s.get("assigned", "")) != expect_asg:
			if not bool(r.get("paused", false)):
				r["paused"] = true
				if s.is_empty():
					message.emit("研发暂停：%s（负责人已离开，进度保留，可换人继续）" % r.get("label", node_id))
			kept.append(r)
			continue
		s["energy"] = maxi(0, int(s["energy"]) - 1)
		var left := int(r.get("weeks_left", 1)) - 1
		if left > 0:
			r["weeks_left"] = left
			kept.append(r)
			continue
		var node := find_tech_node(node_id)
		var label := str(r.get("label", node_id))
		if str(s["assigned"]).begins_with("rnd:"):
			s["assigned"] = ""
		if node.is_empty():
			message.emit("研发异常结束：%s" % label)
			continue
		var chance := _rnd_success_chance(node, s)
		if rng.randf() <= chance:
			_apply_rnd_success(node)
			var who := str(s.get("name", "团队"))
			message.emit("研发成功：%s（%s）资质 %d · 口碑 %d" % [label, who, cert_level, reputation])
		else:
			# Soft fail: cash already spent; light rep bruise only if already trusted.
			if reputation > 0 and rng.randf() < 0.45:
				reputation = maxi(-5, reputation - 1)
				message.emit("研发未果：%s — 方案打了水漂，口碑微挫。" % label)
			else:
				message.emit("研发未果：%s — 经费打了水漂，下周再试也行。" % label)
	active_rnd = kept


func _apply_rnd_success(node: Dictionary) -> void:
	var nid := str(node.get("id", ""))
	if nid != "":
		unlocked_tech[nid] = true
	var rewards: Dictionary = node.get("rewards", {})
	var cert_gain := int(rewards.get("cert", 0))
	if cert_gain != 0:
		cert_level = clampi(cert_level + cert_gain, 0, 3)
	var rep_gain := int(rewards.get("reputation", 0))
	if rep_gain != 0:
		reputation = clampi(reputation + rep_gain, -5, 10)
	var tag := str(rewards.get("unlock_tag", ""))
	if tag != "":
		unlocked_tags[tag] = true


## Test / debug: instantly unlock a node (no cash, no roll).
func grant_tech_for_test(node_id: String) -> bool:
	var node := find_tech_node(node_id)
	if node.is_empty():
		return false
	_apply_rnd_success(node)
	state_changed.emit()
	return true


func has_unlock_tag(tag: String) -> bool:
	return unlocked_tags.has(tag)


## 一键派活：完成 T01「工位规范手册」
func can_auto_assign() -> bool:
	return has_unlock_tag("norms")


## 商务主动接单：完成 T07「商务线索作战手册」
func can_sales_auto_accept() -> bool:
	return has_unlock_tag("sales_ops")


func _has_role(role: String) -> bool:
	for s in staff:
		if s["role"] == role:
			return true
	return false


## Hired sales count — any employed sales counts (idle not required; scouting is passive payroll work).
func _hired_sales_staff() -> Array:
	var out: Array = []
	for s in staff:
		if str(s.get("role", "")) == "sales":
			out.append(s)
	return out


## Week-start scout: each hired sales rolls for +1 extra lead; stacked up to SALES_SCOUT_BONUS_CAP.
## Returns bonus count (0..cap). Emits a light comedy ping when bonus > 0.
func _roll_sales_scout_extra_leads() -> int:
	var team := _hired_sales_staff()
	if team.is_empty():
		return 0
	var chance := SALES_SCOUT_CHANCE
	if sales_scout_chance_override >= 0.0:
		chance = clampf(sales_scout_chance_override, 0.0, 1.0)
	var bonus := 0
	var scouts: Array = []
	for s in team:
		if bonus >= SALES_SCOUT_BONUS_CAP:
			break
		if rng.randf() < chance:
			bonus += 1
			scouts.append(s)
	if bonus <= 0 or scouts.is_empty():
		return 0
	var who: Dictionary = scouts[rng.randi() % scouts.size()]
	var name := str(who.get("name", "商务"))
	var lines: Array = [
		"%s 拓了条新线索——朋友圈点赞换来的。" % name,
		"%s 饭局没白喝，又摸回一条线索。" % name,
		"商务战报：%s 本周多挖到 %d 条线索。" % [name, bonus],
		"%s：「客户说再介绍一个同行」——线索板上又多挂了。" % name,
	]
	message.emit(str(lines[rng.randi() % lines.size()]))
	return bonus


func _find_active(project_id: String) -> Dictionary:
	for a in active:
		if a["id"] == project_id:
			return a
	return {}


func _find_staff(staff_id: String) -> Dictionary:
	for s in staff:
		if s["id"] == staff_id:
			return s
	return {}


func _project_done(a: Dictionary) -> bool:
	var r: Dictionary = a["raw"]
	var need_d := int(r["req_design"])
	var need_v := int(r["req_dev"])
	var need_q := int(r["req_qa"])
	var d_ok: bool = true if need_d <= 0 else float(a["progress_design"]) >= float(need_d)
	var v_ok: bool = float(a["progress_dev"]) >= float(need_v)
	var q_ok: bool = true if need_q <= 0 else float(a["progress_qa"]) >= float(need_q)
	return d_ok and v_ok and q_ok


func _effective_output(s: Dictionary) -> float:
	var out := float(s["output"])
	out += _skill_output_bonus(s)
	# Low loyalty drains focus; high loyalty focuses.
	var loy := int(s.get("loyalty", 60))
	if loy < 35:
		out *= 0.85
	elif loy >= 80:
		out *= 1.08
	if int(s.get("train_pending", 0)) > 0:
		out += 1.0
	if owned_props.has("coffee"):
		out *= 1.08
	if owned_props.has("fish_tank"):
		out *= 1.05
	if owned_props.has("dual_monitor"):
		var role := str(s.get("role", ""))
		if role in ["dev", "boss", "ai", "hybrid", "qa"]:
			out *= 1.18
		elif role in ["pm", "design", "sales"]:
			out *= 1.08
	out *= _ailment_out_mult(s)
	return out


func _starting_loyalty(t: Dictionary) -> int:
	var role := str(t.get("role", ""))
	if role == "boss":
		return 100
	if role == "ai":
		return 50 # digital: indifferent baseline
	var base := 55 + int(t.get("level", 1)) * 5
	return clampi(base, 40, 85)


func _starting_skills(t: Dictionary) -> Dictionary:
	var skills := {"dev": 0, "qa": 0, "design": 0, "lead": 0}
	var lv := clampi(int(t.get("level", 1)), 1, 3)
	match str(t.get("role", "")):
		"boss":
			skills["dev"] = lv
			skills["qa"] = maxi(1, lv - 1)
			skills["design"] = maxi(1, lv - 1)
			skills["lead"] = 1
		"dev", "ai":
			skills["dev"] = lv + (1 if str(t.get("role", "")) == "ai" else 0)
		"qa":
			skills["qa"] = lv
		"pm", "design":
			skills["design"] = lv
		"sales":
			skills["lead"] = lv
		"hybrid":
			for tr in t.get("hybrid_tracks", []):
				match str(tr):
					"dev":
						skills["dev"] = maxi(int(skills["dev"]), lv)
					"qa":
						skills["qa"] = maxi(int(skills["qa"]), lv)
					"pm", "design":
						skills["design"] = maxi(int(skills["design"]), lv)
					"sales":
						skills["lead"] = maxi(int(skills["lead"]), lv)
		_:
			skills["dev"] = 1
	return skills


func _primary_skill_key(s: Dictionary) -> String:
	match str(s.get("role", "")):
		"qa":
			return "qa"
		"pm", "design":
			return "design"
		"sales":
			return "lead"
		"hybrid":
			var tracks: Array = s.get("hybrid_tracks", [])
			if not tracks.is_empty():
				match str(tracks[0]):
					"qa":
						return "qa"
					"pm", "design":
						return "design"
					"sales":
						return "lead"
			return "dev"
		_:
			return "dev"


func _skill_output_bonus(s: Dictionary) -> float:
	var skills: Dictionary = s.get("skills", {})
	if skills.is_empty():
		return 0.0
	var key := _primary_skill_key(s)
	return float(skills.get(key, 0)) * 0.25


func _ensure_staff_growth_fields(s: Dictionary) -> void:
	if not s.has("loyalty"):
		s["loyalty"] = 60 if str(s.get("role", "")) != "boss" else 100
	if not s.has("hired_turn"):
		s["hired_turn"] = turn
	if not s.has("skills") or typeof(s["skills"]) != TYPE_DICTIONARY:
		s["skills"] = _starting_skills(s)
	if not s.has("overtime_count"):
		s["overtime_count"] = 0
	if not s.has("bald"):
		s["bald"] = false
	if not s.has("ailment"):
		s["ailment"] = ""
	if not s.has("raise_pending"):
		s["raise_pending"] = false
	if not s.has("raise_weeks"):
		s["raise_weeks"] = 0
	if not s.has("manual_idle"):
		## Default idle unless currently assigned.
		s["manual_idle"] = str(s.get("assigned", "")) == ""


func _adjust_loyalty(s: Dictionary, delta: int) -> void:
	_ensure_staff_growth_fields(s)
	if str(s.get("role", "")) == "boss":
		s["loyalty"] = 100
		return
	# AI loyalty moves slower (scripted agent).
	if str(s.get("role", "")) == "ai":
		if delta > 0:
			delta = 1
		elif delta < 0:
			delta = -1
	s["loyalty"] = clampi(int(s["loyalty"]) + delta, 0, 100)


func _bump_skill(s: Dictionary, skill_key: String, amount: int = 1) -> bool:
	_ensure_staff_growth_fields(s)
	var skills: Dictionary = s["skills"]
	if not skills.has(skill_key):
		skills[skill_key] = 0
	var before := int(skills[skill_key])
	if before >= 5:
		return false
	skills[skill_key] = mini(5, before + amount)
	s["skills"] = skills
	var grew := int(skills[skill_key]) > before
	if grew:
		_mark_raise_pending(s, "技能升级", "skill up")
	return grew


func _apply_train_growth(s: Dictionary) -> void:
	_ensure_staff_growth_fields(s)
	var key := _primary_skill_key(s)
	var bits: PackedStringArray = []
	_adjust_loyalty(s, 6)
	bits.append("忠诚+%d" % (6 if str(s.get("role", "")) != "ai" else 1))
	if _bump_skill(s, key):
		bits.append("技能%s+1" % key)
	# Lasting ability bump (not AI — digital agents don't "grow" the same way).
	if str(s.get("role", "")) != "ai" and int(s["output"]) < 6 and rng.randf() < 0.45:
		s["output"] = int(s["output"]) + 1
		bits.append("能力%d" % int(s["output"]))
		_mark_raise_pending(s, "能力提升", "output up")
	message.emit("培训 %s：%s（本周产出再+1）" % [s["name"], " / ".join(bits)])


func _apply_overtime_staff_growth() -> void:
	for s in staff:
		if str(s.get("assigned", "")) == "" or str(s.get("assigned", "")).begins_with("gig:"):
			continue
		_ensure_staff_growth_fields(s)
		var trait_name := str(s.get("trait", ""))
		var crunch_ok := trait_name == "肝" or trait_name == "Crunch tolerant"
		var loy_hit := 2 if crunch_ok else 4
		_adjust_loyalty(s, -loy_hit)
		# Pressure can forge skill
		if rng.randf() < (0.35 if crunch_ok else 0.22):
			if _bump_skill(s, _primary_skill_key(s)):
				message.emit("%s 加班硬磨出一手（技能↑，忠诚%d）" % [s["name"], int(s["loyalty"])])
			else:
				message.emit("%s 加班很累（忠诚%d）" % [s["name"], int(s["loyalty"])])
		elif loy_hit >= 4:
			message.emit("%s 对加班有意见（忠诚%d）" % [s["name"], int(s["loyalty"])])
		_tick_overtime_consequences(s)


func _tick_overtime_consequences(s: Dictionary) -> void:
	## AI avatars don't go bald or catch office ailments.
	if str(s.get("role", "")) == "ai":
		return
	s["overtime_count"] = int(s.get("overtime_count", 0)) + 1
	var n := int(s["overtime_count"])
	if n >= OVERTIME_BALD_AT and not bool(s.get("bald", false)):
		s["bald"] = true
		message.emit("%s 加班太多，头发牺牲了——成了光头。" % s["name"])
	if n >= OVERTIME_AILMENT_AT and str(s.get("ailment", "")) == "":
		_apply_ailment(s)


func _apply_ailment(s: Dictionary) -> void:
	if AILMENT_DEFS.is_empty():
		return
	var def: Dictionary = AILMENT_DEFS[rng.randi() % AILMENT_DEFS.size()]
	s["ailment"] = str(def["id"])
	var pen := int(def.get("max_e_pen", 0))
	if pen > 0:
		s["max_energy"] = maxi(2, int(s.get("max_energy", 4)) - pen)
		s["energy"] = mini(int(s["energy"]), int(s["max_energy"]))
	message.emit("%s 加班过多，得了%s" % [s["name"], def["zh"]])


func ailment_label(s: Dictionary, zh: bool = true) -> String:
	var aid := str(s.get("ailment", ""))
	if aid == "":
		return ""
	for def in AILMENT_DEFS:
		if str(def["id"]) == aid:
			return str(def["zh"] if zh else def.get("en", def["zh"]))
	return aid


func _ailment_out_mult(s: Dictionary) -> float:
	var aid := str(s.get("ailment", ""))
	if aid == "":
		return 1.0
	for def in AILMENT_DEFS:
		if str(def["id"]) == aid:
			return float(def.get("out_mult", 1.0))
	return 1.0


func _apply_slack_staff_growth() -> void:
	for s in staff:
		_ensure_staff_growth_fields(s)
		var gain := 5
		if str(s.get("assigned", "")) == "":
			gain = 7
		_adjust_loyalty(s, gain)
		# Soft growth while resting: lead or secondary skill
		if rng.randf() < 0.18:
			var soft := "lead" if rng.randf() < 0.5 else "design"
			if str(s.get("role", "")) == "dev" or str(s.get("role", "")) == "qa":
				soft = "lead"
			if _bump_skill(s, soft):
				message.emit("%s 放羊摸鱼竟开了窍（%s↑）" % [s["name"], soft])
		# Recovery from crunch lifestyle
		var ot := int(s.get("overtime_count", 0))
		if ot > 0:
			s["overtime_count"] = maxi(0, ot - 1)
		var aid := str(s.get("ailment", ""))
		if aid != "" and str(s.get("assigned", "")) == "" and rng.randf() < 0.28:
			s["ailment"] = ""
			# gently restore max energy lost to ailments
			var base_max := int(s.get("max_energy", 4)) + 1
			if owned_props.has("fish_tank"):
				base_max += 0 # fish already baked into max at hire/buy
			s["max_energy"] = mini(base_max, int(s.get("max_energy", 4)) + 1)
			s["energy"] = mini(int(s["max_energy"]), int(s["energy"]) + 1)
			message.emit("%s 放羊休养，职业病缓解了。" % s["name"])


func _apply_prop_weekly_tick() -> void:
	if owned_props.has("fish_tank"):
		for s in staff:
			_adjust_loyalty(s, 2)
			if int(s.get("overtime_count", 0)) > 0 and rng.randf() < 0.35:
				s["overtime_count"] = int(s["overtime_count"]) - 1
	if owned_props.has("coffee"):
		for s in staff:
			if str(s.get("assigned", "")) == "":
				_adjust_loyalty(s, 1)
				if int(s.get("overtime_count", 0)) > 0 and rng.randf() < 0.2:
					s["overtime_count"] = int(s["overtime_count"]) - 1


func staff_loyalty(s: Dictionary) -> int:
	_ensure_staff_growth_fields(s)
	return int(s["loyalty"])


func staff_will_volunteer(s: Dictionary) -> bool:
	_ensure_staff_growth_fields(s)
	## Default: only the boss auto-joins. Others stay 摸鱼 until player assigns / 一键派活.
	if str(s.get("role", "")) != "boss" and str(s.get("id", "")) != "S00":
		return false
	if str(s.get("role", "")) == "sales":
		return false
	if bool(s.get("manual_idle", false)):
		return false
	return int(s["loyalty"]) >= LOYALTY_VOLUNTEER_MIN


## Sales may auto-accept one lead from the board at week start.
func _try_sales_auto_accept() -> bool:
	if not can_sales_auto_accept():
		return false
	if lead_board.is_empty():
		return false
	if working_project_count() >= MAX_ACTIVE_PROJECTS:
		return false
	var sales_team: Array = []
	for s in staff:
		if str(s.get("role", "")) != "sales":
			continue
		if int(s.get("energy", 0)) <= 0:
			continue
		_ensure_staff_growth_fields(s)
		sales_team.append(s)
	if sales_team.is_empty():
		return false
	var chance := 0.20 + 0.08 * float(sales_team.size() - 1)
	for s in sales_team:
		chance += float(int(s.get("loyalty", 55)) - 50) * 0.002
		var skills: Dictionary = s.get("skills", {})
		chance += float(skills.get("lead", 0)) * 0.035
		var trait_name := str(s.get("trait", ""))
		if trait_name == "沟通之神" or trait_name == "People person" or trait_name == "笑面虎" or trait_name == "Soft closer":
			chance += 0.06
	chance = clampf(chance, 0.12, 0.55)
	if rng.randf() >= chance:
		return false
	var pick := _best_sales_lead_on_board()
	if pick.is_empty():
		return false
	# Prefer the highest-loyalty / lead-skill salesperson as closer
	sales_team.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa: Dictionary = a.get("skills", {})
		var sb: Dictionary = b.get("skills", {})
		var score_a := int(a.get("loyalty", 0)) + int(sa.get("lead", 0)) * 10
		var score_b := int(b.get("loyalty", 0)) + int(sb.get("lead", 0)) * 10
		return score_a > score_b
	)
	var closer: Dictionary = sales_team[0]
	accept_project(str(pick["id"]), str(closer["id"]))
	return true


func _best_sales_lead_on_board() -> Dictionary:
	var best: Dictionary = {}
	var best_score := -9999.0
	for lead in lead_board:
		var p := _find_pool_project(str(lead["id"]))
		if p.is_empty():
			continue
		var is_grey := bool(p.get("grey", false))
		if is_grey and not _grey_channel_open():
			continue
		var score := float(p.get("pay_amount", 10)) * 0.15
		score -= float(p.get("stage", 1)) * 0.5 # prefer approachable
		score += float(lead.get("weeks_left", 1)) * 0.3 # still fresh
		if is_grey:
			score -= 4.0 # avoid grey unless nothing else
		if int(p.get("reputation_need", 0)) > reputation:
			continue
		if int(p.get("min_cert", 0)) > cert_level:
			continue
		if not _lead_tag_unlocked(p):
			continue
		if score > best_score:
			best_score = score
			best = p
	# If only grey left and channel open, allow it
	if best.is_empty() and _grey_channel_open():
		for lead in lead_board:
			var p2 := _find_pool_project(str(lead["id"]))
			if not p2.is_empty() and bool(p2.get("grey", false)):
				return p2
	return best


## High-loyalty idle staff jump onto open projects (not gigs/R&D).
func _try_loyal_volunteers() -> int:
	_release_phase_done_crew()
	var open: Array = []
	for a in active:
		if not a.get("awaiting_payment", false):
			open.append(a)
	if open.is_empty():
		return 0
	var joined := 0
	for s in staff:
		if str(s.get("assigned", "")) != "":
			continue
		if int(s.get("energy", 0)) <= 0:
			continue
		if not staff_will_volunteer(s):
			continue
		var target := _best_volunteer_project(s, open)
		if target.is_empty():
			continue
		var tid := str(target["id"])
		_ensure_crew_slot_for(tid, str(s["id"]))
		s["assigned"] = tid
		s["manual_idle"] = false
		var pname := str(target["raw"].get("name", tid))
		message.emit("%s 主动投身「%s」（老板下场） / Boss hopped on «%s»." % [s["name"], pname, pname])
		staff_assigned.emit(str(s["id"]), tid)
		joined += 1
	return joined


func _best_volunteer_project(s: Dictionary, open: Array) -> Dictionary:
	var best: Dictionary = {}
	var best_score := -9999.0
	var role := str(s.get("role", ""))
	for a in open:
		var raw: Dictionary = a["raw"]
		var need_crew := project_suggested_crew(raw)
		var crew_useful := 0
		var crew_done := 0
		for other in staff:
			if str(other.get("assigned", "")) != str(a["id"]):
				continue
			if staff_useful_on_project(a, other):
				crew_useful += 1
			else:
				crew_done += 1
		var crew_total := crew_useful + crew_done
		## Prefer free seats; allow rotation onto a full crew if someone is phase-done
		## and this role can still push unfinished work.
		if not staff_useful_on_project(a, s):
			continue
		var can_join := crew_total < need_crew
		if not can_join:
			if crew_done > 0 and crew_useful < need_crew:
				can_join = true
			else:
				continue
		var score := 0.0
		score += float(maxi(0, 3 - int(a.get("turns_left", 0)))) * 2.0
		var ratio := _project_progress_ratio(a)
		score += (1.0 - ratio) * 4.0
		## Prefer projects that still need bodies / rotation seats.
		score += float(need_crew - crew_useful) * 4.0
		if crew_done > 0 and crew_total >= need_crew:
			score += 2.0 ## mild preference to rotate onto bottleneck
		var need_dev := float(raw.get("req_dev", 1))
		var need_qa := float(raw.get("req_qa", 0))
		var need_des := float(raw.get("req_design", 0))
		var pd := float(a["progress_dev"]) / maxf(1.0, need_dev)
		var pq := float(a["progress_qa"]) / maxf(1.0, need_qa) if need_qa > 0.0 else 1.0
		var pdes := float(a["progress_design"]) / maxf(1.0, need_des) if need_des > 0.0 else 1.0
		match role:
			"dev", "ai":
				score += (1.0 - minf(1.0, pd)) * 5.0
			"qa":
				score += (1.0 - minf(1.0, pq)) * 5.0
			"pm", "design":
				score += (1.0 - minf(1.0, pdes)) * 5.0
			"boss", "hybrid":
				score += (1.0 - minf(1.0, minf(pd, minf(pq, pdes)))) * 4.0
			_:
				score += (1.0 - minf(1.0, pd)) * 2.0
		score += float(int(s.get("loyalty", 0)) - LOYALTY_VOLUNTEER_MIN) * 0.05
		if score > best_score:
			best_score = score
			best = a
	return best


## One-click: assign all idle, energetic non-sales staff to open projects.
func auto_assign_all() -> int:
	if not can_auto_assign():
		message.emit("尚未解锁一键派活 — 先完成科研「工位规范手册」")
		return 0
	if has_pending_event() or pending_bailout or game_ended:
		message.emit("现在不方便一键派活")
		return 0
	_release_phase_done_crew()
	var open: Array = []
	for a in active:
		if not a.get("awaiting_payment", false):
			open.append(a)
	if open.is_empty():
		message.emit("没有进行中的项目可派")
		return 0
	var joined := 0
	for s in staff:
		if str(s.get("assigned", "")) != "":
			continue
		if int(s.get("energy", 0)) <= 0:
			continue
		if str(s.get("role", "")) == "sales":
			continue
		var target := _best_volunteer_project(s, open)
		if target.is_empty():
			continue
		var tid := str(target["id"])
		_ensure_crew_slot_for(tid, str(s["id"]))
		s["assigned"] = tid
		s["manual_idle"] = false
		var pname := str(target["raw"].get("name", tid))
		message.emit("一键派活：%s → %s" % [s["name"], pname])
		staff_assigned.emit(str(s["id"]), tid)
		joined += 1
	if joined == 0:
		message.emit("没有可派的空闲员工（编制已满 / 都在忙 / 没体力）")
	else:
		message.emit("一键派活完成：%d 人上岗（已按项目编制分配）" % joined)
	state_changed.emit()
	return joined


func staff_skills_summary(s: Dictionary) -> String:
	_ensure_staff_growth_fields(s)
	var skills: Dictionary = s["skills"]
	var parts: PackedStringArray = []
	for k in ["dev", "qa", "design", "lead"]:
		var v := int(skills.get(k, 0))
		if v > 0:
			parts.append("%s%d" % [k, v])
	return "+".join(parts) if not parts.is_empty() else "-"


## Staff currently assigned to a project id (empty if none).
func staff_on_project(project_id: String) -> Array:
	var out: Array = []
	for s in staff:
		if str(s.get("assigned", "")) == project_id:
			out.append(s)
	return out


func _try_collect_payment() -> bool:
	for a in active:
		if not a.get("awaiting_payment", false):
			continue
		if int(a["payment_delay"]) > 0:
			a["payment_delay"] = maxi(0, int(a["payment_delay"]) - 1)
			if int(a["payment_delay"]) <= 0:
				_resolve_payment(a)
			else:
				message.emit("催到了：账期再短一点")
			return true
		_resolve_payment(a)
		return true
	return false


func _should_force_event() -> bool:
	# Casual: don't force events while solo / very early.
	var gap := 3 if staff.size() <= 1 else 2
	if turns_since_event < gap:
		return false
	for a in active:
		if not a.get("awaiting_payment", false):
			return true
	return false


func has_pending_event() -> bool:
	return not pending_event.is_empty() and str(pending_event.get("id", "")) != ""


## Drop a hollow/corrupt pending event and resume the week pipeline.
func discard_pending_event() -> void:
	pending_event = {}
	pending_event_project_id = ""
	if _try_flush_layoff_arbitration():
		state_changed.emit()
		return
	if pending_week_settle:
		_finish_week_bookkeeping()
	else:
		clock_paused = false
		state_changed.emit()


func resolve_event_choice(choice_key: String) -> void:
	if not has_pending_event():
		pending_event = {}
		pending_event_project_id = ""
		return
	if not pending_event.has(choice_key):
		return
	var choice: Dictionary = pending_event[choice_key]
	var effects: Dictionary = choice.get("effects", {})
	var a := _find_active(pending_event_project_id)
	var pname := ""
	if not a.is_empty():
		pname = str(a["raw"].get("name", ""))
	_apply_effects(a, effects)
	message.emit("选择：%s%s" % [
		choice.get("label", ""),
		(" · %s" % pname) if pname != "" else "",
	])
	## Project may have been collapsed by risk rolls.
	a = _find_active(pending_event_project_id)
	if not a.is_empty():
		_maybe_spawn_followup_from_event(a, choice, effects)
	pending_event = {}
	pending_event_project_id = ""
	## Queued layoff arbitration pops before resuming the week clock.
	if _try_flush_layoff_arbitration():
		state_changed.emit()
		return
	if pending_week_settle:
		_finish_week_bookkeeping()
	else:
		clock_paused = false
		state_changed.emit()


func _apply_effects(a: Dictionary, effects: Dictionary) -> void:
	cash += int(effects.get("cash", 0))
	reputation = clampi(reputation + int(effects.get("reputation", 0)), -5, 10)
	if not a.is_empty():
		a["turns_left"] = int(a["turns_left"]) + int(effects.get("duration_delta", 0))
		a["quality_risk"] = int(a["quality_risk"]) + int(effects.get("quality_risk", 0))
		a["payment_delay"] = maxi(0, int(a["payment_delay"]) + int(effects.get("payment_delay_delta", 0)))
		var bonus := float(effects.get("output_bonus", 0.0))
		if bonus > 0.0:
			a["progress_dev"] += float(a["raw"]["req_dev"]) * bonus * 0.25
		var penalty := float(effects.get("output_penalty", 0.0))
		if penalty > 0.0:
			a["progress_dev"] = maxf(0.0, float(a["progress_dev"]) - float(a["raw"]["req_dev"]) * penalty * 0.3)
			a["progress_qa"] = maxf(0.0, float(a["progress_qa"]) - float(a["raw"].get("req_qa", 0)) * penalty * 0.2)
			message.emit("进度受挫：开发/测试被拖慢一截")
		var energy := int(effects.get("energy", 0))
		if energy != 0:
			for s in staff:
				if s["assigned"] == a["id"]:
					var delta := energy
					var trait_name := str(s.get("trait", ""))
					if energy < 0 and (trait_name == "玻璃心" or trait_name == "Thin-skinned"):
						delta -= 1
					s["energy"] = clampi(int(s["energy"]) + delta, 0, int(s["max_energy"]))
		_apply_effect_risks(a, effects)
	else:
		## No project context — still allow staff resign risks.
		_apply_staff_only_risks(effects)
	var mood := int(effects.get("staff_mood", 0))
	if mood < 0:
		for s in staff:
			var loss := 1
			var trait_name := str(s.get("trait", ""))
			if trait_name == "玻璃心" or trait_name == "Thin-skinned":
				loss = 2
			if owned_props.has("fish_tank"):
				loss = maxi(0, loss - 1)
			s["energy"] = maxi(0, int(s["energy"]) - loss)
			if mood <= -1:
				_adjust_loyalty(s, -2)
		if mood <= -1:
			message.emit("团队士气下滑（忠诚略降）")
	elif mood > 0:
		for s in staff:
			s["energy"] = mini(int(s["max_energy"]), int(s["energy"]) + 1)
			_adjust_loyalty(s, 2)


## Probabilistic project/staff fallout from event choices.
func _apply_effect_risks(a: Dictionary, effects: Dictionary) -> void:
	if a.is_empty():
		_apply_staff_only_risks(effects)
		return
	var pname := str(a["raw"].get("name", "项目"))
	## Extra schedule slip
	var delay_chance := float(effects.get("delay_chance", 0.0))
	var delay_weeks := maxi(1, int(effects.get("delay_weeks", 1)))
	if delay_chance > 0.0 and rng.randf() < delay_chance:
		a["turns_left"] = int(a["turns_left"]) + delay_weeks
		message.emit("项目延期：%s 又拖了 %d 周" % [pname, delay_weeks])
	## Quality landmine
	var q_chance := float(effects.get("quality_spike_chance", 0.0))
	if q_chance > 0.0 and rng.randf() < q_chance:
		a["quality_risk"] = int(a["quality_risk"]) + maxi(1, int(effects.get("quality_spike", 1)))
		message.emit("质量隐患上升：%s" % pname)
	## Client ghosts / walks away
	var ghost_chance := float(effects.get("ghost_chance", 0.0))
	if ghost_chance > 0.0 and rng.randf() < ghost_chance:
		_collapse_project(
			a,
			"跑路",
			"客户跑路：谈崩了，%s 人去楼空。" % pname,
			-2,
			0
		)
		return
	## Project abandoned / shelved
	var abandon_chance := float(effects.get("abandon_chance", 0.0))
	if abandon_chance > 0.0 and rng.randf() < abandon_chance:
		_collapse_project(
			a,
			"烂尾",
			"项目搁置：%s 被甲方单方面叫停。" % pname,
			-1,
			0
		)
		return
	_apply_staff_only_risks(effects, str(a.get("id", "")))


func _apply_staff_only_risks(effects: Dictionary, prefer_project_id: String = "") -> void:
	var resign_chance := float(effects.get("resign_chance", 0.0))
	if resign_chance <= 0.0 or rng.randf() >= resign_chance:
		## Soft loyalty bruise without quit
		var loy := int(effects.get("loyalty_delta", 0))
		if loy != 0:
			for s in staff:
				if prefer_project_id != "" and str(s.get("assigned", "")) != prefer_project_id:
					continue
				_adjust_loyalty(s, loy)
		return
	var victim := _pick_resign_candidate(prefer_project_id)
	if victim.is_empty():
		message.emit("有人想走，但暂时走不了（只剩老板硬撑）")
		return
	var vname := str(victim["name"])
	_staff_resign(str(victim["id"]), 2)
	message.emit("突发事件余波：%s 选择离职" % vname)


func _pick_resign_candidate(prefer_project_id: String = "") -> Dictionary:
	var pool: Array = []
	for s in staff:
		if str(s.get("role", "")) == "boss" or str(s.get("id", "")) == "S00":
			continue
		if str(s.get("role", "")) == "ai":
			continue
		pool.append(s)
	if pool.is_empty():
		return {}
	## Prefer people on the event project, then lowest loyalty.
	var preferred: Array = []
	for s in pool:
		if prefer_project_id != "" and str(s.get("assigned", "")) == prefer_project_id:
			preferred.append(s)
	var use: Array = preferred if not preferred.is_empty() else pool
	use.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("loyalty", 50)) < int(b.get("loyalty", 50))
	)
	return use[0]


func _maybe_spawn_followup_from_event(a: Dictionary, choice: Dictionary, effects: Dictionary) -> void:
	if a.is_empty():
		return
	if bool(a["raw"].get("grey", false)):
		return
	var chance := float(choice.get("spawn_followup_chance", effects.get("spawn_followup_chance", 0.0)))
	# Change-order style: accept scope + cash / delay → chance to become a new project.
	if chance <= 0.0:
		var looks_like_change := int(effects.get("duration_delta", 0)) > 0 or int(effects.get("cash", 0)) >= 4
		var label := str(choice.get("label", ""))
		if looks_like_change and ("变更" in label or "二期" in label or "Change" in label or "phase" in label.to_lower()):
			chance = 0.38
		elif looks_like_change and int(effects.get("cash", 0)) >= 5:
			chance = 0.28
	if chance <= 0.0 or rng.randf() > chance:
		return
	_spawn_followup_project(a, "变更/迭代独立成新项目")


func _event_is_valid(e: Dictionary) -> bool:
	if e.is_empty():
		return false
	if str(e.get("id", "")) == "":
		return false
	if str(e.get("title", "")) == "" and str(e.get("title_en", "")) == "":
		return false
	return e.has("choice_a") or e.has("choice_b") or e.has("choice_c")


## Base weight × optional origin_weight[boss_origin] (cash/comedy flavor).
func _event_roll_weight(e: Dictionary) -> float:
	var w := float(e.get("weight", 10))
	var ow: Variant = e.get("origin_weight", {})
	if typeof(ow) == TYPE_DICTIONARY and boss_origin != "":
		w *= float(ow.get(boss_origin, 1.0))
	return maxf(0.0, w)


func _try_raise_event(a: Dictionary, force: bool = false) -> bool:
	var tags: Array = a["raw"].get("tags", [])
	var chance := float(CHANGE_W.get(a["raw"].get("change_weight", "中"), 0.18))
	if staff.size() <= 1:
		chance *= 0.5
	if turns_since_event >= 2:
		chance = maxf(chance, 0.22 if staff.size() > 1 else 0.12)
	if turns_since_event >= 4:
		chance = maxf(chance, 0.40)
	if force:
		chance = maxf(chance, 0.55)
	if not force and rng.randf() > chance and a["raw"].get("change_weight", "") != "高":
		return false
	var candidates: Array = []
	for raw_e in events_pool:
		if typeof(raw_e) != TYPE_DICTIONARY:
			continue
		var e: Dictionary = raw_e
		if not _event_is_valid(e):
			continue
		## Manual / layoff-only events stay out of the project event pool.
		if bool(e.get("manual_only", false)):
			continue
		if str(e.get("trigger", "")) != "":
			continue
		if float(e.get("weight", 10)) <= 0.0:
			continue
		if int(e.get("unlock_phase", 1)) > phase:
			continue
		if reputation < int(e.get("min_reputation", -999)):
			continue
		var req: Array = e.get("require_tags", [])
		if req.size() > 0:
			var ok := false
			for t in req:
				if t in tags:
					ok = true
					break
			if not ok:
				continue
		if str(e.get("id", "")) == "E08" and not a.get("awaiting_payment", false):
			continue
		if e.get("when", "") == "交付后待回款" and not a.get("awaiting_payment", false):
			continue
		candidates.append(e)
	if candidates.is_empty():
		return false
	var total := 0.0
	for c in candidates:
		total += _event_roll_weight(c)
	if total <= 0.0:
		return false
	var roll := rng.randf() * total
	var acc := 0.0
	var e: Dictionary = candidates[0]
	for c in candidates:
		acc += _event_roll_weight(c)
		if roll <= acc:
			e = c
			break
	# Must copy — resolve used to clear() the shared pool entry and leave hollow events.
	pending_event = e.duplicate(true)
	pending_event_project_id = a["id"]
	clock_paused = true
	event_raised.emit(pending_event, a["id"])
	return true


func _unassign_project_staff(project_id: String) -> void:
	for s in staff:
		if str(s["assigned"]) != project_id:
			continue
		s["assigned"] = ""
		## Stay idle after delivery — player must re-assign (boss may volunteer later).
		s["manual_idle"] = str(s.get("role", "")) != "boss" and str(s.get("id", "")) != "S00"
		staff_assigned.emit(str(s["id"]), "")
	if not has_anyone_working():
		run_while_idle = false
	_recycle_finished_project(project_id, 2)


func _project_progress_ratio(a: Dictionary) -> float:
	var r: Dictionary = a["raw"]
	var need := 0.0
	var got := 0.0
	need += float(r.get("req_dev", 0))
	got += minf(float(a["progress_dev"]), float(r.get("req_dev", 0)))
	need += float(r.get("req_design", 0))
	got += minf(float(a["progress_design"]), float(r.get("req_design", 0)))
	need += float(r.get("req_qa", 0))
	got += minf(float(a["progress_qa"]), float(r.get("req_qa", 0)))
	if need <= 0.0:
		return 1.0
	return got / need


func _try_project_collapse(a: Dictionary) -> bool:
	## 烂尾: overdue + low progress, or very high quality risk mid-flight.
	if bool(a["raw"].get("grey", false)):
		return false
	var left := int(a["turns_left"])
	var ratio := _project_progress_ratio(a)
	var risk := float(a.get("quality_risk", 0))
	var chance := 0.0
	if left <= -1 and ratio < 0.55:
		chance = 0.22 + (0.55 - ratio) * 0.25
	elif left <= 0 and ratio < 0.35 and risk >= 2:
		chance = 0.12
	elif risk >= 4 and ratio < 0.7:
		chance = 0.07
	if chance <= 0.0 or rng.randf() > chance:
		return false
	_collapse_project(
		a,
		"烂尾",
		"项目烂尾：%s（进度约 %d%%，排期崩了）" % [a["raw"]["name"], int(ratio * 100)],
		-2,
		0
	)
	return true


func _roll_client_ghost(a: Dictionary, mid_delay: bool = false) -> bool:
	if bool(a["raw"].get("grey", false)):
		return false
	var risk := str(a["raw"].get("bad_debt_risk", "无"))
	var chance := 0.0
	match risk:
		"高":
			chance = 0.14 if mid_delay else 0.18
		"中":
			chance = 0.06 if mid_delay else 0.09
		"低":
			chance = 0.02 if mid_delay else 0.04
		_:
			chance = 0.01 if mid_delay else 0.02
	chance += float(a.get("quality_risk", 0)) * 0.015
	if reputation <= -2:
		chance += 0.05
	return rng.randf() < chance


func _collapse_project(a: Dictionary, kind: String, log_text: String, rep_delta: int, cash_gain: int) -> void:
	var pname := str(a["raw"]["name"])
	message.emit(log_text)
	if cash_gain != 0:
		cash += cash_gain
	reputation = clampi(reputation + rep_delta, -5, 10)
	_unassign_project_staff(str(a["id"]))
	active.erase(a)
	var phase := "abandoned"
	if kind == "跑路":
		phase = "ghosted"
	elif kind == "烂尾" or kind == "幻觉":
		phase = "abandoned"
	project_status.emit(phase, pname, kind)


func _spawn_followup_project(parent: Dictionary, reason: String) -> void:
	var raw: Dictionary = parent["raw"]
	if bool(raw.get("followup", false)):
		return # no infinite sequel chains from sequels by default
	var base_id := str(raw.get("id", "P"))
	var fid := "FUP_%s_%d_%d" % [base_id, turn, rng.randi() % 1000]
	for p in projects_pool:
		if str(p["id"]) == fid:
			return
	var pay := maxi(12, int(int(raw.get("pay_amount", 20)) * 0.55) + 4)
	var follow: Dictionary = {
		"id": fid,
		"name": "%s · 二期" % raw.get("name", "项目"),
		"name_en": "%s · Phase 2" % raw.get("name_en", raw.get("name", "Project")),
		"client_type": raw.get("client_type", "传统企业"),
		"client_type_en": raw.get("client_type_en", "traditional"),
		"pitch": "「一期差不多了，二期我们再加几块……」",
		"pitch_en": "Phase 1 is fine. Phase 2 just needs a few more modules…",
		"pay": "中",
		"pay_amount": pay,
		"duration": maxi(2, int(raw.get("duration", 4)) - 1),
		"req_design": maxi(0, int(raw.get("req_design", 1))),
		"req_dev": maxi(3, int(int(raw.get("req_dev", 6)) * 0.65)),
		"req_qa": maxi(1, int(int(raw.get("req_qa", 2)) * 0.7)),
		"difficulty": str(raw.get("difficulty", "中")),
		"size": project_size_label(raw, true),
		"crew_size": project_suggested_crew(raw),
		"reputation_need": mini(int(raw.get("reputation_need", 0)), reputation),
		"payment_delay": int(raw.get("payment_delay", 1)),
		"bad_debt_risk": str(raw.get("bad_debt_risk", "低")),
		"change_weight": "中",
		"tags": [],
		"grey": false,
		"followup": true,
		"stage": mini(int(raw.get("stage", 2)), _offer_stage_cap()),
		"accept_bonus": "无",
		"reject_cost": "无",
		"win_text": "二期也收官了。甲方说还有三期可以聊。",
		"fail_text": "二期范围比一期还飘。",
		"win_text_en": "Phase 2 shipped. They mentioned phase 3.",
		"fail_text_en": "Phase 2 scope drifted harder than phase 1.",
	}
	var raw_tags = raw.get("tags", [])
	if typeof(raw_tags) == TYPE_ARRAY:
		follow["tags"] = (raw_tags as Array).duplicate()
	if not (follow["tags"] as Array).has("二期"):
		(follow["tags"] as Array).append("二期")
	projects_pool.append(follow)
	_push_lead(follow, true)
	message.emit("新机会：%s（%s）已挂上线索板" % [follow["name"], reason])
	project_status.emit("followup", str(follow["name"]), reason)


func _resolve_delivery(a: Dictionary) -> void:
	var fail_chance := float(DIFF.get(a["raw"]["difficulty"], 0.18)) + float(a["quality_risk"]) * 0.06
	for s in staff:
		if s["assigned"] != a["id"]:
			continue
		match str(s["role"]):
			"qa":
				fail_chance = maxf(0.04, fail_chance - 0.06)
			"boss":
				fail_chance = maxf(0.04, fail_chance - 0.03)
			"ai":
				fail_chance += 0.04
	if staff.size() <= 1:
		fail_chance *= 0.55
	var pname := str(a["raw"]["name"])
	if rng.randf() < fail_chance:
		# Split: technical crash vs soft 烂尾 flavor
		if float(a.get("quality_risk", 0)) >= 2 and rng.randf() < 0.45:
			_collapse_project(a, "烂尾", "上线前崩盘，项目烂尾：%s — %s" % [pname, a["raw"]["fail_text"]], -2, int(a["raw"]["pay_amount"]) / 5)
		else:
			message.emit("翻车：%s — %s" % [pname, a["raw"]["fail_text"]])
			cash += int(a["raw"]["pay_amount"]) / 3
			reputation = maxi(-5, reputation - 1)
			_unassign_project_staff(str(a["id"]))
			active.erase(a)
			project_status.emit("failed", pname, str(a["raw"].get("fail_text", "")))
		return
	# Grey jobs: chance to get sealed on delivery (big cash risk).
	if bool(a["raw"].get("grey", false)):
		var seal := float(a["raw"].get("seal_risk", 0.25))
		if rng.randf() < seal:
			_unassign_project_staff(str(a["id"]))
			active.erase(a)
			game_ended = true
			clock_paused = true
			message.emit("查封：%s 东窗事发，工作室被一锅端。" % pname)
			project_status.emit("failed", pname, "工作室被查封")
			game_over.emit(false, "灰产东窗事发，工作室被查封。暴利也带不走。")
			state_changed.emit()
			return
	message.emit("交付：%s → 进入待回款" % pname)
	_grow_assigned(a)
	_unassign_project_staff(str(a["id"]))
	a["awaiting_payment"] = true
	a["payment_delay"] = int(a["raw"]["payment_delay"])
	var delay := int(a["payment_delay"])
	if delay <= 0:
		_resolve_payment(a)
	else:
		project_status.emit("delivered", pname, _t_delay(delay))


func _t_delay(delay: int) -> String:
	if delay <= 0:
		return "即时回款"
	return "账期 %d 周" % delay


func _grow_assigned(a: Dictionary) -> void:
	for s in staff:
		if s["assigned"] != a["id"]:
			continue
		if s["role"] == "sales" or s["role"] == "ai":
			continue
		if rng.randf() < 0.65:
			s["level"] = int(s["level"]) + 1
			if int(s["output"]) < 6:
				s["output"] = int(s["output"]) + 1
				message.emit("%s 练级了！产出 %d（Lv%d）" % [s["name"], int(s["output"]), int(s["level"])])
			else:
				message.emit("%s 经验+1（已达产出上限）" % s["name"])
			_mark_raise_pending(s, "练级晋升", "leveled up")


func _resolve_payment(a: Dictionary) -> void:
	var risk := str(a["raw"].get("bad_debt_risk", "无"))
	var pname := str(a["raw"]["name"])
	var amount := int(a["raw"]["pay_amount"])
	var prev_rep := reputation
	var is_grey := bool(a["raw"].get("grey", false))
	# Client ghosts with unpaid invoice
	if not is_grey and _roll_client_ghost(a, false):
		_collapse_project(a, "跑路", "客户跑路：%s 该回款了，人去楼空。" % pname, -2, 0)
		return
	if risk == "中" and rng.randf() < 0.10:
		amount = amount / 2
		message.emit("回款扯皮：%s 只到一半（+%dk）" % [pname, amount])
		cash += amount
		reputation = maxi(-5, reputation - 1)
		project_status.emit("paid", pname, "+%dk（扯皮折扣）" % amount)
	else:
		cash += amount
		if is_grey:
			reputation = maxi(-5, reputation - 1)
			message.emit("灰产回款 +%dk — %s（口碑更差了）" % [amount, a["raw"]["win_text"]])
			project_status.emit("paid", pname, "+%dk · 灰产" % amount)
		else:
			reputation += 1
			message.emit("回款 +%dk — %s" % [amount, a["raw"]["win_text"]])
			project_status.emit("paid", pname, "+%dk" % amount)
	if not is_grey:
		if prev_rep < 1 and reputation >= 1:
			message.emit("口碑起来了！中型项目与招人开始变得现实。")
		elif prev_rep < 2 and reputation >= 2:
			message.emit("工作室有点名气了，大单开始找上门。")
		# Successful delivery sometimes opens phase-2 work
		if not bool(a["raw"].get("followup", false)) and rng.randf() < 0.32:
			_spawn_followup_project(a, "一期收官，二期意向")
	elif reputation <= -2:
		message.emit("口碑很差：正规高级单不会来，灰产倒是一直在招手。")
	_unassign_project_staff(str(a["id"]))
	active.erase(a)


func _pay_wages() -> void:
	var wages := 0
	for s in staff:
		wages += int(s["wage"])
	# Opening cushion: first two weeks only half payroll.
	if turn <= 2 and wages > 0:
		wages = maxi(1, int(ceili(float(wages) * 0.5))) if wages > 1 else wages
		message.emit("开局缓冲：本周工资半价 -%dk" % wages)
	else:
		message.emit("支付工资 -%dk" % wages)
	last_wages_paid = wages
	cash -= wages


## Compat shims for old bots / UI
func end_turn() -> void:
	message.emit("时间自己在走——用上方倍速，不必点结束回合")


func choose_micro(action: String, target_staff_id: String = "") -> void:
	use_boost(action, target_staff_id)


func apply_micro_work(action: String, target_staff_id: String = "") -> bool:
	return use_boost(action, target_staff_id)


func finish_week() -> void:
	advance_week_for_test()
