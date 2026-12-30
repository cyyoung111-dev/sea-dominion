extends Control
const Recovery = preload("res://scripts/core/recovery_review.gd")
const Hull = preload("res://scripts/naval/hull_identity.gd")

const Regional = preload("res://scripts/regional_campaign.gd")
const HistoricalExpansion = preload("res://scripts/historical_expansion.gd")
const StrategicNations = preload("res://scripts/strategic_nations.gd")
const BasePorts = preload("res://scripts/base_ports.gd")
const WorldRegistry = preload("res://scripts/world_registry.gd")
const NavalRoster = preload("res://scripts/naval_roster.gd")
const CampaignState = preload("res://scripts/core/campaign_state.gd")
const ScenarioState = preload("res://scripts/core/scenario_state.gd")
const WORLD = preload("res://data/world_registry.json")
const ROSTER = preload("res://data/naval_roster.json")
const PORTRAITS = preload("res://data/historical_portraits.json")
const MEETING_BIOGRAPHIES = preload("res://data/meeting_biographies.json")
const WEB_ARCHIVE = preload("res://data/web_entity_archive.json")
const YardReadiness = preload("res://scripts/core/yard_readiness.gd")
const TradeLedger = preload("res://scripts/core/monthly_trade_ledger.gd")
const BudgetPlan = preload("res://scripts/core/council_budget.gd")
const OpeningNetwork = preload("res://scripts/core/historic_opening_network.gd")
const HistoricOpening = preload("res://scripts/core/historic_opening.gd")
const ART = preload("res://scripts/ui/fleet_art.gd")
const FeedbackSound = preload("res://scripts/ui/feedback_sound.gd")
var feedback_sound := FeedbackSound.new()
const GOALS = preload("res://data/national_goals.json")
const REL = {"ally":"동맹", "peace":"평화", "war":"전쟁", "truce":"휴전", "neutral":"중립", "self":"자국"}
const RES = {"steel":"철강", "food":"식량", "oil":"석유", "parts":"부품"}
var campaign: CampaignState = CampaignState.new()
var saver = preload("res://scripts/save/campaign_save.gd").new()
var playtest_session: bool = false
const OpeningStrategy = preload("res://scripts/core/council_strategy.gd")
var strategy_trial: OpeningStrategy = OpeningStrategy.new()
var strategy_resources: Label
var council_fleet_page := 0
var opening_staff_confirmed := false
var opening_network: Dictionary = {}
var tactical_cost_buttons: Array[Dictionary] = []
var advisor_execute_button: Button
var advisor_repeat_button: Button
var advisor_rehear_button: Button
var advisor_repeat_expected: Dictionary = {}
var advisor_repeat_epoch := -1
var regular_capital_open := false
var council_economic_policy_open := false
var council_program_focus := ""
var council_program_more := false
var council_civil_open := false
var council_civil_kind := "commerce"
var council_civil_more := false
var capital_preferred_hull := ""
var capital_debate_open := false
var capital_heard_role := ""
var council_settlement_open := false
var warning_comparison_port := -1
var warning_partner_port := -1
var warning_port_page := 0
var advisor_scene_step := 0
var advisor_read_agendas: Array[Dictionary] = []
var advisor_read_campaign := 0
var advisor_read_turn := -1
const AFFILIATED_REGION_GOAL := "목표 해역 내 자국·동맹 항구"
var advisor_has_debaters := false
var advisor_back_button: Button
var advisor_priority_button: Button
var policy_trade_return: String = ""
var policy_trade_return_turn: int = -1
var policy_trade_return_section: String = ""
var advisor_quick_sections: HBoxContainer
var advisor_quick_results: Button
var council_month_result := ""
var council_victory_expanded := false
var council_choices := preload("res://scripts/core/council_choices.gd").new()
var council_budget_button: Button
var chart_art_button: Button
var chart_art_id := -1
const OFFICE_ICONS := {"operations":"compass","logistics":"anchor","administration":"home","diplomacy":"diplomacy","intelligence":"log","shipyard":"port","finance":"eco-banner","admiral":"combat","deputy":"flag","aviation":"log","submarine":"anchor"}
var trial_office_button: Button
var trial_merits: Dictionary = {}
var trial_merit_events: Dictionary = {}
const GUEST_ROLES := {"aviation":"해군항공 전문가","submarine":"잠수함 전문가"}
const TRIAL_ROLES := {"operations":"작전참모","logistics":"군수참모","administration":"내정담당관","diplomacy":"외교담당관","intelligence":"정보참모","shipyard":"조선·정비 담당관","finance":"재정담당관","admiral":"제독","deputy":"부관","aviation":"해군항공 전문가 (안건 참석)","submarine":"잠수함 전문가 (안건 참석)"}
var regular_play_controls: Array[Control] = []
var playtest_entry: Button
var chosen_side: String = "jp"
var chosen_year: int = 0
var turn: int = 1
var start_button: Button
const Representative = preload("res://scripts/ui/national_representative.gd")
const WebBrief = preload("res://scripts/ui/web_campaign_brief.gd")
const CAMPAIGN_THEATERS = preload("res://data/campaign_theaters.json")
const CampaignPortBrief = preload("res://scripts/ui/campaign_port_brief.gd")
const DisplayFont = preload("res://assets/ui/sd-heading.otf")
const BodyFont = preload("res://assets/ui/sd-hangul.otf")
const TechFont = preload("res://assets/ui/sd-technical.otf")
const LatinFont = preload("res://assets/ui/sd-latin-fallback.ttf")
var type_choice: int = 1
var academy: VBoxContainer
var chart_filters: HFlowContainer
var chart_state: Label
var chart_buttons: Dictionary = {}
var camp_controls: HFlowContainer
var first_panel: PanelContainer
var first_hint: Label
var first_title: Label
var first_prepare: Button
var advisor_details: VBoxContainer
var advisor_scroll: ScrollContainer
var headquarters_seen := 0
var headquarters_emergency: Array[String] = []
var headquarters_dialog: AcceptDialog
var headquarters_revision := 0
var advisor_note: Label
const MEETING_ART := {
	# Original illustrations: no archival photo or actual historical likeness.
	"trade_council":"res://assets/painted-daylight/trade-council-seven.webp",
	"trade_pier":"res://assets/painted-daylight/trade-oil-civilian-pier.webp",
	"trade_switch":"res://assets/painted-daylight/trade-supplier-change.webp",
	"trade_hold":"res://assets/painted-daylight/trade-suspended-berth.webp",
	"trade_reserve":"res://assets/painted-daylight/trade-warehouse-reserve.webp",
	"trade_competition":"res://assets/painted-daylight/trade-shared-quay.webp",
	"trade_contract_ledgers":"res://assets/painted-daylight/trade-contract-ledgers.webp",
	"trade_alternate_market":"res://assets/painted-daylight/trade-alternate-market.webp",
	"reserve_review":"res://assets/painted-daylight/reserve-review-harbor.webp",
	"reserve_cash":"res://assets/painted-daylight/reserve-review-treasury.webp",
	"council":"res://assets/menu-daylight/staff-council-seven-v2.webp",
	"headquarters":"res://assets/menu-daylight/headquarters-report-v1.webp"
}
var meeting_art_cache: Dictionary = {}
var advisor_banner: TextureRect
var council_footer_buttons: Array[Button] = []
var advisor_category: String = "fleets"
var council_last_tab := ""
var council_last_tab_turn := 0
var advisor_category_buttons: Dictionary = {}
var advisor_terms: Dictionary = {}
var advisor_decision: HBoxContainer
var advisor_result := ""
var advisor_return_scroll := 0
var council_workspace_return: Dictionary = {}
var council_resume_button: Button
var advisor_review_epoch := 0
const COUNCIL_SKILLS := {
	"operations":["command","maneuver"],"logistics":["logistics","command"],
	"administration":["politics","logistics"],"diplomacy":["diplomacy","politics"],
	"intelligence":["intel","command"],"shipyard":["logistics","maneuver"],"finance":["politics","diplomacy"],
}
const COUNCIL_TABS := ["fleets","home","foreign"]
const COUNCIL_OFFICES := {"operations":"작전참모","logistics":"군수참모","administration":"내정담당관","diplomacy":"외교담당관","intelligence":"정보참모","shipyard":"조선·정비 담당관","finance":"재정담당관"}
var advisor_toggle: Button
var advisor_dialog: AcceptDialog
var advisor_details_open: bool = false
var advisor_detail_turn: int = 0
var council_dispatch_expanded := false
var priority_group_open: Dictionary = {}
var priority_group_scope := ""
var council_scroll_scope := ""
var council_scroll_positions: Dictionary = {}
var council_scroll_revision := 0
var economic_strategy_scope := ""
var economic_strategy_open := false
var council_current_dispatch_expanded := false
var council_history_open := false
const ILLUSTRATION_LAYOUT := {"person":Vector2(185,231.25),"ship":Vector2(480,300),"port":Vector2(530,331.25)}

var active_game_page: int = -1
var chart_page_button: Button
var chart_options: HFlowContainer
var chart_options_button: Button
var chart_options_open: bool = false
var game_settings_open: bool = false
var turn_digest: Label
var settlement_panel: Control
var settlement_ports: Label
var settlement_cash: Label
var settlement_goods: Label
var settlement_outlook: Label
var settlement_brief: Label
var settlement_detail_button: Button
var settlement_council_button: Button
var month_review_expanded := false
var month_review_scope := ""
var settlement_details_expanded := false
var settlement_report_key := ""
var resource_strip: VBoxContainer
var mobile_resource_detail: AcceptDialog
const RESOURCE_KEYS := ["gold","steel","food","oil","parts"]
const RESOURCE_NAMES := {"gold":"자금","steel":"철강","food":"식량","oil":"석유","parts":"부품"}
var resource_values: Dictionary = {}
var council_resource_values: Dictionary = {}
var regional_focus: Label
const BuildStamp = preload("res://scripts/ui/build_stamp.gd")
const SETUP_FOOTER_HEIGHT := 49.0
const UI_BODY_SIZE := 15
const UI_CONTROL_SIZE := UI_BODY_SIZE
const UI_DETAIL_SIZE := UI_BODY_SIZE
const UI_SECTION_SIZE := 17
const UI_TAP_HEIGHT := 42
const UI_COMPACT_HEIGHT := 38
var setup_frame: MarginContainer
var setup_footer: PanelContainer
var setup_tabs_dock: PanelContainer
var setup_tabs_row: GridContainer
var setup_tabs_index := 0
var home_new_entry: Button
var home_mode_note: Label
var setup_section: String = "settings"
var fleet_touch_panel: Control
var fleet_touch_index := -1
var fleet_touch_point := Vector2.ZERO
var fleet_touch_scroll := 0
var fleet_touch_dragged := false
var fleet_touch_owned := false
var fleet_touch_candidate: BaseButton
var briefing_touch := -1
var briefing_touch_origin := Vector2.ZERO
var briefing_scroll_origin := 0
var briefing_last_point := Vector2.ZERO
var briefing_dragged := false
var briefing_link: LinkButton
var setup_section_buttons: Dictionary = {}
var setup_settings: Array[Control] = []
var setup_selection: Label
var setup_map_home_key := ""
var setup_country_pinned := false
var setup_theater_pinned := false
var setup_reveal_country := false
var setup_title: Label
var faction_filters: GridContainer
var time_cards: GridContainer
var theater_cards: GridContainer
var nation_cards: GridContainer
var nation_pages: HBoxContainer
var nation_page: int = 0
var expanded_choices: bool = false
var sector_context_row: Label
var browse_sector: String = "atlantic"
var setup_theme: Theme
var dossier_art: TextureRect
var dossier_header: Control
var setup: VBoxContainer
var home_screen: VBoxContainer
var home_continue: Button
var home_archive: Button
var start_save_review: ConfirmationDialog
var archive_menu: AcceptDialog
var home_note: Label
var home_cover: TextureRect
var home_actions: GridContainer
var save_controls: HFlowContainer
var map_tools: HFlowContainer
var map_legend: Label
var brief_body: VBoxContainer
var faction_body: VBoxContainer
var faction_panel: VBoxContainer
var participant_count: Label
var participant_toggle: CheckButton
var selected_group: String = "active"
var faction_page: int = 0
var manual_participants: Array = []
var game_panel: VBoxContainer
var map_view: Control
var map_expand_button: Button
var map_expanded := false
var briefing_fold_button: Button
var briefing_folded := false
var game_page_scroll: Dictionary = {}
var game_scroll_revision := 0
var finance_label: Label
var goal_label: Label
var port_info: Label
var message: Label
var fleet_info: Label
var ship_art: TextureRect
var person_art: TextureRect
var ship_art_note: Label
var person_art_note: Label
var photo_button: Button
var ship_archive_button: Button
var port_archive_button: Button
var representative_button: Button
var representative_info: Label
var representative_art: TextureRect
var representative_art_note: Label
var archive_dialog: AcceptDialog
var archive_image: TextureRect
var archive_note: Label
var archive_source: Button
var archive_license: Button
var archive_key: String = ""
var archive_record: Dictionary = {}
var photo_request: HTTPRequest
var photo_cache: Dictionary = {}
var photo_pending: String = ""
var tactical_icons: Dictionary = {}
var trade_info: Label
var government_info: Label
var regular_personnel_button: Button
var regular_council_personnel: Button
var regular_personnel_dialog: AcceptDialog
var logs: Label
var start_year: OptionButton
var start_nation: OptionButton
var start_region: OptionButton
var posture_choice: OptionButton
var port_art: TextureRect
var port_art_caption: Label
var start_difficulty: OptionButton
var start_scope: OptionButton
var start_goal: OptionButton
var setup_mobile_choices: VBoxContainer
var setup_selector_chips: Dictionary = {}
var fleet_choice: OptionButton
var battle_fleet_choice: OptionButton
var battle_readiness_notice: Label
var battle_direct_button: Button
var battle_auto_button: Button
var battle_attacker_displayed := -1
var destination_choice: OptionButton
var fleet_destination_note: Label
var fleet_movement_button: Button
var fleet_capture_button: Button
var fleet_foreign_button: Button
var fleet_battle_review_button: Button
var fleet_destination_menu: AcceptDialog
var battle_review_notice: Label
var battle_review_clear: Button
var battle_review_port := -1
var battle_review_attacker := -1
var battle_review_campaign := 0
var battle_map_result_button: Button
var battle_map_receipt: Dictionary = {}
var battle_outcome_port := -1
var battle_outcome_owner := ""
var ship_choice: OptionButton
var transfer_choice: OptionButton
var build_port: OptionButton
var build_ship: OptionButton
var yard_note: Label
var yard_status_button: Button
var yard_status_panel: VBoxContainer
var yard_status_expanded := false
var enemy_choice: OptionButton
var port_choice: OptionButton
var development_focus: VBoxContainer
var development_region: OptionButton
var development_note: Label
var civil_programs: VBoxContainer
var infrastructure_panel: VBoxContainer
var infrastructure_expanded := false
var civic_review: ConfirmationDialog
var civilian_planning: VBoxContainer
var civilian_research_body: VBoxContainer
var civilian_investment_body: VBoxContainer
var civilian_investment_kind := ""
var civilian_candidate_more := false
var supply_planner: VBoxContainer
var supply_confirmation: ConfirmationDialog
var civil_confirmation: ConfirmationDialog
var civil_access_box: VBoxContainer
var civil_access_port: OptionButton
var civil_access_note: Label
var civil_access_action: Button
var canal_trade_note: Label
var development_art_button: Button
var partner_choice: OptionButton
var person_choice: OptionButton
var staff_role: OptionButton
var compact_game_dock: PanelContainer
var compact_turn_button: Button
var game_dock_wide_buttons: Array[Button] = []
var map_battle_review: Button
var government_appoint_button: Button
var government_remove_button: Button
var government_person_info: Button
var command_choice: OptionButton
var government_command_quote: Label
var policy_choice: OptionButton
var trade_partner: OptionButton
var trade_origin: OptionButton
var trade_destination: OptionButton
var trade_resource: OptionButton
var trade_direction: OptionButton
var trade_route: OptionButton
var trade_policy: OptionButton
var trade_reserve: SpinBox
var trade_quantity: LineEdit
var trade_confirmation: ConfirmationDialog
var battle_preparation: VBoxContainer
var battle_panel: VBoxContainer
var battle_grid: GridContainer
var battle_status: Label
var battle_notice := ""
var emergency_repair_button: Button
var offers_button: Button
var battle_result: Label
var battle_board_scroll: ScrollContainer
var battle_log_toggle: Button
var battle_log: Label
var battle_log_dialog: AcceptDialog
var battle_log_scroll: ScrollContainer
var battle_log_summary: Label
var battle_log_close_button: Button
var battle_log_result_button: Button
var battle_log_campaign := 0
var selected_unit: String = ""
var selected_battle_target := ""
var battle_fire_button: Button
var battle_target_note: Label
var selected_port: int = -1
var tabs: TabContainer
var quick_panel: HFlowContainer
var quick_status: Label
var navigation: HFlowContainer
var secondary_navigation: HFlowContainer
var navigation_more: Button
var navigation_expanded := false
var navigation_tabs: Array[Button] = []
const MENU_PLATES = ["fleet","economy","diplomacy","tactical","chronicle"]
var action_feedback: Label
var feedback_toast: PanelContainer
var feedback_text: Label
var feedback_timer: Timer
var spending_confirmation: ConfirmationDialog
var blocked_capture_review: Button
var battle_choice_note: Label
var delegation_order: OptionButton
var blocked_capture: Dictionary = {}
var mobile_turn: Button
var turn_end_prompt: ConfirmationDialog
var direct_turn_at := -1000
var direct_turn_campaign := 0
var intel_other: OptionButton
var history_choice: CheckButton
var setup_jump: Button
@onready var status: Label = $Center/Panel/Status
@onready var end_turn: Button = $Center/Panel/EndTurn

func _ready() -> void:
	playtest_session = "--playtest" in OS.get_cmdline_user_args()
	_setup_theme()
	_read_type_choice()
	add_child(feedback_sound)
	_build_campaign_controls()
	_build_feedback_toast()
	_build_home($Center/Panel)
	_set_type_choice(type_choice)
	_home()
	get_viewport().size_changed.connect(_responsive_layout)
	call_deferred("_responsive_layout")
	end_turn.pressed.connect(_advance_turn) # legacy internal scene smoke entry
	if "--smoke-test" in OS.get_cmdline_user_args():
		_run_smoke_test()

func _nation_name(side: String) -> String:
	var y: int = _country_preview_year()
	var m: int = campaign.scenario.month(y)
	if not campaign.side.is_empty() and not setup.is_visible_in_tree():
		var moment: Array = campaign.current_date()
		y = int(moment[0])
		m = int(moment[1])
	return WebBrief.name_for(side,y,str(WORLD.data["nations"].get(side,side)),m)

func _port_name(id: int) -> String:
	return str(WORLD.data["ports"][id]["name"]) if id >= 0 and id < WORLD.data["ports"].size() else "—"

func _label(parent: Control, value: String = "") -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)
	return label

func _row(parent: Control) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 5)
	parent.add_child(row)
	return row

func _option(parent: Control, tooltip: String) -> OptionButton:
	var option := OptionButton.new()
	option.add_theme_constant_override("icon_max_width",28)
	option.custom_minimum_size = Vector2(150,UI_TAP_HEIGHT)
	option.add_theme_font_size_override("font_size",UI_CONTROL_SIZE)
	option.clip_text = true
	option.fit_to_longest_item = false
	option.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	option.set_meta("selection_caption",tooltip)
	parent.add_child(option)
	option.item_selected.connect(func(_index): _update_option_caption(option))
	option.get_popup().about_to_popup.connect(func():
		var width := maxi(150,int(option.get_viewport_rect().size.x)-16)
		option.get_popup().max_size = Vector2i(width,340))
	_update_option_caption(option)
	return option

# A prompt is presentation, not an OptionButton item: it cannot become an action target.
func _update_option_caption(option: OptionButton) -> void:
	for chip: Button in setup_selector_chips.get(option,[]):
		chip.set_pressed_no_signal(int(chip.get_meta("option_index"))==option.selected)
	var caption := str(option.get_meta("selection_caption","항목"))
	var full := option.get_item_text(option.selected) if option.selected>=0 else ""
	if option.selected<0:
		option.text = caption + (" 선택" if option.item_count>0 else " 없음")
	option.tooltip_text = caption + ("\n"+full if not full.is_empty() else "\n"+option.text)
	var detail = option.get_meta("selection_detail") if option.has_meta("selection_detail") else null
	if is_instance_valid(detail):
		detail.text = full
		var available := option.size.x - 64.0 # arrow, icon and theme padding
		var font := option.get_theme_font("font")
		var required := font.get_string_size(full,HORIZONTAL_ALIGNMENT_LEFT,-1,option.get_theme_font_size("font_size")).x
		detail.visible = not full.is_empty() and required > available
	if option.has_method("set_accessibility_name"):
		option.call("set_accessibility_name",caption)
		option.call("set_accessibility_description",full if not full.is_empty() else option.text)
	if option==destination_choice and is_instance_valid(fleet_destination_note):
		_refresh_fleet_destination_note()

func _unselect_option(option: OptionButton) -> void:
	option.select(-1)
	_update_option_caption(option)

func _clear_option(option: OptionButton) -> void:
	option.clear()
	_update_option_caption(option)

func _item(option: OptionButton, label: String, value) -> void:
	option.add_item(label)
	option.set_item_metadata(option.item_count - 1, value)
	option.set_item_tooltip(option.item_count - 1, label)
	if option.selected==option.item_count-1:
		_update_option_caption(option)

func _selected(option: OptionButton, fallback = null):
	return option.get_selected_metadata() if option.selected >= 0 else fallback

func _select_value(option: OptionButton, value) -> bool:
	for i in range(option.item_count):
		if option.get_item_metadata(i) == value:
			option.select(i)
			_update_option_caption(option)
			return true
	return false

func _button(parent: Control, label: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size.y = UI_TAP_HEIGHT
	button.add_theme_font_size_override("font_size",UI_CONTROL_SIZE)
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _tab(title: String) -> VBoxContainer:
	var panel := VBoxContainer.new()
	panel.name = title
	panel.add_theme_constant_override("separation", 8)
	tabs.add_child(panel)
	return panel

func _build_campaign_controls() -> void:
	var panel: VBoxContainer = $Center/Panel
	end_turn.text = "턴 종료"
	end_turn.hide()
	setup_frame = MarginContainer.new()
	for edge in ["left","right","top","bottom"]:
		setup_frame.add_theme_constant_override("margin_"+edge,7)
	panel.add_child(setup_frame)
	setup = VBoxContainer.new()
	setup_frame.add_child(setup)
	setup_theme = theme.duplicate() as Theme
	setup_theme.default_font_size = UI_BODY_SIZE
	setup.theme = setup_theme
	setup.add_theme_constant_override("separation",4)
	var header := _paper(setup,Color("#243a42"),true)
	setup_title = _label(header,"새 캠페인")
	_display_heading(setup_title,19)
	setup_selection = _label(header)
	setup_selection.add_theme_color_override("font_color",Color("#c8d8db"))
	setup_tabs_row = GridContainer.new()
	var section_row := setup_tabs_row
	section_row.columns = 4
	section_row.add_theme_constant_override("h_separation",4)
	setup.add_child(section_row)
	setup_tabs_index = section_row.get_index()
	setup_tabs_dock = PanelContainer.new()
	add_child(setup_tabs_dock)
	setup_tabs_dock.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	setup_tabs_dock.offset_bottom = 50
	setup_tabs_dock.z_index = 2
	var dock_skin := _command_style(Color("#142b38"),Color("#576c70"))
	dock_skin.set_corner_radius_all(0)
	dock_skin.content_margin_top = 3
	dock_skin.content_margin_bottom = 3
	setup_tabs_dock.add_theme_stylebox_override("panel",dock_skin)
	setup_tabs_dock.hide()
	for key in ["settings","brief","factions","map"]:
		var button := _button(section_row,{"settings":"설정","brief":"브리핑","factions":"참가국","map":"항구 지도"}[key],_open_setup_section.bind(key))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_compact_setup_button(button,UI_COMPACT_HEIGHT,UI_CONTROL_SIZE)
		button.toggle_mode = true
		button.add_theme_stylebox_override("pressed",_command_style(Color("#635033"),Color("#ebc881")))
		button.add_theme_color_override("font_pressed_color",Color("#fff1d0"))
		setup_section_buttons[key] = button
	var time_panel := _paper(setup,Color("#172b37"),true)
	_display_heading(_label(time_panel,"시작 시점"),UI_SECTION_SIZE)
	start_year = OptionButton.new()
	time_panel.add_child(start_year)
	start_year.hide()
	for yi in range(CampaignState.YEARS.size()):
		var y: int = CampaignState.YEARS[yi]
		_item(start_year,"%d년 %02d월 · %s" % [y,campaign.scenario.month(y),campaign.scenario.TITLES[y]],yi)
	start_year.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_year.custom_minimum_size.y = 44
	start_year.clip_text = true
	start_year.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	start_year.item_selected.connect(_year_changed)
	time_cards = GridContainer.new()
	time_cards.columns = 1
	time_cards.add_theme_constant_override("v_separation",3)
	time_panel.add_child(time_cards)
	var theater_panel := _paper(setup,Color("#172b37"),true)
	_display_heading(_label(theater_panel,"해전 권역"),UI_SECTION_SIZE)
	theater_cards = GridContainer.new()
	theater_panel.add_child(theater_cards)
	sector_context_row = _label(theater_panel)
	sector_context_row.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
	sector_context_row.add_theme_color_override("font_color",Color("#aec8cc"))
	var country_panel := _paper(setup,Color("#172b37"),true)
	_display_heading(_label(country_panel,"플레이 국가"),UI_SECTION_SIZE)

	start_nation = _option(country_panel,"플레이 국가")
	_filter_nations()
	start_nation.item_selected.connect(_country_list_changed)
	start_nation.custom_minimum_size.y = 44
	start_nation.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_nation.clip_text = true
	start_nation.get_popup().add_theme_constant_override("icon_max_width",30)
	start_nation.get_popup().max_size.y = 390
	start_nation.hide()
	nation_cards = GridContainer.new()
	nation_cards.add_theme_constant_override("h_separation",4)
	nation_cards.add_theme_constant_override("v_separation",4)
	country_panel.add_child(nation_cards)
	nation_pages = HBoxContainer.new()
	country_panel.add_child(nation_pages)
	brief_body = _paper(setup,Color("#172b37"),true)
	faction_panel = _paper(setup,Color("#1a313c"))
	_display_heading(_label(faction_panel,"캠페인 규모 · 참가국"),UI_SECTION_SIZE)
	var scope_options := _row(faction_panel)
	start_scope = _option(scope_options,"참가국 수")
	_item(start_scope,"국가·시대별 추천 · 배경국 포함",0)
	for count in [4,8,12,27]:
		_item(start_scope,{"4":"소형","8":"중형","12":"대형","27":"세계"}[str(count)] + " · %d개국" % count,count)
	participant_toggle = CheckButton.new()
	participant_toggle.text = "참가국 직접 선택"
	participant_toggle.toggled.connect(_toggle_manual_participants)
	faction_panel.add_child(participant_toggle)
	participant_count = _label(faction_panel)
	faction_filters = GridContainer.new()
	faction_filters.columns = 3
	faction_filters.add_theme_constant_override("h_separation",4)
	faction_filters.add_theme_constant_override("v_separation",4)
	faction_panel.add_child(faction_filters)
	for key in ["active","all","war","ally","neutral","other"]:
		var choice := _button(faction_filters,{"active":"참가","all":"전체","war":"교전","ally":"동맹","neutral":"중립","other":"그 외"}[key],func(): selected_group = key; faction_page = 0; _preview())
		_compact_setup_button(choice,42,UI_CONTROL_SIZE)
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.toggle_mode = true
		faction_chips[key] = choice
		var ink: Color = RELATION_INKS.get(key,Color("#e4ebee"))
		for state in ["font_color","font_focus_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
			choice.add_theme_color_override(state,ink)
		choice.add_theme_stylebox_override("pressed",_command_style(Color("#43535a"),ink))
		choice.add_theme_stylebox_override("hover_pressed",_command_style(Color("#43535a"),ink))
	faction_body = VBoxContainer.new()
	faction_panel.add_child(faction_body)
	var modifiers := _paper(setup,Color("#172b37"),true)
	var row := _row(modifiers)
	start_difficulty = _option(row,"난이도")
	for key in ["easy","normal","hard","expert"]:
		_item(start_difficulty,{"easy":"초급","normal":"중급","hard":"상급","expert":"최상급"}[key],key)
	_select_value(start_difficulty,"normal")
	start_goal = _option(row,"승리 조건")
	for key in ["national","sea","world","survival"]:
		_item(start_goal,{"national":"국가별 목표","sea":"해역 패권","world":"세계 제패","survival":"생존"}[key],key)
	setup_mobile_choices = VBoxContainer.new()
	setup_mobile_choices.name = "MobileSetupChoices"
	modifiers.add_child(setup_mobile_choices)
	for entry in [[start_difficulty,"난이도"],[start_goal,"승리 조건"]]:
		_build_setup_selector(setup_mobile_choices,entry[0],entry[1])
	history_choice = CheckButton.new()
	history_choice.text = "대체역사 정보작전"
	row.add_child(history_choice)
	history_choice.toggled.connect(func(_enabled): _preview())
	for option in [start_scope,start_goal,start_difficulty]:
		option.item_selected.connect(func(_index): _preview())
	setup_settings.assign([time_panel.get_parent(),theater_panel.get_parent(),country_panel.get_parent(),modifiers.get_parent()])
	for card in setup_settings:
		_enable_setup_touch_scroll(card)
	_setup_footer()
	save_controls = _row(panel)
	var save_row := save_controls
	if not playtest_session:
		regular_play_controls.append(_button(save_row,"클라우드",_open_cloud))
		regular_play_controls.append(_button(save_row,"저장",_save_campaign))
		regular_play_controls.append(_button(save_row,"불러오기",_load_campaign))
	_button(save_row, "메인 화면", _return_home)
	_button(save_row,"옵션",_font_settings)
	message = _label(panel)
	turn_digest = _label(panel)
	turn_digest.add_theme_color_override("font_color",Color("#d7e7e5"))
	resource_strip = _build_resource_strip(panel,resource_values)
	resource_strip.hide()
	council_resume_button = _button(panel,"← 참모회의로",_resume_council_workspace)
	council_resume_button.name = "CouncilResumeWorkspace"
	council_resume_button.hide()
	var settlement := _paper(panel,Color("#203643"),true)
	settlement_panel = settlement.get_parent()
	settlement_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settlement_cash = _label(settlement)
	settlement_brief = _label(settlement)
	settlement_brief.name = "MonthlyQuickSummary"
	settlement_brief.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
	settlement_detail_button = _button(settlement,"월말 상세 보기",_toggle_settlement_details)
	settlement_detail_button.name = "MonthlyDetailToggle"
	settlement_detail_button.custom_minimum_size.y=44
	settlement_council_button = _button(settlement,"월말 결과 · 후속 회의",_open_month_review_from_report)
	settlement_council_button.name="MonthlyCouncilFollowup"
	settlement_council_button.custom_minimum_size.y=44
	settlement_council_button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	settlement_goods = _label(settlement)
	settlement_ports = _label(settlement)
	settlement_ports.name = "MonthlyTerritoryReport"
	settlement_outlook = _label(settlement)
	settlement_outlook.name = "MonthlySettlementOutlook"
	for line in [settlement_cash,settlement_goods,settlement_ports,settlement_outlook]:
		line.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
	settlement_panel.hide()
	_build_first_turn(panel)
	map_view = preload("res://scripts/ui/world_map.gd").new()
	map_view.custom_minimum_size = Vector2(0, 290)
	map_tools = _row(panel)
	var map_controls := map_tools
	_button(map_controls, "+", func(): map_view.change_zoom(1.5)).tooltip_text = "지도 확대"
	_button(map_controls, "-", func(): map_view.change_zoom(1.0 / 1.5)).tooltip_text = "지도 축소"
	_button(map_controls, "세계 지도", func(): 
		map_view.reset_view()
		if setup.is_visible_in_tree():
			chart_art_id = -1
			chart_art_button.disabled = true
			port_art.hide()
			port_archive_button.hide()
			port_info.text = "세계 지도 · 항구를 눌러 정보 확인")
	_button(map_controls, "본거지", _focus_home)
	_mark(_button(map_controls,"항구 찾기",_open_port_finder),"port")
	map_expand_button = _button(map_controls,"지도 크게",_toggle_map_expansion)
	map_expand_button.name="MapExpand"
	map_expand_button.custom_minimum_size.y=44
	map_expand_button.hide()
	chart_art_button = _button(map_controls,"선택 항구 그림",_open_chart_port_art)
	_mark(chart_art_button,"anchor")
	chart_art_button.disabled = true
	chart_options = _row(panel)
	_button(chart_options,"유럽",_focus_chart_region.bind(13.0,51.0,6.3))
	_button(chart_options,"지중해",_focus_chart_region.bind(16.0,37.0,7.7))
	chart_options_button = _button(chart_options,"관계 표시",_toggle_chart_options)
	chart_options_button.hide()
	chart_options.hide()
	regional_focus = _label(panel,"지도에서 항구를 누르거나 ‘항구 찾기’를 사용하세요.")
	regional_focus.hide()
	turn_digest.hide()
	goal_label = _label(panel)
	map_view.port_selected.connect(_map_port)
	map_view.nearby_ports_requested.connect(_choose_nearby_port)
	port_info = _label(panel, "지도에서 항구를 선택하세요.")
	port_info.add_theme_color_override("font_color", Color("#f4d18e"))
	quick_status = _label(panel)
	quick_panel = _row(panel)
	_mark(_button(quick_panel,"항구 함대",_open_port_fleet),"anchor")
	_mark(_button(quick_panel,"항구 내정",_open_port_economy),"port")
	_mark(_button(quick_panel,"다음 함대",_next_fleet),"next",true)
	map_battle_review=_button(quick_panel,"선택 항구 교전 검토",_open_map_battle_review)
	map_battle_review.name="MapBattleReview"
	map_battle_review.disabled=true
	quick_panel.hide()
	quick_status.hide()
	navigation = _row(panel)
	panel.move_child(navigation,first_panel.get_index()+1)
	chart_page_button = _button(navigation,"항구 지도",_return_to_chart)
	var fleet_btn := _button(navigation,"함대",_open_tab.bind(0))
	navigation_tabs.append(fleet_btn)
	mobile_turn = _button(navigation,"턴 종료",_confirm_turn)
	navigation_more = _button(navigation,"메뉴",_toggle_navigation_menu)
	secondary_navigation = _row(panel)
	panel.move_child(secondary_navigation,navigation.get_index()+1)
	for i in range(1,5):
		var button := _button(secondary_navigation,["함대","내정·교역","외교·정보국","전투","작전 기록"][i],_open_tab.bind(i))
		navigation_tabs.append(button)
	_button(secondary_navigation,"저장·설정",_toggle_game_settings)
	navigation.hide()
	secondary_navigation.hide()
	chart_filters = _row(panel)
	for key in ["all","own","war","ally","neutral","other"]:
		chart_buttons[key] = _button(chart_filters,{"all":"전체","own":"■ 자국","war":"▲ 교전","ally":"◆ 동맹","neutral":"○ 중립","other":"그 외"}[key],_pick_chart_filter.bind(key))
	chart_state = _label(panel,"보기: 전체")
	panel.add_child(map_view)
	panel.move_child(map_view,mini(chart_options.get_index()+1,map_view.get_index()))
	panel.move_child(port_info,map_view.get_index()+1)
	map_legend = _label(panel,"■ 자국  ◆ 동맹  ▲ 교전  ○ 기타  ● 함대")
	port_art = _art_panel(panel,"port")
	port_art_caption = _label(panel)
	port_art_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	port_art_caption.hide()
	port_archive_button = _button(panel,"항구 상세 · 기록 사진",_open_port_archive)
	port_archive_button.hide()
	game_panel = VBoxContainer.new()
	panel.add_child(game_panel)
	finance_label = _label(game_panel)
	var dossier := _paper(game_panel,Color("#243a42"))
	dossier_header = dossier.get_parent() as Control
	dossier_art = _art_panel(dossier)
	dossier_art.custom_minimum_size.y = 54
	dossier_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	action_feedback = _label(dossier,"함대 작전")
	_display_heading(action_feedback,25)
	blocked_capture_review = _button(dossier,"방어 함대 검토",_open_blocked_capture_review)
	blocked_capture_review.hide()
	tabs = TabContainer.new()
	tabs.tabs_visible = false
	tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	game_panel.add_child(tabs)
	_build_fleet_tab(_tab("함대"))
	_build_economy_tab(_tab("내정·교역"))
	_build_government_tab(_tab("외교·정보국"))
	_build_battle_tab(_tab("전투"))
	_build_compact_game_dock()
	logs = _label(_game_section(_tab("작전 기록"),"최근 보고","가장 최근에 발생한 정산·작전·정보 보고입니다."))
	game_panel.hide()
	_pick_chart_filter("all")
	_preview()

func _theater_info() -> Dictionary:
	for sector in CAMPAIGN_THEATERS.data["theaters"]:
		if sector["key"] == browse_sector:
			return sector
	return CAMPAIGN_THEATERS.data["theaters"][0]

func _filter_nations() -> void:
	var previous: String = str(_selected(start_nation,chosen_side))
	_clear_option(start_nation)
	var y: int = _country_preview_year()
	for side in _theater_info()["keys"]:
		_item(start_nation,WebBrief.name_for(side,y,side,campaign.scenario.month(y)),side)
		var texture := WebBrief.identity(side,y,campaign.scenario.month(y))
		if texture != null:
			start_nation.set_item_icon(start_nation.item_count-1,texture)
	if not _select_value(start_nation,previous):
		var ranked: Array = ScenarioState.period(y)["theaters"].get(browse_sector,[])
		if ranked.is_empty() or not _select_value(start_nation,ranked[0]):
			start_nation.select(0)

func _preview() -> void:
	chosen_side = str(_selected(start_nation, "jp"))
	chosen_year = int(_selected(start_year,0))
	_render_setup_cards()
	if participant_toggle.button_pressed and not manual_participants.has(chosen_side):
		manual_participants.push_front(chosen_side)
	var preview_ports: Array = WORLD.data["ports"].duplicate(true)
	campaign.scenario.owners(preview_ports, CampaignState.YEARS[chosen_year])
	if not history_choice.button_pressed:
		var selected_year: int = CampaignState.YEARS[chosen_year]
		HistoricOpening.adjust_ports(preview_ports,selected_year,campaign.scenario.month(selected_year))
	var active: Array = _active_participants()
	var preview_relations = preload("res://scripts/diplomacy/diplomacy_state.gd").new()
	preview_relations.initialize(Regional.profiles().keys())
	campaign.scenario.relations(preview_relations,Regional.profiles().keys(),CampaignState.YEARS[chosen_year])
	map_view.set_state(chosen_side, preview_ports, preview_relations)
	map_view.preview_participants = active.duplicate()
	var year: int = CampaignState.YEARS[chosen_year]
	setup_selection.text = "%s · %s  /  %s" % [_opening_reference_date(year),campaign.scenario.TITLES[year],WebBrief.name_for(chosen_side,year,chosen_side,campaign.scenario.month(year))]
	map_view.set_fleets([],{},-1,[])
	map_view.select_port(-1)
	_update_chart_caption()
	selected_port = -1
	port_art.hide()
	port_art_caption.hide()
	port_archive_button.hide()
	port_info.text = "지도에서 항구를 선택하세요."
	var names: PackedStringArray = []
	for side in active:
		names.append(_nation_name(side))
	goal_label.text = "%s | 국가 목표: %s | 참가국: %s" % [campaign.scenario.TITLES[CampaignState.YEARS[chosen_year]],GOALS.data[chosen_side][1], ", ".join(names)]
	if _selected(start_goal) == "world":
		goal_label.text += " | 세계 제패는 27개국으로 진행"
	if setup_section == "brief":
		_brief_preview()
		_enable_setup_touch_scroll(brief_body.get_parent(),false)
	if setup_section == "factions":
		_refresh_faction_choices(preview_relations)
		_enable_setup_touch_scroll(faction_panel.get_parent(),false)
	if setup_section=="map":
		var home_key := "%s:%d" % [chosen_side,year]
		if home_key!=setup_map_home_key:
			_focus_setup_map()

func _active_participants() -> Array:
	if participant_toggle.button_pressed and _selected(start_goal,"national") != "world":
		return manual_participants.duplicate()
	return _automatic_participants()

# Shared isolated constructor: both preview and Start use the same game state
# initialization. This never writes a save or changes the active campaign.
func _recommended_opening_mode() -> bool:
	return int(_selected(start_scope,0))==0 and not participant_toggle.button_pressed and str(_selected(start_goal,"national"))!="world"

func _build_opening(side: String, year_index: int, active: Array, goal_mode: String, difficulty: String, alternate: bool, trial_mode: bool, recommended: bool) -> Dictionary:
	var game := CampaignState.new()
	game.ai.difficulty = difficulty
	if not game.start(side,year_index,active,goal_mode):
		return {}
	game.alternate_history = alternate
	game.ai.opening_capture_pacing = not trial_mode and not alternate and difficulty=="easy"
	var strategy = preload("res://scripts/core/council_strategy.gd").new()
	var profile: Dictionary = {}
	var network: Dictionary = {}
	if trial_mode:
		game.naval.add_trial_detachments(game.side,game.year,game.ports)
		profile = HistoricOpening.configure(game)
		network = OpeningNetwork.seed(game,strategy)
		var trial_balance := BudgetPlan.configure_trial_economy(game)
		if not trial_balance.is_empty():
			profile=profile.duplicate(true)
			profile["trial_economy"]=trial_balance
		game.outcome = game.victory.evaluate(game)
		strategy.seed_review(game)
		strategy.offer_directive(game)
	else:
		profile = HistoricOpening.configure_regular(game,true)
		game.strategic_balance_enabled=not alternate
		game.enable_staff_council()
		if recommended:
			game.ai.enable_background(game)
		game.ai.enable_civil_pacts(game)
		game.ai.enable_diplomatic_traits(game)
		game.ai.enable_national_strategy(game)
		game.ai.enable_trade_competition(game)
	return {"game":game,"strategy":strategy,"profile":profile,"network":network}

func _selected_opening(side: String, year_index: int) -> Dictionary:
	return _build_opening(side,year_index,_active_participants(),str(_selected(start_goal,"national")),str(_selected(start_difficulty,"normal")),history_choice.button_pressed,playtest_session,_recommended_opening_mode())

func _start_campaign() -> void:
	if not setup.is_visible_in_tree() or is_instance_valid(start_save_review):return
	var digest: String=saver.current_snapshot_digest() if not playtest_session else ""
	if digest.is_empty():
		_begin_new_campaign()
		return
	var dialog:=ConfirmationDialog.new()
	start_save_review=dialog
	dialog.title="기존 저장 보관 후 새 캠페인"
	dialog.dialog_text="기존 캠페인은 별도 보관함에 저장됩니다. 새 캠페인의 일반 저장이 기존 이어하기 슬롯을 변경합니다. 보관함에서 이전 진행을 다시 열 수 있습니다."
	dialog.dialog_autowrap=true
	dialog.get_ok_button().text="보관하고 새 게임"
	add_child(dialog)
	var close:=func():
		start_save_review=null
		dialog.hide()
		dialog.queue_free()
	dialog.canceled.connect(close)
	dialog.close_requested.connect(close)
	dialog.confirmed.connect(func():
		close.call()
		if not setup.is_visible_in_tree() or playtest_session:return
		if not saver.archive_current_campaign(digest):
			_show_blocker("새 게임 보류","기존 저장 보관 또는 확인에 실패했습니다. 원본은 변경하지 않았습니다.")
			return
		_begin_new_campaign())
	dialog.popup_centered(Vector2i(maxi(240,mini(int(size.x)-24,440)),230))

func _begin_new_campaign() -> void:
	if not setup.is_visible_in_tree():return
	var opening := _selected_opening(chosen_side,chosen_year)
	if opening.is_empty():
		message.text = "캠페인을 시작할 수 없습니다."
		return
	campaign = opening["game"]
	strategy_trial = opening["strategy"]
	trial_merits.clear()
	trial_merit_events.clear()
	opening_staff_confirmed = false
	headquarters_seen = 0
	headquarters_emergency.clear()
	headquarters_revision += 1
	council_month_result = ""
	council_choices.clear()
	council_victory_expanded = false
	_clear_blocked_capture()
	opening_network = opening["network"]
	_show_game()
	_refresh_campaign()
	message.text = "" if campaign.turn == 1 else "함대를 선택해 작전을 시작하세요."
	message.visible = not message.text.is_empty()
	if not "--smoke-test" in OS.get_cmdline_user_args():
		call_deferred("_focus_home")

func _new_campaign() -> void:
	if campaign.side.is_empty() or campaign.battle_active:
		return
	var dialog := ConfirmationDialog.new()
	dialog.title = "새 캠페인"
	dialog.dialog_text = "이 테스트를 종료하고 캠페인을 다시 선택합니다. 기존 저장에는 영향이 없습니다." if playtest_session else "현재 캠페인을 종료하고 선택 화면으로 돌아갑니다.\n현재 진행은 별도 보관함에 보존됩니다. 다음 캠페인 시작 전 일반 저장 갱신도 확인합니다."
	add_child(dialog)
	dialog.confirmed.connect(func():
		if not playtest_session and not saver.archive_live_campaign(campaign):
			dialog.queue_free()
			_show_blocker("새 캠페인 보류","현재 진행을 안전하게 보관하지 못했습니다. 기존 게임을 유지합니다.")
			return
		campaign = CampaignState.new()
		game_panel.hide()
		quick_panel.hide()
		quick_status.hide()
		navigation.hide()
		secondary_navigation.hide()
		status.text = "Godot 시험판 · 1턴"
		turn = 1
		_show_setup()
		dialog.queue_free()
	)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

# Always reachable mobile commands. Existing menus and old save controls are
# unchanged; this dock never issues a command without the existing confirmation.
func _build_compact_game_dock() -> void:
	compact_game_dock=PanelContainer.new()
	compact_game_dock.name="CompactGameDock"
	add_child(compact_game_dock)
	compact_game_dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	compact_game_dock.offset_top=-55
	compact_game_dock.offset_bottom=0
	compact_game_dock.add_theme_stylebox_override("panel",_command_style(Color("#172b37"),Color("#71827b")))
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",3)
	compact_game_dock.add_child(row)
	for item:Array in [["회의",_toggle_advisors],["지도",_return_to_chart],["함대",_open_tab.bind(0)],["내정",_open_tab.bind(1)],["외교",_open_tab.bind(2)],["기록",_open_tab.bind(4)],["메뉴",_compact_open_menu],["턴 종료",_confirm_turn]]:
		var button:=_button(row,item[0],item[1])
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.add_theme_font_size_override("font_size",16)
		button.custom_minimum_size.y=44
		if item[0] in ["함대","내정","외교","기록"]:
			game_dock_wide_buttons.append(button)
			button.hide()
		if item[0]=="턴 종료":compact_turn_button=button
	compact_game_dock.hide()

func _compact_open_menu() -> void:
	if not navigation_expanded:_toggle_navigation_menu()
	if secondary_navigation.visible:
		$Center.ensure_control_visible.call_deferred(secondary_navigation)
	else:
		$Center.ensure_control_visible.call_deferred(navigation)
	$Center.scroll_horizontal=0

func _show_game() -> void:
	_cancel_turn_prompt()
	game_page_scroll.clear()
	game_scroll_revision+=1
	map_expanded=false
	briefing_folded=false
	map_expand_button.text="지도 크게"
	briefing_fold_button.text="요약 접기"
	selected_port=-1
	settlement_report_key=""
	settlement_details_expanded=false
	chart_art_id=-1
	chart_art_button.disabled=true
	map_battle_review.disabled=true
	_unselect_option(build_port)
	_unselect_option(build_ship)
	_unselect_option(port_choice)
	_select_value(development_region,-1)
	_unselect_option(ship_choice)
	battle_review_port=-1
	council_workspace_return.clear()
	council_resume_button.hide()
	advisor_read_agendas.clear()
	battle_attacker_displayed = -1
	_unselect_option(fleet_choice)
	_unselect_option(enemy_choice)
	battle_result.hide()
	battle_map_receipt.clear()
	battle_map_result_button.hide()
	battle_log_result_button.hide()
	battle_log_campaign = 0
	_close_battle_log()
	_close_council()
	advisor_detail_turn = 0
	council_last_tab = ""
	council_last_tab_turn = 0
	chart_options_open = false
	chart_options_button.text = "관계 표시"
	game_settings_open = false
	_close_navigation_menu()
	turn_digest.show()
	resource_strip.show()
	chart_options_button.show()
	home_screen.hide()
	for item in [$Center/Panel/Title,status,save_controls,message,map_tools,goal_label,port_info,chart_filters,chart_state,map_view,map_legend]:
		item.show()
	setup.hide()
	setup_frame.hide()
	setup_footer.hide()
	map_view.setup_preview = false
	map_legend.text = "■ 자국  ◆ 동맹  ▲ 교전  ○ 기타  ● 함대"
	map_view.reset_view()
	_setup_columns()
	game_panel.show()
	_setup_columns()
	call_deferred("_scroll_top")
	quick_panel.show()
	quick_status.show()
	navigation.show()
	_set_game_page(-1)
	$Center/Panel/Title.hide()
	status.hide()
	save_controls.hide()

# Desktop and mobile share one pending action; consume before performing any
# side effect. Godot signals can arrive twice before queue_free actually runs.
func _cancel_turn_prompt() -> void:
	var dialog := turn_end_prompt
	turn_end_prompt = null
	if is_instance_valid(dialog) and not dialog.is_queued_for_deletion():
		dialog.hide()
		dialog.queue_free()

func _consume_turn_prompt(dialog: ConfirmationDialog, expected_game: int, expected_turn: int) -> bool:
	if not is_instance_valid(dialog) or dialog != turn_end_prompt or dialog.is_queued_for_deletion():
		return false
	_cancel_turn_prompt()
	return campaign.get_instance_id()==expected_game and campaign.turn==expected_turn and not campaign.battle_active

func _confirm_turn() -> void:
	if is_instance_valid(turn_end_prompt) or end_turn.disabled or campaign.side.is_empty() or campaign.battle_active:
		return
	if direct_turn_campaign==campaign.get_instance_id() and Time.get_ticks_msec()-direct_turn_at<350:
		return
	if playtest_session and _headquarters_due():
		_open_headquarters(false)
		return
	var available: int = 0
	for fleet in campaign.naval.fleets:
		if fleet["side"] == campaign.side and fleet["used"] != campaign.turn and campaign.combat.strength(fleet,campaign.naval.ships) > 0:
			available += 1
	var deferred: Dictionary = campaign.council_deferred_move if not playtest_session else {}
	var due: bool = deferred.get("due",-1)==campaign.turn
	var exact_alerts:Array[int]=campaign.current_port_alerts()
	var alerts:Array[int]=exact_alerts.duplicate()
	var warning_rows:=_council_opening_port_warnings(exact_alerts)
	if not playtest_session:
		alerts.clear()
	for warning:Dictionary in warning_rows:
		if int(warning["port"]) not in alerts:alerts.append(int(warning["port"]))
	for id:int in exact_alerts:
		if id not in alerts:alerts.append(id)
	if available == 0 and not due and alerts.is_empty():
		# No confirmation is shown on this path. Suppress a double-tap rather
		# than accidentally settle two months with one gesture.
		direct_turn_campaign=campaign.get_instance_id()
		_advance_turn()
		direct_turn_at=Time.get_ticks_msec()
		return
	var dialog := ConfirmationDialog.new()
	turn_end_prompt=dialog
	var expected_turn:int=campaign.turn
	var expected_game:int=campaign.get_instance_id()
	if due:
		dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.name = "TurnEndConfirmation"
	dialog.title = "턴 종료"
	dialog.ok_button_text = "다음 달로"
	dialog.get_cancel_button().text = "취소"
	dialog.dialog_text = "행동 가능한 함대 %d개가 남았습니다. 다음 달로 진행할까요?" % available if available>0 else "다음 달로 진행할까요?"
	if due:
		dialog.dialog_text += "\n\n미집행 보류 안건: %s → %s. 지금 넘기면 재검토 기한이 끝납니다." % [_port_name(deferred["origin"]),_port_name(deferred["port"])]
		dialog.ok_button_text = "넘어가기"
		dialog.add_button("재검토",true,"deferred_review")
		dialog.custom_action.connect(func(action):
			if action!="deferred_review" or not _consume_turn_prompt(dialog,expected_game,expected_turn):
				return
			if not advisor_dialog.visible:
				_toggle_advisors()
			_choose_advisor_category("priority")
			var card := advisor_details.find_child("DeferredCouncilMove",true,false) as Control
			if card!=null:
				_scroll_to_council_priority_warning.call_deferred(card))
	if not alerts.is_empty():
		dialog.get_label().autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		dialog.dialog_text+="\n\n항구 경보 · 실제 조건 확인 %d곳 / 일반 주의 %d곳 · %s. 소유권 변동을 보장하거나 예측하는 것이 아닙니다." % [exact_alerts.size(),alerts.size()-exact_alerts.size(),_council_month_port_names(alerts)]
		dialog.add_button("경보 검토",true,"port_alert_review")
		var wanted:int=alerts[0]
		dialog.custom_action.connect(func(action):
			if action!="port_alert_review" or not _consume_turn_prompt(dialog,expected_game,expected_turn):return
			if not advisor_dialog.visible:_toggle_advisors()
			if advisor_dialog.visible:
				_choose_advisor_category("priority")
				_show_priority_port_comparison(wanted,expected_turn))
	add_child(dialog)
	dialog.confirmed.connect(func():
		if _consume_turn_prompt(dialog,expected_game,expected_turn):
			_advance_turn())
	dialog.canceled.connect(func():
		if dialog==turn_end_prompt:_cancel_turn_prompt())
	if due or not alerts.is_empty():
		dialog.popup_centered(Vector2i(int(minf(480,get_viewport_rect().size.x-16)),0))
	else:
		dialog.popup_centered()

func _advance_turn() -> void:
	message.show()
	if (playtest_session and strategy_trial.dismissed) or campaign.side.is_empty():
		return
	var last_cash: int = campaign.economy.gold
	var last_oil: int = campaign.economy.resources["oil"]
	var last_parts: int = campaign.economy.resources["parts"]
	var prior_wars: Array[String] = []
	if playtest_session:
		prior_wars = _enemy_roster()
	var former_ports: int = campaign.owned_count() if playtest_session else 0
	var before_goal: Array = campaign.victory.council_progress(campaign)["rows"] if playtest_session else []
	var warnings:Variant=null if playtest_session else _council_opening_port_warnings()
	if not campaign.advance(warnings):
		return
	game_page_scroll.clear()
	game_scroll_revision+=1
	_clear_blocked_capture()
	if playtest_session:
		_detect_emergency(prior_wars,former_ports)
	if playtest_session:
		council_month_result = "지난달 정산: 자금 %+d백만 · 석유 %s · 부품 %s" % [
			campaign.economy.gold-last_cash,_tonnes(campaign.economy.resources["oil"]-last_oil,true),_tonnes(campaign.economy.resources["parts"]-last_parts,true)]
	if playtest_session:
		council_choices.settle_reserve(campaign.turn,int(campaign.economy.gold),int(campaign.trade.cash_reserve))
		council_choices.roll(campaign.turn)
		council_choices.record_victory(campaign.turn,"월말 정산",before_goal,campaign.victory.council_progress(campaign)["rows"])
		OpeningNetwork.lapse(campaign)
		strategy_trial.evaluate_review(campaign)
		strategy_trial.retain(campaign)
	_refresh_campaign()
	message.text = ""
	message.hide()
	if playtest_session and strategy_trial.dismissed:
		message.text = "미션 실패: " + str(campaign.outcome["failure_reason"])
		_set_game_page(-1)
		_close_council()
		var result := AcceptDialog.new()
		result.title = "미션 실패 · 보직 해임"
		result.dialog_text = strategy_trial.review_text(campaign) + "\n경고 후 재심사에서 신임이 회복되지 않았고 해임 기준 이하였습니다."
		if strategy_trial.review_reason != "":
			result.dialog_text += "\n" + strategy_trial.review_reason
		result.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(result)
		result.confirmed.connect(result.queue_free)
		result.canceled.connect(result.queue_free)
		result.popup_centered(Vector2i(int(minf(450,get_viewport_rect().size.x-24)),0))
	elif playtest_session and strategy_trial.warning_turn == campaign.turn:
		message.text = "해임 경고 · " + strategy_trial.recovery_text(campaign)
	if message.text.is_empty():
		var changes := _council_month_ports()
		if not changes.is_empty():
			message.text = "월간 보고 · "+_council_month_port_counts(changes)
	if not message.text.is_empty():
		message.show()
	_scroll_top()
	if playtest_session and _action_allowed() and not headquarters_emergency.is_empty():
		_open_headquarters.call_deferred(false)
	_autosave()
	action_feedback.text = message.text

func _autosave() -> void:
	if playtest_session:
		return
	if not "--smoke-test" in OS.get_cmdline_user_args() and not campaign.battle_active:
		if not saver.save(campaign):
			if not message.text.is_empty():message.text+="\n"
			message.text += "자동 저장 실패 · 현재 진행은 기기에 저장되지 않았습니다. 저장 가능 여부를 확인하세요."
			message.show()

func _save_campaign() -> void:
	if playtest_session:
		return
	message.show()
	var web := OS.has_feature("web")
	var persistent := saver.device_storage_available()
	var saved: bool = persistent and saver.save(campaign)
	message.text = _device_save_feedback(web,persistent,saved)
	action_feedback.text = message.text

func _device_save_feedback(web: bool, persistent: bool, saved: bool) -> String:
	if web and not persistent:
		return "이 브라우저는 기기 저장을 허용하지 않습니다. 이번 저장은 진행되지 않았습니다."
	if not saved:
		return "현재 저장할 수 없습니다."
	if web:
		return "기기 저장 기록 완료 · 클라우드에는 보내지 않았습니다. 바로 새로고침하지 마세요."
	return "기기 저장 완료"

func _load_campaign() -> void:
	if playtest_session:
		return
	message.show()
	if campaign.battle_active:
		message.text = "전투 중에는 불러올 수 없습니다."
		return
	var restored = CampaignState.new()
	if not saver.load_campaign(restored):
		message.text = "유효한 저장 데이터가 없습니다."
		return
	campaign = restored
	chosen_side = campaign.side
	chosen_year = campaign.YEARS.find(campaign.year)
	_show_game()
	_refresh_campaign()
	message.text = "불러오기 완료"

func _build_resource_strip(parent: Control, values: Dictionary) -> VBoxContainer:
	var strip := VBoxContainer.new()
	parent.add_child(strip)
	var desktop := HFlowContainer.new()
	desktop.add_theme_constant_override("h_separation",7)
	desktop.add_theme_constant_override("v_separation",2)
	strip.add_child(desktop)
	var mobile := HBoxContainer.new()
	mobile.add_theme_constant_override("separation",3)
	strip.add_child(mobile)
	mobile.hide()
	values["desktop"] = desktop
	values["mobile"] = mobile
	var art: Texture2D = preload("res://assets/interface/resources.svg")
	for i in range(RESOURCE_KEYS.size()):
		var key: String = RESOURCE_KEYS[i]
		var tile := AtlasTexture.new()
		tile.atlas = art
		tile.region = Rect2(i*20,0,20,20)
		var cell := HBoxContainer.new()
		cell.add_theme_constant_override("separation",2)
		desktop.add_child(cell)
		var icon := TextureRect.new()
		icon.texture = tile
		icon.custom_minimum_size = Vector2(14,14)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cell.add_child(icon)
		var label := _label(cell)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		var touch := _button(mobile,"",_open_exact_resource.bind(key,parent))
		touch.icon = tile
		touch.expand_icon = true
		touch.add_theme_constant_override("icon_max_width",14)
		touch.add_theme_constant_override("h_separation",2)
		touch.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		touch.custom_minimum_size.y = 44
		touch.clip_text = true
		touch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for state in ["normal","hover","pressed","focus"]:
			var style := _command_style(Color("#273c44") if state!="pressed" else Color("#38505b"),Color("#b5cfcc") if state=="focus" else Color("#526563"))
			style.content_margin_left = 2
			style.content_margin_right = 2
			touch.add_theme_stylebox_override(state,style)
		values[key] = {"label":label,"touch":touch}
	mobile.resized.connect(_refresh_mobile_resource_numbers.bind(values))
	return strip

func _resource_amount(key: String) -> int:
	return int(campaign.economy.gold) if key=="gold" else int(campaign.economy.resources.get(key,0))

func _exact_resource_text(key: String) -> String:
	var amount := _resource_amount(key)
	return "%s %s" % [RESOURCE_NAMES[key],"%d백만" % amount if key=="gold" else _tonnes(amount)]

func _open_exact_resource(key: String, owner: Control) -> void:
	if campaign.side.is_empty() or not owner.is_visible_in_tree() or is_instance_valid(mobile_resource_detail):
		return
	var dialog := AcceptDialog.new()
	mobile_resource_detail = dialog
	dialog.title = "자원 상세"
	dialog.ok_button_text = "닫기"
	dialog.dialog_text = _exact_resource_text(key)
	dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	owner.add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(int(minf(290,get_viewport_rect().size.x-20)),0))

func _compact_resource_text(number: int, exact: String, button: Button, budget: float) -> String:
	var font: Font = button.get_theme_font("font")
	var px := button.get_theme_font_size("font_size")
	if font.get_string_size(exact,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=budget:
		return exact
	for scale in [[1000000000000,"조"],[100000000,"억"],[10000,"만"],[1000,"천"]]:
		if absi(number)<int(scale[0]):
			continue
		var signed_value := float(number)/float(scale[0])
		var small := "%.1f%s" % [signf(signed_value)*floorf(absf(signed_value)*10.0)/10.0,scale[1]]
		small = small.replace(".0"+str(scale[1]),str(scale[1]))
		if font.get_string_size(small,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=budget:
			return small
		small = "%d%s" % [int(signed_value),scale[1]]
		if font.get_string_size(small,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x<=budget:
			return small
	return exact

func _refresh_mobile_resource_numbers(values: Dictionary) -> void:
	if not values.has("mobile") or campaign.side.is_empty():
		return
	var row: HBoxContainer = values["mobile"]
	if not row.visible:
		return
	var width := minf(row.size.x if row.size.x>150 else INF,get_viewport_rect().size.x-38)
	var budget := maxf(20,(width-12.0)/5.0-22.0)
	for key: String in RESOURCE_KEYS:
		var amount := _resource_amount(key)
		var exact: String = str(amount) if key=="gold" else _tonnes(amount).trim_suffix("톤")
		var b: Button = values[key]["touch"]
		b.text = _compact_resource_text(amount if key=="gold" else amount*100,exact,b,budget)

func _tonnes(value: int, signed: bool = false) -> String:
	var digits := str(absi(value)*100)
	var parts: PackedStringArray = []
	while digits.length()>3:
		parts.insert(0,digits.right(3))
		digits=digits.left(digits.length()-3)
	parts.insert(0,digits)
	var prefix := "-" if value<0 else ("+" if signed and value>0 else "")
	return prefix+",".join(parts)+"톤"

func _forecast_delta(base: Dictionary, later: Dictionary) -> String:
	if later.is_empty():
		return "변화 미확정"
	var changes := PackedStringArray(["자금 %+d백만" % (int(later["cash_due"])-int(base["cash_due"]))])
	for key: String in ["steel","food","oil","parts"]:
		changes.append(RES[key]+" "+_tonnes(int(later["resources"][key])-int(base["resources"][key]),true))
	return " · ".join(changes)

func _refresh_resource_strip(values: Dictionary) -> void:
	if not values.has("mobile"):
		return
	var screen := get_window().size
	var compact := screen.x<screen.y or screen.x<720
	values["desktop"].visible = not compact
	values["mobile"].visible = compact
	for key: String in RESOURCE_KEYS:
		var exact := _exact_resource_text(key)
		var label: Label = values[key]["label"]
		var touch: Button = values[key]["touch"]
		label.text = exact
		label.tooltip_text = "백만 단위의 게임 공통 화폐" if key == "gold" else "환산 재고 · 게임 물자 1단위 = 100톤"
		touch.tooltip_text = exact
		touch.accessibility_name = exact
	_refresh_mobile_resource_numbers(values)

func _refresh_campaign() -> void:
	for entry: Dictionary in tactical_cost_buttons:
		entry["button"].text = _with_cp(entry["label"],_cp(entry["key"]))
	turn = campaign.turn
	map_view.set_state(campaign.side, campaign.ports, campaign.diplomacy)
	var date: Array = campaign.current_date()
	finance_label.text = "%d년 %02d월 | 자금 %s백만 | 세입 %d백만 · 유지비 %d백만 | 철강 %s · 식량 %s · 석유 %s · 부품 %s" % [date[0],date[1],campaign.economy.gold,campaign.economy.last_income,campaign.economy.last_upkeep,_tonnes(campaign.economy.resources["steel"]),_tonnes(campaign.economy.resources["food"]),_tonnes(campaign.economy.resources["oil"]),_tonnes(campaign.economy.resources["parts"])]
	turn_digest.text = "%d턴 · %d년 %02d월" % [turn,date[0],date[1]]
	_refresh_resource_strip(resource_values)
	_refresh_resource_strip(council_resource_values)
	_refresh_settlement()
	status.text = ("플레이 테스트 · 저장 안 함 · %d턴" if playtest_session else "Godot 시험판 · %d턴") % turn
	var progress: PackedStringArray = []
	for item in campaign.outcome.get("conditions", []):
		progress.append("%s %d/%d" % [_goal_measure_label(str(item[0])),item[1],item[2]])
	goal_label.text = "%s | %s%s" % [_display_goal_title(str(campaign.outcome.get("title","")),campaign.side,int(date[0])), " · ".join(progress), " | 승리" if campaign.outcome.get("win",false) else (" | 패배" if campaign.outcome.get("defeat",false) else "")]
	if campaign.outcome.has("failure_reason"):
		goal_label.text = "미션 실패 | " + str(campaign.outcome["failure_reason"])
	end_turn.disabled = campaign.battle_active or campaign.outcome.get("win",false) or campaign.outcome.get("defeat",false)
	mobile_turn.disabled = end_turn.disabled
	compact_turn_button.disabled=end_turn.disabled
	if is_instance_valid(battle_map_result_button) and battle_map_receipt.get("turn",-1)!=campaign.turn:battle_map_result_button.hide()
	_refresh_fleets()
	_refresh_economy()
	_refresh_government()
	_refresh_logs()
	_refresh_first_turn()
	if selected_port >= 0:
		_show_port(selected_port)
	_sync_game_page()

func _focus_home() -> void:
	var side: String = chosen_side if campaign.side.is_empty() else campaign.side
	var id: int = int(WORLD.data["homes"][side])
	map_view.focus_port(id)
	_map_port(id)

func _apply_menu_art(index: int) -> void:
	if index >= MENU_PLATES.size():
		return
	dossier_art.texture = load("res://assets/menu-daylight/%s.webp" % MENU_PLATES[index]) as Texture2D if index >= 0 else null
	dossier_art.visible = dossier_art.texture != null
	for i in range(navigation_tabs.size()):
		var button: Button = navigation_tabs[i]
		if i == index:
			button.add_theme_stylebox_override("normal",_command_style(Color("#685137"),Color("#d8b476")))
			button.add_theme_stylebox_override("hover",_command_style(Color("#796143"),Color("#efd092")))
			button.add_theme_color_override("font_color",Color("#fff1d4"))
		else:
			button.remove_theme_stylebox_override("normal")
			button.remove_theme_stylebox_override("hover")
			button.remove_theme_color_override("font_color")

func _sync_game_page() -> void:
	if not game_panel.visible or campaign.side.is_empty():
		return
	var chart := active_game_page < 0
	if is_instance_valid(map_battle_review):
		var selected_fleet:Dictionary=campaign.naval.find_fleet(int(_selected(fleet_choice,-1)))
		map_battle_review.disabled=selected_port<0 or not _action_allowed() or _battle_review_opponents(selected_fleet,selected_port).is_empty()
	for view in [map_view,map_tools,map_legend,quick_panel,quick_status,port_info,goal_label,regional_focus]:
		view.visible = chart
	map_expand_button.visible=chart
	chart_options.visible = chart
	chart_filters.visible = chart and chart_options_open
	chart_state.visible = chart and chart_options_open
	if not chart:
		port_art.hide()
		port_art_caption.hide()
		port_archive_button.hide()
	tabs.visible = not chart
	dossier_header.visible = not chart
	finance_label.visible = active_game_page == 1
	council_resume_button.visible = not chart and _council_workspace_is_current()

func _council_workspace_is_current() -> bool:
	return not council_workspace_return.is_empty() and int(council_workspace_return["campaign"])==campaign.get_instance_id() and int(council_workspace_return["turn"])==campaign.turn and _action_allowed()

func _open_council_workspace(role: String, proposal: Dictionary) -> void:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or not _action_allowed():
		return
	var page: int = {"operations":0,"logistics":0,"shipyard":1,"administration":1,"finance":1,"diplomacy":2,"intelligence":2}.get(role,-1)
	if page<0:
		return
	council_workspace_return = {"campaign":campaign.get_instance_id(),"turn":campaign.turn,"category":advisor_category,
		"scene":advisor_scene_step,"terms":advisor_terms.duplicate(true),"context":_council_repeat_terms().duplicate(true),
		"partner":foreign_council_partner,"scroll":advisor_scroll.scroll_vertical}
	_close_council()
	_open_tab(page)
	if page==2 and proposal.has("target"):
		_select_value(partner_choice,proposal["target"])
	elif page==0 and proposal.has("fleet"):
		if _select_value(fleet_choice,proposal["fleet"]):
			_fleet_details()
	if page==1 and role=="administration" and proposal.has("port"):
		# Changing the selected port is navigation only; no development is ordered.
		if _select_managed_development(int(proposal["port"])):
			_refresh_development_note()
	elif page==1 and role=="finance" and proposal.get("action","")=="oil_route":
		if _select_value(trade_partner,str(proposal["route"]["partner"])):
			_trade_ports()

func _resume_council_workspace() -> void:
	if not _council_workspace_is_current():
		council_workspace_return.clear()
		council_resume_button.hide()
		return
	var previous := council_workspace_return.duplicate(true)
	council_workspace_return.clear()
	_set_game_page(-1)
	_toggle_advisors()
	if not advisor_dialog.visible:
		return
	advisor_category = str(previous["category"])
	foreign_council_partner = str(previous["partner"])
	var restored := false
	if not previous["terms"].is_empty() and not previous["context"].is_empty():
		advisor_terms = previous["terms"]
		var role: String = advisor_terms["role"]
		var plan: Dictionary = advisor_terms["proposal"]
		restored = _staff_proposals().get(role,{})==plan and _council_repeat_terms()==previous["context"]
		if restored:
			# A previous final decision view is not a valid confirmation after a workspace round trip.
			advisor_scene_step = mini(1,int(previous["scene"]))
		else:
			advisor_terms.clear()
			advisor_result = "상황이 바뀌어 이전 결정은 닫았습니다. 갱신된 안건을 검토하세요."
	_refresh_first_turn()
	if restored or previous["terms"].is_empty():
		advisor_scroll.set_deferred("scroll_vertical",int(previous["scroll"]))

func _set_game_page(index: int) -> void:
	_close_navigation_menu()
	active_game_page = index
	if index < 0 and selected_port >= 0:
		_show_port(selected_port)
	_sync_game_page()
	_apply_menu_art(index)
	if index == 1 and not campaign.side.is_empty():
		_refresh_civilian_planning()
		_refresh_supply_planner()
	if blocked_capture_review != null:
		blocked_capture_review.visible = index==0 and not blocked_capture.is_empty() and blocked_capture.get("turn",-1)==campaign.turn and blocked_capture.get("side","")==campaign.side and _action_allowed()
	if battle_choice_note != null and (index!=3 or blocked_capture.get("turn",-1)!=campaign.turn or blocked_capture.get("side","")!=campaign.side):
		battle_choice_note.hide()
	if delegation_order != null:
		delegation_order.get_parent().visible = index==3 and playtest_session
	chart_page_button.disabled = index < 0
	_refresh_first_turn()

func _remember_game_page_scroll() -> void:
	if not campaign.side.is_empty() and game_panel.visible:
		game_page_scroll[active_game_page]=int($Center.scroll_vertical)

func _restore_game_page_scroll(page: int, revision: int, instance: int) -> void:
	if game_scroll_revision!=revision or campaign.get_instance_id()!=instance or active_game_page!=page or not game_panel.visible:
		return
	$Center.scroll_horizontal=0
	$Center.scroll_vertical=int(game_page_scroll.get(page,0))

func _queue_game_page_scroll() -> void:
	game_scroll_revision+=1
	_restore_game_page_scroll.call_deferred(active_game_page,game_scroll_revision,campaign.get_instance_id())

func _return_to_chart() -> void:
	if active_game_page<0:
		_scroll_to_game_map.call_deferred()
		return
	_remember_game_page_scroll()
	_set_game_page(-1)
	_queue_game_page_scroll()

func _close_navigation_menu() -> void:
	navigation_expanded = false
	secondary_navigation.hide()
	navigation_more.text = "메뉴"

func _toggle_navigation_menu() -> void:
	navigation_expanded = not navigation_expanded
	secondary_navigation.visible = navigation_expanded
	navigation_more.text = "메뉴 닫기" if navigation_expanded else "메뉴"

func _toggle_game_settings() -> void:
	_close_navigation_menu()
	game_settings_open = not game_settings_open
	save_controls.visible = game_settings_open
	if game_settings_open:
		call_deferred("_scroll_top")

func _toggle_chart_options() -> void:
	chart_options_open = not chart_options_open
	chart_options_button.text = "관계 숨기기" if chart_options_open else "관계 표시"
	_sync_game_page()

func _focus_chart_region(lon: float,lat: float,scale: float) -> void:
	map_view.focus_geography(lon,lat,scale)
	call_deferred("_scroll_to_game_map")

func _scroll_to_game_map() -> void:
	$Center.ensure_control_visible(map_view)
	# A vertical jump must not leave the portrait interface panned sideways.
	if get_viewport_rect().size.x < 540.0:
		$Center.scroll_horizontal = 0

func _port_finder_ids(ports: Array, query: String, side: String, home: int) -> Array[int]:
	var ids: Array[int] = []
	var needle := query.strip_edges().to_lower().replace(" ","")
	for port: Dictionary in ports:
		var name: String = str(port["name"]).to_lower().replace(" ","")
		if needle.is_empty() or needle in name:
			ids.append(int(port["id"]))
	ids.sort_custom(func(a: int,b: int) -> bool:
		if a == home or b == home:
			return a == home and b != home
		var left: Dictionary = ports[a]
		var right: Dictionary = ports[b]
		var own_a: bool = left["owner"] == side
		var own_b: bool = right["owner"] == side
		return own_a if own_a != own_b else str(left["name"]) < str(right["name"]))
	return ids

func _management_port_focus() -> Dictionary:
	var focus := {}
	var home := int(campaign.goal.get("home",-1))
	if home>=0 and home<campaign.ports.size():
		focus[home] = "본거지"
	var report: Dictionary = campaign.port_month_review(campaign.last_settlement_record())
	for event: Dictionary in report.get("events",[]):
		if event["own"]:
			var id := int(event["port"])
			focus[id] = "본거지 · 최근 월말 변동" if id==home else "최근 월말 변동"
	for entry: Dictionary in campaign.council_dispatches:
		var id := int(entry.get("review",{}).get("port",-1))
		if int(entry["turn"])==campaign.turn and id>=0 and not focus.has(id):
			focus[id] = "이번 달 회의에서 집행"
	var ranked: Array[Dictionary] = []
	for port: Dictionary in campaign.ports:
		var id := int(port["id"])
		if id!=home and port["owner"]==campaign.side:
			ranked.append(port)
	ranked.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		var x := int(a["size"])
		var y := int(b["size"])
		return x>y if x!=y else int(a["id"])<int(b["id"]))
	for port: Dictionary in ranked.slice(0,2):
		var id := int(port["id"])
		if not focus.has(id):
			focus[id] = "주요 항구"
	return focus

func _add_port_region_filter(parent: Control, first_label: String) -> OptionButton:
	var picker := _roomy_option(parent,first_label)
	_item(picker,first_label,-1)
	var regions: Array = WORLD.data["regions"]
	for i: int in range(regions.size()):
		_item(picker,str(regions[i]),i)
	picker.select(0)
	return picker

func _open_port_finder() -> void:
	var preview: bool = setup.is_visible_in_tree() and setup_section == "map"
	if not preview and (campaign.side.is_empty() or active_game_page >= 0):
		return
	var ports: Array = map_view.current_ports
	var side: String = chosen_side if preview else campaign.side
	var year: int = _country_preview_year() if preview else int(campaign.current_date()[0])
	var month: int = campaign.scenario.month(year) if preview else int(campaign.current_date()[1])
	var home: int = int(WORLD.data["homes"].get(side,-1))
	var dialog := AcceptDialog.new()
	dialog.title = "항구 지도 · 항구 찾기"
	dialog.add_theme_stylebox_override("panel",_command_style(Color("#132935"),Color("#71827b")))
	dialog.ok_button_text = "닫기"
	var body := VBoxContainer.new()
	dialog.add_child(body)
	var search := LineEdit.new()
	search.placeholder_text = "항구 이름 검색 · 예: 요코스카"
	search.custom_minimum_size.y = UI_TAP_HEIGHT
	body.add_child(search)
	var region_picker: OptionButton
	var focus := {} if preview else _management_port_focus()
	if not preview:
		region_picker = _add_port_region_filter(body,"주요 항구·최근 변동")
		region_picker.name = "ManagedPortRegion"
	var summary := _label(body)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var render := func(query: String) -> void:
		for node in list.get_children():
			list.remove_child(node)
			node.queue_free()
		var ids := _port_finder_ids(ports,query,side,home)
		if is_instance_valid(region_picker):
			var region := int(_selected(region_picker,-1))
			if region>=0:
				ids = ids.filter(func(id: int):return int(ports[id]["region"])==region)
			elif query.strip_edges().is_empty():
				ids = ids.filter(func(id: int):return focus.has(id))
		var limit := 20 if preview else ids.size()
		summary.text = "%d곳 · 앞 %d곳 표시" % [ids.size(),limit] if ids.size() > limit else "%d곳" % ids.size()
		for id: int in ids.slice(0,limit):
			var owner := str(ports[id]["owner"])
			var suffix := "본거지" if id == home else ("자국" if owner == side else ("미확보" if owner.is_empty() else WebBrief.name_for(owner,year,owner,month)))
			if focus.has(id) and id!=home:
				suffix += " · "+str(focus[id])
			var button := _button(list,"%s · %s" % [ports[id]["name"],suffix],func():
				if preview:
					map_view.select_port(id)
					_show_port(id)
				else:
					_map_port(id)
				map_view.focus_port(id,4.0)
				dialog.hide()
				dialog.queue_free()
				call_deferred("_scroll_to_game_map"))
			button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.clip_text = true
		scroll.scroll_vertical = 0
	# The Web soft keyboard can set LineEdit.text without emitting text_changed.
	var observed := [""]
	var update_search := func() -> void:
		if dialog.visible and search.text != observed[0]:
			observed[0] = search.text
			render.call(search.text)
	search.text_changed.connect(func(_query: String): update_search.call())
	if is_instance_valid(region_picker):
		region_picker.item_selected.connect(func(_i: int): render.call(search.text))
	var keyboard_sync := Timer.new()
	keyboard_sync.wait_time = 0.15
	keyboard_sync.timeout.connect(update_search)
	dialog.add_child(keyboard_sync)
	add_child(dialog)
	keyboard_sync.start()
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	var available := get_viewport_rect().size
	dialog.popup_centered(Vector2i(int(minf(420,available.x-26)),int(minf(510,available.y-36))))
	render.call("")
	dialog.get_ok_button().grab_focus()

func _choose_nearby_port(ids: Array[int]) -> void:
	if campaign.side.is_empty() or active_game_page >= 0:
		return
	var dialog := AcceptDialog.new()
	dialog.title = "가까운 항구 선택"
	dialog.get_ok_button().text = "닫기"
	var items := VBoxContainer.new()
	dialog.add_child(items)
	for id in ids:
		var location: Dictionary = campaign.ports[id]
		var owner := "아군" if location["owner"] == campaign.side else _nation_name(str(location["owner"]))
		_button(items,"%s · %s" % [location["name"],owner],func():
			_map_port(id)
			dialog.hide()
			dialog.queue_free())
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(272,0))

func _open_tab(index: int) -> void:
	if campaign.side.is_empty() or index < 0 or index >= MENU_PLATES.size():
		return
	_remember_game_page_scroll()
	tabs.current_tab = index
	if index == 3:
		_refresh_battle_opponents(campaign.naval.find_fleet(int(_selected(fleet_choice,-1))))
	_set_game_page(index)
	_display_heading(action_feedback,25)
	action_feedback.text = ["함대 작전","내정·교역","외교·정보국","전투","작전 기록"][index]
	_queue_game_page_scroll()

func _open_port_fleet() -> void:
	for fleet in campaign.naval.fleets:
		if fleet["side"] == campaign.side and int(fleet["port"]) == selected_port and _select_value(fleet_choice,int(fleet["id"])):
			_fleet_details()
			_open_tab(0)
			return
	quick_status.text = "선택 항구에 작전 가능한 자국 함대가 없습니다."

func _open_port_economy() -> void:
	if selected_port >= 0 and _select_managed_development(selected_port):
		_refresh_development_note()
		_open_tab(1)
	else:
		quick_status.text = "자국 항구를 선택하세요."

func _next_fleet() -> void:
	if fleet_choice.item_count == 0:
		return
	for offset in range(1,fleet_choice.item_count+1):
		var index: int = (fleet_choice.selected + offset) % fleet_choice.item_count
		var fleet: Dictionary = campaign.naval.find_fleet(int(fleet_choice.get_item_metadata(index)))
		if fleet["used"] != campaign.turn:
			fleet_choice.select(index)
			_fleet_details()
			_map_port(int(fleet["port"]))
			map_view.focus_port(int(fleet["port"]))
			_open_tab(0)
			return
	quick_status.text = "모든 함대가 이번 턴의 행동을 완료했습니다."

func _map_port(id: int) -> void:
	selected_port = id
	map_view.select_port(id)
	_update_chart_caption()
	_show_port(id)
	if not campaign.side.is_empty():
		# A non-adjacent map tap must never leave a previous destination armed.
		if not _select_value(destination_choice,id):
			_unselect_option(destination_choice)
		if _select_managed_development(id):
			_select_value(build_port,id)
		else:
			_unselect_option(port_choice)
			_unselect_option(build_port)
		_build_choices()
		_refresh_development_note()
		var fleet: Dictionary = campaign.naval.find_fleet(int(_selected(fleet_choice,-1)))
		if not fleet.is_empty() and int(fleet["port"])==id:
			quick_status.text="현재 정박지 · 이동할 필요가 없습니다."
		elif destination_choice.selected>=0:
			quick_status.text=_fleet_destination_preview(fleet,id)["detail"]
		else:
			quick_status.text="이동 불가 · 선택한 함대의 인접 목적지가 아닙니다."
		map_battle_review.disabled=not _action_allowed() or _battle_review_opponents(fleet,id).is_empty()

func _open_map_battle_review() -> void:
	if selected_port<0 or not _action_allowed():return
	var id:int=int(_selected(fleet_choice,-1))
	var fleet:Dictionary=campaign.naval.find_fleet(id)
	if _battle_review_opponents(fleet,selected_port).is_empty():return
	battle_review_port=selected_port
	battle_review_attacker=id
	battle_review_campaign=campaign.get_instance_id()
	_unselect_option(enemy_choice)
	_open_tab(3)
	_focus_fleet_battle_review.call_deferred()

func _show_port(id: int) -> void:
	var ports: Array = map_view.current_ports
	if id < 0 or id >= ports.size():
		return
	var port: Dictionary = ports[id]
	chart_art_id = id
	chart_art_button.disabled = false
	var port_detail := ART.record_detail_entry("port",str(port["name"]))
	port_archive_button.text = "항구 상세 · 부두 삽화" if not port_detail.is_empty() else "항구 상세 · 기록 사진"
	port_archive_button.visible = not port_detail.is_empty() or WEB_ARCHIVE.data["ports"].has(str(port["name"]))
	port_art.texture = ART.harbor(port)
	port_art.show()
	var abstract: bool = not str(port.get("historical_control","")).is_empty()
	var designation: String = "%s: %s | %s" % ["게임상 소유" if abstract else "소유",_nation_name(port["owner"]),port["kind"]]
	port_info.text = "%s | %s%s" % [port["name"], designation, " | 상업 %s · 산업 %s · 군항 %s · 치안 %s" % [port.get("commerce",0),port.get("industry",0),port.get("port",0),port.get("order",0)] if not campaign.side.is_empty() else ""]
	if abstract:
		var historical:=ScenarioState.historical_base_note(port,_country_preview_year() if setup.is_visible_in_tree() else campaign.year)
		if not historical.is_empty():port_info.text+="\n"+historical
	var stage: String = ART.named_harbor_stage(port)
	var reused: bool = ART.uses_repurposed_harbor_art(port)
	port_art_caption.visible = not stage.is_empty() and (not campaign.side.is_empty() or reused)
	port_art_caption.text = "%s · %s 시설%s" % [port["name"], ART.named_harbor_development(port), " · 피해 상태" if stage == "피해 상태" else ""]
	if not str(port.get("historical_development_note","")).is_empty():
		port_art_caption.visible = true
		port_art_caption.text += "\n"+str(port["historical_development_note"])
	if reused:
		port_art_caption.text += " · 재활용 창작 배경"
	elif ART.uses_archive_harbor_reference(port):
		port_art_caption.text += " · 역사 기록 참고 삽화"
	elif not stage.is_empty():
		if port["name"] in ["라바울","타라와","트루크","누메아","포트모르즈비","시드니","포츠머스","마닐라","웨이크섬","스캐퍼플로","에스피리투산토","브레스트","노퍽","툴롱","로리앙","다카르","봄베이","콜롬보","무르만스크","블라디보스토크","웰링턴","사이공","하코다테","프리맨틀","브리즈번","찰스턴","베르겐","아덴"]:
			port_art_caption.text += " · 실물 사진 참고 삽화"
		elif port["name"] in ["과달카날","플리머스","다윈","올레순","암본"]:
			port_art_caption.text += " · 재활용 배경 삽화"
		elif port["name"] in ["그디니아","타란토","카를스크로나","카디스"]:
			port_art_caption.text += " · 역사 자료 참고 삽화"

func _open_chart_port_art() -> void:
	var ports: Array = map_view.current_ports
	if chart_art_id < 0 or chart_art_id >= ports.size():
		return
	var port: Dictionary = ports[chart_art_id]
	var texture: Texture2D = ART.harbor(port)
	var dialog := AcceptDialog.new()
	dialog.title = "%s · 항구 삽화" % port["name"]
	dialog.ok_button_text = "지도로"
	dialog.add_theme_stylebox_override("panel",_command_style(Color("#162e38"),Color("#899e9c")))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",7)
	dialog.add_child(stack)
	var plate := TextureRect.new()
	plate.texture = texture
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_child(plate)
	var stage := ART.named_harbor_stage(port)
	var caption := "시설 단계 · "+stage if not stage.is_empty() else "현재 항구 모습 · 공통 삽화"
	if ART.uses_archive_harbor_reference(port):
		caption += " · 역사 기록 참고"
	_label(stack,caption)
	_label(stack,"상업 %d · 산업 %d · 군항 %d" % [port.get("commerce",0),port.get("industry",0),port.get("port",0)])
	var history_note: String = str(port.get("historical_development_note",""))
	if not history_note.is_empty():
		_label(stack,history_note)
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	var fit := func():
		if not is_instance_valid(dialog) or not dialog.visible:
			return
		var area := get_viewport_rect().size
		var width: int = int(minf(680,area.x-24))
		var image_h: int = int(minf((width-20)*438.0/700.0,maxf(80,area.y-190)))
		plate.custom_minimum_size = Vector2(0,image_h)
		dialog.size = Vector2i(width,0)
		await get_tree().process_frame
		if is_instance_valid(dialog) and dialog.visible:
			dialog.move_to_center()
	var vp := get_viewport()
	vp.size_changed.connect(fit,CONNECT_DEFERRED)
	dialog.tree_exiting.connect(func():
		if is_instance_valid(vp) and vp.size_changed.is_connected(fit):
			vp.size_changed.disconnect(fit))
	var area := get_viewport_rect().size
	var width: int = int(minf(680,area.x-24))
	plate.custom_minimum_size.y = minf((width-20)*438.0/700.0,maxf(80,area.y-190))
	dialog.popup_centered(Vector2i(width,0))
	fit.call_deferred()

func _game_section(parent: Control,title: String,description: String = "") -> VBoxContainer:
	var group := _paper(parent,Color("#213642"))
	var heading := _label(group,title)
	heading.add_theme_font_size_override("font_size",UI_SECTION_SIZE)
	heading.add_theme_color_override("font_color",Color("#f0d69e"))
	if not description.is_empty():
		var hint := _label(group,description)
		hint.add_theme_color_override("font_color",Color("#c8d9db"))
	return group

func _cp(key: String) -> int:
	return strategy_trial.command_price(key) if playtest_session else 0

func _with_cp(label: String, points: int) -> String:
	return label + ((" · 지휘력 %d 소모" % points if points>0 else " · 지휘력 소모 없음") if playtest_session else "")

func _cost_button(parent: Control, label: String, action: Callable, key: String = "") -> Button:
	var button := _button(parent,_with_cp(label,_cp(key)),action)
	# Flow items need an intrinsic text width; wrapping alone previously reduced
	# short command buttons to their background margins.
	button.autowrap_mode = TextServer.AUTOWRAP_OFF
	button.custom_minimum_size.x = 72
	button.tooltip_text = label
	tactical_cost_buttons.append({"button":button,"label":label,"key":key})
	return button

func _roomy_option(parent: Control, title: String) -> OptionButton:
	var option := _option(parent,title)
	option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	option.custom_minimum_size.x = 0
	option.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	option.get_popup().max_size = Vector2i(0,340)
	var detail := _label(parent)
	detail.add_theme_font_size_override("font_size",UI_CONTROL_SIZE)
	detail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	detail.hide()
	option.set_meta("selection_detail",detail)
	option.resized.connect(func(): _update_option_caption(option))
	return option

# Browser touch gestures in an embedded Window must be captured before
# a proposal's button or panel consumes the pointer. Mouse and keyboard
# keep the normal Godot controls. A swipe never submits a button press.
class CouncilTouchScroll extends ScrollContainer:
	var on_review_key: Callable
	var finger := -1
	var origin := Vector2.ZERO
	var origin_scroll := 0
	var dragged := false
	var candidate: BaseButton
	var edit_candidate: LineEdit
	var consumed_touch := false

	func _button_at(node: Node, point: Vector2) -> BaseButton:
		if node is Control and not node.is_visible_in_tree():
			return null
		if node is BaseButton and not node.disabled and node.get_global_rect().has_point(point):
			return node
		for child in node.get_children():
			if child == get_v_scroll_bar() or child == get_h_scroll_bar():
				continue
			var match_button := _button_at(child,point)
			if match_button != null:
				return match_button
		return null

	func _line_at(node: Node, point: Vector2) -> LineEdit:
		if node is Control and not node.is_visible_in_tree():
			return null
		if node is LineEdit and node.editable and node.get_global_rect().has_point(point):
			return node
		for child in node.get_children():
			var match_edit := _line_at(child,point)
			if match_edit != null:
				return match_edit
		return null

	func _activate_edit(target: LineEdit, point: Vector2) -> void:
		if is_instance_valid(target) and get_global_rect().has_point(point) and _line_at(self,point)==target:
			target.grab_focus()
			if not target.is_editing():
				target.edit()

	func _activate_review_button(target: BaseButton) -> void:
		if target is OptionButton:
			target.show_popup()
			return
		if target is CheckButton or target is CheckBox:
			target.button_pressed = not target.button_pressed
		target.pressed.emit()

	func _input(event: InputEvent) -> void:
		if not is_visible_in_tree() or not get_window().visible:
			finger = -1
			candidate = null
			edit_candidate = null
			consumed_touch = false
			return
		if event is InputEventKey and on_review_key.is_valid():
			on_review_key.call(event)
			return
		# Godot Web may deliver the matching emulated mouse event after touch-up.
		# The touch path owns activation, even after the finger is cleared.
		if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
			if (consumed_touch and (finger>=0 or get_global_rect().has_point(event.position))) or (event is InputEventMouseButton and get_global_rect().has_point(event.position)):
				get_viewport().set_input_as_handled()
			if event is InputEventMouseButton and not event.pressed:consumed_touch=false
			return
		if event is InputEventScreenTouch:
			if event.pressed:
				if finger != -1:
					return
				consumed_touch = false
				if not get_global_rect().has_point(event.position) or get_v_scroll_bar().get_global_rect().has_point(event.position) and get_v_scroll_bar().visible:
					return
				consumed_touch = true
				finger = event.index
				origin = event.position
				origin_scroll = scroll_vertical
				dragged = false
				candidate = _button_at(self,event.position)
				edit_candidate = _line_at(self,event.position)
				get_viewport().set_input_as_handled()
			elif event.index == finger:
				var release_delta: Vector2 = origin-event.position
				if not event.canceled and release_delta.length() >= 7.0:
					dragged = true
					var limit := get_v_scroll_bar()
					scroll_vertical = clampi(origin_scroll+roundi(release_delta.y),0,maxi(0,roundi(limit.max_value-limit.page)))
				var target := candidate
				var editor := edit_candidate
				edit_candidate = null
				finger = -1
				candidate = null
				get_viewport().set_input_as_handled()
				if not event.canceled and not dragged and is_instance_valid(target) and not target.disabled and get_global_rect().has_point(event.position) and _button_at(self,event.position) == target:
					_activate_review_button(target)
				elif not event.canceled and not dragged:
					_activate_edit(editor,event.position)
		elif event is InputEventScreenDrag and event.index == finger:
			var difference: Vector2 = origin - event.position
			dragged = dragged or difference.length() >= 7.0
			if dragged:
				var bar := get_v_scroll_bar()
				scroll_vertical = clampi(origin_scroll+roundi(difference.y),0,maxi(0,roundi(bar.max_value-bar.page)))
			get_viewport().set_input_as_handled()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed and finger == -1 and get_global_rect().has_point(event.position):
				if get_v_scroll_bar().visible and get_v_scroll_bar().get_global_rect().has_point(event.position):
					return
				finger = -2
				origin = event.position
				origin_scroll = scroll_vertical
				dragged = false
				candidate = _button_at(self,event.position)
				edit_candidate = _line_at(self,event.position)
				get_viewport().set_input_as_handled()
			elif not event.pressed and finger == -2:
				finger = -1
				var target := candidate
				var editor := edit_candidate
				edit_candidate = null
				candidate = null
				get_viewport().set_input_as_handled()
				if not dragged and (origin-event.position).length()<7.0 and is_instance_valid(target) and not target.disabled and get_global_rect().has_point(event.position) and _button_at(self,event.position)==target:
					target.grab_focus()
					_activate_review_button(target)
				elif not dragged and (origin-event.position).length()<7.0:
					_activate_edit(editor,event.position)
		elif event is InputEventMouseMotion and finger == -2:
			if not (event.button_mask & MOUSE_BUTTON_MASK_LEFT):
				finger = -1
				candidate = null
				edit_candidate = null
				return
			var delta: Vector2 = origin-event.position
			dragged = dragged or delta.length()>=7.0
			if dragged:
				var bar := get_v_scroll_bar()
				scroll_vertical = clampi(origin_scroll+roundi(delta.y),0,maxi(0,roundi(bar.max_value-bar.page)))
			get_viewport().set_input_as_handled()

func _configure_meeting_scroll(scroll: ScrollContainer) -> void:
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.scroll_deadzone = 10
	scroll.follow_focus = false
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

func _meeting_scroll_buttons(parent: Control, scroll: ScrollContainer) -> HBoxContainer:
	var row := HBoxContainer.new()
	parent.add_child(row)
	for direction: int in [-1,1]:
		var b := _button(row,"↑ 위로" if direction<0 else "↓ 아래로",func():
			var bar := scroll.get_v_scroll_bar()
			scroll.scroll_vertical = clampi(scroll.scroll_vertical + direction*maxi(70,int(scroll.size.y)-48),0,maxi(0,roundi(bar.max_value-bar.page))))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var bar := scroll.get_v_scroll_bar()
	var refresh := _refresh_meeting_scroll_buttons.bind(weakref(row),weakref(bar))
	bar.changed.connect(refresh)
	refresh.call_deferred()
	return row

func _refresh_meeting_scroll_buttons(row_ref: WeakRef, bar_ref: WeakRef) -> void:
	var row := row_ref.get_ref() as HBoxContainer
	var bar := bar_ref.get_ref() as ScrollBar
	if is_instance_valid(row) and is_instance_valid(bar):
		row.visible = bar.max_value-bar.page>3

func _advisor_points(role: String, proposal: Dictionary) -> int:
	return _cp("shipbuilding" if role=="shipyard" and proposal.get("action","")=="build" else ("commerce" if role=="administration" else ""))

func _build_fleet_tab(panel: VBoxContainer) -> void:
	fleet_touch_panel = panel
	var commands := _game_section(panel,"1. 함대와 목적지","목적지 목록에서 이동 가능, 전투·점령 검토, 이동 불가를 구분해 보여줍니다.")
	fleet_choice = _roomy_option(commands, "작전 함대")
	destination_choice = _roomy_option(commands, "인접 항구")
	_button(commands,"목적지 전체 보기 · 이동/전투/점령",_open_fleet_destination_menu).name="FleetDestinationBrowser"
	fleet_destination_note = _label(commands,"함대와 목적지를 선택하세요.")
	fleet_destination_note.name="FleetDestinationNote"
	fleet_battle_review_button=_button(commands,"선택 항구 전투 검토",_open_fleet_battle_review)
	fleet_battle_review_button.name="FleetBattleReview"
	fleet_battle_review_button.custom_minimum_size.y=44
	fleet_battle_review_button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	fleet_battle_review_button.hide()
	var row := _row(commands)
	var move_button := _cost_button(row, "이동 · 석유 200톤", _fleet_command.bind("move"))
	fleet_movement_button=move_button
	fleet_movement_button.disabled=true
	_mark(move_button,"next",true)
	var occupy_button := _cost_button(row, "점령 (석유 300톤)", _fleet_command.bind("capture"))
	fleet_capture_button=occupy_button
	fleet_capture_button.name="FleetCaptureAction"
	fleet_capture_button.disabled=true
	var supply_button := _cost_button(row, "보급 (부품 200톤)", _fleet_command.bind("supply"))
	for command: Button in [move_button,occupy_button,supply_button]:
		command.autowrap_mode = TextServer.AUTOWRAP_OFF
	fleet_foreign_button=_button(commands,"선택 목적지 국가의 외교 보기",_open_fleet_foreign)
	fleet_foreign_button.name="FleetForeignPartner"
	fleet_foreign_button.hide()
	_label(commands,"자국 항구에서는 이동을 마친 뒤에도 보급할 수 있습니다. 보급은 함대 행동을 쓰지 않습니다.")
	fleet_info = _label(commands)
	_button(commands,"본거지 경로·함대 재편",_open_recovery_review)
	var management := _game_section(panel,"2. 함정·승조원 관리")
	row = _row(management)
	_cost_button(row, "승조원 휴식 (척당 5)", _fleet_command.bind("rest"))
	_cost_button(row, "승조원 교육 (척당 10)", _fleet_command.bind("train"))
	ship_art = _art_panel(management,"ship")
	ship_art_note = _label(management)
	ship_archive_button = _button(management,"함정 상세 · 기록 사진",_open_ship_archive)
	ship_archive_button.hide()
	ship_choice = _roomy_option(management, "함정")
	row = _row(management)
	transfer_choice = _option(row, "같은 항구의 함대")
	_cost_button(row, "수리", _fleet_command.bind("repair"))
	_cost_button(row, "분리", _fleet_command.bind("split"))
	_cost_button(row, "전속", _fleet_command.bind("transfer"))
	var yard := _game_section(panel,"3. 조선소")
	row = _row(yard)
	build_port = _option(row, "건조 항구")
	build_ship = _roomy_option(yard, "건조 함정")
	yard_note = _label(yard)
	yard_note.name = "YardAvailabilitySummary"
	yard_status_button = _button(yard,"설계별 발주 조건 보기",func():
		yard_status_expanded = not yard_status_expanded
		_refresh_yard_status())
	yard_status_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	yard_status_panel = VBoxContainer.new()
	yard_status_panel.name = "YardAvailabilityDetails"
	yard_status_panel.add_theme_constant_override("separation",3)
	yard.add_child(yard_status_panel)
	row = _row(yard)
	_cost_button(row, "건조 발주", _fleet_command.bind("build"), "shipbuilding")
	ship_choice.item_selected.connect(func(_i): _refresh_ship_art())
	fleet_choice.item_selected.connect(func(_i):
		_unselect_option(destination_choice)
		_unselect_option(transfer_choice)
		_fleet_details())
	build_port.item_selected.connect(func(_i):
		_unselect_option(build_ship)
		_build_choices())

func _refresh_fleets() -> void:
	var old = _selected(fleet_choice, -1)
	_clear_option(fleet_choice)
	for fleet in campaign.naval.fleets:
		if fleet["side"] == campaign.side and campaign.combat.strength(fleet,campaign.naval.ships) > 0:
			_item(fleet_choice,"제%d함대 · %s" % [int(fleet["id"]),_port_name(fleet["port"])],int(fleet["id"]))
	_select_value(fleet_choice, old)
	_rebuild_battle_fleets()
	_fleet_details()
	var prior = _selected(build_port,-1)
	_clear_option(build_port)
	for port in campaign.ports:
		if port["owner"] == campaign.side:
			_item(build_port, port["name"], int(port["id"]))
	_select_value(build_port, prior)
	_build_choices()

func _rebuild_battle_fleets() -> void:
	if not is_instance_valid(battle_fleet_choice):
		return
	_clear_option(battle_fleet_choice)
	for i in range(fleet_choice.item_count):
		var id := int(fleet_choice.get_item_metadata(i))
		var fleet: Dictionary = campaign.naval.find_fleet(id)
		var line := fleet_choice.get_item_text(i)
		if fleet.get("used",-1)==campaign.turn:
			line += " · 행동 완료"
		_item(battle_fleet_choice,line,id)
	_sync_battle_fleet_selection()

func _sync_battle_fleet_selection() -> void:
	if not is_instance_valid(battle_fleet_choice):
		return
	if not _select_value(battle_fleet_choice,int(_selected(fleet_choice,-1))):
		_unselect_option(battle_fleet_choice)
	battle_fleet_choice.disabled = battle_fleet_choice.item_count==0 or campaign.battle_active

func _select_battle_fleet(index: int) -> void:
	if campaign.battle_active or index<0 or index>=battle_fleet_choice.item_count:
		_sync_battle_fleet_selection()
		return
	var id := int(battle_fleet_choice.get_item_metadata(index))
	if _select_value(fleet_choice,id):
		fleet_choice.item_selected.emit(fleet_choice.selected)
	else:
		_sync_battle_fleet_selection()
		_refresh_battle_readiness()

func _refresh_battle_readiness() -> void:
	if not is_instance_valid(battle_readiness_notice):
		return
	var id := int(_selected(fleet_choice,-1))
	var foe := int(_selected(enemy_choice,-1))
	var fleet: Dictionary = campaign.naval.find_fleet(id)
	var hint := ""
	if campaign.battle_active:
		hint = "전투 진행 중에는 아군이나 상대 함대를 바꿀 수 없습니다."
	elif not _action_allowed():
		hint = "현재는 전투 명령을 내릴 수 없습니다."
	elif fleet.is_empty():
		hint = "이 화면에서 교전에 나설 아군 함대를 먼저 고르세요."
	elif fleet.get("used",-1)==campaign.turn:
		hint = "이번 턴 행동 완료 · 이동과 전투는 같은 행동을 사용합니다. 다른 아군 함대를 고르거나 다음 턴에 진행하세요."
	elif enemy_choice.item_count==0:
		hint = "사거리 내 교전 상대가 없습니다. 같은 항구 또는 인접 항로의 적 함대만 선택할 수 있습니다."
	elif foe<0:
		hint = "교전할 상대 함대를 직접 선택하세요."
	else:
		var reason := _battle_blocker(id,foe)
		match reason:
			"": pass
			"supply": hint = "보급 부족 · 전투에 나서려면 보급률 10% 이상이 필요합니다."
			"oil": hint = "석유 부족 · 전투에 석유 200톤이 필요합니다."
			"battle_range": hint = "사거리 밖 · 같은 항구 또는 인접 항로의 적 함대만 교전할 수 있습니다."
			"battle_relation": hint = "교전 관계가 바뀌었습니다. 상대 함대를 다시 확인하세요."
			"battle_strength": hint = "전투 가능 함정이 부족합니다. 아군·상대 함대를 다시 확인하세요."
			_: hint = "아군 또는 상대 함대가 달라졌습니다. 선택을 다시 확인하세요."
	battle_direct_button.disabled = not hint.is_empty()
	battle_auto_button.disabled = not hint.is_empty()
	battle_readiness_notice.text = "교전 가능 · 석유 200톤과 이번 턴 함대 행동을 사용합니다." if hint.is_empty() else hint
	enemy_choice.disabled = enemy_choice.item_count==0 or campaign.battle_active
	_sync_battle_fleet_selection()

# Same range, relation and strength checks as the ordinary battle selector.
# Navigation is not an order and does not choose an opposing fleet for the player.
func _battle_review_opponents(fleet: Dictionary, port: int = -1) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if fleet.is_empty():
		return result
	for opponent: Dictionary in campaign.naval.fleets:
		if (port>=0 and int(opponent["port"])!=port) or opponent["side"]==campaign.side or campaign.diplomacy.relation(campaign.side,opponent["side"])!="war" or campaign.combat.strength(opponent,campaign.naval.ships)<=0:
			continue
		if campaign.combat.in_battle_range(int(fleet["port"]),int(opponent["port"])):
			result.append(opponent)
	return result

func _leave_targeted_battle_review() -> void:
	if campaign.battle_active:
		return
	battle_review_port=-1
	_unselect_option(enemy_choice)
	_refresh_battle_opponents(campaign.naval.find_fleet(int(_selected(fleet_choice,-1))))

func _open_fleet_battle_review() -> void:
	if campaign.battle_active or not _action_allowed():
		return
	var id:=int(_selected(fleet_choice,-1))
	var port:=int(_selected(destination_choice,-1))
	var fleet: Dictionary=campaign.naval.find_fleet(id)
	if port<0 or port>=campaign.ports.size() or fleet.is_empty() or port==int(fleet["port"]) or _battle_review_opponents(fleet,port).is_empty():
		_refresh_fleet_destination_note()
		return
	battle_review_port=port
	battle_review_attacker=id
	battle_review_campaign=campaign.get_instance_id()
	_unselect_option(enemy_choice)
	_open_tab(3)
	_focus_fleet_battle_review.call_deferred()

func _focus_fleet_battle_review() -> void:
	await get_tree().process_frame
	if battle_review_port>=0 and tabs.current_tab==3 and not campaign.battle_active:
		_align_tactical_view(battle_preparation)

func _refresh_battle_opponents(fleet: Dictionary) -> void:
	var active_id: int = int(fleet.get("id",-1))
	var reviewing:=battle_review_port>=0 and battle_review_attacker==active_id and battle_review_campaign==campaign.get_instance_id()
	if not reviewing:
		battle_review_port=-1
	var previous = _selected(enemy_choice,-1) if active_id==battle_attacker_displayed else -1
	battle_attacker_displayed = active_id
	_clear_option(enemy_choice)
	var opponents:=_battle_review_opponents(fleet,battle_review_port)
	for opponent: Dictionary in opponents:
		_item(enemy_choice,"%s #%s · %s" % [_nation_name(opponent["side"]),opponent["id"],_port_name(opponent["port"])],int(opponent["id"]))
	if not _select_value(enemy_choice,previous):
		_unselect_option(enemy_choice)
	enemy_choice.disabled = enemy_choice.item_count==0
	enemy_choice.tooltip_text = "현재 함대 위치에서 교전 가능한 상대가 없습니다." if enemy_choice.disabled else "같은 항구 또는 인접 항로의 교전 함대만 표시합니다."
	if is_instance_valid(battle_review_notice):
		battle_review_notice.visible=reviewing
		battle_review_clear.visible=reviewing
		if reviewing:
			battle_review_notice.text="%s · 검토할 상대 %d개 함대. 열어 보는 것만으로 행동이나 석유를 쓰지 않습니다." % [_port_name(battle_review_port),opponents.size()]
	_refresh_battle_readiness()

func _distinct_destination_ids(ids: Array) -> Array[int]:
	var unique: Array[int] = []
	var seen: Dictionary = {}
	for value in ids:
		var id := int(value)
		if not seen.has(id):
			seen[id] = true
			unique.append(id)
	return unique

func _fleet_destination_preview(fleet: Dictionary, destination: int) -> Dictionary:
	if fleet.is_empty() or destination<0 or destination>=campaign.ports.size():
		return {"label":"선택 필요","detail":"함대와 인접 목적지를 선택하세요.","can_move":false}
	if int(fleet["port"])==destination:
		return {"label":"정박 중","detail":"현재 정박지입니다. 이동할 필요가 없습니다.","can_move":false}
	var id: int=fleet["id"]
	var owner: String=campaign.ports[destination]["owner"]
	var relation: String=campaign.diplomacy.relation(campaign.side,owner)
	var blocker: String=campaign.naval.move_blocker(id,destination,campaign.side,campaign.turn,campaign.ports,campaign.diplomacy,campaign.economy)
	if blocker.is_empty():
		return {"label":"이동 가능","detail":"이동 가능 · 실행하면 석유 200톤과 이번 턴 함대 행동을 사용합니다.","can_move":true}
	if blocker=="range":
		return {"label":"이동 불가","detail":"이동 불가 · 현재 항구에서 직접 연결된 항로가 없습니다.","can_move":false}
	if owner==campaign.side or relation=="ally":
		return {"label":"이동 조건","detail":"아군·동맹 항구 · "+str(ACTION_BLOCKERS.get(blocker,"함대의 상태를 확인하세요.")),"can_move":false}
	if relation=="war" or owner=="neutral":
		var capture: String=campaign.combat.capture_blocker(id,destination,campaign.side,campaign.turn,campaign.ports,campaign.naval,campaign.diplomacy,campaign.economy)
		if capture=="defender":
			return {"label":"전투 검토","detail":"이동 불가 · 방어 함대가 있습니다. 전투 화면에서 상대를 검토하세요.","can_move":false}
		if capture.is_empty():
			return {"label":"점령 검토","detail":"이동 불가 · 점령은 별도 명령이며 석유 300톤이 듭니다.","can_move":false}
		var reason: String={"strength":"함대 전력이 부족합니다.","supply":"보급률 25% 이상이 필요합니다.","oil":"석유 300톤이 필요합니다.","used":"이번 턴 행동을 이미 사용했습니다."}.get(capture,"현재 점령 조건을 충족하지 못했습니다.")
		return {"label":"점령 조건","detail":"이동 불가 · 점령 조건: "+reason,"can_move":false}
	return {"label":"이동 불가","detail":"이동 불가 · 자국·동맹 항구가 아니며 현재 관계에서 점령할 수 없습니다.","can_move":false}

func _refresh_fleet_destination_note() -> void:
	if not is_instance_valid(fleet_movement_button) or not is_instance_valid(fleet_choice):
		return
	var fleet: Dictionary=campaign.naval.find_fleet(int(_selected(fleet_choice,-1)))
	var port:=int(_selected(destination_choice,-1))
	var preview := _fleet_destination_preview(fleet,port)
	fleet_destination_note.text=preview["detail"]
	fleet_movement_button.disabled=not _action_allowed() or not preview["can_move"]
	var selected_owner:String=""
	if port>=0 and port<campaign.ports.size():
		selected_owner=str(campaign.ports[port]["owner"])
	var capture_ok:bool=_action_allowed() and preview["label"]=="점령 검토"
	if is_instance_valid(fleet_capture_button):
		fleet_capture_button.disabled=not capture_ok
		var why:String=str(preview["detail"])
		if selected_owner==campaign.side and not selected_owner.is_empty():
			why="이미 자국 항구입니다. 점령할 필요가 없습니다."
			fleet_destination_note.text+="\n"+why
		elif not _action_allowed():
			why="현재는 새 명령을 집행할 수 없습니다."
		elif capture_ok:
			why="현재 점령 명령을 검토할 수 있습니다. 비용은 화면에 표시됩니다."
		elif preview["label"]=="이동 가능":
			why="자국·동맹 항구는 점령 대상이 아닙니다."
		fleet_capture_button.tooltip_text=why
		fleet_capture_button.accessibility_description=why
	if is_instance_valid(fleet_foreign_button):
		var foreign:bool=not selected_owner.is_empty() and selected_owner not in [campaign.side,"neutral"]
		fleet_foreign_button.visible=foreign and selected_owner in campaign.participants and _action_allowed()
		if fleet_foreign_button.visible:
			fleet_foreign_button.text=_nation_name(selected_owner)+" 외교 보기"
		elif foreign and selected_owner not in campaign.participants:
			fleet_destination_note.text+="\n이 항구 소유국은 현재 참가국에 없어 외교 대상 목록에 없습니다. 새 게임의 참가국 설정에서 포함할 수 있습니다."
	if is_instance_valid(fleet_battle_review_button):
		fleet_battle_review_button.visible=not campaign.battle_active and _action_allowed() and port>=0 and not fleet.is_empty() and int(fleet["port"])!=port and not _battle_review_opponents(fleet,port).is_empty()
		if fleet_battle_review_button.visible:
			fleet_battle_review_button.text=_port_name(port)+" 전투 검토"

func _open_fleet_foreign() -> void:
	var target:int=int(_selected(destination_choice,-1))
	if not _action_allowed() or target<0 or target>=campaign.ports.size():
		return
	var owner:String=str(campaign.ports[target]["owner"])
	if owner==campaign.side or owner not in campaign.participants:
		return
	_open_tab(2)
	if _select_value(partner_choice,owner):
		action_feedback.text=_nation_name(owner)+" · 외교 명령 검토 (아직 집행하지 않음)"

func _open_fleet_destination_menu() -> void:
	if is_instance_valid(fleet_destination_menu):return
	var id:=int(_selected(fleet_choice,-1))
	var fleet:Dictionary=campaign.naval.find_fleet(id)
	if fleet.is_empty():return
	var token=campaign
	var opened_turn:int=campaign.turn
	var dialog:=AcceptDialog.new()
	fleet_destination_menu=dialog
	dialog.title="함대 목적지 · 전체 목록"
	dialog.ok_button_text="닫기"
	var box:=VBoxContainer.new()
	dialog.add_child(box)
	var search:=LineEdit.new()
	search.placeholder_text="항구 이름 검색"
	search.custom_minimum_size.y=44
	box.add_child(search)
	var chips:=_row(box)
	var mode:=["all"]
	var sc:=CouncilTouchScroll.new()
	sc.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size=Vector2(maxi(220,mini(int(size.x)-75,440)),maxi(120,mini(340,int(size.y)-210)))
	box.add_child(sc)
	var rows:=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	sc.add_child(rows)
	var ids:=_distinct_destination_ids(campaign.ai.adjacent_ports(int(fleet["port"])))
	var close:=func():
		fleet_destination_menu=null
		dialog.hide()
		dialog.queue_free()
	var render:=func():
		for child in rows.get_children():
			rows.remove_child(child)
			child.queue_free()
		var count:=0
		for port:int in ids:
			var preview:=_fleet_destination_preview(fleet,port)
			var label:String=preview["label"]
			var battle:bool=label.begins_with("전투") or label.begins_with("점령")
			if mode[0]=="combat" and not battle or mode[0]=="move" and battle:continue
			if not search.text.strip_edges().is_empty() and not _port_name(port).containsn(search.text.strip_edges()):continue
			count+=1
			var item:=_button(rows,"%s · %s · %s" % [label,_port_name(port),_nation_name(campaign.ports[port]["owner"])],func():
				if campaign==token and campaign.turn==opened_turn and int(_selected(fleet_choice,-1))==id and _select_value(destination_choice,port):
					_refresh_fleet_destination_note()
				close.call())
			item.name="DestinationPort_%d" % port
			item.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			item.tooltip_text=str(preview["detail"])
		if count==0:_label(rows,"이 분류에서 선택할 항구가 없습니다.")
		sc.scroll_vertical=0
	for filter:String in ["all","combat","move"]:
		_button(chips,{"all":"모두","combat":"전투·점령","move":"이동·기타"}[filter],func():mode[0]=filter;render.call())
	search.text_changed.connect(func(_value):render.call())
	dialog.confirmed.connect(close)
	dialog.canceled.connect(close)
	dialog.close_requested.connect(close)
	add_child(dialog)
	dialog.popup_centered(Vector2i(maxi(240,mini(int(size.x)-24,490)),maxi(260,mini(int(size.y)-36,520))))
	render.call()

func _fleet_details() -> void:
	var fleet: Dictionary = campaign.naval.find_fleet(int(_selected(fleet_choice,-1)))
	_refresh_battle_opponents(fleet)
	var previous = _selected(destination_choice,-1)
	var previous_ship = _selected(ship_choice,"")
	var previous_transfer = _selected(transfer_choice,-1)
	_clear_option(destination_choice)
	_clear_option(ship_choice)
	_clear_option(transfer_choice)
	if fleet.is_empty():
		map_battle_review.disabled=true
		_refresh_ship_art()
		map_view.set_fleets(campaign.naval.fleets,campaign.naval.ships,-1,[])
		fleet_info.text = "작전 가능한 함대 없음"
		_refresh_fleet_destination_note()
		return
	var destinations := _distinct_destination_ids(campaign.ai.adjacent_ports(int(fleet["port"])))
	for id in destinations:
		var kind: String=_fleet_destination_preview(fleet,id)["label"]
		_item(destination_choice, "%s · %s (%s)" % [kind,_port_name(id),_nation_name(campaign.ports[id]["owner"])], id)
	if not _select_value(destination_choice, previous):
		_unselect_option(destination_choice)
	map_view.set_fleets(campaign.naval.fleets,campaign.naval.ships,int(fleet["port"]),destinations)
	var names: PackedStringArray = []
	var active_ships:=0
	var lost_ships:=0
	for key in fleet["ships"]:
		var ship: Dictionary = campaign.naval.ships[key]
		if int(ship["hp"])<=0:
			lost_ships+=1
			names.append("%s · 침몰/전력 제외 (0/%d)" % [Hull.caption(key),ship["max_hp"]])
			continue
		active_ships+=1
		_item(ship_choice, Hull.caption(key), key)
		names.append("%s %d/%d" % [Hull.caption(key),ship["hp"],ship["max_hp"]])
	_select_value(ship_choice,previous_ship)
	_refresh_ship_art()
	for other in campaign.naval.fleets:
		if other["side"] == campaign.side and other["port"] == fleet["port"] and other["id"] != fleet["id"]:
			_item(transfer_choice, "함대 #%s" % other["id"], int(other["id"]))
	if not _select_value(transfer_choice,previous_transfer):
		_unselect_option(transfer_choice)
	var crew: Dictionary = campaign.naval.crew_summary(fleet)
	fleet_info.text = "작전 가능 %d척 · 전력 제외 %d척\n경험 %d · 사기 %d · 피로 %d\n" % [active_ships,lost_ships,crew["xp"],crew["morale"],crew["fatigue"]] + "위치 %s | 보급 %d%% | %s | %s" % [_port_name(fleet["port"]),fleet["supply"],"행동 완료" if fleet["used"] == campaign.turn else "행동 가능",", ".join(names)]

func _build_choices() -> void:
	var previous = _selected(build_ship,"")
	_clear_option(build_ship)
	var id: int = int(_selected(build_port,-1))
	if id>=0:
		for design: Dictionary in YardReadiness.catalog(campaign,id,not playtest_session):
			if design["state"]!="ready":
				continue
			var label := "%d백만 · %s" % [design["cost"],Hull.caption(design["id"])]
			_item(build_ship,label,design["id"])
			build_ship.set_item_tooltip(build_ship.item_count-1,label+" · 철강 "+_tonnes(design["steel"]))
	if not _select_value(build_ship,previous):
		_unselect_option(build_ship)
	_refresh_yard_status()

func _refresh_yard_status() -> void:
	for node in yard_status_panel.get_children():
		yard_status_panel.remove_child(node)
		node.queue_free()
	var yard_id := int(_selected(build_port,-1))
	yard_status_panel.visible = yard_status_expanded and yard_id>=0
	yard_status_button.visible = yard_id>=0
	yard_status_button.text = "설계별 조건 접기" if yard_status_expanded else "설계별 발주 조건 보기"
	if yard_id<0:
		yard_note.text = "건조할 자국 항구를 먼저 선택하세요."
		return
	var rows := YardReadiness.catalog(campaign,yard_id,not playtest_session)
	var fresh := 0
	var repeat := 0
	var pending := 0
	var future := 0
	for row: Dictionary in rows:
		if row["state"]=="ready":
			if row["held"]:
				repeat+=1
			else:
				fresh+=1
		future += int(row["state"]=="future")
		pending += int(row["state"]=="queued")
		if not yard_status_panel.visible:
			continue
		var state: String = {"ready":("재건조" if row["held"] else "신규 발주")+" 가능",
			"future":"%d년부터 가능" % row["available_year"],"past":"발주 가능 연도 지남",
			"industry":"항구 산업 %d단계 필요" % row["industry"],"queued":"이미 발주 · %d턴 완공" % row["queue"],
			"limit":"같은 설계의 재건조 한도 도달","owned":"이미 보유"}.get(row["state"],"검토 필요")
		if row["state"]=="ready":
			state += " · %d백만 / 철강 %s · %d턴 완공" % [row["cost"],_tonnes(row["steel"]),row["due"]]
			if not row["affordable"]:
				state += " · 자금 또는 철강 부족"
		_label(yard_status_panel,str(row["name"])+" · "+state)
	yard_note.text = "산업 %d단계 · 신규 %d종 · 재건조 %d종 · 건조 중 %d종 · 추후 해금 %d종" % [campaign.ports[yard_id]["industry"],fresh,repeat,pending,future]

func _action_allowed() -> bool:
	return not (playtest_session and strategy_trial.dismissed) and not campaign.side.is_empty() and not campaign.battle_active and not campaign.outcome.get("win", false) and not campaign.outcome.get("defeat",false)

const ACTION_BLOCKERS := {
	"fleet":"작전 가능한 아군 함대를 선택하세요.","port":"먼저 목적지 항구를 선택하세요.",
	"used":"이 함대는 이번 턴에 이미 행동했습니다. 다른 함대를 고르거나 다음 턴에 다시 시도하세요.",
	"supply":"보급률 10% 이상이 필요합니다. 함대를 먼저 보급하세요.",
	"range":"현재 위치와 목적지가 항로로 연결되어 있지 않습니다.",
	"relation":"이동은 아군 또는 동맹 항구로만 가능합니다. 적 항구는 전투·점령을 검토하세요.",
	"oil":"석유 200톤이 필요합니다.","parts":"부품 200톤이 필요합니다.",
	"supply_ownership":"자국 항구에 정박한 함대만 보급할 수 있습니다.","supply_full":"이미 보급률 100%입니다.",
	"battle_selection":"아군 함대와 교전할 상대 함대를 선택하세요.",
	"battle_relation":"현재 전쟁 중인 상대와만 교전할 수 있습니다.",
	"battle_range":"상대 함대가 같은 항구나 인접 항로에 있지 않습니다.",
	"battle_strength":"양쪽에 전투 가능한 함정이 한 척 이상 있어야 합니다.",
	"battle_active":"진행 중인 전투를 먼저 끝내세요.",
	"trade_partner":"거래할 상대국을 선택하세요.",
	"trade_relation":"교역·통상협정은 평화·휴전·동맹 관계에서만 가능합니다.",
	"trade_terms":"품목·수량·매입 또는 판매 방향을 확인하세요.",
	"trade_limit":"교역로가 최대 4개입니다. 기존 교역로를 폐쇄한 뒤 추가하세요.",
	"trade_ports":"출발 항구와 상대국 도착 항구를 선택하세요.",
	"trade_owner":"출발지는 아군 항구, 도착지는 선택한 상대국 항구여야 합니다.",
	"trade_duplicate":"같은 항구·품목·방향의 교역로가 이미 있습니다.",
	"treaty_exists":"이 국가와 통상협정이 이미 체결되어 있습니다.",
	"treaty_cash":"통상협정에는 자금 30백만이 필요합니다."
}

func _build_feedback_toast() -> void:
	feedback_toast = PanelContainer.new()
	add_child(feedback_toast)
	feedback_toast.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	feedback_toast.grow_vertical = Control.GROW_DIRECTION_BEGIN
	feedback_toast.offset_left = 10
	feedback_toast.offset_right = -10
	feedback_toast.offset_top = -50
	feedback_toast.offset_bottom = -12
	feedback_toast.z_index = 8
	feedback_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var skin := _command_style(Color("#35251d"),Color("#d59864"))
	skin.content_margin_left = 12
	skin.content_margin_right = 12
	skin.content_margin_top = 7
	skin.content_margin_bottom = 7
	feedback_toast.add_theme_stylebox_override("panel",skin)
	feedback_text = _label(feedback_toast)
	feedback_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	feedback_text.add_theme_color_override("font_color",Color("#fff2de"))
	feedback_text.add_theme_font_size_override("font_size",UI_BODY_SIZE)
	feedback_timer = Timer.new()
	feedback_timer.one_shot = true
	add_child(feedback_timer)
	feedback_timer.timeout.connect(feedback_toast.hide)
	feedback_toast.hide()

func _show_blocker(label: String, feedback: String) -> void:
	message.text = label + " 불가: " + feedback
	action_feedback.text = message.text
	feedback_text.text = message.text
	feedback_toast.show()
	feedback_timer.start(6.0)

func _finish_command(ok: bool, label: String, reason: String = "", cue: String = "command") -> void:
	if not ok:
		_show_blocker(label,ACTION_BLOCKERS.get(reason,"선택한 대상과 남은 자원을 확인하세요."))
		return
	feedback_toast.hide()
	campaign.outcome = campaign.victory.evaluate(campaign)
	_refresh_campaign()
	message.text = label + " 완료"
	feedback_sound.play_cue(cue)
	_autosave()
	action_feedback.text = message.text

func _fleet_command(command: String, reviewed: Dictionary = {}) -> void:
	if not _action_allowed():
		return
	if command=="build" and not _require_spending_review("build",reviewed):
		return
	_clear_blocked_capture()
	var id: int = int(_selected(fleet_choice,-1))
	var dst: int = int(_selected(destination_choice,-1))
	var key: String = str(_selected(ship_choice,""))
	if command in ["move","capture"]:
		var label := "이동" if command=="move" else "점령"
		if id < 0:
			_show_blocker(label,"먼저 작전 함대를 선택하세요.")
			return
		if dst < 0 or dst >= campaign.ports.size():
			var detail := "이 함대가 갈 수 있는 인접 항구가 없습니다." if destination_choice.item_count==0 else "목록에서 인접 항구를 선택하세요."
			_show_blocker(label,detail)
			return
	if playtest_session and command=="capture":
		_request_headquarters("항구 점령 · "+_port_name(dst),"attack",id,func():
			var before_goal: Array = campaign.victory.council_progress(campaign)["rows"]
			var ok: bool = campaign.capture_port(id,dst)
			if ok:
				council_choices.record_victory(campaign.turn,_port_name(dst)+" 점령",before_goal,campaign.victory.council_progress(campaign)["rows"])
			_finish_command(ok,"점령")
			if not ok:
				_explain_capture_blocker(id,dst))
		return
	var cost := _cp("shipbuilding" if command=="build" else "")
	if cost > strategy_trial.remaining():
		action_feedback.text = "지휘력 부족 · 건조 발주에 2 필요"
		return
	var ok := false
	var reason := ""
	match command:
		"rest", "train": ok = campaign.naval.crew_command(id,command,campaign.side,campaign.turn,campaign.ports,campaign.economy,campaign.government.bonus(campaign,"operations"))
		"move":
			reason = campaign.naval.move_blocker(id,dst,campaign.side,campaign.turn,campaign.ports,campaign.diplomacy,campaign.economy)
			ok = reason.is_empty() and campaign.naval.move(id,dst,campaign.side,campaign.turn,campaign.ports,campaign.diplomacy,campaign.economy)
		"capture": ok = campaign.capture_port(id,dst)
		"supply":
			reason = campaign.naval.resupply_blocker(id,campaign.side,campaign.ports,campaign.economy)
			ok = reason.is_empty() and campaign.naval.resupply(id,campaign.side,campaign.ports,campaign.economy,campaign.government.bonus(campaign,"logistics"))
		"repair": ok = campaign.naval.repair(id,key,campaign.side,campaign.ports,campaign.economy)
		"split": ok = campaign.naval.split_fleet(id,key,campaign.side)
		"transfer": ok = campaign.naval.transfer_ship(id,int(_selected(transfer_choice,-1)),key,campaign.side)
		"build":
			var hull := str(_selected(build_ship,""))
			var harbor := int(_selected(build_port,-1))
			var year: int = campaign.current_date()[0]
			if Hull.family(hull)!=hull and not playtest_session:
				ok = campaign.naval.order_repeat(hull,campaign.side,harbor,year,campaign.turn,campaign.ports,campaign.economy)
			else:
				ok = campaign.naval.order_ship(hull,campaign.side,harbor,year,campaign.turn,campaign.ports,campaign.economy)
	if ok and playtest_session:
		strategy_trial.spent += cost
	_finish_command(ok,{"rest":"승조원 휴식","train":"승조원 교육","move":"이동","capture":"점령","supply":"보급","repair":"수리","split":"분리","transfer":"전속","build":"건조 발주"}[command],reason)
	if not ok and command=="capture":
		_explain_capture_blocker(id,dst)

func _build_economy_tab(panel: VBoxContainer) -> void:
	civilian_planning = _game_section(panel,"국가 민간 계획","연구와 소유 항구의 민간 투자를 검토합니다.")
	var research_toggle := _button(civilian_planning,"민간 연구 열기",_toggle_civilian_research)
	research_toggle.name = "CivilianResearchToggle"
	civilian_research_body = VBoxContainer.new()
	civilian_research_body.name = "CivilianResearchOptions"
	civilian_research_body.hide()
	civilian_planning.add_child(civilian_research_body)
	var investment_toggle := _button(civilian_planning,"전국 투자 후보 비교",_toggle_civilian_investment)
	investment_toggle.name = "CivilianInvestmentToggle"
	civilian_investment_body = VBoxContainer.new()
	civilian_investment_body.name = "CivilianInvestmentOptions"
	civilian_investment_body.hide()
	civilian_planning.add_child(civilian_investment_body)
	var develop := _game_section(panel,"항구 개발","주요 항구를 바로 열거나 해역에서 다른 자국 항구를 고르세요.")
	development_focus = VBoxContainer.new()
	development_focus.name = "DevelopmentFocus"
	develop.add_child(development_focus)
	development_region = _add_port_region_filter(develop,"전체 자국 항구")
	development_region.name = "DevelopmentRegion"
	development_region.item_selected.connect(func(_i: int):
		_refresh_development_ports(int(_selected(port_choice,-1)))
		_refresh_development_note())
	var row := _row(develop)
	port_choice = _option(row, "개발 항구")
	for entry in [["commerce","상업"],["industry","산업"],["port","항만"],["defense","방어"],["civil","민생"],["repair","시설 복구"]]:
		var control := _cost_button(row, entry[1], _invest.bind(entry[0]),"fortify" if entry[0]=="defense" else str(entry[0]))
		if entry[0]=="civil":
			control.name = "TrialCivilAction"
	development_note = _label(develop)
	civil_programs = VBoxContainer.new()
	develop.add_child(civil_programs)
	infrastructure_panel = VBoxContainer.new()
	develop.add_child(infrastructure_panel)
	development_art_button = _button(develop,"선택 항구 그림 보기",_open_development_art)
	port_choice.item_selected.connect(func(_i): _refresh_development_note())
	var trade := _game_section(panel,"경제 정책·교역")
	row = _row(trade)
	policy_choice = _option(row, "경제 정책")
	for key in ["balanced", "industry", "security", "trade"]:
		_item(policy_choice, {"balanced":"균형","industry":"산업","trade":"무역","agriculture":"농업","resources":"자원","security":"안보","food":"식량","oil":"석유"}.get(key,key),key)
	_button(row, "정책 적용", _set_policy)
	row = _row(trade)
	trade_partner = _option(row, "교역 상대국")
	trade_origin = _option(row, "출발 항구")
	trade_destination = _option(row, "상대국 항구")
	trade_partner.item_selected.connect(func(_i): _trade_ports())
	row = _row(trade)
	trade_resource = _option(row, "자원")
	for resource in RES:
		_item(trade_resource, RES[resource], resource)
	trade_direction = _option(row,"교역 방식")
	_item(trade_direction,"매입","buy")
	_item(trade_direction,"판매","sell")
	trade_quantity = LineEdit.new()
	trade_quantity.name = "TradeTonnes"
	trade_quantity.custom_minimum_size = Vector2(132,UI_TAP_HEIGHT)
	trade_quantity.placeholder_text = "수량 (톤)"
	trade_quantity.tooltip_text = "실제 톤 수량 · 100톤 단위 (예: 200)"
	trade_quantity.accessibility_name = "교역 수량 (톤, 100톤 단위)"
	trade_quantity.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	trade_quantity.text = "200"
	row.add_child(trade_quantity)
	_label(row,"톤 (100톤 단위)")
	_button(row,"교역 계약 검토",_trade_add)
	trade_route = _roomy_option(trade,"기존 교역로")
	row = _row(trade)
	_button(row,"교역 일시 중지/재개",_trade_pause)
	_button(row,"교역로 폐쇄",_trade_remove)
	row = _row(trade)
	trade_policy = _option(row,"교역 비축 정책")
	for key in ["balanced","stockpile","liquidity"]:
		_item(trade_policy,{"balanced":"균형 비축","stockpile":"장기 비축","liquidity":"재정 안정"}[key],key)
	var reserve_label := _label(row,"예비 자금 (백만)")
	reserve_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	trade_reserve = SpinBox.new()
	trade_reserve.max_value = 99999
	trade_reserve.custom_minimum_size = Vector2(90,42)
	row.add_child(trade_reserve)
	_button(row,"비축 정책 적용",_apply_trade_policy)
	trade_info = _label(trade)
	canal_trade_note = _label(trade)
	for picker: OptionButton in [trade_origin,trade_destination]:
		picker.item_selected.connect(func(_i): _refresh_canal_trade_quote())
	trade_quantity.text_changed.connect(func(_value): _refresh_canal_trade_quote())
	trade_quantity.text_submitted.connect(func(_value): _trade_add())
	for picker: OptionButton in [trade_resource,trade_direction]:
		picker.item_selected.connect(func(_i): _refresh_canal_trade_quote())
	civil_access_box = _game_section(panel,"민간 기항 협정","평화 관계 항구에서 식량만 계약합니다. 소유권·외교 관계는 변하지 않습니다.")
	civil_access_port = _option(_row(civil_access_box),"외국 항구")
	civil_access_note = _label(civil_access_box)
	civil_access_action = _button(civil_access_box,"민간 협정 검토",_open_civil_access_review)
	civil_access_port.item_selected.connect(func(_i): _refresh_civil_access_note())
	supply_planner = _game_section(panel,"자원 수급 전망","다음 달 생산과 기존 교역 이행을 추정합니다. 새 명령과 상황 변화는 반영하지 않습니다.")

func _refresh_development_ports(preferred: int) -> void:
	var region := int(_selected(development_region,-1))
	_clear_option(port_choice)
	for port: Dictionary in campaign.ports:
		if port["owner"]==campaign.side and (region<0 or int(port["region"])==region):
			_item(port_choice,str(port["name"]),int(port["id"]))
	_select_value(port_choice,preferred)

func _select_managed_development(id: int) -> bool:
	if id<0 or id>=campaign.ports.size() or campaign.ports[id]["owner"]!=campaign.side:
		return false
	if not _select_value(port_choice,id):
		_select_value(development_region,int(campaign.ports[id]["region"]))
		_refresh_development_ports(id)
	return int(_selected(port_choice,-1))==id

func _refresh_development_focus() -> void:
	for child in development_focus.get_children():
		development_focus.remove_child(child)
		child.queue_free()
	if playtest_session or campaign.side.is_empty():
		development_region.hide()
		return
	development_region.show()
	var focus := _management_port_focus()
	for raw in focus:
		var id := int(raw)
		var port: Dictionary = campaign.ports[id]
		var label := "%s · %s" % [_port_name(id),focus[raw]]
		if port["owner"]!=campaign.side:
			_label(development_focus,label+" · 현재 자국 아님")
			continue
		var pick := _button(development_focus,label,func():
			if _select_managed_development(id):
				_refresh_development_note())
		pick.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _refresh_economy() -> void:
	var old = _selected(port_choice,-1)
	var prev = _selected(trade_partner,"")
	var prior_origin = _selected(trade_origin,-1)
	_refresh_development_ports(int(old))
	_refresh_development_focus()
	_clear_option(trade_origin)
	_clear_option(trade_partner)
	var prior_route = _selected(trade_route,-1)
	_clear_option(trade_route)
	_select_value(trade_policy,campaign.trade.policy)
	trade_reserve.value = campaign.trade.cash_reserve
	for port in campaign.ports:
		if port["owner"] == campaign.side:
			_item(trade_origin,port["name"],int(port["id"]))
	for side in campaign.participants:
		if side != campaign.side:
			_item(trade_partner,_nation_name(side),side)
	_select_value(port_choice,old)
	_select_value(trade_origin,prior_origin)
	_refresh_development_note()
	_refresh_civilian_planning()
	_select_value(trade_partner,prev)
	for i in range(policy_choice.item_count):
		var key: String = str(policy_choice.get_item_metadata(i))
		var captions: Dictionary = campaign.economy.POLICY_LABELS if campaign.economy.policy_tradeoffs else {"balanced":"균형","industry":"산업","security":"안보","trade":"무역"}
		policy_choice.set_item_text(i,str(captions.get(key,key)))
		policy_choice.set_item_tooltip(i,str(captions.get(key,key)))
	_select_value(policy_choice,campaign.economy.policy)
	_trade_ports()
	var lines: PackedStringArray = []
	var ledger:=TradeLedger.report(campaign,campaign.last_settlement_record())
	for i in range(campaign.trade.routes.size()):
		var route: Dictionary = campaign.trade.routes[i]
		var summary: String = "%s %s %s %s" % [_nation_name(route["partner"]),RES[route["resource"]],"매입" if route["direction"]=="buy" else "판매",_tonnes(int(route["quantity"]))]
		var origin := int(route.get("origin",-1))
		var destination := int(route.get("destination",-1))
		if origin>=0 and destination>=0:
			summary = "%s → %s · %s" % [_port_name(destination if route["direction"]=="buy" else origin),_port_name(origin if route["direction"]=="buy" else destination),summary]
		if route.get("opening_expired",false):
			summary += " [갱신 필요]"
		elif route.get("paused",false):
			summary += " [중지]"
		elif route.has("opening_review"):
			summary += " [%d턴 재검토]" % int(route["opening_review"])
		_item(trade_route,summary,i)
		var result:Dictionary=TradeLedger.find_route(ledger.get("routes",[]),route)
		var transit: Dictionary = campaign.trade.civilian_transit(route,campaign.side,campaign.ports,campaign.diplomacy)
		if not str(transit["id"]).is_empty():
			summary += " | 현재 "+_canal_transit_text(transit)
		lines.append(summary + (" | 지난 정산 %s · %s %d백만" % [_tonnes(result["amount"]),"지급" if result["direction"]=="buy" else "수입",result["cash"]] if not result.is_empty() else " | 일치하는 이전 계약 영수증 없음"))
	if not _select_value(trade_route,prior_route):
		_unselect_option(trade_route)
	var budget: Dictionary = campaign.trade.projection()
	_refresh_civil_access_ports()
	_refresh_canal_trade_quote()
	var limits: PackedStringArray = []
	for key in RES:
		var range_values: Array = campaign.trade.limits(key)
		limits.append("%s %s/%s" % [RES[key],_tonnes(int(range_values[1])),_tonnes(int(range_values[0]))])
	trade_info.text = "교역로 %d/4 | 계약 상한: 매입 %d · 판매 %d백만 (예상 실제 거래량 아님)\n비축 하한/목표: %s\n%s" % [campaign.trade.routes.size(),budget["buy"],budget["sell"]," · ".join(limits),"\n".join(lines)]

	if active_game_page == 1:
		_refresh_supply_planner()

func _canal_transit_text(transit: Dictionary) -> String:
	return "%s · 통행 가능" % campaign.trade.CANALS[transit["id"]]["label"] if transit["open"] else "%s · 우회 상한 %s / 계약 %s" % [campaign.trade.CANALS[transit["id"]]["label"],_tonnes(transit["ceiling"]),_tonnes(transit["contracted"])]

func _refresh_canal_trade_quote() -> void:
	if not is_instance_valid(canal_trade_note) or campaign.side.is_empty():
		return
	var draft := {"origin":int(_selected(trade_origin,-1)),"destination":int(_selected(trade_destination,-1)),"quantity":maxi(0,_trade_units())}
	var transit: Dictionary = campaign.trade.civilian_transit(draft,campaign.side,campaign.ports,campaign.diplomacy)
	var states: PackedStringArray = []
	for id: String in campaign.trade.CANALS:
		var label: String = campaign.trade.CANALS[id]["label"]
		states.append(label+(" 통행 가능" if campaign.trade.canal_open(id,campaign.side,campaign.diplomacy) else " 제한 · 민간 교역 우회"))
	canal_trade_note.text = " · ".join(states)
	if not str(transit["id"]).is_empty():
		canal_trade_note.text += "\n선택 항로: "+_canal_transit_text(transit)
	canal_trade_note.text += "\n제한 시 계약은 유지되고 월말 화물만 최대 75%입니다. 실제 정산은 재고와 비축 조건에 따라 적을 수 있습니다."
	var amount := _trade_units()
	var partner := str(_selected(trade_partner,""))
	var resource := str(_selected(trade_resource,""))
	if amount <= 0:
		canal_trade_note.text += "\n수량은 100~999900톤, 100톤 단위로 입력하세요."
	elif campaign.trade.foreign.has(partner) and campaign.trade.foreign[partner].has(resource):
		var price: int = campaign.trade.quotation(resource,partner)
		canal_trade_note.text += "\n계약 %s · 100톤당 %d백만 · 월 계약 상한 %d백만" % [_tonnes(amount),price,amount*price]


func _refresh_civil_access_ports() -> void:
	civil_access_box.visible = not playtest_session
	if playtest_session:
		return
	var previous := int(_selected(civil_access_port,-1))
	_clear_option(civil_access_port)
	for port: Dictionary in campaign.ports:
		var owner: String = port["owner"]
		if owner!=campaign.side and campaign.participants.has(owner) and campaign.diplomacy.relation(campaign.side,owner)=="peace":
			_item(civil_access_port,"%s · %s" % [port["name"],_nation_name(owner)],int(port["id"]))
	_select_value(civil_access_port,previous)
	_refresh_civil_access_note()

func _refresh_civil_access_note() -> void:
	var id := int(_selected(civil_access_port,-1))
	var active: bool = campaign.government.active_civil_access(campaign,id)
	var quote: Dictionary = campaign.government.civil_access_quote(campaign,id,active)
	civil_access_action.disabled = quote.has("error")
	civil_access_action.text = "민간 식량 구매 검토" if active else "민간 기항 협정 검토"
	civil_access_note.text = "평화 관계의 외국 항구를 선택하세요." if id<0 else "민간 협정 %d턴 남음" % (int(campaign.government.civil_access[str(id)]["until"])-campaign.turn) if active else "우호도 %d · 6턴 협정" % campaign.government.civil_affinity(campaign,campaign.ports[id]["owner"])
	civil_access_note.text += "\n"+str(quote["error"]) if quote.has("error") else "\n자금 %d백만 · 예비 자금 %d백만" % [quote["fee"],quote["reserve"]]

func _open_civil_access_review() -> void:
	if playtest_session or not _action_allowed() or is_instance_valid(civil_confirmation):
		return
	var id := int(_selected(civil_access_port,-1))
	var active: bool = campaign.government.active_civil_access(campaign,id)
	var quote: Dictionary = campaign.government.civil_access_quote(campaign,id,active)
	if quote.has("error"):
		_refresh_civil_access_note()
		return
	var dialog := ConfirmationDialog.new()
	civil_confirmation = dialog
	dialog.title = "민간 식량 구매" if active else "민간 기항 협정 체결"
	var effect := "식량 %s · 턴당 1회" % _tonnes(quote["food"]) if active else "6턴 동안 민간 식량 구매 가능 · 평화 관계와 항구 소유가 유지될 때만 유효"
	dialog.dialog_text = "%s\n%s\n자금 %d백만 · 예비 자금 %d백만" % [_port_name(id),effect,quote["fee"],quote["reserve"]]
	dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.ok_button_text = "확인하고 집행"
	dialog.get_cancel_button().text = "취소"
	add_child(dialog)
	var close := func():
		civil_confirmation = null
		dialog.hide()
		dialog.queue_free()
	dialog.canceled.connect(close)
	dialog.close_requested.connect(close)
	dialog.confirmed.connect(func():
		close.call()
		if not playtest_session and _action_allowed():
			if int(_selected(civil_access_port,-1))==id and campaign.government.confirm_civil_access(campaign,quote):
				_finish_command(true,"민간 식량 구매" if active else "민간 기항 협정")
			else:
				_show_blocker(dialog.title,"계약 조건이 달라졌습니다. 다시 검토하세요.")
				_refresh_civil_access_note())
	dialog.popup_centered(Vector2i(int(minf(450,get_viewport_rect().size.x-24)),0))

func _refresh_supply_planner() -> void:
	supply_planner.visible = not playtest_session
	for child in supply_planner.get_children():
		if child.name.begins_with("SupplyRow"):
			supply_planner.remove_child(child)
			child.queue_free()
	if playtest_session:
		return
	var budget := BudgetPlan.forecast(campaign)
	for row: Dictionary in BudgetPlan.resource_supply(campaign,budget):
		var box := VBoxContainer.new()
		box.name = "SupplyRow_"+row["resource"]
		supply_planner.add_child(box)
		_label(box,"%s · %s → %s" % [RES[row["resource"]],_tonnes(row["stock"]),_tonnes(row["projected"])])
		_label(box,"국내 생산 %s · 수입 %s / 수출 %s\n비축 하한 %s / 목표 %s" % [_tonnes(row["domestic"]),_tonnes(row["buy"]),_tonnes(row["sell"]),_tonnes(row["floor"]),_tonnes(row["target"])])
		var loss:int=int(row["stock"])-int(row["projected"])
		if loss>0:
			var until:int=ceili(float(row["stock"])/loss)
			var warning:=_label(box,"비축 감소 경보 · 월 %s 감소 · 같은 조건 지속 시 약 %d개월 후 소진 (추정)" % [_tonnes(loss),until])
			warning.name="ResourceDepletion_"+str(row["resource"])
			warning.add_theme_color_override("font_color",Color("#ffbc83"))
		var offer := BudgetPlan.supply_offer(campaign,budget,row)
		if not offer.is_empty():
			var route: Dictionary = offer["route"]
			var delivered := int(offer.get("delivered",route["quantity"]))
			if delivered!=int(route["quantity"]):
				_label(box,"계약 %s · 예상 정산 %s" % [_tonnes(route["quantity"]),_tonnes(delivered)])
			_button(box,"%s 추천 · %s · %s" % ["매입" if route["direction"]=="buy" else "판매",_nation_name(route["partner"]),_tonnes(route["quantity"])],_review_supply_offer.bind(offer))
		elif int(row["request"])>0:
			_label(box,"조건을 충족하는 추가 교역로 없음")

func _review_supply_offer(offer: Dictionary) -> void:
	if playtest_session or not _action_allowed() or is_instance_valid(supply_confirmation):
		return
	var route: Dictionary = offer["route"]
	var dialog := ConfirmationDialog.new()
	supply_confirmation = dialog
	dialog.title = "추천 교역 계약 확인"
	dialog.dialog_text = "%s · %s %s\n%s → %s\n예상 %d백만 · 예비 자금 %d백만\n확인하면 계약만 등록합니다. 실제 교역은 월말에 정산합니다." % [
		RES[route["resource"]],"매입" if route["direction"]=="buy" else "판매",_tonnes(route["quantity"]),
		_port_name(route["origin"]),_port_name(route["destination"]),int(offer["price"])*int(offer.get("delivered",route["quantity"])),offer["reserve"]]
	if int(offer.get("delivered",route["quantity"]))!=int(route["quantity"]):
		dialog.dialog_text += "\n우회 예상 정산: "+_tonnes(int(offer["delivered"]))
	dialog.ok_button_text = "계약 등록"
	dialog.get_cancel_button().text = "취소"
	dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(dialog)
	var close := func():
		supply_confirmation = null
		dialog.hide()
		dialog.queue_free()
	dialog.canceled.connect(close)
	dialog.close_requested.connect(close)
	dialog.confirmed.connect(func():
		close.call()
		if not playtest_session and _action_allowed():
			if BudgetPlan.confirm_supply_offer(campaign,offer):
				_finish_command(true,"추천 교역 계약 등록")
			else:
				_show_blocker("교역 계약","항구·관계·비축 또는 예상 수량이 바뀌었습니다. 추천을 다시 확인하세요.")
				_refresh_supply_planner())
	dialog.popup_centered(Vector2i(int(minf(450,get_viewport_rect().size.x-24)),0))

func _trade_ports() -> void:
	var previous = _selected(trade_destination,-1)
	_clear_option(trade_destination)
	var partner: String = str(_selected(trade_partner,""))
	for port in campaign.ports:
		if port["owner"] == partner:
			_item(trade_destination,port["name"],int(port["id"]))
	if not _select_value(trade_destination,previous):
		_unselect_option(trade_destination)
	_refresh_canal_trade_quote()

# UI uses physical tonnes; the saved contract ledger retains 100-tonne units.
# Do not use SpinBox clamping/rounding, which can silently reinterpret typed text.
func _trade_units() -> int:
	var raw := trade_quantity.text.strip_edges()
	if not raw.is_valid_int() or raw.length()>6:
		return -1
	var tonnes := raw.to_int()
	if tonnes<100 or tonnes>999900 or tonnes%100!=0:
		return -1
	return int(tonnes/100)

func _trade_draft() -> Dictionary:
	return {"side":campaign.side,"turn":campaign.turn,"game":campaign.get_instance_id(),
		"partner":str(_selected(trade_partner,"")),"resource":str(_selected(trade_resource,"")),
		"amount":_trade_units(),"direction":str(_selected(trade_direction,"")),
		"cash":campaign.economy.gold,"reserve":campaign.trade.cash_reserve,
		"origin":int(_selected(trade_origin,-1)),"destination":int(_selected(trade_destination,-1))}

func _trade_add() -> void:
	if not _action_allowed() or is_instance_valid(trade_confirmation):
		return
	var draft := _trade_draft()
	if draft["amount"] <= 0:
		_show_blocker("교역 계약","실제 톤을 100톤 단위로 입력하세요. 250톤은 등록할 수 없으며 200톤 또는 300톤을 선택해야 합니다.")
		return
	var reason: String = campaign.trade.route_blocker(draft["side"],draft["partner"],draft["resource"],draft["amount"],draft["direction"],draft["origin"],draft["destination"],campaign.ports,campaign.diplomacy)
	if not reason.is_empty():
		_finish_command(false,"교역로 개설",reason)
		return
	var price: int = campaign.trade.quotation(draft["resource"],draft["partner"])
	var dialog := ConfirmationDialog.new()
	trade_confirmation = dialog
	dialog.title = "교역 계약 확인"
	dialog.ok_button_text = "계약 등록"
	dialog.get_cancel_button().text = "취소"
	dialog.dialog_text = "%s → %s\n%s %s · %s\n100톤당 %d백만 · 월 계약 %s 상한 %d백만\n현재 자금 %d백만 · 설정 예비금 %d백만\n즉시 지급하지 않습니다. 실제 월말 정산은 가격·비축·재고에 따라 달라집니다." % [
		_port_name(draft["origin"]),_port_name(draft["destination"]),_nation_name(draft["partner"]),RES[draft["resource"]],
		_tonnes(draft["amount"]),price,"매입" if draft["direction"]=="buy" else "판매",price*int(draft["amount"]),campaign.economy.gold,campaign.trade.cash_reserve]
	dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(dialog)
	var close := func():
		if trade_confirmation == dialog:
			trade_confirmation = null
		dialog.hide()
		dialog.queue_free()
	dialog.canceled.connect(close)
	dialog.close_requested.connect(close)
	dialog.confirmed.connect(func():
		if trade_confirmation != dialog:
			return
		close.call()
		if not _action_allowed() or _trade_draft() != draft:
			_show_blocker("교역 계약","선택 또는 진행 상태가 바뀌었습니다. 다시 검토하세요.")
			return
		var blocker: String = campaign.trade.route_blocker(draft["side"],draft["partner"],draft["resource"],draft["amount"],draft["direction"],draft["origin"],draft["destination"],campaign.ports,campaign.diplomacy)
		if not blocker.is_empty() or campaign.trade.quotation(draft["resource"],draft["partner"]) != price:
			_show_blocker("교역 계약","항구·관계·가격이 바뀌었습니다. 다시 검토하세요.")
			return
		var ok: bool = campaign.trade.add_route(draft["side"],draft["partner"],draft["resource"],draft["amount"],draft["direction"],draft["origin"],draft["destination"],campaign.ports,campaign.diplomacy)
		_finish_command(ok,"교역로 개설",blocker))
	dialog.popup_centered(Vector2i(int(minf(450,get_viewport_rect().size.x-24)),0))

func _selected_trade_route_for(label: String) -> int:
	var id: int = int(_selected(trade_route,-1))
	if id >= 0 and id < campaign.trade.routes.size():
		return id
	var detail := "먼저 교역로를 개설하세요." if campaign.trade.routes.is_empty() else "기존 교역로 목록에서 대상을 선택하세요."
	_show_blocker(label,detail)
	return -1

func _trade_pause() -> void:
	if not _action_allowed():
		return
	var label := "교역 중지/재개·갱신" if playtest_session else "교역 중지/재개"
	var id := _selected_trade_route_for(label)
	if id < 0:
		return
	var ok: bool = OpeningNetwork.toggle_or_renew(campaign,id) if playtest_session else campaign.trade.toggle_route(id)
	_finish_command(ok,label)

func _apply_trade_policy() -> void:
	if _action_allowed():
		_set_trade_reserve(str(_selected(trade_policy,"balanced")),int(trade_reserve.value))
		_finish_command(true,"비축 정책 적용")

func _set_trade_reserve(policy: String, reserve: int) -> void:
	campaign.trade.policy = policy
	campaign.trade.cash_reserve = reserve

func _trade_remove() -> void:
	if not _action_allowed():
		return
	var i := _selected_trade_route_for("교역로 폐쇄")
	if i < 0:
		return
	campaign.trade.routes.remove_at(i)
	_unselect_option(trade_route)
	campaign.trade.last.clear()
	_finish_command(true,"교역로 폐쇄")

const DEVELOPMENT_LABELS = {"commerce":"상업","industry":"산업","port":"항만"}

func _commerce_return_text(id: int) -> String:
	var q: Dictionary = BudgetPlan.commerce_return(campaign,id)
	if q.is_empty():
		return ""
	var payback := "%d개월" % q["payback_months"] if int(q["payback_months"])>=0 else "현 조건에서 회수 불가"
	return "상업 투자: 월 세입 %+d · 운영비 %+d → 순증 %+d백만 / 6개월 누적 %+d백만(비용 포함) · 단순 회수 %s. 보유·운영 조건 유지 가정." % [q["income_delta"],q["upkeep_delta"],q["net_delta"],q["six_month_delta"],payback]

func _refresh_development_note() -> void:
	var id: int = int(_selected(port_choice,-1))
	development_art_button.disabled = id < 0 or id >= campaign.ports.size()
	var trial_button := port_choice.get_parent().get_node_or_null("TrialCivilAction")
	if trial_button != null:
		trial_button.visible = playtest_session
	_refresh_civil_programs(id)
	_refresh_infrastructure(id)
	if development_art_button.disabled:
		development_note.text = "개발할 자국 항구를 선택하세요."
		return
	var port: Dictionary = campaign.ports[id]
	var fields: PackedStringArray = []
	for field: String in DEVELOPMENT_LABELS:
		var level: int = int(port[field])
		var cost: int = campaign.economy.development_cost(port,field)
		fields.append("%s %d%s" % [DEVELOPMENT_LABELS[field],level,"→%d (%d백만)" % [level+1,cost] if cost >= 0 else " (최대)"])
	development_note.text = " · ".join(fields)
	var commercial := _commerce_return_text(id)
	if not commercial.is_empty():
		development_note.text += "\n"+commercial
	if campaign.government.used.get(str(id),0) == campaign.turn:
		development_note.text += "\n이 항구의 이번 턴 개발은 끝났습니다."

func _toggle_civilian_research() -> void:
	if not _action_allowed():
		return
	civilian_research_body.visible = not civilian_research_body.visible
	if civilian_research_body.visible:
		civilian_investment_body.hide()
	_refresh_civilian_planning()

func _toggle_civilian_investment() -> void:
	if not _action_allowed():
		return
	civilian_investment_body.visible = not civilian_investment_body.visible
	if civilian_investment_body.visible:
		civilian_research_body.hide()
		civilian_investment_kind = ""
		civilian_candidate_more = false
	_refresh_civilian_planning()

func _choose_civilian_investment(kind: String) -> void:
	if not _action_allowed():
		return
	civilian_investment_kind = kind
	civilian_candidate_more = false
	_refresh_civilian_planning()

func _refresh_civilian_planning() -> void:
	civilian_planning.visible = not playtest_session
	if playtest_session or campaign.side.is_empty() or active_game_page!=1:
		return
	for body in [civilian_research_body,civilian_investment_body]:
		for child in body.get_children():
			body.remove_child(child)
			child.queue_free()
		if not body.visible:
			continue
		if body==civilian_research_body:
			_render_civilian_research(body)
		else:
			_render_civilian_investment(body)

func _render_civilian_research(body: VBoxContainer) -> void:
	var research = campaign.economy.research
	var specs: Dictionary = research.PROGRAMS
	var profile: Array = campaign.economy.SPECIALIZATIONS.data[campaign.side]
	if research.focus.is_empty():
		_label(body,"국가별 두 특화 중 하나를 선택하면 해당 연구비 20% 절감. 캠페인 중 변경할 수 없습니다.")
		for id in research.tracks(profile):
			var specialize := _button(body,str(specs[id][0])+" 특화 선택",_review_civilian_research.bind(id,true))
			specialize.disabled = not research.queued.is_empty() or research.completed.has(id)
	else:
		_label(body,"특화 · "+str(specs[research.focus][0]))
	if not research.queued.is_empty():
		_label(body,"%s · %d턴 남음" % [specs[research.queued["id"]][0],int(research.queued["ready"])-campaign.turn])
	for id: String in specs:
		var q: Dictionary = research.quote(campaign,id)
		var spec: Array = specs[id]
		var available := not q.has("error")
		var effect := "월 세입 +%d백만" % spec[3] if spec[2]=="gold" else "월 %s +%d톤" % [RES[spec[2]],int(spec[3])*100]
		var title := "%s · %s" % [spec[0],effect]
		if available:
			var button := _button(body,"%s · %d백만 · 검토" % [title,q["cost"]],_review_civilian_research.bind(id,false))
			button.name = "ReviewResearch_"+id
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		else:
			_label(body,title+" · "+str(q.get("error","")))

func _review_civilian_research(id: String, specialize: bool) -> void:
	if playtest_session or not _action_allowed():
		return
	var research = campaign.economy.research
	var profile: Array = campaign.economy.SPECIALIZATIONS.data[campaign.side]
	var label: String = research.PROGRAMS[id][0]
	if specialize:
		_open_civic_review(label+" 특화","비용 없음 · 이 연구의 착수비 20% 절감\n캠페인 중 다른 특화로 변경할 수 없습니다.",func(): return research.choose(campaign,profile,id))
		return
	var q: Dictionary = research.quote(campaign,id)
	if not q.has("error"):
		_open_civic_review(label,"연구비 %d백만 선납 · 집행 후 자금 %d백만\n예비금 %d백만 · %d턴에 완성 후 다음 결산부터 적용\n취소 시 차감 없음" % [q["cost"],q["balance"],q["reserve"],q["ready"]],func(): return research.confirm(campaign,q))

func _render_civilian_investment(body: VBoxContainer) -> void:
	_label(body,"상업·산업·민간 시설 복구만 비교합니다. 항구당 턴 1회 · 예비금 보호 · 자동 집행 없음.")
	for kind: String in campaign.government.CIVIL_INVESTMENTS:
		var filter := _button(body,campaign.government.CIVIL_INVESTMENTS[kind]+(" · 선택됨" if kind==civilian_investment_kind else ""),_choose_civilian_investment.bind(kind))
		filter.name = "CivilianInvestmentFilter_"+kind
		filter.disabled = kind==civilian_investment_kind
	if civilian_investment_kind.is_empty():
		return
	var plans := BudgetPlan.civilian_candidates(campaign,civilian_investment_kind)
	if plans.is_empty():
		_label(body,"이번 턴 예산과 항구 조건을 충족하는 후보가 없습니다.")
		return
	var visible_plans: int = mini(plans.size(),12 if civilian_candidate_more else 3)
	_label(body,"유효 후보 %d곳 · 최대 %d곳 표시 · %s" % [plans.size(),visible_plans,"월 순증 우선(일회성 비용 별도)" if civilian_investment_kind=="commerce" else "생산증가 우선(비용 별도)"])
	for i in range(visible_plans):
		var row: Dictionary = plans[i]
		var q: Dictionary = row["quote"]
		var changes: PackedStringArray = []
		if civilian_investment_kind=="commerce" or int(row["cash_effect"]["net"])!=0:
			changes.append("월 순증 %+d백만" % row["cash_effect"]["net"])
		for key: String in RES:
			if int(row["resources"][key])>0:
				changes.append("%s +%d톤" % [RES[key],int(row["resources"][key])*100])
		var effect := ", ".join(changes) if not changes.is_empty() else "다음 결산 증산 없음"
		var choice := _button(body,"%s · %d백만 · %s" % [_port_name(q["id"]),q["cash"],effect],_review_civilian_investment.bind(row))
		choice.name = "ReviewInvestment_%d" % q["id"]
		choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if plans.size()>visible_plans and not civilian_candidate_more:
		_button(body,"후보 더 보기",func(): civilian_candidate_more=true; _refresh_civilian_planning())

func _investment_cash_caption(effect: Dictionary) -> String:
	return "월 세입 %+d · 운영비 %+d · 순증 %+d백만 (교역 제외)" % [effect["income"],effect["upkeep"],effect["net"]]

func _investment_payback_caption(effect: Dictionary) -> String:
	var turns: int = effect["payback"]
	if turns<=0:
		return "현재 월 순증으로는 현금 비용을 회수할 수 없습니다."
	return "항구 보유·현재 월 순증 유지 시 현금 비용 회수까지 약 %d턴" % turns

func _review_civilian_investment(row: Dictionary) -> void:
	if playtest_session or not _action_allowed():
		return
	var q: Dictionary = row["quote"]
	var kind: String = q["kind"]
	var detail := "시설 피해 %d%% → %d%%" % [q["was"],q["next"]] if kind=="repair" else "개발 수준 %d → %d" % [q["was"],q["next"]]
	if kind=="commerce" or int(row["cash_effect"]["income"])!=0 or int(row["cash_effect"]["upkeep"])!=0:
		detail += "\n"+_investment_cash_caption(row["cash_effect"])
	if kind=="commerce":
		detail += "\n"+_investment_payback_caption(row["cash_effect"])
	_open_civic_review(_port_name(q["id"])+" · "+campaign.government.CIVIL_INVESTMENTS[kind],"%s\n비용 %d백만 / 부품 %d톤 · 집행 후 자금 %d백만\n예비금 %d백만 · 예상 다음 결산 잔액 %d백만\n취소 시 차감 없음" % [detail,q["cash"],int(q["parts"])*100,q["balance"],q["reserve"],row["cash_due"]],func(): return campaign.government.confirm_civil_investment(campaign,q))

func _refresh_infrastructure(id: int) -> void:
	for child in infrastructure_panel.get_children():
		infrastructure_panel.remove_child(child)
		child.queue_free()
	infrastructure_panel.visible = not playtest_session
	if not infrastructure_panel.visible:
		return
	var economy = campaign.economy
	var title := "중장기 민간 기반시설 · 완공 %d/4" % economy.facilities.size()
	var p: Dictionary = economy.project
	_button(infrastructure_panel,("접기 · " if infrastructure_expanded else "열기 · ")+title,func():
		infrastructure_expanded = not infrastructure_expanded
		_refresh_infrastructure(id)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not p.is_empty():
		_label(infrastructure_panel,"%s · %s%s · %d턴 남음" % [_port_name(int(p["id"])),economy.INFRASTRUCTURE[p["kind"]][0]," 확장" if p["upgrade"] else "",int(p["ready"])-campaign.turn])
	elif not economy.project_notice.is_empty():
		_label(infrastructure_panel,economy.project_notice)
	if not infrastructure_expanded:
		return
	_label(infrastructure_panel,"전국 동시 1건 · 항구당 1곳 · 비용 선납 · 완공 후 다음 월말부터 반영. 피해·치안 기준 미달 시 효과 중단.")
	if id<0 or id>=campaign.ports.size():
		_label(infrastructure_panel,"먼저 개발할 자국 항구를 선택하세요.")
		return
	var built: Dictionary = economy.facilities.get(str(id),{})
	for kind: String in economy.INFRASTRUCTURE if built.is_empty() else [built["kind"]]:
		var spec: Array = economy.INFRASTRUCTURE[kind]
		var upgrade := not built.is_empty()
		var quote: Dictionary = economy.project_quote(campaign,id,kind,upgrade)
		var resource: String = {"gold":"세입","steel":"철강","food":"식량","oil":"석유","parts":"부품"}[spec[5]]
		var units := "백만" if spec[5]=="gold" else "톤"
		var scale := 1 if spec[5]=="gold" else 100
		var title_line := "%s%s · %s %+d%s/월" % [spec[0]," 확장" if upgrade else "",resource,int(spec[6])*scale*(2 if upgrade else 1),units]
		if upgrade:
			_label(infrastructure_panel,"현재 %d단계 · %s" % [built["level"],"가동 중" if not economy.effective_facility(campaign.ports[id]).is_empty() else "정지"])
		if quote.has("cash"):
			title_line += "\n%d백만 / 철강 %d톤 / 부품 %d톤 · %d턴" % [quote["cash"],int(quote["steel"])*100,int(quote["parts"])*100,int(quote["ready"])-campaign.turn]
		if quote.has("error"):
			title_line += "\n"+str(quote["error"])
		var control := _button(infrastructure_panel,title_line,_review_infrastructure.bind(id,kind,upgrade))
		control.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		control.disabled = quote.has("error")

func _review_infrastructure(id: int, kind: String, upgrade: bool) -> void:
	if playtest_session or not _action_allowed():
		return
	var quote: Dictionary = campaign.economy.project_quote(campaign,id,kind,upgrade)
	if quote.has("error"):
		return
	var spec: Array = campaign.economy.INFRASTRUCTURE[kind]
	_open_civic_review(str(spec[0])+(" 확장" if upgrade else ""),"자금 %d백만 · 철강 %d톤 · 부품 %d톤\n집행 후 자금 %d백만 / 예비금 %d백만\n%d턴 뒤 완공 · 이번 턴 항구 개발권 사용 · 취소 시 차감 없음" % [quote["cash"],int(quote["steel"])*100,int(quote["parts"])*100,quote["balance"],quote["reserve"],int(quote["ready"])-campaign.turn],
		func(): return int(_selected(port_choice,-1))==id and campaign.economy.confirm_project(campaign,quote))

func _open_civic_review(title: String, terms: String, apply: Callable, owner: Window = null) -> void:
	if is_instance_valid(civic_review):
		return
	var token = campaign
	var opened_turn: int = campaign.turn
	var dialog := ConfirmationDialog.new()
	civic_review = dialog
	dialog.title = title
	dialog.dialog_text = terms
	dialog.dialog_autowrap = true
	var scroll:=CouncilTouchScroll.new()
	scroll.name="CivicReviewScrollableTerms"
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size=Vector2(maxi(220,mini(int(size.x)-70,400)),maxi(100,mini(330,int(size.y)-160)))
	dialog.add_child(scroll)
	var detail:=_label(scroll,terms)
	detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	detail.custom_minimum_size.x=scroll.custom_minimum_size.x-20
	dialog.set_meta("scroll_terms",detail)
	dialog.get_label().hide()
	dialog.get_ok_button().text = "확인하고 집행"
	dialog.get_cancel_button().text = "취소"
	if is_instance_valid(owner):
		owner.add_child(dialog)
	else:
		add_child(dialog)
	var close := func():
		civic_review = null
		dialog.hide()
		dialog.queue_free()
	dialog.canceled.connect(close)
	dialog.close_requested.connect(close)
	dialog.confirmed.connect(func():
		if civic_review != dialog:
			return
		close.call()
		if campaign==token and campaign.turn==opened_turn and _action_allowed():
			if bool(apply.call()):
				_finish_command(true,title)
			else:
				_show_blocker(title,"검토 시점과 현재 조건이 다릅니다. 다시 열어 주세요."))
	dialog.popup_centered(Vector2i(maxi(240,mini(int(size.x)-24,450)),maxi(230,mini(int(size.y)-32,420))))
	dialog.get_label().hide()

func _refresh_civil_programs(id: int) -> void:
	for child in civil_programs.get_children():
		civil_programs.remove_child(child)
		child.queue_free()
	civil_programs.visible = not playtest_session and id>=0 and id<campaign.ports.size()
	if not civil_programs.visible:
		return
	for kind: String in campaign.government.CIVIL_PROGRAMS:
		var program: Dictionary = campaign.government.CIVIL_PROGRAMS[kind]
		var quote: Dictionary = campaign.government.civil_program_quote(campaign,id,kind)
		var terms := "자금 %d백만" % program["cash"]
		for key: String in ["food","parts"]:
			if int(program[key])>0:
				terms += " · %s %s" % [RES[key],_tonnes(program[key])]
		var button := _button(civil_programs,program["label"]+" · "+terms,_invest.bind(kind))
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = quote.has("error")
		if quote.has("morale"):
			_label(civil_programs,"민심 %d → %d · 치안 %d → %d" % [quote["morale_was"],quote["morale"],quote["order_was"],quote["order"]])
		if quote.has("error"):
			_label(civil_programs,quote["error"])

func _open_development_art() -> void:
	var id: int = int(_selected(port_choice,-1))
	if id < 0 or id >= campaign.ports.size():
		return
	_set_game_page(-1)
	map_view.focus_port(id)
	_map_port(id)
	_open_chart_port_art()

func _spending_quote(kind: String, target_id: int = -1) -> Dictionary:
	var build: bool = kind=="build"
	var id: int = target_id if target_id>=0 and kind=="defense" else int(_selected(build_port if build else port_choice,-1))
	if id<0 or id>=campaign.ports.size() or campaign.ports[id]["owner"]!=campaign.side:
		return {"error":"내가 보유한 항구를 먼저 선택하세요."}
	var port: Dictionary = campaign.ports[id]
	var cp := _cp("shipbuilding" if build else ("fortify" if kind=="defense" else kind))
	var cash := 0
	var steel := 0
	var parts := 0
	var food := 0
	var civil_results: Array = []
	var hull := ""
	var title: String = {"commerce":"상업 개발","industry":"산업 개발","port":"항만 개발","defense":"요새 강화","civil":"민생 개선","repair":"시설 복구"}.get(kind,"건조 발주")
	if build:
		hull = str(_selected(build_ship,""))
		var spec: Dictionary = Hull.spec(hull)
		if spec.is_empty():
			return {"error":"건조할 함정을 먼저 선택하세요."}
		var design := Hull.family(hull)
		if design!=hull and (playtest_session or campaign.naval.repeat_identity(design)!=hull):
			return {"error":"반복 건조 대기열이 바뀌었습니다."}
		var dates: Array = ROSTER.data["ship_dates"].get(design,[1939,9999])
		var year: int = campaign.current_date()[0]
		if spec["side"]!=campaign.side or int(port["industry"])<int(spec["req"]) or year<int(dates[0]) or year>int(dates[1]) or campaign.naval.ships.has(hull):
			return {"error":"건조 가능 연도·국가·산업 단계 또는 보유 여부가 맞지 않습니다."}
		for order: Dictionary in campaign.naval.construction:
			if order["key"]==hull:
				return {"error":"이 함정은 이미 건조 중입니다."}
		title += " · "+Hull.caption(hull)
		var price: Dictionary = campaign.naval.construction_cost(design)
		cash = price["cash"]
		steel = price["steel"]
	else:
		if campaign.government.used.get(str(id),0)==campaign.turn:
			return {"error":"이 항구는 이번 턴에 이미 개발했습니다."}
		if not playtest_session and campaign.government.CIVIL_PROGRAMS.has(kind):
			var program: Dictionary = campaign.government.civil_program_quote(campaign,id,kind)
			if program.has("error"):
				return {"error":program["error"]}
			cash = program["cash"]
			food = program["food"]
			parts = program["parts"]
			title = program["label"]
			civil_results = [program["morale_was"],program["morale"],program["order_was"],program["order"]]
		match kind:
			"relief","services","recovery":
				if civil_results.is_empty():
					return {"error":"일반 캠페인에서만 사용할 수 있습니다."}
			"commerce","industry","port": cash = campaign.economy.development_cost(port,kind)
			"defense": cash = campaign.government.defense_cost(campaign,port) if int(port.get("fort",0))<3 else -1
			"civil": cash = 50
			"repair":
				cash = 35 if int(port["damage"])>0 else -1
				parts = 5
			_: return {"error":"지원하지 않는 개발입니다."}
		if cash<0:
			return {"error":"최대 단계거나 복구할 피해가 없습니다."}
	var r: Dictionary = campaign.economy.resources
	if campaign.economy.gold<cash or int(r["steel"])<steel or int(r["parts"])<parts or strategy_trial.remaining()<cp:
		return {"error":"필요: 자금 %d백만 · 철강 %s · 부품 %s · 지휘력 %d" % [cash,_tonnes(steel),_tonnes(parts),cp]}
	return {"turn":campaign.turn,"side":campaign.side,"port":id,"hull":hull,"kind":kind,"title":title,
		"cash":cash,"steel":steel,"parts":parts,"food":food,"civil_results":civil_results,"cp":cp,"money_now":campaign.economy.gold,
		"materials_now":[int(r["steel"]) if steel>0 else 0,int(r["parts"]) if parts>0 else 0]}

func _require_spending_review(kind: String, reviewed: Dictionary, council_defense: bool = false, target_id: int = -1) -> bool:
	var quote := _spending_quote(kind,target_id)
	if not reviewed.is_empty():
		if quote!=reviewed:
			action_feedback.text = "대상이나 비용이 바뀌었습니다. 다시 검토하세요."
			return false
		return not quote.has("error")
	if quote.has("error"):
		action_feedback.text = quote["error"]
		return false
	if is_instance_valid(spending_confirmation):
		return false
	var dialog := ConfirmationDialog.new()
	spending_confirmation = dialog
	var original_campaign = campaign
	dialog.title = "비용 확인"
	var costs: PackedStringArray = ["자금 %d백만" % quote["cash"]]
	if quote["steel"]>0:
		costs.append("철강 "+_tonnes(quote["steel"]))
	if quote["parts"]>0:
		costs.append("부품 "+_tonnes(quote["parts"]))
	if quote["food"]>0:
		costs.append("식량 "+_tonnes(quote["food"]))
	if playtest_session:
		costs.append("지휘력 %d 소모" % quote["cp"] if int(quote["cp"])>0 else "지휘력 소모 없음")
	dialog.dialog_text = "%s\n%s\n%s\n집행 후 자금 %d백만" % [quote["title"],_port_name(quote["port"])," · ".join(costs),quote["money_now"]-quote["cash"]]
	if kind=="commerce":
		var commercial := _commerce_return_text(int(quote["port"]))
		if not commercial.is_empty(): dialog.dialog_text += "\n"+commercial
	if kind=="defense" and campaign.strategic_balance_enabled:
		dialog.dialog_text+="\n이번 턴 항구 자동 점령 유예 · 교전과 다음 달 위험은 별도입니다."
	if not quote["civil_results"].is_empty():
		dialog.dialog_text += "\n민심 %d → %d · 치안 %d → %d" % quote["civil_results"]
	dialog.get_label().autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog.ok_button_text = "확인하고 집행"
	dialog.get_cancel_button().text = "취소"
	if target_id>=0 and is_instance_valid(advisor_dialog) and advisor_dialog.visible:
		advisor_dialog.add_child(dialog)
	else:
		add_child(dialog)
	dialog.confirmed.connect(func():
		if spending_confirmation != dialog:
			return
		spending_confirmation = null
		dialog.hide()
		dialog.queue_free()
		if campaign!=original_campaign:
			return
		if kind=="build":
			_fleet_command("build",quote)
		else:
			_invest(kind,quote,council_defense,target_id))
	var close := func():
		spending_confirmation = null
		dialog.hide()
		dialog.queue_free()
	dialog.canceled.connect(close)
	dialog.close_requested.connect(close)
	dialog.popup_centered(Vector2i(int(minf(450,get_viewport_rect().size.x-24)),0))
	return false

func _invest(kind: String, reviewed: Dictionary = {}, council_defense: bool = false, target_id: int = -1) -> void:
	if not _action_allowed() or not _require_spending_review(kind,reviewed,council_defense,target_id):
		return
	var id: int = target_id if target_id>=0 and kind=="defense" else int(_selected(port_choice,-1))
	var port: Dictionary = campaign.ports[id] if id >= 0 and id < campaign.ports.size() else {}
	var level: int = int(port.get(kind,0))
	var stage: String = ART.named_harbor_stage(port)
	var point_cost := _cp("fortify" if kind=="defense" else kind)
	if point_cost > strategy_trial.remaining():
		action_feedback.text = "지휘력 부족 · 방어·상업 투자에 1 필요"
		return
	var record_defense := council_defense and kind=="defense" and not playtest_session
	var before: Dictionary = campaign.monthly_snapshot() if record_defense else {}
	var old_fort: int = int(port.get("fort",0))
	var ok: bool = campaign.government.invest(campaign,id,kind)
	if ok and record_defense:
		campaign.record_council_dispatch(_port_response_title("요새",id),"요새 %d → %d단계" % [old_fort,int(port["fort"])],before)
	if ok and playtest_session:
		strategy_trial.spent += point_cost
	_finish_command(ok,"항구 개발")
	if ok and DEVELOPMENT_LABELS.has(kind):
		action_feedback.text = "%s · %s %d → %d" % [port["name"],DEVELOPMENT_LABELS[kind],level,port[kind]]
		if stage == "기본" and ART.named_harbor_stage(port) == "확장":
			action_feedback.text += " · 확장 삽화 열림"

func _set_policy() -> void:
	if not _action_allowed():
		return
	var choice := str(_selected(policy_choice,"balanced"))
	if campaign.economy.policy_tradeoffs:
		_review_economic_policy(choice,campaign.turn,false)
		return
	# Existing saved campaigns retain their previous rule and action.
	campaign.economy.policy = choice
	_finish_command(true,"정책 적용")

func _review_economic_policy(choice: String, turn_id: int, from_council: bool) -> void:
	if not _action_allowed() or turn_id!=campaign.turn or not campaign.economy.policy_tradeoffs:
		return
	if from_council and (not advisor_dialog.visible or not advisor_details_open or advisor_category not in ["priority","home"] or not advisor_terms.is_empty()):
		return
	var q := BudgetPlan.economic_policy_quote(campaign,choice)
	if q.is_empty():
		_show_blocker("경제 정책","이번 달 정책은 이미 확정했거나 현재와 동일합니다. 다음 달에 다시 검토하세요.")
		return
	var name := str(campaign.economy.POLICY_LABELS[choice])
	var finance := _council_speaker("finance")
	var speaker := str(finance.get("name","재정 참모 미임명 · 예산 검토"))
	var profile: Array = campaign.economy.SPECIALIZATIONS.data[campaign.side]
	var reserve_gap := int(q["after"]["cash_due"])-int(q["after"]["reserve"])
	var finance_view := "보류 권고 · 월말 예비금 부족 전망" if reserve_gap<0 else ("신중 · 월말 자금 감소" if int(q["after"]["cash_due"])<int(q["before"]["cash_due"]) else "현재 예비금 유지 전망")
	var civil := _council_speaker("administration",{"port":int(campaign.goal["home"])})
	var domestic_name := str(civil.get("name","본거지 책임자 미임명 · 내정 검토"))
	var food_delta := int(q["after"]["resources"]["food"])-int(q["before"]["resources"]["food"])
	var domestic_view := "민생 식량 비축 개선" if food_delta>0 else ("식량 비축 감소 주의" if food_delta<0 else "민생 식량 예상 변화 없음")
	var goal_line := ""
	for condition: Array in campaign.outcome.get("conditions",[]):
		if condition[0]=="보유 자금":
			goal_line = "\n승리 목표 자금 %d / 월말 예상 %d백만" % [int(condition[2]),int(q["after"]["cash_due"])]
			break
	var terms := "%s → %s\n%s\n국가 특성 · %s\n%s: %s\n%s: %s\n현재 정책 대비 %s%s\n즉시 차감 없음 · 이달 확정 후 다음 달 재검토" % [campaign.economy.POLICY_LABELS[q["from"]],name,campaign.economy.POLICY_NOTES[choice],profile[0],speaker,finance_view,domestic_name,domestic_view,_forecast_delta(q["before"],q["after"]),goal_line]
	var recommendation: Dictionary = q["recommendation"]
	terms += "\n균형 정책 대비 직접 효과 · "+_policy_effect_line(q["after"]["policy_effect"])
	if not recommendation.is_empty():
		terms += "\n재정 검토 권고 · "+str(campaign.economy.POLICY_LABELS[recommendation["choice"]])+" ("+_policy_metric_label(recommendation["metric"])+")"
		if recommendation["choice"]==choice and not str(q["adviser"]).is_empty():
			terms += " · 이번 건의자의 실제 성과로 기록"
	_open_civic_review("경제 정책 · "+name,terms,func():
		if from_council and (not advisor_dialog.visible or advisor_category not in ["priority","home"] or not advisor_terms.is_empty()):
			return false
		if not BudgetPlan.confirm_economic_policy(campaign,q):
			return false
		if from_council:
			advisor_result = "명령 집행 완료 · 경제 정책 · "+name
		return true,advisor_dialog if from_council else null)

func _toggle_council_economic_policy(turn_id: int) -> void:
	if turn_id!=campaign.turn or not advisor_dialog.visible or not advisor_terms.is_empty():
		return
	var offset := advisor_scroll.scroll_vertical
	council_economic_policy_open = not council_economic_policy_open
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",offset)

func _policy_trade_context() -> bool:
	if playtest_session or not campaign.economy.policy_tradeoffs or not campaign.foreign_council_enabled():return false
	var active:Dictionary=campaign.NationalPolicyPlan.active(campaign)
	return campaign.economy.policy=="trade" or active.get("policy","")=="trade"

func _policy_trade_partner() -> String:
	var friendly:Array=campaign.participants.filter(func(peer):return peer!=campaign.side and campaign.diplomacy.relation(campaign.side,peer) in ["peace","ally","truce"])
	if friendly.is_empty():return ""
	# Existing actual routes first. Otherwise a presently legal treaty quote.
	for route:Dictionary in campaign.trade.routes:
		if route["partner"] in friendly and not route.get("paused",false):
			return str(route["partner"])
	for peer:String in friendly:
		var q:=_foreign_council_choice(peer,"treaty")
		if not q.is_empty() and not q.has("error"):return peer
	return str(friendly[0])

func _open_policy_trade_agenda(expected_turn:int,expected_game:int,section:String="CouncilTradePolicyBridge") -> void:
	if not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category not in ["priority","home"] or campaign.turn!=expected_turn or campaign.get_instance_id()!=expected_game or not _policy_trade_context():return
	var source:String=advisor_category
	var partner:String=_policy_trade_partner()
	policy_trade_return=source
	policy_trade_return_turn=campaign.turn
	policy_trade_return_section=section
	foreign_council_partner=partner
	_choose_advisor_category("foreign")
	var target:Control=advisor_details.find_child("ForeignCouncilLink",true,false)
	if target!=null:_scroll_to_council_priority_warning.call_deferred(target)

func _return_policy_trade_agenda(expected_turn:int) -> void:
	if not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!="foreign" or expected_turn!=campaign.turn or policy_trade_return_turn!=campaign.turn or policy_trade_return not in ["priority","home"]:return
	var back:=policy_trade_return
	var section:=policy_trade_return_section
	policy_trade_return=""
	policy_trade_return_turn=-1
	policy_trade_return_section=""
	_choose_advisor_category(back)
	var target:Control=advisor_details.find_child(section,true,false)
	if target!=null:
		if back=="priority":_jump_council_section(section,campaign.turn)
		else:_scroll_to_council_priority_warning.call_deferred(target)

func _render_trade_policy_bridge(parent:VBoxContainer) -> void:
	if not _policy_trade_context():return
	var card:=_paper(parent,Color("#29444a"),true)
	card.name="CouncilTradePolicyBridge"
	var configured:int=campaign.trade.routes.size()
	var paused:int=campaign.trade.routes.filter(func(r):return bool(r.get("paused",false))).size()
	_label(card,"상업·무역 계획 · 등록 계약 %d건(일시 중단 %d건)" % [configured,paused]).name="CouncilTradePolicyStatus"
	_label(card,"정책은 기존 수입 계약을 자동으로 만들지 않습니다. 실제 거래조건과 월말 입고는 따로 확인합니다.")
	if not campaign.participants.any(func(peer):return peer!=campaign.side and campaign.diplomacy.relation(campaign.side,peer) in ["peace","ally","truce"]):
		_label(card,"현재 협력 관계인 상대국이 없습니다. 먼저 외교 관계를 검토해야 합니다.")
	var open:=_button(card,"교역·협정 조건 바로 검토",_open_policy_trade_agenda.bind(campaign.turn,campaign.get_instance_id()))
	open.name="CouncilTradePolicyOpen";open.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;open.custom_minimum_size.y=44

func _render_council_economic_policy(parent: VBoxContainer, held: Dictionary) -> void:
	if not campaign.economy.policy_tradeoffs:
		return
	if advisor_category=="home":_render_trade_policy_bridge(parent)
	var toggle := _button(parent,"경제 정책 비교 "+("접기" if council_economic_policy_open else "보기")+" · "+str(campaign.economy.POLICY_LABELS[campaign.economy.policy]),_toggle_council_economic_policy.bind(campaign.turn))
	toggle.name = "CouncilEconomicPolicyToggle"
	toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not council_economic_policy_open:
		return
	var panel := _paper(parent,Color("#263a49"),true)
	panel.name = "CouncilEconomicPolicy"
	_display_heading(_label(panel,"경제 정책 · 월별 배분 방침"),15)
	_label(panel,"기존 정책 유지도 선택할 수 있습니다. 월말 예상에만 반영되며 직접 지출은 없습니다.")
	var profile: Array = campaign.economy.SPECIALIZATIONS.data[campaign.side]
	_label(panel,"국가 특성 · "+str(profile[0]))
	var last: Dictionary = campaign.last_settlement_record()
	_render_policy_month_result(panel,last)
	var locked: bool = int(campaign.government.used.get("economic_policy",0))==campaign.turn
	if locked:
		_label(panel,"이번 달 확정 완료. 다음 달 다시 결정할 수 있습니다.")
	var alternatives := BudgetPlan.economic_policy_alternatives(campaign)
	var recommendation := BudgetPlan.economic_policy_recommendation(campaign,alternatives)
	if not recommendation.is_empty():
		_label(panel,"재정 검토 권고 · %s / %s 개선 우선" % [campaign.economy.POLICY_LABELS[recommendation["choice"]],_policy_metric_label(recommendation["metric"])]).name="CouncilPolicyRecommendation"
	for choice: String in campaign.economy.POLICY_LABELS:
		var prediction: Dictionary = alternatives[choice]
		var caption := str(campaign.economy.POLICY_LABELS[choice])
		var current: bool = choice==campaign.economy.policy
		var button := _button(panel,caption+(" · 현재 유지" if current else "")+"\n"+str(campaign.economy.POLICY_NOTES[choice])+"\n"+_forecast_delta(held,prediction)+"\n직접 효과: "+_policy_effect_line(prediction["policy_effect"]),_review_economic_policy.bind(choice,campaign.turn,true))
		button.name = "CouncilEconomicPolicy_"+choice
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = current or locked

func _policy_metric_label(key: String) -> String:
	return "자금" if key=="gold" else str(RES.get(key,key))

func _policy_metric_amount(key: String, units: int) -> String:
	return "%+d백만" % units if key=="gold" else _tonnes(units,true)

func _policy_effect_line(effect: Dictionary) -> String:
	var amounts := PackedStringArray()
	for key: String in ["gold","steel","food","oil","parts"]:
		if effect.has(key) and int(effect[key])!=0:
			amounts.append(_policy_metric_label(key)+" "+_policy_metric_amount(key,int(effect[key])))
	return "추가 변화 없음" if amounts.is_empty() else " · ".join(amounts)

func _open_policy_followup(expected_turn: int) -> void:
	if not advisor_dialog.visible or not advisor_terms.is_empty() or campaign.turn!=expected_turn:
		return
	council_economic_policy_open=true
	_choose_advisor_category("home")

func _render_policy_followup(parent: VBoxContainer) -> void:
	var f: Dictionary = campaign.economic_policy_followup()
	if f.is_empty():
		return
	var panel := _paper(parent,Color("#263a49"),true)
	panel.name="CouncilPolicyFollowup"
	_display_heading(_label(panel,"지난달 경제 정책 · 다음 회의"),16)
	_label(panel,"%s의 직접 실적 · %s" % [campaign.economy.POLICY_LABELS[f["policy"]],_policy_effect_line(f["actual"])]).name="CouncilPolicyDirectActual"
	_label(panel,"동일한 월말 항구·재고에서 균형 정책과 비교한 세입·운영비 및 일반 생산 입고 효과(국가 특성 포함)입니다. 다른 지출·연구 보너스·교역은 별도입니다.")
	var decision: Dictionary = f.get("decision",{})
	if not decision.is_empty():
		_label(panel,"결정 당시 직접 효과 예상 · "+_policy_effect_line(decision["forecast"]))
		var author_key := str(decision.get("adviser",""))
		var author_date := CampaignState.date_for_turn(campaign.year,campaign.start_month,int(f["turn"]))
		var author: Dictionary = campaign.government.person_entry(author_key,campaign.side,int(author_date[0]))
		if not author.is_empty():
			var advice: Dictionary = f.get("advice",{})
			var note := "당시 정책 검토: "+str(author["name"])
			if advice.get("kind")=="policy" and advice.has("actual"):
				var metric := str(advice["metric"])
				note += " · "+_policy_metric_label(metric)+" 목표 "+_policy_metric_amount(metric,int(advice["target"]))+" / 실제 "+_policy_metric_amount(metric,int(advice["actual"]))+" · "+str({"met":"달성","partial":"부분 달성","missed":"미달"}.get(advice.get("outcome"),"미확인"))
				var score: Dictionary = campaign.council_advice_record(author_key,"finance")
				note += " · "+_adviser_trust_label(int(score["score"]))
			if author_key!=str(campaign.government.appointments.get("finance","")):
				note += " (전임자 기록, 현임자 성과와 분리)"
			_label(panel,note).name="CouncilPolicyOriginalAdviser"
	var result: Dictionary = campaign.last_settlement_record()
	_render_policy_month_result(panel,result)
	var current := BudgetPlan.forecast(campaign)
	_label(panel,"이번 달 현재 방침 유지 예상 · 자금 %d백만 / 필요 예비금 %d백만" % [current["cash_due"],current["reserve"]])
	var finance := _council_speaker("finance")
	if not finance.is_empty():
		var line := "“직접 실적과 예비금, 필요한 물자를 함께 비교하여 이번 달 유지할지 변경할지 판단해 주십시오.”"
		if int(current["cash_due"])<int(current["reserve"]):
			line = "“이대로는 예비금이 부족할 전망입니다. 지난달 정책 성과가 좋아도 재정부터 다시 검토해야 합니다.”"
		_dialogue_bubble(panel,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],line,"이번 달 후속 심의",finance)
	var jump := _button(panel,"정책 유지·변경 대안 바로 비교",_open_policy_followup.bind(campaign.turn))
	jump.name="CouncilPolicyFollowupReview"
	jump.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

# The development program is the original five boolean victory categories.
# Quotes are read-only, the actual existing commands run only after confirmation.
func _program_context(stamp: int) -> bool:
	return not playtest_session and _action_allowed() and advisor_dialog.visible and advisor_details_open and advisor_terms.is_empty() and advisor_category in ["priority","home"] and campaign.turn==stamp

func _choose_program_focus(key: String, stamp: int) -> void:
	if not _program_context(stamp) or not campaign.victory.PROGRAM_LABELS.has(key):return
	var offset := advisor_scroll.scroll_vertical
	council_program_focus = "" if council_program_focus==key else key
	council_program_more=false
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",offset)

func _toggle_program_more(stamp: int, key: String) -> void:
	if not _program_context(stamp) or council_program_focus!=key:return
	var offset:=advisor_scroll.scroll_vertical
	council_program_more=not council_program_more
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",offset)

func _program_subject(category: String, subject: Variant) -> String:
	if category=="trade":return _nation_name(str(subject))
	if category=="staff":return _personnel_display(str(subject))
	return _port_name(int(subject))

func _program_reason(category: String) -> String:
	return {"development":"시작 당시 자국 항구에서 개발 수준을 높이고 계속 보유해야 합니다.","defense":"시작 당시 자국 항구의 방어 시설 단계가 기준보다 높아야 합니다.","civil":"시작 당시 자국 항구에서 민생 사업 기록과 소유권을 유지해야 합니다.","trade":"평화·동맹·휴전 상태의 유효한 통상협정만 인정됩니다.","staff":"게임의 인물 승진 기록이 필요합니다. 무료 보직 발령만으로는 충족하지 않습니다."}.get(category,"")

func _program_quote_title(q: Dictionary) -> String:
	var caption := str({"commerce":"상업 투자","industry":"산업 투자","port":"항만 개발","defense":"항만 방어 시설 개선","relief":"민생 지원","services":"행정 정비","recovery":"민간 재건","treaty":"통상협정","promote":"인물 승진"}.get(q["action"],q["action"]))
	return _program_subject(q["category"],q["subject"])+" · "+caption

func _program_quote_terms(q: Dictionary) -> String:
	var text := "%d백만" % int(q["cash"])
	for key: String in ["food","parts"]:
		if int(q[key])>0:text+=" · "+str(RES[key])+" "+_tonnes(int(q[key]))
	if q.has("was") and q.has("next"):text+=" · 단계 %d → %d" % [q["was"],q["next"]]
	if q.has("morale"):
		text+=" · 민심 %d→%d / 치안 %d→%d" % [q["morale_was"],q["morale"],q["order_was"],q["order"]]
	return text

func _review_program_quote(q: Dictionary, stamp: int) -> void:
	if not _program_context(stamp) or council_program_focus!=q.get("category") or campaign.victory.program_quote(campaign,q["category"],q["subject"],q["action"])!=q:return
	var label := _program_quote_title(q)
	var role: String = "diplomacy" if q["category"]=="trade" else ("finance" if q["category"]=="staff" else "administration")
	var civil := _council_speaker(role,{"port":int(q["subject"])} if q["category"] in ["development","civil","defense"] else {})
	var finance := _council_speaker("finance")
	var cash_after := int(q["gold"])-int(q["cash"])
	var target := int(campaign.victory.targets.get("gold",0))
	var warning := "현재 자금 목표를 밑도는 지출입니다. 보류와 비교하세요." if target>0 and cash_after<target else "예비금 유지 조건을 확인했습니다."
	var terms := "%s\n%s\n%s: “%s 이번 안건은 미충족 과제 하나를 채웁니다.”\n%s: 집행 후 자금 %d백만 / 예비금 %d백만. %s\n월말에 유지 여부를 다시 확인합니다. 취소 시 차감 없음." % [label,_program_quote_terms(q),civil.get("name","담당 참모"),_program_reason(q["category"]),finance.get("name","재정 검토"),cash_after,q["reserve"],warning]
	_open_civic_review("국가 발전 과제 · "+label,terms,_execute_program_quote.bind(q.duplicate(true),stamp,role),advisor_dialog)

func _execute_program_quote(q: Dictionary, stamp: int, role: String) -> bool:
	if not _program_context(stamp) or council_program_focus!=q.get("category"):return false
	var before: Dictionary=campaign.monthly_snapshot()
	var goals_before: Array=campaign.victory.council_progress(campaign)["rows"]
	if not campaign.victory.confirm_program(campaign,q):return false
	var goals_after: Array=campaign.victory.council_progress(campaign)["rows"]
	var title:=_program_quote_title(q)
	var review: Dictionary={"role":role,"expected":"국가 발전 과제 · "+str(campaign.victory.PROGRAM_LABELS[q["category"]]),"goal_checked":true,"goals":_council_goal_changes(goals_before,goals_after)}
	if q["category"] in ["development","civil","defense"]:review["port"]=q["subject"]
	campaign.record_council_dispatch(title,"발전 과제 충족 · 월말 유지 재확인",before,review)
	advisor_result="명령 집행 완료 · "+title
	council_program_focus=""
	return true

func _render_program_council(parent: VBoxContainer) -> void:
	var required := int(campaign.victory.targets.get("program",0))
	if playtest_session or required<=0:return
	var panel := _paper(parent,Color("#263a49"),true)
	panel.name="CouncilNationalProgram"
	var evidence: Dictionary = campaign.victory.program_evidence(campaign)
	var flags: Dictionary = campaign.victory.program_status(campaign)
	var actual: int = flags.values().count(true)
	_display_heading(_label(panel,"국가 발전 과제 · %d / %d 충족" % [actual,required]),16)
	_label(panel,"국가 목표 · %s. 다섯 과제 중 %d개가 필요하며 중복 실행은 한 항목만 셉니다." % [campaign.goal["title"],required])
	var past: Dictionary=campaign.program_month_followup()
	if not past.is_empty():
		var heading := "전월 정산 → 지난달 정산" if past["full_month"] else "정산 직전 → 직후 (첫 기록 또는 이전 기록 없음)"
		_label(panel,"지난달 실제 결과 · "+heading).name="CouncilProgramLastResult"
		for row: Dictionary in past["changes"]:
			var key: String=row["category"]
			var subjects:=PackedStringArray()
			for subject in row.get("subjects",[]).slice(0,2):subjects.append(_program_subject(key,subject))
			_label(panel,str(campaign.victory.PROGRAM_LABELS[key])+(" · 새로 충족" if row["met"] else " · 충족 상실. "+_program_reason(key))+(" · "+", ".join(subjects) if not subjects.is_empty() else ""))
		if past["changes"].is_empty():_label(panel,"기간 중 충족 항목 변화 없음")
	_label(panel,"유지 중인 과제도 항구를 잃거나 협정 관계가 변하면 달라질 수 있습니다.")
	for key: String in campaign.victory.PROGRAM_LABELS:
		var met: bool=flags[key]
		var label := str(campaign.victory.PROGRAM_LABELS[key])+(" · 충족" if met else " · 미충족")
		if met:
			var names := PackedStringArray()
			for subject in evidence[key].slice(0,2):names.append(_program_subject(key,subject))
			_label(panel,label+" · "+", ".join(names)+( " 외 %d" % (evidence[key].size()-2) if evidence[key].size()>2 else "")).name="CouncilProgramStatus_"+key
			continue
		var choice := _button(panel,label+" · 대안 "+("접기" if council_program_focus==key else "보기"),_choose_program_focus.bind(key,campaign.turn))
		choice.name="CouncilProgramStatus_"+key
		choice.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if council_program_focus!=key:continue
		_label(panel,_program_reason(key))
		var offers: Array[Dictionary]=campaign.victory.program_options(campaign,key)
		if offers.is_empty():_label(panel,"현재 자국 기준 항구·관계·예비금·턴별 집행 조건을 충족하는 대안이 없습니다.")
		var limit:=mini(12 if council_program_more else 3,offers.size())
		for i in range(limit):
			var q: Dictionary=offers[i]
			var action := _button(panel,_program_quote_title(q)+"\n"+_program_quote_terms(q),_review_program_quote.bind(q.duplicate(true),campaign.turn))
			action.name="CouncilProgramOffer_%d" % i
			action.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if offers.size()>3:
			_label(panel,"비용 우선 %d개 / 가능한 대안 %d개. 다른 명령은 기존 화면에서 검토 가능합니다." % [limit,offers.size()])
			_button(panel,"대안 접기" if council_program_more else "다른 대안 더 보기",_toggle_program_more.bind(campaign.turn,key)).name="CouncilProgramMore"

func _render_policy_month_result(parent: VBoxContainer, record: Dictionary) -> void:
	var policy: Variant = record.get("economic_policy",{})
	if not policy is Dictionary or not campaign.economy.POLICY_LABELS.has(policy.get("policy","")) or not (policy.get("cost") is int or policy.get("cost") is float) or not (policy.get("income") is int or policy.get("income") is float):
		return
	var cost := int(policy["cost"])
	var income := int(policy["income"])
	if cost<0 or cost>12 or income<0 or income>15 or int(record.get("turn",0))<=0:
		return
	_label(parent,"월말 적용 정책 · %s / 정책 세입 +%d백만 · 추가 운영비 %d백만" % [campaign.economy.POLICY_LABELS[policy["policy"]],income,cost]).name = "CouncilEconomicPolicyActual"
	var measured: Dictionary = campaign._policy_effect_record(policy.get("direct",{}))
	if not measured.is_empty():
		_label(parent,"균형 대비 정책 직접 효과 · "+_policy_effect_line(measured))
	var goals: Variant = record.get("goals_after",{})
	if goals is Dictionary and goals.get("보유 자금") is Dictionary:
		var goal: Dictionary = goals["보유 자금"]
		if goal.get("actual") is float or goal.get("actual") is int:
			if (goal.get("target") is int or goal.get("target") is float) and int(goal["target"])>0:
				_label(parent,"그 달 승리 목표 보유 자금 · 실제 %d / 목표 %d백만 (전체 정산)" % [int(goal["actual"]),int(goal["target"])])


func _build_government_tab(panel: VBoxContainer) -> void:
	var diplomacy_actions := _game_section(panel,"외교·정보 작전","상대국을 먼저 고른 뒤 명령을 선택하세요. 목록에는 현재 캠페인 참가국만 표시됩니다. 다른 국가를 포함하려면 새 캠페인의 참가국 설정을 사용하세요.")
	var row := _row(diplomacy_actions)
	partner_choice = _option(row,"상대국")
	command_choice = _option(row,"외교·정보 작전")
	for command in ["treaty","recon","counterintelligence","break_alliance","provoke","coup","war","peace","ally","truce","extend","neutral"]:
		_item(command_choice,{"treaty":"통상협정","recon":"정찰","counterintelligence":"방첩","break_alliance":"동맹 이간 80금·기본 35%","provoke":"분쟁 유도 100금·기본 30%","coup":"가상 정부 위기 120금·기본 25%","war":"선전포고","peace":"평화","ally":"동맹","truce":"휴전 (6턴)","extend":"휴전 갱신 (45백만)" if playtest_session else "휴전 갱신 조건 보기","neutral":"중립"}[command],command)
	intel_other = _option(row,"제3국 (이간·분쟁)")
	_button(row,"검토/실행",_government_command)
	government_command_quote = _label(diplomacy_actions)
	government_command_quote.name = "DirectGovernmentQuote"
	for control: OptionButton in [partner_choice,command_choice,intel_other]:
		control.item_selected.connect(func(_idx): _refresh_government_command_quote())
	offers_button = _button(diplomacy_actions,"들어온 외교 제안",_review_incoming_civic)
	offers_button.hide()
	var personnel := _game_section(panel,"참모 인사")
	_button(personnel,"선택 인물 · 공적과 전문화",_review_career_civic)
	regular_personnel_button = _button(personnel,"함대·항구 인사와 참모교육",_open_regular_personnel)
	regular_personnel_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row = _row(personnel)
	person_choice = _option(row,"참모")
	_button(row,"승진",_promote)
	row = _row(personnel)
	staff_role = _option(row,"참모 보직")
	for role in ["operations","logistics","intelligence","finance","diplomacy"]:
		_item(staff_role,{"operations":"작전 · 교육","logistics":"군수 · 보급","intelligence":"정보 · 작전 확률","finance":"재정 · 예산 심의","diplomacy":"외교 · 협상 심의"}[role],role)
	government_appoint_button = _button(row,"임명",_appoint.bind(false))
	government_remove_button = _button(row,"해임",_appoint.bind(true))
	person_art = _art_panel(personnel,"person")
	person_art_note = _label(personnel)
	person_art_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row = _row(personnel)
	photo_button = _button(row,"인물 상세 · 기록 사진",_open_person_archive)
	government_person_info = _button(personnel,"선택 인물 · 참모 정보",_open_government_person_details)
	government_person_info.name = "GovernmentPersonDetails"
	var leadership := _game_section(panel,"국가 대표자")
	representative_info = _label(leadership)
	representative_art = _art_panel(leadership,"person")
	representative_art_note = _label(leadership)
	representative_art_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	representative_art_note.hide()
	representative_button = _button(leadership,"국가 대표자 상세 · 기록 사진",_open_representative_archive)
	representative_button.hide()
	_build_archive_dialog()
	photo_request = HTTPRequest.new()
	photo_request.timeout = 12.0
	photo_request.body_size_limit = 3000000
	add_child(photo_request)
	photo_request.request_completed.connect(_portrait_received)
	person_choice.item_selected.connect(func(_i): _refresh_person_art())
	staff_role.item_selected.connect(func(_i): _refresh_government_staff_actions())
	government_info = _label(panel)

func _refresh_government() -> void:
	regular_personnel_button.visible = not playtest_session
	var offer: Dictionary = {} if playtest_session else campaign.government.incoming_offer(campaign)
	offers_button.visible = not offer.is_empty()
	if not offer.is_empty():
		offers_button.text = "%s의 %s · 검토" % [_nation_name(offer["partner"]),"평화 협정" if offer["kind"]=="peace" else "통상협정"]
	var prev = _selected(partner_choice,"")
	_clear_option(partner_choice)
	intel_other.clear()
	var selected_person = _selected(person_choice,"")
	_clear_option(person_choice)
	var relations: PackedStringArray = []
	for partner in campaign.participants:
		if partner != campaign.side:
			var relation: String = REL.get(campaign.diplomacy.relation(campaign.side,partner),"미확인")
			if campaign.government.armistices.has(partner):
				relation += " (%d턴 남음)" % maxi(0,int(campaign.government.armistices[partner])-campaign.turn)
			_item(intel_other,_nation_name(partner),partner)
			_item(partner_choice,"%s · %s" % [_nation_name(partner),relation],partner)
			relations.append("%s: %s" % [_nation_name(partner),relation])
	_select_value(partner_choice,prev)
	_refresh_government_command_quote()
	for person:Dictionary in _government_personnel_candidates():
		var key:String=person["en"]
		var caption:String="%s (승진 %d/3)" % [person["name"],campaign.government.staff.get(key,0)]
		if campaign.staff_council_enabled and not playtest_session:
			var offices:Array=campaign.government.appointments.keys().filter(func(role):return campaign.government.appointments[role]==key)
			if not offices.is_empty():caption+=" · "+str(COUNCIL_OFFICES.get(offices[0],offices[0]))
		_item(person_choice,caption,key)
	_select_value(person_choice,selected_person)
	var selected_role:=str(_selected(staff_role,"operations"))
	_clear_option(staff_role)
	var legacy_labels:Dictionary={"operations":"작전 · 교육","logistics":"군수 · 보급","intelligence":"정보 · 작전 확률","finance":"재정 · 예산 심의","diplomacy":"외교 · 협상 심의"}
	for role:String in _government_staff_roles():
		var title:String=COUNCIL_OFFICES[role] if campaign.staff_council_enabled and not playtest_session else legacy_labels[role]
		_item(staff_role,title,role)
	_select_value(staff_role,selected_role)
	_refresh_person_art()
	government_info.text = ("대체역사 정보작전 허용" if campaign.alternate_history else "역사 모드: 가상 진영 변경 제한") + "\n외교 관계: %s
통상협정 %d건 · 정보 보고 %d건" % [" | ".join(relations),campaign.government.treaties.size(),campaign.government.intelligence.size()]
	for role in ["operations","logistics","intelligence"]:
		var name: String = campaign.government.appointments.get(role,"")
		var entry: Dictionary = campaign.government.person_entry(name,campaign.side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0)
		government_info.text += "\n%s: %s (+%d)" % [{"operations":"작전","logistics":"군수","intelligence":"정보"}[role],entry.get("name", "미임명·비활성"),campaign.government.bonus(campaign,role)]

	if not playtest_session:
		for role in ["finance","logistics","diplomacy"]:
			var person: String = campaign.government.appointments.get(role,"")
			var entry: Dictionary = campaign.government.person_entry(person,campaign.side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0)
			var record: Dictionary = campaign.council_advice_record(person,role)
			var rating := _adviser_trust_label(int(record["score"])) if not str(record["last"]).is_empty() else "성과 기록 없음"
			government_info.text += "\n%s: %s · %s" % [COUNCIL_OFFICES[role],entry.get("name","미임명"),rating]

# Modern campaigns share the same dated, historically sourced candidate
# inventory as central council; legacy and academy screens keep their roster.
func _government_personnel_candidates() -> Array:
	if campaign.staff_council_enabled and not playtest_session:
		return campaign.NationalStaff.candidates(campaign.side,campaign.current_date())
	return ROSTER.data["people"].filter(func(person):return not campaign.government.person_entry(person["en"],campaign.side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0).is_empty())

func _government_staff_roles() -> Array:
	return campaign.NationalStaff.ROLES.duplicate() if campaign.staff_council_enabled and not playtest_session else ["operations","logistics","intelligence","finance","diplomacy"]

func _government_eligible_roles(person:String) -> Array:
	if person.is_empty():return []
	return _government_staff_roles().filter(func(role):return campaign.NationalStaff.allowed(person,campaign.side,campaign.current_date(),role))

func _refresh_government_staff_actions() -> void:
	if not is_instance_valid(government_appoint_button):return
	var modern:bool=campaign.staff_council_enabled and not playtest_session
	government_person_info.visible=modern
	if not modern:
		government_appoint_button.disabled=false
		government_remove_button.disabled=false
		return
	var person:=str(_selected(person_choice,""))
	var role:=str(_selected(staff_role,""))
	var locked:bool=int(campaign.government.used.get("appointment",0))==campaign.turn or campaign.battle_active
	government_appoint_button.disabled=locked or role not in _government_eligible_roles(person) or campaign.government.appointments.get(role,"")==person or campaign.government._field_occupied(campaign,person)
	government_remove_button.disabled=locked or not campaign.government.appointments.has(role)
	government_person_info.disabled=person.is_empty()
	government_appoint_button.tooltip_text="현행 날짜의 보직 적격자만 임명할 수 있으며 중앙 발령은 턴당 1회입니다."

func _open_government_person_details() -> void:
	var key:=str(_selected(person_choice,""))
	var entry:Dictionary=campaign.government.person_entry(key,campaign.side,campaign.current_date()[0],campaign.current_date()[1])
	if entry.is_empty():return
	var roles:=_government_eligible_roles(key)
	var assigned:Array=campaign.government.appointments.keys().filter(func(role):return campaign.government.appointments[role]==key)
	var role:String=str(assigned[0] if not assigned.is_empty() else (roles[0] if not roles.is_empty() else ""))
	var civilian:bool=bool(entry.get("civilian",entry.get("expertise","") in ["finance","administration","diplomacy"]))
	var caption:String=COUNCIL_OFFICES.get(role,"보직 미임명")
	_meeting_person_details({"key":key,"name":entry.get("name",key),"civilian":civilian,"role_id":role},caption,get_window(),"인사로 돌아가기")

func _adviser_trust_label(score: int) -> String:
	return "신뢰 상승" if score>0 else ("신뢰 하락" if score<0 else "신뢰 보통")

func _review_incoming_civic() -> void:
	if playtest_session or not _action_allowed() or is_instance_valid(civic_review):
		return
	var offer: Dictionary = campaign.government.incoming_offer(campaign)
	if offer.is_empty():
		return
	var context:Dictionary=offer.get("staff_context",{})
	var context_line:=""
	if not context.is_empty():
		var person:Dictionary=campaign.NationalStaff.entry(str(context["person"]),str(offer["partner"]),campaign.current_date()[0],campaign.current_date()[1])
		context_line="\n교역 방침을 채택한 상대국의 외교 참모 "+str(person.get("name","대행"))+"가 제안을 검토했습니다."
	_open_civic_review("상대국 제안 · "+_nation_name(offer["partner"]),"%s\n비용 %d백만 · 집행 후 %d백만 · 예비금 %d백만\n취소 시 차감 없음" % ["평화 협정" if offer["kind"]=="peace" else "통상협정",offer["cost"],offer["balance"],offer["reserve"]]+context_line,
		func(): return campaign.government.answer_incoming(campaign,offer,true))
	if is_instance_valid(civic_review) and campaign.strategic_balance_enabled and offer["kind"]!="peace":
		civic_review.dialog_text+="\n잉여 물자 수출에 동의 · 상대 수요, 자금 및 자국 비축 기준 확인 후 월말 실물·대금 반영. 자동 구매 없음."
		var detail:Label=civic_review.get_meta("scroll_terms",null)
		if is_instance_valid(detail):detail.text=civic_review.dialog_text
		civic_review.get_label().hide()
	if is_instance_valid(civic_review):
		civic_review.get_cancel_button().text = "나중에"
		civic_review.get_ok_button().disabled = int(offer["balance"])<int(offer["reserve"]) or campaign.government.used.get("diplomacy",0)==campaign.turn
		var prompt := civic_review
		prompt.add_button("거절",true,"decline")
		var token = campaign
		prompt.custom_action.connect(func(action: StringName):
			if action!=&"decline":
				return
			civic_review=null
			prompt.hide()
			prompt.queue_free()
			if campaign==token and _action_allowed() and campaign.government.answer_incoming(campaign,offer,false):
				_finish_command(true,"외교 제안 거절"))

func _review_career_civic() -> void:
	if playtest_session or not _action_allowed() or is_instance_valid(civic_review):
		return
	var person := str(_selected(person_choice,""))
	if person.is_empty():
		_show_blocker("장기 인사","참모를 먼저 선택하세요.")
		return
	var months: int = campaign.government.service_months(campaign,person)
	var review := AcceptDialog.new()
	review.title = _personnel_display(person)+" · 장기 인사"
	review.get_ok_button().text = "닫기"
	add_child(review)
	var host := VBoxContainer.new()
	review.add_child(host)
	var body := _paper(host,Color("#243a42"),true)
	_label(body,"항구 책임자 근무 %d개월\n2·5개월 표창 · 참모교육 수료 후 2개월부터 전문화" % months)
	var choices := {"medal":"단계 표창 (보직 세입 +1백만/단계)","finance":"재정 전문화 (세입 +1백만)","civil":"행정 전문화 (민생 효과 +2)"}
	for kind: String in choices:
		var q: Dictionary = campaign.government.career_offer(campaign,person,kind)
		var button := _button(body,choices[kind]+(" · %d백만" % q["cost"] if not q.is_empty() else " · 조건 미충족"),func():
			review.hide()
			review.queue_free()
			_open_civic_review(choices[kind],"지급 %d백만 · 집행 후 %d백만\n취소 시 차감 없음" % [q["cost"],q["balance"]],
				func():return campaign.government.confirm_career(campaign,q)))
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled=q.is_empty()
	review.confirmed.connect(review.queue_free)
	review.canceled.connect(review.queue_free)
	review.popup_centered(Vector2i(mini(int(get_viewport_rect().size.x)-24,390),0))

func _regular_personnel_slots() -> Dictionary:
	var labels := {}
	for fleet: Dictionary in campaign.naval.fleets:
		if fleet["side"]==campaign.side and not fleet["ships"].is_empty():
			var id: int = int(fleet["id"])
			labels["fleet:%d:admiral" % id] = "제%d함대 · 제독" % id
			labels["fleet:%d:deputy" % id] = "제%d함대 · 부관" % id
	for port: Dictionary in campaign.ports:
		if port["owner"]==campaign.side:
			labels["port:%d:administrator" % int(port["id"])] = "%s · 항구 책임자" % str(port["name"])
	return labels

func _personnel_display(person: String) -> String:
	return str(campaign.government.person_entry(person,campaign.side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0).get("name",person))

func _education_status() -> String:
	var course: Dictionary = campaign.government.education
	if course.is_empty():
		return "교육 대기 · 수료 %d명" % campaign.government.graduates.size()
	return "%s 교육 중 · %d턴 남음" % [_personnel_display(course["person"]),int(course["ready"])-campaign.turn]

func _add_council_personnel_controls(parent: VBoxContainer, preferred_role: String = "") -> void:
	var card := _paper(parent,Color("#263a49"),true)
	card.name = "CouncilPersonnel"
	_display_heading(_label(card,"중앙 참모 7인" if campaign.staff_council_enabled else "재정·외교·내정·조선 참모"),16)
	_label(card,"건의 결과가 다음 회의의 판단에 남습니다. 발령은 무료이며 중앙 참모 발령은 턴당 1회입니다.")
	var office := _roomy_option(card,"보직 선택")
	office.name="CouncilPersonnelOffice"
	var who := _roomy_option(card,"인물 선택")
	who.name="CouncilPersonnelCandidate"
	var note := _label(card)
	var apply := _button(card,"발령 확정",func(): pass)
	var token = campaign
	var stamp: int = campaign.turn
	for role in (["finance","diplomacy","administration","shipyard","operations","logistics","intelligence"] if campaign.staff_council_enabled else ["finance","diplomacy","administration","shipyard"]):
		_item(office,COUNCIL_OFFICES[role],role)
	office.select(0)
	if not preferred_role.is_empty():_select_value(office,preferred_role)
	var refresh := func():
		var role := str(_selected(office,"finance"))
		var assigned: String = campaign.government.appointments.get(role,"")
		_clear_option(who)
		_item(who,"공석으로 두기","")
		var roster := []
		for entry in campaign.NationalStaff.candidates(campaign.side,campaign.current_date()):
			var key := str(entry["en"])
			if not campaign.NationalStaff.allowed(key,campaign.side,campaign.current_date(),role) or campaign.government._field_occupied(campaign,key):
				continue
			if key!=assigned and key in campaign.government.appointments.values():
				continue
			roster.append({"key":key,"quality":_council_quality(role,entry)})
		roster.sort_custom(func(a,b): return a["key"]<b["key"] if a["quality"]==b["quality"] else a["quality"]>b["quality"])
		for entry in roster:
			_item(who,"%s · 적성 %d" % [_personnel_display(entry["key"]),entry["quality"]],entry["key"])
		_select_value(who,assigned)
		var locked: bool = campaign.government.used.get("appointment",0)==campaign.turn
		apply.disabled = true
		note.text = "이번 턴 중앙 참모 발령 완료" if locked else "현임: "+("공석" if assigned.is_empty() else _personnel_display(assigned))
	office.item_selected.connect(func(_index):refresh.call())
	who.item_selected.connect(func(_index):
		var role := str(_selected(office,"finance"))
		apply.disabled = campaign.government.used.get("appointment",0)==campaign.turn or str(_selected(who,""))==str(campaign.government.appointments.get(role,"")))
	apply.pressed.connect(func():
		if campaign!=token or campaign.turn!=stamp or not _action_allowed():
			return
		var ok: bool = campaign.government.assign(campaign,str(_selected(who,"")),str(_selected(office,"")))
		refresh.call()
		if ok:
			_finish_command(true,"중앙 참모 발령")
		else:
			note.text = "발령 불가 · 보직과 이번 턴 발령 여부를 확인하세요.")
	refresh.call()

func _open_regular_personnel(preferred_role: String = "") -> void:
	if playtest_session or not _action_allowed() or is_instance_valid(regular_personnel_dialog):
		return
	var dialog := AcceptDialog.new()
	regular_personnel_dialog = dialog
	dialog.title = "함대·항구 인사와 참모교육"
	dialog.ok_button_text = "닫기"
	dialog.add_theme_stylebox_override("panel",_command_style(Color("#162e38"),Color("#88998e")))
	var parent: Node = advisor_dialog if advisor_dialog.visible else self
	parent.add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	var frame := VBoxContainer.new()
	dialog.add_child(frame)
	var scroll := CouncilTouchScroll.new()
	_configure_meeting_scroll(scroll)
	frame.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	_meeting_scroll_buttons(frame,scroll)
	_add_council_personnel_controls(body,preferred_role)
	var posting := _paper(body,Color("#263a49"),true)
	_display_heading(_label(posting,"보직 임명"),16)
	_label(posting,"제독·부관은 해당 함대 안건에서 보고합니다. 항구 책임자는 월말 세입을 1백만, 교육 수료자는 2백만 늘립니다.")
	var area := _add_port_region_filter(posting,"함대·주요 항구 보직")
	area.name = "FieldRegion"
	var seats := _roomy_option(posting,"보직 선택")
	seats.name = "FieldSeat"
	var candidates := _roomy_option(posting,"인물 선택")
	candidates.name = "FieldCandidate"
	var save_post := _button(posting,"발령 확정",func(): pass)
	save_post.name = "FieldConfirm"
	var post_note := _label(posting)
	var shortlist := VBoxContainer.new()
	shortlist.name = "FieldShortlist"
	posting.add_child(shortlist)
	var academy := _paper(body,Color("#263a49"),true)
	_display_heading(_label(academy,"참모교육"),16)
	_label(academy,"교육비 30백만 · 2턴 소요 · 동시 교육 1명. 수료 시 기존 본부 참모 보너스에 +1(상한 8), 항구 책임자 세입에 +1백만이 적용됩니다.")
	var education_choices := _roomy_option(academy,"교육 대상 선택")
	education_choices.name = "EducationCandidate"
	var enroll := _button(academy,"교육 시작 · 30백만",func(): pass)
	enroll.name = "EducationConfirm"
	var study := _label(academy)
	study.name = "EducationStatus"
	var reply := _label(body)
	var token = campaign
	var opened_turn: int = campaign.turn
	var eligible: Array[String] = []
	for person: Dictionary in ROSTER.data["people"]:
		var key: String = person["en"]
		if person["side"]==campaign.side and not campaign.government.person_entry(key,campaign.side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0).is_empty():
			eligible.append(key)
	var refresh := func():
		var slot: String = str(_selected(seats,""))
		var previous: String = str(_selected(candidates,""))
		var trainee: String = str(_selected(education_choices,""))
		_clear_option(seats)
		var labels := _regular_personnel_slots()
		var focus := _management_port_focus()
		var region := int(_selected(area,-1))
		var ordered: Array = labels.keys()
		ordered.sort_custom(func(a: String,b: String) -> bool:
			var vacant_a: bool = campaign.government.field_person(campaign,a).is_empty()
			var vacant_b: bool = campaign.government.field_person(campaign,b).is_empty()
			return vacant_a and not vacant_b if vacant_a!=vacant_b else a<b)
		for place: String in ordered:
			var is_port := place.begins_with("port:")
			if is_port:
				var id := int(place.get_slice(":",1))
				if (region<0 and not focus.has(id)) or (region>=0 and int(campaign.ports[id]["region"])!=region):
					continue
			elif region>=0:
				continue
			var assigned: String = campaign.government.field_person(campaign,place)
			_item(seats,"%s · %s" % [labels[place], "공석" if assigned.is_empty() else _personnel_display(assigned)],place)
		if not _select_value(seats,slot) and seats.item_count>0:
			seats.select(0)
		slot = str(_selected(seats,""))
		var person_now: String = campaign.government.field_person(campaign,slot)
		_clear_option(candidates)
		_item(candidates,"공석으로 두기","")
		_clear_option(education_choices)
		for child in shortlist.get_children():
			shortlist.remove_child(child)
			child.queue_free()
		var options: Array[Dictionary] = []
		var field_role: String = campaign.government.field_role(campaign,slot)
		for key: String in eligible:
			var trained: bool = campaign.government.graduates.has(key)
			if campaign.government.field_candidate(campaign,slot,key) and (key==person_now or (not campaign.government._field_occupied(campaign,key) and not key in campaign.government.appointments.values())):
				_item(candidates,_personnel_display(key)+(" · 교육 수료" if trained else ""),key)
			if not trained:
				_item(education_choices,_personnel_display(key),key)
			if key==person_now or not campaign.government.field_candidate(campaign,slot,key):
				continue
			var info: Dictionary = campaign.government.person_entry(key,campaign.side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0)
			var expertise := str(info.get("expertise",""))
			var fits := expertise in (["administration","finance"] if field_role=="administrator" else ["operations","logistics"])
			var occupied: bool = campaign.government._field_occupied(campaign,key) or key in campaign.government.appointments.values()
			options.append({"key":key,"fits":fits,"trained":trained,"occupied":occupied,"score":(4 if fits else 0)+(1 if trained else 0)-(10 if occupied else 0)})
		options.sort_custom(func(a: Dictionary,b: Dictionary) -> bool: return int(a["score"])>int(b["score"]) if a["score"]!=b["score"] else str(a["key"])<str(b["key"]))
		if not slot.is_empty():
			_label(shortlist,"후보 비교 · 선택만으로는 발령하지 않습니다.")
		for row: Dictionary in options.slice(0,3):
			var key: String = row["key"]
			var fit := "전문 분야 일치" if row["fits"] else "임명 가능"
			var effect := ("월 세입 +2백만" if row["trained"] else "월 세입 +1백만") if field_role=="administrator" else "해당 함대 안건 보고"
			var availability := "다른 보직 재임 중" if row["occupied"] else "겸직 없음"
			var pick := _button(shortlist,"%s · %s
%s · %s" % [_personnel_display(key),fit,effect,availability],func(): _select_value(candidates,key))
			pick.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			pick.disabled = bool(row["occupied"])
		_select_value(candidates,previous if not previous.is_empty() else person_now)
		_select_value(education_choices,trainee)
		var locked: bool = int(campaign.government.posting_turns.get(slot,0))==campaign.turn
		save_post.disabled = slot.is_empty() or locked
		post_note.text = "이번 턴 발령 완료 · 다음 턴에 변경할 수 있습니다." if locked else "중복 보직 불가 · 보직마다 턴당 한 번 발령"
		study.text = _education_status()
		enroll.disabled = education_choices.item_count==0 or not campaign.government.education.is_empty() or campaign.economy.gold<campaign.government.EDUCATION_COST
	seats.item_selected.connect(func(_index):
		_unselect_option(candidates)
		refresh.call())
	area.item_selected.connect(func(_index: int):
		_unselect_option(seats)
		_unselect_option(candidates)
		refresh.call())
	save_post.pressed.connect(func():
		if campaign!=token or campaign.turn!=opened_turn or not _action_allowed():
			return
		var ok: bool = campaign.government.post_field(campaign,str(_selected(seats,"")),str(_selected(candidates,"")))
		if ok:
			_finish_command(true,"보직 발령")
		reply.text = "보직 발령 완료" if ok else "발령 불가 · 현재 보직과 대상 선택을 확인하세요."
		refresh.call())
	enroll.pressed.connect(func():
		if campaign!=token or campaign.turn!=opened_turn or not _action_allowed():
			return
		var ok: bool = campaign.government.begin_education(campaign,str(_selected(education_choices,"")))
		if ok:
			_finish_command(true,"참모교육 등록")
		reply.text = "참모교육 등록 완료 · 교육비 30백만 차감" if ok else "등록 불가 · 교육 자리와 자금을 확인하세요."
		refresh.call())
	refresh.call()
	_enable_setup_touch_scroll(body,false)
	dialog.popup_centered(_personnel_window_size())

func _personnel_window_size() -> Vector2i:
	var area := get_viewport_rect().size
	return Vector2i(int(minf(650,area.x-16)),int(minf(620,area.y-54)))

func _resize_regular_personnel() -> void:
	if is_instance_valid(regular_personnel_dialog) and regular_personnel_dialog.visible:
		regular_personnel_dialog.size = _personnel_window_size()
		regular_personnel_dialog.move_to_center()

func _appoint(remove: bool) -> void:
	if _action_allowed():
		var person := "" if remove else str(_selected(person_choice,""))
		var role := str(_selected(staff_role,""))
		var ok: bool = strategy_trial.post(campaign,role,person) if playtest_session else campaign.government.assign(campaign,person,role)
		_finish_command(ok,"참모 해임" if remove else "참모 임명")

func _alliance_reason(q:Dictionary) -> String:
	return str({"accepted":"상대국 수락 조건 충족","third_conflict":"제3국 기존 동맹·교전 관계 충돌","historical_adversary":"역사 개시 시점의 적대 관계","treaty_required":"현재 유효 통상협정 필요","insufficient_interest":"공동 이해관계·협력 실적 부족"}.get(q.get("reason",""),"협상 조건을 다시 확인하세요."))

func _alliance_names(peers:Array) -> String:
	var names:=PackedStringArray()
	for peer:String in peers:names.append(_nation_name(peer))
	return ", ".join(names) if not names.is_empty() else "없음"

func _alliance_terms(q:Dictionary) -> String:
	var outcome:String="수락 시 지급 %d백만 · 집행 후 자금 %d백만" % [q["cost"],q["balance"]] if q["accepted"] else "거절 기록 · 자금 차감 없음 · 이번 턴 외교 기회 사용"
	return "%s · %s\n상대 수락 조건 %d / 현재 평가 %d · %s\n실제 통상협정 %s · 최근 교역 실적 %s\n공동 교전 상대국 %s / 공유 동맹국 %s\n이해관계 충돌 %s\n외교 참모: %s. 재정 참모: 예비금 %d백만. 관계와 조건을 다시 확인한 뒤 확정합니다." % [_nation_name(q["peer"]),_alliance_reason(q),q["minimum"],q["response"],outcome,"유효" if q["treaty"] else "없음",_tonnes(q["delivered"]),_alliance_names(q["common"]),_alliance_names(q["shared"]),_alliance_names(q["conflict"]),_alliance_reason(q),q["reserve"]]

func _review_shared_alliance(peer:String,from_council:bool) -> void:
	if not _action_allowed():return
	var q:Dictionary=campaign.government.alliance_quote(campaign,peer)
	if q.has("error"):
		_show_blocker("동맹 협상",q["error"]);return
	var stamp:int=campaign.turn
	var game_id:int=campaign.get_instance_id()
	var title:String="동맹 제안" if q["accepted"] else "동맹 거절 기록"
	_open_civic_review(title,_alliance_terms(q),func():
		if campaign.get_instance_id()!=game_id or campaign.turn!=stamp:return false
		if from_council:
			if not advisor_dialog.visible or advisor_category!="foreign" or foreign_council_partner!=peer:return false
		elif str(_selected(partner_choice,""))!=peer or str(_selected(command_choice,""))!="ally":return false
		if not campaign.government.confirm_alliance(campaign,q):return false
		if from_council:advisor_result="명령 집행 완료 · "+title
		return true,advisor_dialog if from_council else null)

func _open_alliance_followup(peer:String,stamp:int,game_id:int) -> void:
	if not advisor_dialog.visible or not advisor_terms.is_empty() or campaign.turn!=stamp or campaign.get_instance_id()!=game_id or not campaign.foreign_council_enabled() or not campaign.participants.has(peer):return
	foreign_council_partner=peer
	_choose_advisor_category("foreign")

func _refresh_government_command_quote() -> void:
	if not is_instance_valid(government_command_quote) or campaign.side.is_empty():
		return
	var peer := str(_selected(partner_choice,""))
	var command := str(_selected(command_choice,""))
	if peer.is_empty() or not campaign.participants.has(peer) or peer==campaign.side:
		government_command_quote.text = "상대국을 선택하면 비용과 현재 조건을 표시합니다."
		return
	var quote: Dictionary = {}
	var label := _nation_name(peer)+" · "+str(REL.get(campaign.diplomacy.relation(campaign.side,peer),"미확인"))
	if command=="treaty":
		quote = campaign.government.treaty_quote(campaign,peer)
		var blocker := str(quote["blocker"])
		government_command_quote.text = label+" · 통상협정 1회 %d백만" % quote["cost"]
		government_command_quote.text += "\n"+("확정 후 잔액 %d백만 · 설정 예비금 %d백만 (월말 거래는 별도)" % [quote["balance"],quote["reserve"]] if blocker.is_empty() else "현재 불가 · "+str(ACTION_BLOCKERS.get(blocker,"현재 조건을 확인하세요.")))
		return
	if command=="ally" and not playtest_session and campaign.staff_council_enabled:
		quote = campaign.government.alliance_quote(campaign,peer)
		government_command_quote.text = label+" · "+(str(quote["error"]) if quote.has("error") else ("수락 시 %d백만 · 확인 전 차감 없음" % quote["cost"] if quote.get("accepted",false) else "상대 거절 예상 · 자금 차감 없음"))
		return
	if not playtest_session and (command=="extend" or (command=="peace" and campaign.diplomacy.relation(campaign.side,peer) in ["truce","war"])):
		quote = campaign.government.settlement_quote(campaign,peer,command)
		government_command_quote.text = label+" · "+(str(quote["error"]) if quote.has("error") else "협상 지급 %d백만 · 확정 후 잔액 %d백만" % [quote["cost"],quote["balance"]])
		return
	var charges := {"recon":25,"counterintelligence":25,"break_alliance":80,"provoke":100,"coup":120,"war":0,"peace":40,"ally":40,"truce":40,"extend":45,"neutral":40}
	if charges.has(command):
		government_command_quote.text = label+" · 집행 시 기본 비용 %d백만 · 선택과 현재 조건 충족 필요" % charges[command]
	else:
		government_command_quote.text = label+" · 명령을 선택하세요."

func _government_command() -> void:
	if not _action_allowed():
		return
	var command: String = str(_selected(command_choice,""))
	var partner: String = str(_selected(partner_choice,""))
	var other := str(_selected(intel_other,""))
	if command=="ally" and not playtest_session and campaign.staff_council_enabled:
		_review_shared_alliance(partner,false);return
	if command == "treaty":
		var reason: String = campaign.government.treaty_blocker(campaign,partner)
		if not reason.is_empty():
			_finish_command(false,"통상협정",reason)
			return
		if not playtest_session or campaign.strategic_balance_enabled:
			var quote: Dictionary = campaign.government.treaty_quote(campaign,partner)
			var terms:String="%s · 일회 협정비 %d백만\n집행 후 잔액 %d백만 · 설정 예비금 %d백만\n취소 시 차감 없음. 개별 교역은 별도." % [_nation_name(partner),quote["cost"],quote["balance"],quote["reserve"]]
			if campaign.strategic_balance_enabled: terms += "\n"+"\n".join(_treaty_preview_lines(partner))
			_open_civic_review("통상협정",terms,func():return str(_selected(partner_choice,""))==partner and str(_selected(command_choice,""))=="treaty" and campaign.government.confirm_treaty(campaign,quote))
			return
	if not playtest_session and (command=="extend" or (command=="peace" and campaign.diplomacy.relation(campaign.side,partner) in ["truce","war"])):
		var quote: Dictionary = campaign.government.settlement_quote(campaign,partner,command)
		if quote.has("error"):
			_show_blocker("휴전·평화 협상",quote["error"])
			return
		var title := "휴전 6턴 갱신" if command=="extend" else "평화 협정"
		_open_civic_review(title,"%s · 상대 동의\n수락 기준 %d / 현재 %d · 기존 휴전 %d턴 남음\n지급 %d백만 · 집행 후 자금 %d백만\n예비금 %d백만 · 취소 시 차감 없음" % [_nation_name(partner),quote["minimum"],quote["response"],quote["remaining"],quote["cost"],quote["balance"],quote["reserve"]],
			func(): return str(_selected(partner_choice,""))==partner and str(_selected(command_choice,""))==command and campaign.government.confirm_settlement(campaign,quote))
		return
	if playtest_session and not command in ["recon","counterintelligence"]:
		if partner.is_empty() or partner==campaign.side:
			return
		var topic: String = command_choice.get_item_text(command_choice.selected)
		if command=="treaty": topic += " · 협정비 30백만"
		_request_headquarters(topic+" · "+_nation_name(partner),"war" if command in ["war","provoke"] else "diplomacy",-1,_apply_government.bind(command,partner,other))
		return
	_apply_government(command,partner,other)

func _apply_government(command: String, partner: String, other: String) -> void:
	var prior := _enemy_roster()
	var ok: bool
	var reason := ""
	if command == "treaty":
		reason = campaign.government.treaty_blocker(campaign,partner)
		ok = reason.is_empty() and campaign.government.treaty(campaign,partner)
	elif command in ["recon","counterintelligence","break_alliance","provoke","coup"]:
		ok = campaign.government.intelligence_operation(campaign,partner,command,other)
	else:
		ok = campaign.government.negotiate(campaign,partner,command)
	if ok and playtest_session:
		_detect_emergency(prior,-1)
	_finish_command(ok,"통상협정" if command=="treaty" else "외교·정보 작전",reason)
	if ok and playtest_session and not headquarters_emergency.is_empty():
		_open_headquarters.call_deferred(false)

func _promote() -> void:
	if _action_allowed():
		var person := str(_selected(person_choice,""))
		var ok: bool = strategy_trial.reward(campaign,person,true,int(trial_merits.get(person,0))) if playtest_session else campaign.government.promote(campaign,person)
		_finish_command(ok,"승진")

func _open_recovery_review() -> void:
	if not _action_allowed():
		return
	var id := int(_selected(fleet_choice,-1))
	if id<0:
		for fleet: Dictionary in campaign.naval.fleets:
			if fleet["side"]==campaign.side and int(campaign.naval.crew_summary(fleet)["count"])>0:
				id=int(fleet["id"])
				break
	if id<0:
		return
	var dialog := AcceptDialog.new()
	dialog.title = "제%d함대 · 경로와 재편 검토" % id
	dialog.get_ok_button().text = "닫기"
	var host := VBoxContainer.new()
	dialog.add_child(host)
	var wrap := _paper(host,Color("#234048"),true)
	var scroll := CouncilTouchScroll.new()
	_configure_meeting_scroll(scroll)
	scroll.custom_minimum_size.y = minf(get_viewport_rect().size.y*0.60,480)
	wrap.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	var draw := func(plan: Dictionary,refit: bool):
		var encoded: PackedStringArray = []
		for marker: int in plan["path"]:
			encoded.append(_port_name(marker))
		var note: String = _port_name(plan["port"])+" · "+Hull.caption(plan["ship"]) if refit else ("자국 거점" if plan["own"] else "경로 후보")
		if not encoded.is_empty():
			note += "\n"+" → ".join(encoded)+" · %d단계" % encoded.size()
		var reasons := {"used":"이번 턴 행동 완료","supply":"보급 부족","oil":"석유 부족","defender":"점령 조건 미충족","strength":"점령 조건 미충족","relation":"관계 변경","range":"경로 변경"}
		if plan["reason"]!="":
			note += " · "+reasons.get(plan["reason"],"준비 필요")
		var b := _button(content,note,func():
			var rows := Recovery.refit(campaign,id) if refit else Recovery.routes(campaign,id)
			if not _action_allowed() or not rows.has(plan) or plan["reason"]!="":
				_show_blocker("계획 검토","조건이 바뀌었습니다. 다시 확인하세요.")
				return
			dialog.hide()
			dialog.queue_free()
			_close_council()
			var donor := int(plan.get("donor",-1)) if plan["first"]<0 else -1
			if not _select_value(fleet_choice,donor if donor>=0 else id):
				return
			_fleet_details()
			_open_tab(0)
			if donor>=0:
				_select_value(transfer_choice,id)
				_select_value(ship_choice,plan["ship"])
				_refresh_ship_art()
				action_feedback.text = "전속 대상을 선택했습니다. 실제 실행은 전속 버튼으로 결정하세요."
			else:
				_select_value(destination_choice,plan["first"])
				action_feedback.text = "첫 목적지만 선택했습니다. 명령은 집행되지 않았습니다.")
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.disabled = plan["reason"]!=""
	_label(content,"본거지 탈환 경로 · 자국·동맹 거점 기준")
	var routes := Recovery.routes(campaign,id)
	if routes.is_empty():
		_label(content,"현재 표시할 본거지 탈환 경로가 없습니다.")
	for row in routes.slice(0,3):
		draw.call(row,false)
	_label(content,"함대 재편 · 전속·건조 후보")
	var refits := Recovery.refit(campaign,id)
	var queue := Recovery.queue_notes(campaign,id)
	if refits.is_empty() and queue.is_empty():
		_label(content,"현재 연결된 자국 항구에 합류 후보가 없습니다.")
	for row in refits.slice(0,3):
		draw.call(row,true)
	for row: Dictionary in queue.slice(0,3):
		_label(content,"%s · %s · %d턴 완공 예정" % [_port_name(row["port"]),Hull.caption(row["key"]),row["ready"]])
	_enable_setup_touch_scroll(content,false)
	_compact_meeting_layout(dialog,get_window().size.x<=500)
	var parent: Node = advisor_dialog if advisor_dialog.visible else self
	parent.add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(mini(int(get_viewport_rect().size.x)-24,470),0))

func _clear_blocked_capture() -> void:
	blocked_capture.clear()
	if blocked_capture_review != null:
		blocked_capture_review.hide()
	if battle_choice_note != null:
		battle_choice_note.hide()

func _explain_capture_blocker(attacker: int, port: int) -> void:
	var reason: String = campaign.combat.capture_blocker(attacker,port,campaign.side,campaign.turn,campaign.ports,campaign.naval,campaign.diplomacy,campaign.economy)
	var caption: String = {"defender":"방어 함대가 남아 있습니다.",
		"strength":"요새에 비해 함대 전력이 부족합니다. 정비하거나 다른 함대를 검토하세요.",
		"supply":"보급률 25% 이상이 필요합니다. 함대를 먼저 보급하세요.",
		"oil":"석유 300톤이 필요합니다.", "used":"이 함대는 이번 턴에 이미 행동했습니다.",
		"relation":"현재 외교 관계로는 점령할 수 없습니다.", "range":"현재 위치에서 인접한 항구가 아닙니다."}.get(reason,"작전 가능한 함대와 목적지 항구를 확인하세요.")
	_show_blocker("점령",caption)
	if playtest_session and reason=="defender" and active_game_page==0:
		blocked_capture = {"turn":campaign.turn,"side":campaign.side,"attacker":attacker,"port":port}
		blocked_capture_review.text = "%s 방어 함대 검토" % _port_name(port)
		blocked_capture_review.show()

func _open_blocked_capture_review() -> void:
	var choice := blocked_capture.duplicate()
	if not playtest_session or not _action_allowed() or active_game_page!=0 or choice.get("turn",-1)!=campaign.turn or choice.get("side","")!=campaign.side:
		_clear_blocked_capture()
		return
	var id: int = choice["attacker"]
	var port: int = choice["port"]
	if _selected(fleet_choice,-1)!=id or _selected(destination_choice,-1)!=port:
		_clear_blocked_capture()
		return
	var blocker: String = campaign.combat.capture_blocker(id,port,campaign.side,campaign.turn,campaign.ports,campaign.naval,campaign.diplomacy,campaign.economy)
	if blocker!="defender":
		_clear_blocked_capture()
		action_feedback.text = "상황이 바뀌었습니다. 현재 함대와 목적지를 다시 확인하세요."
		return
	var enemy := -1
	var multiple := false
	for fleet: Dictionary in campaign.naval.fleets:
		if int(fleet["port"])!=port or campaign.diplomacy.relation(campaign.side,fleet["side"])!="war" or campaign.combat.strength(fleet,campaign.naval.ships)<=0:
			continue
		if enemy<0:
			enemy = fleet["id"]
		else:
			multiple = true
			break
	if enemy<0:
		action_feedback.text = "이 항구에서 교전 가능한 방어 함대를 찾지 못했습니다. 현재 외교 관계를 확인하세요."
		_clear_blocked_capture()
		return
	# Multiple defenders require a player choice, not an arbitrary preselection.
	_unselect_option(enemy_choice)
	if not multiple and not _select_value(enemy_choice,enemy):
		_clear_blocked_capture()
		action_feedback.text = "상대 함대가 바뀌었습니다. 전투 메뉴에서 다시 확인하세요."
		return
	_open_tab(3)
	action_feedback.text = "%s · 교전 검토" % _port_name(port)
	var prompt := "방어 함대가 여럿입니다. 교전할 상대를 직접 고르세요. " if multiple else ""
	battle_choice_note.text = prompt + "직접전투: 방침과 함정을 직접 지휘. 자동전투: 즉시 판정. 둘 다 석유 200톤, 상부 승인 필요. 전투가 끝나도 항구는 별도 점령해야 합니다."
	battle_choice_note.show()

func _build_battle_tab(panel: VBoxContainer) -> void:
	var readiness := _game_section(panel,"전투 준비","아군 함대를 확인하고 교전할 상대를 직접 선택하세요.")
	battle_preparation = readiness
	battle_review_notice=_label(readiness)
	battle_review_notice.name="BattleReviewPort"
	battle_review_notice.hide()
	battle_review_clear=_button(readiness,"모든 인접 상대 보기",_leave_targeted_battle_review)
	battle_review_clear.name="BattleReviewClear"
	battle_review_clear.custom_minimum_size.y=44
	battle_review_clear.hide()
	battle_fleet_choice = _roomy_option(readiness,"아군 함대")
	battle_fleet_choice.name = "BattleFriendlyFleet"
	battle_fleet_choice.item_selected.connect(_select_battle_fleet)
	enemy_choice = _roomy_option(readiness,"상대 함대")
	enemy_choice.item_selected.connect(func(_index: int): _refresh_battle_readiness())
	var row := _row(readiness)
	posture_choice = _option(row,"첫 라운드 방침")
	for posture in ["balanced","scan","rush","guard"]:
		_item(posture_choice,{"balanced":"균형","scan":"탐색: 사거리 +2 / 행동 -1","rush":"공격: 행동 +1 / 사거리 -1","guard":"방어: 첫 피해 -25 / 행동 -1"}[posture],posture)
	var appoint := VBoxContainer.new()
	readiness.add_child(appoint)
	_label(appoint,"자동전투 방침 · 현재 함대 내구도 기준")
	delegation_order = _option(appoint,"자동전투 방침")
	_item(delegation_order,"전력 보존 · 손실 한도 10%",10)
	_item(delegation_order,"적 함대 압박 · 손실 한도 25%",25)
	delegation_order.select(0)
	_label(appoint,"한도 초과 시 포격 없이 철수. 석유 200톤·보급 5%p·함대 행동 사용.")
	appoint.hide()
	battle_readiness_notice = _label(readiness)
	battle_readiness_notice.name = "BattleReadinessNotice"
	battle_readiness_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var choices := _row(readiness)
	battle_direct_button = _button(choices,"직접전투",_start_battle)
	battle_auto_button = _button(choices,"자동전투",_auto_battle)
	battle_choice_note = _label(readiness)
	battle_choice_note.hide()
	battle_result = _label(readiness)
	battle_result.name="BattleOutcomeSummary"
	battle_result.hide()
	battle_map_result_button=_button(readiness,"교전 결과를 지도에서 보기",_open_battle_result_map)
	battle_map_result_button.name="BattleResultMap"
	battle_map_result_button.hide()
	battle_log_result_button = _button(readiness,"지난 직접전투 기록 보기",_toggle_battle_log)
	battle_log_result_button.name = "BattleLogResult"
	battle_log_result_button.hide()
	battle_panel = VBoxContainer.new()
	panel.add_child(battle_panel)
	battle_status = _label(battle_panel)
	battle_target_note = _label(battle_panel)
	battle_target_note.name = "TacticalTargetSummary"
	battle_fire_button = _button(battle_panel,"사격 · 행동력 1",_fire_at_battle_target)
	battle_fire_button.name = "ConfirmTacticalFire"
	emergency_repair_button = _button(battle_panel,"응급 수리 · 부품 200톤",func():
		if campaign.emergency_repair(selected_unit):
			_refresh_resource_strip(resource_values)
			_refresh_resource_strip(council_resource_values)
			_paint_battle())
	emergency_repair_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_board_scroll = ScrollContainer.new()
	battle_board_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	battle_board_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	battle_panel.add_child(battle_board_scroll)
	var middle := CenterContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_board_scroll.add_child(middle)
	battle_grid = GridContainer.new()
	battle_grid.columns = 12
	battle_grid.add_theme_constant_override("h_separation",2)
	battle_grid.add_theme_constant_override("v_separation",2)
	middle.add_child(battle_grid)
	row = _row(battle_panel)
	_button(row,"페이즈 종료",_end_phase)
	_button(row,"후퇴",_complete_tactical_battle.bind(true))
	battle_log_toggle = _button(battle_panel,"전투 기록 펼치기",_toggle_battle_log)
	battle_log_toggle.name = "BattleLogToggle"
	battle_panel.hide()

func _build_battle_history_window() -> void:
	battle_log_dialog = AcceptDialog.new()
	battle_log_dialog.name = "BattleHistoryDialog"
	battle_log_dialog.title = "직접전투 기록"
	battle_log_dialog.get_ok_button().hide()
	battle_log_dialog.confirmed.connect(_close_battle_log)
	battle_log_dialog.canceled.connect(_close_battle_log)
	add_child(battle_log_dialog)
	var frame := VBoxContainer.new()
	frame.add_theme_constant_override("separation",6)
	battle_log_dialog.add_child(frame)
	battle_log_summary = _label(frame)
	battle_log_summary.add_theme_font_size_override("font_size",14)
	battle_log_scroll = CouncilTouchScroll.new()
	battle_log_scroll.name = "BattleHistoryScroll"
	_configure_meeting_scroll(battle_log_scroll)
	frame.add_child(battle_log_scroll)
	battle_log = _label(battle_log_scroll)
	battle_log.name = "BattleLog"
	battle_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_log.add_theme_font_size_override("font_size",15)
	battle_log.hide()
	battle_log_close_button = _button(frame,"닫기",_close_battle_log)
	battle_log_close_button.name = "BattleHistoryClose"
	battle_log_close_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	battle_log_close_button.custom_minimum_size = Vector2(112,44)
	get_viewport().size_changed.connect(_fit_battle_history_window,CONNECT_DEFERRED)

func _battle_history_extent() -> Vector2i:
	var area: Vector2 = get_viewport_rect().size
	return Vector2i(int(minf(600,area.x-28)),int(minf(470,area.y-50))).max(Vector2i(1,1))

func _fit_battle_history_body(extent: Vector2i) -> void:
	battle_log_scroll.custom_minimum_size = Vector2i(maxi(1,extent.x-16),maxi(1,extent.y-115))

func _fit_battle_history_window() -> void:
	if not is_instance_valid(battle_log_dialog) or not battle_log_dialog.visible:
		return
	var extent := _battle_history_extent()
	_fit_battle_history_body(extent)
	battle_log_dialog.size = extent
	battle_log_dialog.move_to_center()

func _toggle_battle_log() -> void:
	if battle_log_dialog!=null and battle_log_dialog.visible:
		_close_battle_log()
		return
	if not campaign.battle_active and (battle_log_campaign!=campaign.get_instance_id() or not battle_log_result_button.is_visible_in_tree()):
		return
	if battle_log_dialog==null:
		_build_battle_history_window()
	var extent := _battle_history_extent()
	_fit_battle_history_body(extent)
	_update_battle_history_text()
	battle_log.show()
	battle_log_dialog.popup_centered(extent)
	_fit_battle_history_window.call_deferred()
	battle_log_scroll.set_deferred("scroll_vertical",0)
	_refresh_battle_log_caption()

func _close_battle_log() -> void:
	if battle_log_dialog==null:
		return
	battle_log.hide()
	battle_log_dialog.hide()
	_refresh_battle_log_caption()

func _update_battle_history_text() -> void:
	var lines := PackedStringArray()
	for event: Dictionary in campaign.tactical.history_events:
		var line := _battle_event_line(event)
		if not line.is_empty():
			lines.append(line)
	var omitted: int = campaign.tactical.history_omitted
	battle_log_summary.text = "첫 기록부터 보기 · %d건" % lines.size()
	if omitted>0:
		battle_log_summary.text += " · 앞선 %d건 생략" % omitted
	battle_log.text = "\n".join(lines) if not lines.is_empty() else "아직 전투 기록이 없습니다."

func _refresh_battle_log_caption() -> void:
	battle_log_toggle.text = "전투 기록 접기" if battle_log_dialog!=null and battle_log_dialog.visible else "전투 기록 펼치기 · %d건" % campaign.tactical.history_events.size()

func _battle_event_line(event: Dictionary) -> String:
	var who := "아군" if event["side"] == campaign.side else "적군"
	var heading := "%d라운드 · %s" % [int(event["round"]),who]
	match event["type"]:
		"fire":
			return "%s %s → %s · 피해 %d · 잔여 %d" % [heading,Hull.caption(event["actor"]),Hull.caption(event["target"]),event["damage"],event["hp"]]
		"move":
			return "%s %s 이동" % [heading,Hull.caption(event["actor"])]
		"hold":
			return "%s · 유효한 이동·사격 없음" % heading
	return ""

func _battle_blocker(a: int, b: int) -> String:
	return campaign.combat.battle_blocker(a,b,campaign.side,campaign.turn,campaign.naval,campaign.diplomacy,campaign.economy)

func _start_battle() -> void:
	if not _action_allowed():
		return
	var a: int = int(_selected(fleet_choice,-1))
	var b: int = int(_selected(enemy_choice,-1))
	var posture := str(_selected(posture_choice,"balanced"))
	var reason := _battle_blocker(a,b)
	if not reason.is_empty():
		_finish_command(false,"직접전투",reason)
		return
	if playtest_session:
		_request_headquarters("직접전투 · 제%d함대 → 상대 제%d함대" % [a,b],"attack",a,_apply_battle.bind(a,b,posture))
		return
	_apply_battle(a,b,posture)

func _apply_battle(a: int, b: int, posture: String) -> void:
	var reason := _battle_blocker(a,b)
	if not reason.is_empty():
		_finish_command(false,"직접전투",reason)
		return
	var port:=int(campaign.naval.find_fleet(b).get("port",-1))
	var owner:=_battle_port_owner(port)
	if campaign.begin_battle(a,b,[Vector2i(5,4),Vector2i(5,5),Vector2i(6,5)]):
		battle_outcome_port=port
		battle_outcome_owner=owner
		battle_result.hide()
		battle_map_receipt.clear()
		battle_map_result_button.hide()
		battle_log_result_button.hide()
		battle_log_campaign = campaign.get_instance_id()
		_close_battle_log()
		campaign.tactical.set_posture(posture)
		battle_preparation.hide()
		battle_panel.show()
		end_turn.disabled = true
		mobile_turn.disabled = true
		compact_turn_button.disabled=true
		selected_unit = ""
		selected_battle_target = ""
		battle_notice = ""
		_refresh_battle_readiness()
		_paint_battle()
		_focus_tactical_entry.call_deferred()
	else:
		_show_blocker("직접전투","전장을 준비하지 못했습니다. 대상 함대를 다시 선택하세요.")

func _auto_battle() -> void:
	if not _action_allowed():
		return
	var a := int(_selected(fleet_choice,-1))
	var b := int(_selected(enemy_choice,-1))
	var reason := _battle_blocker(a,b)
	if not reason.is_empty():
		_finish_command(false,"자동전투",reason)
		return
	if playtest_session:
		var cap: int = int(_selected(delegation_order,10))
		var intent := "전력 보존" if cap==10 else "적 함대 압박"
		var title := "자동전투 · 제%d함대 → 상대 제%d함대" % [a,b]
		_request_headquarters(title+" · "+intent+" · 손실 한도 %d%%" % cap,"attack",a,_apply_auto_battle.bind(a,b,cap))
		return
	_apply_auto_battle(a,b)

func _apply_auto_battle(a: int, b: int, loss_cap: int = 0) -> void:
	var reason := _battle_blocker(a,b)
	if not reason.is_empty():
		_finish_command(false,"자동전투",reason)
		return
	battle_result.hide()
	battle_log_result_button.hide()
	battle_log_campaign = 0
	_close_battle_log()
	var own_before := _battle_fleet_totals(a)
	var other_before := _battle_fleet_totals(b)
	var port:=int(campaign.naval.find_fleet(b).get("port",-1))
	var owner:=_battle_port_owner(port)
	var report: Dictionary = campaign.combat.engage(a,b,campaign.side,campaign.turn,campaign.naval,campaign.diplomacy,campaign.economy,loss_cap if playtest_session else 0)
	_finish_command(not report.is_empty(),"자동전투")
	if report.is_empty():
		battle_result.hide()
		return
	if report.get("action","")=="delegated_withdrawal":
		battle_result.text = "자동전투 결과 · 교전 없이 철수\n손실 한도 %d%% 초과 예상 · 실제 피해 없음 · 석유 200톤 및 함대 행동 사용" % report["loss_cap"]
	else:
		var own_after := _battle_fleet_totals(a)
		var other_after := _battle_fleet_totals(b)
		var outcome := "양측 함대 잔존"
		if own_after["ships"] == 0:
			outcome = "양측 함대 전투 불능" if other_after["ships"] == 0 else "아군 함대 전투 불능"
		elif other_after["ships"] == 0:
			outcome = "상대 함대 전투 불능"
		battle_result.text = "자동전투 결과 · %s\n총 내구도 피해: 아군 %d · 상대 %d\n전투 가능 함정: 아군 %d척 · 상대 %d척. 항구는 자동 점령되지 않습니다." % [outcome,own_before["hp"]-own_after["hp"],other_before["hp"]-other_after["hp"],own_after["ships"],other_after["ships"]]
	battle_result.text+=_battle_port_result_line(port,owner)
	_remember_battle_map_result(port)
	battle_result.show()
	action_feedback.text = battle_result.text.get_slice("\n",0)
	_focus_tactical_result.call_deferred()

func _remember_battle_map_result(port:int) -> void:
	battle_map_receipt.clear()
	if port>=0 and port<campaign.ports.size():
		battle_map_receipt={"campaign":campaign.get_instance_id(),"turn":campaign.turn,"port":port,"headline":battle_result.text.get_slice("\n",0)}
	battle_map_result_button.visible=not battle_map_receipt.is_empty()

func _open_battle_result_map() -> void:
	if battle_map_receipt.get("campaign",-1)!=campaign.get_instance_id() or battle_map_receipt.get("turn",-1)!=campaign.turn or campaign.battle_active:
		battle_map_result_button.hide();return
	var port:int=int(battle_map_receipt["port"])
	_return_to_chart()
	_map_port(port)
	map_view.focus_port(port)
	quick_status.text="%s · %s · 현재 소유 %s" % [_port_name(port),battle_map_receipt["headline"],_nation_name(campaign.ports[port]["owner"])]

func _battle_port_owner(port: int) -> String:
	return str(campaign.ports[port]["owner"]) if port>=0 and port<campaign.ports.size() else ""

func _battle_port_result_line(port: int, before: String) -> String:
	var after:=_battle_port_owner(port)
	if after.is_empty():
		return ""
	return "\n교전지 · %s | 현재 소유 · %s%s" % [_port_name(port),_nation_name(after)," (유지)" if before==after else ""]

func _battle_fleet_totals(id: int) -> Dictionary:
	var totals := {"hp":0,"ships":0}
	var fleet: Dictionary = campaign.naval.find_fleet(id)
	for key: String in fleet.get("ships",[]):
		var ship: Dictionary = campaign.naval.ships.get(key,{})
		var hp: int = maxi(0,int(ship.get("hp",0)))
		totals["hp"] += hp
		totals["ships"] += int(hp>0)
	return totals

func _end_phase() -> void:
	selected_battle_target = ""
	if campaign.battle_active:
		var policy: Dictionary = campaign.ai.LEVELS.data[campaign.ai.difficulty]
		campaign.tactical.end_phase(int(policy["battleAP"]))
		campaign.tactical.ai_phase()
		battle_notice = ""
		_paint_battle()

func _tactical_tile_edge() -> int:
	# On entry the previously hidden panel may still have a zero or stale width.
	var usable: float = get_viewport_rect().size.x - 32.0
	var measured: float = battle_board_scroll.size.x
	if measured >= 220.0:
		usable = minf(usable,measured-16.0)
	return clampi(floori((usable-22.0)/12.0),16,38)

func _focus_tactical_entry() -> void:
	for i in range(2):
		await get_tree().process_frame
	if not campaign.battle_active or not battle_panel.is_visible_in_tree() or battle_grid.get_child_count()==0:
		return
	var first: Control = battle_grid.get_child(0)
	if not is_equal_approx(first.custom_minimum_size.x,float(_tactical_tile_edge())):
		_paint_battle()
		await get_tree().process_frame
	if campaign.battle_active and battle_panel.is_visible_in_tree():
		_align_tactical_view(battle_board_scroll)

func _align_tactical_view(control: Control) -> void:
	if not control.is_visible_in_tree():
		return
	var center := $Center as ScrollContainer
	var delta: float = control.get_global_rect().position.y-center.get_global_rect().position.y
	center.scroll_vertical = maxi(0,center.scroll_vertical+floori(delta)-8)

func _focus_tactical_result() -> void:
	await get_tree().process_frame
	if not campaign.battle_active and battle_result.is_visible_in_tree():
		_align_tactical_view(battle_result)

func _paint_battle() -> void:
	if not campaign.tactical.winner().is_empty():
		_complete_tactical_battle(false)
		return
	if campaign.tactical.units.has(selected_unit) and int(campaign.tactical.units[selected_unit]["hp"])<=0:
		selected_unit = ""
		battle_notice = "선택했던 함정이 전투 불능입니다. 다른 아군 함정을 선택하세요."
	var repaired: int = campaign.emergency_repair_amount(selected_unit)
	emergency_repair_button.disabled = repaired<=0
	emergency_repair_button.text = "응급 수리 사용 완료" if campaign.repair_used else ("응급 수리 · 부품 200톤 · 내구도 +%d" % repaired if repaired>0 else "응급 수리 · 손상된 아군 함정 선택 (부품 200톤)")
	for child in battle_grid.get_children():
		battle_grid.remove_child(child)
		child.queue_free()
	battle_status.text = "라운드 %d | 행동력 %d | 선택: %s" % [campaign.tactical.round_number,campaign.tactical.points,Hull.caption(selected_unit) if not Hull.family(selected_unit).is_empty() else "없음"]
	if campaign.tactical.units.has(selected_unit):
		battle_status.text += " · HP %d · 사거리 %d" % [campaign.tactical.units[selected_unit]["hp"],campaign.tactical.reach(selected_unit)]
	battle_status.text += "\n행동력은 함대가 공유합니다.\n녹색 +/숫자: 이동 비용 · 적 함정을 누르면 표적 정보 · 사격은 버튼으로 확정"
	battle_status.text += "\n거리: 가로·세로 칸 수의 합. 대각선 한 칸은 거리 2입니다."
	if not battle_notice.is_empty():
		battle_status.text += "\n"+battle_notice
	if not selected_unit.is_empty() and campaign.tactical.units.has(selected_unit):
		var hp: Dictionary = campaign.tactical.units[selected_unit]
		battle_status.text += "\n%s 내구도 %d/%d" % [Hull.caption(selected_unit),hp["hp"],hp["max_hp"]]
	var target: Dictionary = campaign.tactical.units.get(selected_battle_target,{})
	battle_target_note.text = ""
	if target.is_empty() or target["hp"]<=0 or target["side"]==campaign.side:
		selected_battle_target = ""
	else:
		battle_target_note.text = "표적: %s · 내구도 %d/%d" % [Hull.caption(selected_battle_target),target["hp"],target["max_hp"]]
		if campaign.tactical.units.has(selected_unit):
			var own: Dictionary = campaign.tactical.units[selected_unit]
			battle_target_note.text += " · 거리 %d / 사거리 %d" % [campaign.tactical.distance(own["cell"],target["cell"]),campaign.tactical.reach(selected_unit)]
			if not campaign.tactical.can_fire(selected_unit,selected_battle_target):
				battle_target_note.text += "\n"+_tactical_fire_hint(selected_unit,selected_battle_target)
	battle_target_note.visible = not selected_battle_target.is_empty()
	battle_fire_button.visible = battle_target_note.visible
	battle_fire_button.disabled = not campaign.tactical.can_fire(selected_unit,selected_battle_target)
	var routes: Dictionary = campaign.tactical.reachable_paths(selected_unit)
	var lines := PackedStringArray()
	var last_hit := ""
	for event: Dictionary in campaign.tactical.recent_events:
		var line := _battle_event_line(event)
		if not line.is_empty():
			lines.append(line)
			if event["type"] == "fire":
				last_hit = line
	if not lines.is_empty():
		battle_status.text += "\n최근 기록:\n"+("\n".join(lines.slice(-3)))
		if not last_hit.is_empty() and last_hit != lines[-1]:
			battle_status.text += "\n최근 피해: "+last_hit
	if battle_log_dialog!=null and battle_log_dialog.visible:
		_update_battle_history_text()
	_refresh_battle_log_caption()
	var tile_edge := _tactical_tile_edge()
	battle_board_scroll.custom_minimum_size.y = tile_edge * 12 + 35
	var occupied: Dictionary = {}
	for key: String in campaign.tactical.units:
		var u: Dictionary = campaign.tactical.units[key]
		if u["hp"]>0:
			occupied[u["cell"]] = key
	for y in range(12):
		for x in range(12):
			var cell := Vector2i(x,y)
			var occupant: String = occupied.get(cell,"")
			var button := Button.new()
			button.custom_minimum_size = Vector2(tile_edge,tile_edge)
			button.expand_icon = true
			button.add_theme_constant_override("icon_max_width",tile_edge-5)
			button.add_theme_font_size_override("font_size", mini(13,tile_edge-7))
			button.add_theme_stylebox_override("normal", _cell_style())
			button.add_theme_stylebox_override("hover", _cell_style("#3b6672"))
			button.add_theme_stylebox_override("pressed", _cell_style("#354f59"))
			button.text = "▧" if campaign.tactical.terrain.has(cell) else "·"
			if routes.has(cell) and occupant.is_empty():
				button.add_theme_stylebox_override("normal",_cell_style("#32644f","#9cc6a1"))
				var cost: int = routes[cell].size()
				button.text = "+" if cost==1 else str(cost)
				button.tooltip_text = "이동 · 행동력 %d" % cost
			if not occupant.is_empty():
				var unit: Dictionary = campaign.tactical.units[occupant]
				button.text = ""
				if not tactical_icons.has(occupant):
					tactical_icons[occupant] = ART.tactical_icon(Hull.spec(occupant))
				button.icon = tactical_icons[occupant]
				button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				if campaign.tactical.can_fire(selected_unit,occupant):
					button.add_theme_stylebox_override("normal",_cell_style("#7a4637","#f4aa81"))
				button.modulate = Color("#f3cb76") if unit["side"] == campaign.side else Color("#fa8b81")
				if occupant == selected_battle_target:
					button.add_theme_stylebox_override("normal",_cell_style("#663955","#f5bdd8"))
				if occupant == selected_unit:
					button.modulate = Color.WHITE
					button.add_theme_stylebox_override("normal",_cell_style("#596c7c","#f5efc5"))
				button.tooltip_text = "%s · 내구도 %d/%d" % [Hull.caption(occupant),unit["hp"],unit["max_hp"]]
				if unit["side"]!=campaign.side and campaign.tactical.units.has(selected_unit):
					var origins: Vector2i = campaign.tactical.units[selected_unit]["cell"]
					button.tooltip_text += " · 거리 %d / 사거리 %d" % [campaign.tactical.distance(origins,cell),campaign.tactical.reach(selected_unit)]
				_battle_hull_meter(button,int(unit["hp"]),int(unit["max_hp"]),unit["side"]==campaign.side)
			button.pressed.connect(_battle_cell.bind(cell,occupant))
			battle_grid.add_child(button)

func _battle_hull_meter(button: Button, hp: int, max_hp: int, ally: bool) -> void:
	var track := ColorRect.new()
	track.name = "HullMeter"
	track.color = Color("#101b21")
	track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(track)
	track.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	track.offset_left = 2
	track.offset_right = -2
	track.offset_top = -7
	track.offset_bottom = -2
	var fill := ColorRect.new()
	fill.color = Color("#a5f3bc") if ally else Color("#ffab9b")
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	track.add_child(fill)
	fill.anchor_right = clampf(float(hp)/maxi(1,max_hp),0,1)
	fill.anchor_bottom = 1.0

func _cell_style(background: String = "#244959", border: String = "#6b8380") -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(background)
	style.border_color = Color(border)
	style.set_border_width_all(1)
	style.set_content_margin_all(1)
	return style

func _battle_cell(cell: Vector2i, occupant: String) -> void:
	if not campaign.battle_active:
		return
	if not occupant.is_empty() and campaign.tactical.units.has(occupant):
		if campaign.tactical.units[occupant]["side"] == campaign.side:
			selected_unit = occupant
			selected_battle_target = ""
		else:
			selected_battle_target = occupant
			_focus_tactical_target.call_deferred()
		battle_notice = ""
	elif campaign.tactical.units.has(selected_unit):
		var cost: int = campaign.tactical.move_to_tile(selected_unit,cell)
		battle_notice = "함정 이동 · 행동력 %d 사용" % cost if cost>0 else "이동 불가: 남은 행동력으로 도달할 수 없습니다."
		action_feedback.text = battle_notice
	else:
		battle_notice = "먼저 움직일 아군 함정을 선택하세요."
	_paint_battle()

func _focus_tactical_target() -> void:
	await get_tree().process_frame
	if campaign.battle_active and battle_target_note.is_visible_in_tree():
		_align_tactical_view(battle_target_note)

func _fire_at_battle_target() -> void:
	if not campaign.battle_active:
		return
	battle_notice = "공격 완료" if campaign.tactical.fire(selected_unit,selected_battle_target) else _tactical_fire_hint(selected_unit,selected_battle_target)
	action_feedback.text = battle_notice
	_paint_battle()

func _tactical_fire_hint(source: String, target: String) -> String:
	var a: Dictionary = campaign.tactical.units.get(source,{})
	var b: Dictionary = campaign.tactical.units.get(target,{})
	if a.is_empty() or b.is_empty() or int(a.get("hp",0))<=0 or int(b.get("hp",0))<=0:
		return "사격 불가: 작전 가능한 함정과 상대를 선택하세요."
	if campaign.tactical.points<=0:
		return "사격 불가: 이번 페이즈의 행동력이 없습니다."
	var limit: int = campaign.tactical.reach(source)
	if limit<=0:
		return "사격 불가: 이 함정은 직접 사격할 수 없습니다."
	if a["side"] != campaign.tactical.active_side or a["side"] == b["side"]:
		return "사격 불가: 현재 행동 중인 아군과 적 함정을 선택하세요."
	var range_to_target: int = campaign.tactical.distance(a["cell"],b["cell"])
	return "사거리 밖: 거리 %d칸, 사거리 %d칸. 거리는 가로·세로 칸 수의 합입니다." % [range_to_target,limit] if range_to_target>limit else "사격 불가: 현재 선택을 다시 확인하세요."

func _complete_tactical_battle(retreat: bool) -> void:
	if not campaign.battle_active:
		return
	var attacker: int = campaign.battle_attacker
	var defender: int = campaign.battle_defender
	var victor: String = campaign.tactical.winner()
	var own_before := _battle_fleet_totals(attacker)
	var foe_before := _battle_fleet_totals(defender)
	if not campaign.finish_battle(retreat):
		return
	var own_after := _battle_fleet_totals(attacker)
	var foe_after := _battle_fleet_totals(defender)
	battle_panel.hide()
	battle_preparation.show()
	_finish_command(true,"직접전투")
	var result := "후퇴" if retreat else ("승리" if victor==campaign.side else ("양측 전투 불능" if own_after["ships"]==0 and foe_after["ships"]==0 else "패배"))
	battle_result.text = "직접전투 결과 · %s\n아군 내구도 %d → %d · 전투 불능 %d척\n상대 내구도 %d → %d · 전투 불능 %d척\n항구는 자동 점령되지 않습니다." % [result,own_before["hp"],own_after["hp"],own_before["ships"]-own_after["ships"],foe_before["hp"],foe_after["hp"],foe_before["ships"]-foe_after["ships"]]
	battle_result.text+=_battle_port_result_line(battle_outcome_port,battle_outcome_owner)
	var recent:=PackedStringArray()
	for event:Dictionary in campaign.tactical.history_events.slice(-3):
		var line:=_battle_event_line(event)
		if not line.is_empty():recent.append(line)
	if not recent.is_empty():battle_result.text+="\n마지막 기록 · "+("\n".join(recent))
	_remember_battle_map_result(battle_outcome_port)
	battle_outcome_port=-1
	battle_outcome_owner=""
	battle_result.show()
	battle_log_result_button.visible = battle_log_campaign==campaign.get_instance_id() and not campaign.tactical.history_events.is_empty()
	if battle_log_dialog!=null and battle_log_dialog.visible:
		_update_battle_history_text()
	action_feedback.text = battle_result.text.get_slice("\n",0)
	_focus_tactical_result.call_deferred()

func _settlement_cash_summary(record: Dictionary) -> String:
	var cash_change: int = int(record["after"]["gold"])-int(record["before"]["gold"])
	var allocation: int = record["income"]
	var upkeep: int = record["upkeep"]
	var ledger:=TradeLedger.report(campaign,record)
	var summary := ""
	if not ledger.is_empty():
		summary = "월말 정산 | 세입 %d · 유지비 %d · 계약 판매 +%d · 매입 -%d · 협정 수출 +%d · 기타 %+d → 자금 %+d백만" % [allocation,upkeep,ledger["received"],ledger["paid"],ledger["treaty"],ledger["other"],cash_change]
	else:
		summary = "월말 정산 | 세입 %d · 유지비 %d · 교역 등 %+d → 자금 %+d백만" % [allocation,upkeep,cash_change-allocation+upkeep,cash_change]
	var settled_reserve: Variant = record.get("reserve_terms",{})
	if settled_reserve is Dictionary and settled_reserve.has("configured") and settled_reserve.has("upkeep_buffer") and settled_reserve.has("trade_floor") and settled_reserve.has("buffer_after"):
		summary += "\n실제 교역 예비금: 설정 %d + 유지비 비축 %d = 하한 %d백만 · 월말 여유 %+d백만 (별도 차감 없음)" % [settled_reserve["configured"],settled_reserve["upkeep_buffer"],settled_reserve["trade_floor"],settled_reserve["buffer_after"]]
	return summary

func _contract_receipt_line(row:Dictionary) -> String:
	var status:String={"paused":"중지","blocked":"관계/항구 조건 불충족","canal_detour":"통행 제한","reserve":"비축/예비금 조건","shortage":"공급 부족","delivered":"실제 거래"}.get(row["status"],"미확인")
	return "%s · %s %s · 계약 %s / 실제 %s · %s %d백만 (%s)" % [_nation_name(row["peer"]),RES[row["resource"]],"매입" if row["direction"]=="buy" else "판매",_tonnes(row["quantity"]),_tonnes(row["amount"]),"지급" if row["direction"]=="buy" else "수입",row["cash"],status]

func _settlement_contract_lines(record:Dictionary) -> PackedStringArray:
	var lines:=PackedStringArray()
	var ledger:=TradeLedger.report(campaign,record)
	if ledger.is_empty():
		return lines
	for row:Dictionary in ledger["routes"]:
		lines.append(_contract_receipt_line(row))
	if lines.is_empty():lines.append("지난 월말 등록 계약 없음")
	lines.append("계약 대금은 실제 입고·판매량에만 지급/수령. 기타 정산은 미분리 자금 증감이며 교역 수익으로 단정하지 않습니다.")
	return lines

func _monthly_ship_loss_lines(record: Dictionary) -> PackedStringArray:
	var lines:PackedStringArray=[]
	var seen:Dictionary={}
	var month:int=int(record.get("turn",0))-1
	for report:Dictionary in campaign.combat.reports:
		if int(report.get("turn",-1))!=month:continue
		for key:Variant in report.get("sunk",[]):
			if not key is String or seen.has(key) or not campaign.naval.ships.has(key):continue
			if campaign.naval.ships[key].get("side","")!=campaign.side:continue
			seen[key]=true
			lines.append("함정 상실 · "+Hull.caption(str(key))+" · "+("직접전투" if report.get("action","")=="tactical" else "자동 교전"))
	if lines.is_empty() and int(record.get("after",{}).get("ships",0))<int(record.get("before",{}).get("ships",0)):
		lines.append("함정 순감소 %d척 · 이전 기록의 세부 원인 미확인" % (int(record["before"]["ships"])-int(record["after"]["ships"])))
	return lines

func _monthly_port_lines(record: Dictionary, limit: int) -> PackedStringArray:
	var review: Dictionary = campaign.port_month_review(record)
	var lines: PackedStringArray = []
	if review.is_empty():
		return lines
	if review["events"].is_empty():
		lines.append_array(_warning_result_lines(record))
		return lines
	lines.append("자국 항구 %d → %d" % [record["before"]["ports"],record["after"]["ports"]])
	if review["region_before"]!=review["region_after"]:
		lines[0] += " · 목표 해역 %d → %d" % [review["region_before"],review["region_after"]]
	for event: Dictionary in review["events"].slice(0,limit):
		var change: String = "상실" if event["from"]==campaign.side and event["own"] else ("확보" if event["own"] else "목표 해역 변동")
		var to := "중립" if event["to"]=="neutral" else _nation_name(event["to"])
		var cause := (" · "+to+" 점령") if event["captured"] and event["from"]!=event["to"] else (" · 현재 "+to+" 소유" if event["from"]!=event["to"] else " · 외교 상태 변경")
		if int(event["region"])!=0:
			cause += " · 목표 해역 %+d" % int(event["region"])
			if event.has("relation_before") and event.has("relation_after"):
				cause += " · 관계 %s → %s" % [REL.get(event["relation_before"],event["relation_before"]),REL.get(event["relation_after"],event["relation_after"])]
		lines.append("%s %s%s" % [_port_name(event["port"]),change,cause])
	if review["events"].size()>limit:
		lines.append("외 %d건 · 작전 기록에서 모두 보기" % (review["events"].size()-limit))
	if review["events"].any(func(event: Dictionary): return event["own"]):
		lines.append("이번 달 정산은 소유권 변경 전 기준입니다. 새 소유권은 다음 달 정산부터 반영됩니다.")
	lines.append_array(_warning_result_lines(record))
	return lines

func _warning_result_lines(record: Dictionary) -> PackedStringArray:
	var comparison:=campaign.port_warning_month_review(record)
	var lines:PackedStringArray=[]
	if comparison.is_empty():
		return lines
	lines.append("월말 경보 대조 · 현재 조건 확인 %d곳 중 상실 %d곳 / 일반 주의 %d곳 중 상실 %d곳 / 목록 외 상실 %d곳" % [
		comparison["confirmed"].size(),comparison["confirmed_lost"].size(),comparison["general"].size(),comparison["general_lost"].size(),comparison["outside_lost"].size()])
	for pair:Array in [["현재 조건 확인 목록의 상실","confirmed_lost"],["일반 주의 목록의 상실","general_lost"],["목록 외 상실","outside_lost"]]:
		var ids:Array=comparison[pair[1]]
		if not ids.is_empty():lines.append(str(pair[0])+" · "+_council_month_port_names(ids))
	lines.append("경보는 정산 직전 관찰 목록입니다. 미상실이 방어 성공을 뜻하거나, 목록 외 변동이 오류를 뜻하지 않습니다.")
	return lines

func _settlement_goods_summary(record: Dictionary) -> String:
	var after: Dictionary = record["after"]
	var before: Dictionary = record["before"]
	return "철강 %s · 식량 %s · 석유 %s · 부품 %s" % [
		_tonnes(int(after["steel"])-int(before["steel"]),true),_tonnes(int(after["food"])-int(before["food"]),true),
		_tonnes(int(after["oil"])-int(before["oil"]),true),_tonnes(int(after["parts"])-int(before["parts"]),true)]

func _settlement_storage_note() -> String:
	var rule: String = campaign.economy.material_storage_note()
	if rule.is_empty():
		return ""
	return "항구 수가 같아도 비축 기준을 넘으면 일부 생산분은 입고되지 않습니다.\n"+rule

func _settlement_outlook_text() -> String:
	if campaign.last_settlement_record().is_empty() or campaign.outcome.get("win",false) or campaign.outcome.get("defeat",false):
		return ""
	var estimate := BudgetPlan.forecast(campaign)
	var date: Array = campaign.current_date()
	var resources: Dictionary = estimate["delta"]
	var other:int=int(estimate["cash_delta"])-int(estimate["income"])+int(estimate["upkeep"])-int(estimate["contract_received"])+int(estimate["contract_paid"])
	return "다음 정산 전망 · %d년 %02d월 · 현재 보유 항구 기준\n세입 %d · 유지비 %d · 계약 판매 +%d · 매입 -%d · 기타 %+d → 자금 %+d백만\n철강 %s · 식량 %s · 석유 %s · 부품 %s\n협정 수출·타국 결산과 소유권 변동은 아직 미확정이므로 전망에 포함하지 않습니다." % [
		date[0],date[1],estimate["income"],estimate["upkeep"],estimate["contract_received"],estimate["contract_paid"],other,estimate["cash_delta"],
		_tonnes(int(resources["steel"]),true),_tonnes(int(resources["food"]),true),_tonnes(int(resources["oil"]),true),_tonnes(int(resources["parts"]),true)]

func _refresh_settlement() -> void:
	settlement_panel.visible = not campaign.chronicle.is_empty()
	if not settlement_panel.visible:
		settlement_report_key=""
		settlement_details_expanded=false
		settlement_brief.text=""
		settlement_cash.text = ""
		settlement_goods.text = ""
		settlement_ports.hide()
		settlement_outlook.text = ""
		settlement_outlook.hide()
		return
	var record: Dictionary = campaign.chronicle.back()
	var report_key:String="%d:%d" % [campaign.get_instance_id(),int(record["turn"])]
	if report_key!=settlement_report_key:
		settlement_report_key=report_key
		settlement_details_expanded=false
	var date: Array = CampaignState.date_for_turn(campaign.year,campaign.start_month,int(record["turn"])-1)
	settlement_cash.text = "확정 · %d년 %02d월 %s" % [date[0],date[1],_settlement_cash_summary(record)]
	settlement_goods.text = _settlement_goods_summary(record)
	var contract_lines:=_settlement_contract_lines(record)
	if not contract_lines.is_empty():settlement_goods.text+="\n"+ "\n".join(contract_lines)
	var usage:Dictionary=campaign.StrategicBalance.resource_report(record)
	if not usage.is_empty():
		var goods:=PackedStringArray()
		for key:String in campaign.StrategicBalance.KEYS:
			goods.append(RES[key]+" "+_tonnes(usage["used"][key])+(" (부족 "+_tonnes(usage["unmet"][key])+")" if usage["unmet"][key]>0 else ""))
		settlement_goods.text+="\n월 운영 소비 · "+" · ".join(goods)
	var exports:Array=campaign.StrategicBalance.export_report(campaign,record)
	if campaign.strategic_balance_enabled and not record.get("protected_ports",[]).is_empty():settlement_goods.text+="\n이번 달 요새 강화 유예 적용 %d곳" % record["protected_ports"].size()
	for r:Dictionary in exports:settlement_goods.text+="\n협정 수출 · "+_nation_name(r["peer"])+" · "+RES[r["resource"]]+" "+_tonnes(r["amount"])+" · +%d백만" % r["cash"]
	var oil:Dictionary=campaign.oil_month_report(record)
	if not oil.is_empty():
		settlement_goods.text+="\n석유 정산 · 국내 입고 %s · 수입 %s · 수출 %s · 기타 증감 %s → 순증감 %s" % [_tonnes(oil["domestic"]),_tonnes(oil["buy"]),_tonnes(oil["sell"]),_tonnes(oil["other"],true),_tonnes(oil["net"],true)]
	var storage_note := _settlement_storage_note()
	if not storage_note.is_empty():
		settlement_goods.text += "\n"+storage_note
	var port_lines := _monthly_port_lines(record,3)
	settlement_ports.text = "\n".join(port_lines)
	settlement_ports.visible = not port_lines.is_empty()
	settlement_outlook.text = _settlement_outlook_text()
	var changes:Dictionary=campaign.port_month_review(record)
	var lost:int=0
	var gained:int=0
	for event:Dictionary in changes.get("events",[]):
		if bool(event.get("own",false)):
			if str(event.get("from",""))==campaign.side and str(event.get("to",""))!=campaign.side:
				lost+=1
			elif str(event.get("to",""))==campaign.side and str(event.get("from",""))!=campaign.side:
				gained+=1
	settlement_brief.text="항구 확보 %d · 상실 %d | 석유 %s" % [gained,lost,_tonnes(int(record["after"]["oil"])-int(record["before"]["oil"]),true)]
	var losses:PackedStringArray=[]
	for event:Dictionary in changes.get("events",[]):
		if event["own"] and event["from"]==campaign.side and event["to"]!=campaign.side:
			losses.append(_port_name(event["port"])+" → "+_nation_name(event["to"])+( " 점령" if event["captured"] else " 소유 변경"))
	if not losses.is_empty():settlement_brief.text+="\n상실 항구: "+", ".join(losses)
	var ship_losses:=_monthly_ship_loss_lines(record)
	if not ship_losses.is_empty():settlement_brief.text+="\n"+"\n".join(ship_losses)
	if changes.get("region_before",0)!=changes.get("region_after",0):
		settlement_brief.text+="\n해역 확보 수 %d → %d · 소유/동맹 변동, 승리 기준은 그대로" % [changes["region_before"],changes["region_after"]]
	settlement_council_button.visible=not playtest_session and campaign.staff_council_enabled and not campaign.last_settlement_record().is_empty()
	settlement_council_button.disabled=not _action_allowed()
	_sync_settlement_details()

func _sync_settlement_details() -> void:
	settlement_detail_button.text="월말 상세 접기" if settlement_details_expanded else "월말 상세 보기"
	settlement_goods.visible=settlement_details_expanded
	settlement_ports.visible=settlement_details_expanded and not settlement_ports.text.is_empty()
	settlement_outlook.visible=settlement_details_expanded and not settlement_outlook.text.is_empty()

func _toggle_settlement_details() -> void:
	if campaign.chronicle.is_empty():
		return
	settlement_details_expanded=not settlement_details_expanded
	_sync_settlement_details()
	if settlement_details_expanded:
		$Center.ensure_control_visible.call_deferred(settlement_detail_button)

func _refresh_logs() -> void:
	var lines: PackedStringArray = []
	if not campaign.chronicle.is_empty():
		lines.append("월별 정산 · 최근 12턴")
		for record in campaign.chronicle:
			var a: Dictionary = record["after"]
			var b: Dictionary = record["before"]
			lines.append("%d턴 | %s | 철강 %s · 식량 %s · 석유 %s · 부품 %s · 항구 %+d · 함정 %+d" % [record["turn"],_settlement_cash_summary(record),_tonnes(a["steel"]-b["steel"],true),_tonnes(a["food"]-b["food"],true),_tonnes(a["oil"]-b["oil"],true),_tonnes(a["parts"]-b["parts"],true),a["ports"]-b["ports"],a["ships"]-b["ships"]])
			lines.append_array(_monthly_port_lines(record,campaign.ports.size()))
			lines.append_array(_monthly_ship_loss_lines(record))
		lines.append("")
	for action in campaign.ai.last_actions:
		if action.get("action","") in ["civil_exchange","civil_pact"]:
			var supplier:String=_nation_name(str(action.get("supplier","")))
			var buyer:String=_nation_name(str(action.get("side","")))
			if action["action"]=="civil_exchange":
				lines.append("상대국 %s ← %s · 식량 %s · 대금 %d백만" % [buyer,supplier,_tonnes(int(action.get("amount",0))),int(action.get("paid",0))])
			else:
				var phase:String={"accepted":"체결","expired":"만료","rejected":"거절","renewed":"갱신","active":"유효","suspended":"중단"}.get(str(action.get("state","")),"상태 변경")
				lines.append("상대국 %s / %s · 민간 공급협정 %s · %s턴까지" % [buyer,supplier,phase,action.get("until","—")])
			continue
		lines.append("상대국 %s · %s%s" % [_nation_name(action["side"]),{"resupply":"보급","rest":"휴식","repair":"함정 수리","engage":"교전","capture":"점령","move":"항로 이동","build":"건조","withdraw":"철수","port_repair":"항구 복구","develop":"항구 개발","staff_change":"참모 인사","staff_policy":"경제 방침"}.get(action["action"],action["action"]),(" · "+_port_name(int(action["port"]))) if action.has("port") else ""])
	for order in campaign.naval.construction:
		lines.append("건조 중: %s · %s · %d턴 완료" % [Hull.caption(order["key"]),_port_name(order["port"]),order["ready"]])
	if not campaign.combat.reports.is_empty():
		lines.append("전투·항구 보고")
	for report in campaign.combat.reports.slice(-12):
		var stamp := "%s턴" % report.get("turn","—")
		match str(report.get("action","automatic")):
			"capture":
				lines.append("%s · %s · %s 점령" % [stamp,_nation_name(str(report.get("side",""))),_port_name(int(report.get("port",-1)))])
			"tactical":
				lines.append("%s · 전술 전투 · %s" % [stamp,"후퇴" if report.get("retreat",false) else "승자: "+_nation_name(str(report.get("winner","")))])
			_:
				if report.get("action","")=="delegated_withdrawal":
					lines.append("%s · 함대 #%s · 손실 한도 %d%% 초과로 미교전 철수" % [stamp,report["attacker"],report["loss_cap"]])
				else:
					lines.append("%s · 함대 #%s 대 #%s · 피해 %s / %s" % [stamp,report.get("attacker","—"),report.get("defender","—"),report.get("damage_attacker","—"),report.get("damage_defender","—")])
	if not campaign.government.intelligence.is_empty():
		lines.append("정보 보고")
	for report in campaign.government.intelligence.slice(-8):
		var kind: String = {"recon":"정찰","counterintelligence":"방첩","break_alliance":"동맹 이간","provoke":"분쟁 유도","coup":"정부 위기"}.get(report.get("kind",""),"정보 활동")
		var result: String = ""
		if report.has("success"):
			result = " · 성공" if report["success"] else " · 실패"
		elif report.has("fleet_count"):
			result = " · 파악 함대 %d개" % int(report["fleet_count"])
		lines.append("%s턴 · %s · %s%s" % [report.get("turn","—"),_nation_name(str(report.get("target",""))),kind,result])
	logs.text = "
".join(lines) if not lines.is_empty() else "작전 기록 없음"

func _find_button(node: Node, label: String) -> Button:
	if node is Button and node.text == label:
		return node
	for child in node.get_children():
		var found := _find_button(child, label)
		if found != null:
			return found
	return null

func _press(label: String) -> void:
	var button := _find_button(self,label)
	if button != null:
		button.pressed.emit()

func _smoke_ui_commands() -> bool:
	var fleet: Dictionary = campaign.naval.find_fleet(int(_selected(fleet_choice,-1)))
	if fleet.is_empty():
		return false
	var destination: int = -1
	for id in campaign.ai.adjacent_ports(int(fleet["port"])):
		if campaign.ports[id]["owner"] == campaign.side:
			destination = id
			break
	if destination < 0:
		return false
	_map_port(destination)
	if int(_selected(destination_choice,-1)) != destination:
		return false
	_map_port(int(fleet["port"]))
	if destination_choice.selected >= 0:
		return false
	_map_port(destination)
	_press("이동 · 석유 200톤")
	if fleet["port"] != destination or map_view.current_ports[destination]["owner"] != campaign.side:
		return false
	_press("보급 (부품 200톤)")
	if fleet["supply"] != 100:
		return false
	_select_value(policy_choice,"industry")
	_press("정책 적용")
	if is_instance_valid(civic_review):
		civic_review.confirmed.emit()
	if campaign.economy.policy != "industry":
		return false
	var base: int = int(campaign.goal["home"])
	_select_value(port_choice,base)
	var prior: int = int(campaign.ports[base]["commerce"])
	_press("상업")
	if campaign.ports[base]["commerce"] != prior or not is_instance_valid(spending_confirmation):
		return false
	spending_confirmation.confirmed.emit()
	if campaign.ports[base]["commerce"] != prior + 1:
		return false
	# Controlled battle fixture: put an existing adversary near the active fleet.
	for enemy in campaign.naval.fleets:
		if enemy["side"] == "us":
			enemy["port"] = fleet["port"]
			fleet["used"] = 0
			_refresh_battle_opponents(fleet)
			_select_value(enemy_choice,int(enemy["id"]))
			_press("직접전투")
			if not campaign.battle_active or not battle_panel.visible or not end_turn.disabled or not mobile_turn.disabled:
				return false
			_press("페이즈 종료")
			if campaign.tactical.round_number != 2:
				return false
			_press("후퇴")
			return not campaign.battle_active and not end_turn.disabled
	return false

func _run_smoke_test() -> void:
	if not NavalRoster.validate():
		get_tree().quit(1)
		return
	if not WorldRegistry.validate():
		get_tree().quit(1)
		return
	if not BasePorts.validate():
		push_error("Base port registry invalid")
		get_tree().quit(1)
		return
	if not StrategicNations.validate():
		push_error("Strategic nation catalog invalid")
		get_tree().quit(1)
		return
	if not HistoricalExpansion.validate():
		push_error("Historical expansion data invalid")
		get_tree().quit(1)
		return
	var profiles: Dictionary = Regional.profiles()
	if profiles.size() != 27:
		push_error("Regional profile count mismatch")
		get_tree().quit(1)
		return
	for side in profiles:
		var selected: Array = Regional.participants(side, 4, profiles.keys())
		if selected.size() != 4 or selected[0] != side or profiles[side]["anchor_ports"].is_empty():
			push_error("Invalid regional profile: " + side)
			get_tree().quit(1)
			return
	if Regional.participants("jp", 4, profiles.keys()) != ["jp", "us", "cn", "uk"]:
		push_error("Japan participant order mismatch")
		get_tree().quit(1)
		return
	if turn != 1 or status.text != "Godot 시험판 · 1턴":
		push_error("Unexpected initial state")
		get_tree().quit(1)
		return
	var ui_font := preload("res://assets/ui/sd-hangul.otf")
	for glyph in ["한","글","함","대","항","구","턴"]:
		if not ui_font.has_char(glyph.unicode_at(0)):
			push_error("Missing Korean UI glyph")
			get_tree().quit(1)
			return
	if not home_screen.visible or setup_frame.visible:
		push_error("Main menu must appear before setup")
		get_tree().quit(1)
		return
	_show_academy()
	if not academy.visible or academy.topics.item_count != 22:
		push_error("Web academy not fully listed")
		get_tree().quit(1)
		return
	academy._select_course(3)
	academy._prepare_move()
	var training_oil: int = academy.training.economy.resources["oil"]
	academy._move_training_fleet()
	if academy.training_step != 2 or int(academy.training.economy.resources["oil"]) != training_oil-2 or not campaign.side.is_empty():
		push_error("First-turn tutorial must use real movement without touching the campaign")
		get_tree().quit(1)
		return
	academy._advance_training()
	if academy.training_step != 3 or academy.training.turn != 2 or not campaign.side.is_empty():
		push_error("First-turn tutorial failed to advance its isolated campaign")
		get_tree().quit(1)
		return
	academy._select_course(6)
	academy._mode("shell")
	academy._fire(8)
	if academy._remaining() != 2 or not campaign.side.is_empty():
		push_error("Independent academy state was not isolated")
		get_tree().quit(1)
		return
	_home()
	_set_type_choice(2)
	if theme.default_font != TechFont:
		push_error("Font option failed")
		get_tree().quit(1)
		return
	_set_type_choice(1)
	_show_setup()
	if map_view.is_visible_in_tree() or faction_panel.is_visible_in_tree() or brief_body.is_visible_in_tree() or not start_button.is_visible_in_tree():
		push_error("Campaign setup must show only settings with Start visible")
		get_tree().quit(1)
		return
	if time_cards.columns != 1 or time_cards.get_child_count() != CampaignState.YEARS.size():
		push_error("Campaign dates must all be visible as cards")
		get_tree().quit(1)
		return
	for idx in range(CampaignState.YEARS.size()):
		var date_year: int = CampaignState.YEARS[idx]
		var date_button := time_cards.get_child(idx) as Button
		if date_button == null or not date_button.text.ends_with(" · "+campaign.scenario.TITLES[date_year]):
			push_error("Campaign date card is missing its subtitle")
			get_tree().quit(1)
			return
	var expand: Button
	for card in theater_cards.get_children():
		if (card as Button).text == "다른 국가·전역":
			expand = card
	if expand == null or theater_cards.get_child_count() > 5:
		push_error("Recommended setup must not display all theater cards")
		get_tree().quit(1)
		return
	expand.pressed.emit()
	if not expanded_choices or theater_cards.get_child_count() != CAMPAIGN_THEATERS.data["theaters"].size() + 1:
		push_error("All existing theaters must remain available on demand")
		get_tree().quit(1)
		return
	var theater_members: Dictionary = {}
	for theater in CAMPAIGN_THEATERS.data["theaters"]:
		for country in theater["keys"]:
			theater_members[country] = true
	if theater_members.size() != 27:
		push_error("Theater chooser lost a playable country")
		get_tree().quit(1)
		return
	_theater_card("pacific")
	if _selected(start_nation) not in _theater_info()["keys"] or not "au" in _theater_info()["keys"]:
		push_error("Play country not in the selected theater")
		get_tree().quit(1)
		return
	_theater_card("asia")
	_country_card("th")
	_open_setup_section("brief")
	var goal_reason := false
	for child in brief_body.get_children():
		if child is Label and child.text == "해군본부의 지령":
			goal_reason = true
	if not brief_body.is_visible_in_tree() or not goal_reason or map_view.is_visible_in_tree() or "시암" in setup_selection.text or brief_body.get_parent().mouse_filter != Control.MOUSE_FILTER_PASS:
		push_error("Campaign briefing must show goal reasons and September country names")
		get_tree().quit(1)
		return
	_date_card(1)
	if browse_sector != "asia" or chosen_side!="th" or not "1940년 6월" in setup_selection.text:
		push_error("A date change must retain an explicitly picked country")
		get_tree().quit(1)
		return
	_theater_card("asia")
	_date_card(1)
	if browse_sector != "asia" or chosen_side!="th":
		push_error("An explicitly chosen theater survives a date change without a country pin")
		get_tree().quit(1)
		return
	_show_setup()
	_date_card(1)
	if browse_sector != "med" or chosen_side!=str(ScenarioState.period(1940)["theaters"]["med"][0]):
		push_error("Without a manual choice, the new date still selects its recommended theater and nation")
		get_tree().quit(1)
		return
	_theater_card("atlantic")
	expanded_choices = true
	_render_setup_cards()
	_country_card("no")
	_date_card(4)
	var visible_norway := false
	for card: Button in nation_cards.get_children():
		if "노르웨이" in card.text:
			visible_norway = true
	if not expanded_choices or browse_sector!="atlantic" or chosen_side!="no" or not visible_norway:
		push_error("Expanded mode and the selected country card survive a date change")
		get_tree().quit(1)
		return
	_open_setup_section("factions")
	if not faction_body.is_visible_in_tree() or faction_body.get_child_count() == 0 or brief_body.is_visible_in_tree() or faction_panel.get_parent().mouse_filter != Control.MOUSE_FILTER_PASS:
		push_error("Participant controls must render apart from briefing")
		get_tree().quit(1)
		return
	_date_card(0)
	_theater_card("asia")
	_country_card("jp")
	_open_setup_section("map")
	if not map_view.is_visible_in_tree() or not map_view.setup_preview or faction_body.is_visible_in_tree():
		push_error("One isolated preview map expected")
		get_tree().quit(1)
		return
	var atlas: Image = map_view.DAYLIGHT_ATLAS.get_image()
	if atlas.is_compressed():
		atlas.decompress()
	var atlas_pixels := Vector2(atlas.get_width(),atlas.get_height())
	for place: Vector2 in [Vector2(104,35),Vector2(78,23),Vector2(115,58)]:
		var px := Vector2i(Vector2((place.x+180.0)/360.0,(90.0-place.y)/180.0) * atlas_pixels)
		if atlas.get_pixelv(px).r < 0.36:
			push_error("Asian mainland missing from illustrated chart")
			get_tree().quit(1)
			return
	var sea_px := Vector2i(Vector2((160.0+180.0)/360.0,(90.0-22.0)/180.0) * atlas_pixels)
	if atlas.get_pixelv(sea_px).r > 0.30:
		push_error("Open Pacific rendered as land")
		get_tree().quit(1)
		return
	var chart: Rect2 = map_view._chart_rect()
	if not is_equal_approx(chart.size.x,chart.size.y * 2.0):
		push_error("Preview world chart distorted")
		get_tree().quit(1)
		return
	_pick_chart_filter("war")
	if map_view.relation_filter != "war":
		push_error("Chart relation filter failed")
		get_tree().quit(1)
		return
	_pick_chart_filter("all")
	for y in CampaignState.YEARS:
		var seen: int = 0
		for nation in WORLD.data["homes"]:
			if WebBrief.name_for(nation,y,"").is_empty() or WebBrief.flag(nation,y) == null:
				push_error("Missing historical country identity")
				get_tree().quit(1)
				return
			seen += 1
		if seen != 27:
			push_error("Expected all 27 country identities")
			get_tree().quit(1)
			return
	if WebBrief.name_for("th",1939,"") == WebBrief.name_for("th",1940,"") or WebBrief.flag("es",1939) == WebBrief.flag("es",1940):
		push_error("Period identities did not switch")
		get_tree().quit(1)
		return
	participant_toggle.button_pressed = true
	_toggle_participant("pt")
	var exact: Array = _active_participants()
	if not exact.has("pt") or not exact.has("jp"):
		push_error("Manual participant did not reach start configuration")
		get_tree().quit(1)
		return
	start_button.pressed.emit()
	if not first_panel.visible or not map_view.visible or tabs.visible:
		push_error("The first campaign screen must show the chart and one first-turn action")
		get_tree().quit(1)
		return
	var harbor_hits := _port_finder_ids(map_view.current_ports,"요코 스카",campaign.side,int(campaign.goal["home"]))
	if harbor_hits.size() != 1 or _port_name(harbor_hits[0]) != "요코스카" or not resource_values["steel"]["label"].text.begins_with("철강") or not resource_values["parts"]["label"].text.begins_with("부품") or navigation_expanded:
		push_error("Port finder, full resource summary and collapsed navigation must work on opening")
		get_tree().quit(1)
		return
	_toggle_navigation_menu()
	if not secondary_navigation.visible:
		push_error("Extra commands must be reachable via the menu")
		get_tree().quit(1)
		return
	_open_tab(0)
	if map_view.visible or not tabs.visible or first_panel.visible or secondary_navigation.visible:
		push_error("A menu must replace chart content rather than stack below it")
		get_tree().quit(1)
		return
	_return_to_chart()
	if not first_panel.visible or not map_view.visible or tabs.visible:
		push_error("Returning to the chart must restore the first-turn action")
		get_tree().quit(1)
		return
	var first := _first_move_offer()
	var fuel_before: int = campaign.economy.resources["oil"]
	var turn_before: int = campaign.turn
	if not first.is_empty():
		var start_port: int = int(campaign.naval.find_fleet(first["fleet"])["port"])
		first_prepare.pressed.emit()
		if _selected(destination_choice,-1) != first["port"] or _selected(fleet_choice,-1) != first["fleet"] or campaign.turn != turn_before or campaign.economy.resources["oil"] != fuel_before or int(campaign.naval.find_fleet(first["fleet"])["port"]) != start_port:
			push_error("First move preparation changed campaign or selected the wrong route")
			get_tree().quit(1)
			return
	if campaign.participants != exact:
		push_error("Actual campaign differs from selected participants")
		get_tree().quit(1)
		return
	if end_turn.visible or not navigation.visible:
		push_error("Turn action must be in the command row only")
		get_tree().quit(1)
		return
	mobile_turn.pressed.emit()
	# The actual command asks for confirmation while a fleet can still act.
	var prompt: ConfirmationDialog
	for child in get_children():
		if child is ConfirmationDialog:
			prompt = child
	if prompt == null or turn != 1:
		push_error("Turn confirmation did not protect an available fleet")
		get_tree().quit(1)
		return
	prompt.hide()
	prompt.confirmed.emit()
	if turn != 2 or campaign.ports.size() != 202 or campaign.side != "jp" or campaign.owned_count() <= 0 or campaign.economy.gold <= 270 or campaign.economy.resources["steel"] <= 90 or status.text != "Godot 시험판 · 2턴":
		push_error("Turn button did not update UI")
		get_tree().quit(1)
		return
	_return_to_chart()
	_toggle_advisors()
	if not _smoke_council():
		push_error("Council must support seven offices, read-only debate, revalidation and a single real command")
		get_tree().quit(1)
		return
	if person_art.custom_minimum_size != representative_art.custom_minimum_size or ship_art.custom_minimum_size.y <= 0 or port_art.custom_minimum_size.y <= 0:
		push_error("Illustrations must preserve their shared category frame")
		get_tree().quit(1)
		return
	var home: int = int(WorldRegistry.DATA.data["homes"]["jp"])
	var foreign_home: int = int(WorldRegistry.DATA.data["homes"]["us"])
	if not campaign.trade.add_route("jp", "us", "oil", 2, "buy", home, foreign_home, campaign.ports, campaign.diplomacy):
		push_error("Trade route setup failed")
		get_tree().quit(1)
		return
	var before: int = campaign.economy.resources["oil"]
	campaign.trade.settle("jp", campaign.ports, campaign.economy, campaign.diplomacy)
	if campaign.economy.resources["oil"] != before + 2:
		push_error("Trade settlement failed")
		get_tree().quit(1)
		return
	campaign.diplomacy.change("jp", "us", "war")
	campaign.trade.settle("jp", campaign.ports, campaign.economy, campaign.diplomacy)
	if campaign.trade.last[0]["status"] != "blocked":
		push_error("Wartime trade restriction failed")
		get_tree().quit(1)
		return
	if campaign.naval.lengths("jp").is_empty() or campaign.economy.last_upkeep <= 0:
		push_error("Initial fleet or upkeep missing")
		get_tree().quit(1)
		return
	var restored = CampaignState.new()
	var encoded = JSON.parse_string(JSON.stringify(saver.snapshot(campaign)))
	if not saver.restore(restored, encoded) or restored.turn != campaign.turn or restored.economy.gold != campaign.economy.gold or restored.naval.ships.size() != campaign.naval.ships.size():
		push_error("Campaign snapshot round trip failed")
		get_tree().quit(1)
		return
	if not _smoke_ui_commands():
		push_error("UI command integration failed")
		get_tree().quit(1)
		return
	# Verify anchored zoom and explicit map reset without a device-specific input driver.
	map_view.size = Vector2(480,360)
	map_view.reset_view()
	var anchor := Vector2(240,180)
	map_view._zoom_at(2.0,anchor)
	if map_view.zoom != 2.0 or map_view.pan.length() > 0.01:
		push_error("Map zoom failed")
		get_tree().quit(1)
		return
	# Simulate a two-finger gesture through Godot's input event API.
	map_view.reset_view()
	var finger0 := InputEventScreenTouch.new()
	finger0.index = 0
	finger0.position = Vector2(180,180)
	finger0.pressed = true
	map_view._gui_input(finger0)
	var finger1 := InputEventScreenTouch.new()
	finger1.index = 1
	finger1.position = Vector2(300,180)
	finger1.pressed = true
	map_view._gui_input(finger1)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(360,180)
	drag.relative = Vector2(60,0)
	map_view._gui_input(drag)
	finger1.pressed = false
	finger1.position = drag.position
	map_view._gui_input(finger1)
	finger0.pressed = false
	map_view._gui_input(finger0)
	if map_view.zoom < 1.4 or not map_view.touches.is_empty():
		push_error("Pinch gesture failed")
		get_tree().quit(1)
		return
	map_view.focus_geography(179.0,0.0,3.0)
	var chart_span: float = map_view._world_span()
	var across: Vector2 = map_view.project(-179.0,0.0)
	var seam_neighbor: Vector2 = map_view.project(179.0,0.0)
	if chart_span <= 0.0 or across.distance_to(seam_neighbor) > chart_span * 0.01:
		push_error("Chart did not join across the antimeridian")
		get_tree().quit(1)
		return
	map_view.pan.x += chart_span * 8.0
	map_view._clamp_pan()
	if across.distance_to(map_view.project(-179.0,0.0)) > 0.1:
		push_error("Repeated horizontal world pans changed port position")
		get_tree().quit(1)
		return
	map_view.focus_geography(16.0,37.0,7.7)
	var target := Vector2(240,180)
	if absf(map_view.zoom-7.7) > 0.001 or target.distance_to(map_view.project(16.0,37.0)) > 0.01:
		push_error("Mediterranean regional zoom centering failed")
		get_tree().quit(1)
		return
	var native_ports: Array = map_view.current_ports
	map_view.current_ports = [{"id":0,"geo":[16.0,37.0],"owner":"jp"},{"id":1,"geo":[16.2,37.0],"owner":"it"}]
	var nearby: Array[int] = []
	var confirm_nearby := func(ids: Array[int]): nearby.assign(ids)
	map_view.nearby_ports_requested.disconnect(_choose_nearby_port)
	map_view.nearby_ports_requested.connect(confirm_nearby)
	map_view._pick(target)
	map_view.nearby_ports_requested.disconnect(confirm_nearby)
	map_view.nearby_ports_requested.connect(_choose_nearby_port)
	map_view.current_ports = native_ports
	if nearby.size() != 2 or nearby[0] != 0:
		push_error("Crowded port markers must provide a deterministic port choice")
		get_tree().quit(1)
		return
	for region_factor in [2.0,2.0,2.0]:
		map_view._zoom_at(region_factor,target)
	if map_view.zoom != map_view.MAX_ZOOM:
		push_error("Extended chart zoom limit failed")
		get_tree().quit(1)
		return
	map_view.reset_view()
	_focus_home()
	if selected_port != home or map_view.zoom != 2.5 or not map_view.fleet_ports.size() > 0:
		push_error("Map home or fleet markers failed")
		get_tree().quit(1)
		return
	_open_port_economy()
	if tabs.current_tab != 1:
		push_error("Quick port management failed")
		get_tree().quit(1)
		return
	var tiff_port: Dictionary = WEB_ARCHIVE.data["ports"].get("한코",{})
	if tiff_port.is_empty() or not _archive_url(tiff_port,true).ends_with(".tif.png") or not _archive_url(tiff_port,false).ends_with(".tif"):
		push_error("Archival TIFF preview must use PNG while preserving original source link")
		get_tree().quit(1)
		return
	if not _portrait_url("Chester Nimitz",true).begins_with("https://thumb.wikimedia.org/wikipedia/commons/thumb/9/94/") or not _portrait_url("unknown",false).is_empty():
		push_error("Archive source integration failed")
		get_tree().quit(1)
		return
	var port_example := {"name":"마닐라","kind":"무역항","commerce":3,"industry":2,"port":2}
	var before_img: Image = ART.harbor(port_example).get_image()
	port_example["commerce"] = 4
	var after_img: Image = ART.harbor(port_example).get_image()
	if ART.harbor_scene(port_example) != "manila-expanded" or before_img.get_data() == after_img.get_data() or ART.portrait("Chester Nimitz",false,0).get_image().get_data() == ART.portrait("Chester Nimitz",false,3).get_image().get_data():
		push_error("Entity art phase did not change")
		get_tree().quit(1)
		return
	if _representative_at("us",194503)[1] == _representative_at("us",194505)[1] or not WEB_ARCHIVE.data["ships"].has("usEnterprise") or not WEB_ARCHIVE.data["ports"].has("진주만") or archive_dialog.visible or not photo_pending.is_empty():
		push_error("Entity archive default or date mapping invalid")
		get_tree().quit(1)
		return
	print("SEA_DOMINION_SMOKE_OK")
	get_tree().quit(0)


func _art_panel(parent: Control,kind: String = "") -> TextureRect:
	var art := TextureRect.new()
	art.custom_minimum_size = Vector2(0, 132)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if ILLUSTRATION_LAYOUT.has(kind):
		art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		art.set_meta("art_kind",kind)
		var frame := StyleBoxFlat.new()
		frame.draw_center = false
		frame.border_color = Color("#4a6367")
		frame.set_border_width_all(1)
		art.draw.connect(func(): art.draw_style_box(frame,Rect2(Vector2.ZERO,art.size)))
		var lay := func():
			var wanted: Vector2 = ILLUSTRATION_LAYOUT[kind]
			var w := minf(wanted.x,maxf(96,get_viewport_rect().size.x-44))
			art.custom_minimum_size = Vector2(floorf(w),roundf(w*wanted.y/wanted.x))
		get_viewport().size_changed.connect(lay)
		lay.call()
	parent.add_child(art)
	art.hide()
	return art

func _refresh_ship_art() -> void:
	var key: String = str(_selected(ship_choice, ""))
	var spec := Hull.spec(key)
	var named: Texture2D = ART.named_ship_illustration(key)
	var painting: String = ART.ship_painting(spec,key) if named == null else ""
	ship_art.texture = named
	if named == null and key == "usEnterprise":
		ship_art.texture = preload("res://assets/enterprise-cv6.webp")
	elif named == null and not painting.is_empty():
		ship_art.texture = load(painting) as Texture2D
	elif named == null and not spec.is_empty():
		ship_art.texture = ART.ship(spec)
	ship_art.visible = ship_art.texture != null
	ship_art_note.tooltip_text = ""
	var detail := ART.ship_detail_entry(key)
	if detail.is_empty():
		detail = ART.record_detail_entry("ship",key)
	ship_archive_button.text = "함정 상세 · 기록 사진" if detail.is_empty() else "함정 상세 · "+str(detail["title"])
	ship_archive_button.visible = (not detail.is_empty() or WEB_ARCHIVE.data["ships"].has(key)) and not spec.is_empty()
	if not ship_art.visible:
		ship_art_note.text = ""
	else:
		var kind: String = str(spec.get("kind",""))
		var style: String = ("실물 사진 참고 삽화" if ART.named_ship_has_reference(key) else "함정별 창작 삽화") if named != null else ("실함 기반 삽화" if key == "usEnterprise" else ("함종별 창작 삽화" if not painting.is_empty() else "함종 도해"))
		if named != null and ART.named_ship_uses_historical_record(key):
			style = "역사 기록 참고 창작 삽화"
		if named != null and ART.named_ship_uses_sister_reference(key):
			style = "자매함 참고 창작 삽화"
		if named != null and key == "grPapanikolis":
			style = "그리스 전쟁박물관 모형 참고 · CC BY-SA 4.0"
			ship_art_note.tooltip_text = "함정 전신 삽화만 CC BY-SA 4.0 · 출처: 그리스 전쟁박물관\nhttps://www.searchculture.gr/aggregator/edm/DigWAR/000181-1173/files/173"
		ship_art_note.text = "%s · %s · %s" % [Hull.caption(key),kind,style]

func _portrait_url(key: String, thumbnail: bool) -> String:
	var record: Dictionary = PORTRAITS.data.get(key,{})
	return "" if record.is_empty() else _archive_url(record,thumbnail)

func _build_archive_dialog() -> void:
	archive_dialog = AcceptDialog.new()
	archive_dialog.title = "상세 · 실제 기록 사진"
	archive_dialog.ok_button_text = "닫기"
	add_child(archive_dialog)
	var box := VBoxContainer.new()
	archive_dialog.add_child(box)
	archive_image = _art_panel(box)
	archive_image.custom_minimum_size.y = 152
	archive_note = _label(box)
	archive_source = _button(box,"사진 출처",func():
		if archive_key.begins_with("illustration:") and str(archive_record.get("source","")).begins_with("https://"):
			OS.shell_open(archive_record["source"])
		elif not archive_record.is_empty() and archive_record.has("file"):
			OS.shell_open(_archive_url(archive_record,false))
	)
	archive_license = _button(box,"라이선스 전문",func():
		var url: String = str(archive_record.get("license_url",""))
		if url.begins_with("https://creativecommons.org/"):
			OS.shell_open(url)
	)

func _archive_url(record: Dictionary, thumbnail: bool) -> String:
	var original: String = str(record["file"]).replace(" ","_")
	var filename: String = original.uri_encode()
	if not thumbnail:
		return "https://commons.wikimedia.org/wiki/File:" + filename
	# Use Commons' public thumbnail host directly; the file-page redirect lacks browser CORS headers.
	var digest: String = original.md5_text()
	var ext: String = original.get_extension().to_lower()
	var preview: String = filename + (".png" if ext in ["tif","tiff"] else "")
	return "https://thumb.wikimedia.org/wikipedia/commons/thumb/%s/%s/%s/330px-%s" % [digest.left(1),digest.left(2),filename,preview]

func _open_person_archive() -> void:
	var key: String = str(_selected(person_choice,""))
	if not _open_record_detail("person",key):
		_open_archive("person",key,PORTRAITS.data.get(key,{}))

func _open_record_detail(kind: String, key: String) -> bool:
	var record := ART.record_detail_entry(kind,key)
	var picture := ART.record_detail_texture(kind,key)
	if record.is_empty() or picture == null:
		return false
	archive_key = "illustration:"+kind+":"+key
	archive_record = record
	archive_dialog.title = record["title"]
	archive_source.text = "참고 기록 사진 출처"
	archive_license.visible = str(record.get("license_url","")).begins_with("https://creativecommons.org/")
	archive_image.texture = picture
	archive_image.show()
	archive_note.text = record["caption"]
	_show_archive_dialog()
	return true

func _open_ship_archive() -> void:
	var key: String = str(_selected(ship_choice,""))
	var detail := ART.ship_detail_entry(key)
	if not detail.is_empty():
		var picture := ART.ship_detail_texture(key)
		if picture != null:
			archive_key = "illustration:"+key
			archive_record = detail
			archive_dialog.title = "함정 상세 · "+str(detail["title"])
			archive_source.text = "참고 기록 사진 출처"
			archive_license.visible = str(detail.get("license_url","")).begins_with("https://creativecommons.org/")
			archive_image.texture = picture
			archive_image.show()
			archive_note.text = detail["caption"]
			_show_archive_dialog()
			return
	if not _open_record_detail("ship",key):
		_open_archive("ship",key,WEB_ARCHIVE.data["ships"].get(key,{}))

func _open_port_archive() -> void:
	var key: String = _port_name(selected_port)
	if not _open_record_detail("port",key):
		_open_archive("port",key,WEB_ARCHIVE.data["ports"].get(key,{}))

func _representative() -> Array:
	if campaign.side.is_empty():
		return []
	var now: Array = campaign.current_date()
	return _representative_at(campaign.side, int(now[0])*100+int(now[1]))

func _representative_at(side: String, date_code: int) -> Array:
	return Representative.leadership(side,date_code)["head"] if playtest_session else Representative.at_date(side, date_code)

func _leadership_text(side: String, code: int) -> String:
	var leaders := Representative.leadership(side,code)
	var head: Array = leaders["head"]
	var cabinet: Array = leaders["cabinet"]
	var line := "대표자 · %s %s" % [head[1],head[2]] if not head.is_empty() else ""
	if not cabinet.is_empty():
		line += "\n내각 책임자 · %s %s" % [cabinet[1],cabinet[2]]
	return line

func _open_representative_archive() -> void:
	var row := _representative()
	if not row.is_empty():
		var name: String = row[1]
		_open_archive("representative",name,WEB_ARCHIVE.data["representative_photos"].get(name,{}))

func _open_archive(kind: String, key: String, record: Dictionary) -> void:
	if key.is_empty() or record.is_empty():
		return
	var id: String = kind + ":" + key
	archive_key = id
	archive_record = record
	archive_dialog.title = "상세 · 실제 기록 사진"
	archive_source.text = "사진 출처"
	archive_license.visible = str(record.get("license_url","")).begins_with("https://creativecommons.org/")
	archive_image.texture = photo_cache.get(id)
	archive_image.visible = archive_image.texture != null
	archive_note.text = "%s · %s" % [record["credit"],record["license"]]
	_show_archive_dialog()
	if photo_cache.has(id):
		return
	if not photo_pending.is_empty():
		photo_request.cancel_request()
	photo_pending = id
	archive_note.text += "\n사진을 불러오는 중…"
	if photo_request.request(_archive_url(record,true)) != OK:
		photo_pending = ""
		archive_note.text = "%s · %s\n사진 요청 실패. 출처에서 확인할 수 있습니다." % [record["credit"],record["license"]]

func _show_archive_dialog() -> void:
	var width: int = mini(390,int(get_viewport_rect().size.x)-30)
	archive_note.custom_minimum_size.x = width-38
	archive_dialog.max_size = Vector2i(width,420)
	archive_dialog.popup_centered(Vector2i(width,272))

func _portrait_received(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var key: String = photo_pending
	photo_pending = ""
	if key.is_empty() or key != archive_key or not archive_dialog.visible:
		return
	var image := Image.new()
	var ok: bool = result == HTTPRequest.RESULT_SUCCESS and code == 200
	if ok:
		if body.size() >= 12 and body[0] == 0xff and body[1] == 0xd8:
			ok = image.load_jpg_from_buffer(body) == OK
		elif body.size() >= 12 and body[0] == 0x89 and body[1] == 0x50:
			ok = image.load_png_from_buffer(body) == OK
		elif body.size() >= 12 and body.slice(0,4).get_string_from_ascii() == "RIFF" and body.slice(8,12).get_string_from_ascii() == "WEBP":
			ok = image.load_webp_from_buffer(body) == OK
		else:
			ok = false
	ok = ok and not image.is_empty()
	archive_note.text = "%s · %s" % [archive_record["credit"],archive_record["license"]]
	if not ok:
		archive_note.text += "\n사진 로드 실패. 출처에서 확인할 수 있습니다."
		return
	if maxi(image.get_width(),image.get_height()) > 640:
		var ratio: float = 640.0/maxi(image.get_width(),image.get_height())
		image.resize(maxi(1,roundi(image.get_width()*ratio)),maxi(1,roundi(image.get_height()*ratio)))
	if photo_cache.size() >= 24:
		photo_cache.erase(photo_cache.keys()[0])
	photo_cache[key] = ImageTexture.create_from_image(image)
	archive_image.texture = photo_cache[key]
	archive_image.show()

func _refresh_person_art() -> void:
	var key: String = str(_selected(person_choice,""))
	var civilian: bool = key in ["Franklin D. Roosevelt","Franklin Roosevelt","Winston Churchill","Cordell Hull","Anthony Eden","William Lyon Mackenzie King","John Curtin","Joseph Stalin","Vyacheslav Molotov","Shigeru Yoshida","Fumimaro Konoe","Wang Jingwei"]
	if campaign.staff_council_enabled and not playtest_session:
		var entry:Dictionary=campaign.government.person_entry(key,campaign.side,campaign.current_date()[0],campaign.current_date()[1])
		civilian=bool(entry.get("civilian",civilian or entry.get("expertise","") in ["finance","administration","diplomacy"]))
	var rank: int = clampi(int(campaign.government.staff.get(key,0)),0,3)
	var life_detail := ART.record_detail_entry("person",key)
	photo_button.text = "인물 상세 · 말년 삽화" if not life_detail.is_empty() else "인물 상세 · 기록 사진"
	photo_button.visible = not life_detail.is_empty() or PORTRAITS.data.has(key)
	person_art.texture = null if key.is_empty() else ART.portrait(key,civilian,rank,"",campaign.side)
	var person_caption: String = "민간 복장" if civilian else "제복 · "+ART.RANK_NAMES[rank]
	var person_basis: String = ART.portrait_basis(key,civilian)
	person_art_note.text = "" if key.is_empty() else person_caption+" · "+person_basis
	if not key.is_empty() and campaign.staff_council_enabled and not playtest_session:
		var labels:PackedStringArray=[]
		for role:String in _government_eligible_roles(key):labels.append(COUNCIL_OFFICES[role])
		person_art_note.text+="\n적격 보직 · "+(" / ".join(labels) if not labels.is_empty() else "없음")
	_refresh_government_staff_actions()
	person_art.visible = person_art.texture != null
	var row := _representative()
	var known: bool = not row.is_empty()
	representative_info.visible = known
	representative_art.visible = known
	representative_art_note.visible = known
	representative_button.visible = known and WEB_ARCHIVE.data["representative_photos"].has(str(row[1]))
	if known:
		var present: Array = campaign.current_date()
		representative_info.text = _leadership_text(campaign.side,int(present[0])*100+int(present[1])) if playtest_session else ("국가 대표자 · %s | %s" % [row[1],row[2]])
		var official: String = row[1]
		var representative_civilian := Representative.civilian(official)
		var representative_key := Representative.portrait_key(official)
		representative_art_note.text = Representative.dress_label(official) + (" · 실물 기록 참고 삽화" if not ART.documented_portrait_path(representative_key,representative_civilian).is_empty() else " · 역할 삽화")
		representative_art.texture = ART.portrait(representative_key,representative_civilian,0,Representative.office_mark(campaign.side,str(row[2])),campaign.side,false)

func _setup_theme() -> void:
	var ui := Theme.new()
	ui.default_font = preload("res://assets/ui/sd-hangul.otf")
	ThemeDB.fallback_font = ui.default_font
	ui.default_font_size = UI_BODY_SIZE
	ui.set_font_size("font_size","CheckButton",UI_CONTROL_SIZE)
	ui.set_font_size("font_size","TabContainer",UI_CONTROL_SIZE)
	ui.set_font_size("font_size","PopupMenu",UI_CONTROL_SIZE)
	for control in ["Button", "OptionButton"]:
		for state in ["normal", "hover", "pressed", "disabled"]:
			var style := StyleBoxFlat.new()
			style.bg_color = Color("#233b4a") if state == "normal" else (Color("#38566a") if state != "disabled" else Color("#182832"))
			style.border_color = Color("#738b91")
			style.set_border_width_all(1)
			style.set_corner_radius_all(5)
			style.content_margin_left = 12
			style.content_margin_right = 12
			style.content_margin_top = 5
			style.content_margin_bottom = 5
			ui.set_stylebox(state, control, style)
	theme = ui

func _responsive_layout() -> void:
	var window := get_window()
	var actual := window.size
	if actual.x <= 0 or actual.y <= 0:
		return
	var target := Vector2i(clampi(actual.x,360,480), 800) if actual.x < actual.y else Vector2i(960, 540)
	if window.content_scale_size != target:
		window.content_scale_size = target
	dossier_art.custom_minimum_size.y = 42 if actual.x < actual.y else 58
	home_cover.custom_minimum_size.y = 230 if actual.x < actual.y else 318
	home_actions.columns = 2 if actual.x < actual.y else 4
	_setup_columns()
	if not campaign.side.is_empty():
		_refresh_resource_strip(resource_values)
		_refresh_resource_strip(council_resource_values)
	if setup_frame.is_visible_in_tree():
		_render_setup_cards()
	if is_instance_valid(advisor_dialog) and advisor_dialog.visible:
		_fit_advisor_frame.call_deferred()
	if is_instance_valid(regular_personnel_dialog) and regular_personnel_dialog.visible:
		_resize_regular_personnel.call_deferred()
	if is_instance_valid(battle_grid) and campaign.battle_active:
		_paint_battle.call_deferred()
	var touch_height: float = 44.0 if actual.x < actual.y else 40.0
	for row in [quick_panel,navigation,secondary_navigation]:
		for control in row.get_children():
			control.custom_minimum_size.y = touch_height

func _open_cloud() -> void:
	if playtest_session:
		return
	for child in get_children():
		if child is AcceptDialog and child.title=="Godot 클라우드 저장" and not child.is_queued_for_deletion():
			return
	if campaign.battle_active:
		message.text = "전투 중에는 클라우드 저장을 사용할 수 없습니다."
		return
	var dialog = preload("res://scripts/save/cloud_dialog.gd").new()
	add_child(dialog)
	dialog.open_for(self)

func _home_build_label() -> String:
	if BuildStamp.SOURCE.length() != 40:
		return "Godot · 로컬 개발판"
	return "버전 %s · 빌드 %s" % [BuildStamp.VERSION,BuildStamp.SOURCE.left(8)]

func _build_home(panel: VBoxContainer) -> void:
	home_screen = VBoxContainer.new()
	panel.add_child(home_screen)
	panel.move_child(home_screen,0)
	home_screen.add_theme_constant_override("separation",10)
	var frame := PanelContainer.new()
	home_screen.add_child(frame)
	var border := _command_style(Color("#213946"),Color("#b59c6b"))
	border.set_border_width_all(3)
	border.content_margin_left = 6
	border.content_margin_right = 6
	border.content_margin_top = 6
	border.content_margin_bottom = 6
	frame.add_theme_stylebox_override("panel",border)
	home_cover = TextureRect.new()
	home_cover.custom_minimum_size.y = 220
	home_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	home_cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	home_cover.texture = preload("res://assets/web_parity/title.jpg")
	frame.add_child(home_cover)
	var overlay := VBoxContainer.new()
	home_cover.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.offset_left = 14
	overlay.offset_top = 10
	overlay.offset_right = -14
	overlay.offset_bottom = -12
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var kicker := _label(overlay,"SEA DOMINION / WORLD NAVAL COMMAND")
	kicker.autowrap_mode = TextServer.AUTOWRAP_OFF
	kicker.add_theme_font_size_override("font_size",12)
	kicker.add_theme_color_override("font_color",Color("#f5d89f"))
	var hero_name := _label(overlay,"해양패권")
	hero_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	hero_name.add_theme_constant_override("shadow_offset_x",2)
	hero_name.add_theme_constant_override("shadow_offset_y",2)
	hero_name.add_theme_color_override("font_shadow_color",Color("#071017"))
	_display_heading(hero_name,35)
	var badge_plate := PanelContainer.new()
	badge_plate.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	badge_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var badge_style := _command_style(Color(0.045,0.09,0.13,0.91),Color("#9f8a61"))
	badge_style.content_margin_left = 7
	badge_style.content_margin_right = 7
	badge_style.content_margin_top = 2
	badge_style.content_margin_bottom = 2
	badge_plate.add_theme_stylebox_override("panel",badge_style)
	overlay.add_child(badge_plate)
	var badge := _label(badge_plate,_home_build_label())
	badge.name = "BuildVersion"
	badge.autowrap_mode = TextServer.AUTOWRAP_OFF
	badge.add_theme_font_size_override("font_size",12)
	badge.add_theme_color_override("font_color",Color("#f4e2bd"))
	home_actions = GridContainer.new()
	home_actions.columns = 4
	home_screen.add_child(home_actions)
	if playtest_session:
		_home_tile(home_actions,"추천 캠페인 테스트","1942년 8월 · 미국", "compass",_show_playtest_setup,true)
		_home_tile(home_actions,"다른 캠페인 테스트","국가·연월 선택", "flag",_show_setup)
	else:
		home_new_entry = _home_tile(home_actions,"새 게임","국가·연월·규모", "compass",_show_setup,true)
		home_continue = _home_tile(home_actions,"기존 게임 이어하기","기기의 저장", "next",_load_campaign)
		regular_play_controls.append(home_continue)
		regular_play_controls.append(_home_tile(home_actions,"클라우드 이어하기","계정 저장 열기","log",_open_cloud))
	_home_tile(home_actions,"해군사관학교","22개 과정·실습", "anchor",_show_academy)
	var utilities := _row(home_screen)
	_mark(_button(utilities,"옵션 · 글꼴·소리",_font_settings),"log")
	playtest_entry = _button(utilities,"플레이 테스트 · 저장 안 함",_toggle_playtest_from_home)
	if not playtest_session:
		home_archive=_button(home_screen,"보관 캠페인 열기",_open_campaign_archives)
		regular_play_controls.append(home_archive)
	home_mode_note = _label(home_screen,"전체 캠페인을 저장 없이 테스트할 수 있습니다. 기존 저장에는 영향이 없습니다.")
	home_mode_note.add_theme_color_override("font_color",Color("#b9d2da"))
	home_note = _label(home_screen)
	_label(home_screen,"1939–1944 · 제2차 세계대전 해군 전략 시뮬레이션")
	academy = preload("res://scripts/ui/academy.gd").new()
	panel.add_child(academy)
	academy.back_to_home.connect(_home)
	academy.lesson_changed.connect(func(): call_deferred("_scroll_top"))
	_enable_setup_touch_scroll(academy,false)
	academy.hide()

func _home() -> void:
	_cancel_turn_prompt()
	feedback_toast.hide()
	for child in $Center/Panel.get_children():
		if child is Control:
			child.visible = child == home_screen
	setup_footer.hide()
	_setup_columns()
	for control in regular_play_controls:
		control.visible = not playtest_session
	playtest_entry.text = "일반 게임으로 돌아가기" if playtest_session else "플레이 테스트 · 저장 안 함"
	home_mode_note.visible = not playtest_session
	if is_instance_valid(home_new_entry):
		home_new_entry.text = "플레이 테스트 계속\n이 플레이는 저장되지 않습니다" if playtest_session else "새 게임\n국가·연월·규모"
	if playtest_session:
		home_note.text = "플레이 테스트 · 저장과 클라우드를 사용하지 않습니다."
		call_deferred("_scroll_top")
		return
	var snapshot: Dictionary = saver.read_snapshot()
	home_continue.disabled = snapshot.is_empty()
	if is_instance_valid(home_archive):
		var archives: Array=saver.list_campaign_archives()
		home_archive.text="보관 캠페인 열기 · %d개" % archives.size()
		home_archive.disabled=archives.is_empty()
	home_note.text = "이 기기에 저장된 Godot 캠페인이 없습니다."
	if not snapshot.is_empty():
		var year: int = int(snapshot["year"])
		var month: int = int(snapshot.get("start_month",ScenarioState.legacy_month(year)))
		var turn: int = int(snapshot["turn"])
		var date: Array = CampaignState.date_for_turn(year,month,turn)
		home_note.text = "%s · %d년 %d월 · %d턴" % [WebBrief.name_for(snapshot["side"],date[0],snapshot["side"],date[1]),date[0],date[1],turn]
	call_deferred("_scroll_top")

func _open_campaign_archives() -> void:
	if playtest_session or is_instance_valid(archive_menu):return
	var dialog:=AcceptDialog.new()
	archive_menu=dialog
	dialog.title="보관 캠페인 · 기존 진행 복원"
	dialog.ok_button_text="닫기"
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size=Vector2(maxi(220,mini(int(size.x)-70,410)),220)
	dialog.add_child(scroll)
	var rows:=VBoxContainer.new()
	rows.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(rows)
	for entry:Dictionary in saver.list_campaign_archives():
		var date: Array=CampaignState.date_for_turn(entry["year"],entry["month"],entry["turn"])
		var button:=_button(rows,"%s · %d년 %02d월 · %d턴" % [_nation_name(entry["side"]),date[0],date[1],entry["turn"]],func():
			dialog.hide()
			archive_menu=null
			dialog.queue_free()
			_confirm_campaign_archive(str(entry["digest"])))
		button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var close:=func():
		archive_menu=null
		dialog.queue_free()
	dialog.confirmed.connect(close)
	dialog.close_requested.connect(close)
	dialog.canceled.connect(close)
	add_child(dialog)
	dialog.popup_centered(Vector2i(maxi(240,mini(int(size.x)-24,460)),mini(390,int(size.y)-24)))

func _confirm_campaign_archive(digest: String) -> void:
	var restored:=CampaignState.new()
	if not saver.restore(restored,saver.read_campaign_archive(digest)):
		_show_blocker("복원 불가","보관 데이터가 유효하지 않습니다. 기존 저장은 유지됩니다.")
		return
	var expected: String=saver.current_snapshot_digest()
	var dialog:=ConfirmationDialog.new()
	dialog.title="보관 캠페인 복원"
	dialog.dialog_text="현재 일반 저장도 별도 보관한 뒤 선택한 캠페인을 이어하기 슬롯으로 복원합니다."
	dialog.dialog_autowrap=true
	add_child(dialog)
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if playtest_session or not saver.archive_current_campaign(expected) or not saver.save(restored):
			_show_blocker("복원 보류","보관 또는 복원 저장에 실패했습니다. 저장 원본은 보존됩니다.")
			return
		campaign=restored
		chosen_side=campaign.side
		chosen_year=campaign.YEARS.find(campaign.year)
		_show_game()
		_refresh_campaign()
		message.text="보관 캠페인 복원 완료")
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(maxi(240,mini(int(size.x)-24,420)),220))

func _scroll_top() -> void:
	$Center.scroll_vertical = 0
	$Center.scroll_horizontal = 0

func _toggle_playtest_from_home() -> void:
	if playtest_session:
		if home_continue == null:
			_show_playtest_setup()
			return
		playtest_session = false
		_home()
		return
	playtest_session = true
	for control in regular_play_controls:
		control.hide()
	_show_playtest_setup()

func _show_playtest_setup() -> void:
	_show_setup()
	_date_card(CampaignState.YEARS.find(1942))
	_theater_card("pacific")
	_country_card("us")

func _show_setup() -> void:
	_cancel_turn_prompt()
	setup_country_pinned = false
	setup_theater_pinned = false
	setup_reveal_country = false
	_close_navigation_menu()
	for command_chrome in [turn_digest,resource_strip,settlement_panel,chart_options,chart_options_button,regional_focus,first_panel,navigation]:
		command_chrome.hide()
	setup_title.text = "플레이 테스트 · 저장 안 함" if playtest_session else "새 캠페인"
	if home_screen != null:
		home_screen.hide()
	setup_frame.show()
	setup.show()
	$Center/Panel/Title.hide()
	status.hide()
	setup_footer.show()
	_setup_columns()
	_open_setup_section("settings")

func _open_setup_section(section: String) -> void:
	briefing_touch = -1
	setup_section = section
	call_deferred("_refresh_setup_scroll_shortcut")
	for key in setup_section_buttons:
		setup_section_buttons[key].set_pressed_no_signal(key == section)
	for card in setup_settings:
		card.visible = section == "settings"
	brief_body.get_parent().visible = section == "brief"
	faction_panel.get_parent().visible = section == "factions"
	var show_chart: bool = section == "map"
	chart_art_id = -1
	chart_art_button.disabled = true
	for item in [map_tools,port_info,chart_filters,map_view,map_legend]:
		item.visible = show_chart
	for item in [save_controls,message,goal_label,chart_state,port_art,port_art_caption,port_archive_button]:
		item.hide()
	map_view.setup_preview = show_chart
	_preview()
	if show_chart:
		_pick_chart_filter("all")
		map_legend.text = "■ 자국  ◆ 동맹  ▲ 교전  ○ 중립·기타 · 미참가국은 흐리게"
		map_view.reset_view()
		call_deferred("_focus_setup_map")
	call_deferred("_scroll_top")

func _focus_setup_map() -> void:
	if setup_section != "map" or not setup.is_visible_in_tree():
		return
	var side := str(_selected(start_nation,chosen_side))
	var ports: Array = map_view.current_ports
	var home := int(WORLD.data["homes"].get(side,-1))
	setup_map_home_key = "%s:%d" % [side,_country_preview_year()]
	if home<0 or home>=ports.size() or ports[home]["owner"]!=side:
		home = ports.find_custom(func(port): return port["owner"]==side)
	if home>=0:
		map_view.focus_port(home,2.5)
		map_view.select_port(home)
		port_info.text = "%s 기준 지도 · %s" % [_nation_name(side),str(ports[home]["name"])]
		return
	var theater: Dictionary = _theater_info()
	var focus: Array = theater["chart_focus"]
	map_view.focus_geography(float(focus[0]),float(focus[1]),float(focus[2]))
	map_view.select_port(-1)
	port_info.text = str(theater["title"])+" · 선택 국가의 보유 항구가 없습니다."

func _return_home() -> void:
	if campaign.battle_active:
		message.text = "전투 종료 후 메인 화면으로 돌아갈 수 있습니다."
		return
	if playtest_session:
		campaign = CampaignState.new()
		_home()
		return
	if not campaign.side.is_empty() and not saver.save(campaign):
		message.text = "저장하지 못했습니다. 캠페인은 그대로 유지합니다."
		return
	_home()

func _country_preview_year() -> int:
	return CampaignState.YEARS[_selected(start_year,0)] if start_year != null else 1939

func _brief_heading(owner: Control, caption: String) -> void:
	var label := _label(owner,caption)
	_display_heading(label,UI_SECTION_SIZE)

func _display_goal_title(title: String, side: String, year: int) -> String:
	return title.replace("태국 해군","시암 해군") if side == "th" and year == 1939 and campaign.start_month == 1 and not campaign.side.is_empty() else title

const CAMPAIGN_HISTORY = preload("res://data/campaign_history.json")
const COUNTRY_CONTEXT = preload("res://data/campaign_country_context.json")

func _phase_context(y: int) -> String:
	var period: Dictionary = ScenarioState.period(y)
	return str(period["context"].get(browse_sector,_theater_info()["wartime" if y >= 1942 else "early"]))

func _campaign_orders(trial, side: String) -> String:
	match str(trial.goal["mode"]):
		"world":
			return "어느 바다에서도 함대가 기항을 거절당하지 않도록, 전 해역의 항구를 우리 깃발 아래 두십시오. 동맹국 항구는 작전을 돕지만 우리 관할에는 들지 않습니다."
		"sea":
			return "함대가 정박과 보급을 이어갈 수 있도록 선택 해역에 우리 편의 항구망을 구축하십시오. 자국과 동맹의 거점이 모두 그 항로를 뒷받침합니다."
		"survival":
			return "함대를 먼 바다로 보내기에 앞서, 지금 가진 항구부터 지키십시오. 부두와 시장이 제 역할을 해야 외부의 지원이 끊겨도 함대가 출항할 수 있습니다."
	return str(COUNTRY_CONTEXT.data[side][1])

func _opening_balance(trial) -> String:
	var fleet_count := 0
	var hull_count := 0
	for fleet: Dictionary in trial.naval.fleets:
		if fleet["side"] == trial.side:
			fleet_count += 1
			hull_count += fleet["ships"].size()
	return "함대 %d개 · 함정 %d척 · 보유 항구 %d곳\n본거지 %s" % [fleet_count,hull_count,trial.owned_count(),_port_name(int(trial.goal["home"]))]

func _opening_relations(trial, year: int) -> String:
	var groups := {"war":PackedStringArray(),"ally":PackedStringArray(),"truce":PackedStringArray(),"peace":PackedStringArray(),"neutral":PackedStringArray(),"other":PackedStringArray()}
	for nation: String in trial.participants:
		if nation == trial.side:
			continue
		var relation: String = trial.diplomacy.relation(trial.side,nation)
		var key: String = relation if groups.has(relation) else "other"
		var group: PackedStringArray = groups[key]
		group.append(WebBrief.name_for(nation,year,nation,trial.start_month))
		groups[key] = group
	var lines: PackedStringArray = []
	for key: String in ["war","ally","truce","peace","neutral","other"]:
		var names: PackedStringArray = groups[key]
		if key in ["truce","other"] and names.is_empty():
			continue
		lines.append("%s · %s" % [{"war":"교전","ally":"동맹","truce":"휴전","peace":"평화(비교전)","neutral":"중립","other":"그 외"}[key],", ".join(names) if not names.is_empty() else "없음"])
	return "\n".join(lines)

# Older notes were written for different opening dates. Never present an old
# January situation as the December/May/October opening.
func _dated_history_entry(side: String, year: int) -> Dictionary:
	var valid: bool = year in [1939,1940,1942] or (year==1943 and side=="cn") or (year==1944 and side=="fi")
	if not valid:
		return {}
	return CAMPAIGN_HISTORY.data["briefs"].get(str(year),{}).get(side,{})

func _brief_historical_context(side: String, year: int, section: Control) -> Array:
	var entry: Dictionary = _dated_history_entry(side,year)
	if entry.is_empty():
		return []
	var paragraph := _label(section,str(entry["text"]))
	paragraph.add_theme_constant_override("line_spacing",4)
	return entry["sources"]

func _brief_historical_sources(source_ids: Array) -> void:
	for source_id in source_ids:
		var source: Array = CAMPAIGN_HISTORY.data["sources"][source_id]
		var link := LinkButton.new()
		link.text = "출처: " + str(source[0])
		link.uri = str(source[1])
		link.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		link.custom_minimum_size.y = 38
		link.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		link.tooltip_text = str(source[0])
		brief_body.add_child(link)

func _opening_reference_date(year: int) -> String:
	var opening: Dictionary = ScenarioState.period(year)
	return "%d년 %d월 %d일 기준" % [year,int(opening["month"]),int(opening["day"])]

func _brief_preview() -> void:
	if brief_body == null:
		return
	for child in brief_body.get_children():
		brief_body.remove_child(child)
		child.queue_free()
	var y: int = _country_preview_year()
	var side: String = str(_selected(start_nation,"jp"))
	var brief: Dictionary = WebBrief.country(side,y,campaign.scenario.month(y))
	var badge := _row(brief_body)
	var flag := TextureRect.new()
	flag.custom_minimum_size = Vector2(56,36)
	flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flag.texture = WebBrief.identity(side,y,campaign.scenario.month(y))
	flag.name = "OpeningNationIdentityIcon"
	flag.tooltip_text = WebBrief.identity_note(side) if not WebBrief.identity_note(side).is_empty() else "국가 식별용 해군기 표식 · 국가 국기와 같다는 뜻은 아닙니다."
	badge.add_child(flag)
	if not WebBrief.identity_note(side).is_empty():
		var navy_flag := TextureRect.new()
		navy_flag.custom_minimum_size = Vector2(36,24)
		navy_flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		navy_flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		navy_flag.texture = WebBrief.flag(side,y,campaign.scenario.month(y))
		navy_flag.tooltip_text = "당시 해군기"
		badge.add_child(navy_flag)
	# The heading needs the full card width on a narrow device; HFlow's
	# minimum-width label can otherwise collapse into one Korean glyph/line.
	var name_label := _label(brief_body,str(brief.get("title",_nation_name(side))))
	name_label.name="OpeningNationTitle"
	name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_display_heading(name_label,UI_SECTION_SIZE)
	var identity_caption := _label(brief_body,"국가 식별 · "+str(brief.get("title",_nation_name(side)))+" · "+(WebBrief.identity_note(side) if not WebBrief.identity_note(side).is_empty() else "해군기 도안 사용 (국기와 같다는 뜻은 아님)"))
	identity_caption.name = "OpeningNationIdentityCaption"
	identity_caption.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
	var ensign_caption := _label(brief_body,"당시 해군기 · 국가 대표 국기와 다를 수 있습니다.")
	ensign_caption.name = "HistoricalEnsignCaption"
	ensign_caption.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
	if side in ["uk","ca","au","nz","za"]:
		ensign_caption.text = _nation_name(side)+" · 해군기(국기 아님) · 영국·캐나다·호주·뉴질랜드·남아프리카연방 함정의 공통 White Ensign 도안"
	var historical_ensign := WebBrief.ensign_info(side,y,campaign.scenario.month(y))
	if not historical_ensign.is_empty():
		if brief.get("flag_kind","")=="civil-overlap":
			ensign_caption.text="내전 중립 식별 배지 · 실제 군함기 아님"
		_label(brief_body,str(historical_ensign.get("note",""))).add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		var ensign_source := LinkButton.new()
		ensign_source.name="HistoricalEnsignSource"
		ensign_source.text="해군기 역사 자료"
		ensign_source.uri=str(historical_ensign["source"])
		ensign_source.custom_minimum_size.y=38
		brief_body.add_child(ensign_source)
		if not str(historical_ensign.get("art_source","")).is_empty():
			var art_source := LinkButton.new()
			art_source.name="HistoricalEnsignArtSource"
			art_source.text="해군기 도안 출처 · "+str(historical_ensign["license"]).split(" / ")[0]
			art_source.uri=str(historical_ensign["art_source"])
			art_source.custom_minimum_size.y=38
			art_source.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			brief_body.add_child(art_source)
			if str(historical_ensign["license"]).begins_with("CC BY-SA"):
				_label(brief_body,str(historical_ensign["author"])+" · SVG→PNG").add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
				var license_source := LinkButton.new()
				license_source.text=str(historical_ensign["license"])
				license_source.uri=str(historical_ensign["license_url"])
				license_source.custom_minimum_size.y=38
				brief_body.add_child(license_source)
	var ensign_note: String = str(brief.get("flag_note",""))
	if not ensign_note.is_empty():
		_label(brief_body,ensign_note).add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
	var context := _paper(brief_body,Color("#263c44"),true)
	_brief_heading(context,"국가 상황 · 역사 배경")
	_label(context,"역사 기준일 · "+_opening_reference_date(y))
	var political:=ScenarioState.political_status(side,y)
	if not political.is_empty():
		var state:=_label(context,"정치 상태 · "+str(political["state"])+"\n"+str(political["detail"]))
		state.name="OpeningPoliticalStatus"
		if not political.get("game_bases",[]).is_empty():
			_label(context,"게임상 거점: "+", ".join(political["game_bases"])+" · 실제 영토 통치권과 구분합니다.").name="OpeningAbstractBases"
		var link:=LinkButton.new()
		link.text="정치 상태 출처"
		link.uri=str(political["source"])
		link.custom_minimum_size.y=38
		context.add_child(link)
	var opening: Dictionary = ScenarioState.period(y)
	var local: Dictionary = opening.get("country",{})
	if local.has(side):
		_label(context,str(local[side]))
	else:
		_label(context,_phase_context(y))
	_label(context,"게임에서 중점적으로 볼 국가 특성 · "+str(COUNTRY_CONTEXT.data[side][0]))
	if playtest_session:
		var leadership := _leadership_text(side,y*100+campaign.scenario.month(y))
		if not leadership.is_empty():
			_label(context,leadership)
	var historical_sources: Array = [ScenarioState.period(y)["source"]]
	for source_id in _brief_historical_context(side,y,context):
		if not source_id in historical_sources:
			historical_sources.append(source_id)
	var configured := _selected_opening(side,CampaignState.YEARS.find(y))
	if not configured.is_empty():
		var trial: CampaignState = configured["game"]
		var starting_profile: Dictionary = configured["profile"]
		var network: Dictionary = configured["network"]
		var strength := _paper(brief_body,Color("#263c44"),true)
		_brief_heading(strength,"시작 전력 · 실제 게임 배정")
		_label(strength,"시작 버튼을 누르면 적용되는 게임 편제·비축·전력입니다. 역사적 실측 숫자가 아닙니다.")
		_label(strength,_opening_balance(trial)).name = "OpeningFleetSummary"
		var stock: Dictionary = trial.economy.resources
		_label(strength,"시작 자금 %d백만 · 철강 %s · 식량 %s · 석유 %s · 부품 %s" % [trial.economy.gold,_tonnes(stock["steel"]),_tonnes(stock["food"]),_tonnes(stock["oil"]),_tonnes(stock["parts"])]).name = "OpeningStockSummary"
		var first_month := BudgetPlan.forecast(trial)
		# Every country/date receives a specific game-state chapter, independent
		# from the availability of an archival historical paragraph.
		_label(strength,_campaign_chapter(trial,first_month)).name = "OpeningStateChapter"
		var summary := _label(strength,_opening_forecast_text(first_month))
		summary.name = "OpeningCashForecast"
		var storage_note: String = trial.economy.material_storage_note()
		if not storage_note.is_empty():
			_label(strength,storage_note)
		if trial.economy.port_overhead_balance:
			_label(strength,trial.economy.PORT_OVERHEAD_RULE_NOTE)
		if starting_profile.has("trial_economy"):
			var trial_balance:Dictionary=starting_profile["trial_economy"]
			_label(strength,"플레이 테스트 경제 · 실제 정책 비교 가능. "+("대형 잉여 경제에 기존 행정비 적용: 첫 월 순증 %+d → %+d백만, 추가 운영비 %d백만." % [trial_balance["baseline"],trial_balance["surplus"],trial_balance["cost"]] if trial_balance["regular_operating_costs"] else "소규모 경제의 추가 행정비는 적용하지 않습니다.")).name="OpeningTrialEconomy"
		if not starting_profile.is_empty():
			_label(strength,starting_profile["challenge"])
			if starting_profile.has("national_focus"):
				_label(strength,"국가 경제 특성 · "+str(starting_profile["national_focus"])+"\n"+str(starting_profile["national_priority"])).name = "NationalOpeningEconomy"
			if bool(starting_profile.get("modeled",false)):
				_label(strength,"항만·생산 기반 게임 모델 · 실측 사료 수치가 아닙니다.")
			else:
				_label(strength,"플레이 비교를 위한 조정값이며 실제 보급량이 아닙니다." if y==1939 else "역사 배경을 반영한 게임 조정값이며 실제 보급량이나 편제표가 아닙니다.")
			for note: Array in starting_profile["sources"]:
				var ref := LinkButton.new()
				ref.text = "출처: "+str(note[0])
				ref.uri = note[1]
				ref.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
				ref.custom_minimum_size.y = 38
				ref.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				ref.tooltip_text = ref.text
				brief_body.add_child(ref)
		elif trial.alternate_history:
			_label(strength,"대체역사 모드 · 기본 시작 자원")
		else:
			_label(strength,"기본 게임 배정 · 이 조합은 역사형 시작 자원표가 아직 없습니다.")
		if trial.staff_council_enabled:
			_render_opening_staff(brief_body,trial)
		if not network.is_empty():
			var prewar := _paper(brief_body,Color("#263c44"),true)
			_brief_heading(prewar,"시작 인사와 교역")
			for officer: Dictionary in network["staff"]:
				var title: String = TRIAL_ROLES.get(officer["seat"],"함대 제독")
				_label(prewar,"%s · %s (역사상 %s)" % [title,officer["name"],officer["actual"]])
			_label(prewar,str(network["note"]))
			for route: Dictionary in trial.trade.routes:
				_label(prewar,"%s · %s %s %d / %d턴 재검토" % [WebBrief.name_for(route["partner"],y,route["partner"],trial.start_month),RES[route["resource"]],"수입" if route["direction"]=="buy" else "공급",route["quantity"],route["opening_review"]])
			for node: Array in network["sources"]:
				var link := LinkButton.new()
				link.text = "출처: "+str(node[0])
				link.uri=node[1]
				link.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
				link.custom_minimum_size.y=38
				link.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
				brief_body.add_child(link)
		var relations := _paper(brief_body,Color("#263c44"),true)
		_brief_heading(relations,"참가국 관계 · 실제 게임 시작")
		_label(relations,_opening_relations(trial,y)).name = "OpeningRelationsSummary"
		if not trial.ai.background_economies.is_empty():
			_label(relations,"비참가 국가 %d개는 비군사적 배경 경제로 참여합니다. 위 관계는 선택한 직접 참가국 기준입니다." % trial.ai.background_economies.size())
		var victory := _paper(brief_body,Color("#293e40"),true)
		_brief_heading(victory,"승리 조건")
		_label(victory,_display_goal_title(str(trial.outcome.get("title","")),side,y))
		var units := {"본토 유지":"개 항구","자국 항구":"개","경과 턴":"턴","해역 확보":"개 항구","보유 자금":"백만","본토 상업":"단계","국가 발전 과제":"개"}
		var goals := GridContainer.new()
		goals.columns = 1 if get_viewport_rect().size.x < 500.0 else 2
		goals.add_theme_constant_override("h_separation",6)
		goals.add_theme_constant_override("v_separation",4)
		victory.add_child(goals)
		for condition in trial.outcome.get("conditions",[]):
			var measure: String = str(condition[0])
			var target := "%s  %s%s" % [measure,str(condition[2]),units.get(measure,"")]
			if measure == "본토 유지":
				target = _goal_measure_label("본토 유지",trial)+" · " + _port_name(int(trial.goal["home"]))
			elif measure == "비교전 상태":
				target = "비교전 유지"
			elif measure in ["자국 항구","해역 확보","보유 자금","본토 상업","국가 발전 과제"]:
				target = _opening_threshold_text(measure,int(condition[1]),int(condition[2]),units[measure],trial)
			var label := _label(goals,target)
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			label.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		_brief_heading(brief_body,"해군본부의 지령")
		_label(brief_body,_campaign_orders(trial,side))
		_brief_ports(trial,brief.get("ports",[]),y)
	else:
		_label(brief_body,"플레이 국가를 포함해 참가국을 두 나라 이상 선택하세요.")
	_brief_historical_sources(historical_sources)

# Use identical, conservative history labels in setup and the game council.
func _staff_office_suffix(office: Dictionary) -> String:
	match str(office.get("basis","vacant")):
		"historical":return " · 확인된 재임: "+str(office.get("office",""))
		"specialist":return " · 당시 전문 분야·게임상 보직"
		"game":return " · 게임상 보직"
		"period_unverified":return " · 활동기간 미확인·게임 배치"
	return ""

func _render_opening_staff(parent: Control, trial: CampaignState) -> void:
	var staff := _paper(parent,Color("#263c44"),true)
	staff.name = "OpeningStaff"
	_brief_heading(staff,"시작 참모 7인 · 실제 초기 인사")
	var offices := trial.staff_offices()
	var named: int = offices.filter(func(o):return o["basis"]!="vacant").size()
	var historical: int = offices.filter(func(o):return o["basis"]=="historical").size()
	_label(staff,"실명 참모 %d/7 · 확인된 재임 %d · 대행 %d" % [named,historical,7-named]).name = "OpeningStaffSummary"
	_label(staff,"확인된 역사 재임과 게임상 보직을 구분합니다. 자료가 부족한 자리는 대행 또는 활동기간 미확인으로 표시합니다.").add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
	for office: Dictionary in offices:
		var role: String = office["role"]
		var line := _label(staff,COUNCIL_OFFICES[role]+" · "+str(office["name"])+_staff_office_suffix(office))
		line.name = "OpeningStaff_"+role
		line.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		var source: Variant = office.get("source","")
		var url: String = str(source[1]) if source is Array and source.size()>=2 else (str(source) if source is String else "")
		if url.begins_with("https://"):
			var link := LinkButton.new()
			link.name = "OpeningStaffSource_"+role
			link.text = "재임·인물 근거: "+str(office["name"])
			link.uri = url
			link.tooltip_text = str(source[0])+"\n"+url if source is Array and source.size()>=2 else url
			link.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
			link.custom_minimum_size.y = 38
			link.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			staff.add_child(link)

func _opening_forecast_text(estimate: Dictionary) -> String:
	var rates: Dictionary = estimate["delta"]
	return "첫 월말 예상 · 순자금 %+d백만 · 유지비 %d백만\n철강 %s · 식량 %s · 석유 %s · 부품 %s\n현재 배치·등록 교역 기준. 턴 중 명령과 사건에 따라 달라질 수 있습니다." % [estimate["cash_delta"],estimate["upkeep"],_tonnes(rates["steel"],true),_tonnes(rates["food"],true),_tonnes(rates["oil"],true),_tonnes(rates["parts"],true)]

func _goal_measure_label(measure: String, game: Variant = null) -> String:
	if measure=="해역 확보":return AFFILIATED_REGION_GOAL
	var g = campaign if game==null else game
	if g!=null and not g.side.is_empty():
		var home: int=int(g.goal.get("home",-1))
		if home>=0 and home<g.ports.size() and not str(g.ports[home].get("historical_control","")).is_empty():
			if measure=="본토 유지":return "게임 운영 거점 유지"
			if measure=="본토 상업":return "게임 운영 거점 상업"
	return measure

func _opening_threshold_text(measure: String, current: int, target: int, unit: String, game: Variant = null) -> String:
	measure = _goal_measure_label(measure,game)
	if current >= target:
		return "%s · 충족 (현재 %d%s, 기준 %d%s 이상)" % [measure,current,unit,target,unit]
	return "%s · 현재 %d%s / 목표 %d%s 이상" % [measure,current,unit,target,unit]

func _brief_ports(trial, references: Array, year: int) -> void:
	_brief_heading(brief_body,"주요 항구")
	var groups: Dictionary = CampaignPortBrief.groups(trial,references)
	var names := {"own":"게임상 보유 항구","enemy":"교전국 거점","recapture":"탈환 대상","other":"동맹·기타"}
	var palette := {"own":Color("#9fe0d1"),"enemy":Color("#ff9d91"),"recapture":Color("#f2c777"),"other":Color("#c0d4df")}
	for key in ["own","enemy","recapture","other"]:
		if groups[key].is_empty():
			if key == "enemy" or key == "recapture":
				var none := _label(brief_body,"%s · 없음" % names[key])
				none.add_theme_color_override("font_color",Color("#9fb2bc"))
				none.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
			continue
		var plate := PanelContainer.new()
		var style := _command_style(Color("#203643"),palette[key].darkened(0.48))
		style.border_width_left = 3
		style.content_margin_left = 7
		style.content_margin_right = 6
		style.content_margin_top = 3
		style.content_margin_bottom = 3
		plate.add_theme_stylebox_override("panel",style)
		brief_body.add_child(plate)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",7)
		plate.add_child(row)
		var art := TextureRect.new()
		var first_port: Dictionary = groups[key][0]["port"]
		art.texture = ART.harbor(first_port)
		art.tooltip_text = str(first_port["name"])+" 삽화"
		art.custom_minimum_size = Vector2(58,38)
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		row.add_child(art)
		var body := VBoxContainer.new()
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_theme_constant_override("separation",2)
		row.add_child(body)
		var header := _label(body,names[key])
		header.add_theme_color_override("font_color",palette[key])
		header.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		var values: PackedStringArray = []
		for entry in groups[key]:
			var port: Dictionary = entry["port"]
			var owner: String = str(port["owner"])
			var qualifier: String = str(port["kind"]) if key == "own" else (WebBrief.name_for(owner,year,_nation_name(owner),campaign.scenario.month(year)) if owner != "neutral" else "미소속")
			if not str(port.get("historical_control","")).is_empty():
				qualifier += " / 가상 운영 거점·시작 역사: "+str(port["historical_control"])
			if entry["required"]:
				qualifier += " / 필수"
			else:
				if key == "other" and trial.diplomacy.relation(trial.side,owner) == "ally":
					qualifier += " / 동맹"
			values.append("%s (%s)" % [port["name"],qualifier])
		var line := _label(body," · ".join(values))
		line.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
		if key == "recapture":
			var note := _label(body,"‘필수’ 표시가 없으면 선택 목표입니다.")
			note.add_theme_color_override("font_color",Color("#a9c1cd"))
			note.add_theme_font_size_override("font_size",12)

const RELATION_INKS := {"war":Color("#ffaaa1"),"ally":Color("#91e2be"),"neutral":Color("#f1d28b"),"other":Color("#a9cdf5")}
var faction_chips: Dictionary = {}

func _refresh_faction_choices(relations) -> void:
	for key in faction_chips:
		faction_chips[key].set_pressed_no_signal(key == selected_group)
	for child in faction_body.get_children():
		faction_body.remove_child(child)
		child.queue_free()
	var y: int = _country_preview_year()
	var selected: Array = _active_participants()
	var countries: Array = WebBrief.edition(y).get("countries",{}).keys()
	var groups := {"war":[],"ally":[],"neutral":[],"other":[]}
	var name_map := {"war":"교전","ally":"동맹","neutral":"중립","other":"그 외"}
	var fixed_world: bool = _selected(start_goal,"national") == "world"
	var priority: Array = _automatic_participants()
	for key in countries:
		if key == chosen_side:
			continue
		var kind: String = relations.relation(chosen_side,key)
		if not kind in ["war","ally"]:
			kind = "neutral" if GOALS.data[key][0] == "neutral" else "other"
			if kind == "neutral":
				for peer in countries:
					if peer != key and relations.relation(key,peer) in ["war","ally"]:
						kind = "other"
						break
		groups[kind].append(key)
	participant_count.text = "%d개국 참가 · 플레이 국가 포함" % selected.size()
	if not fixed_world and not participant_toggle.button_pressed and int(_selected(start_scope,0))==0:
		participant_count.text = "핵심 %d개국 · 배경 외교·경제 %d개국" % [selected.size(),GOALS.data.size()-selected.size()]
	participant_toggle.disabled = fixed_world
	var choices: Array = []
	for kind in ["war","ally","neutral","other"]:
		if not selected_group in ["active","all",kind]:
			continue
		groups[kind].sort_custom(func(a,b):
			if selected.has(a) != selected.has(b):
				return selected.has(a)
			var ai: int = priority.find(a)
			var bi: int = priority.find(b)
			return (ai if ai >= 0 else 99) < (bi if bi >= 0 else 99) if ai != bi else countries.find(a) < countries.find(b)
		)
		for key in groups[kind]:
			if selected_group != "active" or selected.has(key):
				choices.append([key,kind])
	if choices.is_empty():
		_label(faction_body,"해당하는 국가가 없습니다.")
		return
	var per_page := 6
	var page_count: int = ceili(float(choices.size())/per_page)
	faction_page = clampi(faction_page,0,page_count-1)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",5)
	grid.add_theme_constant_override("v_separation",3)
	faction_body.add_child(grid)
	for index in range(faction_page*per_page,mini((faction_page+1)*per_page,choices.size())):
		var key: String = choices[index][0]
		var kind: String = choices[index][1]
		var title: String = WebBrief.name_for(key,y,key,campaign.scenario.month(y))
		var edit: bool = participant_toggle.button_pressed and not fixed_world
		var action: Callable = _toggle_participant.bind(key) if edit else _view_setup_country.bind(key)
		var relation_label: String = name_map[kind] + (" · 참가" if selected.has(key) and edit else "")
		var button := _button(grid,"",action)
		_compact_setup_button(button,44,13)
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		button.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
		button.clip_contents = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.tooltip_text = title + " · " + name_map[kind] + (" · 참가 중" if selected.has(key) else " · 미참가")
		button.accessibility_name = button.tooltip_text
		if selected.has(key):
			button.add_theme_stylebox_override("normal",_command_style(Color("#293f49"),Color("#b79a68")))
		var card := HBoxContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(card)
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.offset_left = 7
		card.offset_right = -5
		var flag := TextureRect.new()
		flag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		flag.texture = WebBrief.identity(key,y,campaign.scenario.month(y))
		flag.custom_minimum_size.x = 23
		flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		card.add_child(flag)
		var words := VBoxContainer.new()
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		words.add_theme_constant_override("separation",0)
		card.add_child(words)
		for value in [title,relation_label]:
			var line := _label(words,value)
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			line.autowrap_mode = TextServer.AUTOWRAP_OFF
			line.clip_text = true
			line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			line.add_theme_font_size_override("font_size",UI_DETAIL_SIZE)
			if value == relation_label:
				line.add_theme_color_override("font_color",RELATION_INKS[kind])
		if edit and selected.size() <= 2 and selected.has(key):
			button.disabled = true
	if page_count > 1:
		var pages := HBoxContainer.new()
		faction_body.add_child(pages)
		_button(pages,"이전",func(): faction_page -= 1; _preview()).disabled = faction_page == 0
		_page_label(pages,faction_page+1,page_count)
		_button(pages,"다음",func(): faction_page += 1; _preview()).disabled = faction_page == page_count-1

func _page_label(parent: Control, page: int, total: int) -> void:
	var caption := _label(parent,"%d / %d" % [page,total])
	caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func _view_setup_country(key: String) -> void:
	var id: int = int(WORLD.data["homes"].get(key,-1))
	if id < 0 or not setup.is_visible_in_tree():
		return
	_open_setup_section("map")
	call_deferred("_focus_preview_country",id)

func _focus_preview_country(id: int) -> void:
	map_view.focus_port(id,2.25)
	map_view.select_port(id)
	_show_port(id)

func _toggle_participant(key: String) -> void:
	if key == chosen_side or not participant_toggle.button_pressed:
		return
	if manual_participants.has(key):
		if manual_participants.size() <= 2:
			participant_count.text = "플레이 국가를 포함해 2개 이상 필요합니다."
			return
		manual_participants.erase(key)
	else:
		manual_participants.append(key)
	_preview()

func _toggle_manual_participants(enabled: bool) -> void:
	start_scope.disabled = enabled
	if enabled:
		manual_participants = _automatic_participants()
	else:
		manual_participants.clear()
	_preview()

func _automatic_participants() -> Array:
	var count: int = 27 if _selected(start_goal,"national") == "world" else int(_selected(start_scope,0))
	if count==0:
		var recommendation:Array=ScenarioState.recommended_participants(chosen_side,_country_preview_year())
		if not recommendation.is_empty():return recommendation
		count=4
	return ScenarioState.ANCHORS.data[str(_country_preview_year())]["defaults"][chosen_side][str(count)].duplicate()

func _year_changed(_unused: int) -> void:
	var keep := str(_selected(start_nation,chosen_side))
	var opening := ScenarioState.period(_country_preview_year())
	var follow_recommendation := not setup_theater_pinned and not setup_country_pinned
	if follow_recommendation:
		browse_sector = opening["lead"]
		nation_page = 0
	_filter_nations()
	if follow_recommendation:
		var recommended: Array = opening["theaters"].get(browse_sector,[])
		if not recommended.is_empty():
			_select_value(start_nation,recommended[0])
	if setup_country_pinned and not _select_value(start_nation,keep) and GOALS.data.has(keep):
		for sector: Dictionary in CAMPAIGN_THEATERS.data["theaters"]:
			if sector["keys"].has(keep):
				browse_sector=sector["key"]
				_filter_nations()
				_select_value(start_nation,keep)
				break
	setup_reveal_country = setup_country_pinned
	_preview()


func _paper(parent: Control, color: Color = Color("#172b37"), compact: bool = false) -> VBoxContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color("#526563")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 13
	style.content_margin_right = 13
	var dense: bool = parent == setup
	style.content_margin_top = 4 if dense else (6 if compact else 9)
	style.content_margin_bottom = style.content_margin_top
	panel.add_theme_stylebox_override("panel",style)
	parent.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",3 if dense else (5 if compact else 7))
	panel.add_child(stack)
	return stack

func _display_heading(label: Label, px: int) -> void:
	label.add_to_group("sd_display_font")
	label.add_theme_font_override("font",theme.default_font if type_choice == 0 else DisplayFont)
	label.add_theme_font_size_override("font_size",px)
	label.add_theme_color_override("font_color",Color("#f4d69b"))

func _mark(button: Button, symbol: String, primary: bool = false) -> void:
	if not symbol.is_empty():
		button.icon = load("res://assets/interface/" + symbol + ".svg") as Texture2D
		button.add_theme_constant_override("icon_max_width",19)
	if primary:
		button.add_theme_color_override("font_color",Color("#ffedd0"))
		button.add_theme_stylebox_override("normal", _command_style(Color("#685137"), Color("#b69c67")))
		button.add_theme_stylebox_override("hover", _command_style(Color("#796143"), Color("#e4c784")))

func _focus_dossier() -> void:
	var scroll: ScrollContainer = $Center
	scroll.scroll_vertical += roundi(dossier_header.get_global_rect().position.y - scroll.get_global_rect().position.y)

func _command_style(bg: Color, edge: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = edge
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	style.content_margin_left = 11
	style.content_margin_right = 11
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func _setup_footer() -> void:
	setup_footer = PanelContainer.new()
	add_child(setup_footer)
	setup_footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	setup_footer.offset_top = -SETUP_FOOTER_HEIGHT
	setup_footer.offset_bottom = 0
	setup_footer.z_index = 2
	var plate := _command_style(Color("#162b36"),Color("#857b5b"))
	plate.set_corner_radius_all(0)
	plate.content_margin_top = 3
	plate.content_margin_bottom = 3
	setup_footer.add_theme_stylebox_override("panel",plate)
	var controls := HBoxContainer.new()
	controls.alignment = BoxContainer.ALIGNMENT_END
	controls.add_theme_constant_override("separation",8)
	setup_footer.add_child(controls)
	setup_jump = _button(controls,"아래 ↓",_setup_scroll_shortcut)
	_compact_setup_button(setup_jump,UI_TAP_HEIGHT,UI_CONTROL_SIZE)
	setup_jump.hide()
	$Center.get_v_scroll_bar().value_changed.connect(func(_value): _refresh_setup_scroll_shortcut())
	$Center.get_v_scroll_bar().changed.connect(_refresh_setup_scroll_shortcut)
	_compact_setup_button(_button(controls,"취소",_home),UI_TAP_HEIGHT,UI_CONTROL_SIZE)
	start_button = _button(controls,"캠페인 시작",_start_campaign)
	_mark(start_button,"next",true)
	_compact_setup_button(start_button,UI_TAP_HEIGHT,UI_CONTROL_SIZE)
	setup_footer.hide()

# Let touch events reach the ScrollContainer instead of ending at a card.
# Release activation prevents opening a drop-down on the first pixel of a swipe.
func _compact_setup_button(button: BaseButton, height: int, font_size: int) -> void:
	button.custom_minimum_size.y = height
	button.add_theme_font_size_override("font_size",font_size)
	for state in ["normal","hover","pressed","hover_pressed","focus","disabled"]:
		var current := button.get_theme_stylebox(state)
		if current == null:
			continue
		var inset := current.duplicate() as StyleBox
		inset.content_margin_top = 2
		inset.content_margin_bottom = 2
		button.add_theme_stylebox_override(state,inset)

func _enable_setup_touch_scroll(control: Control, compact: bool = true) -> void:
	if control.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		control.mouse_filter = Control.MOUSE_FILTER_PASS
	if control is BaseButton:
		control.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
		if compact:
			_compact_setup_button(control,UI_TAP_HEIGHT,UI_CONTROL_SIZE)
		# The enclosing gesture handler delivers clicks once; native mouse
		# activation can otherwise bypass it on a browser's synthesized click.
		var parent := control.get_parent()
		while parent != null and not parent is Window:
			if parent is CouncilTouchScroll:
				control.button_mask = 0
				break
			parent = parent.get_parent()
	for child in control.get_children():
		if child is Control:
			_enable_setup_touch_scroll(child,compact)

func _briefing_source_at(point: Vector2) -> LinkButton:
	# Source links may be nested in the starting-staff card. Retain the outer
	# touch scroller's tap-versus-drag behavior for all visible source links.
	for control in brief_body.find_children("*","LinkButton",true,false):
		if control.is_visible_in_tree() and control.get_global_rect().has_point(point):
			return control
	return null

func _fleet_touch_button_at(node: Control, point: Vector2) -> BaseButton:
	if not node.is_visible_in_tree() or (node.clip_contents and not node.get_global_rect().has_point(point)):
		return null
	if node is BaseButton and not node.disabled and node.get_global_rect().has_point(point):
		return node
	var children := node.get_children()
	for i in range(children.size()-1,-1,-1):
		if children[i] is Control:
			var target := _fleet_touch_button_at(children[i],point)
			if target!=null:
				return target
	return null

func _campaign_native_input_at(node: Control, point: Vector2) -> bool:
	if not node.is_visible_in_tree() or (node.clip_contents and not node.get_global_rect().has_point(point)):
		return false
	# Text and numeric controls keep their native editing/stepper interaction.
	if (node is LineEdit or node is TextEdit or node is SpinBox) and node.get_global_rect().has_point(point):
		return true
	for child in node.get_children():
		if child is Control and _campaign_native_input_at(child,point):
			return true
	return false

func _fleet_touch_pan(scroller: ScrollContainer, point: Vector2) -> void:
	var delta: Vector2 = fleet_touch_point-point
	fleet_touch_dragged = fleet_touch_dragged or delta.length() >= 8.0
	if fleet_touch_dragged:
		var bar := scroller.get_v_scroll_bar()
		scroller.scroll_vertical = clampi(fleet_touch_scroll+roundi(delta.y),0,maxi(0,roundi(bar.max_value-bar.page)))

var touch_from_report := false

func _handle_fleet_touch(event: InputEvent) -> bool:
	# The month report shares the outer scroller with the fleet page.
	var report_active: bool = is_instance_valid(settlement_panel) and settlement_panel.is_visible_in_tree()
	var target_panel: Control = fleet_touch_panel if active_game_page==0 and is_instance_valid(fleet_touch_panel) and fleet_touch_panel.is_visible_in_tree() else null
	# These pages use the same outer vertical scroll; leave the tactical board's own gestures alone.
	if active_game_page in [1,2,4] and is_instance_valid(tabs) and tabs.is_visible_in_tree() and tabs.current_tab==active_game_page:
		target_panel = tabs.get_tab_control(active_game_page)
	if report_active:
		var report_rect := settlement_panel.get_global_rect()
		if touch_from_report or (event is InputEventScreenTouch and event.pressed and report_rect.has_point(event.position)) or (event is InputEventMouse and report_rect.has_point(event.position) and fleet_touch_index==-1):
			target_panel = settlement_panel
	if not is_instance_valid(target_panel):
		fleet_touch_index = -1
		touch_from_report = false
		fleet_touch_candidate = null
		fleet_touch_owned = false
		return false
	var scroller := $Center as ScrollContainer
	var area := target_panel.get_global_rect().intersection(scroller.get_global_rect())
	if event is InputEventMouse and event.device==InputEvent.DEVICE_ID_EMULATION:
		var bar := scroller.get_v_scroll_bar()
		if bar.visible and bar.get_global_rect().has_point(event.position) and fleet_touch_index==-1:
			return false
		return fleet_touch_owned or (event is InputEventMouseButton and area.has_point(event.position) and not _campaign_native_input_at(target_panel,event.position))
	if event is InputEventScreenTouch:
		if event.pressed:
			if fleet_touch_index!=-1:
				return area.has_point(event.position)
			fleet_touch_owned = false
			var bar := scroller.get_v_scroll_bar()
			if not area.has_point(event.position) or (bar.visible and bar.get_global_rect().has_point(event.position)) or _campaign_native_input_at(target_panel,event.position):
				return false
			fleet_touch_owned = true
			fleet_touch_index = event.index
			fleet_touch_point = event.position
			fleet_touch_scroll = scroller.scroll_vertical
			fleet_touch_dragged = false
			touch_from_report = target_panel==settlement_panel
			fleet_touch_candidate = _fleet_touch_button_at(target_panel,event.position)
			return true
		if event.index==fleet_touch_index:
			if not event.canceled:
				_fleet_touch_pan(scroller,event.position)
			var target := fleet_touch_candidate
			fleet_touch_index = -1
			fleet_touch_candidate = null
			touch_from_report = false
			if not event.canceled and not fleet_touch_dragged and is_instance_valid(target) and not target.disabled and area.has_point(event.position) and _fleet_touch_button_at(target_panel,event.position)==target:
				if target is OptionButton:
					target.show_popup()
				else:
					if target is CheckButton or target is CheckBox:
						target.button_pressed = not target.button_pressed
					target.pressed.emit()
			return true
	if event is InputEventScreenDrag and event.index==fleet_touch_index:
		_fleet_touch_pan(scroller,event.position)
		return true
	return false

func _input(event: InputEvent) -> void:
	if _handle_fleet_touch(event):
		get_viewport().set_input_as_handled()
		return
	if not is_instance_valid(brief_body) or not brief_body.is_visible_in_tree():
		briefing_touch = -1
		return
	var scroller: ScrollContainer = $Center
	if event is InputEventScreenTouch:
		if event.pressed:
			var body_rect: Rect2 = brief_body.get_parent().get_global_rect().intersection(scroller.get_global_rect())
			if briefing_touch != -1 or not body_rect.has_point(event.position):
				return
			briefing_touch = event.index
			briefing_touch_origin = event.position
			briefing_last_point = event.position
			briefing_scroll_origin = scroller.scroll_vertical
			briefing_dragged = false
			briefing_link = _briefing_source_at(event.position)
		elif event.index == briefing_touch:
			briefing_touch = -1
			if not event.canceled and not briefing_dragged and is_instance_valid(briefing_link) and _briefing_source_at(event.position) == briefing_link:
				OS.shell_open(briefing_link.uri)
			briefing_link = null
		else:
			return
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == briefing_touch:
		briefing_last_point = event.position
		var distance := briefing_touch_origin.y - briefing_last_point.y
		if briefing_dragged or absf(distance) >= 6.0:
			briefing_dragged = true
			var limit := maxi(0,floori(scroller.get_v_scroll_bar().max_value-scroller.get_v_scroll_bar().page))
			scroller.scroll_vertical = clampi(briefing_scroll_origin+roundi(distance),0,limit)
		get_viewport().set_input_as_handled()
	elif event.device == InputEvent.DEVICE_ID_EMULATION and event is InputEventMouse and (briefing_touch != -1 or brief_body.get_parent().get_global_rect().intersection(scroller.get_global_rect()).has_point(event.position)):
		get_viewport().set_input_as_handled()

func _refresh_setup_scroll_shortcut() -> void:
	if not is_instance_valid(setup_jump):
		return
	var bar: VScrollBar = $Center.get_v_scroll_bar()
	var limit := maxf(0.0,bar.max_value-bar.page)
	setup_jump.visible = setup_frame.visible and setup_section != "map" and limit > 8.0
	if not setup_jump.visible:
		return
	var down: bool = bar.value < limit/2.0
	setup_jump.text = "아래 ↓" if down else "위로 ↑"
	setup_jump.tooltip_text = "이 탭 맨 아래로 이동" if down else "이 탭 맨 위로 이동"

func _setup_scroll_shortcut() -> void:
	var bar: VScrollBar = $Center.get_v_scroll_bar()
	var limit := maxf(0.0,bar.max_value-bar.page)
	$Center.scroll_vertical = roundi(limit) if bar.value < limit/2.0 else 0

func _build_setup_selector(parent: Control, option: OptionButton, label: String) -> void:
	_label(parent,label)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation",6)
	grid.add_theme_constant_override("v_separation",4)
	parent.add_child(grid)
	var chips: Array[Button] = []
	for i in range(option.item_count):
		var chip := _button(grid,option.get_item_text(i),_select_setup_chip.bind(option,i))
		chip.set_meta("option_index",i)
		chip.toggle_mode = true
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		chips.append(chip)
	setup_selector_chips[option] = chips
	_update_option_caption(option)

func _select_setup_chip(option: OptionButton, index: int) -> void:
	if index < 0 or index >= option.item_count:
		return
	_select_value(option,option.get_item_metadata(index))
	_preview()

func _setup_columns() -> void:
	var is_setup: bool = setup_frame.visible and not home_screen.visible
	var width: float = get_viewport_rect().size.x
	if is_instance_valid(setup_mobile_choices):
		setup_mobile_choices.visible = width < 540.0
		start_difficulty.visible = not setup_mobile_choices.visible
		start_goal.visible = not setup_mobile_choices.visible
	settlement_panel.custom_minimum_size.x = clampf(width - 32.0, 160.0, 780.0)
	faction_filters.columns = 6 if width >= 700.0 else 3
	var narrow_shell: bool = home_screen.visible or academy.visible
	var padding: float = maxf(7,(width-690)/2.0) if is_setup else (maxf(7,(width-760)/2.0) if narrow_shell else 0.0)
	# Keep a small touch-safe inset on the game shell; the desktop and the
	# independently centered setup/home layouts retain their original spacing.
	if not is_setup and not narrow_shell and width < 540.0:
		padding = 4.0
	$Center.offset_left = padding
	$Center.offset_right = -padding
	var pixels := get_window().size
	var docked: bool = is_setup and (width<700.0 or pixels.y<=460)
	var target: Control = setup_tabs_dock if docked else setup
	if setup_tabs_row.get_parent()!=target:
		setup_tabs_row.reparent(target,false)
		if not docked:
			setup.move_child(setup_tabs_row,setup_tabs_index)
	setup_tabs_dock.visible = docked
	setup_tabs_dock.offset_left = padding
	setup_tabs_dock.offset_right = -padding
	$Center.offset_top = 50.0 if docked else 0.0
	var game_docked:bool=is_instance_valid(compact_game_dock) and game_panel.visible and not is_setup and not home_screen.visible
	var dock_height:float=55.0
	if is_instance_valid(compact_game_dock):
		compact_game_dock.visible=game_docked
		for shortcut:Button in game_dock_wide_buttons:
			shortcut.visible=width>=700.0
		# Theme padding and larger touch targets can increase the panel minimum.
		# Re-anchor to the viewport rather than letting a minimum-size expansion
		# push the fixed commands below the display after a rotation/resize.
		dock_height=maxf(55.0,ceilf(compact_game_dock.get_combined_minimum_size().y))
		compact_game_dock.offset_top=-(dock_height+1.0)
		compact_game_dock.offset_bottom=-1.0
	$Center.offset_bottom = -(SETUP_FOOTER_HEIGHT+2.0) if is_setup else (-(dock_height+3.0) if game_docked else 0.0)
	$Center.scroll_deadzone = 8 if is_setup and width < 700.0 else 0
	call_deferred("_refresh_setup_scroll_shortcut")
	setup_footer.offset_left = padding
	setup_footer.offset_right = -padding
	for grid in [time_cards,theater_cards]:
		grid.columns = 3 if width >= 700.0 else 2
	nation_cards.columns = 4 if width >= 700.0 else 3
	start_year.hide()
	time_cards.show()
	time_cards.columns = 1
	theater_cards.show()
	start_nation.hide()
	nation_cards.show()
	if is_setup:
		map_view.custom_minimum_size.y = 215 if width < 700.0 else 325
	else:
		_apply_map_height()
	if is_instance_valid(map_expand_button):
		map_expand_button.visible=not is_setup and game_panel.visible and active_game_page<0

func _apply_map_height() -> void:
	var size := get_viewport_rect().size
	var narrow:bool = size.x<540.0
	var normal:float = 315.0 if narrow else 310.0
	var large:float = clampf(size.y-140.0,normal+50.0,560.0)
	map_view.custom_minimum_size.y=large if map_expanded else normal

func _toggle_map_expansion() -> void:
	if campaign.side.is_empty() or active_game_page>=0 or not game_panel.visible:
		return
	map_expanded=not map_expanded
	map_expand_button.text="지도 작게" if map_expanded else "지도 크게"
	_apply_map_height()
	_scroll_to_game_map.call_deferred()

func _date_card(yi: int) -> void:
	start_year.select(yi)
	_year_changed(yi)

func _theater_card(key: String) -> void:
	setup_country_pinned = false
	setup_theater_pinned = true
	browse_sector = key
	nation_page = 0
	_filter_nations()
	_preview()

func _country_card(key: String) -> void:
	if _select_value(start_nation,key):
		setup_country_pinned = true
		_preview()

func _country_list_changed(_unused: int) -> void:
	setup_country_pinned = true
	_preview()

func _render_setup_cards() -> void:
	var y: int = _country_preview_year()
	var scope: Dictionary = {}
	for item in CAMPAIGN_THEATERS.data["theaters"]:
		if item["key"] == browse_sector:
			scope = item
			break
	var small: bool = get_viewport_rect().size.x < 700.0
	for grid in [time_cards,theater_cards,nation_cards,nation_pages]:
		for child in grid.get_children():
			grid.remove_child(child)
			child.queue_free()
	for yi in range(CampaignState.YEARS.size()):
		var yr: int = CampaignState.YEARS[yi]
		var date := "%d년 %d월" % [yr,campaign.scenario.month(yr)]
		var b := _setup_card(time_cards,date+" · "+campaign.scenario.TITLES[yr],yi == start_year.selected,_date_card.bind(yi))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text = "%d년 %d월 %d일 기준 · %s" % [yr,campaign.scenario.month(yr),int(ScenarioState.period(yr)["day"]),campaign.scenario.TITLES[yr]]
		_compact_setup_button(b,40 if small else 36,UI_CONTROL_SIZE)
	var recommended: Dictionary = ScenarioState.period(y)["theaters"]
	var theater_view: Array = CAMPAIGN_THEATERS.data["theaters"].duplicate()
	var lead: String = str(ScenarioState.period(y)["lead"])
	theater_view.sort_custom(func(a,b): return a["key"] == lead and b["key"] != lead)
	for item in theater_view:
		if not expanded_choices and not recommended.has(item["key"]) and item["key"] != browse_sector:
			continue
		var button := _setup_card(theater_cards,str(item["title"]),item["key"]==browse_sector,_theater_card.bind(str(item["key"])))
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_compact_setup_button(button,UI_TAP_HEIGHT if small else UI_COMPACT_HEIGHT,UI_CONTROL_SIZE)
	_setup_card(theater_cards,"추천만 보기" if expanded_choices else "다른 국가·전역",false,func():
		expanded_choices = not expanded_choices
		nation_page = 0
		setup_reveal_country = setup_country_pinned
		_render_setup_cards())
	var keys: Array = scope.get("keys",[]).duplicate()
	if not expanded_choices and recommended.has(browse_sector):
		keys = recommended[browse_sector].duplicate()
		var selected: String = str(_selected(start_nation,""))
		if not selected.is_empty() and selected not in keys:
			keys.append(selected)
	elif not expanded_choices:
		keys = keys.slice(0,4)
		var selected: String = str(_selected(start_nation,""))
		if not selected.is_empty() and selected not in keys:
			keys.append(selected)
	var per_page: int = 6 if small else 8
	var page_count: int = maxi(1,ceili(float(keys.size())/per_page))
	if setup_reveal_country:
		setup_reveal_country = false
		var selected_index: int = keys.find(str(_selected(start_nation,"")))
		if selected_index>=0:
			nation_page = floori(float(selected_index)/per_page)
	nation_page = clampi(nation_page,0,page_count-1)
	for i in range(nation_page*per_page,mini((nation_page+1)*per_page,keys.size())):
		var key: String = str(keys[i])
		var b := _setup_card(nation_cards,WebBrief.name_for(key,y,key,campaign.scenario.month(y)),key==str(_selected(start_nation,"jp")),_country_card.bind(key))
		b.icon = WebBrief.identity(key,y,campaign.scenario.month(y))
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if small else HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_CENTER if small else VERTICAL_ALIGNMENT_TOP
		b.add_theme_constant_override("icon_max_width",21 if small else 32)
		_compact_setup_button(b,UI_TAP_HEIGHT if small else 44,UI_CONTROL_SIZE)
		if small:
			var palette := b.get_theme_stylebox("normal").duplicate() as StyleBoxFlat
			palette.content_margin_left = 4
			palette.content_margin_right = 4
			b.add_theme_stylebox_override("normal",palette)
	nation_pages.visible = page_count > 1
	if nation_pages.visible:
		var prev := _button(nation_pages,"이전",func(): nation_page -= 1; _render_setup_cards())
		prev.disabled = nation_page == 0
		_page_label(nation_pages,nation_page+1,page_count)
		var next := _button(nation_pages,"다음",func(): nation_page += 1; _render_setup_cards())
		next.disabled = nation_page >= page_count-1
		_enable_setup_touch_scroll(nation_pages)
	sector_context_row.text = _phase_context(y)

func _setup_card(grid: GridContainer, caption: String, active: bool, event: Callable) -> Button:
	var b := _button(grid,caption,event)
	_enable_setup_touch_scroll(b)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.clip_text = true
	b.custom_minimum_size = Vector2(0,50 if get_viewport_rect().size.x <= 360 else 44)
	b.add_theme_font_size_override("font_size",UI_CONTROL_SIZE)
	b.add_theme_stylebox_override("normal",_command_style(Color("#6b5436") if active else Color("#2d4843"),Color("#d3b57d") if active else Color("#758277")))
	return b

func _posting_candidate_details(seat: String, key: String, owner: Window) -> void:
	var entry: Dictionary = strategy_trial.person_entry(campaign,key)
	if entry.is_empty():
		return
	var role := seat.get_slice(":",2) if seat.begins_with("fleet:") else seat
	var dialog := AcceptDialog.new()
	dialog.title = "인물 정보"
	dialog.ok_button_text = "인사 화면으로"
	var frame := VBoxContainer.new()
	dialog.add_child(frame)
	var scroll := ScrollContainer.new()
	_configure_meeting_scroll(scroll)
	frame.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	_display_heading(_label(content,str(entry["name"])),19)
	var rank := str(entry.get("rank",""))
	_label(content,"%s%s" % [_nation_name(campaign.side)," · "+rank if not rank.is_empty() else ""])
	_label(content,"%s 적합도 %d · 신뢰 %d" % [TRIAL_ROLES[role],strategy_trial.quality(campaign,role,key),int(strategy_trial.loyalty.get(key,50))])
	var labels := {"command":"지휘","maneuver":"기동","logistics":"군수","politics":"내정","diplomacy":"외교","intel":"정보","navalEngineering":"조선","publicFinance":"재정","aviation":"항공","submarine":"잠수함"}
	var visible_scores: PackedStringArray = []
	for stat: String in labels:
		if entry.has(stat):
			visible_scores.append("%s %d" % [labels[stat],int(entry[stat])])
	_label(content," · ".join(visible_scores))
	var plate := TextureRect.new()
	plate.texture = ART.portrait(key,bool(entry.get("civilian",entry.get("expertise","")=="finance")),0,"",campaign.side,true)
	plate.custom_minimum_size.y = 145
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	content.add_child(plate)
	_enable_setup_touch_scroll(content,false)
	_meeting_scroll_buttons(frame,scroll)
	owner.add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	var area := get_viewport_rect().size
	dialog.popup_centered(Vector2i(int(minf(440,area.x-24)),int(minf(475,area.y-80))))

func _trial_management(opening: bool = false) -> void:
	if not playtest_session or not _action_allowed():
		return
	var dialog := AcceptDialog.new()
	dialog.title = "첫 인사 배치" if opening else "인사·포상·상부 지시"
	dialog.ok_button_text = "회의 시작" if opening else "회의로"
	dialog.get_ok_button().disabled = opening and campaign.government.appointments.is_empty() and strategy_trial.fleet_staff.is_empty()
	dialog.add_theme_stylebox_override("panel",_command_style(Color("#132935"),Color("#71827b")))
	var frame := VBoxContainer.new()
	dialog.add_child(frame)
	var scroll := ScrollContainer.new()
	_configure_meeting_scroll(scroll)
	frame.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",7)
	scroll.add_child(content)
	content.name = "TrialPostingContent"
	var order: Dictionary = strategy_trial.directive
	if not order.is_empty():
		var brief := _paper(content,Color("#303e42"),true)
		brief.name = "PostingDirectiveFirst"
		_display_heading(_label(brief,"상부 지시 · %s · %d턴까지" % [strategy_trial.order_title(order["kind"]),int(order["deadline"])-1]),16)
		_render_leadership_dialogue(brief,order,strategy_trial.order_is_met(campaign))
		if str(order.get("response",""))!="":
			_label(brief,"응답 완료")
		_label(brief,"배치를 검토한 뒤 회의에서 지시를 따르거나 대안을 건의할 수 있습니다." if opening else "지시 수용과 대안 건의는 참모회의의 ‘상부 지시’에서 결정하세요.")
	var present: Array = campaign.current_date()
	_label(content,_leadership_text(campaign.side,int(present[0])*100+int(present[1])))
	_label(content,strategy_trial.review_text(campaign))
	if not opening:
		_label(content,"기본 지휘력 5 · 본거지 최대 +2 · 적임 참모 3명 +1 · 제독과 부관을 갖춘 함대 2개 +1 · 상부 신임 75 이상 +1")
		if strategy_trial.review_reason != "":
			_label(content,"지난 심사 · "+strategy_trial.review_reason)
		if strategy_trial.warning_turn == campaign.turn:
			_label(content,strategy_trial.recovery_text(campaign))
	var opening_message := "보직을 하나 이상 배치한 뒤 회의를 시작하세요. 빈 보직은 의견을 내지 않습니다."
	if not opening_network.get("staff",[]).is_empty():
		opening_message = "기본 인사를 검토하세요. 그대로 회의를 시작하거나 인사를 바꿀 수 있습니다."
		for officer: Dictionary in opening_network["staff"]:
			var slot: String = officer["seat"]
			var now := strategy_trial.posting(campaign,slot)
			if not now.is_empty():
				var entry: Dictionary = strategy_trial.person_entry(campaign,now)
				_label(content,"%s · %s" % [TRIAL_ROLES.get(slot,"함대 제독"),OpeningNetwork.display_name(now,str(entry.get("name",now)))])
	var feedback := _label(content,opening_message if opening else "확정한 인사는 같은 턴에 되돌릴 수 없습니다.")
	feedback.name = "PostingAssignmentPrompt"
	var seats := _roomy_option(content,"보직")
	# The port illustration is wider than a mobile screen at native size.
	seats.get_popup().add_theme_constant_override("icon_max_width",18)
	seats.get_popup().add_theme_constant_override("v_separation",9)
	for role: String in TRIAL_ROLES:
		if role not in ["admiral","deputy"]:
			_item(seats,TRIAL_ROLES[role],role)
			seats.set_item_icon(seats.item_count-1,load("res://assets/interface/"+OFFICE_ICONS[role]+".svg"))
	for fleet: Dictionary in campaign.naval.fleets:
		if fleet["side"] == campaign.side:
			for role: String in ["admiral","deputy"]:
				_item(seats,"제%d함대 · %s" % [fleet["id"],TRIAL_ROLES[role]],"fleet:%d:%s" % [fleet["id"],role])
	var shortlist := VBoxContainer.new()
	content.add_child(shortlist)
	shortlist.add_theme_constant_override("separation",3)
	var all_toggle := _button(content,"전체 후보 보기",func(): pass)
	var persons := _roomy_option(content,"전체 후보")
	persons.hide()
	var swap_candidates := func():
		persons.visible = not persons.visible
		all_toggle.text = "전체 후보 접기" if persons.visible else "전체 후보 보기"
	all_toggle.pressed.connect(swap_candidates)
	var candidate_detail := _button(content,"선택 인물 정보",func(): _posting_candidate_details(str(_selected(seats,"operations")),str(_selected(persons,"")),dialog))
	_mark(candidate_detail,"log")
	candidate_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var merit_people := _roomy_option(content,"공적이 남은 포상 후보")
	merit_people.visible = not opening
	var advice := _label(content)
	var candidate_trust := _label(content)
	var specialist_portrait := TextureRect.new()
	specialist_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	specialist_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	specialist_portrait.custom_minimum_size.y = 90
	specialist_portrait.hide()
	content.add_child(specialist_portrait)
	var selected_portrait := func() -> void:
		var candidate_key := str(_selected(persons,""))
		var entry: Dictionary = strategy_trial.person_entry(campaign,candidate_key)
		candidate_detail.disabled = entry.is_empty()
		candidate_detail.text = str(entry.get("name","후보 없음"))+" · 인물 정보"
		candidate_trust.visible = not entry.is_empty()
		candidate_trust.text = "선택 인물의 신뢰 %d" % int(strategy_trial.loyalty.get(candidate_key,50))
		var slug: String = str(entry.get("portrait",""))
		var candidate: Texture2D = null
		if not slug.is_empty():
			var img := Image.new()
			if img.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://assets/named-portrait-gallery/"+slug+".personart"))==OK:
				candidate = ImageTexture.create_from_image(img)
		specialist_portrait.texture = candidate
		specialist_portrait.visible = candidate != null
	persons.item_selected.connect(func(_i):selected_portrait.call())
	var refresh_persons := func() -> void:
		var seat: String = str(_selected(seats,"operations"))
		var role: String = seat.get_slice(":",2) if seat.begins_with("fleet:") else seat
		var current: String = strategy_trial.posting(campaign,seat)
		var last: String = str(_selected(persons,""))
		var applicants: Array[Dictionary] = []
		for person: Dictionary in ROSTER.data["people"] + strategy_trial.people_for(campaign):
			if person["side"] == campaign.side and strategy_trial.can_post(campaign,seat,person["en"]):
				applicants.append(person)
		applicants.sort_custom(func(a:Dictionary,b:Dictionary)->bool:
			return strategy_trial.quality(campaign,role,a["en"])>strategy_trial.quality(campaign,role,b["en"]))
		_clear_option(persons)
		persons.text = "배치 가능한 인물 없음"
		if strategy_trial.can_post(campaign,seat,""):
			_item(persons,"해임 후 임시 대행","")
		for person: Dictionary in applicants:
			var grade: int = strategy_trial.quality(campaign,role,person["en"])
			_item(persons,"%s · 적합도 %d" % [person["name"],grade],person["en"])
		if not last.is_empty():
			_select_value(persons,last)
		else:
			if not applicants.is_empty():
				_select_value(persons,applicants[0]["en"])
		for card in shortlist.get_children():
			shortlist.remove_child(card)
			card.queue_free()
		_label(shortlist,"추천 후보 · 이름을 눌러 정보 보기")
		for index: int in range(mini(3,applicants.size())):
			var applicant: Dictionary = applicants[index]
			var key: String = applicant["en"]
			var grade: int = strategy_trial.quality(campaign,role,key)
			var candidate := _button(shortlist,"%s · 적합도 %d · 인물 정보" % [applicant["name"],grade],func():
				_select_value(persons,key)
				selected_portrait.call()
				_posting_candidate_details(seat,key,dialog))
			candidate.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if applicants.is_empty():
			_label(shortlist,"배치 가능한 후보 없음")
		all_toggle.visible = persons.item_count > 0
		_enable_setup_touch_scroll(shortlist,false)
		selected_portrait.call()
		var leader: Dictionary = strategy_trial.person_entry(campaign,current)
		advice.text = "현임: %s%s" % [leader.get("name","임시 대행")," · 적합도 %d" % strategy_trial.quality(campaign,role,current) if not leader.is_empty() else ""]
		if GUEST_ROLES.has(role):
			advice.text += "\n상설 참모가 아니라 해당 함종의 이동·보급·정비·건조 안건에만 참석합니다."
		if not applicants.is_empty():
			advice.text += "\n추천: %s · 적합도 %d" % [applicants[0]["name"],strategy_trial.quality(campaign,role,applicants[0]["en"])]
		if seat.begins_with("fleet:"):
			advice.text += "\n"+strategy_trial.compatibility(campaign,int(seat.get_slice(":",1)))
		merit_people.clear()
		for person: String in trial_merits:
			if int(trial_merits[person]) <= int(strategy_trial.reward_marks.get(person,0)):
				continue
			var entry: Dictionary = strategy_trial.person_entry(campaign,person)
			if not entry.is_empty():
				_item(merit_people,str(entry["name"]),person)
		if merit_people.item_count == 0:
			_item(merit_people,"새 공적 없음","")
	seats.item_selected.connect(func(_i):refresh_persons.call())
	refresh_persons.call()
	_button(content,_with_cp("인사 확정",0),func():
		if persons.item_count == 0:
			return
		var ok: bool = strategy_trial.post(campaign,str(_selected(seats,"")),str(_selected(persons,"")))
		feedback.text = "발령 완료. 이 보직과 해당 인물은 다음 턴까지 잠깁니다." if ok else "발령 불가. 이미 배치했거나 이번 턴에 발령한 대상입니다."
		if ok and opening:
			dialog.get_ok_button().disabled = campaign.government.appointments.is_empty() and strategy_trial.fleet_staff.is_empty()
		refresh_persons.call())
	var utilities := VBoxContainer.new()
	utilities.visible = not opening
	content.add_child(utilities)
	var award_row := _row(utilities)
	for is_promotion: bool in [false,true]:
		_button(award_row,_with_cp("승진 · 80백만" if is_promotion else "훈장 수여",0),func():
			var person := str(_selected(merit_people,""))
			var ok: bool = strategy_trial.reward(campaign,person,is_promotion,int(trial_merits.get(person,0)))
			feedback.text = "포상 완료 · 신뢰 상승" if ok else "새 공적·승진 조건을 확인하세요. 포상은 턴당 한 번입니다."
			refresh_persons.call())
	var pair: Array[Dictionary] = []
	for fleet: Dictionary in campaign.naval.fleets:
		if fleet["side"] != campaign.side:
			continue
		var move := _first_move_offer(int(fleet["id"]))
		if not move.is_empty():
			pair.append(move)
			if pair.size()==2:
				break
	if pair.size()==2:
		var route_lines: PackedStringArray = []
		for leg: Dictionary in pair:
			route_lines.append("제%d함대 · %s → %s" % [leg["fleet"],_port_name(leg["origin"]),_port_name(leg["port"])])
		_label(utilities,"함대 협동 이동 · 지휘력 2·석유 400톤 소모\n"+"\n".join(route_lines))
		var reviewed_turn: int = campaign.turn
		_button(utilities,_with_cp("협동 이동 확정",_cp("dispatch_pair")),func():
			var ok: bool = _action_allowed() and strategy_trial.coordinated_move(campaign,pair,reviewed_turn)
			feedback.text = "두 함대 이동 완료" if ok else "미집행 · 함대/자원 상태가 바뀌었거나 지휘력이 부족합니다."
			if ok:
				_refresh_campaign())
	var exposed := _roomy_option(utilities,"함대가 주둔하지 않는 자국 항구")
	var station: Dictionary = {}
	for fleet: Dictionary in campaign.naval.fleets:
		if fleet["side"] == campaign.side:
			station[int(fleet["port"])] = true
	for candidate: Dictionary in campaign.ports:
		var id: int = int(candidate["id"])
		if candidate["owner"] == campaign.side and not station.has(id) and int(candidate.get("fort",0))<3:
			_item(exposed,"%s · 요새 %d" % [candidate["name"],candidate.get("fort",0)],id)
	_button(utilities,_with_cp("항구 요새 강화",_cp("fortify")),func():
		var id: int = int(_selected(exposed,-1))
		if strategy_trial.remaining()<_cp("fortify") or id<0 or not campaign.government.invest(campaign,id,"defense"):
			feedback.text = "방어 투자 불가. 지휘력·예산·이번 턴 투자 여부를 확인하세요."
			return
		strategy_trial.spent += _cp("fortify")
		feedback.text = "%s 요새 강화 · 남은 지휘력 %d" % [_port_name(id),strategy_trial.remaining()]
		_refresh_campaign())

	_enable_setup_touch_scroll(content,false)
	_meeting_scroll_buttons(frame,scroll)
	add_child(dialog)
	dialog.confirmed.connect(func():
		dialog.hide()
		if opening and not dialog.get_ok_button().disabled:
			opening_staff_confirmed = true
			call_deferred("_toggle_advisors")
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	var area := get_viewport_rect().size
	dialog.popup_centered(Vector2i(int(minf(620,area.x-18)),int(minf(710,area.y-55))))

func _open_council_budget() -> void:
	if not playtest_session or not advisor_dialog.visible:
		return
	var estimate := BudgetPlan.forecast(campaign)
	var dialog := AcceptDialog.new()
	dialog.title = "다음 턴 자원 전망"
	dialog.ok_button_text = "회의로"
	dialog.add_theme_stylebox_override("panel",_command_style(Color("#132935"),Color("#71827b")))
	var frame := VBoxContainer.new()
	dialog.add_child(frame)
	var scroll := ScrollContainer.new()
	_configure_meeting_scroll(scroll)
	frame.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	_label(box,"보유 항구 %d곳 · 세입 %d · 유지비 %d백만" % [campaign.owned_count(),estimate["income"],estimate["upkeep"]])
	_label(box,"정산 뒤 자금 %d백만 (%+d) · 지킬 예비금 %d백만" % [estimate["cash_due"],estimate["cash_delta"],estimate["reserve"]])
	for key: String in RES:
		_label(box,"%s %s (%s)" % [RES[key],_tonnes(estimate["resources"][key]),_tonnes(estimate["delta"][key],true)])
	_label(box,"함대별 이동을 한 번씩 한다면 석유 %s 필요 · 정산 예상과 별개" % _tonnes(estimate["fleet_oil"]))
	_label(box,BudgetPlan.support_hint(estimate))
	_label(box,"현재 교역로 기준. 새 명령과 전황 변화는 포함하지 않습니다.")
	_enable_setup_touch_scroll(box,false)
	_meeting_scroll_buttons(frame,scroll)
	advisor_dialog.add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	var area := get_viewport_rect().size
	dialog.popup_centered(Vector2i(int(minf(515,area.x-24)),int(minf(460,area.y-54))))

func _meeting_art_texture(scene: String) -> Texture2D:
	if not meeting_art_cache.has(scene):
		meeting_art_cache[scene] = load(MEETING_ART[scene]) as Texture2D
	return meeting_art_cache[scene] as Texture2D

func _meeting_art_height() -> float:
	# Keep the existing 1050×460 art intact while leaving the proposals in reach.
	var device := get_window().size
	return clampf(device.x*0.21,72.0,108.0) if device.x<device.y else (72.0 if device.y<520 else 108.0)

func _meeting_art_banner(scene: String, parent: Control) -> TextureRect:
	var banner := TextureRect.new()
	banner.name = "CouncilSceneBanner" if scene=="council" else "HeadquartersSceneBanner"
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner.custom_minimum_size.y = _meeting_art_height()
	parent.add_child(banner)
	return banner

func _sync_council_scene() -> void:
	if not is_instance_valid(advisor_banner) or not advisor_details_open:
		return
	# Resize the same scroll-owned scene; changing lanes only rebuilds the agenda below.
	advisor_banner.custom_minimum_size.y = _meeting_art_height()
	advisor_banner.texture = _meeting_art_texture("trade_council" if advisor_category=="foreign" and not playtest_session else "council")

func _headquarters_scene(body: Control) -> void:
	var banner := _meeting_art_banner("headquarters",body)
	banner.texture = _meeting_art_texture("headquarters")

func _compact_meeting_layout(node: Node, compact: bool) -> void:
	# Only hierarchy inside the meeting and report is fitted here.
	if node is AcceptDialog or node is PanelContainer:
		if not node.has_meta("meeting_panel_base"):
			node.set_meta("meeting_panel_base",node.get_theme_stylebox("panel"))
		var base: StyleBox = node.get_meta("meeting_panel_base")
		if compact and not node.get_meta("meeting_panel_compact",false):
			var inset := base.duplicate() as StyleBox
			inset.content_margin_left = minf(8.0,base.get_margin(SIDE_LEFT))
			inset.content_margin_right = minf(8.0,base.get_margin(SIDE_RIGHT))
			inset.content_margin_top = minf(4.0,base.get_margin(SIDE_TOP))
			inset.content_margin_bottom = minf(4.0,base.get_margin(SIDE_BOTTOM))
			node.add_theme_stylebox_override("panel",inset)
		elif not compact and node.get_meta("meeting_panel_compact",false):
			node.add_theme_stylebox_override("panel",base)
		node.set_meta("meeting_panel_compact",compact)
	if node is VBoxContainer or node is HBoxContainer:
		if not node.has_meta("meeting_spacing_base"):
			node.set_meta("meeting_spacing_base",node.get_theme_constant("separation"))
		var gap: int = node.get_meta("meeting_spacing_base")
		node.add_theme_constant_override("separation",mini(gap,4 if node is VBoxContainer else 6) if compact else gap)
	for child in node.get_children():
		_compact_meeting_layout(child,compact)

func _build_first_turn(parent: Control) -> void:
	var brief := _paper(parent,Color("#253e46"))
	first_panel = brief.get_parent() as Control
	first_title = _label(brief,"참모회의 · 첫 턴")
	_display_heading(first_title,20)
	first_hint = _label(brief)
	var actions := _row(brief)
	advisor_toggle = _button(actions,"참모회의 열기",_toggle_advisors)
	_mark(advisor_toggle,"next",true)
	first_prepare = _button(actions,"첫 이동 준비",_prepare_first_move)
	briefing_fold_button = _button(actions,"요약 접기",_toggle_briefing_summary)
	briefing_fold_button.name="BriefingFold"
	briefing_fold_button.custom_minimum_size.y=44
	advisor_dialog = AcceptDialog.new()
	advisor_dialog.title = "해군 참모회의"
	advisor_dialog.add_theme_stylebox_override("panel",_command_style(Color("#132935"),Color("#71827b")))
	advisor_dialog.ok_button_text = "회의 나가기"
	advisor_dialog.confirmed.connect(_close_council)
	advisor_dialog.canceled.connect(_close_council)
	advisor_dialog.close_requested.connect(_close_council)
	add_child(advisor_dialog)
	var council := VBoxContainer.new()
	council.add_theme_constant_override("separation",5)
	advisor_dialog.add_child(council)
	var council_resources := _build_resource_strip(council,council_resource_values)
	council_resources.tooltip_text = "자금은 게임 공통 화폐 백만, 물자는 환산 톤으로 표시합니다."
	strategy_resources = _label(council)
	strategy_resources.hide()
	var tools_row := HBoxContainer.new()
	tools_row.add_theme_constant_override("separation",6)
	council.add_child(tools_row)
	trial_office_button = _button(tools_row,"인사·상부 지시",_trial_management.bind(false))
	trial_office_button.tooltip_text = "인사 배치, 포상, 상부 지시"
	council_budget_button = _button(tools_row,"자원 전망",_open_council_budget)
	council_budget_button.tooltip_text = "다음 턴 생산·교역 후의 예상 잔고"
	for control in [trial_office_button,council_budget_button]:
		control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_compact_setup_button(control,46,UI_CONTROL_SIZE)
	tools_row.hide()
	var summary := HBoxContainer.new()
	council.add_child(summary)
	advisor_note = _label(summary,"오늘의 제안 · 검토할 안을 선택하세요.")
	advisor_note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	advisor_note.add_theme_font_size_override("font_size",UI_CONTROL_SIZE)
	regular_council_personnel = _button(summary,"인사·교육",_open_regular_personnel)
	regular_council_personnel.tooltip_text = "인사·교육"
	regular_council_personnel.clip_text = true
	var lanes := HBoxContainer.new()
	lanes.add_theme_constant_override("separation",4)
	council.add_child(lanes)
	advisor_priority_button = _button(lanes,"우선 과제",_choose_advisor_category.bind("priority"))
	advisor_priority_button.toggle_mode = true
	advisor_priority_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	advisor_priority_button.clip_text = true
	for category: String in COUNCIL_TABS:
		var button := _button(lanes,"",_choose_advisor_category.bind(category))
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.clip_text = true
		advisor_category_buttons[category] = button
	for tab: Button in lanes.get_children():
		tab.add_theme_stylebox_override("pressed",_command_style(Color("#316560"),Color("#a1d5c4")))
		tab.add_theme_color_override("font_pressed_color",Color("#ffffff"))
	# Window-owned navigation stays accessible while the report scrolls.
	advisor_quick_sections = HBoxContainer.new()
	advisor_quick_sections.name = "CouncilQuickSections"
	advisor_quick_sections.add_theme_constant_override("separation",4)
	council.add_child(advisor_quick_sections)
	for item: Array in [["상부","CouncilJumpUpper","RegularCouncilHeadquartersBrief","상부 지시·분기 보고"],
		["토론","CouncilJumpDiscussion","NationalStoryChoices","현재 국가 전략 선택지"],
		["비교","CouncilJumpCompare","RegularCouncilComparison","이번 달 안건 비교"],
		["결과","CouncilJumpResults","CouncilLastDispatch","지난 정산 및 집행 보고"]]:
		var jump := _button(advisor_quick_sections,str(item[0]),_jump_fixed_council_section.bind(str(item[2])))
		jump.name = str(item[1])
		jump.tooltip_text = str(item[3])
		jump.accessibility_name = str(item[3])
		jump.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		jump.clip_text = true
		_compact_setup_button(jump,44,UI_CONTROL_SIZE)
		if item[1]=="CouncilJumpResults":
			advisor_quick_results = jump
	advisor_quick_sections.hide()
	advisor_scroll = CouncilTouchScroll.new()
	advisor_scroll.set("on_review_key",_on_council_window_input)
	_configure_meeting_scroll(advisor_scroll)
	council.add_child(advisor_scroll)
	var scroll_content := VBoxContainer.new()
	scroll_content.name = "CouncilScrollContent"
	scroll_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_content.add_theme_constant_override("separation",5)
	advisor_scroll.add_child(scroll_content)
	advisor_banner = _meeting_art_banner("council",scroll_content)
	advisor_details = VBoxContainer.new()
	advisor_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	advisor_details.add_theme_constant_override("separation",5)
	scroll_content.add_child(advisor_details)
	# Keep paging controls in the window-owned footer, not below the list.
	var up := advisor_dialog.add_button("↑",true,"page_up")
	var down := advisor_dialog.add_button("↓",true,"page_down")
	up.custom_minimum_size.x = 54
	down.custom_minimum_size.x = 54
	up.tooltip_text = "제안 목록 위로"
	down.tooltip_text = "제안 목록 아래로"
	var bar := advisor_scroll.get_v_scroll_bar()
	var sync_paging := func():
		var limit := maxf(0,bar.max_value-bar.page)
		up.visible = limit>3
		down.visible = limit>3
		up.disabled = bar.value <= 2
		down.disabled = bar.value >= limit-2
	bar.changed.connect(sync_paging)
	bar.value_changed.connect(func(_value): sync_paging.call())
	sync_paging.call_deferred()
	# AcceptDialog owns this bottom bar. It never scrolls with the debate or grows with multiline labels.
	advisor_decision = HBoxContainer.new()
	advisor_decision.name = "CouncilReadFooter"
	council.add_child(advisor_decision)
	advisor_rehear_button = _button(advisor_decision,"토론 다시 듣기",_proceed_advice_scene)
	advisor_repeat_button = _button(advisor_decision,"결정 바로 보기",_open_footer_council_decision)
	advisor_repeat_button.name = "CouncilReadDecision"
	advisor_repeat_button.tooltip_text = "조건이 그대로인 안건의 결정 화면 · Enter"
	for button: Button in [advisor_rehear_button,advisor_repeat_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_compact_setup_button(button,46,UI_CONTROL_SIZE)
	advisor_back_button = advisor_dialog.add_button("목록으로",false,"back")
	advisor_execute_button = advisor_dialog.add_button("실행",true,"execute")
	advisor_execute_button.add_theme_stylebox_override("normal",_command_style(Color("#236660"),Color("#a0dbce")))
	advisor_execute_button.add_theme_stylebox_override("hover",_command_style(Color("#327b70"),Color("#abd9c6")))
	advisor_execute_button.add_theme_stylebox_override("pressed",_command_style(Color("#1b4d46"),Color("#a0dbce")))
	advisor_execute_button.add_theme_color_override("font_color",Color("#f9fffe"))
	advisor_execute_button.add_theme_color_override("font_hover_color",Color("#ffffff"))
	advisor_dialog.custom_action.connect(func(action):
		if action == "back":
			_reconsider_advice()
		elif action == "execute":
			_proceed_advice_scene()
		elif action in ["page_up","page_down"]:
			var sign_y := -1 if action == "page_up" else 1
			advisor_scroll.scroll_vertical = clampi(advisor_scroll.scroll_vertical + sign_y*maxi(55,roundi(advisor_scroll.size.y)-35),0,maxi(0,roundi(bar.max_value-bar.page))))
	council_footer_buttons = [up,down,advisor_back_button,advisor_execute_button]
	_compact_setup_button(advisor_dialog.get_ok_button(),54,UI_CONTROL_SIZE)
	for button in council_footer_buttons:
		_compact_setup_button(button,54,UI_CONTROL_SIZE)
	advisor_back_button.hide()
	advisor_execute_button.hide()
	advisor_decision.hide()
	first_panel.hide()

func _first_move_offer(fleet_id: int = -1, target_only: int = -1, min_supply: int = 10) -> Dictionary:
	if campaign.side.is_empty() or not _action_allowed() or int(campaign.economy.resources.get("oil",0)) < 2:
		return {}
	# Offer purposeful transfers, using only public ownership and relations.
	var presence: Dictionary = {}
	for fleet: Dictionary in campaign.naval.fleets:
		if _advisor_base_fleet_ok(fleet):
			var location: int = int(fleet["port"])
			presence[location] = int(presence.get(location,0))+1
	var exposure: Dictionary = {}
	var best: Dictionary = {}
	var best_score := -10000
	for fleet: Dictionary in campaign.naval.fleets:
		if (fleet_id >= 0 and int(fleet["id"]) != fleet_id) or not _advisor_base_fleet_ok(fleet) or int(fleet["used"]) == campaign.turn or int(fleet["supply"]) < min_supply:
			continue
		var origin: int = int(fleet["port"])
		var source_risk := _advisor_port_exposure(origin,exposure)
		for target: int in campaign.ai.adjacent_ports(origin):
			if (target_only >= 0 and target != target_only) or campaign.ports[target]["owner"] != campaign.side:
				continue
			var dest_risk := _advisor_port_exposure(target,exposure)
			var uncovered := int(presence.get(target,0)) == 0
			var leaves_source := int(presence.get(origin,0)) <= 1
			var adds := dest_risk if uncovered else 0
			var removes := source_risk if leaves_source else 0
			var home: int = int(campaign.goal.get("home",-1))
			var focus := "reinforce" if adds>removes else ("regroup" if target==home and uncovered and removes==0 else "transfer")
			var score: int = (adds-removes)*14 + (8 if focus=="regroup" else 0) + (4 if uncovered else 0) - (8 if int(fleet["supply"])<=30 else 0)
			if score > best_score:
				best_score = score
				best = {"fleet":int(fleet["id"]),"origin":origin,"port":target,"supply":int(fleet["supply"]),"focus":focus,"source_risk":removes,"dest_risk":adds}
	return best

func _advisor_port_exposure(port: int, cache: Dictionary) -> int:
	if not cache.has(port):
		var risk := 0
		for neighbor: int in campaign.ai.adjacent_ports(port):
			var holder: String = campaign.ports[neighbor]["owner"]
			if holder != campaign.side and campaign.diplomacy.relation(campaign.side,holder) == "war":
				risk += 1
		cache[port] = risk
	return int(cache[port])

func _advisor_base_fleet_ok(fleet: Dictionary) -> bool:
	return fleet["side"] == campaign.side and campaign.combat.strength(fleet,campaign.naval.ships) > 0

func _staff_proposals() -> Dictionary:
	if not _action_allowed():
		return {}
	var list := {"operations":_first_move_offer(),"logistics":{},"administration":{},"diplomacy":{},"intelligence":{},"shipyard":_shipyard_offer(),"finance":_finance_offer()}
	var low := 100
	if int(campaign.economy.resources.get("parts",0)) >= 2:
		for fleet in campaign.naval.fleets:
			if _advisor_base_fleet_ok(fleet) and campaign.ports[int(fleet["port"])]["owner"] == campaign.side and int(fleet["supply"]) < low:
				low = int(fleet["supply"])
				list["logistics"] = {"fleet":int(fleet["id"]),"port":int(fleet["port"]),"supply":low}
	var base: int = int(campaign.goal.get("home",-1))
	if base >= 0 and base < campaign.ports.size():
		var port: Dictionary = campaign.ports[base]
		var cost: int = campaign.economy.development_cost(port,"commerce")
		if port["owner"] == campaign.side and campaign.government.used.get(str(base),0)!=campaign.turn and cost >= 0 and cost <= campaign.economy.gold:
			list["administration"] = {"port":base,"cost":cost}
	var partners: Array = campaign.participants.filter(func(side): return side != campaign.side)
	# Only ownership and actual relations inform intelligence recommendations;
	# never leak the opponent's hidden fleet strength to the adviser screen.
	var exposed: Dictionary = {}
	for edge: Array in WORLD.data["edges"]:
		var a: String = campaign.ports[int(edge[0])]["owner"]
		var b: String = campaign.ports[int(edge[1])]["owner"]
		var border_partner: String = b if a == campaign.side else (a if b == campaign.side else "")
		if partners.has(border_partner):
			exposed[border_partner] = int(exposed.get(border_partner,0))+1
	partners.sort_custom(func(a,b): return int(exposed.get(a,0)) > int(exposed.get(b,0)) if exposed.get(a,0) != exposed.get(b,0) else str(a) < str(b))
	var reserves: int = campaign.economy.gold
	for side: String in partners:
		var relation: String = campaign.diplomacy.relation(campaign.side,side)
		var remaining: int = int(campaign.government.armistices.get(side,0))-campaign.turn
		if relation == "truce" and remaining >= 1 and remaining <= 3 and reserves >= 45 and campaign.government.used.get("diplomacy",0)!=campaign.turn:
			list["diplomacy"] = {"target":side,"action":"extend","cost":45,"remaining":remaining}
			break
	if list["diplomacy"].is_empty() and reserves >= 30:
		for side: String in partners:
			var relation: String = campaign.diplomacy.relation(campaign.side,side)
			if relation in ["peace","ally","truce"] and not campaign.government.treaties.has(side):
				list["diplomacy"] = {"target":side,"action":"treaty","cost":30}
				break
	if reserves >= 25 and campaign.government.used.get("intel",0)!=campaign.turn:
		for side: String in partners:
			if campaign.diplomacy.relation(campaign.side,side) == "war":
				list["intelligence"] = {"target":side,"action":"recon","cost":25}
				break
	if not playtest_session and campaign.side=="jp" and campaign.major_council_enabled():
		var oil_import := BudgetPlan.oil_route(campaign,BudgetPlan.forecast(campaign))
		if not oil_import.is_empty():
			list["finance"] = oil_import
	if playtest_session:
		var budget := BudgetPlan.forecast(campaign)
		if not strategy_trial.posting(campaign,"finance").is_empty():
			var oil_plan := BudgetPlan.oil_route(campaign,budget)
			if not oil_plan.is_empty():
				list["finance"] = oil_plan
		list["administration"] = BudgetPlan.commerce(campaign,budget,_cp("commerce") if strategy_trial.remaining() >= _cp("commerce") else 0)
		var yard: Dictionary = list["shipyard"]
		if not yard.is_empty() and (campaign.economy.gold-int(yard["cost"])<int(budget["reserve"]) or (yard["action"]=="build" and (strategy_trial.remaining()<_cp("shipbuilding") or int(budget["resources"]["oil"])<int(budget["fleet_oil"])))):
			list["shipyard"] = {}
		for role: String in COUNCIL_OFFICES:
			if strategy_trial.posting(campaign,role).is_empty():
				list[role] = {}
	return list

func _shipyard_offer() -> Dictionary:
	if campaign.economy.gold >= 10 and int(campaign.economy.resources["parts"]) >= 2:
		var repair: Dictionary = {}
		var weakest := 1.0
		for fleet: Dictionary in campaign.naval.fleets:
			var port: int = int(fleet["port"])
			if fleet["side"] != campaign.side or campaign.ports[port]["owner"] != campaign.side:
				continue
			for key: String in fleet["ships"]:
				var ship: Dictionary = campaign.naval.ships[key]
				var hp: int = int(ship["hp"])
				var maximum: int = int(ship["max_hp"])
				if hp <= 0 or hp >= maximum:
					continue
				var ratio := float(hp)/maximum
				if ratio < weakest:
					weakest = ratio
					repair = {"action":"repair","fleet":int(fleet["id"]),"port":port,"ship":key,"hp":hp,"after":mini(maximum,hp+50),"cost":10}
		if not repair.is_empty():
			return repair
	var dock: int = -1
	var industry: int = -1
	for id in range(campaign.ports.size()):
		var port: Dictionary = campaign.ports[id]
		if port["owner"] == campaign.side and int(port["industry"]) > industry:
			dock = id
			industry = int(port["industry"])
	if dock < 0:
		return {}
	var year: int = campaign.current_date()[0]
	var queued: Dictionary = {}
	for order: Dictionary in campaign.naval.construction:
		queued[order["key"]] = true
	var best: Dictionary = {}
	for key: String in ROSTER.data["ships"]:
		var ship: Dictionary = ROSTER.data["ships"][key]
		if ship["side"] != campaign.side or campaign.naval.ships.has(key) or queued.has(key) or int(ship["req"]) > industry:
			continue
		var dates: Array = ROSTER.data["ship_dates"].get(key,[1939,9999])
		var cost: int = int(ship["cost"])
		var steel: int = int(ship["len"])*5
		if year < int(dates[0]) or year > int(dates[1]) or campaign.economy.gold < cost or int(campaign.economy.resources["steel"]) < steel:
			continue
		if best.is_empty() or cost < int(best["cost"]):
			best = {"action":"build","ship":key,"port":dock,"cost":cost,"steel":steel,"ready":campaign.turn+int(ship["len"])}
	return best

func _finance_offer() -> Dictionary:
	var reserve: int = maxi(int(campaign.trade.cash_reserve),mini(campaign.economy.gold,maxi(45,int(campaign.economy.last_upkeep)*2)))
	if campaign.trade.policy == "liquidity" and int(campaign.trade.cash_reserve) >= reserve:
		return {}
	return {"policy":"liquidity","reserve":reserve,"previous":int(campaign.trade.cash_reserve)}

var foreign_council_partner := ""
var headquarters_followup_selection: Dictionary = {}
var headquarters_followup_campaign := 0
var headquarters_followups_expanded := false
var national_story_scope := ""
var national_story_focus := ""
var national_story_goals_expanded := false
var national_policy_open := false
var national_policy_duration := 3
var foreign_council_ports: Dictionary = {}

func _close_council() -> void:
	_remember_council_scroll()
	council_scroll_revision+=1
	policy_trade_return=""
	policy_trade_return_turn=-1
	policy_trade_return_section=""
	foreign_council_partner = ""
	foreign_council_ports.clear()
	warning_comparison_port = -1
	warning_partner_port = -1
	warning_port_page = 0
	regular_capital_open = false
	council_economic_policy_open = false
	council_program_focus = ""
	council_program_more = false
	council_civil_open = false
	council_civil_kind = "commerce"
	council_civil_more = false
	capital_preferred_hull = ""
	capital_debate_open = false
	capital_heard_role = ""
	council_settlement_open = false
	advisor_review_epoch += 1
	advisor_details_open = false
	advisor_terms.clear()
	advisor_result = ""
	if advisor_dialog != null:
		advisor_dialog.hide()

func _enemy_roster() -> Array[String]:
	var result: Array[String] = []
	for nation: String in campaign.participants:
		if campaign.diplomacy.relation(campaign.side,nation)=="war":
			result.append(nation)
	return result

func _detect_emergency(previous: Array[String], ports_before: int) -> void:
	var added := false
	for nation: String in _enemy_roster():
		var report := "새 교전 상대 · "+_nation_name(nation)
		if not previous.has(nation) and not headquarters_emergency.has(report):
			headquarters_emergency.append(report)
			added = true
	if ports_before>=0:
		var changes := _council_month_ports()
		var record: Dictionary = campaign.port_month_review(campaign.last_settlement_record())
		var lost: int = maxi(0,ports_before-campaign.owned_count()) if record.is_empty() else changes.get("lost",[]).size()
		if lost>0:
			var report := "아군 항구 상실 · %d곳" % lost
			if not headquarters_emergency.has(report):
				headquarters_emergency.append(report)
				added = true
	if added:
		headquarters_revision += 1

func _headquarters_due() -> bool:
	return not headquarters_emergency.is_empty() or headquarters_seen < campaign.turn-((campaign.turn-1)%3)

func _headquarters_window(title: String) -> Array:
	var dialog := AcceptDialog.new()
	headquarters_dialog = dialog
	dialog.title = title
	dialog.add_theme_stylebox_override("panel",_command_style(Color("#162e38"),Color("#88998e")))
	# Child of the visible modal when reporting a council proposal.
	var parent: Node = advisor_dialog if advisor_dialog.visible else self
	parent.add_child(dialog)
	dialog.canceled.connect(dialog.queue_free)
	dialog.close_requested.connect(dialog.queue_free)
	var frame := VBoxContainer.new()
	dialog.add_child(frame)
	var scroll := CouncilTouchScroll.new()
	_configure_meeting_scroll(scroll)
	frame.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	_meeting_scroll_buttons(frame,scroll)
	return [dialog,body]

func _fit_headquarters(dialog: AcceptDialog) -> void:
	var area := get_viewport_rect().size
	dialog.popup_centered(Vector2i(int(minf(650,area.x-16)),int(minf(620,area.y-54))))

func _open_headquarters(continue_to_council: bool = true) -> void:
	if is_instance_valid(headquarters_dialog):
		return
	var emergency := not headquarters_emergency.is_empty()
	var due: bool = headquarters_seen < campaign.turn-((campaign.turn-1)%3)
	var ui := _headquarters_window("긴급 상부 보고" if emergency else ("초기 상부 지시" if campaign.turn==1 else "분기 상부 보고"))
	var dialog: AcceptDialog = ui[0]
	var body: VBoxContainer = ui[1]
	_headquarters_scene(body)
	var next: int = campaign.turn-((campaign.turn-1)%3)+3
	_label(body,"다음 정기 보고: %d턴 · 3개월 주기" % next)
	for line: String in headquarters_emergency:
		_display_heading(_label(body,line),16)
	if due and campaign.turn>1:
		var report_text: String = strategy_trial.review_reason
		_label(body,"경과 보고 · 보유 항구 %d곳 · 상부 신임 %d" % [campaign.owned_count(),strategy_trial.confidence])
		if not report_text.is_empty():
			_label(body,report_text)
		var last: Dictionary = strategy_trial.last_directive_outcome
		if not last.is_empty():
			_display_heading(_label(body,"지난 지시 결산 · "+strategy_trial.order_title(last["kind"])),16)
			var delta: int = int(last["trust"])
			_label(body,"실제 결과: %s · 신임 %+d" % ["달성" if last["met"] else "미이행",delta])
			if last["hearing"]!="":
				_label(body,"당시 건의: "+last["hearing"])
			if not str(last.get("conditional_report","")).is_empty():
				_label(body,last["conditional_report"])
			_render_previous_directive_exchange(body,last)
	var order: Dictionary = strategy_trial.directive
	if not order.is_empty():
		_display_heading(_label(body,strategy_trial.order_title(order["kind"])+" · %d턴까지" % (int(order["deadline"])-1)),16)
		_render_leadership_dialogue(body,order,strategy_trial.order_is_met(campaign))
	else:
		_leadership_exchange(body,"교전과 보급 여건을 다시 살피시오." if emergency else "현재 방침을 유지하고 다음 보고 때 경과를 알려주시오.","신규 지시 없이 현재 자원과 거점 상태를 참모진과 검토하십시오.")
	dialog.ok_button_text = "지시 확인 · 회의로" if continue_to_council else "보고 완료 · 회의로"
	if not order.is_empty():
		_label(body,"지시 확인은 수락과 다릅니다. 참모회의에서 원안을 따르거나 근거를 들어 변경을 건의할 수 있습니다.")
	_enable_setup_touch_scroll(body,false)
	dialog.confirmed.connect(func():
		headquarters_seen = campaign.turn
		headquarters_emergency.clear()
		headquarters_revision += 1
		dialog.hide()
		dialog.queue_free()
		_refresh_first_turn()
		if not advisor_dialog.visible:
			_toggle_advisors.call_deferred())
	_fit_headquarters(dialog)
	# The embedded dialog can initially open at its minimum while its scroll frame
	# is still measuring, so fit it again once the report body has been laid out.
	_fit_headquarters_report.call_deferred(dialog)

func _fit_headquarters_report(dialog: AcceptDialog) -> void:
	if not is_instance_valid(dialog) or not dialog.visible:
		return
	var pixels := get_window().size
	_compact_meeting_layout(dialog,pixels.x<=500 or pixels.y<440)
	var area := get_viewport_rect().size
	dialog.size = Vector2i(int(minf(650,area.x-16)),int(minf(620,area.y-54)))
	dialog.move_to_center()

func _render_previous_directive_exchange(body: Control, last: Dictionary) -> void:
	var status := str(last.get("checkpoint_state",""))
	var next_title := ""
	if not strategy_trial.directive.is_empty():
		next_title = strategy_trial.order_title(str(strategy_trial.directive["kind"]))
	var lesson: String
	var reply: String
	if not last["met"] and status == "missed":
		lesson = "월말에 예산을 되채웠더라도 중간 장부의 미달은 남습니다. 다음 안건에선 반드시 정산 전에 예비금을 남기겠습니다."
		reply = "이번엔 보고 시점이 문제였소. 다음 건의에는 결과뿐 아니라 중간에 무엇을 확인할지도 써 오시오."
	elif last["met"]:
		lesson = "지난 지시는 기한 안에 달성했습니다. 이번에는 같은 방법을 반복하기 전에 남은 예산과 움직일 수 있는 함대를 먼저 비교하겠습니다."
		reply = "지난 선택이 통했다고 이번에도 정답인 건 아니오. 이번 안건에 맞는 근거를 가져오시오."
	else:
		lesson = "지난 지시는 기한 내에 이행하지 못했습니다. 이번 안건에서는 지연을 감수할지, 목표부터 조정할지 먼저 논의하겠습니다."
		reply = "방침이 맞는지만 보지 마시오. 이번엔 그 기한 안에 가능한지를 보여주시오."
	_dialogue_bubble(body,"나 · 함대 지휘관",OFFICE_ICONS["operations"],"“"+lesson+"”","지난 결정에 대한 보고",{})
	_leadership_exchange(body,reply,("다음 안건은 "+next_title+"입니다. 참모들의 대안을 들은 뒤 결론을 내리십시오.") if not next_title.is_empty() else "새 지시는 없습니다. 남은 자원부터 검토하십시오.")

func _leadership_exchange(parent: Control, national: String, operational: String) -> void:
	var date: Array = campaign.current_date()
	var roster := Representative.leadership(campaign.side,int(date[0])*100+int(date[1]))
	var head: Array = roster["head"]
	var cabinet: Array = roster["cabinet"]
	_label(parent,"게임 내 대화 · 실제 발언 인용 아님")
	if not head.is_empty():
		_dialogue_bubble(parent,"국가 대표자 · "+str(head[2]),"diplomacy","“"+national+(" "+operational if cabinet.is_empty() else "")+"”","국가 방침",_leader_speaker(head))
	if not cabinet.is_empty():
		_dialogue_bubble(parent,"내각책임자 · "+str(cabinet[2]),"home","“"+operational+"”","집행 판단",_leader_speaker(cabinet))
	elif head.is_empty():
		_label(parent,national+" "+operational)

func _request_headquarters(topic: String, category: String, fleet_id: int, action: Callable) -> void:
	if is_instance_valid(headquarters_dialog) or not _action_allowed():
		return
	if _headquarters_due():
		_open_headquarters(false)
		return
	var turn: int = campaign.turn
	var side: String = campaign.side
	var revision := headquarters_revision
	var hostilities := _enemy_roster()
	var policy: Dictionary = strategy_trial.board_policy(campaign)
	var fleet: Dictionary = campaign.naval.find_fleet(fleet_id) if fleet_id>=0 else {}
	var fuel: int = int(campaign.economy.resources["oil"])
	var floor_supply: int = {"전력":25,"거점":35,"재정":30}.get(policy["focus"],20)
	var reason := ""
	var national := "이 결정이 지금의 외교 관계를 어떻게 바꿀지 살피시오."
	var operational := "다른 안건과 비교해 검토했습니다. 이 건만 진행하십시오."
	if category=="attack":
		national = "교전이 길어지더라도 본거지를 비워서는 안 됩니다."
		if fleet.is_empty() or int(fleet.get("supply",0))<floor_supply:
			reason = "함대 보급률 %d%% 이상 필요 · 현재 %d%%" % [floor_supply,int(fleet.get("supply",0))]
		elif fuel<3:
			reason = "작전용 석유 300톤 이상 확보 필요 · 현재 %s" % _tonnes(fuel)
	elif category=="war":
		national = "협상 여지를 버리는 결정을 서두르지 마시오."
		var floor_oil: int = {"재정":20,"거점":18,"전력":14}.get(policy["focus"],12)
		if fuel<floor_oil:
			reason = "새 전선 승인 조건: 석유 %s 이상 · 현재 %s" % [_tonnes(floor_oil),_tonnes(fuel)]
	if not reason.is_empty():
		operational = "지금은 보류합니다. "+reason+"."
	elif category in ["war","attack"]:
		operational = "신중론은 이해합니다. 현재 보급이면 이 건에 한해 승인할 수 있습니다."
	var ui := _headquarters_window("상부 승인 · "+("작전" if category=="attack" else "외교"))
	var dialog: AcceptDialog = ui[0]
	var body: VBoxContainer = ui[1]
	_display_heading(_label(body,topic),17)
	_label(body,"결정권자: %s · %s 중시" % [policy["officer"],policy["focus"]])
	_leadership_exchange(body,national,operational)
	_label(body,"아직 집행하지 않았습니다. 승인 효력은 지금 검토한 명령 한 건뿐입니다.")
	_enable_setup_touch_scroll(body,false)
	dialog.ok_button_text = "승인 받고 집행" if reason.is_empty() else "안건으로 돌아가기"
	var cancel := dialog.add_cancel_button("보류")
	cancel.visible = reason.is_empty()
	dialog.confirmed.connect(func():
		dialog.hide()
		dialog.queue_free()
		if reason.is_empty() and _action_allowed() and campaign.turn==turn and campaign.side==side and headquarters_revision==revision and _enemy_roster()==hostilities:
			headquarters_revision += 1
			action.call())
	_fit_headquarters(dialog)

func _council_scroll_key() -> String:
	return "%d:%d" % [campaign.get_instance_id(),campaign.turn]

func _remember_council_scroll() -> void:
	if not is_instance_valid(advisor_scroll) or not is_instance_valid(advisor_dialog) or not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_detail_turn!=campaign.turn:return
	var scope:=_council_scroll_key()
	if scope!=council_scroll_scope:council_scroll_scope=scope;council_scroll_positions.clear()
	council_scroll_positions[advisor_category]=advisor_scroll.scroll_vertical

func _restore_council_lane_scroll(category:String,revision:int,scope:String,offset:int) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if revision!=council_scroll_revision or scope!=_council_scroll_key() or not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!=category:return
	if advisor_scroll.scroll_vertical!=0 and advisor_scroll.scroll_vertical!=offset:return
	var bar:=advisor_scroll.get_v_scroll_bar()
	advisor_scroll.scroll_vertical=clampi(offset,0,maxi(0,roundi(bar.max_value-bar.page)))

func _queue_council_lane_scroll() -> void:
	council_scroll_revision+=1
	advisor_scroll.scroll_vertical=0
	var scope:=_council_scroll_key()
	if scope!=council_scroll_scope:council_scroll_scope=scope;council_scroll_positions.clear()
	var offset:=int(council_scroll_positions.get(advisor_category,0))
	_restore_council_lane_scroll.call_deferred(advisor_category,council_scroll_revision,scope,offset)

func _toggle_advisors() -> void:
	if advisor_dialog.visible:
		_close_council()
		return
	# The fixed council command also works from the foreign workspace.
	# Restore the chart's council panel without submitting any order.
	if active_game_page>=0 and _action_allowed() and not playtest_session:
		_return_to_chart()
	if playtest_session and _headquarters_due():
		_open_headquarters()
		return
	if playtest_session and not opening_staff_confirmed:
		_trial_management(true)
		return
	council_fleet_page = 0
	advisor_terms.clear()
	advisor_result = ""
	advisor_details_open = true
	advisor_category = "priority"
	if council_last_tab_turn==campaign.turn and not council_last_tab.is_empty():
		advisor_category = council_last_tab
	_refresh_first_turn()
	if not first_panel.visible:
		advisor_details_open = false
		return
	var area := get_viewport_rect().size
	var portrait := area.x < area.y
	var available := Vector2i(int(minf(720,area.x-12)),int(minf(720,area.y-55))) if portrait else Vector2i(int(minf(690,area.x-24)),int(minf(555,area.y-45)))
	advisor_dialog.popup_centered(available)
	_fit_advisor_frame()
	_queue_council_lane_scroll()
	_refit_opened_council.call_deferred(_council_scroll_key(),council_scroll_revision)

func _refit_opened_council(scope:String,revision:int) -> void:
	# Embedded windows resolve content minimum size after visibility and layout.
	# Only resize the same opening; do not change remembered scroll offsets.
	await get_tree().process_frame
	await get_tree().process_frame
	if not advisor_dialog.visible or scope!=_council_scroll_key() or revision!=council_scroll_revision:return
	_fit_advisor_frame()
	await get_tree().process_frame
	if advisor_dialog.visible and scope==_council_scroll_key() and revision==council_scroll_revision:advisor_dialog.move_to_center()

func _category_roles(category: String) -> Array:
	return {"fleets":["operations","logistics","shipyard"],"home":["administration","finance"],"foreign":["diplomacy","intelligence"]}[category]

func _choose_advisor_category(category: String) -> void:
	_remember_council_scroll()
	if category=="priority" or COUNCIL_TABS.has(category):
		council_last_tab = category
		council_last_tab_turn = campaign.turn
	advisor_review_epoch += 1
	advisor_category = category
	council_fleet_page = 0
	advisor_terms.clear()
	advisor_result = ""
	_refresh_first_turn()
	# Explicit navigation (jump buttons etc.) relies on the normal top reset;
	# restore a remembered tab on actual tab changes only.
	_queue_council_lane_scroll()

func _advisor_office(role: String) -> String:
	var name: String = COUNCIL_OFFICES[role]
	var entry := strategy_trial.person_entry(campaign,str(campaign.government.appointments.get(role,""))) if playtest_session else _council_person(role)
	if not entry.is_empty():
		name += " · "+(OpeningNetwork.display_name(str(entry["en"]),str(entry["name"])) if playtest_session else str(entry["name"]))
	else:
		name += " · 대행"
	return name

func _council_person(role: String) -> Dictionary:
	return campaign.government.person_entry(str(campaign.government.appointments.get(role,"")),campaign.side,campaign.current_date()[0],campaign.current_date()[1])

func _council_quality(role: String, person: Dictionary) -> int:
	if person.is_empty():
		return 55 # unnamed office holder; not a historical score
	# Existing naval-roster skill fields must retain their real legacy weights.
	# Use the sourced specialist metric only when that field actually exists.
	var keys: Array = COUNCIL_SKILLS[role]
	if campaign.staff_council_enabled and not playtest_session and ((role=="finance" and person.has("publicFinance")) or (role=="shipyard" and person.has("navalEngineering"))):
		keys=campaign.NationalStaff.SKILLS.get(role,keys)
	return roundi(0.7*int(person.get(keys[0],50))+0.3*int(person.get(keys[1],50)))

func _office_heading(parent: Control, role: String, proposal: Dictionary = {}) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var icon := TextureRect.new()
	icon.texture = load("res://assets/interface/"+OFFICE_ICONS[role]+".svg") as Texture2D
	icon.custom_minimum_size = Vector2(18,18)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var speaker := _council_speaker(role,proposal)
	if not speaker.is_empty():
		var face := TextureRect.new()
		face.texture = ART.portrait(speaker["key"],speaker["civilian"],0,"",campaign.side,false)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(34,42)
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(face)
	if speaker.is_empty():
		var heading := _label(row,_advisor_office(role))
		heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_display_heading(heading,15)
	else:
		_person_name_button(row,str(speaker["name"])+" · "+str(speaker["field_title"]) if speaker.has("field_title") else _advisor_office(role),speaker,str(speaker.get("field_title",COUNCIL_OFFICES[role])),Color("#fff0c4"))

func _change_council_fleet(step: int) -> void:
	council_fleet_page += step
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _advisor_card(voice: String, detail: String, role: String, proposal: Dictionary) -> void:
	var item := _paper(advisor_details,Color("#234048"),true)
	_office_heading(item,role,proposal)
	var line := _label(item,voice)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pick := _button(item,_with_cp(detail,_advisor_points(role,proposal))+" · 검토",_open_advisor_role.bind(role))
	pick.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pick.alignment = HORIZONTAL_ALIGNMENT_LEFT

func _open_advisor_role(role: String, detail: Dictionary = {}, reviewed_counteroffer: bool = false, deferred_note: Dictionary = {}, goal_focus: Dictionary = {}) -> void:
	var p: Dictionary = detail if not detail.is_empty() and (playtest_session or reviewed_counteroffer) else _staff_proposals().get(role,{})
	if not advisor_dialog.visible or not advisor_details_open or p.is_empty():
		return
	advisor_result = ""
	advisor_review_epoch += 1
	advisor_scene_step = 0
	advisor_has_debaters = false
	advisor_return_scroll = advisor_scroll.scroll_vertical
	advisor_terms = {"role":role,"proposal":p,"turn":campaign.turn,"side":campaign.side,"gold":campaign.economy.gold,"oil":campaign.economy.resources["oil"],"parts":campaign.economy.resources["parts"],"steel":campaign.economy.resources["steel"]}
	if not deferred_note.is_empty():
		advisor_terms["deferred_note"] = deferred_note.duplicate(true)
	if not goal_focus.is_empty() and not playtest_session:advisor_terms["goal_focus"]=goal_focus.duplicate(true)
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _proceed_advice_scene() -> void:
	if not advisor_dialog.visible or advisor_terms.is_empty():
		return
	if advisor_scene_step<2:
		advisor_scene_step = 1 if advisor_scene_step==0 and advisor_has_debaters else 2
		_refresh_first_turn()
		advisor_scroll.set_deferred("scroll_vertical",0)
		return
	_execute_advice()

func _deferred_council_note() -> Dictionary:
	return council_choices.deferred_move if playtest_session else campaign.council_deferred_move

func _defer_current_movement() -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=2 or not _deferred_council_note().is_empty():
		return
	if advisor_terms.get("role","")!="operations" or advisor_terms.get("turn")!=campaign.turn or advisor_terms.get("side")!=campaign.side:
		return
	var plan: Dictionary = advisor_terms["proposal"]
	if plan.get("directive",false) or _first_move_offer(int(plan.get("fleet",-1)),int(plan.get("port",-1)))!=plan:
		return
	var oil: int = campaign.economy.resources["oil"]
	if playtest_session:
		if not council_choices.defer_move(campaign.turn,campaign.side,plan,oil):
			return
	else:
		campaign.restore_council_deferred_move({"due":campaign.turn+1,"side":campaign.side,"fleet":plan["fleet"],"origin":plan["origin"],"port":plan["port"],"supply":plan["supply"],"oil":oil})
		if campaign.council_deferred_move.is_empty():
			return
	_reconsider_advice()
	advisor_result = "다음 회의 재검토에 등록 · 명령은 집행하지 않았습니다."
	_refresh_first_turn()
	if not playtest_session:
		_autosave()

func _review_deferred_move() -> Dictionary:
	var note := _deferred_council_note()
	if note.is_empty() or int(note["due"])!=campaign.turn or str(note["side"])!=campaign.side:
		return {}
	var fleet: Dictionary = campaign.naval.find_fleet(int(note["fleet"]))
	if fleet.is_empty() or int(fleet.get("port",-1))!=int(note["origin"]) or str(fleet.get("side",""))!=campaign.side:
		return {"reason":"함대가 없어졌거나 출발지가 달라졌습니다."}
	if campaign.ports[int(note["port"])]["owner"]!=campaign.side:
		return {"reason":"목적지가 더 이상 자국 항구가 아닙니다."}
	if int(campaign.economy.resources["oil"])<2:
		return {"reason":"이동에 필요한 석유가 부족합니다."}
	if int(fleet["used"])==campaign.turn:
		return {"reason":"이 함대는 이번 달에 이미 행동했습니다."}
	# Ignore only the supply threshold here. All other movement rules must still pass.
	var plan := _first_move_offer(int(note["fleet"]),int(note["port"]),0)
	if plan.is_empty():
		return {"reason":"지금은 같은 목적지로 이동할 수 없습니다."}
	if int(fleet["supply"])<10:
		var reason := "함대 보급이 10% 미만입니다."
		if playtest_session:
			return {"reason":reason}
		var prep := _same_fleet_supply(int(note["fleet"]))
		if prep.is_empty():
			return {"reason": reason+" 현 위치에서 보급하려면 자국 항구와 부품 200톤이 필요합니다."}
		return {"reason":reason,"supply_plan":prep}
	return {"plan":plan}

func _open_deferred_supply(expected: Dictionary, quote: Dictionary) -> void:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty():
		return
	if expected.is_empty() or _deferred_council_note()!=expected or _review_deferred_move().get("supply_plan",{})!=quote:
		_refresh_first_turn()
		return
	_open_advisor_role("logistics",quote,true)
	advisor_terms["deferred_supply_note"] = expected.duplicate(true)
	advisor_scene_step = 2
	_refresh_first_turn()

func _open_deferred_move(expected: Dictionary) -> void:
	if not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty():
		return
	var now := _review_deferred_move()
	if not now.has("plan") or now["plan"]!=expected:
		_refresh_first_turn()
		return
	if playtest_session:
		council_choices.deferred_move.clear()
	_open_advisor_role("operations",now["plan"],true,{} if playtest_session else _deferred_council_note())

func _dismiss_deferred_move(expected: Dictionary) -> void:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or _deferred_council_note()!=expected or expected.get("due")!=campaign.turn:
		return
	campaign.council_deferred_move.clear()
	_refresh_first_turn()
	_autosave()

func _render_scheduled_move() -> bool:
	var note := _deferred_council_note()
	if not note.is_empty() and int(note.get("due",-1))==campaign.turn+1 and str(note.get("side",""))==campaign.side:
		var scheduled := _paper(advisor_details,Color("#263a49"),true)
		scheduled.name = "ScheduledCouncilMove"
		_display_heading(_label(scheduled,"다음 회의에 등록됨"),16)
		_label(scheduled,"%s → %s · %d턴 재검토 · 아직 집행하지 않았습니다." % [_port_name(int(note["origin"])),_port_name(int(note["port"])),int(note["due"])])
		return true
	return false

func _render_deferred_move_expiry() -> void:
	var report: Dictionary = campaign.deferred_move_expiry(campaign.last_settlement_record())
	if report.is_empty():
		return
	var panel := _paper(advisor_details,Color("#3e3432"),true)
	panel.name = "DeferredCouncilMoveExpired"
	_display_heading(_label(panel,"지난 회의 보류 안건 · 미집행"),16)
	_label(panel,"%s → %s · 재검토 기한이 끝났습니다. 이동·자원 차감 없음." % [_port_name(report["origin"]),_port_name(report["port"])]).name = "DeferredCouncilMoveExpiryReason"

func _render_deferred_move() -> void:
	if _render_scheduled_move():
		return
	var review := _review_deferred_move()
	if review.is_empty():
		return
	var note := _deferred_council_note()
	var panel := _paper(advisor_details,Color("#263a49"),true)
	panel.name = "DeferredCouncilMove"
	_display_heading(_label(panel,"지난 회의 보류 안건"),16)
	_label(panel,"%s → %s · 현재 조건을 다시 확인했습니다." % [_port_name(int(note["origin"])),_port_name(int(note["port"]))])
	var fleet: Dictionary = campaign.naval.find_fleet(int(note["fleet"]))
	var own_fleet: bool = not fleet.is_empty() and str(fleet.get("side",""))==campaign.side and campaign.combat.strength(fleet,campaign.naval.ships)>0
	var oil_now := int(campaign.economy.resources["oil"])
	var booked := _label(panel,"등록 때 · 보급 %d%% · 보유 석유 %s" % [int(note["supply"]),_tonnes(int(note["oil"]))])
	booked.name = "DeferredMoveAtRegistration"
	var supply_now := "%d%%" % int(fleet["supply"]) if own_fleet else "확인 불가"
	var current := _label(panel,"현재 · 보급 %s · 보유 석유 %s" % [supply_now,_tonnes(oil_now)])
	current.name = "DeferredMoveNow"
	if review.has("plan") and own_fleet:
		var plan: Dictionary = review["plan"]
		var ready: Dictionary = campaign.naval.movement_readiness(fleet)
		var forecast := _label(panel,"이동 직후 예상 · 보급 %d%% · 보유 석유 %s" % [int(ready["supply"]),_tonnes(oil_now-campaign.naval.MOVE_OIL)])
		forecast.name = "DeferredMoveForecast"
		if int(plan.get("source_risk",0))>0:
			_label(panel,"출발지: 이 함대가 떠나면 인접 교전국 항구가 있는 거점에 자국 함대가 남지 않습니다.")
		if int(plan.get("dest_risk",0))>0:
			_label(panel,"도착지: 현재 자국 함대가 없는 거점에 함대가 합류합니다.")
		_button(panel,"새 조건으로 다시 토론",_open_deferred_move.bind(plan))
	else:
		var blocked := _label(panel,str(review.get("reason","같은 함대를 확인할 수 없습니다.")))
		blocked.name = "DeferredMoveBlocked"
		if review.has("supply_plan"):
			var prep := _button(panel,"현 위치에서 선보급 검토 · 부품 200톤",_open_deferred_supply.bind(note.duplicate(true),review["supply_plan"]))
			prep.name = "DeferredCouncilSupply"
			prep.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not playtest_session:
		_button(panel,"이 안건 접기",_dismiss_deferred_move.bind(note.duplicate()))
	_label(panel,"자동 집행되지 않으며 이 재검토는 이번 회의까지만 표시됩니다.")

func _reconsider_advice() -> void:
	var previous := advisor_return_scroll
	var epoch := advisor_review_epoch
	var tab := advisor_category
	if playtest_session and advisor_scene_step==2 and not advisor_terms.is_empty() and int(advisor_terms["turn"])==campaign.turn:
		var role: String = advisor_terms["role"]
		var plan: Dictionary = advisor_terms["proposal"]
		var resources := _council_choice_resources()
		council_choices.record(campaign.turn,_council_choice_key(role,plan),_council_choice_title(role,plan),false,_review_consequence(role,plan),resources,resources)
	advisor_terms.clear()
	advisor_scene_step = 0
	advisor_result = ""
	_refresh_first_turn()
	# Let the category cards and their scroll range lay out before restoring position.
	await get_tree().process_frame
	await get_tree().process_frame
	if advisor_dialog.visible and advisor_terms.is_empty() and advisor_review_epoch==epoch and advisor_category==tab:
		var bar := advisor_scroll.get_v_scroll_bar()
		advisor_scroll.scroll_vertical = clampi(previous,0,maxi(0,roundi(bar.max_value-bar.page)))

func _advisor_title(role: String, p: Dictionary) -> String:
	match role:
		"operations": return "%s → %s · 석유 200톤" % [_port_name(p["origin"]),_port_name(p["port"])]
		"logistics": return "%s 함대 보급 · 부품 200톤" % _port_name(p["port"])
		"administration": return "%s 상업 개발 · %d백만" % [_port_name(p["port"]),p["cost"]]
		"diplomacy": return "%s %s · %d백만" % [_nation_name(p["target"]),"휴전 갱신" if p["action"] == "extend" else "통상협정",p["cost"]]
		"intelligence": return "%s 정찰 · %d백만" % [_nation_name(p["target"]),p["cost"]]
		"shipyard":
			var name: String = ROSTER.data["ships"][p["ship"]]["name"]
			return "%s 수리 · 10백만·부품 200톤" % name if p["action"] == "repair" else "%s 건조 · %d백만·철강 %s" % [name,p["cost"],_tonnes(p["steel"])]
		"finance":
			if p.get("action","")=="oil_route":
				return "%s 석유 수입로 · 예상 %s · 100톤당 %d백만" % [_nation_name(p["route"]["partner"]),_tonnes(p["delivered"]),p["price"]]
			return "재정 안정 정책 · 교역 예비금 %d백만" % p["reserve"]
	return ""

func _advisor_voice(role: String, p: Dictionary) -> String:
	match role:
		"operations":
			var from: String = _port_name(int(p["origin"]))
			var to: String = _port_name(int(p["port"]))
			var supply: int = int(p["supply"])
			var reason := "정박지를 옮기는 안입니다. 더 급한 일이 있다면 이 함대는 지금 자리에 두시죠."
			if p.get("focus") == "reinforce":
				reason = "저쪽엔 경계를 맡을 함대가 없습니다. 지금 전력을 보내 두는 편이 낫겠습니다."
			elif p.get("focus") == "regroup":
				reason = "본거지에 남아 있는 함대가 없습니다. 이 함대를 먼저 돌려보내시죠."
			if int(p.get("source_risk",0)) > 0:
				reason += " 출발지에는 다른 함대가 남지 않습니다."
			if supply <= 30 and _council_quality(role,_council_person(role)) < 70:
				reason = "보급은 도착하고 나서 해도 됩니다."
			elif supply <= 30:
				reason = "도착 후 보급이 낮아지니, 출항 전 보급도 고려하십시오."
			return "“%s의 함대를 %s에 보내는 편이 좋겠습니다. %s”" % [from,to,reason]
		"logistics":
			if int(campaign.economy.resources["parts"]) <= 4 and _council_quality(role,_council_person(role)) >= 70:
				return "“보급률은 %d%%입니다. 보급 후 수리용 부품이 부족할 수 있습니다.”" % p["supply"]
			return "“현재 보급률은 %d%%. 출항 전에 채우시죠.”" % p["supply"]
		"administration": return "“%s의 상업 시설을 늘리시죠. 당장은 돈이 들지만, 이후에는 항구에서 거두는 세입이 늘어납니다.”" % _port_name(int(p["port"]))
		"diplomacy": return "“휴전이 %d턴 남았습니다. 지금 갱신하시죠.”" % p["remaining"] if p["action"] == "extend" else "“교전 중이 아니니 통상협정을 맺을 수 있습니다.”"
		"intelligence":
			if _council_quality(role,_council_person(role)) >= 70:
				return "“정찰은 함대 수를 알려주지만 정확한 위치나 전력까지 보장하지는 않습니다.”"
			return "“보고를 받은 뒤 다음 명령을 내리는 게 어떻겠습니까?”"
		"shipyard": return "“지금 수리하면 내구도를 %d에서 %d까지 복구합니다.”" % [p["hp"],p["after"]] if p["action"] == "repair" else "“%s에 발주하면 %d턴에 인도 예정입니다.”" % [_port_name(p["port"]),p["ready"]]
		"finance":
			if p.get("action","")=="oil_route":
				return "“지금은 노선만 개설합니다. 정산 때 재고와 예비금 범위에서 매입하고, 상대 재고가 소진되면 공급이 멈춥니다.”"
			return "“교역에 쓸 돈과 남겨둘 예비금을 나누시죠. 지금 자금이 차감되지는 않습니다.”"
	return ""

func _player_motion_voice(role: String, proposal: Dictionary) -> String:
	match role:
		"operations":
			return "“%s에 있는 함대를 %s로 보내는 안을 검토해 주십시오. 출발지를 비워도 괜찮은지부터 듣고 싶습니다.”" % [_port_name(int(proposal["origin"])),_port_name(int(proposal["port"]))]
		"logistics":
			return "“%s의 함대부터 보급하는 안을 올립니다. 그 뒤에 다른 함대를 수리할 몫이 남는지도 살펴주십시오.”" % _port_name(int(proposal["port"]))
		"administration":
			return "“%s의 상업 시설을 먼저 늘리는 안을 검토합시다. 당장 다른 곳에 써야 할 돈이 있는지 듣고 싶습니다.”" % _port_name(int(proposal["port"]))
		_:
			return "“원안 말고 이 안도 검토해 봅시다. 지금 실행했을 때 감수해야 할 것부터 말씀해 주십시오.”"

func _council_speaker(role: String, proposal: Dictionary = {}) -> Dictionary:
	var key: String = strategy_trial.posting(campaign,role) if playtest_session else str(campaign.government.appointments.get(role,""))
	var field_title := ""
	if not playtest_session and not proposal.is_empty():
		var slot := ""
		match role:
			"operations","logistics":
				slot = "fleet:%d:%s" % [int(proposal.get("fleet",-1)),"admiral" if role=="operations" else "deputy"]
				field_title = "함대 제독" if role=="operations" else "함대 부관"
			"administration":
				slot = "port:%d:administrator" % int(proposal.get("port",-1))
				field_title = "항구 책임자"
		if not slot.is_empty():
			var placed: String = campaign.government.field_person(campaign,slot)
			if not placed.is_empty():
				key = placed
			else:
				field_title = ""
	if key.is_empty():
		return {}
	var entry: Dictionary = strategy_trial.person_entry(campaign,key) if playtest_session else campaign.government.person_entry(key,campaign.side,campaign.current_date()[0],campaign.current_date()[1])
	if entry.is_empty():
		return {}
	var civilian: bool = bool(entry.get("civilian", entry.get("expertise","") in ["finance","administration","diplomacy"]))
	var title := str(entry.get("name",key))
	if playtest_session:
		title = OpeningNetwork.display_name(str(entry.get("en",key)),title)
	var speaker := {"key":key,"name":title,"civilian":civilian,"role_id":role}
	if not field_title.is_empty():
		speaker["field_title"] = field_title
	return speaker

# Display-only staff coverage: this does not create a person or fill a government seat.
func _council_review_speaker(role: String, proposal: Dictionary = {}) -> Dictionary:
	var named := _council_speaker(role,proposal)
	if not named.is_empty() or playtest_session or advisor_terms.get("role","")!="operations" or not role in ["operations","logistics","finance"]:
		return named
	var label := str(COUNCIL_OFFICES[role])+" 대행"
	return {"name":label,"field_title":label,"acting":true}

func _council_reply(role: String, line: String, stance: String, speaker: Dictionary, caption: String = "") -> Control:
	return _dialogue_bubble(advisor_details,str(speaker.get("field_title",COUNCIL_OFFICES.get(role,GUEST_ROLES.get(role,role)))),OFFICE_ICONS[role],line,stance,speaker,caption)

func _dialogue_bubble(parent: Control, role_title: String, icon: String, line: String, stance: String, speaker: Dictionary, caption: String = "") -> Control:
	var tint: Color = {"제안":Color("#254750"),"찬성":Color("#284840"),"신중":Color("#37464a"),"반대":Color("#593f35"),"직접 지시":Color("#334550"),"국가 방침":Color("#454338"),"상부 지시":Color("#364758")}.get(stance,Color("#27424a"))
	var report := _paper(parent,tint,true)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	report.add_child(row)
	var named: bool = not speaker.is_empty() and not speaker.get("acting",false)
	var face := TextureRect.new()
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(48,58) if named else Vector2(22,26)
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var fallback := false
	if named:
		face.texture = ART.portrait(speaker["key"],speaker["civilian"],0,str(speaker.get("office_mark","")),campaign.side,false)
		fallback = ART.documented_portrait_path(speaker["key"],speaker["civilian"]).is_empty() and speaker["key"] != "Chester Nimitz"
	else:
		face.texture = load("res://assets/interface/"+icon+".svg") as Texture2D
	row.add_child(face)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation",3)
	row.add_child(text)
	var who: String = role_title if speaker.is_empty() else str(speaker["name"])
	if stance == "직접 지시":
		who = "지휘관"
	var emphasis: Color = {"찬성":Color("#b8f4ce"),"신중":Color("#fff0b4"),"반대":Color("#ffd0bd")}.get(stance,Color("#f3e3b8"))
	if named and stance!="직접 지시":
		_person_name_button(text,stance+" · "+who,speaker,role_title,emphasis)
	else:
		var header := _label(text,stance+" · "+who)
		header.add_theme_font_size_override("font_size",16)
		header.add_theme_color_override("font_color",emphasis)
	if named:
		_label(text,role_title+(" · 대체 삽화" if fallback else "")).add_theme_color_override("font_color",Color("#d2e1e7"))
	if not caption.is_empty():
		_label(text,caption).add_theme_color_override("font_color",Color("#eef8fb"))
	# Put the body at full card width. Narrow screens no longer sacrifice every line to the portrait column.
	_label(report,line).add_theme_color_override("font_color",Color("#edf4f7"))
	return report

func _person_name_button(parent: Control, caption: String, speaker: Dictionary, role_title: String, tint: Color) -> void:
	var button := _button(parent,caption+" · 정보",func(): _meeting_person_details(speaker,role_title,parent.get_window()))
	button.set_meta("council_person_key",speaker["key"])
	button.tooltip_text = "인물 정보 · "+str(speaker["name"])
	button.accessibility_name = str(speaker["name"])+" 인물 정보"
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0,38)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.add_theme_font_size_override("font_size",15)
	button.add_theme_color_override("font_color",tint)

func _meeting_person_details(speaker: Dictionary, role_title: String, owner: Window, return_label:String="회의로 돌아가기") -> void:
	if speaker.is_empty() or not is_instance_valid(owner):
		return
	var dialog := AcceptDialog.new()
	dialog.name = "CouncilPersonDetails"
	dialog.title = "인물 정보"
	dialog.ok_button_text = return_label
	dialog.add_theme_stylebox_override("panel",_command_style(Color("#132935"),Color("#71827b")))
	var frame := VBoxContainer.new()
	dialog.add_child(frame)
	var scroll := CouncilTouchScroll.new()
	_configure_meeting_scroll(scroll)
	frame.add_child(scroll)
	_meeting_scroll_buttons(frame,scroll)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation",8)
	scroll.add_child(details)
	var key: String = speaker["key"]
	var side: String = campaign.side
	var role: String = str(speaker.get("role_id",""))
	var entry: Dictionary = strategy_trial.person_entry(campaign,key) if playtest_session else campaign.government.person_entry(key,side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0)
	var bio_key: String = {"Franklin D. Roosevelt":"프랭클린 D. 루스벨트","Winston Churchill":"윈스턴 처칠","Charles de Gaulle":"샤를 드골","Hirohito":"히로히토","Hideki Tojo":"도조 히데키"}.get(key,key)
	var bio: Dictionary = MEETING_BIOGRAPHIES.data.get(bio_key,MEETING_BIOGRAPHIES.data.get(str(speaker["name"]),{}))
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation",12)
	details.add_child(heading)
	var written := VBoxContainer.new()
	written.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(written)
	_display_heading(_label(written,str(speaker["name"])),18)
	_label(written,"%s · %s" % [_nation_name(side),role_title])
	if not bio.is_empty():
		_label(written,"생몰연도 · %d–%d년" % [bio["birth"],bio["death"]])
	else:
		var known_birth: int = int(ROSTER.data["birth_years"].get(key,0))
		_label(written,"출생 · %d년 / 사망 연도 미확인" % known_birth if known_birth>0 else "생몰연도 · 자료 미등록")
	var portrait := TextureRect.new()
	portrait.texture = ART.portrait(key,speaker["civilian"],0,str(speaker.get("office_mark","")),side,false)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size = Vector2(70,89)
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	heading.add_child(portrait)
	heading.move_child(portrait,0)
	if ART.documented_portrait_path(key,speaker["civilian"]).is_empty() and key!="Chester Nimitz":
		_label(details,"대체 삽화 · 실물 초상이 아닙니다.")
	var dedicated_record: Dictionary = ART.NAMED_PORTRAITS.data.get(key,{})
	if dedicated_record.get("art_basis","") == "service_record":
		_label(details,"복무 기록 참고 창작 초상 · 실물 사진이 아닙니다.")
		var record_url := str(dedicated_record.get("reference",""))
		if record_url.begins_with("https://"):
			_button(details,"인물 복무 기록 · 출처",func(): OS.shell_open(record_url))
	if not bio.is_empty():
		var history := _paper(details,Color("#213e4a"),true)
		_display_heading(_label(history,"어떤 인물인가"),16)
		_label(history,str(bio["overview"]))
		_display_heading(_label(history,"주요 이력"),16)
		for event: String in bio["milestones"]:
			_label(history,"• "+event)
		_button(history,"출처: "+str(bio["source_name"]),func(): OS.shell_open(str(bio["source_url"]))).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not entry.is_empty():
		if entry.has("office"):
			_label(details,"확인된 재임 · "+str(entry["office"])+" · 게임 적성은 별도 수치입니다.")
			var office_url:=str(entry.get("source",""))
			if office_url.begins_with("https://"):_button(details,"공식 재임 기록 · 출처",func():OS.shell_open(office_url)).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		elif str(entry.get("source","")).begins_with("https://"):
			var specialist_source:=str(entry["source"])
			var historical:Dictionary=campaign.NationalStaff.historical(side,campaign.current_date(),role,key)
			if not historical.is_empty():_label(details,"확인된 재임 · "+str(historical.get("office",""))+" · 게임 적성은 별도 수치입니다.")
			_button(details,"공식 인물 기록 · 출처",func():OS.shell_open(specialist_source)).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if campaign.staff_council_enabled and not playtest_session:
			var eligible:PackedStringArray=[]
			for eligible_role:String in _government_eligible_roles(key):eligible.append(COUNCIL_OFFICES[eligible_role])
			_label(details,"적격 보직 · "+(" / ".join(eligible) if not eligible.is_empty() else "없음")).name="GovernmentEligibleRoles"
		_display_heading(_label(details,"게임 보직·능력치"),16)
		var fields := {"command":"지휘","logistics":"군수","politics":"내정","diplomacy":"외교","intel":"정보","aviation":"항공","submarine":"잠수함","navalEngineering":"조선","publicFinance":"재정"}
		var values: PackedStringArray = []
		for stat: String in fields:
			if entry.has(stat):
				values.append("%s %d" % [fields[stat],int(entry[stat])])
		if not values.is_empty():
			_label(details,"게임 능력치 · "+" · ".join(values))
		if playtest_session and not role.is_empty():
			_label(details,"이 보직 적합도 %d · 현재 신뢰 %d" % [strategy_trial.quality(campaign,role,key),int(strategy_trial.loyalty.get(key,50))])
	if GUEST_ROLES.has(role):
		_label(details,"전문 분야 · "+GUEST_ROLES[role]+" · 관련 안건에만 참석")
	var portrait_record: Dictionary = PORTRAITS.data.get(key,WEB_ARCHIVE.data["representative_photos"].get(str(speaker["name"]),{}))
	if not portrait_record.is_empty():
		_button(details,"실제 기록 사진 · 출처",func(): OS.shell_open(_archive_url(portrait_record,false)))
	elif key in ["조지 6세","John Anderson","Pierre Mendès France","Henry R. Moore","Donald Macintyre","Lionel Wells"]:
		var reference: String = str(ART.NAMED_PORTRAITS.data.get(key,{}).get("reference",""))
		if reference.begins_with("https://commons.wikimedia.org/wiki/File:"):
			_button(details,"삽화 참고 사진 · 출처",func(): OS.shell_open(reference))
	var life_detail := ART.record_detail_entry("person",key)
	var life_picture := ART.record_detail_texture("person",key)
	if not life_detail.is_empty() and life_picture != null:
		var biography_art := _paper(details,Color("#213e4a"),true)
		_display_heading(_label(biography_art,"말년 삽화"),16)
		var picture := _art_panel(biography_art)
		picture.custom_minimum_size.y = 152
		picture.texture = life_picture
		_label(biography_art,life_detail["caption"])
		_button(biography_art,"참고 기록 사진 출처",func(): OS.shell_open(life_detail["source"]))
	_enable_setup_touch_scroll(details,false)
	owner.add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	var area := get_viewport_rect().size
	dialog.popup_centered(Vector2i(int(minf(420,area.x-26)),int(minf(435 if not bio.is_empty() else (300 if entry.is_empty() else 365),area.y-50))))

func _council_diplomatic_followup(role: String, proposal: Dictionary, info: Dictionary) -> Dictionary:
	var partner := str(proposal.get("target",""))
	if partner.is_empty() or not campaign.participants.has(partner):
		return {}
	var previous: Dictionary = campaign.foreign_council_cases.get(partner,{})
	var relation: String = campaign.diplomacy.relation(campaign.side,partner)
	var recency: int = campaign.turn-int(previous.get("turn",-99))
	if recency<1 or recency>3:
		return {}
	var changed: bool = relation!=previous.get("after","")
	var receipt: Dictionary = previous.get("receipt",{})
	var shortage: bool = previous.get("action","")=="oil" and not receipt.is_empty() and int(receipt.get("amount",0))<int(previous.get("quantity",0))
	var label := _nation_name(partner)
	var evidence := "지난 %d턴 %s 이후 현재 관계는 %s입니다." % [int(previous["turn"]),_foreign_council_title(str(previous["action"])),REL.get(relation,"미확인")]
	if shortage:
		evidence += " 지난 계약 %s 중 %s만 들어왔습니다." % [_tonnes(int(previous["quantity"])),_tonnes(int(receipt.get("amount",0)))]
	if role=="intelligence":
		var careful := _council_quality(role,info)>=72
		var follow := "다시 확인하되 정찰만으로 상대 의도까지는 알 수 없습니다." if careful else "다음 결정을 미루기보다는 우선 새 보고를 받죠."
		return {"stance":"찬성" if changed or shortage else "조건부","line":"“"+evidence+" "+follow+"”"}
	var trade_minded: bool = str(info.get("skill","")) in ["economy","trade","supply"]
	var stance := "만류" if relation not in ["ally","peace","truce"] else ("조건부" if changed or shortage else "찬성")
	var advice := "%s와의 다음 조건을 보기 전에 대체 공급처도 검토합시다." % label if shortage and trade_minded else "협정 검토와 실제 입고는 별개입니다. 양쪽 조건을 확인하죠."
	if relation not in ["ally","peace","truce"]:
		advice = "이 관계에선 기존 교역 조건을 그대로 쓸 수 없습니다."
	elif proposal.get("action")=="extend":
		advice = "휴전 갱신으로 기한을 확보하되 상대가 받아들인 뒤에만 약속으로 계산합시다."
	return {"stance":stance,"line":"“"+evidence+" "+advice+"”"}

func _council_personal_judgment(role: String, proposal: Dictionary, speaker: Dictionary, baseline: Dictionary = {}, projection: Dictionary = {}) -> Dictionary:
	if playtest_session or role not in ["finance","logistics","diplomacy","intelligence"] or speaker.is_empty():
		return {}
	var person := str(speaker["key"])
	var info: Dictionary = campaign.government.person_entry(person,campaign.side,campaign.current_date()[0],campaign.current_date()[1] if campaign.staff_council_enabled else 0)
	if info.is_empty():
		return {}
	var record: Dictionary = campaign.council_advice_record(person,role)
	if role=="intelligence":
		return _council_diplomatic_followup(role,proposal,info)
	if role=="diplomacy":
		var follow := _council_diplomatic_followup(role,proposal,info)
		var partner := str(proposal.get("target",""))
		if not campaign.participants.has(partner) or partner==campaign.side:
			return {}
		var relation: String = campaign.diplomacy.relation(campaign.side,partner)
		var experienced := _council_quality(role,info)>=72
		var trade_first: bool = str(info.get("skill","")) in ["economy","trade","supply"]
		var caution: bool = (experienced and relation=="truce") or int(record["score"])<0
		var view := "조건부터 좁혀 상대의 답을 확인합시다." if caution else ("문을 열어야 다음 교역을 논의할 수 있습니다." if trade_first else "협정 하나로 관계가 바뀌진 않습니다. 요구 범위를 명시합시다.")
		var line := str(follow.get("line","“%s와는 현재 %s 상태입니다.”" % [_nation_name(partner),REL.get(relation,"미확인")]))+" "+view
		if record["last"]=="missed":
			line += " 전번 약속은 월말까지 지켜지지 않았습니다."
		elif record["last"]=="met":
			line += " 전번 약속은 월말까지 유지됐습니다."
		return {"line":line,"stance":"만류" if relation=="war" else ("조건부" if caution else follow.get("stance","찬성" if trade_first else "조건부"))}
	var skill := str(info.get("skill",""))
	var strong := _council_quality(role,info)>=72
	var opinion := int(record["score"])
	var line := ""
	if role=="finance":
		var oil: bool = proposal.get("action")=="oil_route"
		var reserve := maxi(45,int(campaign.trade.cash_reserve))
		var room: int = campaign.economy.gold-reserve
		if oil:
			var cost: int = maxi(0,int(baseline.get("cash_due",campaign.economy.gold))-int(projection.get("cash_due",campaign.economy.gold)))
			opinion += 1 if skill in ["trade","supply","industry"] else -1
			opinion += -2 if strong and room<cost else (1 if cost>0 and room>=cost*2 else 0)
			line = "“계약은 물량을 보장하지 않습니다. 예비금을 빼면 %d백만이 남습니다. %s”" % [room,"지금 계약해 공급처를 확보합시다." if opinion>0 else "현금을 남기고 다음 보고에서 공급처를 다시 비교하죠."]
		else:
			opinion += 1 if skill not in ["trade","supply","industry"] else -1
			opinion += 1 if room<30 else 0
			line = "“%s”" % ("다른 투자가 늦더라도 먼저 현금을 남겨야 합니다." if opinion>0 else "예비금만 높이면 살 수 있는 물량이 줄어듭니다. 수입이나 개발 기회와 먼저 비교하죠.")
	else:
		var supply: int = int(proposal.get("supply",100))
		opinion += 2 if supply<50 else (-1 if supply>=85 else 0)
		opinion += 1 if skill in ["supply","support","logistics"] else -1
		if strong and int(campaign.economy.resources.get("parts",0))<=3:
			opinion -= 2
		line = "“보급은 %d%%입니다. %s”" % [supply,"먼저 채우고 출항 여지를 남깁시다." if opinion>0 else "출항이 급하지 않다면 부품을 다른 함대나 수리에 남기죠."]
	var memory := {"met":"지난 제안은 목표를 채웠습니다.","partial":"지난 계약은 일부만 들어왔습니다.","missed":"지난 제안은 목표에 못 미쳤습니다."}
	if memory.has(record["last"]):
		line += " "+str(memory[record["last"]])
	return {"line":line,"stance":"찬성" if opinion>0 else ("만류" if opinion<0 else "조건부")}

func _council_reactions(role: String, proposal: Dictionary, baseline: Dictionary, projection: Dictionary) -> Array[Dictionary]:
	var reactions: Array[Dictionary] = []
	var gold_left: int = campaign.economy.gold-int(proposal.get("cost",0))
	var reserve: int = maxi(45,int(campaign.trade.cash_reserve))
	var cash_tight: bool = gold_left < reserve
	var parts: int = int(campaign.economy.resources.get("parts",0))
	var oil: int = int(campaign.economy.resources.get("oil",0))
	match role:
		"operations":
			var landing: int = int(proposal["supply"])-10
			var exposes: bool = int(proposal.get("source_risk",0))>0
			var transfer: bool = proposal.get("focus")=="transfer" and not proposal.get("directive",false)
			var logistics := "“도착지는 우리 거점입니다. 이번 항해를 마친 뒤에도 보급은 %d%% 남습니다.”" % landing
			if landing <= 20:
				logistics = "“도착하면 보급이 %d%%까지 떨어집니다. 지금은 보급부터 하십시오.”" % landing
			elif exposes:
				logistics = "“이 함대를 빼면 출발지에 남는 함대가 없습니다. 가까이에 적 항구가 있으니 지금 자리를 비우는 건 반대입니다.”"
			elif transfer:
				logistics = "“정박지만 바뀝니다. 이번 턴에 더 급한 임무가 있다면 함대를 남겨두죠.”"
			reactions.append({"role":"logistics","stance":"반대" if landing<=20 or exposes else ("신중" if transfer else "찬성"),"line":logistics})
			var oil_after := oil-2
			var fuel_short: bool = oil_after < int(baseline.get("fleet_oil",2))
			reactions.append({"role":"finance","stance":"반대" if fuel_short else ("신중" if transfer else "찬성"),"line":"“석유 200톤을 쓰면 %s 남습니다. %s”" % [_tonnes(oil_after),"다른 함대를 여럿 움직이기엔 부족합니다." if fuel_short else ("보류하면 석유와 이 함대의 행동 기회가 남습니다." if transfer else "현재 재고로는 감당할 수 있습니다.")]})
		"finance":
			var buying: bool = proposal.get("action","")=="oil_route"
			var oil_gain: int = int(proposal.get("delivered",0))
			reactions.append({"role":"logistics","stance":"찬성" if buying else "신중","line":"“정산에 들어오면 석유가 %s 늘어납니다. 공급처 재고가 줄면 계획을 다시 짜야 합니다.”" % _tonnes(oil_gain) if buying else "“예비금은 필요합니다. 다만 다음 정산에 물자까지 충분한지는 별도로 봐야 합니다.”"})
			var cash_delta: int = int(projection.get("cash_due",baseline.get("cash_due",0)))-int(baseline.get("cash_due",0))
			reactions.append({"role":"administration","stance":"신중","line":"“수입을 열면 보류할 때보다 다음 달 자금이 %d백만 줄어듭니다. 항구 개발과 같은 예산입니다.”" % maxi(0,-cash_delta) if buying else "“비축은 유용하지만 높은 예비금은 수입에 쓸 돈을 묶습니다. 필요한 노선이 있으면 먼저 확인하시죠.”"})
		"logistics":
			var few := parts-2<2
			reactions.append({"role":"shipyard","stance":"반대" if few else "찬성","line":"“부품이 %s 남습니다. %s”" % [_tonnes(parts-2),"수리 소요분을 남기려면 보급 순서를 미루십시오." if few else "보급 이후에도 수리할 여유가 있습니다."]})
			var supply: int = int(proposal.get("supply",100))
			reactions.append({"role":"operations","stance":"찬성" if supply<50 else "신중","line":"“현재 보급 %d%%입니다. %s”" % [supply,"다음 출항에 앞서 이 함대부터 보급하는 게 좋겠습니다." if supply<50 else "출항 계획이 없다면 다른 함대 보급과 비교하십시오."]})
		"shipyard":
			var building: bool = proposal.get("action","")=="build"
			reactions.append({"role":"operations","stance":"신중" if building else "찬성","line":"“지금 발주해도 %d턴에야 전력에 합류합니다. 당장 쓸 전력과 구분해야 합니다.”" % int(proposal.get("ready",0)) if building else "“수리는 이미 배치된 함정의 내구도를 높입니다. 새 함정이 나올 때까지 기다릴 필요는 없습니다.”"})
		"administration":
			var border: int = int(proposal.get("exposure",_advisor_port_exposure(int(proposal["port"]),{})))
			reactions.append({"role":"operations","stance":"반대" if border>=2 else ("신중" if border==1 else "찬성"),"line":"“이 항구는 인접한 적 항구가 %d곳입니다. 잃으면 세입 증가도 사라집니다.”" % border if border>0 else "“현재 인접 항구 중 교전국 거점이 없습니다. 개발을 유지하는 데 유리합니다.”"})
		"diplomacy":
			var renewing: bool = proposal.get("action","")=="extend"
			reactions.append({"role":"operations","stance":"찬성" if renewing else "신중","line":"“휴전을 유지하면 한 전선에 쓸 함대를 다른 곳에 돌릴 여유가 생깁니다.”" if renewing else "“협정만으로 병력이 늘지는 않습니다. 실제 교역 계획과 같이 결정하시죠.”"})
		"intelligence":
			reactions.append({"role":"operations","stance":"신중","line":"“보고를 먼저 받는 건 좋습니다. 다만 이 정찰만으로 적 함대의 정확한 위치까지 알 수는 없습니다.”"})
	if role in ["shipyard","administration","diplomacy","intelligence"]:
		var discretionary:int=gold_left-reserve
		var alternatives:bool=not playtest_session and campaign.economy.strategy_balance_v2 and discretionary>=0 and int(proposal.get("cost",0))>0
		var condition:String="예비금 %d백만을 밑돕니다." % reserve if cash_tight else "예비금 기준 이상이 남습니다."
		if alternatives:
			condition="예비금 외 %d백만 남습니다. 보류하면 %d백만을 다른 투자에 사용할 수 있습니다." % [discretionary,int(proposal["cost"])]
		reactions.append({"role":"finance","stance":"반대" if cash_tight else ("신중" if alternatives else "찬성"),"line":"“집행 뒤 자금은 %d백만입니다. %s”" % [gold_left,condition]})
	return reactions

# Prior verified outcomes affect a named current adviser's confidence, not order rules.
func _council_recorded_reaction(reply: Dictionary, speaker: Dictionary) -> Dictionary:
	var response := reply.duplicate(true)
	var role := str(reply.get("role",""))
	var person := str(speaker.get("key",""))
	if playtest_session or person.is_empty() or role not in ["finance","logistics","diplomacy"]:
		return response
	var record: Dictionary = campaign.council_advice_record(person,role)
	match str(record.get("last","")):
		"missed":
			response["line"] += " 지난 건의는 목표에 못 미쳤습니다. 이번에도 실행 뒤 실제 결과를 확인합시다."
		"partial":
			response["line"] += " 지난 계약은 일부만 이행됐습니다. 이번 예상도 확정 수치로 보지는 맙시다."
		"met":
			response["line"] += " 지난 건의는 목표를 채웠지만 이번 조건은 다시 확인해야 합니다."
		_:
			return response
	if response["stance"]=="찬성" and int(record["score"])<0:
		response["stance"] = "조건부"
	return response

# Counteroffers are derived from current game state, not from dialogue text.
func _same_fleet_supply(fleet_id: int) -> Dictionary:
	var fleet: Dictionary = campaign.naval.find_fleet(fleet_id)
	if fleet.is_empty() or not _advisor_base_fleet_ok(fleet) or int(campaign.economy.resources["parts"])<2:
		return {}
	var port: int = int(fleet["port"])
	if campaign.ports[port]["owner"]!=campaign.side or int(fleet["supply"])>=100:
		return {}
	return {"fleet":fleet_id,"port":port,"supply":int(fleet["supply"]),"council_counter":true}

func _motion_alternatives(proposal: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not playtest_session and not bool(proposal.get("directive",false)):
		var start := int(proposal.get("origin",-1))
		var fleet_id := int(proposal.get("fleet",-1))
		if start>=0 and start<campaign.ports.size() and fleet_id>=0:
			var choices: Array[Dictionary] = []
			for target: int in campaign.ai.adjacent_ports(start):
				if target!=int(proposal.get("port",-1)):
					var move := _first_move_offer(fleet_id,target)
					if not move.is_empty():
						choices.append(move)
			choices.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
				return int(a["dest_risk"])>int(b["dest_risk"]) if a["dest_risk"]!=b["dest_risk"] else int(a["port"])<int(b["port"]))
			if not choices.is_empty():
				result.append({"role":"operations","proposal":choices[0],"label":"다른 목적지 · "+_port_name(int(choices[0]["port"])),"author":"operations"})
	var supply := _same_fleet_supply(int(proposal.get("fleet",-1)))
	if not supply.is_empty():
		result.append({"role":"logistics","proposal":supply,"label":"출항 대신 현 위치에서 먼저 보급","author":"logistics"})
	var buying := BudgetPlan.oil_route(campaign,BudgetPlan.forecast(campaign))
	if not buying.is_empty():
		result.append({"role":"finance","proposal":buying,"label":"함대는 유지하고 석유 수입로 개설","author":"finance"})
	else:
		var reserve := _finance_offer()
		if not reserve.is_empty():
			result.append({"role":"finance","proposal":reserve,"label":"함대는 유지하고 교역 예비금 확보","author":"finance"})
	return result

func _choose_motion_alternative(plan: Dictionary, by_player: bool, note: String = "") -> void:
	if advisor_terms.is_empty() or advisor_scene_step!=1 or advisor_terms["role"]!="operations" or not advisor_dialog.visible or not advisor_details_open:
		return
	if int(advisor_terms["turn"])!=campaign.turn or advisor_terms["side"]!=campaign.side or plan not in _motion_alternatives(advisor_terms["proposal"]):
		return
	if not by_player and _council_speaker(str(plan["author"])).is_empty():
		return
	var original := advisor_terms.duplicate(true)
	var origin_scroll := advisor_return_scroll
	_open_advisor_role(str(plan["role"]),plan["proposal"],true,{},original.get("goal_focus",{}))
	advisor_return_scroll = origin_scroll
	advisor_terms["motion_origin"] = original
	advisor_terms["motion_author"] = "player" if by_player else str(plan["author"])
	advisor_terms["motion_note"] = note.strip_edges().substr(0,120) if by_player else ""
	advisor_scene_step = 1
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _restore_motion_origin() -> void:
	if not advisor_terms.has("motion_origin"):
		return
	advisor_terms = advisor_terms["motion_origin"].duplicate(true)
	advisor_scene_step = 1
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _motion_press(plan: Dictionary, by_player: bool, memo: LineEdit) -> void:
	_choose_motion_alternative(plan,by_player,memo.text if is_instance_valid(memo) else "")

func _render_motion_comparison(box: Control, proposal: Dictionary, offers: Array[Dictionary]) -> void:
	var baseline := BudgetPlan.forecast(campaign)
	var options: Array[Dictionary] = [{"label":"원안 · 함대 이동","role":"operations","proposal":proposal}]
	options.append_array(offers)
	_display_heading(_label(box,"원안·대안 한눈에 비교"),16)
	_label(box,"비교 기준: 이번 안건 보류. 아래 수치는 다른 명령을 내리지 않았을 때의 예상입니다.")
	if not playtest_session:
		_label(box,"보류 · 즉시 지출과 이동 없음 · 월말 자금 %d백만" % int(baseline["cash_due"]))
		if _deferred_council_note().is_empty() and not advisor_terms.has("deferred_note"):
			var defer := _button(box,"보류 등록 검토",_proceed_advice_scene)
			defer.name = "CouncilMotionHold"
			defer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for plan: Dictionary in options:
		var role: String = plan["role"]
		var order: Dictionary = plan["proposal"]
		var forecast := BudgetPlan.alternatives(campaign,role,order)
		var card := _paper(box,Color("#214552"),true)
		_display_heading(_label(card,_with_cp(str(plan["label"]),_advisor_points(role,order))),15)
		_label(card,_review_consequence(role,order))
		if not forecast.is_empty():
			_label(card,"보류 대비 다음 정산 · "+_forecast_delta(baseline,forecast))
		else:
			_label(card,"다음 정산 예상 없음")

func _render_motion_choices(proposal: Dictionary) -> void:
	var offers := _motion_alternatives(proposal)
	if offers.is_empty():
		return
	var box := _paper(advisor_details,Color("#263a49"),true)
	_display_heading(_label(box,"원안 말고 다른 길"),16)
	_render_motion_comparison(box,proposal,offers)
	for plan: Dictionary in offers:
		var staff := _council_speaker(plan["author"])
		if not staff.is_empty():
			var voice:String={"operations":"현재 가능한 다른 경로와 원안의 결과를 비교하겠습니다.","logistics":"이 함대의 현재 상태를 개선한 뒤 다시 검토하겠습니다.","finance":"현재 예산과 교역 결과를 먼저 비교하는 안입니다."}.get(str(plan["author"]),"현재 조건에서 가능한 다른 안을 검토하겠습니다.")
			_dialogue_bubble(box,COUNCIL_OFFICES[plan["author"]],OFFICE_ICONS[plan["author"]],"“"+voice+"”","대안",staff,_review_consequence(plan["role"],plan["proposal"]))
			_button(box,"참모 대안 검토 · "+str(plan["label"]),_motion_press.bind(plan,false,null)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(box,"내 의견 발의 · 실제 명령을 골라 토론에 올립니다.")
	var memo := LineEdit.new()
	memo.placeholder_text = "발의 이유 (선택, 회의에 표시)"
	memo.max_length = 120
	memo.expand_to_text_length = false
	memo.custom_minimum_size.y = 38
	box.add_child(memo)
	for plan: Dictionary in offers:
		var motion := _button(box,"내 발의 · "+str(plan["label"]),_motion_press.bind(plan,true,memo))
		motion.name = "CouncilMotion_"+str(plan["role"])
		motion.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _review_consequence(role: String, proposal: Dictionary) -> String:
	var p := proposal
	var r: Dictionary = campaign.economy.resources
	var cash: int = campaign.economy.gold
	var cost: int = int(p.get("cost",0))
	match role:
		"operations":
			var fleet: Dictionary = campaign.naval.find_fleet(int(p["fleet"]))
			if fleet.is_empty():
				return "즉시 효과 확인 불가: 함대가 변경되었습니다."
			var after: Dictionary = campaign.naval.movement_readiness(fleet)
			return "이동 직후: 석유 %s → %s · 보급 %d%% → %d%% · 사기 %d 유지 · 피로 %d → %d" % [_tonnes(int(r["oil"])),_tonnes(int(r["oil"])-campaign.naval.MOVE_OIL),fleet["supply"],after["supply"],after["morale"],after["fatigue_before"],after["fatigue_after"]]
		"logistics":
			var boost: int = clampi(campaign.government.bonus(campaign,"logistics"),0,8)
			return "즉시: 부품 %s → %s · 보급 %d%% → %d%%" % [_tonnes(int(r["parts"])),_tonnes(int(r["parts"])-2),p["supply"],mini(100,int(p["supply"])+30+boost)]
		"finance":
			if p.get("action","")=="oil_route":
				return "지금은 수입로만 개설 · 다음 정산 예상 석유 %s" % _tonnes(int(p["delivered"]),true)
			return "즉시 자금 차감 없음 · 교역 예비금 %d백만 설정" % int(p["reserve"])
		"shipyard":
			if p["action"]=="repair":
				return "즉시: 자금 -%d백만 · 부품 -200톤 · 내구도 %d → %d" % [cost,p["hp"],p["after"]]
			return "즉시: 자금 -%d백만 · 철강 -%s / %d턴 인도 예정" % [cost,_tonnes(int(p["steel"])),p["ready"]]
		"administration":
			return "즉시: 자금 %d → %d백만 / 보유 시 다음 턴부터 세입 +%d백만" % [cash,cash-cost,campaign.economy.COMMAND_COMMERCE_BONUS]
		_:
			return "즉시: 자금 %d → %d백만" % [cash,cash-cost]

# Questions explain trade-offs, but never write an order, a promise, or a confidence change.
func _revision_answers() -> Dictionary:
	if not advisor_terms.has("motion_origin"):
		return {}
	var origin: Dictionary = advisor_terms["motion_origin"]
	var old: Dictionary = origin["proposal"]
	var current: Dictionary = advisor_terms["proposal"]
	var role: String = str(advisor_terms["role"])
	var answers := {}
	if not _council_speaker("operations").is_empty():
		var directive := " 기한은 여전히 %d턴입니다." % (int(strategy_trial.directive.get("deadline",1))-1) if old.get("directive",false) else ""
		answers["risk"] = {"role":"operations","label":"원안을 미루면 무엇을 놓치나?",
			"text":"“이번 명령만으로는 %s에 함대를 배치하지 못합니다. 석유 %s과 해당 함대의 이동 기회를 남기는 대신, 배치는 따로 명령해야 합니다.%s”" % [_port_name(int(old["port"])),_tonnes(campaign.naval.MOVE_OIL),directive]}
	if role=="logistics" and not _council_speaker("logistics").is_empty():
		var before: int = int(current["supply"])
		var after: int = mini(100,before+30+clampi(campaign.government.bonus(campaign,"logistics"),0,8))
		answers["gain"] = {"role":"logistics","label":"대안으로 얻는 것은?",
			"text":"“현재 거점에서 부품 200톤을 쓰면 보급이 %d%%에서 %d%%로 오릅니다. 이동에 쓰려던 석유는 그대로입니다.”" % [before,after]}
	elif role=="finance" and not _council_speaker("finance").is_empty():
		var line := ""
		if current.get("action","")=="oil_route":
			line = "“지금은 수입로만 엽니다. 다음 정산에 석유 %s가 들어올 것으로 보지만, 거래 상대의 재고와 우리 예산이 맞아야 합니다.”" % _tonnes(int(current["delivered"]))
		else:
			line = "“교역 예비금 %d백만을 보호합니다. 자금을 새로 쓰는 건 아니지만, 정산 때 수입에 투입할 수 있는 돈은 줄 수 있습니다.”" % int(current["reserve"])
		answers["gain"] = {"role":"finance","label":"대안으로 얻는 것은?","text":line}
	return answers

func _balanced_reserve_plan(base: Dictionary) -> Dictionary:
	if base.is_empty() or base.get("action","")=="oil_route" or _council_speaker("finance").is_empty() or base!=_finance_offer():
		return {}
	var current: int = int(campaign.trade.cash_reserve)
	var advisory: int = int(base["reserve"])
	var standing: int = 0
	if strategy_trial.directive.get("kind","") in ["reserve","fuel"]:
		standing = int(strategy_trial.directive.get("cash_floor",0))
	var lower := maxi(current,standing)
	var middle := lower+ceili(float(advisory-lower)/2.0)
	if middle>=advisory or middle<=current:
		return {}
	var plan := base.duplicate(true)
	plan["reserve"] = middle
	return plan

func _select_reserve_compromise() -> void:
	if not playtest_session or not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=1 or not advisor_terms.has("motion_origin") or advisor_terms.get("role","")!="finance" or advisor_terms.has("compromise_from"):
		return
	var base: Dictionary = advisor_terms["proposal"]
	var plan := _balanced_reserve_plan(base)
	if plan.is_empty():
		return
	advisor_terms["compromise_from"] = base.duplicate(true)
	advisor_terms["proposal"] = plan
	advisor_terms.erase("revision_question")
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _return_reserve_advice() -> void:
	if not advisor_terms.has("compromise_from") or advisor_scene_step!=1:
		return
	advisor_terms["proposal"] = advisor_terms["compromise_from"]
	advisor_terms.erase("compromise_from")
	advisor_terms.erase("revision_question")
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _reserve_exchange(panel: Control) -> void:
	if advisor_terms.get("role","")!="finance":
		return
	var active: Dictionary = advisor_terms["proposal"]
	var base: Dictionary = advisor_terms.get("compromise_from",active)
	var middle := _balanced_reserve_plan(base)
	if middle.is_empty():
		return
	var staff := _council_speaker("finance")
	var operations := _council_speaker("operations")
	var current: int = int(campaign.trade.cash_reserve)
	_display_heading(_label(panel,"예비금 절충안"),16)
	if not operations.is_empty():
		_dialogue_bubble(panel,COUNCIL_OFFICES["operations"],OFFICE_ICONS["operations"],
			"“함대를 남기더라도 물자 확보까지 늦출 수는 없습니다. 지금보다 비축을 늘리되 교역에 쓸 돈도 남길 수 있습니까?”","재질문",operations)
	_dialogue_bubble(panel,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],
		"“교역 예비금을 %d백만에서 %d백만으로 올리는 안이라면 제 제안보다 %d백만을 덜 묶습니다. 대신 그만큼 비상시에 보호할 자금은 줄어듭니다.”" % [current,int(middle["reserve"]),int(base["reserve"])-int(middle["reserve"])],"절충 제안",staff)
	var original_forecast := BudgetPlan.alternatives(campaign,"finance",base)
	var compromise_forecast := BudgetPlan.alternatives(campaign,"finance",middle)
	_label(panel,"재정담당 원안 %d백만 · 절충안 %d백만" % [int(base["reserve"]),int(middle["reserve"])])
	_label(panel,"절충안의 월말 예상: 원안 대비 "+_forecast_delta(original_forecast,compromise_forecast))
	_label(panel,"정산 전망이 같아도 보호되는 예비금은 다릅니다. 두 안 모두 지금 자금을 지출하지 않습니다.")
	if advisor_terms.has("compromise_from"):
		_button(panel,"재정담당 원안으로 돌아가기",_return_reserve_advice).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		_button(panel,"절충안 %d백만 검토" % int(middle["reserve"]),_select_reserve_compromise).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _ask_revision_question(key: String) -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=1 or not _revision_answers().has(key):
		return
	advisor_terms["revision_question"] = key
	var scroll_before := advisor_scroll.scroll_vertical
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",scroll_before)

func _render_revision_questions() -> void:
	var answers := _revision_answers()
	if answers.is_empty():
		return
	var panel := _paper(advisor_details,Color("#263a49"),true)
	_display_heading(_label(panel,"대안 재검토"),16)
	for key: String in ["risk","gain"]:
		if not answers.has(key):
			continue
		var row: Dictionary = answers[key]
		var button := _button(panel,row["label"],_ask_revision_question.bind(key))
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if str(advisor_terms.get("revision_question",""))==key:
			var role: String = row["role"]
			_dialogue_bubble(panel,COUNCIL_OFFICES[role],OFFICE_ICONS[role],row["text"],"답변",_council_speaker(role))
	if playtest_session and (str(advisor_terms.get("revision_question",""))=="gain" or advisor_terms.has("compromise_from")):
		_reserve_exchange(panel)

func _council_followup(role: String, proposal: Dictionary, reply: Dictionary, baseline: Dictionary, projection: Dictionary) -> String:
	var officer: String = reply["role"]
	if officer=="finance" or officer=="administration":
		if not projection.is_empty():
			var reserve := BudgetPlan.reserve_comparison(baseline,projection)
			var followup := "지금 보이는 자금과 정산 뒤 잔액을 구분하십시오."
			if reserve.get("crosses_floor",false):
				followup = "집행하면 예비금이 %d백만 모자랍니다. 예비금이 우선이라면 보류하고, 급한 안건이면 그 부족분까지 감안해 결정하십시오." % -int(reserve["adopted_buffer"])
			elif int(reserve.get("adopted_buffer",0))<0:
				followup = "정산 뒤에도 예비금이 %d백만 모자랍니다. 다른 안건이나 교역 계획도 같이 검토하십시오." % -int(reserve["adopted_buffer"])
			return "“다음 정산 자금은 보류 시 %d백만, 집행 시 %d백만입니다. %s”" % [int(baseline["cash_due"]),int(projection["cash_due"]),followup]
		return "“당장 쓸 자금은 %d백만입니다. 이 안건의 외부 반응은 예산표로 확정할 수 없습니다.”" % int(campaign.economy.gold)
	if officer=="logistics" and role=="operations":
		return "“보류하면 %s의 석유와 함대의 이번 행동 기회를 남깁니다. 그 대신 %s에는 이 명령으로 함대가 도착하지 않습니다.”" % [_tonnes(campaign.naval.MOVE_OIL),_port_name(int(proposal["port"]))]
	if officer=="shipyard" and role=="logistics":
		return "“보급을 보류하면 부품 %s를 다른 보급이나 수리에 쓸 수 있습니다. 이 함대의 보급률은 지금의 %d%%로 남습니다.”" % [_tonnes(2),int(proposal["supply"])]
	if officer=="operations" and role=="shipyard" and proposal.get("action","")=="build":
		return "“발주안의 인도 예정은 %d턴입니다. 함정이 급하면 새 함정을 기다릴지, 이미 배치된 함정을 쓸지 먼저 정하십시오.”" % int(proposal["ready"])
	if role=="diplomacy" or role=="intelligence":
		return "“상대의 반응은 아직 알 수 없습니다. 이번 판단은 이미 확보한 정보에만 기대며, 명령을 내리기 전에는 아무것도 바뀌지 않습니다.”"
	if not projection.is_empty():
		return "“집행과 보류의 차이는 %s입니다. 이 계산은 지금 확인된 상황만 반영합니다.”" % _forecast_delta(baseline,projection)
	return "“판단 근거가 모자랍니다. 지금은 확인된 효과만 받아들이고 그 밖의 결과는 확정하지 맙시다.”"

func _ask_council_followup(officer: String) -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=1 or advisor_terms.is_empty():
		return
	if int(advisor_terms.get("turn",-1))!=campaign.turn or str(advisor_terms.get("side",""))!=campaign.side or _council_review_speaker(officer).is_empty():
		return
	var location := advisor_scroll.scroll_vertical
	var opening: bool = str(advisor_terms.get("followup_officer",""))!=officer
	advisor_terms["followup_officer"] = officer if opening else ""
	advisor_terms.erase("followup_reason")
	_refresh_first_turn()
	_focus_council_followup.call_deferred(officer,advisor_review_epoch,opening,location)

func _focus_council_followup(officer: String, epoch: int, opening: bool, location: int) -> void:
	for i in range(2):
		await get_tree().process_frame
	var active: String = str(advisor_terms.get("followup_officer",""))
	if not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=1 or advisor_review_epoch!=epoch or active!=(officer if opening else ""):
		return
	var key := "CouncilFollowupAnswer" if opening else "AskCouncil_"+officer
	var target := advisor_details.find_child(key,true,false) as Control
	if target==null or not target.is_visible_in_tree():
		advisor_scroll.scroll_vertical = location
		return
	var delta: float = target.get_global_rect().position.y-advisor_scroll.get_global_rect().position.y
	advisor_scroll.scroll_vertical = maxi(0,advisor_scroll.scroll_vertical+floori(delta)-8)

func _go_back_to_council_discussion() -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=2 or advisor_terms.is_empty() or advisor_terms.has("warning_move") or not advisor_has_debaters:
		return
	if int(advisor_terms.get("turn",-1))!=campaign.turn or str(advisor_terms.get("side",""))!=campaign.side:
		return
	advisor_scene_step = 1
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _council_repeat_terms() -> Dictionary:
	var instance: int = campaign.get_instance_id()
	if advisor_read_campaign!=instance or advisor_read_turn!=campaign.turn:
		advisor_read_agendas.clear()
		advisor_read_campaign = instance
		advisor_read_turn = campaign.turn
	if advisor_terms.is_empty() or advisor_terms.get("turn")!=campaign.turn or advisor_terms.get("side")!=campaign.side or advisor_terms.has("motion_origin") or advisor_terms.has("deferred_supply_note"):
		return {}
	var role: String = advisor_terms["role"]
	var plan: Dictionary = advisor_terms["proposal"]
	var speakers: Dictionary = {}
	for office: String in COUNCIL_OFFICES:
		var person: Dictionary = _council_speaker(office,plan if office==role else {})
		if not person.is_empty():
			speakers[office] = person.get("key",person.get("name",""))
	# Keep the shortcut local to this meeting and to the same offer and context.
	return {"side":campaign.side,"terms":[role,plan,advisor_terms.get("deferred_note",{})],
		"resources":campaign.economy.resources.duplicate(),"gold":campaign.economy.gold,
		"speakers":speakers,"cost":_advisor_points(role,plan),"effect":_review_consequence(role,plan),
		"alternatives":_motion_alternatives(plan) if role=="operations" else [],
		"budget":BudgetPlan.alternatives(campaign,role,plan)}

func _open_footer_council_decision() -> void:
	if not advisor_repeat_button.is_visible_in_tree():
		return
	_reopen_read_council_decision(advisor_repeat_expected,advisor_repeat_epoch)

func _on_council_window_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.keycode in [KEY_ENTER,KEY_KP_ENTER] or event.alt_pressed or event.ctrl_pressed or event.meta_pressed or event.shift_pressed:
		return
	if not advisor_dialog.visible or not advisor_details_open or advisor_terms.is_empty():
		return
	var focus := advisor_dialog.gui_get_focus_owner()
	# Text entry and other focused review controls keep native keyboard behavior.
	if focus is LineEdit or focus is TextEdit or focus is OptionButton:
		return
	if advisor_scene_step<2 and is_instance_valid(focus) and not focus in [advisor_execute_button,advisor_repeat_button,advisor_rehear_button]:
		return
	advisor_dialog.set_input_as_handled()
	if not event.pressed or event.echo or advisor_scene_step>=2:
		return
	if advisor_repeat_button.is_visible_in_tree() and focus!=advisor_rehear_button:
		_open_footer_council_decision()
	else:
		_proceed_advice_scene()

func _reopen_read_council_decision(expected: Dictionary, epoch: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=0 or advisor_terms.is_empty() or not advisor_has_debaters or advisor_review_epoch!=epoch:
		return
	if expected.is_empty() or expected not in advisor_read_agendas or _council_repeat_terms()!=expected:
		_refresh_first_turn()
		return
	advisor_scene_step = 2
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _render_advice() -> void:
	var role: String = advisor_terms["role"]
	var proposal: Dictionary = advisor_terms["proposal"]
	var speaker := _council_review_speaker(role,proposal)
	var direct: bool = bool(proposal.get("direct",false))
	var revised: bool = advisor_terms.has("motion_origin")
	var summary := _paper(advisor_details,Color("#1b3946"),true)
	var heading := _label(summary,_with_cp(_advisor_title(role,proposal).get_slice(" · ",0),_advisor_points(role,proposal)))
	heading.add_theme_font_size_override("font_size",16)
	heading.add_theme_color_override("font_color",Color("#fff0c4"))
	var baseline := BudgetPlan.forecast(campaign)
	var projection := BudgetPlan.alternatives(campaign,role,proposal)
	if not playtest_session and role=="operations":
		_render_council_departure_risk(summary,proposal)
	if advisor_scene_step==2:
		_render_council_outcome_summary(summary,role,proposal,baseline,projection)
	else:
		_label(summary,_review_consequence(role,proposal)).add_theme_color_override("font_color",Color("#ecf7f8"))
	if not playtest_session:
		var work := _button(summary,"관련 업무 화면 보기",_open_council_workspace.bind(role,proposal.duplicate(true)))
		work.name = "CouncilWorkContext"
		work.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if advisor_terms.has("compromise_from"):
		_label(summary,"절충안 검토 중 · 예비금 %d백만" % int(proposal["reserve"]))
	if revised:
		var origin: Dictionary = advisor_terms["motion_origin"]
		_label(summary,"비교할 원안: "+_advisor_title(origin["role"],origin["proposal"]).get_slice(" · ",0))
		_label(summary,"원안 "+_review_consequence(origin["role"],origin["proposal"]))
		if advisor_scene_step==2:
			var original_forecast := BudgetPlan.alternatives(campaign,str(origin["role"]),origin["proposal"])
			var compare := _paper(summary,Color("#263a49"),true)
			compare.name = "CouncilFinalMotionComparison"
			_display_heading(_label(compare,"결정 전 · 원안과 현재 대안"),15)
			_label(compare,"지휘력 · 원안 %d / 대안 %d" % [_advisor_points(origin["role"],origin["proposal"]),_advisor_points(role,proposal)])
			_label(compare,"대안의 다음 정산 · 원안 대비 "+_forecast_delta(original_forecast,projection) if not original_forecast.is_empty() and not projection.is_empty() else "다음 정산 수치는 두 안 모두 계산할 수 있을 때만 비교합니다.")
			_label(compare,"아직 집행하지 않았습니다.")
		_button(summary,"← 최초 이동안 토론으로",_restore_motion_origin)
		if advisor_terms["motion_author"]=="player":
			var note: String = advisor_terms["motion_note"]
			_dialogue_bubble(advisor_details,"지휘관","compass",_player_motion_voice(role,proposal),"내 발의",{})
			if not note.is_empty():
				_label(advisor_details,"발의 이유 · "+note)
		elif not speaker.is_empty():
			_council_reply(role,_advisor_voice(role,proposal),"대안",speaker)
	var voice := _advisor_voice(role,proposal)
	if role=="operations":
		if int(proposal.get("source_risk",0))>0:
			voice = "“도착 거점을 지원할 수 있지만, 출발지에는 다른 함대가 남지 않습니다.”"
		elif proposal.get("focus")=="transfer" and not proposal.get("directive",false):
			voice = "“이동은 정박지만 바꿉니다. 더 급한 임무가 있다면 지금 위치에 남겨두시죠.”"
		else:
			voice = "“도착 거점에 함대를 배치해 다음 명령을 준비하겠습니다.”"
	if playtest_session and not direct and not speaker.is_empty():
		var candor: String = strategy_trial.candor(speaker["key"])
		if not candor.is_empty():
			voice += " "+candor
	var replies: Array[Dictionary] = []
	for reply: Dictionary in _council_reactions(role,proposal,baseline,projection):
		if reply["role"] == role:
			continue
		var respondent := _council_review_speaker(reply["role"])
		if respondent.is_empty():
			continue
		var response := _council_recorded_reaction(reply,respondent)
		replies.append({"role":response["role"],"line":response["line"],"stance":response["stance"],"speaker":respondent})
	if playtest_session:
		for guest: Dictionary in strategy_trial.guest_opinions(campaign,role,proposal):
			var attendee := _council_speaker(guest["role"])
			if not attendee.is_empty():
				replies.append({"role":guest["role"],"line":guest["line"],"stance":guest["stance"],"speaker":attendee,"caption":"이 안건에만 참석"})
	var opening_script := _opening_debate_script() if not revised and not direct and not advisor_terms.has("warning_move") and not advisor_terms.has("deferred_note") else []
	if not opening_script.is_empty() and role not in _scenario_choice_roles(_scenario_council_brief().get("roles",[]),_staff_proposals()):
		opening_script = []
	if opening_script.is_empty() and not revised and not direct and not advisor_terms.has("warning_move") and not advisor_terms.has("deferred_note"):
		opening_script = _dynamic_council_debate(role,proposal,baseline,projection)
	advisor_has_debaters = not opening_script.is_empty() or revised or not replies.is_empty() or (role=="operations" and not _motion_alternatives(proposal).is_empty())
	if advisor_scene_step==0:
		if not playtest_session:
			_render_council_office_memory(role,speaker)
		var judgment := {} if direct or advisor_terms.get("motion_author","")=="player" else _council_personal_judgment(role,proposal,speaker,baseline,projection)
		_council_reply(role,str(judgment.get("line",voice)),str(judgment.get("stance","직접 지시" if direct else "제안")),speaker)
		_label(advisor_details,"다른 담당관의 판단을 듣고 결정합니다." if advisor_has_debaters else "추가 발언은 없습니다. 집행과 보류의 차이를 확인할 수 있습니다.")
		return
	if advisor_scene_step==1:
		var read_terms := _council_repeat_terms()
		if not read_terms.is_empty() and read_terms not in advisor_read_agendas:
			if advisor_read_agendas.size()>=24:
				advisor_read_agendas.pop_front()
			advisor_read_agendas.append(read_terms.duplicate(true))
		if not opening_script.is_empty():
			_render_opening_debate(role,proposal,baseline,projection,opening_script)
		for reply: Dictionary in replies:
			var officer: String = reply["role"]
			var position := _council_reply(officer,reply["line"],reply["stance"],reply["speaker"],reply.get("caption",""))
			position.name = "CouncilResponse_"+officer
			var active: bool = advisor_terms.get("followup_officer","")==officer
			var question := _button(position,"추가 답변 접기" if active else str(reply["speaker"]["name"])+"에게 근거 다시 묻기",_ask_council_followup.bind(officer))
			question.name = "AskCouncil_"+officer
			question.custom_minimum_size.y = 44
			question.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			if active:
				if not advisor_terms.has("followup_reason"):
					advisor_terms["followup_reason"] = _council_followup(role,proposal,reply,baseline,projection)
				var answer := _council_reply(officer,str(advisor_terms["followup_reason"]),"지휘관의 질문에 답변",reply["speaker"])
				answer.name = "CouncilFollowupAnswer"
		if role=="operations" and not revised:
			_render_motion_choices(proposal)
		if revised:
			_render_revision_questions()
			_label(advisor_details,"이 안을 택하면 최초 이동안은 자동 집행되지 않습니다. 원안으로 돌아가거나 이 대안을 결정할 수 있습니다.")
		_label(advisor_details,"찬반은 조언입니다. 최종 결정은 지휘관이 내립니다.")
		return
	var stakes := _paper(advisor_details,Color("#263a49"),true)
	var decision_title := _council_choice_title(role,proposal)
	if not decision_title.is_empty():
		_display_heading(_label(stakes,decision_title),16)
	if advisor_terms.has("opening_debate_previous"):
		_label(stakes,"토론에서 바꾼 안 · 이전에 검토한 %s 안은 집행하지 않습니다." % str(advisor_terms["opening_debate_previous"]))
	if advisor_terms.has("warning_move"):
		_label(stakes,_warning_move_origin_line(advisor_terms["warning_move"]))
		_label(stakes,"재배치는 방어를 보장하지 않습니다. 확인하기 전에는 자원과 함대 행동을 쓰지 않습니다.")
	if advisor_has_debaters and not advisor_terms.has("warning_move"):
		var back := _button(stakes,"← 토론 다시 듣기",_go_back_to_council_discussion)
		back.name = "CouncilReturnToDebate"
		for reply: Dictionary in replies:
			if advisor_terms.get("followup_officer","")==reply["role"] and advisor_terms.has("followup_reason"):
				_label(stakes,"추가로 들은 근거 · "+str(reply["speaker"]["name"]))
				var reason := _label(stakes,str(advisor_terms["followup_reason"]))
				reason.name = "CouncilDecisionHeardReason"
	var objections: PackedStringArray = []
	for reply: Dictionary in replies:
		if reply["stance"] in ["반대","신중","만류","조건부"]:
			objections.append(str(reply["speaker"]["name"]))
	if advisor_terms.get("motion_origin",{}).has("deferred_note"):
		_label(stakes,"대안을 실제로 집행하면 지난달 보류 안건은 닫힙니다.")
	if advisor_terms.has("deferred_supply_note"):
		_label(stakes,"이동은 별도로 결정하며 보류 안건은 이번 회의에 남습니다.")
	if not objections.is_empty():
		_label(stakes,"토론에서 이견을 낸 참모: "+", ".join(objections))
	if role=="finance" and proposal.has("reserve") and (playtest_session or _can_normal_reserve_pledge(proposal)):
		_render_reserve_pledge_option(stakes,int(proposal["reserve"]))
	if role=="diplomacy" and playtest_session:
		_label(stakes,"집행을 선택하면 상부에 먼저 보고합니다. 재가 전에는 명령을 실행하지 않습니다.")
	if role=="operations":
		if playtest_session:
			_label(stakes,strategy_trial.compatibility(campaign,int(proposal["fleet"])))
		if not advisor_terms.has("warning_move") and not proposal.get("directive",false) and _deferred_council_note().is_empty():
			_label(stakes,"목록으로 돌아가면 안건을 등록하지 않습니다. 다시 논의하려면 아래에서 다음 회의에 등록하세요.")
			var schedule := _button(stakes,"다음 회의에 등록",_defer_current_movement)
			schedule.name = "RegisterDeferredCouncilMove"
			schedule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _render_council_office_memory(role: String, speaker: Dictionary) -> void:
	var records: Array[Dictionary] = campaign.previous_office_dispatches(role)
	var person := str(speaker.get("key",""))
	var performance: Dictionary = campaign.council_advice_record(person,role) if not person.is_empty() else {}
	var has_performance := not str(performance.get("last","")).is_empty()
	if records.is_empty() and not has_performance:
		return
	var panel := _paper(advisor_details,Color("#263a49"),true)
	panel.name = "CouncilOfficeMemory"
	if has_performance:
		var result_label: String = {"met":"목표 달성","partial":"부분 이행","missed":"목표 미달"}.get(performance["last"],"미확인")
		var trust := _label(panel,"현임 참모 누적 성과 · %s / 최근 %s" % [_adviser_trust_label(int(performance["score"])),result_label])
		trust.name = "CouncilOfficeTrust"
	if records.is_empty():
		_label(panel,"상세 기록 보존 기간은 지났지만 검증된 성과 신뢰는 유지됩니다.")
		return
	var entry: Dictionary = records[0]
	var date := CampaignState.date_for_turn(campaign.year,campaign.start_month,int(entry["turn"]))
	_display_heading(_label(panel,"%d년 %02d월 결정의 후속 보고" % date),UI_DETAIL_SIZE)
	var line := "지난번 이 부서에서 집행한 안건은 %s입니다. 당시 실제 결과는 %s입니다." % [entry["title"],_council_dispatch_effect(entry)]
	var advice: Dictionary = entry.get("review",{}).get("advice",{})
	if advice.get("kind")=="oil" and advice.has("actual"):
		line += " 월말 입고 %s / 계약 %s." % [_tonnes(int(advice["actual"])),_tonnes(int(advice["quantity"]))]
	if advice.get("kind","") in ["treaty","extend"] and advice.has("outcome"):
		line += " 월말 확인: %s." % ("합의 유지" if advice["outcome"]=="met" else "합의 미유지")
	if advice.get("kind","")=="investment":
		_render_civil_receipt(panel,entry,true)
	var author_key := str(advice.get("person",""))
	if not author_key.is_empty() and author_key!=str(speaker.get("key","")):
		var author: Dictionary = campaign.government.person_entry(author_key,campaign.side,date[0])
		line += " 당시 건의: %s. 현임 참모 성과에는 포함되지 않습니다." % author.get("name",author_key)
	if not speaker.is_empty():
		_dialogue_bubble(panel,COUNCIL_OFFICES[role],OFFICE_ICONS[role],line,"이전 집행 보고",speaker)
	else:
		_label(panel,line)
	var actual: Dictionary = campaign.council_dispatch_settlement(int(entry["turn"]))
	if not actual.is_empty():
		_label(panel,"그 달 전체 정산 후 자금 %d백만 · 현재 자금 %d백만. 이번 판단은 현재 상황을 기준으로 합니다." % [actual["after"]["gold"],campaign.economy.gold])
	if records.size()>1:
		var history := _label(panel,"이전 같은 부서 집행 · 최근 %d건" % mini(2,records.size()-1))
		history.name = "CouncilOfficePreviousResults"
		for i in range(1,mini(3,records.size())):
			var earlier: Dictionary = records[i]
			var when := CampaignState.date_for_turn(campaign.year,campaign.start_month,int(earlier["turn"]))
			var earlier_advice: Dictionary = earlier.get("review",{}).get("advice",{})
			var outcome: String = {"met":" · 목표 달성","partial":" · 부분 이행","missed":" · 목표 미달","untracked":" · 결과 미확인"}.get(earlier_advice.get("outcome",""),"")
			var author := str(earlier_advice.get("person",""))
			var applicant: Dictionary = campaign.government.person_entry(author,campaign.side,when[0]) if not author.is_empty() else {}
			var attribution := " · 건의: "+str(applicant.get("name",author)) if not author.is_empty() else ""
			_label(panel,"%d년 %02d월 · %s / %s%s%s" % [when[0],when[1],earlier["title"],_council_dispatch_effect(earlier),outcome,attribution])
		if records.size()>3:
			_label(panel,"나머지 %d건은 회의 집행 기록에서 확인할 수 있습니다." % (records.size()-3))

func _render_council_departure_risk(parent: VBoxContainer, proposal: Dictionary) -> void:
	var origin: int = int(proposal.get("origin",-1))
	var moving: int = int(proposal.get("fleet",-1))
	if origin<0 or origin>=campaign.ports.size() or moving<0:
		return
	var stationed := 0
	for fleet: Dictionary in campaign.naval.fleets:
		if int(fleet["port"])==origin and _advisor_base_fleet_ok(fleet):
			stationed += 1
	var remaining := maxi(0,stationed-1)
	var enemies := _advisor_port_exposure(origin,{})
	var fort: int = int(campaign.ports[origin].get("fort",0))
	var exposed: bool = remaining==0 and enemies>0 and fort==0
	var card := _paper(parent,Color("#573b36") if exposed else Color("#253e46"),true)
	card.name = "CouncilDepartureRisk"
	var heading := "출항 전 주의 · "+_port_name(origin) if exposed else "출항 전 · "+_port_name(origin)
	_display_heading(_label(card,heading),UI_DETAIL_SIZE)
	var text := "집행하면 전투 가능 아군 함대 %d개 → %d개 · 요새 %d단계" % [stationed,remaining,fort]
	_label(card,text).name = "CouncilDepartureFleetCount"
	var explanation := "함대와 요새 없이 인접 교전국 항구 %d곳에 노출됩니다. 점령이 확정되는 것은 아닙니다." % enemies if exposed else ("인접 교전국 항구 %d곳. 현재 보이는 방어 상태로, 다음 턴 결과는 확정할 수 없습니다." % enemies if enemies>0 else "현재 인접 항로에 교전국 항구가 없습니다.")
	_label(card,explanation).name = "CouncilDepartureExposureReason"

func _council_goal_link(role: String, p: Dictionary) -> String:
	var targets: Dictionary = campaign.victory.targets
	match role:
		"operations": return "승리 조건 · 이동만으로 보유 항구나 해역 확보가 늘지 않습니다."
		"administration":
			var named := PackedStringArray()
			if int(targets.get("commerce",0))>0 and int(p.get("port",-1))==int(campaign.goal.get("home",-2)):
				named.append("본토 상업")
			if int(targets.get("program",0))>0:
				named.append("국가 발전 과제")
			if int(targets.get("gold",0))>0:
				named.append("보유 자금(지출)")
			if not named.is_empty():
				return "승리 조건 관련 · "+" / ".join(named)+" · 실제 변화는 집행 뒤 확인"
		"diplomacy":
			if p.get("action")=="treaty" and int(targets.get("program",0))>0:
				return "승리 조건 관련 · 실제 유효한 통상협정은 국가 발전 과제에 반영될 수 있습니다."
			if bool(targets.get("neutral",false)):
				return "승리 조건 관련 · 비교전 상태는 휴전·협상 명칭이 아니라 실제 교전 여부로 판단합니다."
		"shipyard":
			return "승리 조건 · 발주나 수리 자체는 항구 확보가 아닙니다. 지출과 전력 준비를 구분합니다."
	return "승리 조건 · 즉시 충족을 보장하지 않습니다. 집행 뒤 실제 변화만 기록합니다."

func _council_goal_changes(before: Array, after: Array) -> Array[Dictionary]:
	var changes: Array[Dictionary] = []
	for row: Dictionary in after:
		for previous: Dictionary in before:
			if previous["name"]!=row["name"] or previous["target"]!=row["target"] or previous["actual"]==row["actual"]:
				continue
			changes.append({"name":row["name"],"before":int(previous["actual"]),"after":int(row["actual"]),"target":int(row["target"])})
			break
	return changes

func _focused_goal_row(name:String,rows:Array) -> Dictionary:
	for row:Dictionary in rows:
		if row["name"]==name:return {"name":name,"actual":int(row["actual"]),"target":int(row["target"])}
	return {}

func _open_national_goal_role(role:String,focus:String,scope:String) -> void:
	if playtest_session or scope!=_national_story_scope() or not advisor_terms.is_empty() or not _action_allowed():return
	var proposals:=_staff_proposals()
	var story:=_national_story_context(proposals)
	if story.get("focus")!=focus or not role in story.get("roles",[]):return
	var selected:=_focused_goal_row(focus,campaign.victory.council_progress(campaign)["rows"])
	if selected.is_empty() or focus=="경과 턴":return
	_open_advisor_role(role,{},false,{},selected)

func _focused_goal_line(focus:Dictionary) -> String:
	return "%s · %d → %d / 목표 %d%s" % [focus["name"],focus["before"],focus["after"],focus["target"]," · 즉시 변화 없음" if focus["before"]==focus["after"] else ""]

func _render_dispatch_goal_changes(parent: VBoxContainer, entry: Dictionary) -> void:
	var receipt: Dictionary = entry.get("review",{})
	var focused:=campaign.council_focused_goal_receipt(entry)
	if not focused.is_empty():_label(parent,"선택 목표 · 실제 "+_focused_goal_line(focused)).name="CouncilFocusedGoalReceipt"
	if not receipt.has("goals"):
		if bool(receipt.get("goal_checked",false)) and focused.is_empty():
			_label(parent,"승리 조건 · 이 명령 직후 수치 변화 없음")
		return
	for row: Dictionary in receipt["goals"]:
		if not focused.is_empty() and row["name"]==focused["name"]:continue
		var before := int(row["before"])
		var after := int(row["after"])
		var target := int(row["target"])
		var mark := " · 충족" if after>=target and before<target else (" · 다시 미충족" if after<target and before>=target else "")
		var unit: String = {"자국 항구":"곳","해역 확보":"곳","본토 상업":"단계","보유 자금":"백만","국가 발전 과제":"개"}.get(row["name"],"")
		var line := "%s · %d → %d%s / 목표 %d%s%s" % [_goal_measure_label(row["name"]),before,after,unit,target,unit,mark]
		_label(parent,"승리 조건 · 실제 "+line).name = "CouncilGoalReceipt_"+str(row["name"])

func _render_council_outcome_summary(parent: VBoxContainer, role: String, proposal: Dictionary, baseline: Dictionary, projection: Dictionary) -> void:
	parent.name = "CouncilOutcomeSummary"
	_display_heading(_label(parent,"지금 실행하면"),UI_DETAIL_SIZE)
	var immediate := _review_consequence(role,proposal)
	var hold := "이 안건의 비용을 쓰지 않고 현재 상태를 유지합니다."
	match role:
		"operations":
			immediate += " · 항구 소유권은 바뀌지 않습니다."
			hold = "석유와 함대 행동을 아끼고 현재 항구에 남습니다."
		"logistics":
			hold = "부품을 아끼지만 이 명령으로 보급이 오르지 않습니다."
		"shipyard":
			hold = "자금을 아끼지만 이 수리·건조는 시작하지 않습니다."
		"intelligence":
			if proposal.get("action")=="recon":
				immediate = "자금 %d백만 사용 · 상대 함대 수를 확인해 작전 기록에 남깁니다." % int(proposal["cost"])
				hold = "이번 턴 정보작전 기회와 자금을 남기지만, 새 정보는 얻지 못합니다."
		"diplomacy":
			immediate = "승인·성공 시: "+immediate if playtest_session else "성공 시: "+immediate
	_label(parent,immediate).name = "CouncilOutcomeImmediate"
	if not playtest_session:
		var selected:Dictionary=advisor_terms.get("goal_focus",{})
		if not selected.is_empty():_label(parent,"검토 목표 · %s 현재 %d / 목표 %d · 결과는 집행 뒤 확인" % [selected["name"],selected["actual"],selected["target"]]).name="CouncilFocusedGoalReview"
		var focus: String = str(advisor_terms.get("scenario_focus",""))
		if not focus.is_empty():
			_label(parent,"이번 시나리오 쟁점 · "+focus)
		_label(parent,_council_goal_link(role,proposal)).name = "CouncilGoalDecisionLink"
	_display_heading(_label(parent,"보류하면"),UI_DETAIL_SIZE)
	_label(parent,hold).name = "CouncilOutcomeHold"
	if not playtest_session and role=="operations" and not advisor_terms.has("warning_move") and not advisor_terms.has("motion_origin"):
		var offers := _motion_alternatives(proposal)
		if not offers.is_empty():
			var compare := _paper(parent,Color("#214552"),true)
			compare.name = "CouncilDepartureAlternatives"
			_display_heading(_label(compare,"출항 대신 할 수 있는 일"),UI_DETAIL_SIZE)
			for offer: Dictionary in offers:
				_label(compare,str(offer["label"])+" · "+_review_consequence(str(offer["role"]),offer["proposal"]))
			var review := _button(compare,"대안 비교로 돌아가기",_go_back_to_council_discussion)
			review.name = "CouncilDepartureReviewAlternatives"
			review.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_display_heading(_label(parent,"월말 예상 · 보류 → 집행"),UI_DETAIL_SIZE)
	if not playtest_session and role=="diplomacy" and proposal.get("action")=="treaty":
		var preview:=_paper(parent,Color("#30504f"),true)
		preview.name="CouncilTreatyAlternatives"
		for line:String in _treaty_preview_lines(str(proposal.get("target",""))):_label(preview,line)
		return
	if not projection.is_empty():
		var base_stock: Dictionary = baseline["resources"]
		var planned: Dictionary = projection["resources"]
		var paired := _label(parent,"자금 %d → %d백만 · 석유 %s → %s · 부품 %s → %s" % [
			baseline["cash_due"],projection["cash_due"],_tonnes(base_stock["oil"]),_tonnes(planned["oil"]),_tonnes(base_stock["parts"]),_tonnes(planned["parts"])])
		paired.name = "CouncilDecisionBalances"
		var reserve := BudgetPlan.reserve_comparison(baseline,projection)
		if role=="finance" and not reserve.is_empty():
			var reserve_label := _label(parent,"월말 참모 권고 예비 기준 %d → %d백만" % [baseline["reserve"],projection["reserve"]])
			reserve_label.name = "CouncilDecisionReserveTarget"
			var bterms: Dictionary = baseline.get("reserve_terms",{})
			var pterms: Dictionary = projection.get("reserve_terms",{})
			if not bterms.is_empty() and not pterms.is_empty():
				_label(parent,"설정 예비금 %d → %d백만 · 유지비 비축 추가 %d → %d백만" % [bterms["configured"],pterms["configured"],bterms["upkeep_buffer"],pterms["upkeep_buffer"]]).name="CouncilDecisionReserveComponents"
				_label(parent,"실제 교역 하한 %d → %d백만 · 참모 권고 보정 %d → %d백만" % [bterms["trade_floor"],pterms["trade_floor"],bterms["advisory_extra"],pterms["advisory_extra"]]).name="CouncilDecisionReserveFloor"

			var held_buffer := int(reserve["held_buffer"])
			var adopted_buffer := int(reserve["adopted_buffer"])
			var held_text := "%d백만" % held_buffer if held_buffer>=0 else "%d백만 부족" % -held_buffer
			var adopted_text := "%d백만" % adopted_buffer if adopted_buffer>=0 else "%d백만 부족" % -adopted_buffer
			var available := _label(parent,"예비금 제외 가용 여유 %s → %s (차이 %+d백만)" % [held_text,adopted_text,adopted_buffer-held_buffer])
			available.name = "CouncilDecisionReserveComparison"
			_label(parent,"예비금은 교역과 월말 재정 판단 기준입니다. 실제 자금 차감이나 지출 금지가 아닙니다.")
		if role=="administration" and proposal.has("port"):
			var commercial := _commerce_return_text(int(proposal["port"]))
			if not commercial.is_empty(): _label(parent,commercial).name="CouncilCommercePayback"
		_label(parent,"차이: "+_forecast_delta(baseline,projection)+" · 다른 명령과 사건은 포함하지 않습니다.")
	else:
		_label(parent,"이 안건의 월말 효과는 예측할 수 없습니다.").name = "CouncilOutcomeUncertain"

func _can_normal_reserve_pledge(proposal: Dictionary) -> bool:
	return int(proposal.get("reserve",0))>0 and advisor_terms.get("motion_author","finance")=="finance" and not _council_speaker("finance",proposal).is_empty()

func _toggle_reserve_pledge() -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_scene_step!=2 or advisor_terms.get("role","")!="finance":
		return
	var proposal: Dictionary = advisor_terms["proposal"]
	var target := int(proposal.get("reserve",0))
	if int(advisor_terms["turn"])!=campaign.turn or not _can_offer_reserve_pledge(target) or (not playtest_session and not _can_normal_reserve_pledge(proposal)):
		return
	var location := advisor_scroll.scroll_vertical
	advisor_terms["reserve_pledge"] = not bool(advisor_terms.get("reserve_pledge",false))
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",location)

func _can_offer_reserve_pledge(target: int) -> bool:
	return council_choices.can_pledge_reserve(campaign.turn,target) if playtest_session else target>0 and not campaign.has_council_reserve_commitment()

func _render_reserve_pledge_option(panel: Control, target: int) -> void:
	if not _can_offer_reserve_pledge(target):
		if target>0:
			_label(panel,"다음 회의에 보고할 예비금 약속이 이미 있습니다.")
		return
	_display_heading(_label(panel,"다음 회의에 보고할 약속"),16)
	_label(panel,"다음 달 정산 직후, 교역 예비금 설정과 실제 남은 자금이 각각 %d백만 이상인지 확인합니다." % target)
	var armed := bool(advisor_terms.get("reserve_pledge",false))
	var option := _button(panel,"약속 예정 · 취소" if armed else "다음 달 예비금 %d백만을 약속" % target,_toggle_reserve_pledge)
	option.name = "CouncilReservePledge"
	option.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(panel,"약속 예정 · 명령을 실제 집행해야 등록됩니다." if armed else ("선택 사항입니다. 약속을 하거나 보류해도 즉시 신임은 바뀌지 않습니다." if playtest_session else "약속을 집행하면 월말 결과가 건의한 참모의 신임과 다음 의견에 반영됩니다. 추가 비용은 없습니다."))

func _render_reserve_pledge_report() -> void:
	var pending: Dictionary = council_choices.reserve_pledge
	var report: Dictionary = council_choices.reserve_review
	if pending.is_empty() and (report.is_empty() or int(report["reviewed"])!=campaign.turn):
		return
	var card := _paper(advisor_details,Color("#293d46"),true)
	_display_heading(_label(card,"회의 약속과 이행 보고"),16)
	if not report.is_empty() and int(report["reviewed"])==campaign.turn:
		var target: int = int(report["target"])
		var flags: Array[String] = []
		if not report["kept_policy"]:
			flags.append("예비금 설정이 약속보다 낮음")
		if not report["has_cash"]:
			flags.append("정산 뒤 자금이 약속보다 부족")
		var staff := _council_speaker("finance")
		var line := "지난달 약속 %d백만 · 예비금 설정 %d백만 · 정산 뒤 자금 %d백만" % [target,int(report["reserve"]),int(report["cash"])]
		var conclusion := "이행" if flags.is_empty() else "미이행"
		if not staff.is_empty():
			_dialogue_bubble(card,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],line,conclusion,staff)
		else:
			_label(card,conclusion+" · "+line)
		if not flags.is_empty():
			_label(card," · ".join(flags))
		_label(card,"실제 월말 결과입니다. 다른 명령·수입·정산 영향도 포함됩니다.")
	if not pending.is_empty():
		_label(card,"보고 예정 · %d턴 정산 뒤 예비금 설정과 실제 자금 %d백만 이상 확인" % [int(pending["due"]),int(pending["target"])])

func _council_choice_key(role: String, proposal: Dictionary) -> String:
	return JSON.stringify([role,proposal.get("action",""),proposal.get("fleet",-1),proposal.get("port",-1),proposal.get("ship",""),proposal.get("target",""),proposal.get("route",{}).get("partner","")])

func _council_choice_title(role: String, proposal: Dictionary) -> String:
	if role=="finance" and proposal.has("reserve"):
		return "교역 예비금 %d백만" % int(proposal["reserve"])
	return _advisor_title(role,proposal).get_slice(" · ",0)

func _council_choice_resources() -> Dictionary:
	return {"cash":int(campaign.economy.gold),"oil":int(campaign.economy.resources["oil"]),"parts":int(campaign.economy.resources["parts"]),"steel":int(campaign.economy.resources["steel"]),"cp":strategy_trial.remaining()}

func _render_choice_summary() -> void:
	if council_choices.previous.is_empty() and council_choices.current.is_empty():
		return
	var card := _paper(advisor_details,Color("#263a49"),true)
	_display_heading(_label(card,"최근 회의 결정"),16)
	for i in range(2):
		var group: Array = council_choices.previous if i==0 else council_choices.current
		if group.is_empty():
			continue
		_label(card,"지난달 결정" if i==0 else "이번 달 결정")
		for row: Dictionary in group:
			_label(card,("집행" if row["executed"] else "보류")+" · "+str(row["title"]))
			if row["executed"]:
				var d: Dictionary = row["actual"]
				_label(card,"직후 변화: 자금 %+d백만 · 석유 %s · 부품 %s · 철강 %s · 지휘력 %+d" % [d["cash"],_tonnes(d["oil"],true),_tonnes(d["parts"],true),_tonnes(d["steel"],true),d["cp"]])
			else:
				_label(card,"미집행 · 당시 예상: "+str(row["expected"]))
	_label(card,"위 기록은 해당 안건 직후만 비교합니다. 월말 정산에는 교역·생산·다른 명령도 함께 반영됩니다.")

func _dispatch_metric(role: String, p: Dictionary) -> int:
	match role:
		"administration": return int(campaign.ports[int(p["port"])]["commerce"])
		"operations","logistics": return int(campaign.naval.find_fleet(int(p["fleet"]))["supply"])
		"shipyard":
			if p["action"]=="repair":
				return int(campaign.naval.ships[p["ship"]]["hp"])
		"finance": return int(campaign.trade.cash_reserve)
	return 0

func _dispatch_result(role: String, p: Dictionary, before: int) -> String:
	match role:
		"operations","logistics":
			var fleet: Dictionary = campaign.naval.find_fleet(int(p["fleet"]))
			return "%s 정박 · 보급 %d%% → %d%%" % [_port_name(int(fleet["port"])),before,int(fleet["supply"])]
		"administration": return "상업 %d → %d단계" % [before,_dispatch_metric(role,p)]
		"diplomacy":
			return "통상협정 체결" if p["action"]=="treaty" else "휴전 기한 갱신"
		"intelligence": return "정찰 결과를 작전 기록에 등록"
		"shipyard":
			if p["action"]=="repair":
				return "내구도 %d → %d" % [before,_dispatch_metric(role,p)]
			for order: Dictionary in campaign.naval.construction:
				if order["key"]==p["ship"]:
					return "건조 발주 · %d턴 완공 예정" % int(order["ready"])
		"finance":
			if p.get("action","")=="oil_route":
				return "석유 수입 계약 개설 · 입고량은 월말 정산에서 확인"
			return "교역 예비금 %d → %d백만" % [before,_dispatch_metric(role,p)]
	return ""

func _toggle_council_dispatch() -> void:
	var position := advisor_scroll.scroll_vertical
	council_dispatch_expanded = not council_dispatch_expanded
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",position)

func _council_dispatch_effect(entry: Dictionary) -> String:
	var change: PackedStringArray = []
	var delta: Dictionary = entry["delta"]
	if delta.has("gold"):
		change.append("자금 %+d백만" % int(delta["gold"]))
	for key: String in ["steel","food","oil","parts"]:
		if delta.has(key):
			change.append(RES[key]+" "+_tonnes(int(delta[key]),true))
	var effect: String = entry["result"]
	if not change.is_empty():
		effect += (" · " if not effect.is_empty() else "")+" · ".join(change)
	return effect if not effect.is_empty() else "집행 완료 · 자원 변화 없음"

func _render_dispatch_comparison(parent: VBoxContainer, entry: Dictionary, settled: bool) -> void:
	var receipt: Dictionary = entry.get("review",{})
	if receipt.is_empty():
		_label(parent,_council_dispatch_effect(entry))
		return
	_label(parent,"결정 전 예상 · "+str(receipt["expected"]))
	_label(parent,"집행 직후 실제 · "+_council_dispatch_effect(entry))
	_render_dispatch_goal_changes(parent,entry)
	var reserve_advice: Dictionary = receipt.get("advice",{})
	if reserve_advice.get("pledged",false):
		var target := int(reserve_advice["target"])
		if settled and reserve_advice.has("settled_cash") and reserve_advice.has("settled_reserve"):
			var status := "이행" if reserve_advice.get("outcome")=="met" else "미이행"
			_label(parent,"예비금 약속 %s · 목표 %d / 설정 %d / 남은 자금 %d백만" % [status,target,int(reserve_advice["settled_reserve"]),int(reserve_advice["settled_cash"])])
		else:
			_label(parent,"예비금 약속 등록 · 월말 설정과 남은 자금 각각 %d백만 이상" % target)
	_render_civil_receipt(parent,entry,settled)
	if not settled:
		return
	var actual: Dictionary = campaign.council_dispatch_settlement(int(entry["turn"]))
	var focused_month:=campaign.council_focused_goal_followup(entry)
	if not focused_month.is_empty():
		_label(parent,"선택 목표 월말 실제 · %s %d → %d / 목표 %d · 다른 명령·타국 변동·정산 포함" % [focused_month["name"],focused_month["immediate"],focused_month["monthly"],focused_month["target"]]).name="CouncilFocusedGoalMonthly"
	elif not receipt.get("goal_focus",{}).is_empty():_label(parent,"선택 목표 월말 비교 · 확인 가능한 동일 목표 기록 없음")
	if actual.is_empty():
		return
	if receipt.has("economic_policy"):
		_render_policy_month_result(parent,actual)
	if receipt.has("projected_gold") and actual.get("after",{}).has("gold"):
		var forecast := int(receipt["projected_gold"])
		var observed := int(actual["after"]["gold"])
		_label(parent,"월말 자금 · 당시 예상 %d / 실제 %d백만 (차이 %+d백만)" % [forecast,observed,observed-forecast])
	var amounts := PackedStringArray()
	for key: String in ["steel","food","oil","parts"]:
		if receipt.has("projected_"+key) and actual.get("after",{}).has(key):
			var expected := int(receipt["projected_"+key])
			var obtained := int(actual["after"][key])
			amounts.append("%s %s → %s (차이 %s)" % [RES[key],_tonnes(expected),_tonnes(obtained),_tonnes(obtained-expected,true)])
	if not amounts.is_empty():
		var rows := _label(parent,"월말 물자 예상 → 실제\n"+"\n".join(amounts))
		rows.name = "CouncilSettledMaterials"
	if receipt.has("projected_gold") or not amounts.is_empty():
		_label(parent,"당시 예상은 추가 명령이 없다는 가정입니다. 차이는 다른 명령·교역·정산도 포함합니다.")
	var related := [int(receipt.get("port",-1)),int(receipt.get("origin",-1))]
	var report: Dictionary = campaign.port_month_review(actual)
	for event: Dictionary in report.get("events",[]):
		var id := int(event["port"])
		if id in related:
			_label(parent,"월말 별도 사건 · %s 소유권 %s → %s (이 안건의 효과로 단정할 수 없음)" % [_port_name(id),_nation_name(str(event["from"])),_nation_name(str(event["to"]))])

func _render_civil_receipt(parent: VBoxContainer, entry: Dictionary, settled: bool) -> void:
	var evidence: Dictionary = entry.get("review",{}).get("advice",{})
	if evidence.get("kind","")!="investment":
		return
	var date := CampaignState.date_for_turn(campaign.year,campaign.start_month,int(entry["turn"]))
	var person := str(evidence.get("person",""))
	var finance := str(evidence.get("finance",""))
	var author: Dictionary = campaign.government.person_entry(person,campaign.side,int(date[0]),int(date[1])) if not person.is_empty() else {}
	var consultant: Dictionary = campaign.government.person_entry(finance,campaign.side,int(date[0]),int(date[1])) if not finance.is_empty() else {}
	_label(parent,"당시 책임자: %s / 재정 검토: %s" % [author.get("name",person if not person.is_empty() else "미임명"),consultant.get("name",finance if not finance.is_empty() else "미임명")])
	if not settled or not evidence.has("outcome"):
		_label(parent,"월말까지 개발·복구 목표 유지 여부를 확인합니다.")
		return
	var result: String = {"met":"목표 유지","partial":"일부 유지","missed":"목표 미달"}.get(evidence["outcome"],"미확인")
	var unit := "%" if evidence["investment"]=="repair" else "단계"
	_label(parent,"투자 월말 %s · 시작 %d%s / 목표 %d%s / 실제 %d%s%s" % [result,evidence["was"],unit,evidence["target"],unit,evidence["actual"],unit," · 자국 소유권 상실" if not evidence["retained"] else ""]).name = "CouncilCivilActualOutcome"
	_label(parent,"다른 사건의 영향도 포함된 월말 상태입니다. 성과는 당시 책임자에게만 귀속합니다.")

func _render_current_council_dispatch(parent: VBoxContainer) -> void:
	var records: Array = campaign.council_dispatches.filter(func(row):return int(row["turn"]) == campaign.turn)
	if records.is_empty():
		return
	var panel := _paper(parent,Color("#263a49"),true)
	panel.name = "CurrentCouncilDispatch"
	_display_heading(_label(panel,"이번 달 집행 안건 · 총 %d건" % records.size()),16)
	_label(panel,"실제 집행 직후 변화입니다. 아래 월말 예상은 이 결과가 반영된 현재 상태에서 시작합니다.")
	var visible_count := records.size() if council_current_dispatch_expanded else mini(3,records.size())
	for offset: int in range(visible_count):
		var entry: Dictionary = records[records.size()-1-offset]
		var title := _label(panel,str(entry["title"]))
		title.name = "CurrentCouncilResult_%d" % offset
		_display_heading(title,UI_DETAIL_SIZE)
		_render_dispatch_comparison(panel,entry,false)
	if records.size()>3:
		var toggle := _button(panel,"최근 3건만 보기" if council_current_dispatch_expanded else "이번 달 집행 기록 %d건 모두 보기" % records.size(),_toggle_current_council_dispatch)
		toggle.name="CurrentCouncilDispatchToggle"
		toggle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		toggle.custom_minimum_size.y=44

func _toggle_current_council_dispatch() -> void:
	var position := advisor_scroll.scroll_vertical
	council_current_dispatch_expanded = not council_current_dispatch_expanded
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",position)

func _toggle_council_history() -> void:
	var position := advisor_scroll.scroll_vertical
	council_history_open = not council_history_open
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",position)

func _render_older_council_history(parent: VBoxContainer) -> void:
	var records: Array = campaign.council_dispatches.filter(func(row): return int(row["turn"])<campaign.turn-1)
	if records.is_empty():
		return
	var toggle := _button(parent,"이전 회의 기록 "+("접기" if council_history_open else "보기 · %d건" % records.size()),_toggle_council_history)
	toggle.name = "CouncilOlderHistoryToggle"
	toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not council_history_open:
		return
	var panel := _paper(parent,Color("#263a49"),true)
	panel.name = "CouncilOlderHistory"
	for i in range(records.size()-1,-1,-1):
		var entry: Dictionary = records[i]
		var date := CampaignState.date_for_turn(campaign.year,campaign.start_month,int(entry["turn"]))
		_display_heading(_label(panel,"%d년 %02d월 · %s" % [date[0],date[1],entry["title"]]),UI_DETAIL_SIZE)
		_render_dispatch_comparison(panel,entry,true)

func _render_last_council_dispatch(include_port_results: bool = true) -> void:
	if campaign.turn<=1:
		return
	var records: Array = campaign.last_council_dispatches()
	var panel := _paper(advisor_details,Color("#263a49"),true)
	panel.name = "CouncilLastDispatch"
	var date: Array = CampaignState.date_for_turn(campaign.year,campaign.start_month,campaign.turn-1)
	_display_heading(_label(panel,"%d년 %02d월 · 지난 회의 집행 보고" % date),16)
	_render_council_settlement(panel)
	if records.is_empty():
		_label(panel,"지난달에 기록된 참모회의 집행 안건이 없습니다.")
		_render_older_council_history(panel)
		return
	_label(panel,"집행 직후의 변화입니다. 월말 세입·유지비·교역 정산은 별도입니다.")
	if include_port_results:
		_render_council_port_response(panel,records)
	var visible_count := records.size() if council_dispatch_expanded else mini(3,records.size())
	for offset in range(visible_count):
		var entry: Dictionary = records[records.size()-1-offset]
		var title := _label(panel,str(entry["title"]))
		_display_heading(title,UI_DETAIL_SIZE)
		_render_dispatch_comparison(panel,entry,true)
	if records.size()>3:
		var toggle := _button(panel,"최근 3건만 보기" if council_dispatch_expanded else "집행 기록 %d건 모두 보기" % records.size(),_toggle_council_dispatch)
		toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_render_older_council_history(panel)

func _port_response_title(kind: String, id: int) -> String:
	return "%s · %s · %s" % ["초반 대응" if campaign.turn<=3 else "항구 대응",kind,_port_name(id)]

func _render_council_port_response(parent: VBoxContainer, records: Array) -> void:
	var results := _opening_response_results(records)
	if results.is_empty():
		return
	var date := CampaignState.date_for_turn(campaign.year,campaign.start_month,campaign.turn-1)
	_display_heading(_label(parent,"%d년 %02d월 · 항구 대응 결과" % date),16)
	_label(parent,"\n".join(results)).name = "CouncilOpeningResponseResults"

# Read existing dispatch text and the verified turn's port report. This is
# display only and does not add a save field or infer that spending caused a win.
func _opening_response_results(records: Array) -> PackedStringArray:
	var lines := PackedStringArray()
	var report: Dictionary = campaign.port_month_review(campaign.last_settlement_record())
	if report.is_empty():
		return lines
	var changed: Dictionary = {}
	for event: Dictionary in report["events"]:
		if event["own"]:
			changed[int(event["port"])] = event
	var seen: Dictionary = {}
	for entry: Dictionary in records:
		var title: String = entry["title"]
		if title.get_slice_count(" · ")!=3 or title.get_slice(" · ",0) not in ["초반 대응","항구 대응"] or title.get_slice(" · ",1) not in ["요새","재배치"]:
			continue
		var name := title.get_slice(" · ",2)
		if seen.has(name):
			continue
		seen[name] = true
		var matches: Array = campaign.ports.filter(func(port): return _port_name(int(port["id"]))==name)
		if matches.size()!=1:
			continue
		var port: Dictionary = matches[0]
		var id: int = int(port["id"])
		var event: Dictionary = changed.get(id,{})
		var state: String = "현재 보유 · 지난 월말 소유권 변동 없음" if port["owner"]==campaign.side else "현재 미보유 · 지난 월말 소유권 변동 없음"
		if not event.is_empty():
			state = "지난 월말 상실" if event["from"]==campaign.side else "지난 월말 확보"
		lines.append("%s · %s" % [name,state])
	return lines

func _render_council_settlement(parent: VBoxContainer) -> void:
	var settlement: Dictionary = campaign.last_settlement_record()
	var yard: Dictionary = campaign.yard_review()
	if settlement.is_empty() and yard["pending"].is_empty():
		return
	var toggle := _button(parent,"월말·조선 결과 "+("접기" if council_settlement_open else "보기"),_toggle_council_settlement)
	toggle.name = "CouncilSettlementToggle"
	toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not council_settlement_open:
		return
	var panel := _paper(parent,Color("#2a414b"),true)
	panel.name = "CouncilSettlementReport"
	if not settlement.is_empty():
		var settled: Array = CampaignState.date_for_turn(campaign.year,campaign.start_month,int(settlement["turn"])-1)
		var treasury := _label(panel,"확정 · %d년 %02d월\n실제 월말 자금 %d → %d백만\n%s" % [settled[0],settled[1],settlement["before"]["gold"],settlement["after"]["gold"],_settlement_cash_summary(settlement)])
		treasury.name = "CouncilSettlementTreasury"
		_label(panel,_settlement_goods_summary(settlement))
		for line:String in _settlement_contract_lines(settlement):_label(panel,line)
		_label(panel,"턴 종료 직전과 월말 정산 직후를 비교합니다. 개별 안건 집행비는 이미 직전 잔액에 반영됐습니다.")
		var movements := _monthly_port_lines(settlement,5)
		if not movements.is_empty():
			_label(panel,"\n".join(movements))
		var estimate := _settlement_outlook_text()
		if not estimate.is_empty():
			_label(panel,estimate).name = "CouncilSettlementOutlook"
		var storage_note := _settlement_storage_note()
		if not storage_note.is_empty():
			_label(panel,storage_note)
	var counts := {"delivered":0,"lost_yard":0}
	for row: Dictionary in yard["events"]:
		counts[row["state"]] += 1
	var header := _label(panel,"조선 · 인도 %d척 · 조선소 상실 %d척 · 건조 중 %d척" % [counts["delivered"],counts["lost_yard"],yard["pending"].size()])
	header.name = "CouncilYardReport"
	for entry: Dictionary in yard["events"].slice(0,8):
		_label(panel,"%s · %s · %s" % [Hull.caption(entry["key"]),_port_name(entry["port"]),"실제 인도" if entry["state"]=="delivered" else "조선소 상실로 발주 종료"])
	if yard["events"].size()>8:
		_label(panel,"그 외 지난달 조선 결과 %d건" % (yard["events"].size()-8))
	for entry: Dictionary in yard["pending"].slice(0,6):
		_label(panel,"%s · %s · %d턴 인도 예정" % [Hull.caption(entry["key"]),_port_name(entry["port"]),entry["ready"]])
	if yard["pending"].size()>6:
		_label(panel,"그 외 건조 중 %d척 · 조선소에서 전체 확인" % (yard["pending"].size()-6))

func _toggle_council_settlement() -> void:
	var previous := advisor_scroll.scroll_vertical
	council_settlement_open = not council_settlement_open
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",previous)

func _current_agenda_keys(proposals: Dictionary) -> Dictionary:
	var keys: Dictionary = {}
	for role: String in proposals:
		var proposal: Dictionary = proposals[role]
		if not proposal.is_empty():
			keys[_council_choice_key(role,proposal)] = true
	return keys

func _new_council_agendas(before: Dictionary, after: Dictionary) -> int:
	var count := 0
	for key: String in after:
		count += int(not before.has(key))
	return count

func _matches_reopened_deferred_motion(entry: Dictionary) -> bool:
	var saved: Dictionary = entry.get("deferred_note",{})
	return not playtest_session and not saved.is_empty() and saved==campaign.council_deferred_move and 		entry.get("turn")==campaign.turn and entry.get("side")==campaign.side and 		_review_deferred_move().get("plan",{})==entry.get("proposal")

func _execute_advice(authorized: bool = false) -> bool:
	if advisor_scene_step<2 or advisor_terms.is_empty() or not advisor_dialog.visible or not advisor_details_open:
		return false
	if playtest_session and not authorized and advisor_terms["role"] == "diplomacy":
		var motion: Dictionary = advisor_terms["proposal"]
		_request_headquarters(_advisor_title("diplomacy",motion),"diplomacy",-1,_execute_advice.bind(true))
		return false
	var entry := advisor_terms.duplicate(true)
	advisor_terms.clear()
	var role: String = entry["role"]
	var p: Dictionary = entry["proposal"]
	var r: Dictionary = campaign.economy.resources
	var current_offers: Dictionary = _staff_proposals()
	var current: Dictionary = _first_move_offer(int(p.get("fleet",-1))) if playtest_session and role == "operations" else current_offers.get(role,{})
	if playtest_session and role == "operations" and p.get("directive",false):
		current = _directive_move_offer()
	if playtest_session and role == "finance" and p.get("action","") != "oil_route":
		current = _finance_offer()
	if entry.get("commission_move",false):
		current = _long_council_move_offer() if role=="operations" else {}
	var rechecked := false
	if entry.has("deferred_note"):
		rechecked = role=="operations" and _matches_reopened_deferred_motion(entry)
		current = p if rechecked else {}
	if entry.has("deferred_supply_note"):
		var saved: Dictionary = entry["deferred_supply_note"]
		current = _review_deferred_move().get("supply_plan",{}) if not playtest_session and role=="logistics" and not saved.is_empty() and _deferred_council_note()==saved else {}
	if entry.has("warning_move"):
		var quote: Dictionary = entry["warning_move"]
		current = p if role=="operations" and _warning_move_quote(int(p.get("port",-1)))==quote and quote.get("plan",{})==p else {}
	var alternative: bool = entry.has("motion_origin")
	if alternative:
		var origin: Dictionary = entry["motion_origin"]
		var alternatives := _motion_alternatives(origin["proposal"])
		current = {}
		for plan: Dictionary in alternatives:
			if plan["role"]!=role:
				continue
			if entry.has("compromise_from"):
				if role=="finance" and plan["proposal"]==entry["compromise_from"] and _balanced_reserve_plan(plan["proposal"])==p:
					current = p
					break
			elif plan["proposal"]==p:
				current = plan["proposal"]
				break
		# A revised order cannot retarget an already used or moved original fleet.
		var primary: Dictionary = current_offers.get("operations",{})
		if playtest_session:
			primary = _directive_move_offer() if origin["proposal"].get("directive",false) else _first_move_offer(int(origin["proposal"].get("fleet",-1)))
		var original_still_valid: bool = primary==origin["proposal"]
		if origin.has("deferred_note"):
			rechecked = _matches_reopened_deferred_motion(origin)
			original_still_valid = rechecked
		if not original_still_valid or (entry["motion_author"]!="player" and _council_speaker(str(entry["motion_author"])).is_empty()):
			current = {}
	var direct: bool = p.get("direct",false) and playtest_session and role == "administration"
	if p.get("victory_home",false) and playtest_session and role=="administration":
		current = _victory_home_offer()
	elif direct:
		current = _direct_commerce(BudgetPlan.forecast(campaign))
	var selected_goal:Dictionary=entry.get("goal_focus",{})
	var stale_goal:bool=not selected_goal.is_empty() and selected_goal!=_focused_goal_row(str(selected_goal.get("name","")),campaign.victory.council_progress(campaign)["rows"])
	var points := _advisor_points(role,p)
	if stale_goal or not _action_allowed() or entry["turn"] != campaign.turn or entry["side"] != campaign.side or entry["gold"] != campaign.economy.gold or entry["oil"] != r["oil"] or entry["parts"] != r["parts"] or entry["steel"] != r["steel"] or p != current or (playtest_session and strategy_trial.posting(campaign,role).is_empty() and not direct and not (alternative and entry["motion_author"]=="player")) or points>strategy_trial.remaining():
		advisor_result = "조건이 바뀌었습니다. 새 제안을 검토하세요."
		_refresh_first_turn()
		return false
	var before_choice: Dictionary = _council_choice_resources() if playtest_session else {}
	var dispatch_before: Dictionary = {} if playtest_session else campaign.monthly_snapshot()
	var dispatch_metric := 0 if playtest_session else _dispatch_metric(role,p)
	var expected_now := _review_consequence(role,p)
	var projected := {} if playtest_session else BudgetPlan.alternatives(campaign,role,p)
	var before_goal: Array = campaign.victory.council_progress(campaign)["rows"]
	var foreign_partner: String = str(p.get("target","")) if role=="diplomacy" else str(p.get("route",{}).get("partner",""))
	var foreign_before: String = campaign.diplomacy.relation(campaign.side,foreign_partner) if not foreign_partner.is_empty() else ""
	var ok := false
	match role:
		"operations": ok = campaign.naval.move(p["fleet"],p["port"],campaign.side,campaign.turn,campaign.ports,campaign.diplomacy,campaign.economy)
		"logistics": ok = campaign.naval.resupply(p["fleet"],campaign.side,campaign.ports,campaign.economy,campaign.government.bonus(campaign,"logistics"))
		"administration": ok = campaign.government.invest(campaign,p["port"],"commerce")
		"diplomacy":
			if p["action"] == "treaty":
				ok = campaign.government.treaty(campaign,p["target"])
			else:
				ok = campaign.government.negotiate(campaign,p["target"],p["action"])
		"intelligence": ok = campaign.government.intelligence_operation(campaign,p["target"],p["action"])
		"shipyard":
			if p["action"] == "repair":
				ok = campaign.naval.repair(p["fleet"],p["ship"],campaign.side,campaign.ports,campaign.economy)
			else:
				ok = campaign.naval.order_ship(p["ship"],campaign.side,p["port"],campaign.current_date()[0],campaign.turn,campaign.ports,campaign.economy)
		"finance":
			if p.get("action","")=="oil_route":
				var route: Dictionary = p["route"]
				ok = campaign.trade.add_route(campaign.side,route["partner"],"oil",route["quantity"],"buy",route["origin"],route["destination"],campaign.ports,campaign.diplomacy)
			else:
				_set_trade_reserve(p["policy"],p["reserve"])
				ok = true
	if ok and not playtest_session:
		if rechecked:
			campaign.council_deferred_move.clear()
		var dispatch_title := _council_choice_title(role,p)
		var dispatch_result := _dispatch_result(role,p,dispatch_metric)
		if entry.has("warning_move"):
			dispatch_title = _port_response_title("재배치",int(p["port"]))
			dispatch_result = _port_name(int(p["origin"]))+" 출발 · "+dispatch_result
		var after_goal: Array = campaign.victory.council_progress(campaign)["rows"]
		var receipt := {"expected":expected_now,"role":role,"port":int(p.get("port",-1)),"origin":int(p.get("origin",-1)),
			"goal_checked":true,"goals":_council_goal_changes(before_goal,after_goal)}
		if not selected_goal.is_empty():
			var after_focus:=_focused_goal_row(str(selected_goal["name"]),after_goal)
			if after_focus.get("target")==selected_goal["target"]:
				receipt["goal_focus"]={"name":selected_goal["name"],"before":selected_goal["actual"],"after":after_focus["actual"],"target":selected_goal["target"]}
		if not projected.is_empty():
			receipt["projected_gold"] = int(projected["cash_due"])
			for key: String in ["steel","food","oil","parts"]:
				receipt["projected_"+key] = int(projected["resources"][key])
		var author := _council_speaker(role,p)
		if not author.is_empty() and entry.get("motion_author",role)==role:
			var person := str(author["key"])
			if role=="finance" and p.get("action","")=="oil_route":
				var contract: Dictionary = p["route"].duplicate()
				contract["person"] = person
				contract["kind"] = "oil"
				receipt["advice"] = contract
			elif role=="finance" and p.has("reserve"):
				receipt["advice"] = {"person":person,"kind":"reserve","target":int(p["reserve"])}
				if entry.get("reserve_pledge",false) and _can_offer_reserve_pledge(int(p["reserve"])):
					receipt["advice"]["pledged"] = true
			elif role=="diplomacy" and p.get("action","") in ["treaty","extend"]:
				receipt["advice"] = {"person":person,"kind":p["action"],"partner":foreign_partner}
				if p["action"]=="extend":
					receipt["advice"]["until"] = int(campaign.government.armistices.get(foreign_partner,0))
			elif role=="logistics":
				var increase := _dispatch_metric(role,p)-dispatch_metric
				if increase>0:
					receipt["advice"] = {"person":person,"kind":"resupply","actual":increase,"outcome":"met"}
		campaign.record_council_dispatch(dispatch_title,dispatch_result,dispatch_before,receipt)
		campaign.record_council_plan_command(role,p)
		campaign.record_major_council_order(role,dispatch_title,dispatch_result,p,dispatch_before)
		if role=="diplomacy":
			campaign.record_foreign_council_action(foreign_partner,str(p["action"]),foreign_before)
		elif role=="finance" and p.get("action","")=="oil_route":
			campaign.record_foreign_council_action(foreign_partner,"oil",foreign_before,p["route"])
	if ok and playtest_session:
		strategy_trial.spent += points
		if role=="finance" and p.has("reserve") and bool(entry.get("reserve_pledge",false)):
			council_choices.pledge_reserve(campaign.turn,int(p["reserve"]))
		council_choices.record(campaign.turn,_council_choice_key(role,p),_council_choice_title(role,p),true,expected_now,before_choice,_council_choice_resources())
		council_choices.record_victory(campaign.turn,_council_choice_title(role,p),before_goal,campaign.victory.council_progress(campaign)["rows"])
		var seat: String = "fleet:%d:admiral" % p["fleet"] if role == "operations" else role
		var name: String = strategy_trial.posting(campaign,seat)
		if not name.is_empty():
			var event := "%s:%s:%s" % [name,role,p.get("port",p.get("target","policy"))]
			if not trial_merit_events.has(event):
				trial_merit_events[event] = true
				trial_merits[name] = int(trial_merits.get(name,0))+1
	advisor_result = "명령 집행 완료 · "+_advisor_title(role,p) if ok else "명령을 실행하지 못했습니다. 현재 조건을 확인하세요."
	if ok and entry.has("deferred_supply_note"):
		advisor_result += "\n현 위치 보급 완료. 지난 회의 안건에서 이동을 따로 결정할 수 있습니다."
	if ok and not playtest_session:
		var change := _new_council_agendas(_current_agenda_keys(current_offers),_current_agenda_keys(_staff_proposals()))
		if change>0:
			advisor_result += "\n상황을 다시 검토한 결과 새 안건 %d건이 올라왔습니다." % change
	_finish_command(ok,("지휘관 발의" if alternative and entry["motion_author"]=="player" else COUNCIL_OFFICES[role]+" 제안"), "", "council")
	if not first_panel.visible:
		_close_council()
	else:
		_refresh_first_turn()
		if ok and not playtest_session:
			advisor_scroll.set_deferred("scroll_vertical",0)
	return ok

func _toggle_briefing_summary() -> void:
	if not first_panel.visible:
		return
	briefing_folded=not briefing_folded
	briefing_fold_button.text="요약 펼치기" if briefing_folded else "요약 접기"
	_refresh_first_turn()

func _refresh_first_turn() -> void:
	if first_panel == null:
		return
	first_panel.visible = game_panel.visible and active_game_page < 0 and _action_allowed()
	if not first_panel.visible:
		return
	if advisor_detail_turn != campaign.turn:
		advisor_detail_turn = campaign.turn
		council_dispatch_expanded = false
		council_current_dispatch_expanded = false
		council_history_open = false
		_close_council()
	var ready: int = 0
	var fleets: int = 0
	var hulls: int = 0
	for fleet in campaign.naval.fleets:
		if not _advisor_base_fleet_ok(fleet):
			continue
		fleets += 1
		if fleet["used"] != campaign.turn:
			ready += 1
		for ship in fleet["ships"]:
			if int(campaign.naval.ships[ship]["hp"]) > 0:
				hulls += 1
	first_title.text = "%d턴 참모회의" % campaign.turn
	first_title.tooltip_text = "작전 함대 %d개 · 함정 %d척 · 행동 가능 %d개 함대" % [fleets,hulls,ready]
	var formation := "함대 %d개 · 함정 %d척 · 행동 가능 %d개" % [fleets,hulls,ready]
	var proposals := _staff_proposals()
	var offer: Dictionary = proposals.get("operations",{})
	first_prepare.text = "첫 이동 준비" if campaign.turn == 1 else "이동 준비"
	first_prepare.visible = not briefing_folded and not offer.is_empty()
	first_hint.visible = not briefing_folded
	first_hint.text = formation
	var additional_moves := 0
	if playtest_session and not offer.is_empty():
		for fleet: Dictionary in campaign.naval.fleets:
			if fleet["side"] == campaign.side and int(fleet["id"]) != int(offer["fleet"]) and not _first_move_offer(int(fleet["id"])).is_empty():
				additional_moves += 1
	var count := additional_moves
	for offer_data: Dictionary in proposals.values():
		count += int(not offer_data.is_empty())
	advisor_toggle.text = ("기본 인사 검토 후 회의" if not opening_network.get("staff",[]).is_empty() else "인사 배치 후 회의") if playtest_session and not opening_staff_confirmed else "참모회의 열기 · 현재 안건 %d건" % count
	if playtest_session and _headquarters_due():
		advisor_toggle.text = "상부 보고 후 참모회의"
	if not advisor_details_open:
		return
	advisor_dialog.title = "%d턴 해군 참모회의" % campaign.turn if playtest_session else "%d턴 참모회의 · 상설 7개 보직" % campaign.turn
	var debating := not advisor_terms.is_empty()
	advisor_quick_sections.visible = not playtest_session and not debating and advisor_category=="priority"
	var current_receipt: bool = campaign.council_dispatches.any(func(row):return int(row["turn"])==campaign.turn)
	advisor_quick_results.disabled = campaign.turn<=1 and not current_receipt
	advisor_quick_results.tooltip_text = "지난 정산 및 집행 보고" if campaign.turn>1 else "이번 달 실제 집행 기록"
	advisor_quick_results.accessibility_name = advisor_quick_results.tooltip_text
	regular_council_personnel.visible = not playtest_session and not debating
	strategy_resources.visible = playtest_session
	trial_office_button.get_parent().visible = playtest_session and not debating
	if playtest_session:
		strategy_resources.text = "지휘력 %d/%d · 신임 %d" % [strategy_trial.remaining(),strategy_trial.capacity,strategy_trial.confidence]
		if strategy_trial.warning_turn == campaign.turn:
			strategy_resources.text += "\n해임 경고 · 다음 월말 재심사 (상부 지시에서 회복 조건 확인)"
	var lane_title: String = {"priority":"우선 과제","fleets":"함대·군수","home":"내정·재정","foreign":"외교·정보"}.get(advisor_category,"참모회의")
	advisor_note.text = ["1. 제안 · 아직 집행 전","2. 토론 · 참모들의 판단","3. 결정 · 집행 또는 보류"][advisor_scene_step] if debating else ("%s · 현재 안건 %d건" % [lane_title,count] if advisor_result.is_empty() else advisor_result+"\n현재 안건 %d건" % count)
	var compact_note := advisor_note.text
	if not debating and not playtest_session:
		compact_note += " · 상설 보직 7개"
		advisor_note.text+="\n상설 보직 7개 중 이번 달 검토할 안건 수입니다. 보직과 안건의 수는 같지 않을 수 있습니다."
	advisor_note.tooltip_text = advisor_note.text
	advisor_note.set_meta("council_header_full",advisor_note.text)
	advisor_note.set_meta("council_header_compact",compact_note)
	advisor_decision.visible = debating
	advisor_repeat_button.hide()
	advisor_rehear_button.hide()
	advisor_repeat_expected.clear()
	advisor_repeat_epoch = -1
	advisor_back_button.visible = debating
	advisor_execute_button.visible = debating
	advisor_dialog.get_ok_button().visible = not debating
	advisor_priority_button.visible = not debating
	advisor_priority_button.set_pressed_no_signal(advisor_category == "priority")
	_sync_council_scene()
	for category: String in COUNCIL_TABS:
		var total := additional_moves if category == "fleets" else 0
		for role: String in _category_roles(category):
			total += int(not proposals.get(role,{}).is_empty())
		var button: Button = advisor_category_buttons[category]
		button.get_parent().visible = not debating
		button.set_meta("agenda_count",total)
		button.set_pressed_no_signal(category == advisor_category)
	_refresh_council_tab_labels()
	for child in advisor_details.get_children():
		advisor_details.remove_child(child)
		child.queue_free()
	if debating:
		var cost := _advisor_points(advisor_terms["role"],advisor_terms["proposal"])
		_render_advice()
		if advisor_scene_step==0:
			advisor_execute_button.text = "토론 듣기" if advisor_has_debaters else "쟁점 보기"
			if advisor_has_debaters:
				var read_terms := _council_repeat_terms()
				if not read_terms.is_empty() and read_terms in advisor_read_agendas:
					advisor_repeat_expected = read_terms.duplicate(true)
					advisor_repeat_epoch = advisor_review_epoch
					advisor_repeat_button.show()
					advisor_rehear_button.show()
					advisor_execute_button.hide()
		elif advisor_scene_step==1:
			advisor_execute_button.text = "결정 보기"
		else:
			advisor_execute_button.text = "실행 · %d점" % cost if playtest_session else "확정하고 집행"
		advisor_back_button.text = "목록으로"
		advisor_execute_button.disabled = advisor_scene_step==2 and playtest_session and cost > strategy_trial.remaining()
		_enable_setup_touch_scroll(advisor_details,false)
		_fit_advisor_frame.call_deferred()
		return
	if advisor_category == "priority":
		if playtest_session:
			_render_priorities(proposals)
		else:
			_render_regular_council_comparison(proposals)
		_enable_setup_touch_scroll(advisor_details,false)
		_fit_advisor_frame.call_deferred()
		return
	if not playtest_session and advisor_result.begins_with("명령 집행 완료"):
		_render_council_latest_receipt()
	if advisor_category=="foreign":
		_render_foreign_council_link()
	if advisor_category=="home":
		if not playtest_session:_render_program_council(advisor_details)
		_render_council_economic_policy(advisor_details,BudgetPlan.forecast(campaign))
		if not playtest_session:_render_council_civil_toggle(advisor_details,BudgetPlan.forecast(campaign))
	_render_scheduled_move()
	if not playtest_session:
		_render_last_council_dispatch()
	var quiet: Array[String] = []
	for role: String in _category_roles(advisor_category):
		var p: Dictionary = proposals.get(role,{})
		if p.is_empty():
			quiet.append(_advisor_office(role))
		elif playtest_session and role == "operations":
			var options: Array[Dictionary] = []
			for fleet: Dictionary in campaign.naval.fleets:
				var move := _first_move_offer(int(fleet["id"]))
				if not move.is_empty():
					options.append(move)
			if not options.is_empty():
				council_fleet_page = clampi(council_fleet_page,0,options.size()-1)
				if options.size()>1:
					var nav := HBoxContainer.new()
					advisor_details.add_child(nav)
					_button(nav,"〈 이전",_change_council_fleet.bind(-1)).disabled = council_fleet_page==0
					var counter := _label(nav,"함대 %d/%d" % [council_fleet_page+1,options.size()])
					counter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					_button(nav,"다음 〉",_change_council_fleet.bind(1)).disabled = council_fleet_page>=options.size()-1
				var option := options[council_fleet_page]
				var card := _paper(advisor_details,Color("#234048"),true)
				_office_heading(card,"operations")
				_display_heading(_label(card,"제%d함대 · %s" % [option["fleet"],_port_name(option["origin"])]),15)
				_label(card,_advisor_voice(role,option))
				var pick := _button(card,_with_cp(_advisor_title(role,option),_advisor_points(role,option))+" · 검토",_open_advisor_role.bind(role,option))
				pick.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		else:
			_advisor_card(_advisor_voice(role,p),_advisor_title(role,p),role,p)
	if advisor_category=="fleets":
		_button(advisor_details,"본거지 경로·함대 재편 검토",_open_recovery_review)

	if not quiet.is_empty():
		_label(advisor_details,"보고 없음 · "+", ".join(quiet))
	_enable_setup_touch_scroll(advisor_details,false)
	_fit_advisor_frame.call_deferred()

# Cross-office trade-offs for the ordinary campaign. Opening a card only reviews it.
# Forecast only from the map and the player's own readiness, not unseen fleets.
func _council_opening_port_warnings(exact_override: Variant = null) -> Array[Dictionary]:
	var warnings: Array[Dictionary] = []
	if campaign.side.is_empty() or (playtest_session and campaign.turn>3):
		return warnings
	var exact: Array = [] if playtest_session else (campaign.current_port_alerts() if exact_override==null else exact_override)
	var stationed: Dictionary = {}
	for fleet: Dictionary in campaign.naval.fleets:
		if fleet["side"]==campaign.side and campaign.combat.strength(fleet,campaign.naval.ships)>0:
			stationed[int(fleet["port"])] = true
	var home: int = int(campaign.goal.get("home",-1))
	for port: Dictionary in campaign.ports:
		var id: int = int(port["id"])
		var observed: bool = id in exact
		if port["owner"]!=campaign.side or (not observed and (stationed.has(id) or int(port.get("fort",0))>0)):
			continue
		var nearby: Array[String] = []
		for near: int in campaign.ai.adjacent_ports(id):
			var holder: String = campaign.ports[near]["owner"]
			if campaign.diplomacy.relation(campaign.side,holder)=="war" and not nearby.has(holder):
				nearby.append(holder)
		if observed or not nearby.is_empty():
			warnings.append({"port":id,"neighbors":nearby,"home":id==home,"observed":observed})
	warnings.sort_custom(func(a: Dictionary,b: Dictionary):
		if a["observed"]!=b["observed"]:
			return a["observed"]
		if a["home"]!=b["home"]:
			return a["home"]
		if a["neighbors"].size()!=b["neighbors"].size():
			return a["neighbors"].size()>b["neighbors"].size()
		return a["port"]<b["port"])
	return warnings

func _open_council_port_warning(id: int, turn: int, defense: bool) -> void:
	if not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or campaign.turn!=turn:
		return
	if not _council_opening_port_warnings().any(func(row: Dictionary): return row["port"]==id):
		_refresh_first_turn()
		return
	_close_council()
	_set_game_page(-1)
	_map_port(id)
	map_view.focus_port(id)
	if defense:
		_open_port_economy()
		if int(_selected(port_choice,-1))==id:
			_invest("defense",{},true)

func _warning_move_quote(id: int) -> Dictionary:
	if playtest_session and strategy_trial.posting(campaign,"operations").is_empty():
		return {}
	if not _council_opening_port_warnings().any(func(row: Dictionary): return row["port"]==id):
		return {}
	var presence: Dictionary = {}
	for fleet: Dictionary in campaign.naval.fleets:
		if _advisor_base_fleet_ok(fleet):
			var from: int = fleet["port"]
			presence[from] = int(presence.get(from,0))+1
	var best := {}
	var risk := 999
	for fleet: Dictionary in campaign.naval.fleets:
		if not _advisor_base_fleet_ok(fleet):
			continue
		var fid: int = fleet["id"]
		if not campaign.naval.move_blocker(fid,id,campaign.side,campaign.turn,campaign.ports,campaign.diplomacy,campaign.economy).is_empty():
			continue
		var plan := _first_move_offer(fid,id)
		if plan.is_empty():
			continue
		var origin: int = plan["origin"]
		var empty: bool = int(presence.get(origin,0))<=1
		var pressure: int = int(plan["source_risk"])
		var candidate_risk: int = 0 if not empty else (3+pressure+int(origin==int(campaign.goal.get("home",-1)))*10)
		if candidate_risk<risk:
			risk = candidate_risk
			best = {"plan":plan,"origin_empty":empty,"origin_fort":int(campaign.ports[origin].get("fort",0))}
	return best

func _warning_move_origin_line(quote: Dictionary) -> String:
	var origin: int = quote["plan"]["origin"]
	return "%s: 자국 주둔 함대 없음 · 요새 %d단계" % [_port_name(origin),quote["origin_fort"]] if quote["origin_empty"] else _port_name(origin)+": 다른 자국 함대가 남습니다."

func _toggle_council_warning_comparison(id: int, turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or campaign.turn!=turn:
		return
	var y := advisor_scroll.scroll_vertical
	warning_comparison_port = -1 if warning_comparison_port==id else id
	warning_partner_port = -1
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _open_warning_move(expected: Dictionary, id: int, turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or campaign.turn!=turn or expected.is_empty() or _warning_move_quote(id)!=expected:
		_refresh_first_turn()
		return
	_open_advisor_role("operations",expected["plan"],true)
	advisor_terms["warning_move"] = expected.duplicate(true)
	advisor_scene_step = 2
	_refresh_first_turn()

func _set_warning_port_page(delta: int) -> void:
	var y := advisor_scroll.scroll_vertical
	warning_port_page += delta
	warning_comparison_port = -1
	warning_partner_port = -1
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _render_opening_port_warnings() -> void:
	var warnings := _council_opening_port_warnings()
	if warnings.is_empty():
		return
	var card := _paper(advisor_details,Color("#3e3432"),true)
	card.name = "CouncilOpeningPortWarnings"
	_display_heading(_label(card,"%s · %d곳" % ["초반 항구 경보" if campaign.turn<=3 else "항구 방어 경보",warnings.size()]),16)
	var actual:int=warnings.filter(func(w):return w.get("observed",false)).size()
	_label(card,"현재 게임 조건 확인 %d곳 · 일반 주의 %d곳. 실제 위험 확인과 단순 인접 주의는 다릅니다. 점령 예측은 아닙니다." % [actual,warnings.size()-actual]).name="CouncilWarningRiskCounts"
	var cap: int = campaign.ai.opening_capture_cap(campaign.turn)
	if campaign.strategic_balance_enabled:
		cap=campaign.StrategicBalance.player_port_cap(campaign)
		_label(card,"월말 자국 항구 상실 상한 %d곳 · 현재 경보에 없던 신규 위험은 다음 달 재검토됩니다. 교전과 타국 간 변동은 별도입니다." % cap)
	elif cap>=0:
		_label(card,"신규 초급 · 이번 달 AI의 자국 항구 점령은 총 %d곳까지입니다. 교전은 제한하지 않습니다." % cap)
	var max_page := floori(float(warnings.size()-1)/3.0)
	warning_port_page = clampi(warning_port_page,0,max_page)
	var first := warning_port_page*3
	for warning: Dictionary in warnings.slice(first,first+3):
		var id: int = warning["port"]
		var names := PackedStringArray()
		for owner: String in warning["neighbors"]:
			names.append(_nation_name(owner))
		var kind:String="현재 조건 확인" if warning.get("observed",false) else "일반 주의"
		var related:String=" · 인접 교전국: "+", ".join(names) if not names.is_empty() else ""
		_label(card,"%s · %s%s" % [_port_name(id),kind,related]).name="CouncilWarningRisk_"+str(id)
		var map_button := _button(card,_port_name(id)+" 지도에서 보기",_open_council_port_warning.bind(id,campaign.turn,false))
		map_button.name = "CouncilWarningMap_%d" % id
		map_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var toggle := _button(card,"대응 비교 접기" if warning_comparison_port==id else _port_name(id)+" 대응 비교",_toggle_council_warning_comparison.bind(id,campaign.turn))
		toggle.name = "CouncilWarningCompare_%d" % id
		toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if warning_comparison_port==id:
			var comparison := _paper(card,Color("#243842"),true)
			var move := _warning_move_quote(id)
			if move.is_empty():
				var unavailable := "작전참모를 먼저 배치하세요." if playtest_session and strategy_trial.posting(campaign,"operations").is_empty() else "지금 이동할 수 있는 인접 자국 함대가 없습니다."
				_label(comparison,"재배치 · "+unavailable)
			else:
				var label := _label(comparison,"제%d함대 · %s → %s · 석유 %s, 함대 행동 1회" % [move["plan"]["fleet"],_port_name(move["plan"]["origin"]),_port_name(id),_tonnes(campaign.naval.MOVE_OIL)])
				label.name = "CouncilWarningMoveCost"
				_label(comparison,_warning_move_origin_line(move)).name = "CouncilWarningOrigin"
				var pick := _button(comparison,"재배치 결정 검토",_open_warning_move.bind(move,id,campaign.turn))
				pick.name = "CouncilWarningMove_%d" % id
			var fort: int = int(campaign.ports[id].get("fort",0))
			var cash: int = campaign.government.defense_cost(campaign,campaign.ports[id])
			var cp := _cp("fortify")
			var price := "요새 %d → %d단계 · 자금 %d백만" % [fort,fort+1,cash]
			if campaign.strategic_balance_enabled:price+=" · 이번 달 자동 점령 유예"
			if playtest_session:
				price = _with_cp(price,cp)
			_label(comparison,price).name = "CouncilWarningDefenseCost"
			var defend := _button(comparison,"요새 강화 비용 확인",_open_council_port_warning.bind(id,campaign.turn,true))
			defend.name = "CouncilWarningDefense_%d" % id
			defend.disabled = campaign.government.used.get(str(id),0)==campaign.turn or campaign.economy.gold<cash or strategy_trial.remaining()<cp
			if defend.disabled:
				_label(comparison,"이번 달 개발 여부·자금·지휘력을 확인하세요.")
			if not playtest_session and not move.is_empty():
				_render_opening_combination(comparison,id,move,warnings)
			_label(comparison,"보류 · 이 안건의 자원을 쓰지 않고 현 상태를 유지합니다.")
			_button(comparison,"이번 달 보류",_toggle_council_warning_comparison.bind(id,campaign.turn)).name = "CouncilWarningHold_%d" % id
	if max_page>0:
		var nav := _row(card)
		var prev := _button(nav,"이전 항구",_set_warning_port_page.bind(-1))
		prev.disabled = warning_port_page==0
		_label(nav,"%d / %d" % [warning_port_page+1,max_page+1])
		var next := _button(nav,"다음 항구",_set_warning_port_page.bind(1))
		next.name = "CouncilWarningNext"
		next.disabled = warning_port_page==max_page

func _render_opening_combination(panel: VBoxContainer, id: int, move: Dictionary, warnings: Array[Dictionary]) -> void:
	var candidates := warnings.filter(func(row: Dictionary): return int(row["port"])!=id and campaign.government.used.get(str(row["port"]),0)!=campaign.turn)
	if candidates.is_empty():
		return
	_display_heading(_label(panel,"복합안 · 재배치와 다른 항구 요새 강화"),UI_DETAIL_SIZE)
	_label(panel,"작전참모: 함대를 옮길 때는 출발 항구에 남는 전력도 확인하세요.\n재정참모: 다른 항구의 요새에 예산을 쓸지 따로 결정하세요. 두 명령 모두 승인할 필요는 없습니다.")
	var picker := _roomy_option(panel,"다른 항구 선택")
	picker.name = "CouncilOpeningPartner"
	_item(picker,"요새를 강화할 항구 선택",-1)
	for candidate: Dictionary in candidates:
		var other: int = int(candidate["port"])
		_item(picker,_port_name(other),other)
		if other==warning_partner_port:
			picker.select(picker.item_count-1)
	var detail := _label(panel,"항구를 선택하면 합계 비용이 나옵니다. 점령 여부는 예측하지 않습니다.")
	detail.name = "CouncilOpeningPairCost"
	var button := _button(panel,"별도 요새 비용 확인",func():
		var other: int = int(_selected(picker,-1))
		if other<0 or other==id or warning_comparison_port!=id or _warning_move_quote(id)!=move:
			_refresh_first_turn()
			return
		_invest("defense",{},true,other))
	button.name = "CouncilOpeningPairDefense"
	var refresh := func():
		var other: int = int(_selected(picker,-1))
		warning_partner_port = other
		button.disabled = other<0
		if other<0:
			detail.text = "항구를 선택하면 합계 비용이 나옵니다. 점령 여부는 예측하지 않습니다."
			return
		var cash: int = campaign.government.defense_cost(campaign,campaign.ports[other])
		var quote := _spending_quote("defense",other)
		detail.text = "둘 다 집행할 경우: 자금 %d백만 · 석유 %s · 함대 행동 1회\n집행 후 자금 %d백만 · 점령 방지를 보장하지 않습니다." % [cash,_tonnes(campaign.naval.MOVE_OIL),campaign.economy.gold-cash]
		button.disabled = quote.has("error")
		if button.disabled:
			detail.text += "\n"+str(quote["error"])
	picker.item_selected.connect(func(_index: int): refresh.call())
	refresh.call()

func _render_council_latest_receipt() -> void:
	if campaign.council_dispatches.is_empty():
		return
	var entry: Dictionary = campaign.council_dispatches.back()
	if int(entry["turn"])!=campaign.turn:
		return
	var card := _paper(advisor_details,Color("#213e3b"),true)
	card.name = "CouncilLatestReceipt"
	_display_heading(_label(card,"방금 집행한 결과"),16)
	_label(card,str(entry["title"]))
	var receipt: Dictionary = entry.get("review",{})
	if not receipt.is_empty():
		_label(card,"결정 전 예상 · "+str(receipt["expected"]))
	_label(card,_council_dispatch_effect(entry)).name = "CouncilLatestReceiptEffect"
	_render_dispatch_goal_changes(card,entry)
	_render_civil_receipt(card,entry,false)

func _show_priority_port_comparison(id: int, turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or advisor_category!="priority" or campaign.turn!=turn:
		return
	var warnings := _council_opening_port_warnings()
	var index := warnings.find_custom(func(row: Dictionary): return int(row["port"])==id)
	if index<0:
		return
	warning_port_page = floori(float(index)/3.0)
	warning_comparison_port = id
	warning_partner_port = -1
	_refresh_first_turn()
	var panel := advisor_details.find_child("CouncilWarningCompare_%d" % id,true,false) as Control
	if panel!=null:
		_scroll_to_council_priority_warning.call_deferred(panel)

func _scroll_to_council_priority_warning(panel: Control) -> void:
	await get_tree().process_frame
	if is_instance_valid(panel) and panel.is_inside_tree() and advisor_dialog.visible:
		_reveal_priority_detail(panel)
		await get_tree().process_frame
		if is_instance_valid(panel) and panel.is_inside_tree():advisor_scroll.ensure_control_visible(panel)

func _render_regular_council_priority(proposals: Dictionary) -> void:
	var card := _paper(advisor_details,Color("#243e4c"),true)
	card.name = "CouncilTurnPriority"
	_display_heading(_label(card,"이번 턴 먼저 볼 안건"),16)
	var warnings := _council_opening_port_warnings()
	var logistics: Dictionary = proposals.get("logistics",{})
	var diplomacy: Dictionary = proposals.get("diplomacy",{})
	var reason: String
	var action: Button
	if not warnings.is_empty():
		var id := int(warnings[0]["port"])
		var actual:int=warnings.filter(func(w):return w.get("observed",false)).size()
		_label(card,"현재 확인 %d곳 · 일반 주의 %d곳" % [actual,warnings.size()-actual]).name="CouncilPriorityRiskCounts"
		reason = ("%s · 현재 게임 상태에서 위험 조건 확인. 점령 예측은 아닙니다." if bool(warnings[0].get("observed",false)) else "%s · 인접한 교전국 항구가 있는데 주둔 함대와 요새가 없습니다. 점령 예측은 아닙니다.") % _port_name(id)
		_label(card,reason).name = "CouncilPriorityReason"
		action = _button(card,_port_name(id)+" 대응 비교",_show_priority_port_comparison.bind(id,campaign.turn))
	elif diplomacy.get("action")=="extend" and int(diplomacy.get("remaining",0))==1:
		_label(card,"%s와의 휴전이 1턴 남았습니다. 이번 턴에 갱신을 검토할 수 있습니다." % _nation_name(diplomacy["target"])).name = "CouncilPriorityReason"
		action = _button(card,"휴전 갱신 검토",_open_advisor_role.bind("diplomacy"))
	elif not logistics.is_empty() and int(logistics["supply"])<=50:
		_label(card,"%s 제%d함대 · 보급 %d%%. 부품 200톤으로 현 위치에서 보급할 수 있습니다." % [_port_name(logistics["port"]),logistics["fleet"],logistics["supply"]]).name = "CouncilPriorityReason"
		action = _button(card,"함대 보급 검토",_open_advisor_role.bind("logistics"))
	else:
		_label(card,"당장 대응할 경보나 급한 보급·휴전 안건이 없습니다. 이번 턴은 보류해도 됩니다.").name = "CouncilPriorityReason"
	if action!=null:
		action.name = "CouncilPriorityReview"
		action.custom_minimum_size.y = 44
		action.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_render_trade_policy_bridge(card)

# Authored opening briefs organize actual, currently legal proposals.
# They do not award points, assign orders or change national victory tests.
func _scenario_council_brief() -> Dictionary:
	if playtest_session or campaign.turn>3:
		return {}
	var packets: Dictionary = {
		"uk:1939:9":[
			["본거지를 비울 것인가","출항의 이점과 본거지에 남는 전력을 비교하세요. 항구 소유권은 출항만으로 바뀌지 않습니다.",["operations","logistics","administration"]],
			["항구 유지비와 새 함정","첫 월말에 항구를 잃었다면 우선 경보를 보세요. 유지 중이라면 지금 쓸 예산과 나중에 도착할 함정을 비교합니다.",["shipyard","finance","operations"]],
			["이번 달 선택을 이어갈까","지난달 실제 항구 변동과 다음 달 예산을 확인한 뒤 기존 운용을 유지하거나 바꿉니다.",["logistics","operations","diplomacy"]]],
		"jp:1941:12":[
			["석유를 쓸 곳은 한 곳","출항은 오늘 석유와 함대 행동을 쓰고, 수입·예비금은 이후 선택지를 남깁니다.",["finance","operations","logistics"]],
			["입고 뒤 다시 계산","계약량 대신 월말 실제 석유를 보고, 거점을 지킬지 함대를 이동시킬지 정합니다.",["logistics","finance","operations"]],
			["거점과 함정 중 우선순위","새 함정은 오늘 해역을 넓혀 주지 않습니다. 현재 거점과 석유 잔고를 보고 다음 달을 준비합니다.",["operations","shipyard","finance"]]],
		"us:1941:12":[
			["조선소의 시간표","돈을 써도 새 함정은 인도 전까지 쓸 수 없습니다. 현재 함대를 재배치하는 안과 비교합니다.",["shipyard","operations","diplomacy"]],
			["태평양 운용과 외교","기존 함대에 쓸 자원과 외교·교역으로 확보할 여유를 비교합니다. 동맹으로 인정되는 범위는 실제 상태를 따릅니다.",["diplomacy","operations","finance"]],
			["발주가 전력으로 바뀌는 시점","월말 보고에서 실제 인도와 보유 전력을 확인하고 추가 발주와 항구 개발을 비교합니다.",["administration","shipyard","logistics"]]],
		"pl:1939:9":[
			["남길 것, 지킬 것","본토 유지와 보유 항구가 먼저입니다. 한 척을 옮긴다고 항구가 늘지는 않습니다.",["operations","administration","logistics"]],
			["남은 항구에서 재건","월말에 남은 항구와 자금을 확인하세요. 개발은 장기 과제에 도움이 될 수 있지만 당장 자금은 줄어듭니다.",["administration","finance","logistics"]],
			["생존 다음의 자립","지속 가능한 자금과 발전 과제를 비교하세요. 협정·개발이 실제 목표를 얼마나 바꿨는지는 집행 뒤 확인합니다.",["finance","diplomacy","administration"]]]
	}
	var key := "%s:%d:%d" % [campaign.side,campaign.year,campaign.start_month]
	var packet: Array = packets.get(key,[])
	if packet.is_empty() or campaign.turn<1:
		return {}
	var choice: Array = packet[campaign.turn-1]
	return {"title":choice[0],"text":choice[1],"roles":choice[2]}

# Scripted exchanges are scoped to the opening focus and never execute orders.
func _opening_debate_script() -> Array:
	if playtest_session or campaign.turn<1 or campaign.turn>3:
		return []
	var scripts := {
		"uk:1939:9":[
			["operations","새 거점에 함대가 필요합니다. 다만 이 안은 지금 있는 함대를 옮기는 겁니다.","logistics","그럼 이쪽 부두는 누가 맡습니까? 빈자리를 메울 배까지 계산해야 합니다.","맞습니다. 출항만으로 두 거점을 동시에 지킬 수는 없죠.","우선 본거지에 남을 전력부터 확인하십시오. 그래야 이 이동을 권할 수 있습니다."],
			["shipyard","다음 달에 배가 필요해도 다음 달에 주문하면 늦습니다.","finance","하지만 발주금은 오늘 빠져나갑니다. 월말 운영비도 오늘 결정의 일부입니다.","인도 전엔 저도 그 배를 전력으로 세지 않겠습니다.","첫 달 지출을 버틸 수 없다면 발주부터 확정하지 마십시오."],
			["logistics","지난달 보고를 먼저 읽죠. 같은 지시를 내려도 이제 출발점이 다릅니다.","operations","그러니 보급표만으로 결정할 수는 없죠. 함대가 필요한 곳도 달라졌을 수 있습니다.","좋습니다. 지난달 계획이 아니라 지금 위치를 기준으로 다시 보죠.","자리도 자원도 이미 바뀌었습니다. 지난달 지시를 답습할 이유는 없습니다."]],
		"jp:1941:12":[
			["operations","지금 쓸 수 있는 석유가 있습니다. 함대를 움직일지 먼저 정해야 합니다.","finance","오늘 쓸 수 있다는 말과 다음 달에도 쓸 수 있다는 말은 다릅니다. 계약 물량은 아직 창고에 없어요.","그럼 다음 달 들어올 석유를 당연하게 계산하지 않겠습니다.","수입안을 고르셔도 발주나 출항까지 승인되는 건 아닙니다. 월말 입고를 확인하고 다시 결정하시죠."],
			["logistics","계약서 숫자는 잠시 덮죠. 창고에 실제로 들어온 양을 보고 싶습니다.","operations","그 숫자가 작다고 함대를 무조건 세워둘 수도 없습니다. 어느 임무부터 미룰지 정해야죠.","동의합니다. 모든 함대에 나눠 쓰자는 얘기는 거두겠습니다.","지난 정산에 들어온 물량과 이번 달 필요한 양을 나란히 놓고 정하십시오."],
			["operations","지금의 거점에는 지금 있는 배만 보낼 수 있습니다.","shipyard","그리고 있는 배만 쓰자는 결정을 거듭하면 다음 달도 같은 얘기를 할 겁니다.","새 배를 반대하는 건 아닙니다. 오늘 쓰는 전력과 구분하자는 겁니다.","인도가 늦어도 당장 감당할 수 있는지부터 확인하시면 발주를 판단할 수 있습니다."]],
		"us:1941:12":[
			["shipyard","이번 발주를 미루면 인도도 늦습니다. 그 시간은 예산으로 되살릴 수 없죠.","operations","그 주문서를 들고 출항할 수는 없습니다. 이번 달에 부족한 자리는 기존 함대로 메워야 합니다.","인도일 전까지는 새 함정을 현 전력에 넣지 않겠습니다.","지금 함대를 보낼지, 나중에 받을 배를 살지부터 나누십시오. 둘 다 집행되는 건 아닙니다."],
			["diplomacy","교역 상대를 늘리면 다음 달 선택지가 넓어집니다.","operations","그 상대가 오늘 병력을 보태주는 건 아닙니다. 협정과 동맹을 구분해야 합니다.","맞습니다. 협정만으로 전력이 늘어난다고 보고하지 않겠습니다.","당장 써야 할 자원과 협정 비용을 따로 보시죠. 어느 쪽이 이번 달의 문제인지가 중요합니다."],
			["shipyard","발주 목록 말고 인도 기록을 보시죠. 받은 배와 기다리는 배를 섞으면 안 됩니다.","administration","그럼 남은 예산으로는 뭘 합니까? 항구에 투자할 기회도 무한하지 않습니다.","아직 받지 못한 배를 이유로 같은 지출부터 고집하지 않겠습니다.","인도와 월말 예산을 확인한 뒤 다음 투자를 정하십시오."]],
		"pl:1939:9":[
			["operations","옮길 수 있는 배는 남아 있습니다. 문제는 떠난 뒤 이곳에 무엇이 남느냐입니다.","administration","부두를 잃으면 다음 달 벌 돈도 줄어듭니다. 기록에는 배뿐 아니라 항구도 남겨야 합니다.","그 지적은 받아들이죠. 이동을 항구 확보로 보고하지 않겠습니다.","남겨 둘 거점과 그곳에 쓸 예산을 먼저 확인한 뒤 안을 고르십시오."],
			["administration","남은 항구에서도 세입을 늘릴 수 있습니다. 기다리기만 하면 새 수입은 생기지 않습니다.","finance","지금 창고의 빈자리는 다음 달 세입으로 채울 수 없습니다. 개발비를 내고도 버틸 돈이 남습니까?","당장 쓸 돈이 부족하다면 저도 순서를 바꾸겠습니다.","개발의 이득과 집행 직후 잔액을 함께 보시죠. 하나만 보고 정하면 안 됩니다."],
			["finance","이번 달을 버틴 것과 다음 달도 버틸 수 있다는 건 다른 얘기입니다.","diplomacy","그렇다고 잔고만 지켜서는 새 거래 상대가 생기지 않습니다. 어떤 비용을 감수할지 정해야 합니다.","협정이 실제로 가능한 상대라면 제 안과 같이 비교하죠.","지출 자체를 성과로 세지 말고 승리 조건에 실제로 남는 변화를 확인하십시오."]]
	}
	var opening: Array = scripts.get(_opening_debate_key(),[])
	return [] if opening.is_empty() else opening[campaign.turn-1]

func _campaign_chapter(game, held: Dictionary) -> String:
	var date: Array = game.current_date()
	var country: String = WebBrief.name_for(game.side,date[0],game.side,date[1])
	var cash := int(game.economy.gold)
	var next_cash := int(held.get("cash_due",cash))
	var reserve := int(game.trade.cash_reserve)
	var own_ports: int = game.owned_count()
	var abstract_ports: int = game.ports.filter(func(p):return p["owner"]==game.side and not str(p.get("historical_control","")).is_empty()).size()
	var port_summary := "게임상 항구 %d곳" % own_ports
	if abstract_ports>0:port_summary += " (가상 거점 %d곳 포함)" % abstract_ports
	var routes: int = game.trade.routes.size()
	var specialty: Array = game.economy.SPECIALIZATIONS.data.get(game.side,[])
	var industry: String = str(specialty[0]) if not specialty.is_empty() else "국가 경제"
	return "%s · %d년 %d월 · %s / %s · 교역 계약 %d건 · 현재 자금 %d백만, 추가 집행 없는 월말 예상 %d백만(예비금 설정 %d백만)" % [country,date[0],date[1],industry,port_summary,routes,cash,next_cash,reserve]

# The fiction is generated from the currently reviewed legal proposal and
# verified treasury/goal evidence. This does not dispatch a command.
func _dynamic_council_debate(role: String, offer: Dictionary, baseline: Dictionary, projection: Dictionary) -> Array:
	if playtest_session or not campaign.staff_council_enabled or offer.is_empty() or baseline.is_empty():
		return []
	if not COUNCIL_OFFICES.has(role):
		return []
	var other := "finance" if role!="finance" else "administration"
	var distinct:Dictionary={}
	var reactions:=_council_reactions(role,offer,baseline,projection)
	for reaction:Dictionary in reactions:
		if reaction["role"]==role or _council_speaker(reaction["role"]).is_empty():continue
		if distinct.is_empty() or (reaction["stance"] in ["반대","만류"] and distinct["stance"] not in ["반대","만류"]):
			distinct=reaction
	if not distinct.is_empty():other=distinct["role"]
	var date: Array = campaign.current_date()
	var country := _nation_name(campaign.side)
	var title := _council_choice_title(role,offer)
	if title.is_empty():
		return []
	var base_cash := int(baseline["cash_due"])
	var proposed_cash := int(projection.get("cash_due",base_cash))
	var delta := proposed_cash-base_cash
	var reserve := int(offer.get("reserve",campaign.trade.cash_reserve)) if role=="finance" else int(campaign.trade.cash_reserve)
	var first := "%s의 %d년 %d월 회의 안건은 %s입니다. 지금 상태의 계산을 기준으로 검토하겠습니다." % [country,date[0],date[1],title]
	var second: String
	if projection.is_empty():
		var partner: String = str(offer.get("target",""))
		second = "상대의 응답은 아직 확정되지 않았습니다. 지금 자금 %d백만, 계약 %d건을 기준으로 조건부터 검토합시다." % [int(campaign.economy.gold),campaign.trade.routes.size()]
		if partner in campaign.participants and partner!=campaign.side:
			second += " 현재 "+_nation_name(partner)+"과의 관계: "+str(REL.get(campaign.diplomacy.relation(campaign.side,partner),"미확인"))+"."
	elif proposed_cash<reserve:
		second = "이 안을 택하면 월말 예상 자금 %d백만이 예비금 설정 %d백만에 미치지 못합니다. 다른 선택도 비교합시다." % [proposed_cash,reserve]
	elif delta<0:
		second = "보류하는 경우보다 월말 예상 자금이 %d백만 줄어듭니다. 당장의 이득과 다음 달 선택 여지를 함께 보죠." % -delta
	elif delta>0:
		second = "월말 자금은 보류보다 %d백만 늘어날 전망입니다. 그것이 다른 승리 조건의 달성을 보장하지는 않습니다." % delta
	else:
		second = "월말 예상 자금은 보류와 같습니다. 다른 물자와 목표의 차이를 보고 결정합시다."
	if not distinct.is_empty():
		second=str(distinct["line"]).trim_prefix("“").trim_suffix("”")
	# Carry actual monthly treasury evidence forward, not a forecast labelled as fact.
	var last: Dictionary = campaign.last_settlement_record()
	var prior: Dictionary = last.get("after",{})
	if prior.has("gold"):
		first += " 지난 월말 실제 자금은 %d백만이었습니다." % int(prior["gold"])
	var receipts: Array = campaign.last_council_dispatches()
	if not receipts.is_empty():
		var receipt: Dictionary = receipts.back()
		first += " 지난 회의의 마지막 집행은 %s였습니다." % str(receipt["title"])
	var goal: Dictionary = _regular_headquarters_brief().get("row",{})
	var comparison := "현재 월말 예상 %d백만입니다. 상대방 응답과 효과는 미확정이므로 수치를 만들어 보고하지 않겠습니다." % base_cash if projection.is_empty() else "현재 월말 예상 %d백만 → 이 안의 예상 %d백만입니다. 집행 전의 비교이며 실제 결과는 다음 정산에 다시 확인합니다." % [base_cash,proposed_cash]
	var alternate := "원안과 다른 현재 유효 안건을 비교하십시오. 아무 안도 자동 집행되지 않습니다."
	if not goal.is_empty():
		alternate = "상부 지시 %s의 실제 진척 %d/%d을 함께 보십시오. 원안·다른 안·보류 중 지휘관이 결정합니다." % [str(goal["name"]),int(goal["actual"]),int(goal["target"])]
	return [role,first,other,second,comparison,alternate]

func _opening_debate_key() -> String:
	return "%s:%d:%d" % [campaign.side,campaign.year,campaign.start_month]

func _opening_debate_intervene(choice: String, anchor: Control) -> void:
	if not is_instance_valid(anchor) or not anchor.is_inside_tree() or not advisor_dialog.visible or advisor_scene_step!=1 or advisor_terms.is_empty() or choice not in ["evidence","revision"]:
		return
	var last_y := advisor_scroll.scroll_vertical
	advisor_terms["opening_debate_choice"] = choice
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",last_y)
	var answer := advisor_details.find_child("OpeningDebateAnswer",true,false) as Control
	if answer!=null:
		_scroll_to_council_priority_warning.call_deferred(answer)

func _switch_opening_debate_offer(role: String, offer: Dictionary, turn: int, previous: String) -> void:
	if not advisor_dialog.visible or advisor_scene_step!=1 or campaign.turn!=turn or advisor_terms.is_empty() or not _action_allowed() or _staff_proposals().get(role,{})!=offer:
		return
	var focus: Dictionary = advisor_terms.get("goal_focus",{}).duplicate(true)
	if not focus.is_empty() and _focused_goal_row(str(focus.get("name","")),campaign.victory.council_progress(campaign)["rows"])!=focus:
		return
	_open_advisor_role(role,{},false,{},focus)
	if advisor_terms.is_empty() or advisor_terms.get("role","")!=role:
		return
	advisor_terms["opening_debate_previous"] = previous
	advisor_scene_step = 2
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _render_opening_debate(role: String, offer: Dictionary, baseline: Dictionary, projection: Dictionary, scene: Array) -> void:
	var host := _paper(advisor_details,Color("#243c49"),true)
	host.name = "OpeningDebateExchange"
	_display_heading(_label(host,"참모들의 이견"),16)
	var first: String = scene[0]
	var second: String = scene[2]
	_dialogue_bubble(host,COUNCIL_OFFICES[first],OFFICE_ICONS[first],"“"+str(scene[1])+"”","제안",_council_speaker(first))
	_dialogue_bubble(host,COUNCIL_OFFICES[second],OFFICE_ICONS[second],"“"+str(scene[3])+"”","다른 의견",_council_speaker(second))
	var openingdebateevidence := _button(host,"지휘관: 이 안의 근거를 숫자로 보여주시오",_opening_debate_intervene.bind("evidence",host))
	openingdebateevidence.name = "OpeningDebateEvidence"
	openingdebateevidence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var openingdebaterevise := _button(host,"지휘관: 그 조건이라면 다른 안도 올리시오",_opening_debate_intervene.bind("revision",host))
	openingdebaterevise.name = "OpeningDebateRevise"
	openingdebaterevise.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var choice: String = advisor_terms.get("opening_debate_choice","")
	if choice.is_empty():
		return
	var answer := _paper(host,Color("#243a3d"),true)
	answer.name = "OpeningDebateAnswer"
	if choice=="evidence":
		_dialogue_bubble(answer,COUNCIL_OFFICES[first],OFFICE_ICONS[first],"“"+str(scene[4])+"”","답변",_council_speaker(first))
		_label(answer,_review_consequence(role,offer))
		if not projection.is_empty():
			_label(answer,"이 안만 실행할 때, 보류 대비 다음 정산 · "+_forecast_delta(baseline,projection))
	else:
		_dialogue_bubble(answer,COUNCIL_OFFICES[second],OFFICE_ICONS[second],"“"+str(scene[5])+"”","수정 제안",_council_speaker(second))
		if role=="operations":
			var related:=_motion_alternatives(offer)
			for option:Dictionary in related:
				var alternative:=_button(answer,"원안 관련 수정안 · "+str(option["label"]),_motion_press.bind(option,false,null))
				alternative.name="OpeningDebateRelated_"+str(option["role"])
				alternative.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			if not related.is_empty():_label(answer,"아래는 별개의 국가 운영 안건입니다. 원안의 직접 수정안은 위에 있습니다.")
		var plans := _staff_proposals()
		var priorities: Array = _scenario_council_brief().get("roles",[])
		if priorities.is_empty():
			priorities = _national_story_context(plans).get("roles",[])
		for candidate: String in _scenario_choice_roles(priorities,plans):
			if candidate==role:
				continue
			var plan: Dictionary = plans[candidate]
			var previous := _council_choice_title(role,offer)
			var button := _button(answer,"다른 결정 검토 · "+_council_choice_title(candidate,plan),_switch_opening_debate_offer.bind(candidate,plan.duplicate(true),campaign.turn,previous))
			button.name = "OpeningDebateAlternative_"+candidate
			button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label(answer,"대안을 열어도 지금 안이나 대안이 자동 집행되지는 않습니다.")

func _render_opening_debate_reunion() -> void:
	if playtest_session or campaign.turn<2:
		return
	var authored: bool = campaign.turn<=4 and _opening_debate_key() in ["uk:1939:9","jp:1941:12","us:1941:12","pl:1939:9"]
	if not authored and not campaign.staff_council_enabled:
		return
	var records := campaign.last_council_dispatches()
	var settlement := campaign.last_settlement_record()
	if records.is_empty() and settlement.is_empty():
		return
	var panel := _paper(advisor_details,Color("#293f48"),true)
	panel.name = "OpeningDebateReunion"
	_display_heading(_label(panel,"지난 결정, 다시 회의석상에"),16)
	var current: Dictionary = settlement.get("after",{})
	var report: Dictionary = campaign.port_month_review(settlement) if not settlement.is_empty() else {}
	var lost: int = 0
	for event: Dictionary in report.get("events",[]):
		if event.get("from","")==campaign.side and event.get("to","")!=campaign.side:
			lost += 1
	var role := "operations"
	var response := "“잃은 거점부터 짚겠습니다. 지난 명령 하나가 원인이라고 단정하진 않겠습니다.”" if lost>0 else "“지난달과 같은 명령부터 내리지는 맙시다. 오늘 지켜야 할 것부터 다시 확인하죠.”"
	if not authored:
		role = "finance"
		var upper: Dictionary = _regular_headquarters_brief().get("row",{})
		response = "“현재 자금은 %d백만, 교역 계약은 %d건입니다. 지난 정산 이후의 상태를 기준으로 새 안건을 비교하시죠.”" % [int(campaign.economy.gold),campaign.trade.routes.size()]
		if current.has("gold"):
			response += " 월말 실제 자금은 %d백만이었습니다." % int(current["gold"])
		if not upper.is_empty():
			response += " 상부의 현재 목표: "+_regular_goal_progress_line(upper)+"."
	elif current.has("oil") and campaign.side=="jp":
		role = "logistics"
		response = "“월말 창고에 석유가 %s 남았습니다. 계약 물량이 아니라 이 잔고를 기준으로 얘기하시죠.”" % _tonnes(int(current["oil"]))
	if authored and campaign.side=="us" and not settlement.is_empty():
		var yard := campaign.yard_review()
		var events: Array = yard["events"]
		var delivered := events.filter(func(item):return item["state"]=="delivered").size()
		role = "shipyard"
		response = "“월말 실제 인도 %d척, 아직 대기 중인 발주 %d건입니다. 아직 받지 않은 배는 없는 셈 치고 이번 명령을 정하시죠.”" % [delivered,yard["pending"].size()]
	if authored and current.has("gold") and campaign.side=="pl":
		role = "finance"
		response = "“지난 정산에 남은 돈은 %d백만입니다. 다음 지출은 그 돈으로 감당해야 합니다.”" % int(current["gold"])
	var clerk := "“지난달 회의에서 집행한 명령은 없습니다. 월말에 있었던 일은 별개로 보고하겠습니다.”"
	if not records.is_empty():
		var entry: Dictionary = records.back()
		clerk = "“지난 회의에서 마지막으로 집행한 건 %s입니다. 그때 결과는 이렇습니다. %s”" % [str(entry["title"]),_council_dispatch_effect(entry)]
	_dialogue_bubble(panel,"회의 서기","compass",clerk,"지난 회의",{})
	_dialogue_bubble(panel,COUNCIL_OFFICES[role],OFFICE_ICONS[role],response,"월말 실제",_council_speaker(role))
	if lost>0:
		_label(panel,"월말 자국 항구 상실 %d건 · 위 명령의 효과로 단정할 수 없습니다." % lost)

func _scenario_choice_roles(roles: Array, proposals: Dictionary) -> Array[String]:
	var chosen: Array[String] = []
	for role: String in roles+["operations","administration","shipyard","finance","diplomacy","logistics","intelligence"]:
		if chosen.size()>=3:
			break
		if not chosen.has(role) and not proposals.get(role,{}).is_empty():
			chosen.append(role)
	return chosen

func _open_council_decision_direct(role: String, proposal: Dictionary, turn: int, focus: String = "") -> void:
	if not advisor_dialog.visible or not advisor_details_open or playtest_session or not advisor_terms.is_empty() or campaign.turn!=turn:
		return
	if not _action_allowed() or _staff_proposals().get(role,{})!=proposal:
		advisor_result = "조건이 바뀌었습니다. 현재 안건을 다시 비교하세요."
		_refresh_first_turn()
		return
	_open_advisor_role(role)
	if advisor_terms.is_empty():
		return
	if not focus.is_empty():
		advisor_terms["scenario_focus"] = focus
	advisor_scene_step = 2
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _hold_scenario_choices(turn: int) -> void:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or campaign.turn!=turn:
		return
	advisor_result = "집행하지 않고 보류했습니다. 자원·함대 행동·턴은 그대로입니다."
	_refresh_first_turn()

func _render_scenario_council_brief(proposals: Dictionary) -> void:
	var brief := _scenario_council_brief()
	if brief.is_empty():
		return
	var panel := _paper(advisor_details,Color("#293f48"),true)
	panel.name = "ScenarioCouncilBrief"
	var headline: String = brief["title"]
	_display_heading(_label(panel,"첫 3턴 · %d/3 · %s" % [campaign.turn,headline]),16)
	_label(panel,str(brief["text"]))
	var roles := _scenario_choice_roles(brief["roles"],proposals)
	var goal: Dictionary = campaign.victory.council_progress(campaign)
	var unmet: Array = goal["rows"].filter(func(row):return int(row["missing"])>0 and row["name"]!="경과 턴")
	if not unmet.is_empty():
		_label(panel,"지금 승리 과제 · "+_regular_goal_progress_line(unmet[0]))
	for role: String in roles:
		var offer: Dictionary = proposals[role]
		var card := _paper(panel,Color("#24454b"),true)
		_display_heading(_label(card,COUNCIL_OFFICES[role]+" · "+_council_choice_title(role,offer)),14)
		_label(card,_review_consequence(role,offer))
		_label(card,_council_goal_link(role,offer))
		var ready := _button(card,"이 안 결정 보기",_open_council_decision_direct.bind(role,offer.duplicate(true),campaign.turn,headline))
		ready.name = "ScenarioDecision_"+role
		ready.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var debate := _button(card,"이 안 토론하기",_open_advisor_role.bind(role))
		debate.name = "ScenarioDebate_"+role
		debate.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(panel,"지금은 집행하지 않기",_hold_scenario_choices.bind(campaign.turn)).name = "ScenarioHold"

func _long_council_move_offer() -> Dictionary:
	if playtest_session or campaign.council_plan_kind()!="commission" or campaign.council_plan.get("stage")!="delivered":
		return {}
	var key: String = campaign.council_plan["ship"]
	var ship: Dictionary = campaign.naval.ships.get(key,{})
	if ship.get("side","")!=campaign.side or int(ship.get("hp",0))<=0:
		return {}
	for fleet: Dictionary in campaign.naval.fleets:
		if fleet.get("side","")==campaign.side and key in fleet["ships"]:
			return _first_move_offer(int(fleet["id"]))
	return {}

func _open_council_plan_move(proposal: Dictionary, turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or campaign.turn!=turn or _long_council_move_offer()!=proposal:
		return
	_open_advisor_role("operations",proposal,true)
	if not advisor_terms.is_empty():
		advisor_terms["commission_move"] = true
		advisor_scene_step = 2
		_refresh_first_turn()

func _council_plan_hold(turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or campaign.turn!=turn:
		return
	advisor_result = "장기 계획은 유지합니다. 이번 회의에서는 추가 집행하지 않았습니다."
	_refresh_first_turn()

func _render_long_council_plan(proposals: Dictionary) -> void:
	var kind: String = campaign.council_plan_kind()
	if playtest_session or kind.is_empty():
		return
	var state: Dictionary = campaign.council_plan
	var panel := _paper(advisor_details,Color("#23434a"),true)
	panel.name = "LongCouncilPlan"
	_display_heading(_label(panel,"장기 안건 · "+("본토 재건" if kind=="rebuild" else "발주에서 전력으로")),16)
	var progress: Dictionary = campaign.victory.council_progress(campaign)
	var names := ["본토 유지","자국 항구","보유 자금","본토 상업","국가 발전 과제","경과 턴"] if kind=="rebuild" else ["자국 항구","해역 확보","경과 턴"]
	var unmet: Dictionary = {}
	for row: Dictionary in progress["rows"]:
		if row["name"] in names:
			if int(row["missing"])>0:
				unmet[row["name"]] = true
			_label(panel,_regular_goal_progress_line(row))
	var options: Array[String] = []
	if kind=="rebuild":
		var home: int = campaign.goal["home"]
		var owned: bool = campaign.ports[home]["owner"]==campaign.side
		var month: Dictionary = campaign.last_settlement_record().get("after",{})
		if not state.is_empty():
			_label(panel,"%d턴에 시작한 본토 투자 · 마지막 집행 %d턴" % [state["started"],state["last"]])
			if month.has("gold"):
				_label(panel,"지난 월말 실제 자금 %d백만 · 현재 자금 %d백만" % [int(month["gold"]),campaign.economy.gold])
		if not owned:
			_label(panel,"“본토를 잃어 추가 개발은 못 합니다. 남은 거점과 외교부터 살피고 본토를 되찾으면 다시 투자할 수 있습니다.”")
			options = ["logistics","diplomacy","operations"]
		elif state.is_empty():
			_label(panel,"“본토 상업을 먼저 키울지, 자금을 보존할지 정하시죠. 집행해야 다음 회의에 재건 계획이 남습니다.”")
			options = ["administration","finance"]
		else:
			var has_money := not unmet.has("보유 자금")
			_label(panel,"“지금은 잔고가 목표에 못 미칩니다. 지출을 늘리기 전에 월말 자금부터 모으시죠.”" if not has_money else "“자금은 기준을 넘겼습니다. 이제 아직 못 채운 발전 과제와 본토를 살핍시다.”")
			if unmet.has("본토 상업"):
				options.append("administration")
			if unmet.has("국가 발전 과제"):
				options.append("diplomacy")
			options.append("finance")
	else:
		var phase: String = state.get("stage","")
		if phase.is_empty() or phase=="lost":
			_label(panel,"“조선소를 잃어 기존 발주는 끝났습니다. 다른 조선소의 발주안이나 현재 함대를 검토하십시오.”" if phase=="lost" else "“아직 추적 중인 발주가 없습니다. 발주를 승인해도 인도되기 전에는 새 배를 움직일 수 없습니다.”")
			options = ["shipyard","operations"]
		else:
			var hull := Hull.caption(str(state["ship"]))
			if phase=="ordered":
				_label(panel,"%s · %d턴 발주, 인도 예정 %d턴. 아직 새 함대 명령을 내릴 수 없습니다." % [hull,state["started"],state["due"]])
				options = ["operations","finance"]
			elif phase=="delivered":
				_label(panel,"%s 실제 인도 · 함대 이동은 항구 확보나 해역 승리를 바로 달성하지 않습니다." % hull)
				var move := _long_council_move_offer()
				if not move.is_empty():
					var b := _button(panel,"인도 함대 배치 검토 · "+_port_name(int(move["port"])),_open_council_plan_move.bind(move.duplicate(true),campaign.turn))
					b.name = "LongCouncilCommissionMove"
					b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				else:
					_label(panel,"인도 함대에 현재 집행 가능한 이동안이 없습니다. 이번 턴 행동·상태·보급과 인접 항구를 확인하세요.")
				options = ["logistics","finance"]
			else:
				_label(panel,"%s 실제 배치 완료 · %d턴. 이후 승리는 실제 보유 항구와 해역 조건으로 판정합니다." % [hull,state["assigned"]])
				options = ["operations","diplomacy","shipyard"]
	for role: String in options:
		var p: Dictionary = proposals.get(role,{})
		if p.is_empty():
			continue
		var b := _button(panel,"검토 · "+_council_choice_title(role,p),_open_council_decision_direct.bind(role,p.duplicate(true),campaign.turn))
		b.name = "LongCouncil_"+role
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_button(panel,"이번 달은 추가 집행 없이 유지",_council_plan_hold.bind(campaign.turn)).name = "LongCouncilHold"
	_label(panel,"이 계획은 별도 점수를 주지 않습니다. 위 수치는 현재 승리 판정의 실제 조건입니다.")

func _major_council_profile(proposals: Dictionary) -> Dictionary:
	if playtest_session or not campaign.major_council_enabled():
		return {}
	var old: Dictionary = campaign.major_council_order
	var prior_role: String = old.get("role","")
	var exposes: bool = int(proposals.get("operations",{}).get("source_risk",0))>0
	var danger := _council_opening_port_warnings()
	var budget := BudgetPlan.forecast(campaign)
	var cash_tight: bool = int(budget["cash_due"])<int(budget["reserve"])
	var fuel_tight: bool = int(budget["resources"]["oil"])<int(budget["fleet_oil"]) or (prior_role=="operations" and int(campaign.economy.resources["oil"])<int(old["oil"]))
	var region_now: int = campaign._major_council_region_count()
	var coverage_loss: bool = not old.is_empty() and region_now<int(old["region"])
	var home_lost: bool = campaign.ports[int(campaign.goal["home"])]["owner"]!=campaign.side
	var yard := campaign.yard_review()
	var roles: Array[String] = []
	var title := ""
	var conflict := ""
	var answer := ""
	match campaign.side:
		"uk":
			title = "대서양의 빈자리"
			conflict = "작전: 필요한 항구에 배를 보내죠. / 군수: 그 배가 떠나면 출발지는 누가 맡습니까?"
			if home_lost or coverage_loss or not danger.is_empty():
				answer = "지금은 거점부터 다시 지켜야 합니다. 실제 항구 경보를 확인하고 보급·재배치를 검토하세요."
				roles = ["logistics","operations","finance"]
			else:
				answer = "출발지 공백이 남습니다. 보급·잔류도 비교하세요." if exposes else "당장 확인된 경보가 없다면 보급을 먼저 하거나, 현재 이동안을 비교할 수 있습니다."
				roles = ["operations","logistics","diplomacy"]
		"jp":
			title = "이번 출항과 다음 달 석유"
			conflict = "작전: 지금 움직여야 합니다. / 재정: 오늘 쓴 연료를 다음 달에도 쓸 수는 없습니다."
			if fuel_tight or cash_tight:
				answer = "이번 전망으로는 여유가 부족합니다. 예비금·유효한 수입안·현 위치 보급을 먼저 비교하세요."
				roles = ["finance","logistics","operations"]
			else:
				answer = "현재 잔고에선 출항과 예비금 중 선택할 수 있습니다. 입고가 확정된 것으로 계산하지 않습니다."
				roles = ["operations","finance","logistics"]
		"de":
			title = "대서양 확장과 수리 여력"
			conflict = "작전: 새 거점이 필요합니다. / 조선: 손상된 배를 계속 보내면 다음 달 쓸 전력이 줄어듭니다."
			if coverage_loss or proposals.get("shipyard",{}).get("action")=="repair":
				answer = "해역 확보가 줄었거나 수리가 필요한 함정이 있습니다. 먼저 전력을 회복하고 이동을 비교하세요."
				roles = ["shipyard","logistics","operations"]
			else:
				answer = "이동만으로 자국 항구가 늘지는 않습니다. 현 함대와 다음 달 조선 일정을 구분하세요."
				roles = ["operations","shipyard","finance"]
		"us":
			title = "인도된 전력과 태평양 거점"
			conflict = "조선: 인도된 배를 세면 됩니다. / 작전: 배가 들어왔다고 해역 조건이 달성된 것은 아닙니다."
			if campaign.council_plan.get("stage")=="delivered" or campaign.council_plan.get("stage")=="assigned":
				answer = "실제 인도 뒤에만 아래 장기 안건의 배치를 검토할 수 있습니다. 이후에는 해역과 소유 항구가 실제로 달라지는지 확인하세요."
				roles = ["operations","diplomacy","finance"]
			else:
				answer = "아직 인도되지 않은 함정은 현 전력에 넣지 않습니다. 기존 함대와 발주 일정 중 골라야 합니다."
				roles = ["shipyard","operations","diplomacy"]
		"fr":
			title = "남은 항구로 함대 재건"
			conflict = "내정: 부두와 세입부터 복구해야 합니다. / 조선: 수리와 발주를 미루면 전력 복원이 늦습니다."
			if home_lost or coverage_loss:
				answer = "잃은 항구는 투자 후보에서 빠집니다. 남은 거점 보급·수리부터 검토하세요."
				roles = ["logistics","shipyard","operations"]
			elif cash_tight or prior_role=="administration":
				answer = "이전 개발이나 월말 비용을 반영했습니다. 다음 달 잔고가 감당할 수 있을 때만 조선을 검토하세요."
				roles = ["finance","shipyard","operations"]
			else:
				answer = "수리·발주와 항구 투자 중 지금 지출할 곳을 고르세요."
				roles = ["administration","shipyard","logistics"]
		"it":
			title = "지중해 유지비와 거점"
			conflict = "작전: 해역을 넓혀야 합니다. / 내정: 지도가 넓어져도 항구를 유지할 돈이 없으면 소용없습니다."
			if cash_tight or coverage_loss:
				answer = "지출과 실제 거점 변동부터 확인하세요. 추가 이동 전에 예산과 보급을 비교할 수 있습니다."
				roles = ["finance","logistics","operations"]
			else:
				answer = "현재 자금으로 가능한 항구 개발과 이동을 비교하세요. 항구 개발은 해역 확보로 직접 계산되지 않습니다."
				roles = ["administration","operations","diplomacy"]
		"su":
			title = "연안 방위와 조선 일정"
			conflict = "군수: 연안을 지키는 함대부터 보급합시다. / 조선: 배를 받을 때까지 걸리는 턴도 고려해야 합니다."
			if home_lost or not danger.is_empty() or coverage_loss:
				answer = "실제 경보와 남은 거점에 우선 대응합니다. 발주만으로 당장 방위 전력이 생기지 않습니다."
				roles = ["logistics","operations","finance"]
			elif not yard["pending"].is_empty():
				answer = "건조 대기 중 %d건. 인도 전에는 새 배 대신 현재 함대의 보급·이동안을 검토하세요." % yard["pending"].size()
				roles = ["logistics","operations","finance"]
			else:
				answer = "현재 함대 보급과 지출 가능한 발주를 비교하세요."
				roles = ["shipyard","logistics","administration"]
	return {"title":title,"conflict":conflict,"answer":answer,"roles":roles,"warning":int(danger[0]["port"]) if not danger.is_empty() else -1}

func _foreign_civil_port_for(partner: String) -> int:
	var selected: int=int(foreign_council_ports.get(partner,-1))
	if selected>=0 and selected<campaign.ports.size() and campaign.ports[selected]["owner"]==partner:
		return selected
	var last: Dictionary=campaign.foreign_civil_cases.get(partner,{})
	var id: int=int(last.get("port",-1))
	if id>=0 and id<campaign.ports.size() and campaign.ports[id]["owner"]==partner:
		return id
	return campaign.ports.find_custom(func(port):return port["owner"]==partner)

func _choose_foreign_civil_port(partner: String, id: int, turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or campaign.turn!=turn or foreign_council_partner!=partner or id<0 or id>=campaign.ports.size() or campaign.ports[id]["owner"]!=partner:
		return
	foreign_council_ports[partner] = id
	var y := advisor_scroll.scroll_vertical
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _apply_neutral_council_request(quote: Dictionary, cancel: bool) -> bool:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or not _action_allowed():
		return false
	var ok: bool
	if cancel:
		ok = campaign.neutral_harbor.cancel(campaign,quote)
	else:
		if foreign_council_partner!=quote["host"] or _foreign_civil_port_for(foreign_council_partner)!=int(quote["port"]):
			return false
		ok = campaign.neutral_harbor.request(campaign,quote)
	if ok:
		advisor_result = "월말 보급 신청을 취소했습니다. 차감 없음." if cancel else "신청을 접수했습니다. 지급과 수령은 월말 결과에 따릅니다."
		_refresh_first_turn.call_deferred()
	return ok

func _review_neutral_council_request(quote: Dictionary, cancel: bool) -> void:
	var title := "월말 보급 신청 취소" if cancel else "중립항 월말 보급 신청"
	var terms := _port_name(int(quote["port"]))+" · "+_nation_name(str(quote["host"]))
	if cancel:
		terms += "\n기존 신청을 없앱니다. 차감은 없으며 다른 항구를 고를 수 있습니다."
	else:
		terms += "\n식량 %s 신청 · 실제 수령 시 %d백만\n지금은 차감하지 않습니다. 월말에 항구의 자국 비축분과 접수 한도, 다른 나라의 신청 및 기항권을 다시 확인합니다." % [_tonnes(quote["food"]),quote["fee"]]
	_open_civic_review(title,terms,_apply_neutral_council_request.bind(quote.duplicate(true),cancel),advisor_dialog)

func _open_neutral_follow_port(port: int, turn: int, retry: bool = false) -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or turn!=campaign.turn or port<0 or port>=campaign.ports.size():
		return
	var host: String=campaign.ports[port]["owner"]
	if host==campaign.side or not campaign.participants.has(host):
		return
	foreign_council_ports[host]=port
	foreign_council_partner=host
	if retry:
		var quote: Dictionary=campaign.neutral_harbor.terms(campaign,port)
		if not quote.has("error"):
			_review_neutral_council_request(quote,false)
			return
	_refresh_first_turn.call_deferred()

func _neutral_follow_alternate(latest: Dictionary) -> int:
	var best := -1
	var rank := -1
	for p: Dictionary in campaign.ports:
		var host: String=p["owner"]
		if host==campaign.side or host==latest["host"] or not campaign.ai.economies.has(host) or campaign.diplomacy.relation(campaign.side,host)!="peace":
			continue
		var id: int=p["id"]
		var active: bool=campaign.government.active_civil_access(campaign,id)
		var score := -1
		if active:
			var q: Dictionary=campaign.neutral_harbor.terms(campaign,id)
			if not q.has("error"): score=300
		else:
			var direct: Dictionary=campaign.government.civil_access_quote(campaign,id)
			if not direct.has("error"): score=200
			elif not _neutral_mediator(id).is_empty(): score=100
		if score<0: continue
		score+=int(p["size"])-floori(float(p.get("damage",0))/25.0)
		if score>rank:
			rank=score
			best=id
	return best

func _neutral_mediator(port: int) -> String:
	var host: String=campaign.ports[port]["owner"]
	if campaign.government.civil_affinity(campaign,host)>=campaign.government.CIVIL_AFFINITY_MIN:
		return ""
	for n: String in campaign.participants:
		if not campaign.neutral_harbor.previous_broker_blocked(campaign,port,n) and campaign.government.civil_mediator_available(campaign,host,n):
			return n
	return ""

func _apply_neutral_follow(action: String, data: Dictionary, turn: int) -> bool:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or not _action_allowed() or turn!=campaign.turn:
		return false
	var ok := false
	match action:
		"hold": ok=campaign.neutral_harbor.hold(campaign,turn)
		"mediate":
			if data.get("owner")==foreign_council_partner and data.get("port")==_foreign_civil_port_for(foreign_council_partner):
				ok=campaign.neutral_harbor.request_mediation(campaign,data)
		"cancel": ok=campaign.neutral_harbor.cancel_mediation(campaign,data)
	if ok:
		advisor_result={"hold":"비축 사용으로 기록했습니다. 신청·지출 없음.","mediate":"주선 요청을 기록했습니다. 다음 회의에서 응답을 확인하세요.","cancel":"주선 요청을 취소했습니다. 차감 없음."}[action]
		_refresh_first_turn.call_deferred()
	return ok

func _review_neutral_follow(action: String, data: Dictionary, turn: int) -> void:
	var titles := {"hold":"이번 달은 비축 사용","mediate":"민간 기항 주선 요청","cancel":"주선 요청 취소"}
	var terms := "새 보급을 신청하지 않습니다. 추가 입고와 지출 모두 없습니다."
	if action=="mediate":
		terms="%s가 %s에 %s 민간 기항을 주선합니다.
지금은 차감하지 않습니다. 월말 체결 때만 %d백만(공급국 %d · 주선국 %d)을 지급합니다.
두 나라의 관계와 예비금에 따라 거절될 수 있습니다. 이번 달 식량은 받지 않으며, 기항이 승인되면 다음 회의에서 따로 신청합니다." % [_nation_name(data["mediator"]),_nation_name(data["owner"]),_port_name(data["port"]),data["fee"],campaign.government.CIVIL_ACCESS_FEE,campaign.government.CIVIL_MEDIATION_FEE]
	elif action=="cancel":
		terms="주선 요청을 철회합니다. 지급되지 않습니다."
	_open_civic_review(titles[action],terms,_apply_neutral_follow.bind(action,data.duplicate(true),turn),advisor_dialog)

func _neutral_follow_button(parent: Control, label: String, call: Callable, id: String) -> Button:
	var b := _button(parent,label,call)
	b.name=id
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	return b

func _review_neutral_broker_retry(port: int, broker: String, turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or turn!=campaign.turn or not _action_allowed():
		return
	var deal: Dictionary=campaign.neutral_harbor.mediation_terms(campaign,port,broker)
	if deal.has("error"):
		return
	foreign_council_partner=deal["owner"]
	foreign_council_ports[foreign_council_partner]=port
	_review_neutral_follow("mediate",deal,turn)

func _render_neutral_reply_options(parent: VBoxContainer, answer: Dictionary, turn: int) -> void:
	if not campaign.neutral_harbor.reply_failed(campaign) or not campaign.neutral_harbor.pending.is_empty() or not campaign.neutral_harbor.mediation_pending.is_empty():
		return
	var panel := _paper(parent,Color("#294651"),true)
	panel.name="NeutralMediationFollow"
	_display_heading(_label(panel,"주선이 무산됐습니다. 다음 수는?"),15)
	var port: int=answer["port"]
	var broker:=_neutral_mediator(port) if campaign.ports[port]["owner"]==answer["host"] else ""
	var terms: Dictionary=campaign.neutral_harbor.mediation_terms(campaign,port,broker)
	var retry:=_neutral_follow_button(panel,"다른 주선국과 재협의"+(" · "+_nation_name(broker) if not broker.is_empty() else ""),_review_neutral_broker_retry.bind(port,broker,turn),"NeutralReplyRetry")
	retry.disabled=terms.has("error")
	_label(panel,"재협의: 체결 시 %d백만, 식량은 별도." % int(terms["fee"]) if not retry.disabled else "재협의 불가: "+("공급국이 바뀌었습니다." if campaign.ports[port]["owner"]!=answer["host"] else str(terms["error"])))
	var fallback := -1
	var fallback_error := "이전 주선국에 현재 유효한 기항권이 없습니다."
	for p: Dictionary in campaign.ports:
		if p["owner"]!=answer["mediator"]: continue
		var id: int=p["id"]
		if not campaign.government.active_civil_access(campaign,id): continue
		var q: Dictionary=campaign.neutral_harbor.terms(campaign,id)
		if not q.has("error"):
			fallback=id
			break
		fallback_error=str(q["error"])
	var supply:=_neutral_follow_button(panel,_nation_name(answer["mediator"])+" 항구로 보급 전환"+(" · "+_port_name(fallback) if fallback>=0 else ""),_open_neutral_follow_port.bind(fallback,turn,true),"NeutralReplyFallback")
	supply.disabled=fallback<0
	_label(panel,"기존 기항권 사용 · 실제 수령 시 %d백만 · 다른 신청국과 같은 배분" % campaign.government.CIVIL_SUPPLY_FEE if fallback>=0 else "보급 전환 불가: "+fallback_error)
	var hold:=_neutral_follow_button(panel,"이번 달 비축 사용 · 추가 지출 0",_review_neutral_follow.bind("hold",{},turn),"NeutralReplyHold")
	hold.disabled=campaign.neutral_harbor.follow.get("month")==turn and campaign.neutral_harbor.follow.get("action")=="hold"

func _render_neutral_three_turns(parent: VBoxContainer, turn: int) -> void:
	var rows: Array[Dictionary]=campaign.neutral_harbor.recent_history(turn)
	if rows.is_empty(): return
	var panel := _paper(parent,Color("#30504f"),true)
	panel.name="NeutralThreeTurnLedger"
	_display_heading(_label(panel,"최근 3턴 민간 기항·보급 결산"),15)
	var paid := 0
	var food := 0
	var labels := {"retry":"같은 항구 재신청","switch":"대체 공급 신청","hold":"비축 사용","mediate":"기항 주선","renegotiate":"다른 주선국과 재협의"}
	for month: int in range(maxi(1,turn-3),turn):
		var at:=rows.find_custom(func(row):return row["month"]==month)
		if at<0:
			_label(panel,"%d턴 · 기록 없음" % month)
			continue
		var row: Dictionary=rows[at]
		paid+=int(row["access"])+int(row["supply"])
		food+=int(row["food"])
		var choice: String=labels.get(row["action"],"기항·보급 처리")
		var result: Array[String]=[]
		if row["broker"]!="": result.append(campaign.neutral_harbor.mediation_status(row["broker"]))
		if row["delivery"]!="": result.append(campaign.neutral_harbor.status_text(row["delivery"]))
		_label(panel,"%d턴 · %s%s
실제 입고 %s · 기항 %d / 식량 %d백만" % [month,choice,(" · "+" / ".join(result)) if not result.is_empty() else "",_tonnes(row["food"]),row["access"],row["supply"]])
	_label(panel,"3턴 합계 · 실제 입고 %s · 실제 지출 %d백만" % [_tonnes(food),paid]).name="NeutralThreeTurnTotal"

func _render_neutral_council_report(parent: VBoxContainer) -> void:
	var pending: Dictionary=campaign.neutral_harbor.pending
	var latest: Dictionary=campaign.neutral_harbor.report
	if not latest.is_empty():
		var outcome := _paper(parent,Color("#30504f"),true)
		outcome.name = "NeutralHarborOutcome"
		_display_heading(_label(outcome,"중립항 월말 실제 결과"),15)
		_label(outcome,"%d턴 · %s / %s · %s" % [latest["month"],_nation_name(latest["host"]),_port_name(latest["port"]),campaign.neutral_harbor.status_text(latest["status"])])
		_label(outcome,"실제 식량 %s · 지급 %d백만 · 같은 항구의 다른 신청 %d건" % [_tonnes(latest["food"]),latest["paid"],latest["others"]]).name = "NeutralHarborActual"
	var turn: int=campaign.turn
	var choice: Dictionary=campaign.neutral_harbor.follow
	var mediation: Dictionary=campaign.neutral_harbor.mediation_pending
	var answer: Dictionary=campaign.neutral_harbor.mediation_result
	if not answer.is_empty():
		var reply := _paper(parent,Color("#30504f"),true)
		reply.name="NeutralMediationAnswer"
		_display_heading(_label(reply,"제3국 주선 · 실제 회신"),15)
		_label(reply,"%d턴 · %s → %s / %s · %s · 지급 %d백만" % [answer["month"],_nation_name(answer["mediator"]),_nation_name(answer["host"]),_port_name(answer["port"]),campaign.neutral_harbor.mediation_status(answer["status"]),answer["paid"]])
		if answer["status"]=="approved" and campaign.government.active_civil_access(campaign,answer["port"]):
			_neutral_follow_button(reply,"승인된 항구에서 식량 신청 보기",_open_neutral_follow_port.bind(answer["port"],turn),"NeutralMediationSupply")
		_render_neutral_reply_options(parent,answer,turn)
	if not mediation.is_empty():
		var waiting := _paper(parent,Color("#30504f"),true)
		_label(waiting,"%s 주선 → %s · 월말 회신 대기 · 아직 지급 없음" % [_nation_name(mediation["mediator"]),_port_name(mediation["port"])])
		_neutral_follow_button(waiting,"주선 요청 취소",_review_neutral_follow.bind("cancel",mediation,turn),"NeutralMediationCancel")
	if choice.get("month",-1)>=turn-1 and choice.get("action")=="hold":
		_label(parent,"%d턴 회의 결정 · 비축 사용 · 보급 신청·지급 없음" % choice["month"]).name="NeutralFollowHoldRecord"
	if campaign.neutral_harbor.latest_failure(campaign) and pending.is_empty() and mediation.is_empty():
		var compare := _paper(parent,Color("#30504f"),true)
		compare.name="NeutralFollowChoices"
		_display_heading(_label(compare,"미수령 뒤, 이번 달 어떻게 할까요?"),15)
		_label(compare,"보급참모: 기존 기항권이 아직 유효하면 다시 신청할 수 있습니다. 다만 같은 항구에서 또 밀릴 수 있습니다.")
		_label(compare,"외교참모: 다른 공급국을 알아보죠. 직접 협정이 막히면 주선을 요청할 수 있지만, 이번 달 입고는 포기해야 합니다.")
		var q: Dictionary=campaign.neutral_harbor.terms(campaign,latest["port"])
		var retry:=_neutral_follow_button(compare,"같은 항구 재신청 · 수령 시 %d백만" % campaign.government.CIVIL_SUPPLY_FEE,_open_neutral_follow_port.bind(latest["port"],turn,true),"NeutralFollowRetry")
		retry.disabled=q.has("error") or campaign.ports[latest["port"]]["owner"]!=latest["host"]
		if retry.disabled:
			_label(compare,"재신청 불가: "+(str(q["error"]) if q.has("error") else "공급국이 바뀌었습니다."))
		var alternate:=_neutral_follow_alternate(latest)
		var switch:=_neutral_follow_button(compare,"다른 공급국 보기"+(" · "+_port_name(alternate) if alternate>=0 else ""),_open_neutral_follow_port.bind(alternate,turn),"NeutralFollowSwitch")
		switch.disabled=alternate<0
		if alternate<0:
			_label(compare,"현재 조건에 맞는 다른 공급국이 없습니다.")
		elif campaign.government.active_civil_access(campaign,alternate):
			_label(compare,"다른 공급국: 기항권 있음 · 수령 시에만 %d백만" % campaign.government.CIVIL_SUPPLY_FEE)
		elif campaign.government.civil_access_quote(campaign,alternate).has("error"):
			_label(compare,"다른 공급국: 주선 체결 시 %d백만 · 식량 별도" % (campaign.government.CIVIL_ACCESS_FEE+campaign.government.CIVIL_MEDIATION_FEE))
		else:
			_label(compare,"다른 공급국: 새 기항권 %d백만 · 식량 별도" % campaign.government.CIVIL_ACCESS_FEE)
		var mediated := -1
		for p: Dictionary in campaign.ports:
			var id: int=p["id"]
			var broker:=_neutral_mediator(id)
			if not broker.is_empty() and not campaign.neutral_harbor.mediation_terms(campaign,id,broker).has("error"):
				mediated=id
				break
		if mediated>=0:
			_neutral_follow_button(compare,"제3국 주선 조건 보기 · "+_port_name(mediated),_open_neutral_follow_port.bind(mediated,turn),"NeutralFollowMediate")
		var hold:=_neutral_follow_button(compare,"이번 달 비축 사용 · 추가 지출 0",_review_neutral_follow.bind("hold",{},turn),"NeutralFollowHold")
		hold.disabled=choice.get("month")==turn and choice.get("action")=="hold"
	if not pending.is_empty():
		var wait_card := _paper(parent,Color("#30504f"),true)
		wait_card.name = "NeutralHarborPending"
		_label(wait_card,"이번 달 접수 중 · %s %s · 차감 없음 · 입고 전망에는 미반영" % [_port_name(pending["port"]),_tonnes(pending["food"])])
		_button(wait_card,"신청 취소 · 다른 항구 선택 가능",_review_neutral_council_request.bind(pending.duplicate(true),true)).name = "NeutralHarborCancel"
	_render_neutral_three_turns(parent,turn)

func _render_neutral_council_request(parent: VBoxContainer, port: int) -> void:
	var quote: Dictionary=campaign.neutral_harbor.terms(campaign,port)
	var button := _button(parent,"월말 경쟁 보급 신청 조건 보기",_review_neutral_council_request.bind(quote.duplicate(true),false))
	button.name = "NeutralHarborRequest"
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.disabled = quote.has("error")
	if quote.has("error"):
		_label(parent,str(quote["error"]))
	else:
		_label(parent,"즉시 민간 보급과 달리 월말에 배분됩니다. 이번 달에는 두 방식 중 한 번만 수령할 수 있습니다.")

func _render_foreign_civil_council(panel: VBoxContainer, partner: String) -> void:
	var detail := _paper(panel,Color("#294651"),true)
	detail.name = "ForeignCivilCouncil"
	_display_heading(_label(detail,"민간 기항·보급"),15)
	var old: Dictionary=campaign.foreign_civil_cases.get(partner,{})
	if not old.is_empty():
		var original: int=int(old["port"])
		var line: String
		if campaign.government.active_civil_access(campaign,original):
			line = "%s · %d턴 만료, %d턴 남음" % [_port_name(original),old["until"],int(old["until"])-campaign.turn]
		elif campaign.ports[original]["owner"]!=partner:
			line = "%s · 항구 소유국이 바뀌어 협정 종료" % _port_name(original)
		elif campaign.diplomacy.relation(campaign.side,partner)!="peace":
			line = "%s · 평화 관계가 끝나 협정 종료" % _port_name(original)
		else:
			line = "%s · 기존 협정 종료. 현재 조건으로 다시 신청할 수 있습니다." % _port_name(original)
		_label(detail,line).name = "ForeignCivilPrevious"
		if old["action"]=="supply":
			_label(detail,"%d턴 실제 수령 · 식량 %s · 지급 %d백만" % [old["last"],_tonnes(int(old["food"])),old["fee"]]).name = "ForeignCivilSupplyActual"
	var selected := _foreign_civil_port_for(partner)
	if selected<0:
		_label(detail,"이 상대국의 현재 보유 항구가 없어 기항을 신청할 수 없습니다.")
		return
	var picker := OptionButton.new()
	picker.name = "ForeignCivilPort"
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ports: Array[int] = []
	for port: Dictionary in campaign.ports:
		if port["owner"]!=partner:
			continue
		var id: int=int(port["id"])
		picker.add_item(_port_name(id))
		if id==selected:
			picker.select(ports.size())
		ports.append(id)
	detail.add_child(picker)
	var turn: int=campaign.turn
	picker.item_selected.connect(func(index: int):_choose_foreign_civil_port(partner,ports[index],turn))
	var active: bool=campaign.government.active_civil_access(campaign,selected)
	var kind := "civil_supply" if active else "civil_access"
	var quote := _foreign_council_choice(partner,kind)
	if not quote.is_empty():
		var title := _foreign_council_title(kind)
		var button := _button(detail,title+" 조건 보기",_review_foreign_council_choice.bind(quote.duplicate(true)))
		button.name = "ForeignCouncil_"+kind
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = quote.has("error")
		if quote.has("error"):
			_label(detail,str(quote["error"]))
		elif active:
			_label(detail,"기존 기항권 사용 · 식량 %s / %d백만 · 자동 보급 아님" % [_tonnes(int(quote["civil"]["food"])),quote["cost"]])
		else:
			_label(detail,"%d백만 · %d턴까지 식량 보급을 별도로 신청할 수 있습니다." % [quote["cost"],quote["civil"]["until"]])
	if active:
		_render_neutral_council_request(detail,selected)
	elif campaign.neutral_harbor.latest_failure(campaign) or campaign.neutral_harbor.reply_failed(campaign):
		var broker:=_neutral_mediator(selected)
		if not broker.is_empty():
			var deal: Dictionary=campaign.neutral_harbor.mediation_terms(campaign,selected,broker)
			var mediation_b:=_neutral_follow_button(detail,"%s에 기항 주선 요청" % _nation_name(broker),_review_neutral_follow.bind("mediate",deal,turn),"NeutralMediation")
			mediation_b.disabled=deal.has("error")
			if deal.has("error"):
				_label(detail,str(deal["error"]))
			else:
				_label(detail,"다음 회의 회신 · 체결 시에만 %d백만 · 식량 별도" % deal["fee"])
	_label(detail,"민간 기항은 항구 소유·동맹·함대 이동·해역 확보 권한을 주지 않습니다.")

func _foreign_council_choice(partner: String, kind: String) -> Dictionary:
	if playtest_session or not campaign.foreign_council_enabled() or partner==campaign.side or not campaign.participants.has(partner) or not _action_allowed():
		return {}
	var relation: String = campaign.diplomacy.relation(campaign.side,partner)
	var quote := {"partner":partner,"action":kind,"relation":relation,"turn":campaign.turn}
	if kind.begins_with("pause_") or kind.begins_with("resume_"):
		var resource := kind.get_slice("_",1)
		if resource not in ["food","steel","parts"]: return {}
		var contract: Dictionary = campaign.foreign_council_contracts(partner).get(resource,{})
		if contract.is_empty(): return {}
		var i: int = campaign.foreign_council_route_index(partner,contract)
		if i<0: return {}
		var route: Dictionary = campaign.trade.routes[i]
		var resume := kind.begins_with("resume_")
		if bool(route.get("paused",false))!=resume: return {}
		quote["route"]=route.duplicate(true)
		if resume and (not relation in ["ally","peace","truce"] or campaign.ports[int(route["origin"])]["owner"]!=campaign.side or campaign.ports[int(route["destination"])]["owner"]!=partner):
			quote["error"]="현재 관계나 항구 소유권으로 이 노선을 재개할 수 없습니다."
		return quote
	match kind:
		"treaty":
			var reason: String = campaign.government.treaty_blocker(campaign,partner)
			if not reason.is_empty():
				quote["error"] = "이미 통상협정이 있습니다." if reason=="treaty_exists" else ("교전 중이거나 교역 가능한 관계가 아닙니다." if reason=="trade_relation" else "통상협정 조건이나 자금이 부족합니다.")
			elif campaign.government.used.get("diplomacy",0)==campaign.turn:
				quote["error"] = "이번 달 외교 명령을 이미 집행했습니다."
			quote["cost"] = 30
			quote["balance"] = campaign.economy.gold-30
		"peace","extend":
			var certified: Dictionary = campaign.government.settlement_quote(campaign,partner,kind)
			if certified.has("error"):
				quote["error"] = certified["error"]
			else:
				quote["settlement"] = certified
				quote["cost"] = certified["cost"]
				quote["balance"] = certified["balance"]
		"oil":
			if not relation in ["ally","truce","peace"]:
				quote["error"] = "교전 또는 비협력 관계로 석유 수입로를 열 수 없습니다."
			else:
				var offer := BudgetPlan.oil_route(campaign,BudgetPlan.forecast(campaign),partner)
				if offer.is_empty():
					quote["error"] = "현재 열 수 있는 수입로가 없습니다. 기존 가동 노선, 예비금·상대 재고·항구·노선 한도를 확인하세요."
				else:
					quote["terms"] = offer
		"food_import","steel_import","parts_import":
			var offer := _foreign_supply_council_terms(partner,kind.trim_suffix("_import"))
			if offer.is_empty():
				quote["error"]="현 원천·예비금·항구로는 이번 달 입고가 확인되지 않습니다."
			else:
				quote["terms"]=offer
		"civil_access","civil_supply":
			var id := _foreign_civil_port_for(partner)
			var rules: Dictionary = campaign.government.civil_access_quote(campaign,id,kind=="civil_supply")
			if rules.has("error"):
				quote["error"] = rules["error"]
			else:
				quote["civil"] = rules
				quote["cost"] = rules["fee"]
				quote["balance"] = campaign.economy.gold-int(rules["fee"])
		"pause","resume":
			var tracked: Dictionary = campaign.foreign_council_cases.get(partner,{})
			var i: int = campaign.foreign_council_route_index(partner,tracked)
			if tracked.get("action")!="oil" or i<0:
				return {}
			var exact: Dictionary = campaign.trade.routes[i]
			if bool(exact.get("paused",false))!=(kind=="resume"):
				return {}
			quote["route"] = exact.duplicate(true)
			if kind=="resume" and (not relation in ["ally","peace","truce"] or campaign.ports[int(exact["origin"])]["owner"]!=campaign.side or campaign.ports[int(exact["destination"])]["owner"]!=partner):
				quote["error"] = "현재 관계 또는 항구 소유권으로 이 노선을 재개할 수 없습니다."
		_:
			return {}
	return quote

func _apply_foreign_council_choice(quote: Dictionary) -> bool:
	var partner: String = quote["partner"]
	var kind: String = quote["action"]
	if not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or foreign_council_partner!=partner:
		return false
	if quote.has("error") or quote!=_foreign_council_choice(partner,kind):
		return false
	var before:Dictionary=campaign.monthly_snapshot()
	var before_goals:Array=campaign.victory.council_progress(campaign)["rows"]
	var ok := false
	var material_control := kind.begins_with("pause_") or kind.begins_with("resume_")
	match ("material_control" if material_control else kind):
		"material_control":
			var contract: Dictionary=campaign.foreign_council_contracts(partner).get(kind.get_slice("_",1),{})
			var i: int=campaign.foreign_council_route_index(partner,contract)
			ok=i>=0 and campaign.trade.toggle_route(i)
		"treaty": ok = campaign.government.treaty(campaign,partner)
		"peace","extend": ok = campaign.government.confirm_settlement(campaign,quote["settlement"])
		"oil","food_import","steel_import","parts_import":
			var route: Dictionary = quote["terms"]["route"]
			ok = campaign.trade.add_route(campaign.side,partner,route["resource"],route["quantity"],"buy",route["origin"],route["destination"],campaign.ports,campaign.diplomacy)
		"civil_access","civil_supply":
			var before_food: int=campaign.economy.resources["food"]
			ok = campaign.government.confirm_civil_access(campaign,quote["civil"])
			if ok:
				campaign.record_foreign_civil_case(quote["civil"],int(campaign.economy.resources["food"])-before_food)
		"pause","resume":
			var i: int = campaign.foreign_council_route_index(partner,campaign.foreign_council_cases[partner])
			ok = i>=0 and campaign.trade.toggle_route(i)
	if ok and not material_control and not kind in ["pause","resume","civil_access","civil_supply"]:
		campaign.record_foreign_council_action(partner,"supply" if kind.ends_with("_import") else kind,quote["relation"],quote.get("terms",{}).get("route",{}),quote.get("terms",{}))
		if kind=="treaty": campaign.record_economic_council_choice("treaty",partner)
	if ok:
		var title:String=_nation_name(partner)+" · "+_foreign_council_title(kind)
		var expected:String="협정 체결 · 물자 노선 별도 확인" if kind=="treaty" else ("노선 등록 · 입고 및 지급은 월말 확인" if kind=="oil" or kind.ends_with("_import") else "현재 조건과 다음 월말 효과를 구분")
		campaign.record_council_dispatch(title,expected,before,{"role":"diplomacy","expected":expected,"goal_checked":true,"goals":_council_goal_changes(before_goals,campaign.victory.council_progress(campaign)["rows"])})
		advisor_result = "명령 집행 완료 · "+_nation_name(partner)+" · "+_foreign_council_title(kind)+" 집행."+(" 실제 처리 결과는 민간 기항 카드에 기록했습니다." if kind in ["civil_access","civil_supply"] else " 상대의 다음 월말 결과는 확정되지 않았습니다.")
		_refresh_first_turn.call_deferred()
	return ok

func _foreign_council_title(kind: String) -> String:
	if kind.begins_with("pause_") or kind.begins_with("resume_"):
		return _foreign_material_name(kind.get_slice("_",1))+(" 수입로 재개" if kind.begins_with("resume_") else " 수입로 일시중단")
	return {"treaty":"통상협정","peace":"평화 협정","extend":"휴전 갱신","oil":"석유 수입로","pause":"수입로 일시중단","resume":"수입로 재개","civil_access":"민간 기항 협정","civil_supply":"민간 식량 보급","food_import":"식량 정기 수입로","steel_import":"철강 정기 수입로","parts_import":"부품 정기 수입로","supply":"물자 정기 수입로"}.get(kind,kind)

func _treaty_preview_lines(peer:String) -> PackedStringArray:
	var lines:=PackedStringArray()
	var preview:=BudgetPlan.treaty_trade_preview(campaign,peer)
	if preview.is_empty():
		lines.append("현재 통상협정 조건을 충족하지 않아 비교할 수 없습니다.")
		return lines
	lines.append("보류 / 협정만: 월말 자금 %d / %d백만 · 예비금 %d백만" % [preview["held_cash"],preview["treaty_cash"],preview["reserve"]])
	lines.append("유효기간: 자동 만료일 없는 협정(관계 악화 시 교역 중단). 개별 노선 역시 월 단위 정산이며 중지·삭제 가능. 노선 등록은 별도 확정.")
	lines.append("협정은 일회 30백만. 상대의 실제 수요·자금 및 자국 비축 여유가 있으면 월말 잉여 물자 수출(최대 800톤), 대금이 발생합니다. 자동 구매·수입 보장은 없습니다." if campaign.strategic_balance_enabled else "협정은 30백만 일회 지출이며 교역 노선·입고·수입을 자동 보장하지 않습니다.")
	if campaign.strategic_balance_enabled:
		var possible:Dictionary=campaign.StrategicBalance.treaty_quote(campaign,peer)
		if possible.is_empty():lines.append("현재 재고·수요 기준 협정 수출 예상 수입 0백만 · 다음 월말 다시 확인")
		else:
			var income:int=int(possible["cash"])
			lines.append("현재 조건 추정 · %s 수출 가능 %s · 수입 0~%d백만 / 협정비 단순 회수 최소 약 %d개월 (동일 실적 가정, 미보장)" % [RES[possible["resource"]],_tonnes(possible["amount"]),income,ceili(30.0/income)])
			lines.append("실제 수요·비축·상대 재정·다른 협정의 월간 공급 한도에 따라 수입이 달라집니다.")
	for offer:Dictionary in preview["offers"]:
		lines.append("%s 별도 계약: 신청 %s / 예상 입고 %s · 100톤당 %d백만 · 예상 지급 %d · 월말 자금 %d백만" % [RES[offer["resource"]],_tonnes(offer["quantity"]),_tonnes(offer["delivered"]),offer["price"],offer["paid"],offer["cash_due"]])
	if preview["offers"].is_empty():lines.append("현 조건에서 별도로 검토할 수 있는 부족 물자 계약 없음 · 보류하면 30백만 보존.")
	else:lines.append("각 계약을 하나씩 선택했을 때의 독립 예상치입니다. 현재 관계에서도 가능한 계약이며 합산하거나 실제 입고로 간주할 수 없습니다.")
	return lines

func _review_foreign_council_choice(quote: Dictionary) -> void:
	if quote!=_foreign_council_choice(quote["partner"],quote["action"]) or quote.has("error"):
		return
	var title := _foreign_council_title(quote["action"])
	var terms := _nation_name(quote["partner"])+" · "+title
	if quote.has("cost"):
		terms += "\n지급 %d백만 · 집행 후 자금 %d백만" % [quote["cost"],quote["balance"]]
	if quote.has("settlement"):
		var q: Dictionary=quote["settlement"]
		terms += "\n상대 동의 조건 충족 · 기존 휴전 %d턴 남음" % q["remaining"]
	elif quote.has("civil"):
		var civic: Dictionary=quote["civil"]
		terms += "\n%s · %d턴 만료 · 군함 이동이나 영유권과 별개입니다." % [_port_name(int(civic["port"])),civic["until"]]
		if civic["supply"]:
			terms += "\n이번 달 식량 %s를 실제 수령합니다." % _tonnes(int(civic["food"]))
	elif quote["action"]=="treaty":
		terms += "\n"+"\n".join(_treaty_preview_lines(str(quote["partner"])))
	elif quote["action"]=="oil" or str(quote["action"]).ends_with("_import"):
		terms += "\n자동 만료일 없는 월별 노선 · 직접 중지/삭제 가능\n계약 %s · 예상 입고 %s · 100톤당 %d백만\n지금 결제하지 않으며 월말 실제 입고는 달라질 수 있습니다." % [_tonnes(quote["terms"]["route"]["quantity"]),_tonnes(quote["terms"]["delivered"]),quote["terms"]["price"]]
		if str(quote["action"]).ends_with("_import"):
			terms += "\n예상 지급 %d백만 · 실제 입고량만큼 상대국 재고가 줄고 상대국은 대금을 받습니다. 가용 노선 1개를 사용합니다." % (int(quote["terms"]["delivered"])*int(quote["terms"]["price"]))
	else:
		terms += "\n다음 월말 정산부터 적용합니다. 이전 실제 정산은 바뀌지 않습니다."
	_open_civic_review(title,terms,_apply_foreign_council_choice.bind(quote.duplicate(true)),advisor_dialog)

func _oil_reason_text(actual: Dictionary) -> String:
	var notes: Array[String]=[]
	if int(actual.get("oil_crowding",0))>0: notes.append("타국 주문으로 "+_tonnes(actual["oil_crowding"])+" 감소")
	if int(actual.get("oil_reserve",0))>0: notes.append("공급국 비축으로 "+_tonnes(actual["oil_reserve"])+" 제외")
	if int(actual.get("oil_cash",0))>0: notes.append("우리 예비금 기준으로 "+_tonnes(actual["oil_cash"])+" 제외")
	if notes.is_empty() and int(actual.get("oil_rivals",0))>0: notes.append("타국도 신청했으나 입고에 영향 없음")
	return " · ".join(notes)

func _oil_option_line(quote: Dictionary) -> String:
	return "예상 입고 %s · 지출 %d백만 · 월말 석유 %s / 자금 %d백만" % [_tonnes(quote["arrival"]),quote["paid"],_tonnes(quote["oil"]),quote["cash"]]

func _apply_oil_council_decision(action: String, reviewed: Dictionary) -> bool:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or not _action_allowed():
		return false
	var index: int=int(reviewed["index"])
	if BudgetPlan.oil_comparison(campaign,index)!=reviewed: return false
	var original: Dictionary=reviewed["route"]
	if action=="keep":
		var paused: bool=original.get("paused",false)
		if paused and (not reviewed["resume_ok"] or not campaign.trade.toggle_route(index)): return false
		campaign.record_economic_council_choice("resume" if paused else "keep",original["partner"])
		if campaign.foreign_council_route_index(original["partner"],campaign.foreign_council_cases.get(original["partner"],{}))!=index:
			campaign.record_foreign_council_action(original["partner"],"oil",campaign.diplomacy.relation(campaign.side,original["partner"]),original)
		advisor_result="석유 노선을 재개했습니다. 이번 월말부터 적용합니다." if paused else "기존 석유 계약을 유지합니다. 실제 월말 입고와 상대국 반응을 다음 회의에 올립니다."
	elif action=="hold":
		if not original.get("paused",false) and not campaign.trade.toggle_route(index): return false
		campaign.record_economic_council_choice("hold",original["partner"])
		if campaign.foreign_council_route_index(original["partner"],campaign.foreign_council_cases.get(original["partner"],{}))!=index:
			campaign.record_foreign_council_action(original["partner"],"oil",campaign.diplomacy.relation(campaign.side,original["partner"]),original)
		advisor_result="기존 노선을 일시중단했습니다. 다른 노선은 그대로이며 월말 자동 구매하지 않습니다."
	elif action=="alternate" and not reviewed["alternate"].is_empty():
		var next: Dictionary=reviewed["alternate"]["route"].duplicate(true)
		campaign.trade.routes[index]=next
		campaign.trade.last.clear()
		foreign_council_partner=next["partner"]
		campaign.record_economic_council_choice("alternate",next["partner"],original["partner"])
		campaign.record_foreign_council_action(next["partner"],"oil",campaign.diplomacy.relation(campaign.side,next["partner"]),next)
		advisor_result="공급국을 변경했습니다. 지금은 결제하지 않으며 실제 입고와 지출은 월말에 정산합니다."
	else:
		return false
	_refresh_first_turn.call_deferred()
	return true

func _review_oil_council_decision(action: String, reviewed: Dictionary) -> void:
	var detail: Dictionary=reviewed.get(action,{})
	if detail.is_empty(): return
	var title: String={"keep":"석유 계약 재개" if reviewed["route"].get("paused",false) else "기존 석유 계약 유지","alternate":"다른 석유 공급국으로 전환","hold":"이번 달 석유 수입 보류"}[action]
	var terms := _oil_option_line(detail)+"\n지금은 차감하지 않습니다. 기존 다른 노선은 건드리지 않습니다."
	if action=="alternate":
		terms+="\n"+_nation_name(reviewed["route"]["partner"])+" → "+_nation_name(detail["route"]["partner"])
	elif action=="hold":
		terms+="\n노선을 일시중단합니다. 다음 회의에서 직접 재개할 수 있습니다."
	_open_civic_review(title,terms,_apply_oil_council_decision.bind(action,reviewed.duplicate(true)),advisor_dialog)

func _followup_oil_route(partner: String, follow: Dictionary) -> int:
	if follow.get("partner")!=partner or follow.get("material")!="oil" or follow.get("month")!=campaign.turn-1:
		return -1
	var exact: Dictionary=follow.get("contract",follow.get("shortfall",{}))
	if exact.is_empty(): return -1
	return campaign.foreign_council_route_index(partner,exact)

func _render_oil_competition_council(parent: VBoxContainer, partner: String, recent: bool = false) -> bool:
	var follow: Dictionary=_selected_headquarters_followup(partner) if recent else {}
	var index := _followup_oil_route(partner,follow)
	if index<0:
		index=campaign.trade.routes.find_custom(func(r):return r["partner"]==partner and r["resource"]=="oil" and r["direction"]=="buy" and not r.get("paused",false))
	if recent and index<0:
		index=campaign.trade.routes.find_custom(func(r):return r["partner"]==partner and r["resource"]=="oil" and r["direction"]=="buy")
	if index<0: return false
	var review:=BudgetPlan.oil_comparison(campaign,index)
	if review.is_empty(): return false
	var panel:=_paper(parent,Color("#294651"),true)
	panel.name="OilCompetitionCouncil"
	_display_heading(_label(panel,"다음 선택 · 세 참모 의견" if recent else "석유 수입 · 세 참모의 선택"),15)
	var route: Dictionary=review["route"]
	var paused: bool=route.get("paused",false)
	var exact_title := "%s → %s · 계약 %s" % [_port_name(route["destination"]),_port_name(route["origin"]),_tonnes(route["quantity"])]
	_label(panel,exact_title).name="OilCouncilExactRoute"
	var related_case: Dictionary=campaign.foreign_council_contracts(partner).get("oil",{})
	var actual: Dictionary={}
	if campaign.foreign_council_route_index(partner,related_case)==index:
		actual=related_case.get("receipt",{})
	if actual.is_empty() and index<campaign.trade.last.size():
		actual=campaign.trade.last[index]
	var last_why:=_oil_reason_text(actual)
	if not actual.is_empty():
		_label(panel,"지난 월말 실제 입고 %s · 지출 %d백만%s" % [_tonnes(int(actual.get("amount",0))),int(actual.get("price",0))*int(actual.get("amount",0)),(" · "+last_why) if not last_why.is_empty() else ""]).name="OilCouncilActual"
	var stay := "재정참모: 노선을 재개하면 같은 조건을 바로 쓸 수 있습니다." if paused else "재정참모: 기존 계약을 유지하면 다른 공급국과 새로 약정할 필요가 없습니다."
	var alternate := "외교참모: 다른 공급국을 비교합시다."
	var hold := "보급참모: 입고를 미루면 지출은 줄지만, 월말 석유도 줄어듭니다."
	if int(actual.get("oil_crowding",0))>0: alternate="외교참모: 지난달 타국 주문으로 입고가 줄었습니다. 공급처를 바꿀 때 달라지는 양을 보죠."
	elif int(actual.get("oil_reserve",0))>0: alternate="외교참모: 지난달 공급국 비축 때문에 덜 받았습니다. 다른 공급국도 비교합시다."
	if int(actual.get("oil_cash",0))>0:
		hold="보급참모: 지난달 우리 예비금 기준이 매입을 막았습니다. 이번 달도 비축을 쓸지 보죠."
	elif int(review["hold"]["oil"])==int(review["keep"]["oil"]):
		hold="보급참모: 지금 전망에선 보류해도 월말 석유가 같습니다. 지출과 다음 턴 수요를 비교합시다."
	_label(panel,stay+"\n"+_oil_option_line(review["keep"])).name="OilCouncilKeep"
	var keep_button:=_neutral_follow_button(panel,"기존 계약 재개 조건 보기" if paused else "기존 계약 유지 확인",_review_oil_council_decision.bind("keep",review),"OilCouncilKeepConfirm")
	keep_button.disabled=paused and not review["resume_ok"]
	if keep_button.disabled: _label(panel,"재개 불가: 현재 항구 소유권 또는 교역 관계를 확인하세요.")
	if not review["alternate"].is_empty():
		_label(panel,alternate+" "+_nation_name(review["alternate"]["route"]["partner"])+"\n"+_oil_option_line(review["alternate"]))
		_neutral_follow_button(panel,"공급국 전환 조건 보기",_review_oil_council_decision.bind("alternate",review),"OilCouncilSwitch")
	else:
		_label(panel,"외교참모: 현재 입고를 전망할 수 있는 대체 공급국이 없습니다.")
	_label(panel,hold+"\n"+_oil_option_line(review["hold"]))
	_neutral_follow_button(panel,"비축 사용 유지 확인" if paused else "일시중단 조건 보기",_review_oil_council_decision.bind("hold",review),"OilCouncilHold")
	_label(panel,"예상치는 현재 주문과 재고 기준입니다. 실제 배분은 월말에 다시 계산합니다.")
	return true

func _foreign_route_receipt_line(case_data: Dictionary) -> String:
	var actual: Dictionary=case_data.get("receipt",{})
	if actual.is_empty():
		return "계약 %s · 아직 이 노선의 실제 월말 입고 기록이 없습니다." % _tonnes(case_data["quantity"])
	var status: String=actual["status"]
	var reason: String={"delivered":"입고 완료","paused":"노선이 일시중단됨","reserve":"예비금 또는 비축 한도","shortage":"재고·매입 여력 부족","canal_detour":"운하 통항 제약","blocked":"거래 조건 불충족"}.get(status,"")
	if status=="blocked":
		reason = "상대와 교역 가능한 관계가 아니었음" if not actual["relation"] in ["ally","peace","truce"] else ("출발·도착 항구 소유권이 바뀜" if not actual["origin_ok"] or not actual["destination_ok"] else reason)
	var factors:=_oil_reason_text(actual)
	return "%d턴 월말 · 계약 %s / 실제 입고 %s · %s%s" % [actual["month"],_tonnes(case_data["quantity"]),_tonnes(actual["amount"]),reason,(" · "+factors) if not factors.is_empty() else ""]

func _choose_foreign_council_partner(partner: String, turn: int) -> void:
	if not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or campaign.turn!=turn or not campaign.participants.has(partner) or partner==campaign.side:
		return
	foreign_council_partner = partner
	var y := advisor_scroll.scroll_vertical
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _render_economic_council_chain(parent: VBoxContainer, selected: String, prioritize_choices: bool = false) -> bool:
	var rounds: Array=campaign.chronicle.filter(func(r):return r is Dictionary and r.get("economic_council") is Dictionary and campaign._plan_int(r.get("turn"),maxi(1,campaign.turn-2),campaign.turn))
	if rounds.is_empty():
		return false
	var panel:=_paper(parent,Color("#30504f"),true)
	panel.name="EconomicCouncilChain"
	_display_heading(_label(panel,"최근 3턴 · 교역 결정과 승리 조건"),15)
	var attached := prioritize_choices and _render_oil_competition_council(panel,selected,true)
	var latest: Dictionary=rounds[-1]["economic_council"]
	var public_reactions: Variant=latest.get("reaction",[])
	var scene := "trade_pier"
	for r: int in range(rounds.size()-1,-1,-1):
		var choices_at: Variant = rounds[r]["economic_council"].get("choices",[])
		if not choices_at is Array: continue
		var found_choice := false
		for i: int in range(choices_at.size()-1,-1,-1):
			var choice: Variant = choices_at[i]
			if not choice is Dictionary or not campaign.participants.has(choice.get("partner","")): continue
			if choice.get("action","") in ["alternate","hold","keep","resume"]:
				scene = {"alternate":"trade_switch","hold":"trade_hold"}.get(choice["action"],"trade_pier")
				found_choice = true
				break
		if found_choice: break
	if scene!="trade_pier" or campaign._plan_int(latest.get("bought"),1,9999) or (public_reactions is Array and not public_reactions.is_empty()):
		var banner:=_meeting_art_banner(scene,panel)
		banner.name="OilPierOutcomeArt"
		banner.texture=_meeting_art_texture(scene)
		banner.custom_minimum_size.y=minf(_meeting_art_height(),76.0)
	var latest_shortfalls := campaign.oil_council_shortfalls(latest)
	var own_cash_stop := latest_shortfalls.any(func(x):return int(x["amount"])==0 and int(x["oil_cash"])>0)
	var external_limit := latest_shortfalls.any(func(x):return int(x["oil_crowding"])>0 or int(x["oil_reserve"])>0)
	if own_cash_stop or external_limit:
		var cause_scene := "trade_reserve" if own_cash_stop else "trade_competition"
		var cause_art := _meeting_art_banner(cause_scene,panel)
		cause_art.name="OilReserveOutcomeArt" if own_cash_stop else "OilCompetitionOutcomeArt"
		cause_art.texture=_meeting_art_texture(cause_scene)
		cause_art.custom_minimum_size.y=minf(_meeting_art_height(),76.0)
	if not latest_shortfalls.is_empty():
		_label(panel,_oil_followup_next_line(latest_shortfalls)).name="OilCouncilNextCheck"
	if not attached:
		attached=_render_oil_competition_council(panel,selected,true)
	if not attached:
		var route_at: int=campaign.trade.routes.find_custom(func(r):return r["resource"]=="oil" and r["direction"]=="buy")
		if route_at>=0:
			var partner: String=campaign.trade.routes[route_at]["partner"]
			_label(panel,"다른 상대국과 체결한 석유 계약 · "+_nation_name(partner))
			attached=_render_oil_competition_council(panel,partner,true)
	var titles := {"keep":"계약 유지","resume":"수입 재개","hold":"수입 보류","alternate":"공급국 전환","treaty":"통상협정 체결"}
	for r: Dictionary in rounds.slice(-3):
		var chain: Dictionary=r["economic_council"]
		var turn: int=r["turn"]
		var choices: Variant=chain.get("choices",[])
		for choice: Variant in (choices if choices is Array else []):
			if choice is Dictionary and campaign.participants.has(choice.get("partner")) and titles.has(choice.get("action")):
				var partner := _nation_name(choice["partner"])
				var previous: Variant = choice.get("from","")
				if choice["action"]=="alternate" and previous is String and previous not in [campaign.side,choice["partner"]] and campaign.participants.has(previous):
					partner = _nation_name(previous)+" → "+partner
				_label(panel,"%d턴 결정 · %s · %s" % [turn-1,partner,titles[choice["action"]]])
		if campaign._plan_int(chain.get("bought"),0,9999) and campaign._plan_int(chain.get("paid"),0,999999):
			_label(panel,"%d턴 월말 · 실제 석유 %s / 지급 %d백만" % [turn-1,_tonnes(chain["bought"]),chain["paid"]]).name = "EconomicCouncilSettlement_%d" % (turn-1)
		var missing: Array[Dictionary]=campaign.oil_council_shortfalls(chain)
		var shown_routes := missing.slice(0,3)
		for row: Dictionary in shown_routes:
			var route_line := "%s · %s → %s" % [_nation_name(row["partner"]),campaign.ports[int(row["origin"])]["name"],campaign.ports[int(row["destination"])]["name"]]
			var status: String={"paused":"수입 보류","blocked":"항구·교역 조건 불충족","canal_detour":"운하 통항 제약","shortage":"공급 부족","reserve":"비축 또는 매입 한도","delivered":"일부 입고"}[row["status"]]
			var reason := _oil_reason_text(row)
			_label(panel,"%s · 계약 %s / 입고 %s · %s%s" % [route_line,_tonnes(row["quantity"]),_tonnes(row["amount"]),status," · "+reason if not reason.is_empty() else ""]).name="OilCouncilShortfall_%d_%d" % [turn-1,missing.find(row)]
		var missing_count := missing.size()
		if campaign._plan_int(chain.get("shortfall_count"),missing_count,9999):
			missing_count = int(chain["shortfall_count"])
		if missing_count>shown_routes.size():
			_label(panel,"입고가 계약량에 못 미친 다른 노선 %d개" % (missing_count-shown_routes.size()))
		var reactions: Variant=chain.get("reaction",[])
		for reaction: Variant in (reactions if reactions is Array else []):
			if not reaction is Dictionary or not campaign.participants.has(reaction.get("buyer")) or not campaign._plan_int(reaction.get("amount"),0,6):
				continue
			var src := str(reaction.get("from",""))
			var dst := str(reaction.get("to",""))
			if campaign.participants.has(src) and dst.is_empty():
				_label(panel,"%s · %s에서 이어진 입고 없음" % [_nation_name(reaction["buyer"]),_nation_name(src)])
			elif campaign.participants.has(dst):
				if campaign.participants.has(src) and src!=dst:
					_label(panel,"%s · 공급처 %s → %s, 실제 %s 수령" % [_nation_name(reaction["buyer"]),_nation_name(src),_nation_name(dst),_tonnes(reaction["amount"])])
				else:
					_label(panel,"%s · %s에서 실제 %s 수령" % [_nation_name(reaction["buyer"]),_nation_name(dst),_tonnes(reaction["amount"])])
	var progress: Dictionary=campaign.victory.council_progress(campaign)
	var shown := 0
	for row: Dictionary in progress["rows"]:
		if int(row["missing"])<=0: continue
		var unit := "백만" if row["name"]=="보유 자금" else ""
		_label(panel,"남은 승리 조건 · %s %d/%d%s" % [row["name"],row["actual"],row["target"],unit]).name="EconomicCouncilGoal%d" % shown
		shown+=1
	if shown==0: _label(panel,"기존 승리 조건을 모두 충족했습니다.")
	_label(panel,"월말 입고와 타국의 실제 거래를 보여줍니다. 승리 판정에는 기존 조건만 적용됩니다.")
	return attached

func _oil_followup_next_line(rows: Array[Dictionary]) -> String:
	var options: Array[String] = []
	if rows.any(func(row):return row["oil_cash"]>0):
		options.append("우리 예비금과 구매 여력")
	if rows.any(func(row):return row["oil_reserve"]>0 or row["oil_crowding"]>0 or row["status"]=="shortage"):
		options.append("타국 주문·공급국 비축과 대체 공급처")
	if rows.any(func(row):return row["status"] in ["blocked","canal_detour"]):
		options.append("항구 소유권·교역 관계·운하 조건")
	if rows.any(func(row):return row["status"]=="paused"):
		options.append("보류 유지 또는 재개")
	if options.is_empty():
		options.append("계약량과 현재 비축 목표")
	return "이번 회의에서 비교할 것 · "+" / ".join(options)

func _foreign_supply_council_terms(partner: String, resource: String, budget: Dictionary = {}) -> Dictionary:
	if resource not in ["food","steel","parts"] or not campaign.diplomacy.relation(campaign.side,partner) in ["peace","ally","truce"]:
		return {}
	if campaign.trade.routes.any(func(route):return route["partner"]==partner and route["resource"]==resource and route["direction"]=="buy"):
		return {}
	if budget.is_empty(): budget=BudgetPlan.forecast(campaign)
	for row: Dictionary in BudgetPlan.resource_supply(campaign,budget):
		if row["resource"]==resource and row["direction"]=="buy":
			return BudgetPlan.supply_offer(campaign,budget,row,partner)
	return {}

func _foreign_material_name(resource: String) -> String:
	return {"oil":"석유","food":"식량","steel":"철강","parts":"부품"}.get(resource,"물자")

func _material_review_line(detail: Dictionary) -> String:
	return "계약 %s · 예상 입고 %s · 예상 지급 %d백만 / 월말 자금 %d백만" % [_tonnes(detail["route"]["quantity"]),_tonnes(detail["delivered"]),detail["paid"],detail["cash"]]

func _apply_material_review(action: String, reviewed: Dictionary) -> bool:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or advisor_category!="foreign" or not _action_allowed():
		return false
	if not BudgetPlan.confirm_material_review(campaign,action,reviewed):
		return false
	foreign_council_partner=reviewed[action]["route"]["partner"]
	advisor_result="계약을 조정했습니다. 다른 노선은 유지되며 실제 입고와 지급액은 월말에 보고됩니다."
	_refresh_first_turn.call_deferred()
	return true

func _review_material_terms(action: String, reviewed: Dictionary) -> void:
	var detail: Dictionary=reviewed[action]
	var old: Dictionary=reviewed["keep"]
	var title: String="물량 재협상" if action=="reduce" else "공급국 교체"
	var lines := "유지 · %s · %s\n변경 · %s · %s" % [_nation_name(old["route"]["partner"]),_material_review_line(old),_nation_name(detail["route"]["partner"]),_material_review_line(detail)]
	lines+="\n같은 노선을 사용합니다. 지금은 차감하지 않으며 실제 입고는 달라질 수 있습니다."
	_open_civic_review(title,lines,_apply_material_review.bind(action,reviewed.duplicate(true)),advisor_dialog)

func _render_foreign_contract_followups(page: VBoxContainer, partner: String, contracts: Dictionary) -> void:
	var first_receipt := true
	var settled := 0
	var alternate_available := false
	for resource: String in ["oil","food","steel","parts"]:
		if not contracts.has(resource): continue
		var contract: Dictionary=contracts[resource]
		var box:=_paper(page,Color("#3b4d50"),true)
		box.name="ForeignContract_"+resource
		var title := _foreign_material_name(resource)
		var line := title+" · "+_foreign_route_receipt_line(contract)
		var actual: Dictionary=contract.get("receipt",{})
		if contract.has("previous_partner"):
			var previous_partner: String=contract["previous_partner"]
			if previous_partner!=partner:
				line+="\n지난 결정 · %s에서 %s로 공급국 교체" % [_nation_name(previous_partner),_nation_name(partner)]
			else:
				line+="\n지난 결정 · 계약량 %s → %s 재협상" % [_tonnes(contract["previous_quantity"]),_tonnes(contract["quantity"])]
		if contract.has("expected"):
			line+="\n체결 때 예상 %s · 예상 지급 %d백만" % [_tonnes(contract["expected"]),int(contract["expected"])*int(contract["expected_price"])]
		if not actual.is_empty():
			settled+=1
			var amount := int(actual["amount"])
			var price := int(actual.get("price",0))
			if amount>0 and price>0:
				line+="\n실제 지급 %d백만 · %s에 귀속" % [amount*price,_nation_name(partner)]
			elif amount==0:
				line+="\n실제 지급 0백만"
		var result:=_label(box,line)
		if first_receipt and not actual.is_empty():
			result.name="ForeignStoryResult"
			first_receipt=false
		if resource=="oil": continue # The existing oil comparison uses reserve and rival demand.
		var index: int=campaign.foreign_council_route_index(partner,contract)
		if index<0:
			_label(box,"현재 이 계약의 노선은 없습니다. 위 기록은 지난 정산입니다.")
		else:
			var route: Dictionary=campaign.trade.routes[index]
			var kind:=("resume_" if route.get("paused",false) else "pause_")+resource
			var quote:=_foreign_council_choice(partner,kind)
			if not quote.is_empty():
				var control:=_button(box,_foreign_council_title(kind),_review_foreign_council_choice.bind(quote))
				control.name="ForeignContractControl_"+resource
				control.disabled=quote.has("error")
				if quote.has("error"): _label(box,str(quote["error"]))
		if index<0 or actual.is_empty(): continue
		var reviewed:=BudgetPlan.material_review(campaign,partner,resource)
		if reviewed.is_empty(): continue
		_label(box,"유지 · "+_material_review_line(reviewed["keep"]))
		if not reviewed["reduce"].is_empty():
			_label(box,"재정참모 · “계약량을 줄이면 예상 지급액도 다시 계산해 볼 수 있습니다.”")
			var reduce:=_button(box,"물량 재협상 · "+_tonnes(reviewed["reduce"]["route"]["quantity"]),_review_material_terms.bind("reduce",reviewed))
			reduce.name="ForeignContractReduce_"+resource
			reduce.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if not reviewed["switch"].is_empty():
			_label(box,"외교참모 · “기존 노선을 늘리지 않고 공급국만 바꿀 수 있습니다.”")
			var alternative: Dictionary=reviewed["switch"]
			var compare:=_button(box,"%s로 교체 검토 · %s 예상" % [_nation_name(alternative["route"]["partner"]),_tonnes(alternative["delivered"])],_review_material_terms.bind("switch",reviewed))
			compare.name="ForeignContractAlternative_"+resource
			compare.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			alternate_available=true
	# The player reads the offers and decisions before the optional illustrations.
	if settled>=2:
		_foreign_followup_art(page,"trade_contract_ledgers","ForeignContractLedgerArt")
	if alternate_available:
		_foreign_followup_art(page,"trade_alternate_market","ForeignContractAlternateArt")

func _foreign_followup_art(page: VBoxContainer, scene: String, node_name: String) -> void:
	var banner:=_meeting_art_banner(scene,page)
	banner.name=node_name
	banner.texture=_meeting_art_texture(scene)
	banner.custom_minimum_size.y=minf(_meeting_art_height(),76.0)

func _render_steel_meeting_followup(page: VBoxContainer, partner: String) -> void:
	var rows: Array[Dictionary]=campaign.steel_meeting_followups()
	if not rows.any(func(r):return r["arrivals"].any(func(a):return a["supplier"]==partner)):
		return
	var panel:=_paper(page,Color("#30504f"),true)
	panel.name="SteelCouncilFollowup"
	_display_heading(_label(panel,"최근 두 달 · 철강 계약과 자금"),15)
	for row: Dictionary in rows:
		var text: Array[String]=[]
		for arrival: Dictionary in row["arrivals"]:
			text.append("%s → 우리 %s · 지급 %d백만" % [_nation_name(arrival["supplier"]),_tonnes(arrival["amount"]),arrival["paid"]])
		for bid: Dictionary in row["rivals"]:
			text.append("%s도 %s에서 %s 매입 · 지급 %d백만" % [_nation_name(bid["buyer"]),_nation_name(bid["supplier"]),_tonnes(bid["amount"]),bid["paid"]])
		var funds: String="월말 자금 %d백만" % row["cash"]
		if int(row["cash_goal"])>0:
			funds+=" · 승리 조건까지 %d백만" % maxi(0,int(row["cash_goal"])-int(row["cash"]))
		_label(panel,"%d턴 월말\n%s\n%s" % [row["month"],"\n".join(text),funds])

func _render_foreign_story_chapter(panel: VBoxContainer, partner: String, relation: String, previous: Dictionary) -> void:
	var page:=_paper(panel,Color("#32464a"),true)
	page.name="ForeignStoryChapter"
	_display_heading(_label(page,"%d턴 외교 장면 · %s에서 온 서신" % [campaign.turn,_nation_name(partner)]),16)
	var voice: String={"ally":"함께 움직일 수 있지만 어느 물자를 먼저 보낼지 정해야 합니다.",
		"peace":"우리 재고도 한정돼 있습니다. 거래 조건을 먼저 듣겠습니다.",
		"truce":"휴전은 교역의 문을 조금 열 뿐입니다. 다음 달에도 같을지는 모릅니다.",
		"war":"교역 협의에는 응하지 않겠습니다. 관계가 바뀌기 전에는 계약을 맺을 수 없습니다."}.get(relation,"아직 거래를 약정할 관계가 아닙니다.")
	_label(page,"상대국 서신 · “"+voice+"”").name="ForeignStoryReply"
	var budget:=BudgetPlan.forecast(campaign)
	var contracts: Dictionary=campaign.foreign_council_contracts(partner)
	if not contracts.is_empty():
		_render_foreign_contract_followups(page,partner,contracts)
	_render_steel_meeting_followup(page,partner)
	if previous.get("action") not in ["oil","supply"] and not previous.is_empty():
		_label(page,"지난 장면 · %d턴 %s 집행. 현재 관계를 기준으로 조건을 다시 봅니다." % [previous["turn"],_foreign_council_title(previous["action"])])
	if not relation in ["ally","peace","truce"]:
		_label(page,"외교참모 · “지금 서명할 수 없는 서류를 기다릴 이유는 없습니다. 다른 상대도 함께 보죠.”")
		return
	var options: Array[String] = []
	for resource: String in ["food","steel","parts"]:
		var offer:=_foreign_supply_council_terms(partner,resource,budget)
		if offer.is_empty(): continue
		options.append({"food":"식량","steel":"철강","parts":"부품"}[resource])
		var quote := {"partner":partner,"action":resource+"_import","relation":relation,"turn":campaign.turn,"terms":offer}
		var line := _foreign_council_title(quote["action"])+" · "+_tonnes(int(offer["delivered"]))+" 예상"
		var action:=_button(page,line,_review_foreign_council_choice.bind(quote.duplicate(true)))
		action.name="ForeignStoryImport_"+resource
		action.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		_label(page,"%s → %s · 예상 지급 %d백만 · 월말 실제 입고 기준" % [_port_name(offer["route"]["destination"]),_port_name(offer["route"]["origin"]),offer["delivered"]*offer["price"]])
	if not options.is_empty():
		_label(page,"보급참모 · “이 상대에게 확인된 물자는 "+", ".join(options)+"입니다. 재정참모의 비축안과 비교할까요?”")
	else:
		_label(page,"재정참모 · “정기 수입으로 확인된 추가 입고는 없습니다. 비축을 유지하거나 다른 상대를 비교하시죠.”")
	_label(page,"서신은 현재 조건을 읽기 위한 가상 대사입니다. 비용과 월말 결과는 확인한 선택에만 적용됩니다.")

func _render_foreign_agenda_handoff(parent: VBoxContainer, follow: Dictionary, relation: String) -> void:
	var card:=_paper(parent,Color("#294849"),true)
	card.name="ForeignAgendaHandoff"
	_display_heading(_label(card,"상부 지시에서 이어진 안건 · %d턴 결산" % follow["month"]),15)
	var peer: String=follow["partner"]
	var material: String=follow.get("material","")
	var contract: Dictionary=follow.get("contract",{})
	var shortfall: Dictionary=follow.get("shortfall",{})
	var reaction: Dictionary=follow.get("reaction",{})
	if not contract.is_empty():
		_label(card,"%s · %s" % [RES[material],_foreign_route_receipt_line(contract)])
	elif not shortfall.is_empty():
		_label(card,"석유 계약 %s 중 실제 %s 입고" % [_tonnes(shortfall["quantity"]),_tonnes(shortfall["amount"])])
	elif not reaction.is_empty():
		_label(card,"타국 결산 · %s 실제 입고 %s" % [_nation_name(reaction["buyer"]),_tonnes(reaction["amount"])])
	else:
		_label(card,"지난 회의: %s · 현재 관계 %s" % [_foreign_council_title(follow["action"]),relation])
		if follow.has("agreement_held"):_label(card,_foreign_agreement_status(follow)).name="ForeignAgreementActual"
	var brief := _regular_headquarters_brief()
	if not brief.get("row",{}).is_empty():
		_label(card,"상부 목표 · "+_regular_goal_progress_line(brief["row"]))
	if _followup_oil_route(peer,follow)>=0:
		_label(card,"보급참모: 이 노선을 유지할지, 비축으로 버틸지, 공급국을 바꿀지 아래 월말 전망을 비교하세요.")
	elif not material.is_empty():
		_label(card,"외교참모: 지난달 입고와 현재 조건은 다릅니다. 아래의 실제로 제시된 물자와 거래 조건만 검토하세요.")
		if not contract.is_empty():
			var shortcut := _button(card,_foreign_material_name(material)+" 계약 비교로 이동",_focus_foreign_contract.bind(material,peer,campaign.turn))
			shortcut.name="ForeignContractHandoff"
			shortcut.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			shortcut.custom_minimum_size.y=44
	else:
		_label(card,"외교참모: 지난 결정을 반복하기 전에 상대국의 현재 관계와 이번 조건부터 확인하세요.")
	_label(card,"안건을 읽는 것만으로는 비용이나 승리 진척이 바뀌지 않습니다.")

func _render_treaty_trade_bridge(parent:VBoxContainer,partner:String) -> void:
	if not campaign.government.treaties.has(partner):return
	var panel:=_paper(parent,Color("#30504f"),true)
	panel.name="TreatyTradeBridge"
	_display_heading(_label(panel,"통상협정 · 실제 교역과 후속 선택"),15)
	var relation:String=campaign.diplomacy.relation(campaign.side,partner)
	var routes:Array=campaign.trade.routes.filter(func(route):return route["partner"]==partner)
	var valid:bool=relation in ["ally","peace","truce"]
	var ledger:=TradeLedger.report(campaign,campaign.last_settlement_record())
	var flows_known:bool=not ledger.is_empty()
	var bought:int=0
	var sold:int=0
	var paid:int=0
	var received:int=0
	var past:Array=ledger.get("routes",[]).filter(func(r):return r["peer"]==partner)
	for row:Dictionary in past:
		if row["direction"]=="buy":bought+=int(row["amount"]);paid+=int(row["cash"])
		else:sold+=int(row["amount"]);received+=int(row["cash"])
	var goal:Dictionary=campaign._council_goal_snapshot().get("국가 발전 과제",{})
	var state:String="협정 유효" if valid else "협정은 있으나 교역 불가"
	_label(panel,"%s · 가동/등록 노선 %d/%d · 협정은 노선을 자동 개설하지 않습니다." % [state,routes.filter(func(r):return not r.get("paused",false)).size(),routes.size()]).name="TreatyTradeState"
	if campaign.strategic_balance_enabled:
		var sales:Array=campaign.StrategicBalance.export_report(campaign,campaign.last_settlement_record()).filter(func(r):return r["peer"]==partner)
		if sales.is_empty():_label(panel,"협정 수출: 지난 월말 거래 없음 · 상대 수요, 자금, 자국 예비량 조건 필요.")
		else:
			for r:Dictionary in sales:_label(panel,"협정 실적 · %s %s · 수입 %d백만" % [RES[r["resource"]],_tonnes(r["amount"]),r["cash"]]).name="TreatyCivilExportActual"
	if flows_known and not past.is_empty():
		_label(panel,"지난 월말 실물 · 수입 %s / 수출 %s · 지급 %d / 수입 %d백만" % [_tonnes(bought),_tonnes(sold),paid,received]).name="TreatyTradeActual"
		for row:Dictionary in past:_label(panel,_contract_receipt_line(row))
	elif routes.is_empty():
		_label(panel,"직접 등록 노선 없음 · 협정 수출은 위 실적에서 확인." if campaign.strategic_balance_enabled else "현재 등록 노선 없음 · 연결된 월말 실물 영수증 없음.").name="TreatyTradeActual"
	else:
		_label(panel,"현재 노선과 지난 영수증의 결속이 달라 실제 정산액은 확인할 수 없습니다.").name="TreatyTradeActual"
	if not goal.is_empty():_label(panel,"국가 발전 과제 · 실제 %d/%d (통상협정의 유효 상태와 별개로 물자 입고는 월말에 측정)" % [goal["actual"],goal["target"]])
	if not valid:return
	var allowed:int=0
	for action:String in ["oil","food_import","steel_import","parts_import"]:
		var quote:=_foreign_council_choice(partner,action)
		if quote.is_empty() or quote.has("error") or not quote.has("terms"):continue
		var q:Dictionary=quote["terms"]
		var route:Dictionary=q["route"]
		var cost:int=int(q["delivered"])*int(q["price"])
		var offer:=_button(panel,"%s 계약 검토 · 예상 %s / %d백만" % [RES[route["resource"]],_tonnes(q["delivered"]),cost],_review_foreign_council_choice.bind(quote.duplicate(true)))
		offer.name="TreatyTradeOffer_"+route["resource"]
		offer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		offer.custom_minimum_size.y=44
		allowed+=1
	if allowed==0:_label(panel,"현재 선택 가능한 부족 물자 계약이 없습니다. 유지 중인 노선·예비금·상대 재고를 확인하세요.")
	_label(panel,"계약은 별도 확정 후 매월 재검토·정산되는 노선입니다. 약정량은 월 상한이며 실제 입고·대금은 월말에 확정됩니다. 중지·삭제 및 관계 악화로 거래가 중단될 수 있습니다.")

func _render_foreign_council_link() -> void:
	if playtest_session or not campaign.foreign_council_enabled():
		return
	var rivals: Array = campaign.participants.filter(func(n):return n!=campaign.side)
	if rivals.is_empty():
		return
	var notes: Dictionary=campaign.foreign_council_cases
	rivals.sort_custom(func(a,b):
		var left: int=maxi(int(notes.get(a,{}).get("turn",0)),int(campaign.foreign_civil_cases.get(a,{}).get("last",0)))
		var right: int=maxi(int(notes.get(b,{}).get("turn",0)),int(campaign.foreign_civil_cases.get(b,{}).get("last",0)))
		if left!=right:
			return left>right
		var friendly_a: bool=campaign.diplomacy.relation(campaign.side,a) in ["ally","peace","truce"]
		var friendly_b: bool=campaign.diplomacy.relation(campaign.side,b) in ["ally","peace","truce"]
		return friendly_a if friendly_a!=friendly_b else str(a)<str(b))
	if foreign_council_partner not in rivals:
		foreign_council_partner = str(rivals[0])
	var partner := foreign_council_partner
	var panel := _paper(advisor_details,Color("#26444b"),true)
	panel.name = "ForeignCouncilLink"
	_display_heading(_label(panel,"상대국과 다음 회의"),16)
	if policy_trade_return_turn==campaign.turn and policy_trade_return in ["priority","home"]:
		var back:=_button(panel,"← 정책 회의로 돌아가기",_return_policy_trade_agenda.bind(campaign.turn))
		back.name="CouncilTradePolicyReturn";back.custom_minimum_size.y=44
	var peers := OptionButton.new()
	peers.name = "ForeignCouncilPartner"
	peers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var i := 0
	for nation: String in rivals:
		peers.add_item(_nation_name(nation))
		if nation==partner:
			peers.select(i)
		i+=1
	panel.add_child(peers)
	var turn: int=campaign.turn
	peers.item_selected.connect(func(index: int): _choose_foreign_council_partner(str(rivals[index]),turn))
	var relation: String=campaign.diplomacy.relation(campaign.side,partner)
	var labels := {"ally":"동맹","peace":"평화","truce":"휴전","war":"전쟁","neutral":"중립"}
	var case_data: Dictionary=notes.get(partner,{})
	_label(panel,"현재 관계 · "+str(labels.get(relation,relation)))
	var last_alliance:Dictionary=campaign.alliance_followup(partner)
	if not last_alliance.is_empty():
		var receipt:Dictionary=last_alliance["receipt"]
		_label(panel,"%d턴 동맹 제안 · %s / 당시 %d 대 %d · 지급 %d백만 / 현재 %s" % [last_alliance["turn"],_alliance_reason(receipt),receipt["response"],receipt["minimum"],receipt["cost"],labels.get(relation,relation)]).name="ForeignAllianceFollowup"
		if not receipt["accepted"]:_label(panel,"재협상 전 실제 교역·제3국 관계 변경 여부를 확인하세요. 단순 재요청만으로 수락 조건은 바뀌지 않습니다.")
	if relation in ["peace","truce"] and campaign.staff_council_enabled:
		var alliance:Dictionary=campaign.government.alliance_quote(campaign,partner)
		var alliance_btn:=_button(panel,"동맹 제안 · "+str(alliance.get("error",_alliance_reason(alliance))),_review_shared_alliance.bind(partner,true))
		alliance_btn.name="ForeignAllianceReview"
		var repeat:bool=campaign.NationalPolicyPlan.repeat_refusal(campaign,alliance)
		alliance_btn.disabled=alliance.has("error") or repeat;alliance_btn.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if repeat:_label(panel,"같은 거절 조건이 유지됩니다. 실제 계약 이행 또는 상대국 조건 변화부터 검토하세요.").name="ForeignAllianceRepeatBlocked"
		if not alliance.has("error") and alliance.has("personality"):_label(panel,"상대 외교 성향 · "+str(alliance["personality"])).name="ForeignDiplomaticTrait"
		if not alliance.has("error"):_label(panel,"외교 조건 %d / %d · %s" % [alliance["response"],alliance["minimum"],"수락 시 %d백만" % alliance["cost"] if alliance["accepted"] else "거절 비용 없음"])
	_render_treaty_trade_bridge(panel,partner)
	var follow: Dictionary=_selected_headquarters_followup(partner)
	if not follow.is_empty():
		_render_foreign_agenda_handoff(panel,follow,labels.get(relation,relation))
	var chain_above := _followup_oil_route(partner,follow)>=0 and _render_economic_council_chain(panel,partner,true)
	_render_foreign_story_chapter(panel,partner,relation,case_data)
	var work := _button(panel,"이 상대의 외교·정보국 보기",_open_council_workspace.bind("diplomacy",{"target":partner}))
	work.name = "ForeignCouncilWorkContext"
	if not case_data.is_empty():
		_label(panel,"%d턴 집행 · %s · 당시 관계 %s → %s" % [case_data["turn"],_foreign_council_title(case_data["action"]),labels[case_data["before"]],labels[case_data["after"]]])
		if relation!=case_data["after"]:
			_label(panel,"그 뒤 관계가 %s로 바뀌었습니다. 아래 선택은 현재 관계 기준입니다." % labels[relation]).name = "ForeignCouncilRelationChanged"
		if case_data["action"]=="oil":
			_label(panel,_foreign_route_receipt_line(case_data)).name = "ForeignCouncilReceipt"
		if case_data["action"]=="treaty" and relation not in ["peace","ally","truce"]:
			_label(panel,"기존 협정은 남아 있어도 현재 교역은 막혀 있습니다.").name = "ForeignCouncilTreatyBlocked"
	if not chain_above and not _render_economic_council_chain(panel,partner):
		_render_oil_competition_council(panel,partner)
	_render_neutral_council_report(panel)
	_render_foreign_civil_council(panel,partner)
	var kinds: Array[String] = ["treaty","oil","pause","resume"]
	if relation=="truce":
		kinds.append_array(["extend","peace"])
	for kind: String in kinds:
		var quote := _foreign_council_choice(partner,kind)
		if quote.is_empty():
			continue
		var button := _button(panel,_foreign_council_title(kind)+" 조건 보기",_review_foreign_council_choice.bind(quote.duplicate(true)))
		button.name = "ForeignCouncil_"+kind
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.disabled = quote.has("error")
		if quote.has("error"):
			_label(panel,str(quote["error"]))
	_button(panel,"이번엔 제안하지 않고 비축 유지",_council_plan_hold.bind(campaign.turn)).name = "ForeignCouncilHold"
	_label(panel,"다른 공급처는 위에서 비교하세요. 기존 수입로가 가동 중이면 일시중단 뒤 대체 노선을 검토할 수 있습니다.")

func _render_major_council(proposals: Dictionary) -> void:
	var vector := _major_council_profile(proposals)
	if vector.is_empty():
		return
	var block := _paper(advisor_details,Color("#294552"),true)
	block.name = "MajorCouncilDirection"
	_display_heading(_label(block,vector["title"]),16)
	var note: Dictionary = campaign.major_council_order
	if not note.is_empty():
		_label(block,"%d턴 실제 집행 · %s\n%s" % [note["turn"],note["title"],note["result"]])
		if int(note["turn"])<campaign.turn:
			_label(block,"당시 집행 전 → 현재 · 자금 %d → %d백만 / 석유 %s → %s" % [note["gold"],campaign.economy.gold,_tonnes(int(note["oil"])),_tonnes(int(campaign.economy.resources["oil"]))])
			_label(block,"집행 이후 정산·교역·다른 명령도 반영된 수치입니다.")
	_label(block,vector["conflict"])
	_label(block,vector["answer"]).name = "MajorCouncilNextReason"
	var goal: Dictionary = campaign.victory.council_progress(campaign)
	for row: Dictionary in goal["rows"]:
		if row["name"] in ["본토 유지","자국 항구","해역 확보","경과 턴"]:
			_label(block,_regular_goal_progress_line(row))
	var danger: int = vector["warning"]
	if danger>=0 and campaign.side in ["uk","fr","su"]:
		var warn := _button(block,"실제 항구 경보 비교 · "+_port_name(danger),_show_priority_port_comparison.bind(danger,campaign.turn))
		warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var seen := 0
	for role: String in vector["roles"]:
		var order: Dictionary = proposals.get(role,{})
		if order.is_empty():
			continue
		var choice := _button(block,"검토 · "+_council_choice_title(role,order),_open_advisor_role.bind(role))
		choice.name = "MajorCouncilChoice_"+role
		choice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		seen += 1
	if seen==0:
		_label(block,"지금 집행 가능한 후속 안이 없습니다. 다른 안건을 보거나 이번 달은 보류할 수 있습니다.")
	_button(block,"이번 회의에서 추가 집행하지 않기",_council_plan_hold.bind(campaign.turn)).name = "MajorCouncilHold"

func _jump_fixed_council_section(section: String) -> void:
	if not advisor_quick_sections.visible or playtest_session or not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!="priority":
		return
	var destination := section
	if section=="NationalStoryChoices" and advisor_details.find_child(section,true,false)==null:
		destination = "CouncilTurnPriority" # legacy campaign without a staffed narrative
	if section=="CouncilLastDispatch" and campaign.turn<=1:
		destination = "CurrentCouncilDispatch"
	_jump_council_section(destination,campaign.turn)

func _jump_council_section(section: String, expected_turn: int) -> void:
	if not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!="priority" or campaign.turn!=expected_turn:
		return
	var target := advisor_details.find_child(section,true,false) as Control
	if target!=null:
		_reveal_priority_detail(target)
		await get_tree().process_frame
		if is_instance_valid(target) and target.is_visible_in_tree():
			var offset := target.get_global_rect().position.y-advisor_scroll.get_global_rect().position.y
			advisor_scroll.scroll_vertical = maxi(0,advisor_scroll.scroll_vertical+floori(offset))

# Use last month's measured cash and policy setting, not a new save field.
func _reserve_followup_evidence() -> Dictionary:
	if playtest_session or campaign.turn<=1:
		return {}
	for order: Dictionary in campaign.last_council_dispatches():
		var advice: Dictionary = order.get("review",{}).get("advice",{})
		if advice.get("pledged",false) and advice.get("outcome","")=="missed" and advice.has("settled_cash") and advice.has("settled_reserve"):
			return advice
	return {}

func _render_reserve_followup(parent: VBoxContainer, proposals: Dictionary) -> void:
	var advice := _reserve_followup_evidence()
	if advice.is_empty():
		return
	var target := int(advice["target"])
	var card := _paper(parent,Color("#263a49"),true)
	card.name = "CouncilReserveFollowup"
	_display_heading(_label(card,"지난달 예비금 약속 미이행 · 이번 달 대응"),16)
	var setting_gap := maxi(0,target-int(advice["settled_reserve"]))
	var cash_gap := maxi(0,target-int(advice["settled_cash"]))
	var scene := "reserve_cash" if cash_gap>0 else "reserve_review"
	var figure := _meeting_art_banner(scene,card)
	figure.name = "CouncilReserveFollowupArt"
	figure.texture = _meeting_art_texture(scene)
	_label(card,"지난달 목표 %d백만 · 설정 %d / 남은 자금 %d백만" % [target,int(advice["settled_reserve"]),int(advice["settled_cash"])])
	if setting_gap>0:
		_label(card,"재정: “예비금 설정이 %d백만 모자랐습니다. 재설정은 할 수 있지만 현금이 늘지는 않습니다.”" % setting_gap)
	if cash_gap>0:
		_label(card,"군수: “실제 자금은 %d백만 모자랐습니다. 수입과 지출을 함께 비교해야 합니다.”" % cash_gap)
	var held := BudgetPlan.forecast(campaign)
	_label(card,"추가 집행 없이 턴을 넘길 때 · 예상 자금 %d백만 / 설정 %d백만" % [int(held["cash_due"]),int(campaign.trade.cash_reserve)])
	for role: String in ["finance","logistics","administration"]:
		var offer: Dictionary = proposals.get(role,{})
		if offer.is_empty():
			continue
		var projection := BudgetPlan.alternatives(campaign,role,offer)
		if projection.is_empty():
			continue
		var label := _council_choice_title(role,offer)
		var projected_setting := int(offer.get("reserve",campaign.trade.cash_reserve)) if role=="finance" else int(campaign.trade.cash_reserve)
		var projected_cash := int(projection["cash_due"])
		var change := projected_cash-int(held["cash_due"])
		var next_gap := maxi(0,target-mini(projected_cash,projected_setting))
		_label(card,"%s · 지난 목표: %s" % [label,"두 기준 모두 충족 예상" if next_gap==0 else "%d백만 부족 예상" % next_gap])
		_label(card,_review_consequence(role,offer))
		var impact := "보류 대비 월말 자금 %+d백만" % change
		for key: String in ["oil","parts"]:
			var amount := int(projection["resources"][key])-int(held["resources"][key])
			if amount!=0:
				impact += " · "+RES[key]+" "+_tonnes(amount,true)
		_label(card,impact)
		var review := _button(card,"검토 · "+label,_open_council_decision_direct.bind(role,offer.duplicate(true),campaign.turn))
		review.name = "CouncilReserveFollowup_"+role
		review.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(card,"지난 약속의 결과는 바뀌지 않습니다. 위 수치는 현재 상태의 전망이며 집행한 결과가 아닙니다.")

# A regular campaign has a saved national victory plan, not the isolated
# playtest's appointment penalties. Use its real measures for a quarterly
# leadership brief without adding a second victory counter.
func _regular_headquarters_brief() -> Dictionary:
	var overview: Dictionary = campaign.victory.council_progress(campaign)
	var rows: Dictionary = {}
	for row: Dictionary in overview["rows"]:
		rows[row["name"]] = row
	var first_turn: int = int(campaign.turn) - ((int(campaign.turn) - 1) % 3)
	var quarter := int((first_turn - 1) / 3.0)
	var directive: Dictionary = campaign.regular_quarter_directive(quarter,rows)
	var row: Dictionary = rows.get(directive.get("focus",""),rows["본토 유지"])
	# Losing the home port is an urgent exception, not a new quarter.
	var urgent := int(rows["본토 유지"]["missing"]) > 0
	if urgent:
		row = rows["본토 유지"]
	return {"row":row,"start":first_turn,"end":first_turn+2,"urgent":urgent,"title":overview["title"],"directive":directive}

func _toggle_headquarters_followups() -> void:
	var y := advisor_scroll.scroll_vertical
	headquarters_followups_expanded=not headquarters_followups_expanded
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _selected_headquarters_followup(partner: String) -> Dictionary:
	var rows: Array[Dictionary]=campaign.headquarters_foreign_followups()
	if headquarters_followup_campaign==campaign.get_instance_id() and headquarters_followup_selection.get("partner")==partner and rows.has(headquarters_followup_selection):
		return headquarters_followup_selection
	for row: Dictionary in rows:
		if row["partner"]==partner:
			return row
	return {}

func _open_headquarters_followup(expected: Dictionary, expected_turn: int) -> void:
	if playtest_session or campaign.turn!=expected_turn or not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!="priority":
		return
	if not campaign.headquarters_foreign_followups().has(expected):
		_refresh_first_turn()
		return
	foreign_council_partner=expected["partner"]
	headquarters_followup_selection=expected.duplicate(true)
	headquarters_followup_campaign=campaign.get_instance_id()
	_choose_advisor_category("foreign")

func _focus_foreign_contract(resource: String, peer: String, expected_turn: int) -> void:
	if not advisor_dialog.visible or advisor_category!="foreign" or campaign.turn!=expected_turn or foreign_council_partner!=peer:
		return
	_jump_to_foreign_contract.call_deferred(resource)

func _jump_to_foreign_contract(resource: String) -> void:
	await get_tree().process_frame
	if advisor_dialog.visible and advisor_category=="foreign":
		var panel := advisor_details.find_child("ForeignContract_"+resource,true,false) as Control
		if panel!=null:
			advisor_scroll.ensure_control_visible(panel)

func _foreign_agreement_status(follow:Dictionary) -> String:
	if not follow.has("agreement_held"):return "실제 협정 상태 미확인"
	var status:String="현재 유지" if follow["agreement_held"] else "현재 미유지"
	if follow["action"]=="extend":
		return "휴전 "+status+" · 남은 %d턴" % int(follow.get("armistice_remaining",0))
	return "%s · %s" % [_foreign_council_title(follow["action"]),status]

func _render_headquarters_followup(card: VBoxContainer, follow: Dictionary, index: int = 0) -> void:
	if follow.is_empty():
		return
	var panel := _paper(card,Color("#294849"),true)
	panel.name="HeadquartersForeignFollowup" if index==0 else "HeadquartersForeignFollowup_%d" % index
	var peer: String = follow["partner"]
	var peer_name := _nation_name(peer)
	_display_heading(_label(panel,"%d턴 결과 → 이번 회의 · %s" % [follow["month"],peer_name]),15)
	var contract: Dictionary=follow.get("contract",{})
	var shortfall: Dictionary=follow.get("shortfall",{})
	var reaction: Dictionary=follow.get("reaction",{})
	if not contract.is_empty():
		_label(panel,"%s · %s" % [RES[follow["material"]],_foreign_route_receipt_line(contract)])
	elif not shortfall.is_empty():
		_label(panel,"석유 계약 %s / 실제 입고 %s" % [_tonnes(shortfall["quantity"]),_tonnes(shortfall["amount"])])
		var cause := _oil_reason_text(shortfall)
		if not cause.is_empty():
			_label(panel,"입고 차이 · "+cause)
	elif follow["action"] in ["peace","extend","treaty"]:
		var relations := {"ally":"동맹","peace":"평화","truce":"휴전","war":"전쟁","neutral":"중립"}
		_label(panel,"%s 집행 후 해당국 관계 · %s → %s" % [_foreign_council_title(follow["action"]),relations[follow["prior_relation"]],relations[follow["relation"]]])
		if follow.has("agreement_held"):_label(panel,_foreign_agreement_status(follow)).name="HeadquartersAgreementActual"
	if not reaction.is_empty():
		var buyer := _nation_name(reaction["buyer"])
		var previous: String = str(reaction.get("from",""))
		var supplier: String = str(reaction.get("to",""))
		if supplier.is_empty():
			_label(panel,"타국 실제 결과 · %s도 %s에서 입고 없음" % [buyer,_nation_name(previous)])
		elif not previous.is_empty() and previous!=supplier:
			_label(panel,"타국 실제 결과 · %s, %s → %s / %s 입고" % [buyer,_nation_name(previous),_nation_name(supplier),_tonnes(reaction["amount"])])
		else:
			_label(panel,"타국 실제 결과 · %s, %s에서 %s 입고" % [buyer,_nation_name(supplier),_tonnes(reaction["amount"])])
	_label(panel,"다음 행동: 실제 입고와 타국 주문을 보고 계약 유지·보류·대체 공급 또는 현재 외교 조건을 비교하세요.")
	var subject := _foreign_material_name(str(follow.get("material",""))) if follow.has("material") else "외교"
	var jump := _button(panel,peer_name+" · "+subject+" 안건 바로 검토",_open_headquarters_followup.bind(follow.duplicate(true),campaign.turn))
	jump.name="HeadquartersFollowupAction" if index==0 else "HeadquartersFollowupAction_%d" % index
	jump.custom_minimum_size.y=44
	jump.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

# The last settlement already validates the turn and each reported port.
# Keep losses and gains separate: a net count cannot detect an exchange.
func _council_month_ports() -> Dictionary:
	if campaign.turn<=1:
		return {}
	var report: Dictionary = campaign.port_month_review(campaign.last_settlement_record())
	if report.is_empty():
		return {}
	var lost: Array[int] = []
	var gained: Array[int] = []
	for event: Dictionary in report["events"]:
		if not event["own"]:
			continue
		if event["from"]==campaign.side:
			lost.append(int(event["port"]))
		elif event["to"]==campaign.side:
			gained.append(int(event["port"]))
	var old_region: int = report["region_before"]
	var new_region: int = report["region_after"]
	if lost.is_empty() and gained.is_empty() and old_region==new_region:
		return {}
	return {"lost":lost,"gained":gained,"region_before":old_region,"region_after":new_region}

func _council_month_port_counts(changes: Dictionary) -> String:
	var terms := PackedStringArray()
	if not changes["lost"].is_empty(): terms.append("상실 %d곳" % changes["lost"].size())
	if not changes["gained"].is_empty(): terms.append("획득 %d곳" % changes["gained"].size())
	if changes["region_before"]!=changes["region_after"]:
		terms.append("목표 해역 %d → %d곳" % [changes["region_before"],changes["region_after"]])
	return " · ".join(terms)

func _council_month_port_names(ids: Array) -> String:
	var names := PackedStringArray()
	for i in range(mini(ids.size(),3)):
		names.append(_port_name(int(ids[i])))
	if ids.size()>3:
		names.append("외 %d곳" % (ids.size()-3))
	return ", ".join(names)

func _open_month_port_followup(turn: int, section: String) -> void:
	if not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!="priority" or campaign.turn!=turn:
		return
	var changes := _council_month_ports()
	if changes.is_empty():
		return
	if section=="goals":
		council_victory_expanded = true
		_refresh_first_turn()
		var goals := advisor_details.find_child("CouncilVictoryProgress",true,false) as Control
		if goals!=null:
			_scroll_to_council_priority_warning.call_deferred(goals)
		return
	var warnings := _council_opening_port_warnings()
	if not warnings.is_empty():
		_show_priority_port_comparison(int(warnings[0]["port"]),turn)
	elif changes["lost"].is_empty() and changes["gained"].is_empty():
		_choose_advisor_category("foreign")
	else:
		_choose_advisor_category("fleets")

func _render_headquarters_port_followup(parent: VBoxContainer) -> void:
	var changes := _council_month_ports()
	if changes.is_empty():
		return
	var panel := _paper(parent,Color("#294849"),true)
	panel.name = "HeadquartersPortFollowup"
	_display_heading(_label(panel,"월말 항구 변동 → 이번 회의"),15)
	_label(panel,_council_month_port_counts(changes)).name = "HeadquartersPortCounts"
	if not changes["lost"].is_empty():
		_label(panel,"상실 · "+_council_month_port_names(changes["lost"])).name = "HeadquartersPortLosses"
	if not changes["gained"].is_empty():
		_label(panel,"획득 · "+_council_month_port_names(changes["gained"])).name = "HeadquartersPortGains"
	_label(panel,"전체 월말 소유권 변동입니다. 특정 결정의 효과로 단정하지 않습니다.")
	var warning_lines:=_warning_result_lines(campaign.last_settlement_record())
	if not warning_lines.is_empty():
		_label(panel,"\n".join(warning_lines)).name="HeadquartersWarningComparison"
	var all_changes:=VBoxContainer.new()
	all_changes.name="HeadquartersPortDetails"
	all_changes.visible=false
	if changes["lost"].size()+changes["gained"].size()>0:
		var full:=_button(panel,"전체 변동 항구 보기",func():pass)
		full.name="HeadquartersPortDetailsToggle"
		full.custom_minimum_size.y=44
		panel.add_child(all_changes)
		for group:String in ["lost","gained"]:
			for id:int in changes[group]:
				_label(all_changes,("상실 · " if group=="lost" else "획득 · ")+_port_name(id)).name="HeadquartersPortEvent_"+str(id)
		full.pressed.connect(func():
			all_changes.visible=not all_changes.visible
			full.text="전체 변동 접기" if all_changes.visible else "전체 변동 항구 보기")
	else:all_changes.free()
	var rows: Array = campaign.victory.council_progress(campaign)["rows"]
	for row: Dictionary in rows:
		if row["name"] in ["본토 유지","자국 항구","해역 확보"]:
			_label(panel,"현재 승리 조건 · "+_regular_goal_progress_line(row))
	var warnings := _council_opening_port_warnings()
	var action := "대응 비교" if not warnings.is_empty() else ("외교·정보 안건" if changes["lost"].is_empty() and changes["gained"].is_empty() else "함대·군수 안건")
	var response := _button(panel,action+" 열기",_open_month_port_followup.bind(campaign.turn,"response"))
	response.name = "HeadquartersPortResponse"
	var goals := _button(panel,"승리 조건 자세히 보기",_open_month_port_followup.bind(campaign.turn,"goals"))
	goals.name = "HeadquartersPortGoals"
	for button: Button in [response,goals]:
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y = 44

func _open_quarter_followup(expected: Dictionary, expected_turn: int) -> void:
	if not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!="priority" or campaign.turn!=expected_turn or campaign.regular_quarter_review()!=expected:
		return
	var agenda := _compact_victory_agenda(expected["focus"])
	if agenda.is_empty(): return
	if agenda["kind"]=="map":
		_council_home_map()
	else:
		_choose_advisor_category(agenda["kind"])

func _render_regular_quarter_review(parent: VBoxContainer) -> void:
	var result: Dictionary=campaign.regular_quarter_review()
	if result.is_empty(): return
	var panel:=_paper(parent,Color("#294849"),true)
	panel.name="QuarterDirectiveReview"
	_display_heading(_label(panel,"지난 분기 지시 결산 · %d~%d턴" % [result["start"],result["end"]]),15)
	if not result["verified"]:
		_label(panel,"종료 시점의 목표 기록이 없습니다. 기존 저장은 유지하며 현재 수치를 과거 실적으로 계산하지 않습니다.").name="QuarterDirectiveMissing"
		return
	var closed: Dictionary=result["closed"]
	var baseline: Dictionary=result["baseline"]
	_label(panel,("달성" if int(closed["missing"])==0 else "미달")+" · "+_regular_goal_progress_line(closed)).name="QuarterDirectiveActual"
	if not baseline.is_empty():
		var label := "%d턴 시작 시점" % result["baseline_turn"] if result["baseline_phase"]=="after" else "%d턴 정산 직전" % result["baseline_turn"]
		var delta := int(closed["actual"])-int(baseline["actual"])
		_label(panel,"%s → 분기 종료 · %d → %d (%+d)" % [label,baseline["actual"],closed["actual"],delta]).name="QuarterDirectiveDelta"
	else:
		_label(panel,"분기 시작 목표 기록 미확인 · 종료 실적만 표시합니다.").name="QuarterDirectiveMissingBaseline"
	for change: Dictionary in result.get("changes",[]):
		var after: Dictionary=change["after"]
		_label(panel,"관련 목표 · "+_regular_goal_progress_line(after)+" · 변화 %+d" % (int(after["actual"])-int(change["before"]["actual"])))
	var agenda:=_compact_victory_agenda(result["focus"])
	if not agenda.is_empty():
		var review:=_button(panel,"지난 지시 후속 · "+agenda["label"],_open_quarter_followup.bind(result.duplicate(true),campaign.turn))
		review.name="QuarterDirectiveFollowup"
		review.custom_minimum_size.y=44
		review.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_label(panel,"분기 종료 시 실제 승리 조건입니다. 이번 달 변화는 상단 현재 목표와 비교하십시오.")

func _world_peer_names(peers:Array) -> String:
	var names:=PackedStringArray()
	for peer:String in peers.slice(0,3):names.append(_nation_name(peer))
	return ", ".join(names)+(" 외 %d국" % (peers.size()-3) if peers.size()>3 else "") if not peers.is_empty() else "없음"

func _world_priority_line(info:Dictionary) -> String:
	match str(info.get("priority","")):
		"cash":return "예비금 회복 · 지출 및 월말 세입 비교"
		"contract":return "기존 수입국 관계 악화 · 계약 유지와 대체 교역 검토"
		"oil":return "석유 비축 부족 · 실제 교역과 국내 생산 검토"
		"food":return "식량 비축 부족 · 민생과 예비금 비교"
		"steel","parts":return RES[info["priority"]]+" 비축 부족 · 생산과 운영비 비교"
		"tension":return "교전국 존재 · 민생 안정, 재정, 외교 여건 비교"
		"isolation":return "교역 가능국 부재 · 국내 운영과 외교 검토"
		_:return "국가 경제 특성과 기존 승리 목표에 맞춘 정책 비교"

func _open_world_mission(policy:String,focus:String,turn_id:int,game_id:int) -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or campaign.turn!=turn_id or campaign.get_instance_id()!=game_id:return
	_review_national_policy(policy,3,focus,turn_id)

func _open_world_peer(peer:String,turn_id:int,game_id:int,return_section:String="InternationalCouncil") -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or campaign.turn!=turn_id or campaign.get_instance_id()!=game_id or peer==campaign.side or not campaign.participants.has(peer):return
	policy_trade_return="priority"
	policy_trade_return_turn=turn_id
	policy_trade_return_section=return_section
	foreign_council_partner=peer
	_choose_advisor_category("foreign")

func _open_world_foreign_offer(quote:Dictionary,turn_id:int,game_id:int) -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or campaign.turn!=turn_id or campaign.get_instance_id()!=game_id:return
	if quote.has("error") or quote!=_foreign_council_choice(quote["partner"],quote["action"]):return
	_open_world_peer(quote["partner"],turn_id,game_id)
	_review_foreign_council_choice(quote)

func _render_world_council(parent:VBoxContainer,brief:Dictionary) -> void:
	if not campaign.staff_council_enabled or playtest_session:return
	var panel:=_paper(parent,Color("#31454a"),true)
	panel.name="InternationalCouncil"
	_display_heading(_label(panel,"국제 정세 · 상부 임무 선택"),15)
	var quarter:=int((int(brief["start"])-1)/3.0)
	var opening:Dictionary=campaign.CouncilWorld.context(campaign,campaign.CouncilWorld.opening(campaign,quarter))
	var current:Dictionary=campaign.CouncilWorld.context(campaign,campaign.CouncilWorld.capture(campaign))
	if not opening.is_empty():
		_label(panel,"분기 시작 지시 근거 · "+_world_priority_line(opening)).name="InternationalOpening"
	else:_label(panel,"기존 저장의 분기 시작 정세 기록 없음 · 현재 상황만 검토").name="InternationalLegacy"
	_label(panel,"현재 · 동맹 "+_world_peer_names(current["allies"])+" / 교전 "+_world_peer_names(current["enemies"])+" / 교역 가능 %d국" % current["available"].size()).name="InternationalNow"
	_label(panel,"현재 임무 우선순위 · "+_world_priority_line(current)).name="InternationalPriority"
	if not current["exposed"].is_empty():_label(panel,"수입 관계 위험 · "+_world_peer_names(current["exposed"]))
	for conflict:Dictionary in current["conflicts"].slice(0,2):
		_label(panel,"제3국 이해관계 충돌 · %s / 우리 동맹 %s 교전 중" % [_nation_name(conflict["peer"]),_nation_name(conflict["other"])]).name="InternationalConflict_"+conflict["peer"]+"_"+conflict["other"]
	var changed:Array=campaign.CouncilWorld.monthly(campaign,true)
	if not changed.is_empty():
		_label(panel,"지난 달 실제 국제 관계 변화 → 이번 회의 (%d건)" % changed.size()).name="InternationalNextMeeting"
		var extra_changes:=VBoxContainer.new()
		extra_changes.visible=false
		for index:int in range(changed.size()):
			var host:VBoxContainer=panel if index<3 else extra_changes
			var row:Dictionary=changed[index]
			var peer:String=row["b"] if row["a"]==campaign.side else row["a"]
			_label(host,("%s · " % ("우리 관련" if row["own"] else "제3국"))+"%s · %s : %s → %s" % [_nation_name(row["a"]),_nation_name(row["b"]),REL.get(row["before"],row["before"]),REL.get(row["after"],row["after"])]).name="InternationalChange_"+str(index)
			var link:=_button(host,_nation_name(peer)+" 외교·교역 재검토",_open_world_peer.bind(peer,campaign.turn,campaign.get_instance_id()))
			link.name="InternationalPeer_"+str(index)
			link.custom_minimum_size.y=44
		if changed.size()>3:
			var more_changes:=_button(panel,"나머지 국제 관계 변화 %d건" % (changed.size()-3),func():pass)
			more_changes.custom_minimum_size.y=44
			panel.add_child(extra_changes)
			more_changes.pressed.connect(func():extra_changes.visible=not extra_changes.visible)
		else:extra_changes.free()
		_label(panel,"관계 전후 상태를 대조한 실제 기록입니다. 타국 사건의 원인 또는 우리 선택의 효과로 자동 귀속하지 않습니다.")
	else:
		_label(panel,"지난 달 관측된 관계 변화 없음" if not campaign.CouncilWorld.recorded(campaign,campaign.last_settlement_record(),"after",campaign.turn).is_empty() else "이전 월말 관계 기록 부족 · 미확인")

	var pact_events:Array=campaign.ai.pact_history(campaign)
	if campaign.ai.strategy_enabled and not campaign.ai.national_strategy.is_empty():
		_label(panel,"AI 국가별 분기 전략 · 실제 정산 %d국" % campaign.ai.national_strategy.size()).name="InternationalAIStrategy"
		var ordered:Array=campaign.ai.national_strategy.keys()
		ordered.sort_custom(func(a,b):
			var core_a:bool=campaign.participants.has(a);var core_b:bool=campaign.participants.has(b)
			return core_a and not core_b if core_a!=core_b else str(a)<str(b))
		var extra:=VBoxContainer.new()
		extra.visible=false
		var focus_names:Dictionary={"cash":"재정 여력","food":"식량 비축","industry":"산업 물자","commerce":"실제 교역"}
		for i:int in range(ordered.size()):
			var side:String=ordered[i]
			var plan:Dictionary=campaign.ai.national_strategy[side]
			var host:=panel if i<3 else extra
			var purpose:String=str(GOALS.data[side][1])
			var status:String={"active":"진행","met":"달성","missed":"미달"}.get(plan["status"],"")
			var reason:String={"identity":"국가 특성","reserve":"재정 부족","food":"식량 부족","industry":"생산 기반","adaptation":"이전 분기 미달 후 전략 변경","competition":"공급 경쟁과 실제 물자 부족 대응"}.get(plan["reason"],"")
			_label(host,"%s · %s\n%s %d → %d / 목표 %d · %d/3개월 · %s (%s)" % [_nation_name(side),purpose,focus_names[plan["focus"]],plan["baseline"],plan["actual"],plan["target"],plan["months"],status,reason]).name="InternationalAIStrategy_"+side
			var prior:Dictionary=plan.get("previous",{})
			if not prior.is_empty():_label(host,"이전 분기 %s %d/%d · %s" % [focus_names[prior["focus"]],prior["actual"],prior["target"],"달성" if prior["status"]=="met" else "미달"])
			var pressure:Dictionary=plan.get("supply_pressure",{})
			if not pressure.is_empty():
				_label(host,"이전 분기 실제 미충족 %s · %d개월 / %s → %s (%s)" % [_tonnes(pressure["unmet"]),pressure["months"],focus_names[prior["focus"]],focus_names[plan["focus"]],"전략 변경" if pressure["changed"] else "기존 전략 유지"]).name="InternationalStrategyPressure_"+side
		if ordered.size()>3:
			var more:=_button(panel,"다른 AI 국가 전략 %d개" % (ordered.size()-3),func():pass)
			more.name="InternationalAIStrategyMore";more.custom_minimum_size.y=44
			panel.add_child(extra)
			more.pressed.connect(func():extra.visible=not extra.visible)
		else:extra.free()
	if campaign.ai.competition_enabled and not campaign.ai.competition_history.is_empty():
		_label(panel,"다국간 공급 협상 · 최근 3개월 실제 교역 경쟁").name="InternationalCompetition"
		var rows:Array=campaign.ai.competition_history.duplicate()
		rows.reverse()
		for i:int in range(mini(3,rows.size())):
			var row:Dictionary=rows[i]
			var alternate:String=_nation_name(row["alternative"]) if not row["alternative"].is_empty() else "대체 공급 없음"
			_label(panel,"%d턴 · %s 공급국: %s 선택 (%s 실제 인도)\n%s 요청 %s → %s %s / 미충족 %s" % [row["month"],_nation_name(row["supplier"]),_nation_name(row["winner"]),_tonnes(row["won"]),_nation_name(row["rival"]),_tonnes(row["wanted"]),alternate,_tonnes(row["received"]),_tonnes(maxi(0,int(row["wanted"])-int(row["received"])))]).name="InternationalCompetition_"+str(i)
		var relevant:Array[String]=[]
		for row:Dictionary in rows:
			for candidate:String in [row["supplier"],row["alternative"],row["rival"]]:
				if campaign.participants.has(candidate) and candidate!=campaign.side and not relevant.has(candidate):
					relevant.append(candidate)
		if not relevant.is_empty():
			var goals:Dictionary=campaign.victory.evaluate(campaign)
			var tracked:Array[String]=[]
			for goal:Array in goals.get("conditions",[]):
				if str(goal[0]) in ["국가 발전 과제","보유 자금","본토 상업","비교전 상태","해역 확보"]:
					tracked.append("%s %d/%d" % [goal[0],goal[1],goal[2]])
			_label(panel,"우리 국가 목표: "+str(GOALS.data[campaign.side][1])+((" · "+" / ".join(tracked)) if not tracked.is_empty() else "")+"\n타국 공급 경쟁은 기회와 위험을 바꾸지만 승리 수치를 직접 올리지는 않습니다. 관련 국가와 계약의 실제 집행을 검토하십시오.").name="InternationalCompetitionGoal"
			for i:int in range(mini(3,relevant.size())):
				var peer:String=relevant[i]
				var relation:String=campaign.diplomacy.relation(campaign.side,peer)
				var contracts:Dictionary=campaign.foreign_council_contracts(peer)
				_label(panel,"%s · %s · 우리 물자 계약 %d건" % [_nation_name(peer),REL.get(relation,relation),contracts.size()]).name="InternationalCompetitionPeer_"+str(i)
				var comparison:=_button(panel,_nation_name(peer)+" 외교·교역 대안 검토",_open_world_peer.bind(peer,campaign.turn,campaign.get_instance_id()))
				comparison.name="InternationalCompetitionReview" if i==0 else "InternationalCompetitionReview_"+str(i)
				comparison.custom_minimum_size.y=44
				var quote:Dictionary=_foreign_council_choice(peer,"food_import")
				if quote.has("terms") and not quote.has("error"):
					var terms:Dictionary=quote["terms"]
					var paid:int=int(terms["delivered"])*int(terms["price"])
					_label(panel,"계약 %s · 예상 입고 %s · 예상 지급 %d백만 / 예비금 %d백만 · 가용 노선 1개 사용" % [_tonnes(terms["route"]["quantity"]),_tonnes(terms["delivered"]),paid,terms["reserve"]]).name="InternationalCompetitionQuote_"+str(i)
					var offer:=_button(panel,_nation_name(peer)+" 식량 계약 검토",_open_world_foreign_offer.bind(quote.duplicate(true),campaign.turn,campaign.get_instance_id()))
					offer.name="InternationalCompetitionOffer_"+str(i);offer.custom_minimum_size.y=44
				elif quote.has("error"):
					_label(panel,str(quote["error"]))
		if rows.size()>3:
			var details:=VBoxContainer.new()
			details.visible=false
			for i:int in range(3,rows.size()):
				var row:Dictionary=rows[i]
				_label(details,"%d턴 · %s 공급 경쟁: %s 인도 %s / %s 대체 %s" % [row["month"],_nation_name(row["supplier"]),_nation_name(row["winner"]),_tonnes(row["won"]),_nation_name(row["rival"]),_tonnes(row["received"])])
			var more:=_button(panel,"다른 경쟁 결과 %d건" % (rows.size()-3),func():pass)
			more.name="InternationalCompetitionMore";more.custom_minimum_size.y=44
			panel.add_child(details);more.pressed.connect(func():details.visible=not details.visible)
	if campaign.ai.traits_enabled:
		_label(panel,"자국 외교 기본 성향 · "+str(campaign.ai.trait_profile(campaign,campaign.side)["label"])+" · 실제 상대국 판단과 다름").name="InternationalDiplomaticTraits"
	if campaign.ai.pact_enabled:
		_label(panel,"AI 통상 협정 %d건 · 우선 공급 상한 %s (실제 보유량·예비금 한도)" % [campaign.ai.civil_pacts.size(),_tonnes(campaign.ai.PACT_EXCHANGE_CAP)]).name="InternationalPacts"
		pact_events.sort_custom(func(a,b):
			var aa:bool=campaign.participants.has(a["side"]) or campaign.participants.has(a["supplier"])
			var bb:bool=campaign.participants.has(b["side"]) or campaign.participants.has(b["supplier"])
			return aa and not bb if aa!=bb else false)
		for i:int in range(mini(3,pact_events.size())):
			var event:Dictionary=pact_events[i]
			var result:String={"signed":"협정 수락","refused":"협정 보류","fulfilled":"실제 이행","no_need":"필요량 충족·미발주","missed":"미이행","ended":"협정 종료","expired":"기간 종료"}.get(event["state"],"")
			var reason:String={"trade":"교역 실적","reserve":"예비금 부족","stock":"공급 여유 부족","relation":"외교 관계","third_conflict":"제3국 이해 충돌","commitment":"다른 약속","port":"항구 운영 중단","duration":"기간 만료","alternative":"대체 거래","two_misses":"연속 미이행","no_need":"현재 수요 없음","proof":"교역 실적 부족"}.get(event["reason"],"")
			_label(panel,"%d턴 %s ↔ %s · %s · %s / 실제 %s" % [event["month"],_nation_name(event["side"]),_nation_name(event["supplier"]),result,reason,_tonnes(event["amount"])]).name="InternationalPactEvent_"+str(i)
			if campaign.ai.traits_enabled:_label(panel,"현재 성향 · %s / %s" % [campaign.ai.trait_profile(campaign,event["side"])["label"],campaign.ai.trait_profile(campaign,event["supplier"])["label"]])
		if pact_events.size()>3:_label(panel,"그 외 협정 결과 %d건" % (pact_events.size()-3))
	var civil:Array=campaign.ai.civil_history(campaign)
	if not campaign.ai.background_economies.is_empty():
		_label(panel,"핵심 %d개국 · 배경 %d개국 민간 경제·교역 진행" % [campaign.participants.size(),campaign.ai.background_economies.size()]).name="InternationalBackground"
		civil.sort_custom(func(a,b):
			var aa:bool=campaign.participants.has(a["side"]) or campaign.participants.has(a["supplier"])
			var bb:bool=campaign.participants.has(b["side"]) or campaign.participants.has(b["supplier"])
			return aa and not bb if aa!=bb else int(a["month"])>int(b["month"]))
	if not civil.is_empty():
		_label(panel,"최근 3개월 AI 민간 교역 상대 %d건 · 실제 이행" % civil.size()).name="InternationalCivilExchange"
		for i:int in range(mini(3,civil.size())):
			var row:Dictionary=civil[i]
			var decision:String={"delivered":"교역 이행","accepted":"반복 이행 후 동맹 수락","third_conflict":"제3국 이해관계로 동맹 보류","historical_conflict":"역사적 관계로 동맹 보류","no_shared_ally":"공통 우호관계 부족으로 동맹 보류","strategic_restraint":"독립·중립 성향으로 동맹 보류","reserve":"재정 예비금 부족으로 동맹 보류"}.get(row["decision"],"교역 이행")
			var line:String="%d턴 %s → %s · 식량 %s / %d백만 · %s" % [row["month"],_nation_name(row["supplier"]),_nation_name(row["side"]),_tonnes(row["amount"]),row["paid"],decision]
			if not str(row["third"]).is_empty():line+=" · "+_nation_name(row["third"])
			if row["fee"]>0:line+=" · 각각 %d백만 협정비" % row["fee"]
			_label(panel,line).name="InternationalCivilReceipt_"+str(i)
			var partner:String=row["supplier"] if campaign.participants.has(row["supplier"]) else (row["side"] if campaign.participants.has(row["side"]) else "")
			if not partner.is_empty():
				var link:=_button(panel,_nation_name(partner)+" 관계·교역 검토",_open_world_peer.bind(partner,campaign.turn,campaign.get_instance_id()))
				link.name="InternationalCivilPeer_"+str(i);link.custom_minimum_size.y=44
		if civil.size()>3:_label(panel,"그 외 실제 민간 교역 %d건" % (civil.size()-3))
	var peers:Array=current["exposed"]+current["enemies"]+current["allies"]+current["available"]
	if not peers.is_empty():
		var peer:String=str(peers[0])
		var review:=_button(panel,_nation_name(peer)+" 관계·교역 검토",_open_world_peer.bind(peer,campaign.turn,campaign.get_instance_id()))
		review.name="InternationalDiplomacy";review.custom_minimum_size.y=44
	# Different countries can have different legal diplomatic options.
	# Existing authority, balance and consent quotations remain decisive.
	var offered:=0
	var seen:Array=[]
	for peer:String in peers:
		if peer in seen:continue
		seen.append(peer)
		var relation:String=campaign.diplomacy.relation(campaign.side,peer)
		var action:String="peace" if relation=="war" else ("extend" if relation=="truce" else "treaty")
		var q:Dictionary=_foreign_council_choice(peer,action)
		if q.is_empty() or q.has("error"):continue
		var text_line:String="%s · %s · %d백만 / 집행 후 %d백만" % [_nation_name(peer),_foreign_council_title(action),q["cost"],q["balance"]]
		if action=="treaty":text_line+=" · 이후 교역 별도 검토"
		else:text_line+=" · 상대 동의 및 실제 관계 확인"
		var offer:=_button(panel,text_line,_open_world_foreign_offer.bind(q.duplicate(true),campaign.turn,campaign.get_instance_id()))
		offer.name="InternationalForeignOffer_"+str(offered);offer.custom_minimum_size.y=44;offer.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		offered+=1
		if offered==2:break
	var focus:String=brief["row"]["name"]
	if not campaign.NationalPolicyPlan.enabled(campaign) or focus=="경과 턴":return
	var missions:Array=campaign.CouncilWorld.options(campaign,focus,current)
	if not missions.is_empty():
		_label(panel,"3개월 임무 후보 · "+focus+" / 즉시 지출 없음, 아래는 월말 예상 차이").name="InternationalMissionHeading"
	for i:int in range(missions.size()):
		var mission:Dictionary=missions[i]
		var policy:String=mission["policy"]
		var label:String=("%d. " % (i+1))+campaign.economy.POLICY_LABELS[policy]+" · "+campaign.economy.POLICY_NOTES[policy]+"\n"+_forecast_delta(mission["before"],mission["after"])
		var button:=_button(panel,label,_open_world_mission.bind(policy,focus,campaign.turn,campaign.get_instance_id()))
		button.name="InternationalMission_"+policy
		button.custom_minimum_size.y=44
		button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button.disabled=not mission["allowed"]
	_label(panel,"검토·보류는 지출하지 않습니다. 확정한 장기 정책의 실제 월말 자금·물자·교역·외교·승리 목표는 아래 국가 전략 회의에서 이어서 보고합니다. 타국 변화는 정책 단독 효과로 간주하지 않습니다.")

func _render_regular_headquarters_brief() -> void:
	var brief := _regular_headquarters_brief()
	var row: Dictionary = brief["row"]
	var card := _paper(advisor_details,Color("#303e42"),true)
	card.name = "RegularCouncilHeadquartersBrief"
	_display_heading(_label(card,"상부 지시 · %s" % ("본토 위기" if brief["urgent"] else "분기 방침")),16)
	var date: Array = campaign.current_date()
	var leadership := Representative.leadership(campaign.side,int(date[0])*100+int(date[1]))
	var issuer: Array = leadership["cabinet"] if not leadership["cabinet"].is_empty() else leadership["head"]
	var name: String = str(issuer[1]) if issuer.size()>=3 else "상부"
	_label(card,"%s · %d~%d턴 · %s" % [name,brief["start"],brief["end"],brief["title"]])
	var progress := _label(card,_regular_goal_progress_line(row))
	progress.name = "RegularCouncilHeadquartersProgress"
	var directive:Dictionary=brief["directive"]
	var reasons:Dictionary={"declined":"지난 분기 실적 악화: 부족한 목표 회복을 우선합니다.","unmet":"분기 시작 시 미달한 목표를 우선합니다.","maintenance":"분기 시작 시 실행 가능한 목표를 충족했습니다. 달성 상태 유지를 우선합니다.","home_risk":"분기 시작 시 본토 유지 조건이 미달했습니다.","initial":"첫 분기 기본 방침입니다.","legacy":"기존 저장의 분기 방침을 유지합니다.","unverified":"분기 시작 기록 미확인: 기본 방침을 표시합니다."}
	var explanation:String="긴급 지시: 본토 유지 위기. 기존 분기 방침은 보존됩니다." if brief["urgent"] else str(reasons.get(directive.get("reason",""),""))
	if not explanation.is_empty():_label(card,explanation).name="QuarterDirectiveReason"
	var international:Dictionary=campaign.CouncilWorld.context(campaign,campaign.CouncilWorld.opening(campaign,int((int(brief["start"])-1)/3.0)))
	if not international.is_empty() and not brief["urgent"]:
		_label(card,"분기 보조 임무 · "+_world_priority_line(international)).name="QuarterInternationalMission"
	var at_opening:Dictionary=directive.get("opening",{})
	if not brief["urgent"] and not at_opening.is_empty():
		_label(card,"분기 시작 · "+_regular_goal_progress_line(at_opening)).name="QuarterDirectiveOpening"
	if not brief["urgent"] and int(row["missing"])==0 and directive.get("reason","") in ["declined","unmet","home_risk"]:
		_label(card,"이번 분기 목표 달성 · 다음 분기 결산에서 새 우선순위를 정합니다.").name="QuarterDirectiveMet"
	var agenda := _compact_victory_agenda(row["name"])
	if not agenda.is_empty():
		var action: Callable = _council_home_map if agenda["kind"]=="map" else _choose_advisor_category.bind(agenda["kind"])
		var link := _button(card,agenda["label"],action)
		link.name = "RegularCouncilHeadquartersAgenda"
		link.custom_minimum_size.y = 44
		link.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_render_regular_quarter_review(card)
	_render_headquarters_port_followup(card)
	var followups: Array[Dictionary]=campaign.headquarters_foreign_followups()
	var shown := followups.size() if headquarters_followups_expanded else mini(3,followups.size())
	for index: int in range(shown):
		_render_headquarters_followup(card,followups[index],index)
	if followups.size()>3:
		var more := _button(card,"후속 안건 접기" if headquarters_followups_expanded else "나머지 후속 안건 %d건" % (followups.size()-shown),_toggle_headquarters_followups)
		more.name="HeadquartersFollowupsToggle"
		more.custom_minimum_size.y=44
		more.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_label(card,"국가 목표의 실제 진행을 보여줍니다. 이 방침 자체는 명령을 집행하거나 비용을 차감하지 않습니다.")

# The upper directive remains fixed for its quarter. The player's temporary
# review focus is UI state only; changing it cannot spend, amend the directive,
# modify the victory evaluator, or create an order.
func _national_story_scope() -> String:
	return "%d:%d" % [campaign.get_instance_id(),campaign.turn]

func _choose_national_story_focus(goal_name:String,scope:String) -> void:
	if playtest_session or not advisor_dialog.visible or not advisor_details_open or not advisor_terms.is_empty() or scope!=_national_story_scope():return
	var goals:Array=campaign.victory.council_progress(campaign)["rows"]
	if not goals.any(func(row):return row["name"]==goal_name):return
	if goal_name=="경과 턴" and goals.any(func(row):return row["name"]!="경과 턴" and int(row["missing"])>0):return
	national_story_scope=scope
	national_story_focus=goal_name
	national_story_goals_expanded=true
	_refresh_first_turn()

func _toggle_national_story_goals() -> void:
	national_story_goals_expanded=not national_story_goals_expanded
	_refresh_first_turn()

func _national_story_context(proposals:Dictionary) -> Dictionary:
	if playtest_session or not campaign.staff_council_enabled:return {}
	var goal:Dictionary=campaign.victory.council_progress(campaign)
	var current:Dictionary={}
	for row:Dictionary in goal["rows"]:current[row["name"]]=row
	var scope:=_national_story_scope()
	if national_story_scope!=scope:
		national_story_scope=scope;national_story_focus="";national_story_goals_expanded=false
		national_policy_open=false;national_policy_duration=3
	var start:int=campaign.turn-(campaign.turn-1)%3
	var directive:Dictionary=campaign.regular_quarter_directive(int((start-1)/3.0),current)
	var upper:String=str(directive.get("focus","본토 유지"))
	var focus:String=upper
	var previous:Dictionary=campaign.last_settlement_record()
	var before:Dictionary=campaign._read_council_goal_snapshot(previous,"before",campaign.turn,current)
	var after:Dictionary=campaign._read_council_goal_snapshot(previous,"after",campaign.turn,current)
	var actionable:Array=goal["rows"].filter(func(row):return row["name"]!="경과 턴" and int(row["missing"])>0)
	var maintenance:bool=actionable.is_empty() and current.has("경과 턴") and int(current["경과 턴"]["missing"])>0
	if maintenance:focus="경과 턴"
	elif int(current["본토 유지"]["missing"])>0:focus="본토 유지"
	elif not current.has(focus) or int(current[focus]["missing"])==0:
		for name:String in ["국가 발전 과제","보유 자금","본토 상업","비교전 상태","자국 항구","해역 확보","본토 유지"]:
			if current.has(name) and int(current[name]["missing"])>0:focus=name;break
	# A deliberation may inspect any actionable or already achieved condition.
	# Time alone is a maintenance pathway, never treated as a spendable order.
	if current.has(national_story_focus) and (national_story_focus!="경과 턴" or maintenance):
		focus=national_story_focus
	var choices:Dictionary={"보유 자금":["finance","administration","diplomacy"],"국가 발전 과제":["administration","diplomacy","finance"],"본토 상업":["administration","finance","diplomacy"],"비교전 상태":["diplomacy","finance","administration"],"본토 유지":["logistics","administration","operations"],"자국 항구":["operations","logistics","diplomacy"],"해역 확보":["diplomacy","operations","logistics"]}
	var roles:Array=choices.get(focus,[])
	var specialty:Array=campaign.economy.SPECIALIZATIONS.data[campaign.side]
	var summaries:Array=[]
	for row:Dictionary in goal["rows"]:
		var name:String=row["name"]
		var change:Dictionary={}
		if before.has(name) and after.has(name):
			var change_before:Dictionary=before[name];var change_after:Dictionary=after[name]
			if change_before.get("target")==row["target"] and change_after.get("target")==row["target"]:
				change={"before":int(change_before["actual"]),"after":int(change_after["actual"])}
		summaries.append({"goal":row,"change":change,"selectable":name!="경과 턴" or maintenance})
	var chosen_change:Dictionary={}
	for summary:Dictionary in summaries:
		if summary["goal"]["name"]==focus:chosen_change=summary["change"];break
	return {"title":"%s · %s" % [_nation_name(campaign.side),focus],"goal":current.get(focus,{}),"focus":focus,
		"upper":upper,"directive_valid":bool(directive.get("valid",false)),"all_goals":summaries,"actionable_missing":actionable.size(),
		"maintenance":maintenance,"time_remaining":int(current.get("경과 턴",{}).get("missing",0)),
		"home_risk":int(current["본토 유지"]["missing"])>0,
		"roles":[] if focus=="경과 턴" else _scenario_choice_roles(roles,proposals),
		"specialty":str(specialty[0]),"scenario":str(campaign.scenario.TITLES.get(campaign.year,"")),"change":chosen_change,"scope":scope}

func _toggle_national_policy(expected_turn:int, duration:int=0) -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or expected_turn!=campaign.turn:return
	var y:=advisor_scroll.scroll_vertical
	if duration in [3,6]:
		national_policy_duration=duration
		national_policy_open=true
	else:national_policy_open=not national_policy_open
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _review_national_policy(policy:String,duration:int,focus:String,expected_turn:int) -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or expected_turn!=campaign.turn:return
	var q:Dictionary=campaign.NationalPolicyPlan.quote(campaign,policy,duration,focus)
	if q.is_empty():return
	var title: String = "%d개월 전략 · %s" % [duration,campaign.economy.POLICY_LABELS[policy]]
	var terms: String = "국가 목표 %s · 현재 %d / 목표 %d · 계획 중간 목표 %d\n%s\n첫 월말 예상(기존 방침 대비): %s\n예비금 %d백만 · 향후 월별 실제 자금·생산·교역·관계와 진척을 재검토합니다. 자동 집행·추가 승리 점수 없음." % [focus,q["baseline"],q["goal_target"],q["milestone"],campaign.economy.POLICY_NOTES[policy],_forecast_delta(q["before"],q["after"]),q["reserve"]]
	if not q["previous"].is_empty():terms+="\n기존 장기 계획은 교체 처리하며 실제 성과를 보존합니다."
	_open_civic_review(title,terms,func():
		if not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty():return false
		if not campaign.NationalPolicyPlan.confirm(campaign,q):return false
		advisor_result="명령 집행 완료 · "+title
		national_policy_open=false
		return true,advisor_dialog)

func _keep_national_policy(expected_turn:int) -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or expected_turn!=campaign.turn or campaign.NationalPolicyPlan.active(campaign).is_empty():return
	advisor_result="장기 계획 유지 · 현재 실제 정책과 자원은 변경하지 않습니다."
	var y:=advisor_scroll.scroll_vertical
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _review_national_policy_stop(expected_turn:int) -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or expected_turn!=campaign.turn:return
	var q:Dictionary=campaign.NationalPolicyPlan.stop_quote(campaign)
	if q.is_empty():return
	_open_civic_review("장기 전략 중단","기존 실제 월말 성과는 보존합니다. 이미 확정한 경제 정책은 그대로 유지되며 이후 별도로 변경할 수 있습니다. 금융·자원 자동 차감 없음.",func():
		if not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty():return false
		if not campaign.NationalPolicyPlan.stop(campaign,q):return false
		advisor_result="장기 전략 중단 · 실제 정책과 과거 성과 유지"
		return true,advisor_dialog)

# Route a measured shortage to an actual participant's existing contract desk.
# No contract, policy or payment is executed by this shortcut.
func _open_national_material_followup(material:String,expected_turn:int,expected_game:int) -> void:
	if playtest_session or not advisor_dialog.visible or advisor_category!="priority" or not advisor_terms.is_empty() or campaign.turn!=expected_turn or campaign.get_instance_id()!=expected_game or not campaign.foreign_council_enabled():return
	var review:Dictionary=campaign.NationalPolicyPlan.review_followup(campaign)
	if not review.get("material_risks",[]).any(func(row):return row["material"]==material):return
	var friendly:Array=campaign.participants.filter(func(peer):return peer!=campaign.side and campaign.diplomacy.relation(campaign.side,peer) in ["peace","ally","truce"])
	var partner: String=""
	for route:Dictionary in campaign.trade.routes:
		if route["resource"]==material and route["direction"]=="buy" and route["partner"] in friendly:
			partner=str(route["partner"]);break
	if partner.is_empty() and not friendly.is_empty():
		friendly.sort_custom(func(a,b):return int(campaign.trade.foreign.get(a,{}).get(material,0))>int(campaign.trade.foreign.get(b,{}).get(material,0)))
		partner=str(friendly[0])
	if partner.is_empty():
		# No available partner: let the player review the actual diplomatic list.
		_choose_advisor_category("foreign");return
	policy_trade_return="priority"
	policy_trade_return_turn=campaign.turn
	policy_trade_return_section="NationalPolicyPlan"
	foreign_council_partner=partner
	_choose_advisor_category("foreign")
	_jump_to_foreign_contract.call_deferred(material)

func _render_national_policy_followup(panel:VBoxContainer,p:Dictionary,m:Dictionary) -> void:
	var follow:Dictionary=campaign.NationalPolicyPlan.review_followup(campaign)
	var detail:Dictionary=m["trade"].get("by_resource",{})
	if detail.is_empty():
		_label(panel,"물자별 교역 내역 · 이전 기록에는 세부 증빙이 없습니다.").name="NationalPolicyMaterialLegacy"
	else:
		var lines:=PackedStringArray()
		for material:String in ["steel","food","oil","parts"]:
			var item:Dictionary=detail[material]
			lines.append("%s 수입 %s / 수출 %s · 미입고 %s · 미인도 %s" % [RES[material],_tonnes(item["imports"]),_tonnes(item["exports"]),_tonnes(item["unfilled_import"]),_tonnes(item["unfilled_export"])])
		_label(panel,"물자별 실제 교역\n"+"\n".join(lines)).name="NationalPolicyMaterialActual"
	if follow.is_empty():return
	var card:=_paper(panel,Color("#31454a"),true)
	card.name="NationalPolicyFollowup"
	_display_heading(_label(card,"월말 실적 → 이번 회의 대안"),16)
	var flow:Dictionary=follow["oil_flow"]
	if not flow.is_empty():
		_label(card,"석유 실적 · 국내 생산 %s / 수입 %s / 수출 %s / 기타 %s / 순변화 %s" % [_tonnes(flow["domestic"]),_tonnes(flow["buy"]),_tonnes(flow["sell"]),_tonnes(flow["other"],true),_tonnes(flow["net"],true)]).name="NationalPolicyOilFlow"
	if p.has("committed_reserve"):
		_label(card,"계획 당시 약정 예비금 %d백만 · 지난 월말 적용 예비금 %d백만" % [p["committed_reserve"],m["reserve"]])
	if follow["reserve_gap"]>0 or follow["policy_changed"]:
		var reason:String="약정 대비 예비금 %d백만 부족" % follow["reserve_gap"] if follow["reserve_gap"]>0 else "현재 정책과 계획 불일치"
		_dialogue_bubble(card,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],"“"+reason+"입니다. 정책 대안과 지출을 비교한 뒤 결정하시죠.”","재정 후속",_council_speaker("finance"))
		_button(card,"재정·정책 대안 비교",_open_policy_followup.bind(campaign.turn)).name="NationalPolicyBudgetFollowup"
	var risks:Array=follow["material_risks"]
	for risk:Dictionary in risks.slice(0,2):
		var material:String=risk["material"]
		var evidence:String="지난 월말 %s · " % _tonnes(risk["settled"]) if int(risk["settled"])>=0 else ""
		var unfilled_text:String=_tonnes(risk["unfilled"]) if int(risk["unfilled"])>=0 else "미기록"
		evidence+="현재 %s / 비축 하한 %s · 지난 계약 미입고 %s" % [_tonnes(risk["current"]),_tonnes(risk["floor"]),unfilled_text]
		_label(card,RES[material]+" · "+evidence)
		_dialogue_bubble(card,COUNCIL_OFFICES["logistics"],OFFICE_ICONS["logistics"],"“공급 계약을 그대로 유지할지, 대체 공급과 국내 생산을 검토할지 결정해야 합니다.”","물자 후속",_council_speaker("logistics"))
		var shortcut:=_button(card,RES[material]+" 교역·공급 대안 검토",_open_national_material_followup.bind(material,campaign.turn,campaign.get_instance_id()))
		shortcut.name="NationalPolicyMaterialFollowup_"+material
		shortcut.custom_minimum_size.y=44
		shortcut.disabled=not campaign.foreign_council_enabled()
	if risks.size()>2:_label(card,"추가 물자 부족 %d종 · 전체 교역 실적을 위에서 확인하세요." % (risks.size()-2))
	if follow["goal_gap"]>0:
		_label(card,"중간 목표까지 %d 남음 · 현재 승리 목표와 정책 기간을 비교하세요." % follow["goal_gap"])
	elif risks.is_empty() and follow["reserve_gap"]==0 and not follow["policy_changed"]:
		_label(card,"현재 확인된 물자·예비금 위험 없음 · 목표 달성 상태를 유지하는 선택도 가능합니다.")
	_label(card,"이동과 검토는 비용을 차감하지 않습니다. 집행 시 별도 조건 확인이 필요합니다.")

func _open_policy_implementation(offer:Dictionary,stamp:int,game_id:int,started:int) -> void:
	if not _program_context(stamp) or advisor_category!="priority" or game_id!=campaign.get_instance_id():return
	var plan:Dictionary=campaign.NationalPolicyPlan.active(campaign)
	if plan.get("started",-1)!=started or not campaign.NationalPolicyPlan.implementation_offers(campaign).has(offer):return
	var q:Dictionary=offer["quote"]
	if offer["type"]=="diplomacy":
		if q["action"]=="ally":
			var agreement:Dictionary=q["agreement"]
			_open_civic_review("목표 해역 · "+("동맹 제안" if agreement["accepted"] else "동맹 거절 기록"),_alliance_terms(agreement)+"\n조건 충족 시에만 기존 해역 목표에 반영 · 현재 제안 예상 진척 %+d" % q["goal_add"],_execute_policy_regional_alliance.bind(q.duplicate(true),stamp,game_id,started),advisor_dialog)
			return
		var stage:String="기존 통상협정 후 동맹 검토" if q["action"]=="ally" else "선행 통상협정 검토"
		var consequence:String="현 보유 목표 해역 항구 %d곳이 동맹 체결 시 평가에 포함됩니다. 소유권·미래 유지 보장 없음." % q["goal_add"] if q["action"]=="ally" else "상대국 목표 해역 항구 %d곳. 통상협정만으로 해역 목표는 늘지 않으며, 이후 실제 관계와 동맹 조건을 다시 확인합니다." % q["potential"]
		var terms:String="%s · %s\n지급 %d백만 / 집행 후 자금 %d백만 / 약정 예비금 %d백만\n외교 참모: %s\n재정 참모: 보류하면 비용을 아낍니다. 실제 집행 후 진척을 확인하십시오." % [_nation_name(q["peer"]),stage,q["cost"],q["balance"],q["reserve"],consequence]
		_open_civic_review("목표 해역 · "+stage,terms,_execute_policy_regional_alliance.bind(q.duplicate(true),stamp,game_id,started),advisor_dialog)
	elif offer["type"]=="cooperation":
		var t:Dictionary=q["terms"];var r:Dictionary=t["route"]
		var terms:String="%s · %s 실물 교역\n계약 %s / 예상 입고 %s / 예상 지급 %d백만\n보류 월말 자금 %d → 계약 예상 %d / 예비금 %d백만\n즉시 지출·해역 진척 없음. 실제 입고가 확인된 뒤 동맹 조건을 다시 평가합니다." % [_nation_name(q["peer"]),RES[r["resource"]],_tonnes(r["quantity"]),_tonnes(t["delivered"]),q["paid"],q["held_cash"],q["cash_due"],q["reserve"]]
		_open_civic_review("실물 교역 · 협력 단계",terms,_execute_policy_cooperation.bind(q.duplicate(true),stamp,game_id,started),advisor_dialog)
	elif offer["type"]=="program":
		council_program_focus=q["category"]
		_review_program_quote(q,stamp)
	else:
		council_civil_open=true
		council_civil_kind=q["kind"]
		_review_council_civil({"quote":q},stamp)

func _execute_policy_cooperation(q:Dictionary,stamp:int,game_id:int,started:int) -> bool:
	if not _program_context(stamp) or advisor_category!="priority" or game_id!=campaign.get_instance_id() or campaign.NationalPolicyPlan.active(campaign).get("started",-1)!=started:return false
	if not campaign.NationalPolicyPlan.confirm_regional_cooperation(campaign,q):return false
	advisor_result="실물 교역 계약 등록 · "+_nation_name(q["peer"])+" · 월말 실제 입고 후 외교 조건을 다시 평가합니다."
	return true

func _execute_policy_regional_alliance(q:Dictionary,stamp:int,game_id:int,started:int) -> bool:
	if not _program_context(stamp) or advisor_category!="priority" or game_id!=campaign.get_instance_id() or campaign.NationalPolicyPlan.active(campaign).get("started",-1)!=started:return false
	var before:Dictionary=campaign.monthly_snapshot()
	var goals_before:Array=campaign.victory.council_progress(campaign)["rows"]
	if not campaign.NationalPolicyPlan.confirm_regional_alliance(campaign,q):return false
	if q["action"]=="ally":
		advisor_result="명령 집행 완료 · "+_nation_name(q["peer"])+" · "+("동맹 수락" if q["agreement"]["accepted"] else "동맹 거절 기록")
		return true
	var changes:=_council_goal_changes(goals_before,campaign.victory.council_progress(campaign)["rows"])
	var title:String=_nation_name(q["peer"])+" · "+("목표 해역 동맹" if q["action"]=="ally" else "선행 통상협정")
	campaign.record_council_dispatch(title,"동맹 관계 실제 변경" if q["action"]=="ally" else "통상협정 체결 · 해역 진척 없음",before,{"role":"diplomacy","expected":"실제 해역 진척 재검토","goal_checked":true,"goals":changes})
	advisor_result="명령 집행 완료 · "+title
	return true

func _policy_implementation_effect(result:Dictionary) -> String:
	if result.is_empty():return "현재 비교 조건을 다시 확인하세요."
	var delta:int=int(result["direct_gain"])
	var line:String="%s · 즉시 목표 %+d" % [result["goal"],delta] if delta!=0 else "%s · 즉시 진척 없음" % result["goal"]
	if int(result["program_gain"])>0 and result["goal"]!="국가 발전 과제":line+=" / 발전 과제 +1"
	var forecast:Dictionary=result["forecast"]
	if not forecast.is_empty():
		line+="\n보류 월말 %d → 집행 월말 %d백만(예상) · 반복 월 순증 %+d백만" % [forecast["held_cash"],forecast["cash_due"],forecast["net"]]
		var details:=PackedStringArray()
		for material:String in forecast["material_delta"]:
			if int(forecast["material_delta"][material])!=0:details.append(RES[material]+" "+_tonnes(int(forecast["material_delta"][material]),true))
		if not details.is_empty():line+=" · "+", ".join(details)
		if int(forecast["payback"])>0:
			line+="\n현금 회수 약 %d개월 (남은 계획 %d개월)%s" % [forecast["payback"],result["remaining"]," · 계획 기간 초과" if int(forecast["payback"])>int(result["remaining"]) else ""]
		else:line+="\n현재 월 순증 기준 현금 회수 미확정"
	return line

func _open_policy_implementation_foreign(stamp:int,game_id:int,started:int) -> void:
	if not _program_context(stamp) or advisor_category!="priority" or game_id!=campaign.get_instance_id():return
	if campaign.NationalPolicyPlan.active(campaign).get("started",-1)!=started:return
	policy_trade_return="priority"
	policy_trade_return_turn=stamp
	policy_trade_return_section="NationalPolicyImplementation"
	foreign_council_partner=_policy_trade_partner() if _policy_trade_context() else ""
	_choose_advisor_category("foreign")

func _open_policy_peer_followup(peer:String,stamp:int,game_id:int,started:int) -> void:
	if not _program_context(stamp) or advisor_category!="priority" or game_id!=campaign.get_instance_id() or campaign.NationalPolicyPlan.active(campaign).get("started",-1)!=started:return
	if not campaign.NationalPolicyPlan.regional_followups(campaign).any(func(item):return item["peer"]==peer):return
	policy_trade_return="priority"
	policy_trade_return_turn=stamp
	policy_trade_return_section="NationalPolicyImplementation"
	foreign_council_partner=peer
	_choose_advisor_category("foreign")

func _render_policy_implementation(panel:VBoxContainer) -> void:
	var info:Dictionary=campaign.NationalPolicyPlan.implementation_review(campaign)
	if info.is_empty():return
	var card:=_paper(panel,Color("#31454a"),true)
	card.name="NationalPolicyImplementation"
	_display_heading(_label(card,"장기 계획 · 이번 달 실천"),16)
	var pace:String="예정 진척 %d / 실제 %d · 중간 목표까지 %d · 남은 %d개월" % [info["checkpoint"],info["actual"],info["gap"],info["remaining"]]
	if info["has_month"]:pace+=" · 지난달 실제 목표 %+d" % info["settled_change"]
	_label(card,pace).name="NationalPolicyImplementationPace"
	if int(info["program_target"])>0:
		_label(card,"국가 발전 과제 실제 %d / %d" % [info["program_actual"],info["program_target"]]).name="NationalPolicyProgramProgress"
	if info["has_month"] and int(info["behind"])>0:
		_dialogue_bubble(card,COUNCIL_OFFICES["administration"],OFFICE_ICONS["administration"],"“계획 속도에 미달합니다. 정책만 유지해서는 부족합니다. 실제 내정·협정 집행과 보류 비용을 비교합시다.”","성과 재검토",_council_speaker("administration"))
	elif info["has_month"] and int(info["settled_change"])==0 and int(info["gap"])>0:
		_label(card,"지난달 목표 수치가 변하지 않았습니다. 유지와 구체적 집행을 함께 검토하세요.")
	if not info["program_changes"].is_empty():
		var labels:=PackedStringArray()
		for row:Dictionary in info["program_changes"]:
			labels.append(str(campaign.victory.PROGRAM_LABELS[row["category"]])+(" 충족" if row["met"] else " 상실"))
		_label(card,"검증된 국가 발전 변화 · "+", ".join(labels)).name="NationalPolicyImplementationActual"
	if info["status"]!="active":
		_label(card,"이 계획은 종료되었습니다. 새 계획의 목표와 정책을 비교하십시오.");return
	var offers:Array=campaign.NationalPolicyPlan.implementation_offers(campaign)
	var held:Dictionary=BudgetPlan.forecast(campaign)
	_label(card,"재정 참모 · 보류 월말 예상 자금 %d백만. 비용과 실제 목표 효과를 비교합니다." % held["cash_due"]).name="NationalPolicyImplementationFinance"
	for i:int in range(offers.size()):
		var offer:Dictionary=offers[i]
		var q:Dictionary=offer["quote"]
		var title:String
		var balance:int
		if offer["type"]=="diplomacy":
			title=_nation_name(q["peer"])+" · "+("동맹 검토" if q["action"]=="ally" else "선행 통상협정") +" · %d백만" % q["cost"]
			if q["action"]=="treaty":title+=" · 목표 해역 항구 %d곳 보유국" % q["potential"]
			else:title+=" · "+_alliance_reason(q["agreement"])+" (%d/%d)" % [q["agreement"]["response"],q["agreement"]["minimum"]]
			balance=int(q["balance"])
		elif offer["type"]=="cooperation":
			var t:Dictionary=q["terms"];var r:Dictionary=t["route"]
			title=_nation_name(q["peer"])+" · "+RES[r["resource"]]+" 실물 교역 · 예상 입고 "+_tonnes(t["delivered"])+" / 월말 지급 %d백만 · 지금 차감 없음" % q["paid"]
			balance=int(q["balance"])
		elif offer["type"]=="program":
			title=_program_quote_title(q)+" · "+_program_quote_terms(q)
			balance=int(q["gold"])-int(q["cash"])
		else:
			title=_port_name(int(q["id"]))+" · "+str(campaign.government.CIVIL_INVESTMENTS[q["kind"]])+" · %d백만 / 부품 %s" % [q["cash"],_tonnes(q["parts"])]
			balance=int(q["balance"])
		var caption:String=title+"\n집행 후 자금 %d / 약정 예비금 %d백만" % [balance,info["reserve"]]
		if int(info["cash_goal"])>0 and balance<int(info["cash_goal"]):caption+=" · 보유 자금 목표 미달"
		var compared:Dictionary=campaign.NationalPolicyPlan.implementation_comparison(campaign,offer,held)
		if offer["type"]=="cooperation":
			caption+="\n즉시 해역 진척 없음 · 외교 조건 %d/%d · 실제 이행 후 재검토" % [q["response"],q["minimum"]]
			caption+="\n보류 월말 %d → 계약 월말 %d백만(예상)" % [q["held_cash"],q["cash_due"]]
		else:caption+="\n"+_policy_implementation_effect(compared)
		var b:=_button(card,caption,_open_policy_implementation.bind(offer.duplicate(true),campaign.turn,campaign.get_instance_id(),int(info["started"])))
		b.name="NationalPolicyImplementationOffer_%d" % i
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y=44
	var followups:Array=campaign.NationalPolicyPlan.regional_followups(campaign)
	for item:Dictionary in followups.slice(0,2):
		var a:Dictionary=item["agreement"]
		var last:Dictionary=item["last"]
		var prior:String=""
		if not last.is_empty():prior=" · %d턴 제안 %s" % [last["turn"],_alliance_reason(last["receipt"])]
		var next:String="교역 실적에도 조건 부족 · 다른 협상국 검토" if int(a["delivered"])>0 else ("계약 입고 실적 확인" if item["pending_trade"] else ("필요 물자 계약 또는 다른 협상국 검토" if a["reason"]=="insufficient_interest" else "제3국·역사적 관계가 바뀌기 전 다른 협상국 검토"))
		_label(card,"%s · %s %d/%d%s · 현재 확인 교역 %s · %s" % [_nation_name(item["peer"]),_alliance_reason(a),a["response"],a["minimum"],prior,_tonnes(a["delivered"]),next]).name="NationalPolicyAllianceBlock_"+item["peer"]
		var review:=_button(card,_nation_name(item["peer"])+" 교역·협상 조건 확인",_open_policy_peer_followup.bind(item["peer"],campaign.turn,campaign.get_instance_id(),int(info["started"])))
		review.custom_minimum_size.y=44
		review.name="NationalPolicyAlliancePeer_"+item["peer"]
	var foreign:=_button(card,"외교·교역 대안 검토",_open_policy_implementation_foreign.bind(campaign.turn,campaign.get_instance_id(),int(info["started"])))
	foreign.name="NationalPolicyImplementationForeign"
	foreign.disabled=not campaign.foreign_council_enabled()
	_button(card,"보류 · 예비금과 현재 방침 유지",_keep_national_policy.bind(campaign.turn)).name="NationalPolicyImplementationHold"
	_label(card,"검토만으로 자원이나 승리 수치를 변경하지 않습니다. 실제 집행 비용·결과는 기존 명령과 정산으로 확인합니다.")

func _render_national_policy_plan(parent:VBoxContainer, story:Dictionary) -> void:
	if not campaign.NationalPolicyPlan.enabled(campaign):return
	var panel:=_paper(parent,Color("#263e40"),true)
	panel.name="NationalPolicyPlan"
	_display_heading(_label(panel,"장기 국가 경영 · 3·6개월"),16)
	var p:Dictionary=campaign.national_policy_plan.get("current",{})
	var prior:Dictionary=campaign.national_policy_plan.get("previous",{})
	if not prior.is_empty():
		_label(panel,"직전 계획 · %s · %s / %d개월 실제 기록" % [campaign.economy.POLICY_LABELS[prior["policy"]],{"completed":prior.get("outcome","결산"),"stopped":"중단","replaced":"변경"}.get(prior["status"],"기록"),prior["months"].size()]).name="NationalPolicyPrevious"
	if not p.is_empty():
		var status:String={"active":"진행 중","completed":p.get("outcome","결산"),"stopped":"중단","replaced":"변경"}.get(p["status"],"미확인")
		var months:Array=p["months"]
		_label(panel,"%s · %d/%d개월 · %s · %s %d → 중간 목표 %d / 승리 기준 %d" % [campaign.economy.POLICY_LABELS[p["policy"]],months.size(),p["duration"],status,p["goal"],p["baseline"],p["milestone"],p["goal_target"]]).name="NationalPolicyStatus"
		if not months.is_empty():
			var m:Dictionary=months.back()
			var oil_text:String=_tonnes(m["oil"]) if m.has("oil") else "이전 기록 미포함"
			_label(panel,"월말 실제 · 목표 %d / %d · 자금 %d / 예비금 %d백만 · 철강 %s · 식량 %s · 석유 %s · 부품 %s" % [m["goal"],p["milestone"],m["cash"],m["reserve"],_tonnes(m["steel"]),_tonnes(m["food"]),oil_text,_tonnes(m["parts"])]).name="NationalPolicyActual"
			var actual_trade:Dictionary=m["trade"]
			_label(panel,"실제 교역 · 수입 %s / 수출 %s · 미입고 계약 %d건 · 거래국 %d곳" % [_tonnes(actual_trade["imports"]),_tonnes(actual_trade["exports"]),actual_trade["failed"],actual_trade["partners"].size()]).name="NationalPolicyTradeActual"
			var relations:Array=m["relations"]
			if not relations.is_empty():
				var changes:=PackedStringArray()
				for event:Dictionary in relations.slice(0,3):
					changes.append("%s %s→%s" % [_nation_name(event["peer"]),REL.get(event["before"],event["before"]),REL.get(event["after"],event["after"])])
				_label(panel,"타국 관계 변화 · "+", ".join(changes)+(" 외 %d건" % (relations.size()-3) if relations.size()>3 else "")+" (정책 단독 효과 아님)").name="NationalPolicyRelations"
			_label(panel,"균형 대비 직접 정책 효과 · "+_policy_effect_line(m["direct"]))
			var speaker:=_council_speaker("finance")
			var line:String
			if m["policy"]!=p["policy"]:line="“지난달 실제 방침이 계획과 달랐습니다. 계속할지 목표와 방침을 다시 결정하시죠.”"
			elif int(m["cash"])<int(m["reserve"]):line="“예비금이 부족합니다. 목표를 향하더라도 운영 여력을 먼저 회복할지 논의합시다.”"
			elif int(m["goal"])>=int(p["milestone"]):line="“중간 목표에 도달했습니다. 남은 기간 이 상태를 유지할지 다른 과제를 검토할지 선택하십시오.”"
			else:line="“아직 중간 목표에 미달합니다. 기존 정책의 직접 실적과 실제 거래·투자 결과를 함께 비교하십시오.”"
			_dialogue_bubble(panel,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],line,"월말 결산",speaker)
			_render_national_policy_followup(panel,p,m)
		_render_policy_implementation(panel)
		if p["status"]=="active":
			_label(panel,"계획 방침 · "+campaign.economy.POLICY_LABELS[p["policy"]]+" / 현재 실제 방침 · "+campaign.economy.POLICY_LABELS[campaign.economy.policy])
			var hold:=_button(panel,"계획 유지 · 추가 집행 없음",_keep_national_policy.bind(campaign.turn))
			hold.name="NationalPolicyKeep"
			if p["policy"]=="trade":
				var trade:=_button(panel,"장기 계획 · 교역 협정 검토",_open_policy_trade_agenda.bind(campaign.turn,campaign.get_instance_id(),"NationalPolicyPlan"))
				trade.name="NationalPolicyTradeLink";trade.custom_minimum_size.y=44
			if p["policy"]!=campaign.economy.policy:_label(panel,"현재 정책이 계획과 다릅니다. 유지는 정책을 자동 변경하지 않습니다.")
			var stop:=_button(panel,"계획 중단 검토",_review_national_policy_stop.bind(campaign.turn))
			stop.name="NationalPolicyStop";stop.disabled=not campaign.NationalPolicyPlan.can_decide(campaign)
	else:_label(panel,"선택한 승리 목표에 맞춰 장기 정책을 확정할 수 있습니다. 유지·변경은 매월 성과를 보고 결정합니다.")
	var toggle:=_button(panel,"정책·기간 대안 비교 "+("접기" if national_policy_open else "보기"),_toggle_national_policy.bind(campaign.turn))
	toggle.name="NationalPolicyToggle";toggle.custom_minimum_size.y=44
	if not national_policy_open:return
	var goal:String=str(story["focus"])
	if goal=="경과 턴":goal="본토 유지"
	_label(panel,"계획 대상: "+goal+" · 현재 지정된 승리 목표와 연계")
	var terms:=HBoxContainer.new();panel.add_child(terms)
	for duration:int in [3,6]:
		var b:=_button(terms,"%d개월" % duration,_toggle_national_policy.bind(campaign.turn,duration))
		b.name="NationalPolicyDuration_%d" % duration;b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.disabled=duration==national_policy_duration
	for policy:String in campaign.economy.POLICY_LABELS:
		var q:Dictionary=campaign.NationalPolicyPlan.quote(campaign,policy,national_policy_duration,goal)
		var caption:String=campaign.economy.POLICY_LABELS[policy]+" · "+campaign.economy.POLICY_NOTES[policy]
		if not q.is_empty():caption+="\n중간 목표 %d / %d · 첫 월말 %s" % [q["milestone"],q["goal_target"],_forecast_delta(q["before"],q["after"])]
		else:caption+="\n현재 동일 계획 또는 이달 확정 후 변경 불가"
		var b:=_button(panel,caption,_review_national_policy.bind(policy,national_policy_duration,goal,campaign.turn))
		b.name="NationalPolicyChoice_"+policy;b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;b.disabled=q.is_empty()
	_label(panel,"실제 자원과 협정의 결과만 기록합니다. 3·6개월 미래 성과를 미리 보장하지 않으며 기존 승리 판정은 그대로입니다.")

func _render_national_story(proposals:Dictionary) -> void:
	var story:=_national_story_context(proposals)
	if story.is_empty():return
	var panel:=_paper(advisor_details,Color("#293f48"),true)
	panel.name="NationalStoryCouncil"
	_display_heading(_label(panel,"국가 전략 회의 · "+story["title"]),16)
	_label(panel,"%s · %s · %d턴" % [story["scenario"],story["specialty"],campaign.turn])
	_label(panel,_campaign_chapter(campaign,BudgetPlan.forecast(campaign))).name="NationalStoryStateChapter"
	var offices:=campaign.staff_offices()
	var named:int=offices.filter(func(o):return o["basis"]!="vacant").size()
	var verified:int=offices.filter(func(o):return o["basis"]=="historical").size()
	_label(panel,"실명 참모 %d/7 · 확인된 재임 %d · 대행 %d" % [named,verified,7-named]).name="NationalStaffSummary"
	var goal:Dictionary=story["goal"]
	_label(panel,"상부 분기 지시 · "+str(story["upper"])+(" · 근거 재확인 필요" if not story["directive_valid"] else "")).name="NationalStoryUpperDirective"
	if not goal.is_empty():_label(panel,"현재 검토 목표 · "+_regular_goal_progress_line(goal)).name="NationalStoryGoal"
	if story["home_risk"]:_label(panel,"본토 유지 조건 악화 · 다른 목표를 검토하더라도 우선 확인하세요.").name="NationalStoryHomeRisk"
	var all_goals:Array=story["all_goals"]
	var toggle_text:="승리 조건 %d개 · 미달성 행동 목표 %d개" % [all_goals.size(),story["actionable_missing"]]
	var goals_toggle:=_button(panel,toggle_text+(" · 접기" if national_story_goals_expanded else " · 비교"),_toggle_national_story_goals)
	goals_toggle.name="NationalStoryGoalsToggle"
	goals_toggle.custom_minimum_size.y=44
	var goals_box:=VBoxContainer.new()
	goals_box.name="NationalStoryGoals"
	goals_box.visible=national_story_goals_expanded
	panel.add_child(goals_box)
	for summary:Dictionary in all_goals:
		var item:Dictionary=summary["goal"];var name:String=item["name"]
		_label(goals_box,_regular_goal_progress_line(item)).name="NationalStoryGoalRow_"+name
		var change_row:Dictionary=summary["change"]
		if not change_row.is_empty() and int(change_row["before"])!=int(change_row["after"]):
			_label(goals_box,"지난 월말 실제 %d → %d (%+d)" % [change_row["before"],change_row["after"],int(change_row["after"])-int(change_row["before"])])
		if summary["selectable"]:
			var select:=_button(goals_box,("검토 중 · " if name==story["focus"] else "대안 비교 · ")+name,_choose_national_story_focus.bind(name,story["scope"]))
			select.name="NationalStoryGoalSelect_"+name
			select.custom_minimum_size.y=44
	if story["maintenance"]:
		_label(panel,"유지 전략 · 행동 목표가 모두 충족됐습니다. 경과 %d턴만 남았으니 불필요한 지출 없이 상태를 유지하고 다음 월말을 확인하세요." % story["time_remaining"]).name="NationalStoryMaintenance"

	var choice_heading := _label(panel,"이번 회의 · 선택지와 집행 전 비교")
	choice_heading.name="NationalStoryChoices"
	_display_heading(choice_heading,16)
	for role:String in story["roles"]:
		var offer:Dictionary=proposals[role]
		var speaker:=_council_speaker(role,offer)
		_label(panel,str(speaker.get("name",COUNCIL_OFFICES[role]+" 대행"))+" · "+_council_choice_title(role,offer))
		_label(panel,_review_consequence(role,offer)+" · "+_council_goal_link(role,offer))
		var button:=_button(panel,"비교·토론 · "+COUNCIL_OFFICES[role],_open_national_goal_role.bind(role,story["focus"],story["scope"]))
		button.name="NationalStoryChoice_"+role
		button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size.y=44
	var agenda:=_compact_victory_agenda(story["focus"])
	if not agenda.is_empty():
		var action:Callable=_council_home_map if agenda["kind"]=="map" else _choose_advisor_category.bind(agenda["kind"])
		_button(panel,agenda["label"],action).name="NationalStoryGoalLink"
	elif story["focus"]=="경과 턴":
		_button(panel,"달성 상태 유지 조건 확인",_toggle_national_story_goals).name="NationalStoryGoalLink"
	_button(panel,"무지출 유지 · 이번 회의 보류" if story["maintenance"] else "이번 회의 보류",_hold_scenario_choices.bind(campaign.turn)).name="NationalStoryHold"
	_render_national_policy_plan(panel,story)
	var change:Dictionary=story["change"]
	if not change.is_empty():_label(panel,"지난 월말 실제 %d → %d (%+d) · 같은 조건으로 다시 비교합니다." % [change["before"],change["after"],int(change["after"])-int(change["before"])]).name="NationalStoryActual"
	var last:Dictionary=campaign.last_settlement_record()
	var receipts:Array=campaign.last_council_dispatches()
	if not receipts.is_empty():
		_label(panel,"지난 회의 집행 %d건 · 실제 비용·성과·승리 진척" % receipts.size()).name="NationalStoryPriorDecision"
		var visible_results:=VBoxContainer.new()
		visible_results.name="NationalStoryResults"
		panel.add_child(visible_results)
		var extra_results:=VBoxContainer.new()
		extra_results.name="NationalStoryExtraResults"
		extra_results.visible=false
		var order:=receipts.duplicate()
		order.reverse()
		for index:int in range(order.size()):
			var receipt:Dictionary=order[index]
			var parent:=visible_results if index<3 else extra_results
			_label(parent,str(receipt["title"])+" · "+_council_dispatch_effect(receipt)).name="NationalStoryResult_%d" % index
			var focused:=campaign.council_focused_goal_receipt(receipt)
			if not focused.is_empty():
				_label(parent,"선택 목표 · "+_focused_goal_line(focused)).name="NationalStoryFocusedGoal_%d" % index
				var monthly:=campaign.council_focused_goal_followup(receipt)
				if not monthly.is_empty():_label(parent,"월말 실제 %d → %d / 목표 %d · 전체 정산" % [monthly["immediate"],monthly["monthly"],monthly["target"]]).name="NationalStoryFocusedMonth_%d" % index
			var comparison:=_button(parent,"예상·월말 결과 비교",func():pass)
			comparison.name="NationalStoryResultCompare_%d" % index
			comparison.custom_minimum_size.y=44
			var detail:=VBoxContainer.new()
			detail.name="NationalStoryResultDetails_%d" % index
			detail.visible=false
			parent.add_child(detail)
			_render_dispatch_comparison(detail,receipt,true)
			comparison.pressed.connect(func():
				detail.visible=not detail.visible
				comparison.text="결과 비교 접기" if detail.visible else "예상·월말 결과 비교")
		if order.size()>3:
			var more_results:=_button(panel,"나머지 집행 결과 %d건" % (order.size()-3),func():pass)
			more_results.name="NationalStoryResultsToggle"
			more_results.custom_minimum_size.y=44
			panel.add_child(extra_results)
			more_results.pressed.connect(func():
				extra_results.visible=not extra_results.visible
				more_results.text="추가 집행 결과 접기" if extra_results.visible else "나머지 집행 결과 %d건" % (order.size()-3))
		else:extra_results.free()
	elif campaign.turn>1:_label(panel,"지난 회의 기록된 집행 명령 없음 · 실제 월말 변화로 다음 선택을 재검토합니다.")
	# Keep vacancies discoverable beyond the single month of departure.
	# Opening this route only preselects the office; appointment is still
	# a separate confirmed action with the existing turn limit.
	var vacant:Array=offices.filter(func(o):return o["basis"]=="vacant")
	if not vacant.is_empty():
		var vacancy_list:=VBoxContainer.new()
		vacancy_list.name="NationalStaffVacancies"
		vacancy_list.visible=false
		var vacancy_toggle:=_button(panel,"참모 공석 %d개 · 후임 검토" % vacant.size(),func():pass)
		vacancy_toggle.name="NationalStaffVacanciesToggle"
		vacancy_toggle.custom_minimum_size.y=44
		panel.add_child(vacancy_list)
		vacancy_toggle.pressed.connect(func():
			vacancy_list.visible=not vacancy_list.visible
			vacancy_toggle.text="공석 목록 접기" if vacancy_list.visible else "참모 공석 %d개 · 후임 검토" % vacant.size())
		for office:Dictionary in vacant:
			var role:String=office["role"]
			var departed:bool=last.get("staff_departures",[]).any(func(d):return d.get("role","")==role)
			var eligible:bool=campaign.NationalStaff.candidates(campaign.side,campaign.current_date()).any(func(p):
				var name:String=p["en"]
				return campaign.NationalStaff.allowed(name,campaign.side,campaign.current_date(),role) and not campaign.government._field_occupied(campaign,name) and not campaign.government.appointments.values().has(name))
			_label(vacancy_list,COUNCIL_OFFICES[role]+(" · 활동 기간 종료" if departed else " · 현재 대행"))
			if eligible:
				var vacancy:=_button(vacancy_list,COUNCIL_OFFICES[role]+" 후임 검토",_open_regular_personnel.bind(role))
				vacancy.name="NationalStaffVacancy_"+role
				vacancy.custom_minimum_size.y=44
			else:_label(vacancy_list,"활동 가능한 미배치 인물 없음 · 대행 유지")
	var incidents:Array=campaign.ai.last_actions.filter(func(e):
		return e.get("action","") in ["staff_change","staff_policy"] and e.get("side","")!=campaign.side and campaign.participants.has(e.get("side","")))
	if not incidents.is_empty():
		_label(panel,"타국 인사·정책 변동 %d건 · 다음 회의 참고" % incidents.size()).name="NationalStoryForeignCount"
		var extra_incidents:=VBoxContainer.new()
		extra_incidents.name="NationalStoryForeignExtra"
		extra_incidents.visible=false
		for index:int in range(incidents.size()):
			var event:Dictionary=incidents[index]
			var partner:String=str(event["side"])
			var parent:=panel if index<3 else extra_incidents
			if event["action"]=="staff_change":
				var person:String=str(event.get("to",""));var at:Array=campaign.current_date()
				if event.get("date") is Array and event["date"].size()==2:at=event["date"]
				var p:Dictionary=campaign.NationalStaff.entry(person,partner,int(at[0]),int(at[1]))
				var reason:String={"historical_transition":"확인된 재임 교체","availability":"활동 기간 종료","performance":"게임 내 성과 부진","vacancy":"공석 충원"}.get(event.get("reason",""),"게임 내 인사")
				_label(parent,"%s · %s %s · %s" % [_nation_name(partner),COUNCIL_OFFICES.get(event.get("role",""),"참모"),p.get("name","대행"),reason]).name="NationalStoryForeign_%d" % index
			else:_label(parent,"%s · 경제 정책 %s (게임 내 결정)" % [_nation_name(partner),campaign.economy.POLICY_LABELS.get(event.get("to",""),"")]).name="NationalStoryForeign_%d" % index
		if incidents.size()>3:
			var more_incidents:=_button(panel,"나머지 타국 변동 %d건" % (incidents.size()-3),func():pass)
			more_incidents.name="NationalStoryForeignToggle"
			more_incidents.custom_minimum_size.y=44
			panel.add_child(extra_incidents)
			more_incidents.pressed.connect(func():
				extra_incidents.visible=not extra_incidents.visible
				more_incidents.text="추가 타국 변동 접기" if extra_incidents.visible else "나머지 타국 변동 %d건" % (incidents.size()-3))
		else:extra_incidents.free()
	var toggle:=_button(panel,"참모 7인 · 재임 근거 펼치기",func():pass)
	toggle.name="NationalStaffToggle"
	toggle.custom_minimum_size.y=44
	toggle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var staff_box:=VBoxContainer.new()
	staff_box.name="NationalStaffDetails"
	staff_box.visible=false
	panel.add_child(staff_box)
	toggle.pressed.connect(func():
		staff_box.visible=not staff_box.visible
		toggle.text="참모 7인 · 재임 근거 접기" if staff_box.visible else "참모 7인 · 재임 근거 펼치기")
	for office:Dictionary in offices:
		var role:String=office["role"]
		var suffix:String=_staff_office_suffix(office)
		var line:=_label(staff_box,COUNCIL_OFFICES[role]+" · "+office["name"]+suffix)
		line.name="NationalStaff_"+role
		var source:Variant=office.get("source","")
		if source is Array and source.size()>=2:line.tooltip_text=str(source[0])+"\n"+str(source[1])
		elif source is String:line.tooltip_text=source
		if not str(office["person"]).is_empty():
			var person:Dictionary=campaign.NationalStaff.entry(str(office["person"]),campaign.side,campaign.current_date()[0],campaign.current_date()[1])
			var speaker:Dictionary={"key":office["person"],"name":office["name"],"role_id":role,"civilian":bool(person.get("civilian",person.get("expertise","") in ["finance","administration","diplomacy"]))}
			_person_name_button(staff_box,"재임 근거·인물",speaker,COUNCIL_OFFICES[role],Color("#d2e1e7"))
	var personnel:=_button(panel,"참모 인사 바로가기",_open_regular_personnel)
	personnel.name="NationalStaffPersonnel"
	personnel.custom_minimum_size.y=44

# Compact default for staffed campaigns; all existing details remain reachable.
# Folding changes presentation only, not the underlying offers or confirmation.
func _priority_fold_tail(start:int,key:String,title:String) -> void:
	if not campaign.staff_council_enabled:return
	var children:Array=advisor_details.get_children().slice(start)
	if children.is_empty():return
	var group:=VBoxContainer.new()
	group.name="PriorityGroup_"+key
	advisor_details.add_child(group)
	advisor_details.move_child(group,start)
	var body:=VBoxContainer.new()
	body.name="PriorityGroupBody_"+key
	body.set_meta("priority_group",key)
	var button:=_button(group,title,func():pass)
	button.name="PriorityGroupToggle_"+key
	button.custom_minimum_size.y=44
	button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	group.add_child(body)
	for child:Node in children:child.reparent(body,false)
	body.visible=bool(priority_group_open.get(key,false))
	button.text=title+(" · 접기" if body.visible else " · 펼치기")
	button.set_meta("priority_title",title)
	button.pressed.connect(func():
		body.visible=not body.visible
		priority_group_open[key]=body.visible
		button.text=title+(" · 접기" if body.visible else " · 펼치기"))

func _reveal_priority_detail(target:Control) -> void:
	if not is_instance_valid(target):return
	var parent:Node=target
	while parent!=null and parent!=advisor_details:
		if parent.has_meta("priority_group"):
			var key:String=str(parent.get_meta("priority_group"))
			var body:Control=parent as Control
			priority_group_open[key]=true
			body.show()
			var button:Button=body.get_parent().find_child("PriorityGroupToggle_"+key,false,false)
			if button!=null:button.text=str(button.get_meta("priority_title"))+" · 접기"
		parent=parent.get_parent()

func _priority_budget_delta(held:Dictionary,plan:Dictionary) -> String:
	if plan.is_empty():return "보류 대비 결과는 상대 선택에 따라 달라집니다."
	var cash:int=int(plan["cash_due"])-int(held["cash_due"])
	var lines:=PackedStringArray(["월말 자금 %d → %d백만 (%+d)" % [held["cash_due"],plan["cash_due"],cash]])
	for key:String in ["oil","steel","food","parts"]:
		var d:int=int(plan["resources"][key])-int(held["resources"][key])
		if d!=0:lines.append(RES[key]+" "+_tonnes(d,true))
	return "보류 대비 · "+" / ".join(lines)

func _priority_top_role(role:String,expected:Dictionary,focus:String,scope:String) -> void:
	if playtest_session or scope!=_national_story_scope() or not advisor_dialog.visible or not advisor_terms.is_empty() or advisor_category!="priority" or not _action_allowed():return
	var current:=_staff_proposals()
	if current.get(role,{})!=expected:
		advisor_result="현재 안건이 변경됐습니다. 다시 확인하세요."
		_refresh_first_turn();return
	var story:=_national_story_context(current)
	if story.get("focus")!=focus:return
	if role in story.get("roles",[]):
		_open_national_goal_role(role,focus,scope)
	else:
		_open_advisor_role(role)

func _render_priority_policy_actual(parent:VBoxContainer) -> void:
	var follow:Dictionary=campaign.economic_policy_followup()
	if follow.is_empty():return
	var label:=_label(parent,"정책 직접 기여 · "+_policy_effect_line(follow["actual"]))
	label.name="PriorityPolicyActual"
	var decision:Dictionary=follow.get("decision",{})
	if not decision.is_empty():
		var delta:Dictionary={}
		for key:String in ["gold","steel","food","oil","parts"]:delta[key]=int(follow["actual"].get(key,0))-int(decision["forecast"].get(key,0))
		_label(parent,"결정 당시 예상 · "+_policy_effect_line(decision["forecast"])+" / 예상 대비 차이 · "+_policy_effect_line(delta)).name="PriorityPolicyVariance"
	_label(parent,"직접 기여는 전체 월말 자원 증감과 구분됩니다. 균형 정책과 같은 조건에서 비교합니다.")
	var row:Dictionary=_regular_headquarters_brief().get("row",{})
	if not row.is_empty():_label(parent,"상부 실제 목표 · "+_regular_goal_progress_line(row))

# Evidence only: compare the victory evaluator snapshots stored by advance().
# No guessed effect is attributed to a previous order or to an AI country.
func _month_goal_evidence() -> Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	if campaign.turn<=1:return rows
	var record:Dictionary=campaign.last_settlement_record()
	var current:Dictionary=campaign._council_goal_snapshot()
	var before:Dictionary=campaign._read_council_goal_snapshot(record,"before",campaign.turn,current)
	var after:Dictionary=campaign._read_council_goal_snapshot(record,"after",campaign.turn,current)
	if before.is_empty() or after.is_empty():return rows
	var previous:Dictionary={}
	if campaign.chronicle.size()>=2:
		previous=campaign._read_council_goal_snapshot(campaign.chronicle[-2],"after",campaign.turn-1,current)
	var ports:Dictionary=campaign.port_month_review(record)
	for name:String in current:
		if name=="경과 턴":continue
		var b:int=before[name]["actual"]
		var a:int=after[name]["actual"]
		var opening:int=int(previous.get(name,{}).get("actual",b))
		if opening==b and b==a:continue
		var events:Array[Dictionary]=[]
		if not ports.is_empty():
			var expected:int=0
			for event:Dictionary in ports["events"]:
				var id:int=event["port"]
				var d:int=0
				match name:
					"해역 확보":d=int(event["region"])
					"자국 항구":d=int(event["to"]==campaign.side)-int(event["from"]==campaign.side)
					"본토 유지":
						if id==int(campaign.goal["home"]):d=int(event["to"]==campaign.side)-int(event["from"]==campaign.side)
				if d!=0:
					expected+=d
					events.append(event)
			if expected!=a-b:events.clear() # incomplete or ambiguous evidence
		var context_note:String=""
		if name=="보유 자금" and b!=a:
			context_note=_settlement_cash_summary(record)
		elif name=="해역 확보" and not events.is_empty():
			var own_delta:int=0
			var foreign_delta:int=0
			for event:Dictionary in events:
				if campaign.side in [event["from"],event["to"]]:own_delta+=int(event["region"])
				else:foreign_delta+=int(event["region"])
			context_note="목표 해역 순변화 %+d · 우리 관련 %+d / 제3국 소유·관계 변화 %+d (월말 실제 기록)" % [a-b,own_delta,foreign_delta]
		elif name=="국가 발전 과제":
			var report:Dictionary=campaign.program_month_followup()
			var labels:=PackedStringArray()
			for change:Dictionary in report.get("changes",[]):
				labels.append(str(campaign.victory.PROGRAM_LABELS[change["category"]])+(" 충족" if change["met"] else " 상실"))
			if not labels.is_empty():context_note="기록된 발전 과제 · "+", ".join(labels)
		rows.append({"name":name,"opening":opening,"opening_verified":previous.has(name),"before":b,"after":a,"current":int(current[name]["actual"]),"target":int(after[name]["target"]),"events":events,"context":context_note})
	rows.sort_custom(func(a,b):
		var rank_a:int=(100 if a["name"]=="본토 유지" and a["after"]<a["opening"] else (80 if a["after"]<a["opening"] and a["after"]<a["target"] else (50 if a["after"]<a["opening"] else 20)))
		var rank_b:int=(100 if b["name"]=="본토 유지" and b["after"]<b["opening"] else (80 if b["after"]<b["opening"] and b["after"]<b["target"] else (50 if b["after"]<b["opening"] else 20)))
		return rank_a>rank_b if rank_a!=rank_b else str(a["name"])<str(b["name"]))
	return rows

func _month_review_event_text(event:Dictionary) -> String:
	var a:String="중립" if event["from"]=="neutral" else _nation_name(event["from"])
	var b:String="중립" if event["to"]=="neutral" else _nation_name(event["to"])
	var line:String=_port_name(event["port"])+" · "+a+" → "+b if a!=b else _port_name(event["port"])+" · "+a
	line+=" · 점령 기록 확인" if event["captured"] else (" · 외교 상태로 해역 산정 변경" if a==b else " · 소유권 변경 기록")
	if int(event["region"])!=0:
		line+=" · 목표 해역 %+d" % int(event["region"])
		if event.has("relation_before") and event.has("relation_after"):
			line+=" · 관계 %s → %s" % [REL.get(event["relation_before"],event["relation_before"]),REL.get(event["relation_after"],event["relation_after"])]
	return line

func _open_month_review_from_report() -> void:
	if playtest_session or not campaign.staff_council_enabled or campaign.last_settlement_record().is_empty() or not _action_allowed():return
	if advisor_dialog.visible and not advisor_terms.is_empty():return
	if not advisor_dialog.visible:_toggle_advisors()
	if not advisor_dialog.visible:return
	if advisor_category!="priority":_choose_advisor_category("priority")
	council_scroll_revision+=1
	_jump_council_section("MonthlyGoalReview",campaign.turn)

func _review_month_goal(name:String,stamp:int,game_id:int) -> void:
	if not _program_context(stamp) or advisor_category!="priority" or game_id!=campaign.get_instance_id():return
	if not _month_goal_evidence().any(func(row):return row["name"]==name):return
	_choose_national_story_focus(name,_national_story_scope())
	council_scroll_revision+=1
	_jump_council_section("PriorityBrief",campaign.turn)

func _toggle_month_review(stamp:int,game_id:int) -> void:
	if not _program_context(stamp) or advisor_category!="priority" or game_id!=campaign.get_instance_id():return
	month_review_expanded=not month_review_expanded
	var y:=advisor_scroll.scroll_vertical
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _render_month_international_followup(parent:VBoxContainer,events:Array) -> void:
	var peers:Array[String]=[]
	for event:Dictionary in events:
		if campaign.side in [event.get("from",""),event.get("to","")] or int(event.get("region",0))==0:continue
		for peer:String in [str(event.get("from","")),str(event.get("to",""))]:
			if campaign.participants.has(peer) and peer not in peers:peers.append(peer)
	if peers.is_empty():return
	var box:=_paper(parent,Color("#30494b"),true)
	box.name="MonthlyInternationalFollowup"
	_label(box,"타국 사건이 목표 해역 수치를 바꿨습니다. 우리 협정이나 집행의 효과로 단정할 수 없습니다. 상대국 관계와 민간 교역 조건을 다시 검토할 수 있습니다.")
	for i:int in range(mini(2,peers.size())):
		var peer:String=peers[i]
		var link:=_button(box,_nation_name(peer)+" 외교·교역 대안 검토",_open_world_peer.bind(peer,campaign.turn,campaign.get_instance_id(),"MonthlyGoalReview"))
		link.name="MonthlyInternationalPeer_"+str(i)
		link.custom_minimum_size.y=44
		link.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func _render_month_goal_review(parent:VBoxContainer,story:Dictionary) -> void:
	if campaign.last_settlement_record().is_empty():return
	var scope:=_national_story_scope()
	if month_review_scope!=scope:month_review_scope=scope;month_review_expanded=false
	var box:=_paper(parent,Color("#2e464b"),true)
	box.name="MonthlyGoalReview"
	_display_heading(_label(box,"월말 실제 결과 → 이번 회의"),16)
	_label(box,"상부 지시 · "+str(story.get("upper",""))+" · 분기 방침과 별도로 이번 달 목표를 검토할 수 있습니다.")
	var rows:=_month_goal_evidence()
	var visible_count:int=rows.size() if month_review_expanded else mini(2,rows.size())
	for i:int in range(visible_count):
		var row:Dictionary=rows[i]
		var status:String="악화" if row["after"]<row["opening"] else ("개선" if row["after"]>row["opening"] else "상쇄")
		var heading:=_label(box,"%s · %s · %d → %d (목표 %d)" % [row["name"],status,row["opening"],row["after"],row["target"]])
		heading.name="MonthlyGoalChange_%d" % i
		heading.add_theme_color_override("font_color",Color("#ffd6a8") if status=="악화" else Color("#d2e7df"))
		_label(box,("전월 말 → 정산 직전 → 정산 후 · %d → %d → %d" % [row["opening"],row["before"],row["after"]]) if row["opening_verified"] else "정산 직전 → 정산 후 · 전월 말 증빙 없음")
		if row["after"]!=row["current"]:_label(box,"현재 %d · 정산 후 추가 변경" % row["current"])
		if not row["context"].is_empty():_label(box,row["context"])
		if row["name"]=="보유 자금":
			var gap:int=maxi(0,int(row["target"])-int(row["current"]))
			var estimate:=BudgetPlan.forecast(campaign)
			var recurring:int=int(estimate.get("cash_delta",0))
			if gap>0:_label(box,"현재 목표 부족 %d백만 · 월 전망 %+d백만 · %s" % [gap,recurring,("동일 순증감 가정 약 %d개월 (미보장)" % ceili(gap/float(recurring))) if recurring>0 else "현 전망으로 회수 기간 미산정"])

		for event:Dictionary in row["events"].slice(0,3):
			_label(box,_month_review_event_text(event))
		if row["events"].size()>3:_label(box,"외 %d건 · 월말 항구 상세와 기록에서 확인" % (row["events"].size()-3))
		if row["context"].is_empty() and row["events"].is_empty():_label(box,"직접 귀속할 사건 증빙 없음 · 수치 변화만 확인")
		var b:=_button(box,row["name"]+" · 관련 안건 비교",_review_month_goal.bind(row["name"],campaign.turn,campaign.get_instance_id()))
		b.name="MonthlyGoalReview_%d" % i;b.custom_minimum_size.y=44;b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if rows.is_empty():
		var record:=campaign.last_settlement_record()
		var current:=campaign._council_goal_snapshot()
		var verified:=not campaign._read_council_goal_snapshot(record,"before",campaign.turn,current).is_empty() and not campaign._read_council_goal_snapshot(record,"after",campaign.turn,current).is_empty()
		_label(box,"기록된 비시간 목표 변화 없음 · 기존 방침 유지도 선택" if verified else "이전 저장의 목표 증빙 부족 · 변화량 추정하지 않음")
	if rows.size()>2:
		var more:=_button(box,"목표 변화 접기" if month_review_expanded else "나머지 목표 변화 %d개" % (rows.size()-2),_toggle_month_review.bind(campaign.turn,campaign.get_instance_id()))
		more.name="MonthlyGoalMore";more.custom_minimum_size.y=44
	var port_review:Dictionary=campaign.port_month_review(campaign.last_settlement_record())
	if not port_review.get("events",[]).is_empty():
		# Include equal exchanges even if the victory total did not change.
		var changes:Dictionary=_council_month_ports()
		if not changes.is_empty():_label(box,"항구 사건 · "+_council_month_port_counts(changes)).name="MonthlyGoalPortEvents"
		else:_label(box,"목표 해역 내 개별 변화 · 순변화 0").name="MonthlyGoalPortEvents"
		for event:Dictionary in port_review["events"].slice(0,2):_label(box,_month_review_event_text(event))
		_render_month_international_followup(box,port_review["events"])
		var review:=_button(box,"항구 변동 상세 및 후속 검토",_jump_council_section.bind("HeadquartersPortFollowup",campaign.turn))
		review.name="MonthlyPortReview";review.custom_minimum_size.y=44
		review.disabled=changes.is_empty()
	var foreign:Array[Dictionary]=campaign.headquarters_foreign_followups()
	if not foreign.is_empty():
		var follow:Dictionary=foreign[0]
		_label(box,"대외 실제 결과 · "+_nation_name(follow["partner"])+" · "+_foreign_council_title(follow["action"]))
		var peer:=_button(box,"해당국 후속 협의",_open_headquarters_followup.bind(follow.duplicate(true),campaign.turn))
		peer.name="MonthlyForeignReview";peer.custom_minimum_size.y=44
	_label(box,"실제 월말 기록입니다. 특정 건의의 효과로 단정하지 않으며 검토만으로 명령·비용·상부 지시는 변경하지 않습니다.")

func _render_priority_brief(proposals:Dictionary) -> void:
	var story:=_national_story_context(proposals)
	var held:=BudgetPlan.forecast(campaign)
	var card:=_paper(advisor_details,Color("#294651"),true)
	card.name="PriorityBrief"
	_display_heading(_label(card,"이번 회의 · 핵심 결정"),16)
	var goal:Dictionary=story.get("goal",{})
	var focus:String=str(story.get("focus",""))
	var scope:String=str(story.get("scope",""))
	var upper:String=str(story.get("upper","본토 유지"))
	_label(card,"상부 지시 · "+upper+((" / 검토 목표 · "+focus) if focus!=upper and not focus.is_empty() else "")).name="PriorityBriefDirective"
	if not goal.is_empty():
		_label(card,_regular_goal_progress_line(goal)).name="PriorityBriefGoal"
	var previous:Dictionary=campaign.last_settlement_record()
	if previous.get("after") is Dictionary and previous.get("before") is Dictionary:
		var change:Dictionary=story.get("change",{})
		var after:Dictionary=previous["after"]
		var before:Dictionary=previous["before"]
		var report:String="지난 월말 · 자금 %+d백만 / 석유 %s" % [int(after.get("gold",0))-int(before.get("gold",0)),_tonnes(int(after.get("oil",0))-int(before.get("oil",0)),true)]
		if not change.is_empty():report+=" · 목표 %d→%d" % [change["before"],change["after"]]
		var ports:Dictionary=_council_month_ports()
		if not ports.is_empty():report+=" · 항구 "+_council_month_port_counts(ports)
		_label(card,report).name="PriorityBriefActual"
		var movements:=_monthly_port_lines(previous,3)
		if not movements.is_empty():_label(card,"\n".join(movements)).name="PriorityActualPortCauses"
		_render_priority_policy_actual(card)
	_render_month_goal_review(card,story)
	_label(card,"보류 시 월말 예상 자금 %d백만 · 석유 %s · 부품 %s" % [held["cash_due"],_tonnes(held["resources"]["oil"]),_tonnes(held["resources"]["parts"])]).name="PriorityBriefHoldForecast"
	var last_alliance:Dictionary=campaign.alliance_followup()
	if not last_alliance.is_empty():
		var receipt:Dictionary=last_alliance["receipt"]
		_label(card,"%d턴 %s 동맹 제안 · %s / 현재 %s" % [last_alliance["turn"],_nation_name(receipt["peer"]),_alliance_reason(receipt),REL.get(last_alliance["relation"],last_alliance["relation"])]).name="PriorityAllianceFollowup"
		var revisit:=_button(card,"동맹 후속 협의",_open_alliance_followup.bind(receipt["peer"],campaign.turn,campaign.get_instance_id()))
		revisit.name="PriorityAllianceReview";revisit.custom_minimum_size.y=44
	var implementation:Dictionary=campaign.NationalPolicyPlan.implementation_review(campaign)
	if implementation.get("status","")=="active":
		_label(card,"장기 계획 · 남은 %d개월 / 목표 %d 부족 · %s" % [implementation["remaining"],implementation["gap"],"실천 대안 검토" if int(implementation["gap"])>0 else "달성 상태 유지"]).name="PriorityBriefImplementation"
	var ranked:Array[Dictionary]=[]
	var warned:=_council_opening_port_warnings()
	if not warned.is_empty():
		var id:int=int(warned[0]["port"])
		ranked.append({"type":"risk","id":id,"rank":100 if warned[0].get("observed",false) else 40})
	var review:Dictionary=campaign.NationalPolicyPlan.review_followup(campaign)
	if not review.get("material_risks",[]).is_empty():
		ranked.append({"type":"material","risk":review["material_risks"][0],"rank":80})
	var candidate_roles:Array=story.get("roles",[])
	for idx:int in range(candidate_roles.size()):
		var role:String=candidate_roles[idx]
		var proposal:Dictionary=proposals.get(role,{})
		if proposal.is_empty():continue
		ranked.append({"type":"role","role":role,"proposal":proposal,"rank":66-idx})
	# A concrete expiring agreement or low supply outranks generic national
	# review, without creating an order or assuming future conquest.
	for role:String in ["diplomacy","logistics"]:
		var proposal:Dictionary=proposals.get(role,{})
		if proposal.is_empty():continue
		var urgent:bool=(role=="diplomacy" and proposal.get("action")=="extend" and int(proposal.get("remaining",0))==1) or (role=="logistics" and int(proposal.get("supply",100))<=50)
		if not urgent:continue
		var existing:int=ranked.find_custom(func(r):return r.get("role","")==role)
		if existing>=0:ranked[existing]["rank"]=90
		else:ranked.append({"type":"role","role":role,"proposal":proposal,"rank":90})
	ranked.sort_custom(func(a,b):return int(a["rank"])>int(b["rank"]))
	# Preserve at least one actual goal-related choice when warnings dominate.
	var picks:Array=ranked.slice(0,3)
	if not picks.any(func(x):return x["type"]=="role"):
		for row:Dictionary in ranked:
			if row["type"]=="role":
				if picks.size()>=3:picks[2]=row
				else:picks.append(row)
				break
	for i:int in range(picks.size()):
		var row:Dictionary=picks[i]
		var summary:=_paper(card,Color("#233b45"),true)
		summary.name="PriorityBriefChoice_%d" % i
		var button:Button
		match row["type"]:
			"risk":
				var port:int=int(row["id"])
				_label(summary,"%d. 항구 위험 · %s" % [i+1,_port_name(port)])
				_label(summary,"보류 시 현재 위험 조건을 남깁니다. 점령 결과는 확정하지 않습니다.")
				button=_button(summary,"현재 대응 조건 비교",_show_priority_port_comparison.bind(port,campaign.turn))
			"material":
				var risk:Dictionary=row["risk"]
				var material:String=risk["material"]
				_label(summary,"%d. %s 부족 · 현재 %s / 하한 %s" % [i+1,RES[material],_tonnes(risk["current"]),_tonnes(risk["floor"])])
				_label(summary,"공급 조건 비교 · 보류는 계약을 바꾸지 않습니다.")
				button=_button(summary,"실제 공급 대안 검토",_open_national_material_followup.bind(material,campaign.turn,campaign.get_instance_id()))
				button.disabled=not campaign.foreign_council_enabled()
			"role":
				var role:String=row["role"]
				var proposal:Dictionary=row["proposal"]
				_label(summary,"%d. %s · %s" % [i+1,COUNCIL_OFFICES[role],_advisor_title(role,proposal).get_slice(" · ",0)])
				_label(summary,"우선 이유 · "+("만료 임박·현재 부족" if int(row["rank"])==90 else "선택된 목표 관련 안건")+" · 지휘점 %d (보류 0)" % _advisor_points(role,proposal)).name="PriorityChoiceReason_%d" % i
				_label(summary,_review_consequence(role,proposal))
				var projected:=BudgetPlan.alternatives(campaign,role,proposal)
				_label(summary,_priority_budget_delta(held,projected))
				_label(summary,_council_goal_link(role,proposal))
				button=_button(summary,"토론·결정 검토",_priority_top_role.bind(role,proposal.duplicate(true),focus,scope))
		if button!=null:
			button.name="PriorityBriefReview_%d" % i
			button.custom_minimum_size.y=44
	if picks.is_empty():_label(card,"현재 집행 가능한 우선 안건 없음 · 목표 상태를 유지하거나 다른 업무를 검토하세요.")
	_button(card,"이번 달 추가 집행 보류",_hold_scenario_choices.bind(campaign.turn)).name="PriorityBriefHold"
	_button(card,"장기 정책·목표 상세",_jump_council_section.bind("NationalPolicyPlan",campaign.turn)).name="PriorityBriefPlan"
	_label(card,"위 순서는 확인된 위험·목표를 우선한 검토 순서입니다. 확정 전 자원 차감·승리 진척 없음.")

func _open_economic_strategy(stamp:int,scope:String) -> void:
	if not _program_context(stamp) or advisor_category!="priority" or scope!=_national_story_scope():return
	economic_strategy_open=not economic_strategy_open
	var y:=advisor_scroll.scroll_vertical
	_refresh_first_turn();advisor_scroll.set_deferred("scroll_vertical",y)

func _economic_strategy_label(metric:String,amount:int,signed:bool=false) -> String:
	return ("%+d백만" % amount if signed else "%d백만" % amount) if metric=="gold" else _tonnes(amount,signed)

func _economic_strategy_offer_caption(offer:Dictionary,review:Dictionary) -> String:
	var q:Dictionary=offer["quote"]
	var held:Dictionary=review["held"]
	match offer["type"]:
		"policy":
			return "정책 전환 · "+str(campaign.economy.POLICY_LABELS[q["to"]])+"\n보류 대비 "+_forecast_delta(held,offer["forecast"])+" · 즉시 차감 없음"
		"project":
			var spec:Array=campaign.economy.INFRASTRUCTURE[q["kind"]]
			return "%s · %s%s\n자금 %d백만 / 철강 %s / 부품 %s · 완공 %d턴 / 첫 반영 %d턴 정산\n완공 유지 시 시설 정격 월 +%s (전체 성과 미보장)%s" % [_port_name(q["id"]),spec[0]," 확장" if q["upgrade"] else "",q["cash"],_tonnes(q["steel"]),_tonnes(q["parts"]),q["ready"],offer["first_settlement"],_economic_strategy_label(spec[5],int(offer["rated"])), " · 남은 계획 내 반영 어려움" if int(offer["first_settlement"])-campaign.turn>int(review["horizon"]) else ""]
		"supply":
			var route:Dictionary=q["route"]
			return "%s · %s %s %s\n예상 정산 %s / %d백만 %s · 상대 관계 %s\n보류 대비 %s" % [_nation_name(route["partner"]),RES[route["resource"]],"수입" if route["direction"]=="buy" else "수출",_tonnes(route["quantity"]),_tonnes(q["delivered"]),int(q["delivered"])*int(q["price"]),"지출" if route["direction"]=="buy" else "수입",REL.get(campaign.diplomacy.relation(campaign.side,route["partner"]),"미확인"),_forecast_delta(held,offer["forecast"])]
	return ""

func _execute_economic_strategy(offer:Dictionary,stamp:int,scope:String) -> bool:
	if not _program_context(stamp) or advisor_category!="priority" or scope!=_national_story_scope():return false
	var live:=BudgetPlan.strategy_review(campaign)
	if not live.get("offers",[]).has(offer):return false
	var q:Dictionary=offer["quote"]
	var before:Dictionary=campaign.monthly_snapshot()
	var title:String
	var expected:String
	var role:String
	if offer["type"]=="project":
		if not campaign.economy.confirm_project(campaign,q):return false
		title=_port_name(q["id"])+" · "+str(campaign.economy.INFRASTRUCTURE[q["kind"]][0])
		expected="착공 · %d턴 완공 예정, 실제 생산 미확정" % q["ready"];role="administration"
	elif offer["type"]=="supply":
		if not BudgetPlan.confirm_supply_offer(campaign,q):return false
		var route:Dictionary=q["route"]
		title=_nation_name(route["partner"])+" · "+RES[route["resource"]]+" 계약"
		expected="계약 등록 · 실제 대금/물자는 월말 정산";role="diplomacy"
		if route["direction"]=="buy" and campaign.foreign_council_enabled():
			campaign.record_foreign_council_action(route["partner"],"oil" if route["resource"]=="oil" else "supply",campaign.diplomacy.relation(campaign.side,route["partner"]),route,q)
	else:return false
	campaign.record_council_dispatch(title,expected,before,{"role":role,"expected":expected,"goal_checked":true})
	advisor_result="명령 집행 완료 · "+title
	return true

func _review_economic_strategy(offer:Dictionary,stamp:int,scope:String) -> void:
	if not _program_context(stamp) or advisor_category!="priority" or scope!=_national_story_scope():return
	var live:=BudgetPlan.strategy_review(campaign)
	if not live.get("offers",[]).has(offer):return
	if offer["type"]=="policy":
		_review_economic_policy(offer["quote"]["to"],stamp,true);return
	var title:String="장기 민간 기반시설" if offer["type"]=="project" else "국제 교역 계약"
	_open_civic_review(title,_economic_strategy_offer_caption(offer,live)+"\n보류하면 이 비용·계약은 집행되지 않습니다. 취소 시 차감 없음.",_execute_economic_strategy.bind(offer.duplicate(true),stamp,scope),advisor_dialog)

func _render_economic_strategy(parent:VBoxContainer) -> void:
	if not campaign.staff_council_enabled or not campaign.economy.policy_tradeoffs:return
	var scope:=_national_story_scope()
	if economic_strategy_scope!=scope:economic_strategy_scope=scope;economic_strategy_open=false
	var toggle:=_button(parent,"경제·전략 통합회의 "+("접기" if economic_strategy_open else "검토"),_open_economic_strategy.bind(campaign.turn,scope))
	toggle.name="EconomicStrategyToggle";toggle.custom_minimum_size.y=44
	if not economic_strategy_open:return
	var r:=BudgetPlan.strategy_review(campaign)
	if r.is_empty():return
	var panel:=_paper(parent,Color("#31454a"),true)
	panel.name="EconomicStrategyCouncil"
	_display_heading(_label(panel,"경제·전략 통합회의 · "+_nation_name(campaign.side)),16)
	var held:Dictionary=r["held"]
	_label(panel,"국가 특성 · "+str(campaign.economy.SPECIALIZATIONS.data[campaign.side][0])+" / 남은 계획 %d개월" % r["horizon"])
	_label(panel,"이번 달 우선 검토: "+_policy_metric_label(r["metric"])+" · "+str({"reserve":"재정 여력 부족","cash_goal":"보유 자금 목표까지 부족","stock":"실제 비축 부족 또는 예상 부족","balance":"현재 운용 여력·기회비용 비교"}[r["reason"]])).name="EconomicStrategyPriority"
	_label(panel,"보류 · 자금 %d→%d백만 / 기준 예비금 %d백만" % [campaign.economy.gold,held["cash_due"],r["reserve"]]).name="EconomicStrategyHold"
	for row:Dictionary in r["rows"]:
		_label(panel,"%s %s → %s / 비축 하한 %s · 국내 %s / 수입 %s / 수출 %s" % [RES[row["resource"]],_tonnes(row["stock"]),_tonnes(row["projected"]),_tonnes(row["floor"]),_tonnes(row["domestic"],true),_tonnes(row["buy"]),_tonnes(row["sell"])])
	if not r["actual"].is_empty():
		_label(panel,"지난 월말 전체 변화 · "+_policy_effect_line(r["actual"])).name="EconomicStrategyActual"
		_render_priority_policy_actual(panel)
	if not r["project_notice"].is_empty():_label(panel,"기반시설 실제 보고 · "+r["project_notice"]).name="EconomicStrategyProjectActual"
	if not r["project"].is_empty():
		_label(panel,"진행 중 시설 · %d턴 완공 예정. 완공/중단까지 새 전국 사업 불가." % r["project"]["ready"])
	for tr:Dictionary in r["trade_actual"].slice(0,4):
		_label(panel,"실제 교역 · %s / %s %s / %s · 현재 %s" % [_nation_name(tr["partner"]),RES[tr["material"]],"수입" if tr["direction"]=="buy" else "수출",_tonnes(tr["amount"]),REL.get(tr["relation"],tr["relation"])])
	_dialogue_bubble(panel,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],"“보류 시에도 현재 정산이 이어집니다. 예비금을 지키고 지출과 목표를 비교합시다.”","재정 대안",_council_speaker("finance"))
	_dialogue_bubble(panel,COUNCIL_OFFICES["administration"],OFFICE_ICONS["administration"],"“정책 전환은 즉시 결산 기준을 바꾸지만 시설은 완공까지 비용과 시간이 듭니다.”","국내 대안",_council_speaker("administration"))
	_dialogue_bubble(panel,COUNCIL_OFFICES["diplomacy"],OFFICE_ICONS["diplomacy"],"“외국 계약은 실물 입고와 지급이 월말에 결정됩니다. 상대국 관계와 다른 수요자에 따라 달라질 수 있습니다.”","교역 대안",_council_speaker("diplomacy"))
	for offer:Dictionary in r["offers"]:
		var b:=_button(panel,_economic_strategy_offer_caption(offer,r),_review_economic_strategy.bind(offer.duplicate(true),campaign.turn,scope))
		b.name="EconomicStrategyOffer_"+offer["type"];b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;b.custom_minimum_size.y=44
	if r["offers"].is_empty():_label(panel,"현재 조건과 예비금을 충족하는 추가 대안이 없습니다.")
	_button(panel,"보류 · 현재 방침 및 기존 계약 유지",_hold_scenario_choices.bind(campaign.turn)).name="EconomicStrategyDefer"
	_label(panel,"새 명령은 따로 비교합니다. 한 달 예상이나 시설 정격을 3·6개월 확정 성과로 간주하지 않습니다.")

func _render_regular_council_comparison(proposals: Dictionary) -> void:
	# An immediately executed order keeps its verified receipt above forecasts.
	if advisor_result.begins_with("명령 집행 완료"):
		_render_council_latest_receipt()
	if campaign.staff_council_enabled:
		var scope:=_national_story_scope()
		if priority_group_scope!=scope:
			priority_group_scope=scope;priority_group_open.clear()
		_render_priority_brief(proposals)
		_render_world_council(advisor_details,_regular_headquarters_brief())
		_render_economic_strategy(advisor_details)
	var start:int=advisor_details.get_child_count()
	_render_regular_headquarters_brief()
	_render_regular_council_priority(proposals)
	_render_national_story(proposals)
	_priority_fold_tail(start,"strategy","상부 지시·국가 목표·장기 계획")
	start=advisor_details.get_child_count()
	_render_reserve_followup(advisor_details,proposals)
	_render_program_council(advisor_details)
	_render_policy_followup(advisor_details)
	_render_major_council(proposals)
	_render_long_council_plan(proposals)
	_render_opening_debate_reunion()
	_render_scenario_council_brief(proposals)
	_priority_fold_tail(start,"followups","참모 후속 안건·시나리오 서사")
	start=advisor_details.get_child_count()
	if campaign.turn>1:
		_render_council_port_response(advisor_details,campaign.last_council_dispatches())
		_render_deferred_move_expiry()
	_render_victory_progress()
	_render_opening_port_warnings()
	_render_deferred_move()
	_priority_fold_tail(start,"risk","항구 위험·실제 승리 진척·보류 안건")
	start=advisor_details.get_child_count()
	_render_current_council_dispatch(advisor_details)
	_render_last_council_dispatch(false)
	# Committed receipts remain uncollapsed after an actual command.
	if not advisor_result.begins_with("명령 집행 완료"):
		_priority_fold_tail(start,"results","지난 결과·이번 집행 기록")
	start=advisor_details.get_child_count()
	var sheet := _paper(advisor_details,Color("#263a49"),true)
	sheet.name = "RegularCouncilComparison"
	_display_heading(_label(sheet,"이번 달 결정 비교"),16)
	var held := BudgetPlan.forecast(campaign)
	_label(sheet,"지금부터 추가 집행 없이 턴을 끝내면 다음 달 자금 %d백만 · 석유 %s · 부품 %s" % [held["cash_due"],_tonnes(held["resources"]["oil"]),_tonnes(held["resources"]["parts"])])
	_label(sheet,"각 안건을 따로 실행한 예상입니다. 여러 안건의 수치를 그대로 더할 수 없습니다.")
	var primary_yard := int(campaign.goal.get("home",-1))
	var shortest := YardReadiness.earliest(YardReadiness.catalog(campaign,primary_yard,true))
	if not shortest.is_empty():
		var yard_line := _label(sheet,"본거지에서 가장 일찍 인도 가능: %s · %d턴 · %d백만 / 철강 %s" % [Hull.caption(shortest["id"]),shortest["due"],shortest["cost"],_tonnes(shortest["steel"])])
		yard_line.name = "CouncilYardHorizon"
	var compare_capital := _button(sheet,"조선·항만 개발 비교 "+("접기" if regular_capital_open else "보기"),_toggle_capital_review)
	compare_capital.name = "OpenCapitalReview"
	compare_capital.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if regular_capital_open:
		_render_capital_review(sheet,held)
	_render_council_economic_policy(sheet,held)
	_render_council_civil_toggle(sheet,held)
	var shown := 0
	for role: String in ["operations","logistics","administration","shipyard","finance","diplomacy","intelligence"]:
		var plan: Dictionary = proposals.get(role,{})
		if plan.is_empty():
			continue
		shown += 1
		var card := _paper(sheet,Color("#234048"),true)
		var title := _advisor_title(role,plan).get_slice(" · ",0)
		_display_heading(_label(card,COUNCIL_OFFICES[role]+" · "+title),15)
		_label(card,_review_consequence(role,plan))
		var relative := BudgetPlan.alternatives(campaign,role,plan)
		if relative.is_empty():
			_label(card,"상대 반응과 다음 달 효과를 확정할 수 없습니다.")
		else:
			_label(card,"보류와 비교 · "+_forecast_delta(held,relative))
			var reserve := BudgetPlan.reserve_comparison(held,relative)
			if int(reserve.get("adopted_buffer",0))<0:
				_label(card,"참모 예비금 기준에 %d백만 부족합니다." % -int(reserve["adopted_buffer"]))
			if int(relative["resources"]["oil"])<int(held["fleet_oil"]) and int(relative["resources"]["oil"])<int(held["resources"]["oil"]):
				_label(card,"남은 석유로는 다음 달 모든 함대의 1회 이동을 충당할 수 없습니다.")
		var pick := _button(card,"검토 · "+title,_open_advisor_role.bind(role))
		pick.name = "Compare_"+role
		pick.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var decide := _button(card,"결정 바로 보기",_open_council_decision_direct.bind(role,plan.duplicate(true),campaign.turn))
		decide.name = "DirectDecision_"+role
		decide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if shown==0:
		_label(sheet,"지금 검토할 수 있는 안건이 없습니다.")
	_priority_fold_tail(start,"compare","전체 안건·정책·투자 대안 비교")

# Existing civilian terms and settlement evaluator, used from the council.
# Comparing or cancelling does not issue any investment or create a receipt.
func _council_civil_context(turn_id: int) -> bool:
	return not playtest_session and advisor_dialog.visible and advisor_details_open and advisor_category in ["priority","home"] and advisor_terms.is_empty() and campaign.turn==turn_id and _action_allowed()

func _render_council_civil_toggle(parent: VBoxContainer, held: Dictionary) -> void:
	var civic := _button(parent,"민간 투자 대안 "+("접기" if council_civil_open else "비교"),_toggle_council_civil)
	civic.name = "CouncilCivilInvestmentToggle"
	civic.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if council_civil_open:
		_render_council_civil_investment(parent,held)

func _toggle_council_civil() -> void:
	if not _council_civil_context(campaign.turn):
		return
	var y := advisor_scroll.scroll_vertical
	council_civil_open = not council_civil_open
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _pick_council_civil_kind(kind: String, turn_id: int) -> void:
	if not _council_civil_context(turn_id) or not council_civil_open or not campaign.government.CIVIL_INVESTMENTS.has(kind):
		return
	var y := advisor_scroll.scroll_vertical
	council_civil_kind = kind
	council_civil_more = false
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _more_council_civil(turn_id: int) -> void:
	if not _council_civil_context(turn_id) or not council_civil_open:
		return
	var y := advisor_scroll.scroll_vertical
	council_civil_more = true
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",y)

func _render_council_civil_investment(parent: VBoxContainer, held: Dictionary) -> void:
	var panel := _paper(parent,Color("#233847"),true)
	panel.name = "CouncilCivilInvestment"
	_display_heading(_label(panel,"내정·재정 투자 회의"),15)
	_label(panel,"보류 · 월말 자금 %d백만 / 추가 지출 없음" % int(held["cash_due"]))
	_label(panel,"자국 항구의 상업·산업·민간 시설 복구를 비교합니다. 항구당 턴 1회만 가능하며, 집행 전 다시 확인합니다.")
	for kind: String in campaign.government.CIVIL_INVESTMENTS:
		var b := _button(panel,campaign.government.CIVIL_INVESTMENTS[kind]+(" · 선택" if kind==council_civil_kind else ""),_pick_council_civil_kind.bind(kind,campaign.turn))
		b.name = "CouncilCivilKind_"+kind
		b.disabled = kind==council_civil_kind
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var holding := _button(panel,"이번에는 보류 · 지출 없음",_council_plan_hold.bind(campaign.turn))
	holding.name = "CouncilCivilHold"
	var plans := BudgetPlan.civilian_candidates(campaign,council_civil_kind)
	if plans.is_empty():
		_label(panel,"현재 예비금·부품·항구 상태로 집행할 수 있는 후보가 없습니다.")
		return
	var limit := mini(plans.size(),12 if council_civil_more else 3)
	_label(panel,"후보 %d곳 중 %d곳 · 현재 예상 효과순" % [plans.size(),limit])
	for i in range(limit):
		var row: Dictionary = plans[i]
		var q: Dictionary = row["quote"]
		var effect := PackedStringArray()
		if int(row["cash_effect"]["net"])!=0 or q["kind"]=="commerce":
			effect.append("월 순증 %+d백만" % int(row["cash_effect"]["net"]))
		for resource: String in ["steel","food","oil","parts"]:
			if int(row["resources"][resource])!=0:
				effect.append(RES[resource]+" "+_tonnes(int(row["resources"][resource]),true))
		var official := _council_speaker("administration",{"port":int(q["id"])})
		var author := str(official.get("name","책임자 미임명"))
		if not official.is_empty():
			var trust: Dictionary = campaign.council_advice_record(str(official["key"]),"administration")
			if not str(trust["last"]).is_empty():
				author += " · "+_adviser_trust_label(int(trust["score"]))
		var b := _button(panel,"%s · %d백만 / 부품 %s · %s\n책임자 %s" % [_port_name(int(q["id"])),q["cash"],_tonnes(int(q["parts"]))," · ".join(effect) if not effect.is_empty() else "다음 달 생산 증가 미확정",author],_review_council_civil.bind(row.duplicate(true),campaign.turn))
		b.name = "CouncilCivilCandidate_%d" % int(q["id"])
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if plans.size()>limit and not council_civil_more:
		_button(panel,"다른 항구 후보 더 보기",_more_council_civil.bind(campaign.turn)).name = "CouncilCivilMore"

func _council_civil_description(q: Dictionary) -> String:
	return "시설 피해 %d%% → %d%%" % [q["was"],q["next"]] if q["kind"]=="repair" else "개발 수준 %d → %d" % [q["was"],q["next"]]

func _review_council_civil(row: Dictionary, turn_id: int) -> void:
	if not _council_civil_context(turn_id) or not council_civil_open:
		return
	var q: Dictionary = row.get("quote",{})
	if q.is_empty() or q.get("kind","")!=council_civil_kind or campaign.government.civil_investment_quote(campaign,int(q["id"]),str(q["kind"]))!=q:
		_show_blocker("내정 투자","항구 상태 또는 비용이 바뀌었습니다. 다시 비교하세요.")
		return
	var held := BudgetPlan.forecast(campaign)
	var plan := BudgetPlan.forecast(campaign,{},{ "role":"civil_investment","quote":q})
	if plan.is_empty():
		return
	var effect := BudgetPlan.recurring_cash_effect(held,plan,int(q["cash"]))
	var civil := _council_speaker("administration",{"port":int(q["id"])})
	var finance := _council_speaker("finance")
	var civil_name := str(civil.get("name","책임자 미임명 · 내정 검토"))
	var finance_name := str(finance.get("name","재정 참모 미임명 · 예산 검토"))
	var benefit := _investment_cash_caption(effect)
	var authors := {"person":str(civil.get("key","")),"finance":str(finance.get("key",""))}
	var history: Dictionary = campaign.council_advice_record(authors["person"],"administration") if not authors["person"].is_empty() else {}
	var judgment := "이번 달 끝까지 목표 유지 여부를 확인합시다."
	match str(history.get("last","")):
		"met":
			judgment = "지난 목표는 유지됐습니다. 이번에도 실제 월말 상태를 확인합시다."
		"partial":
			judgment = "지난번에는 일부만 유지됐습니다. 무리한 추가 지출은 삼갑시다."
		"missed":
			judgment = "지난 목표는 달성하지 못했습니다. 예비금과 보류 대안도 비교해야 합니다."
	var gap := int(plan["cash_due"])-int(q["reserve"])
	# Past outcomes change the actual staff recommendation, not the economy or
	# the player's ability to choose a legal order.
	var civil_stance := "조건부" if int(history.get("score",0))<0 else "찬성"
	var finance_stance := "보류 권고" if gap<0 else ("조건부" if int(effect["net"])<=0 else "찬성")
	var terms := "%s\n비용 %d백만 / 부품 %s · 집행 후 자금 %d백만\n%s(%s): %s %s\n%s(%s): 월말 %d백만 / 예비금 %d백만. %s\n보류 대비 예상 · %s\n취소 시 차감 없음" % [_council_civil_description(q),q["cash"],_tonnes(int(q["parts"])),q["balance"],civil_name,civil_stance,benefit,judgment,finance_name,finance_stance,plan["cash_due"],q["reserve"],"예비금이 %d백만 부족할 전망입니다." % -gap if gap<0 else "현재 예상으로는 예비금을 지킵니다.",_forecast_delta(held,plan)]
	_open_civic_review(_port_name(int(q["id"]))+" · "+campaign.government.CIVIL_INVESTMENTS[q["kind"]],terms,_execute_council_civil.bind(q.duplicate(true),held.duplicate(true),plan.duplicate(true),turn_id,authors.duplicate(true)),advisor_dialog)

func _execute_council_civil(q: Dictionary, held: Dictionary, plan: Dictionary, turn_id: int, authors: Dictionary = {}) -> bool:
	if not _council_civil_context(turn_id) or not council_civil_open or q.get("kind","")!=council_civil_kind:
		return false
	if campaign.government.civil_investment_quote(campaign,int(q.get("id",-1)),str(q.get("kind","")))!=q or q.has("error"):
		return false
	var current_authors := {"person":str(_council_speaker("administration",{"port":int(q["id"])}).get("key","")),"finance":str(_council_speaker("finance").get("key",""))}
	if authors!=current_authors:
		return false
	# Full re-quote: stale costs, treasury, other policies and changed forecasts
	# all require a new explicit confirmation rather than a silently changed plan.
	if BudgetPlan.forecast(campaign)!=held or BudgetPlan.forecast(campaign,{},{ "role":"civil_investment","quote":q})!=plan:
		return false
	var before: Dictionary = campaign.monthly_snapshot()
	var goals_before: Array = campaign.victory.council_progress(campaign)["rows"]
	var title := _port_name(int(q["id"]))+" · "+str(campaign.government.CIVIL_INVESTMENTS[q["kind"]])
	var expected := _council_civil_description(q)
	if not campaign.government.confirm_civil_investment(campaign,q):
		return false
	var goals_after: Array = campaign.victory.council_progress(campaign)["rows"]
	var review := {"role":"administration","port":int(q["id"]),"expected":expected,"goal_checked":true,"goals":_council_goal_changes(goals_before,goals_after),"projected_gold":int(plan["cash_due"])}
	for key: String in ["steel","food","oil","parts"]:
		review["projected_"+key]=int(plan["resources"][key])
	review["advice"] = {"person":authors["person"],"finance":authors["finance"],"kind":"investment","investment":q["kind"],"port":int(q["id"]),"was":int(q["was"]),"target":int(q["next"])}
	var actual := int(campaign.ports[int(q["id"])][q["field"]])
	campaign.record_council_dispatch(title,("시설 피해 %d%% → %d%%" if q["kind"]=="repair" else "개발 수준 %d → %d") % [q["was"],actual],before,review)
	advisor_result = "명령 집행 완료 · "+title
	return true

func _toggle_capital_review() -> void:
	var last_y := advisor_scroll.scroll_vertical
	regular_capital_open = not regular_capital_open
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",last_y)

func _render_capital_review(parent: VBoxContainer, held: Dictionary) -> void:
	var panel := _paper(parent,Color("#233847"),true)
	panel.name = "CapitalReview"
	_display_heading(_label(panel,"이번 턴 예산 배분"),15)
	var options := BudgetPlan.capital_options(campaign,held,capital_preferred_hull)
	if options.is_empty():
		_label(panel,"자국 본거지에서 집행할 수 있는 예산안이 없습니다.")
		return
	_label(panel,"예비금 기준 %d백만 · 비교만으로 발주하거나 개발하지 않습니다." % options["reserve_now"])
	_render_capital_staff_debate(panel,options)
	var ship: Dictionary = options["yard"]
	var alternate: Dictionary = options["alternate"]
	if not options["choices"].is_empty():
		_label(panel,"비교할 함정")
		var pick := _roomy_option(panel,"비교할 함정")
		pick.name = "CapitalBuildChoice"
		for possible: Dictionary in options["choices"]:
			var label := "%s · %d백만 · %d턴 인도" % [Hull.caption(possible["id"]),possible["cost"],possible["due"]]
			_item(pick,label,possible["id"])
			pick.set_item_tooltip(pick.item_count-1,label)
		if not _select_value(pick,ship.get("id","")):
			_unselect_option(pick)
		pick.item_selected.connect(func(i:int): _choose_capital_hull(str(pick.get_item_metadata(i))))
	var guidance: Dictionary = options["guidance"]
	var hints := {
		"both":"둘 다 집행해도 현재와 월말 예비금을 지킬 수 있습니다.",
		"either":"두 안건 중 하나만 선택하면 예비금을 지킬 수 있습니다.",
		"yard":"예비금을 지키려면 이번 턴엔 건조만 하고 상업 개발은 미루세요.",
		"commerce":"예비금을 지키려면 이번 턴엔 상업 개발만 하고 건조는 미루세요.",
		"hold_choice":"지금은 둘 다 보류하면 예비금을 지킬 수 있습니다.",
		"hold_floor":"둘 다 보류해도 예비금 기준에 미달합니다. 새 지출보다 자금 확보가 먼저입니다.",
		"no_options":"이번 턴에 비교할 집행안이 없습니다."
	}
	var advice := _label(panel,hints[guidance["action"]] if alternate.is_empty() else "이 함정으로는 두 안건을 함께 하기 어렵지만, 다른 함정을 고르면 상업 개발도 할 수 있습니다.")
	advice.name = "CapitalReserveGuidance"
	var causes := {"cash":"현재 자금이 부족합니다.","steel":"선택한 함정을 발주할 철강이 부족합니다.","reserve_now":"지금 둘 다 집행하면 즉시 예비금이 부족합니다.","reserve_month":"지금 결제는 가능하지만 둘 다 집행하면 월말 예비금이 부족합니다."}
	var reason: String=guidance["hold_reason"] if guidance["action"]=="hold_floor" else guidance["both_reason"]
	if guidance["action"]!="hold_floor" and causes.has(reason):
		_label(panel,causes[reason])
	elif guidance["action"]=="hold_floor":
		_label(panel,"지금 잔액이 기준 미만입니다." if reason=="reserve_now" else "월말 예상 잔액이 기준 미만입니다.")
	if ship.is_empty():
		_label(panel,"본거지에 지금 발주 가능한 함정이 없습니다.")
	else:
		_label(panel,"%s · %s · %d턴 인도" % [Hull.caption(ship["id"]),"재건조" if ship["held"] else "신규 건조",ship["due"]])
	if int(options["commerce_cost"])<0:
		_label(panel,"본거지 상업 개발은 이번 턴에 할 수 없습니다.")
	else:
		_label(panel,"%s 상업 개발 · 보유 시 월 세입 증가" % _port_name(int(options["home"])))
	if not alternate.is_empty():
		var alt_panel := _paper(panel,Color("#29463d"),true)
		alt_panel.name = "CapitalAlternative"
		var hull: Dictionary = alternate["ship"]
		_display_heading(_label(alt_panel,"예비금을 지키는 조선 대안"),15)
		_label(alt_panel,"%s · %s · %d백만 · %d턴 인도" % [Hull.caption(hull["id"]),str(Hull.spec(hull["id"]).get("kind","")),hull["cost"],hull["due"]])
		var difference:int=alternate["due_delta"]
		var timing := "인도 시점 같음" if difference==0 else "%d턴 더 빠름" % -difference if difference<0 else "%d턴 더 늦음" % difference
		_label(alt_panel,"원안보다 %d백만 절약 · %s. 함종에 따른 역할 차이는 별도로 고려하세요." % [alternate["saved"],timing])
		_label(alt_panel,"이 함정과 상업 개발을 함께 하면 즉시 %d백만 · 월말 예상 %d백만 보유" % [alternate["cash_now"],alternate["cash_due"]])
		var next := _button(alt_panel,"대안 함정 비용 확인",_review_capital_build.bind(int(options["home"]),str(hull["id"]),true))
		next.name = "CapitalAlternativeReview"
		next.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for row: Dictionary in options["rows"]:
		var info := {"hold":"둘 다 보류","yard":"건조만","commerce":"상업 개발만","both":"이번 턴 둘 다"}
		var name: String = row["key"]
		var item := _paper(panel,Color("#2c414e"),true)
		item.name = "Capital_"+name
		_display_heading(_label(item,info[name]),14)
		if row["month"].is_empty():
			var deficits: PackedStringArray = []
			if int(row["cash_now"])<0:
				deficits.append("자금 %d백만" % -int(row["cash_now"]))
			if int(row["steel_now"])<0:
				deficits.append("철강 "+_tonnes(-int(row["steel_now"])))
			_label(item,"지금 집행 불가 · "+" · ".join(deficits)+" 부족. 월말 정산은 당겨 쓸 수 없습니다." if not deficits.is_empty() else "현재 조건에서 예상치를 계산할 수 없습니다.")
			continue
		_label(item,"즉시 %d백만 지출 → %d백만 보유 · 철강 %s 남음" % [row["cost"],row["cash_now"],_tonnes(row["steel_now"])])
		if int(row["reserve_gap"])>0:
			_label(item,"즉시 예비금보다 %d백만 적습니다." % row["reserve_gap"])
		var forecast: Dictionary = row["month"]
		_label(item,"월말 자금 %d백만" % forecast["cash_due"])
		if name in ["commerce","both"]:
			var effect: Dictionary = row["cash_effect"]
			var recurring := _label(item,"보류 대비 · "+_investment_cash_caption(effect))
			recurring.name = "CapitalInvestmentCashEffect"
			if name=="commerce":
				var timing := _label(item,_investment_payback_caption(effect))
				timing.name = "CapitalCommercePayback"
		var shortfall: int = row["month_gap"]
		if shortfall>0:
			_label(item,"월말 예비금보다 %d백만 적습니다." % shortfall)
	_label(panel,"현재 생산·교역 기준입니다. 새 명령과 상대 행동은 미반영입니다.")
	if not ship.is_empty() and ship["affordable"]:
		var review := _button(panel,"조선 비용 확인",_review_capital_build.bind(int(options["home"]),str(ship["id"])))
		review.name = "CapitalYardReview"
	if int(options["commerce_cost"])>=0 and int(options["commerce_cost"])<=campaign.economy.gold:
		var debate := _button(panel,"상업 개발 토론",_open_advisor_role.bind("administration"))
		debate.name = "CapitalCommerceDebate"

const CAPITAL_STAFF_LABELS := {"hold":"둘 다 보류","yard":"선택한 함정만 발주","commerce":"상업 개발만","both":"선택한 함정과 상업 개발","alternate":"대안 함정과 상업 개발"}

func _render_capital_staff_debate(panel: VBoxContainer, options: Dictionary) -> void:
	var list := _button(panel,"조선·재정·내정 토론 "+("접기" if capital_debate_open else "듣기"),_toggle_capital_debate)
	list.name = "CapitalStaffDebateToggle"
	list.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not capital_debate_open:
		return
	var board := _paper(panel,Color("#293d49"),true)
	board.name = "CapitalStaffDebate"
	var positions := BudgetPlan.capital_staff_positions(options)
	var ship: Dictionary = options["yard"]
	var alt: Dictionary = options["alternate"]
	for role: String in ["shipyard","finance","administration"]:
		var card := _paper(board,Color("#344a54") if capital_heard_role==role else Color("#273b46"),true)
		card.name = "CapitalStaff_"+role
		_office_heading(card,role,{"port":options["home"]} if role=="administration" else {})
		var plan: Dictionary = positions[role]
		var focus: String = plan["key"]
		var speech := ""
		match role:
			"shipyard":
				if focus=="yard":
					var kind: String = Hull.spec(ship["id"]).get("kind","함정")
					speech = "필요한 전력이 %s라면 값만 보고 바꿀 수 없습니다. 저는 %s 원안을 놓치고 싶지 않습니다." % [kind,Hull.caption(ship["id"])]
				elif focus=="alternate":
					speech = "원안 그대로는 예비금을 지키기 어렵습니다. 대안은 먼저 받을 수 있더라도 같은 역할을 맡을 수 있는지 살펴야 합니다."
				else:
					speech = "예비금을 유지하며 집행할 발주안이 없습니다. 이번 턴은 발주를 미루는 편이 낫겠습니다."
			"finance":
				speech = "이번에는 둘 다 미룹시다. 월말까지 현금이 있어야 예정에 없던 지출에도 대응할 수 있습니다."
				if not options["guidance"]["hold_reason"].is_empty():
					speech = "둘 다 보류해도 예비금 기준에는 못 미칩니다. 다른 새 지출보다 자금을 확보해야 합니다."
				elif not alt.is_empty():
					speech += " 꼭 발주해야 한다면 대안 쪽이 부담은 덜합니다."
			"administration":
				if focus=="alternate":
					speech = "원안의 함종이 꼭 필요한 게 아니라면 대안을 택하죠. 남는 돈으로 항구를 키우면 다음 달부터 숨통이 트입니다."
				elif focus in ["both","commerce"]:
					var freight := " 함정은 다음 턴에 다시 보죠." if focus=="commerce" else ""
					speech = "항구를 계속 보유하면 상업 개발로 매월 세입을 늘릴 수 있습니다."+freight
				else:
					speech = "예비금을 지키면서 상업 개발을 할 수 없습니다. 다음 월말 정산 뒤 다시 검토합시다."
		var line := _label(card,"“%s”" % speech)
		line.name = "CapitalStaffLine_"+role
		var adopt := _button(card,"검토 기준 · "+CAPITAL_STAFF_LABELS[focus],_select_capital_staff_focus.bind(role))
		adopt.name = "CapitalStaffFocus_"+role
		adopt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if positions.has(capital_heard_role):
		var focus: Dictionary = positions[capital_heard_role]
		var rec := _label(board,"내 검토 기준: %s · 즉시 %d백만 · 월말 예상 %d백만" % [CAPITAL_STAFF_LABELS[focus["key"]],focus["cash_now"],focus["month"]])
		rec.name = "CapitalStaffSelectedPlan"
		var response := _paper(board,Color("#31464f"),true)
		response.name = "CapitalStaffRebuttal"
		var counter: String = {"shipyard":"finance","finance":"administration","administration":"shipyard"}[capital_heard_role]
		_office_heading(response,counter,{"port":options["home"]} if counter=="administration" else {})
		var message := ""
		match capital_heard_role:
			"shipyard":
				var retained := int(positions["finance"]["cash_now"])-int(focus["cash_now"])
				message = "당장 발주하면 다른 안건에 손댈 여유가 줄어듭니다. 먼저 무엇을 미룰지 정해 두시죠." if retained>0 else "지출 보류에 동의합니다. 월말 잔액을 확인한 뒤 다시 보죠."
			"finance":
				message = "지금은 보류할 수 있습니다. 다만 상업 개발의 세입 증가도 그만큼 늦어집니다." if positions["administration"]["key"]!="hold" else "지금은 개발보다 예비금을 우선하고, 월말에 다시 보겠습니다."
			"administration":
				if focus["key"]=="alternate":
					message = "그 대체 함정은 %s입니다. 원안과 다른 함종이면 함대에서 맡을 역할도 달라집니다." % str(Hull.spec(alt["ship"]["id"]).get("kind","다른 설계"))
				elif focus["key"]=="commerce":
					message = "상업 개발만 고르면 이번 달 발주는 빠집니다. 인도 시점도 다시 계산해야 합니다."
				elif focus["key"]=="both":
					message = "둘 다 할 수 있다면 이견은 없습니다. 다만 새 함정이 올 때까지 기존 함대가 버텨야 합니다."
				else:
					message = "이번 달 발주하지 않는 쪽에 동의합니다. 지금 잡혀 있는 조선 일정은 그대로입니다."
		_label(response,"“%s”" % message)
		var held: Dictionary = positions["finance"]
		var difference_now := int(held["cash_now"])-int(focus["cash_now"])
		var difference_month := int(held["month"])-int(focus["month"])
		if focus["key"]!="hold":
			var comparison := _label(board,"보류 대비 자금 변화 · 지금 %+d백만 · 월말 %+d백만" % [-difference_now,-difference_month])
			comparison.name = "CapitalStaffCostOfChoice"
		if focus["key"] in ["both","alternate"]:
			_label(board,"두 안건은 따로 승인합니다. 첫 집행 후 남은 안건의 견적과 예비금은 다시 확인하세요.")
		for kind: String in ["build","commerce"]:
			var reviewed := BudgetPlan.capital_staff_review(options,capital_heard_role,kind)
			if reviewed.is_empty():
				continue
			var caption := ("%s 견적 열기" % Hull.caption(reviewed["hull"])) if kind=="build" else ("%s 상업 개발 견적 열기" % _port_name(reviewed["home"]))
			var quote_button := _button(board,caption,_open_capital_staff_quote.bind(capital_heard_role,kind,reviewed,campaign.turn,campaign.side))
			quote_button.name = "CapitalStaffQuote_"+kind
			quote_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label(board,"검토 기준을 바꿔도 집행하거나 저장하지 않습니다. 기존 비용 확인과 안건 결정은 별개입니다.")

func _open_capital_staff_quote(role: String, kind: String, reviewed: Dictionary, turn: int, side: String) -> void:
	if playtest_session or not advisor_dialog.visible or not _action_allowed():
		return
	var compared := BudgetPlan.capital_options(campaign,{},capital_preferred_hull)
	var actual := BudgetPlan.capital_staff_review(compared,role,kind)
	if campaign.turn!=turn or side!=campaign.side or role!=capital_heard_role or actual.is_empty() or actual!=reviewed:
		advisor_result = "예산이나 안건이 바뀌었습니다. 토론의 새 견적을 확인하세요."
		var previous_y := advisor_scroll.scroll_vertical
		_refresh_first_turn()
		advisor_scroll.set_deferred("scroll_vertical",previous_y)
		return
	var home: int = reviewed["home"]
	if kind=="build":
		if not _select_value(build_port,home):
			return
		_build_choices()
		if not _select_value(build_ship,reviewed["hull"]):
			return
	else:
		if not _select_managed_development(home):
			return
		_refresh_development_note()
	var bill := _spending_quote(kind)
	if bill.has("error") or int(bill.get("port",-1))!=home or int(bill.get("cash",-1))!=int(reviewed["cost"]):
		advisor_result = str(bill.get("error","비용이 바뀌었습니다. 견적을 다시 여세요."))
		_refresh_first_turn()
		return
	_close_council()
	_open_tab(0 if kind=="build" else 1)
	_require_spending_review(kind,{})

func _toggle_capital_debate() -> void:
	var position := advisor_scroll.scroll_vertical
	capital_debate_open = not capital_debate_open
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",position)

func _select_capital_staff_focus(role: String) -> void:
	var position := advisor_scroll.scroll_vertical
	capital_heard_role = role if role in ["shipyard","finance","administration"] else ""
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",position)

func _choose_capital_hull(hull: String) -> void:
	var position := advisor_scroll.scroll_vertical
	capital_preferred_hull = hull
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",position)

func _review_capital_build(home: int, hull: String, use_alternate: bool = false) -> void:
	if playtest_session or not _action_allowed():
		return
	var compared := BudgetPlan.capital_options(campaign,{},capital_preferred_hull)
	var offer: Dictionary = compared.get("alternate",{}).get("ship",{}) if use_alternate else compared.get("yard",{})
	if offer.is_empty() or not offer["affordable"] or str(offer["id"])!=hull or int(compared.get("home",-1))!=home or not _select_value(build_port,home):
		_refresh_first_turn()
		return
	_build_choices()
	if not _select_value(build_ship,hull):
		return
	_close_council()
	_open_tab(0)
	_require_spending_review("build",{})

func _refresh_council_tab_labels() -> void:
	# Short tab labels keep both words and counts readable at 320–412 CSS px.
	var compact: bool = get_viewport_rect().size.x<540
	advisor_priority_button.text = "우선" if compact else "우선 과제"
	advisor_priority_button.tooltip_text = "우선 과제"
	for category: String in COUNCIL_TABS:
		var button: Button = advisor_category_buttons[category]
		var full: String = {"fleets":"함대","home":"내정·재정","foreign":"외교·정보"}[category]
		var short: String = {"fleets":"함대","home":"내정","foreign":"외교"}[category]
		var count: int = int(button.get_meta("agenda_count",0))
		button.text = "%s %d" % [short if compact else full,count]
		button.tooltip_text = "%s · %d건" % [full,count]

func _fit_advisor_frame() -> void:
	if not advisor_dialog.visible:
		return
	_refresh_council_tab_labels()
	_sync_council_scene()
	var area := get_viewport_rect().size
	var portrait := area.x < area.y
	var pixels := get_window().size
	var compact_landscape := not portrait and pixels.y<440
	var compact_mobile := pixels.x<=500 or compact_landscape
	_compact_meeting_layout(advisor_dialog,compact_mobile)
	var touch_min := ceilf(44*maxf(area.x/maxi(pixels.x,1),area.y/maxi(pixels.y,1)))
	advisor_note.text = str(advisor_note.get_meta("council_header_compact" if compact_mobile else "council_header_full",advisor_note.text))
	regular_council_personnel.text = "인사" if compact_mobile else "인사·교육"
	regular_council_personnel.custom_minimum_size = Vector2(maxf(52,touch_min) if compact_mobile else 112,maxf(44,touch_min) if compact_mobile else 46)
	for button in council_footer_buttons:
		button.custom_minimum_size.y = maxf(46,touch_min) if compact_mobile else 54
	for button: Button in advisor_priority_button.get_parent().get_children():
		button.custom_minimum_size.y = 44 if compact_mobile else UI_TAP_HEIGHT
	for button: Button in advisor_quick_sections.get_children():
		button.custom_minimum_size.y = maxf(44,touch_min) if compact_mobile else maxi(44,UI_TAP_HEIGHT)
	for button in [trial_office_button,council_budget_button]:
		button.custom_minimum_size.y = maxf(44,touch_min) if compact_mobile else 46
	if compact_mobile:
		for entry in advisor_details.find_children("*","Button",true,false):
			var button := entry as Button
			button.custom_minimum_size.y = maxf(touch_min,button.custom_minimum_size.y)
	_fit_advisor_type(advisor_dialog,compact_landscape)
	var wide: float = 850 if compact_landscape else 690
	var desired := Vector2i(int(minf(wide,area.x-18)),int(minf(640,area.y-45))) if not portrait else Vector2i(int(minf(720,area.x-12)),int(minf(700,area.y-56)))
	advisor_dialog.size = desired
	advisor_dialog.move_to_center()

func _fit_advisor_type(node: Node, spacious: bool) -> void:
	if node is Label or node is Button:
		var control := node as Control
		if not control.has_meta("council_text_base"):
			var explicit := control.has_theme_font_size_override("font_size")
			control.set_meta("council_text_base",control.get_theme_font_size("font_size") if explicit else 0)
		var base: int = int(control.get_meta("council_text_base"))
		if spacious:
			control.add_theme_font_size_override("font_size",maxi(19,base))
		elif base>0:
			control.add_theme_font_size_override("font_size",base)
		elif control.has_theme_font_size_override("font_size"):
			control.remove_theme_font_size_override("font_size")
	for child in node.get_children():
		_fit_advisor_type(child,spacious)

func _priority_card(label: String, role: String, offer: Dictionary, baseline: Dictionary) -> void:
	var card := _paper(advisor_details,Color("#234048"),true)
	_display_heading(_label(card,label),15)
	if offer.get("direct",false):
		_label(card,"직접 명령 · 내정 공석")
	else:
		_office_heading(card,role)
	_label(card,_advisor_title(role,offer))
	if role=="finance" and offer.get("action","")!="oil_route":
		_label(card,"교역에 쓸 수 있는 현금이 줄어듭니다. 수입 물량은 늘지 않습니다.")
	else:
		_label(card,"보류 대비 다음 달: "+_forecast_delta(baseline,BudgetPlan.alternatives(campaign,role,offer)))
	if role=="administration":
		_label(card,"인접 교전국 항구 %d곳 · 다음 달부터 세입 +%d백만(보유 시)" % [int(offer.get("exposure",0)),campaign.economy.COMMAND_COMMERCE_BONUS])
	var review := _button(card,_with_cp("검토",_advisor_points(role,offer)),_open_advisor_role.bind(role,offer))
	review.autowrap_mode = TextServer.AUTOWRAP_OFF

func _direct_commerce(estimate: Dictionary) -> Dictionary:
	if not strategy_trial.posting(campaign,"administration").is_empty() or strategy_trial.remaining() < _cp("commerce"):
		return {}
	var choice := BudgetPlan.commerce(campaign,estimate,_cp("commerce"))
	if not choice.is_empty():
		choice["direct"] = true
	return choice

func _open_directive_hearing(selected: Dictionary) -> void:
	if not playtest_session or not advisor_dialog.visible or is_instance_valid(headquarters_dialog):
		return
	var choices: Array[Dictionary] = strategy_trial.hearing_options(campaign,BudgetPlan.forecast(campaign))
	if selected not in choices:
		return
	var issue_turn: int = int(strategy_trial.directive["issued"])
	var stage_turn: int = campaign.turn
	var ui := _headquarters_window("상부에 내 의견 건의")
	var dialog: AcceptDialog = ui[0]
	var body: VBoxContainer = ui[1]
	_display_heading(_label(body,selected["title"]),17)
	_label(body,"보고실. 상부는 변경안보다 먼저 그 대가를 묻습니다.")
	_dialogue_bubble(body,"나 · 함대 지휘관",OFFICE_ICONS["operations"],"“"+selected["basis"]+"”","나의 건의",{})
	var mover := _council_speaker("operations")
	if not mover.is_empty():
		var line: String = {
			"extend":"“시간을 더 벌어도 그동안 경계할 함대는 남겨야 합니다.”",
			"conditional":"“중간 보고를 넘기기 전에는 다른 공사와 출항이 같은 예산을 쓴다는 점을 잊지 마십시오.”",
			"alternative":"“대안을 택하면 당장 묶이는 함대와 항구 방어의 우선순위도 바뀝니다.”"
		}.get(selected["id"],"")
		_dialogue_bubble(body,COUNCIL_OFFICES["operations"],OFFICE_ICONS["operations"],line,"작전 검토",mover)
	var accountant := _council_speaker("finance")
	if not accountant.is_empty():
		var projection := BudgetPlan.forecast(campaign)
		_dialogue_bubble(body,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],
			"“새 명령 없이 정산하면 다음 달에는 자금 %d백만, 석유 %s가 남습니다.”" % [projection["cash_due"],_tonnes(int(projection["resources"]["oil"]))],"재정 검토",accountant)
	var original: Dictionary = strategy_trial.directive
	_label(body,"원안: %d턴까지 · 달성 시 신임 +5" % (int(original["deadline"])-1))
	_label(body,"채택되면: %d턴까지 · 달성 시 신임 +%d" % [int(selected["deadline"])-1,int(selected["credit"])])
	if selected["id"]=="conditional":
		_label(body,"별도 약속: %d턴 정산 직후 실제 자금 %d백만 이상. 놓치면 최종 목표를 달성해도 지시 미이행입니다." % [int(selected["checkpoint_turn"])-1,selected["checkpoint_cash"]])
	var policy: Dictionary = strategy_trial.board_policy(campaign)
	_label(body,"결정권자가 중시하는 것: "+str(policy["focus"]))
	_label(body,"건의는 지시당 한 번. 회신만으로 자원이나 신임은 바뀌지 않습니다.")
	dialog.ok_button_text = "상부 재가 요청"
	dialog.add_cancel_button("회의로")
	_enable_setup_touch_scroll(body,false)
	dialog.confirmed.connect(func():
		var outcome: Dictionary = {}
		if campaign.turn==stage_turn and int(strategy_trial.directive.get("issued",-1))==issue_turn and _action_allowed():
			outcome = strategy_trial.lodge_hearing(campaign,BudgetPlan.forecast(campaign),selected)
		dialog.hide()
		dialog.queue_free()
		_show_hearing_decision.call_deferred(outcome))
	_fit_headquarters(dialog)

func _show_hearing_decision(outcome: Dictionary) -> void:
	if not advisor_dialog.visible:
		return
	advisor_result = "상부 회신 · "+("채택" if outcome.get("approved",false) else "원안 유지") if not outcome.is_empty() else "상황이 바뀌어 건의가 접수되지 않았습니다."
	_refresh_first_turn()
	var ui := _headquarters_window("상부 재가 결과")
	var dlg: AcceptDialog = ui[0]
	var body: VBoxContainer = ui[1]
	if outcome.is_empty():
		_label(body,advisor_result)
	else:
		feedback_sound.play_cue("council")
		_display_heading(_label(body,advisor_result),17)
		_label(body,"회의실로 돌아오자 상부의 회신이 도착했습니다.")
		var national := "본거지와 외곽 거점을 함께 살피시오."
		if outcome["id"]=="conditional":
			national = "최종 보고만 기다리지 않겠습니다. 중간 장부부터 보겠소."
		_leadership_exchange(body,national,outcome["decision"])
		var report := strategy_trial.conditional_report_line()
		if not report.is_empty():
			_label(body,report)
		_label(body,"실제 목표: %s · %d턴까지" % [strategy_trial.order_title(strategy_trial.directive["kind"]),int(strategy_trial.directive["deadline"])-1])
		_label(body,"재가가 났습니다. 회의로 돌아가 새 계획을 집행하세요. 자원은 아직 사용하지 않았습니다." if outcome["approved"] else "상부가 회의의 대안을 채택하지 않았습니다. 기존 지시와 기한이 유지되며 건의만으로 신임은 낮아지지 않습니다.")
	dlg.ok_button_text = "회의로 돌아가기"
	dlg.confirmed.connect(dlg.queue_free)
	_enable_setup_touch_scroll(body,false)
	_fit_headquarters(dlg)

func _commit_council_defense(expected_turn: int, issued: int) -> void:
	var o: Dictionary = strategy_trial.directive
	var points := _cp("fortify")
	if not _action_allowed() or campaign.turn!=expected_turn or int(o.get("issued",-1))!=issued or o.get("kind","")!="fortify" or strategy_trial.order_is_met(campaign) or strategy_trial.remaining()<points:
		return
	var before_goal: Array = campaign.victory.council_progress(campaign)["rows"]
	var ok: bool = campaign.government.invest(campaign,int(campaign.goal["home"]),"defense")
	if ok:
		strategy_trial.spent += points
		council_choices.record_victory(campaign.turn,"본거지 요새 강화",before_goal,campaign.victory.council_progress(campaign)["rows"])
	advisor_result = "본거지 요새 강화 완료" if ok else "자금 또는 이번 달 항구 투자 한도를 확인하세요."
	_finish_command(ok,"본거지 요새 강화")
	_refresh_first_turn()

func _refresh_order_from_council(choice: String) -> void:
	var ok: bool = strategy_trial.answer(choice)
	advisor_result = "상부 지시 경로를 선택했습니다. 후속 명령으로 이행하세요." if ok else "이미 답변했거나 가능한 대안이 없습니다."
	_refresh_first_turn()
	advisor_scroll.set_deferred("scroll_vertical",0)

func _commit_council_budget_order(expected_turn: int, expected_kind: String) -> void:
	var o: Dictionary = strategy_trial.directive
	if campaign.turn!=expected_turn or o.get("kind","")!=expected_kind or expected_kind not in ["fuel","reserve"] or not _action_allowed():
		return
	var target := maxi(int(campaign.trade.cash_reserve),int(o.get("cash_floor",0)))
	if int(campaign.economy.gold)<target or strategy_trial.order_is_met(campaign):
		return
	_set_trade_reserve("liquidity",target)
	advisor_result = "예비금 정책을 설정했습니다. 완료 여부는 기한에 평가합니다."
	_finish_command(true,"예비금 정책")
	_refresh_first_turn()

func _directive_move_offer() -> Dictionary:
	if strategy_trial.directive.get("kind","") != "ready" or strategy_trial.order_is_met(campaign):
		return {}
	if strategy_trial.posting(campaign,"operations").is_empty():
		return {}
	var candidate_move := _first_move_offer(-1,int(campaign.goal.get("home",-1)),70)
	if not candidate_move.is_empty():
		candidate_move["directive"] = true
	return candidate_move

func _leader_speaker(row: Array) -> Dictionary:
	if row.size()<3:
		return {}
	var name: String = str(row[1])
	var title: String = str(row[2])
	return {"key":Representative.portrait_key(name),"name":name,"civilian":Representative.civilian(name),"office_mark":Representative.office_mark(campaign.side,title)}

func _render_leadership_dialogue(parent: Control, order: Dictionary, met: bool) -> void:
	var date: Array = campaign.current_date()
	var roster := Representative.leadership(campaign.side,int(date[0])*100+int(date[1]))
	var head: Array = roster["head"]
	var cabinet: Array = roster["cabinet"]
	var kind: String = str(order.get("kind",""))
	var national: String = {
		"fortify":"본거지를 지키되 다른 거점까지 무리하게 비우진 마시오.",
		"ready":"본거지를 비워 둔 채 다른 전선을 지킬 수는 없소. 당장 움직일 함대가 필요합니다.",
		"fuel":"급한 임무부터 고르시오. 다음 달에도 출항할 수 있어야 합니다.",
		"reserve":"당장 쓸 돈과 비상시에 남길 돈을 구분하시오.",
	}.get(kind,"전력과 재정을 함께 살피시오.")
	var terms: String = "이대로 지켜 주시오. 사정이 달라지면 다시 보고하십시오." if met else {
		"fortify":"함대가 본거지 앞에 묶여 있으면 다른 항구를 도울 수 없습니다. 항구 자체의 방비를 먼저 살피십시오.",
		"ready":"지금은 증원이 필요합니다. 어느 항구의 함대를 불러올지는 다른 곳의 방비를 보고 정하십시오.",
		"fuel":"급하지 않은 출항은 미룹시다. 막상 함대가 필요한 날에 연료가 없다면 더 큰 손해입니다.",
		"reserve":"비상시에 쓸 몫부터 남기십시오. 꼭 해야 할 지출이 있다면 참모들의 근거를 듣고 다시 보고해 주십시오.",
	}.get(kind,"참모들의 의견을 듣고 방침을 보고하십시오.")
	_label(parent,"게임 내 대화 · 실제 발언 인용 아님")
	if not head.is_empty():
		var combined := cabinet.is_empty()
		var policy_line := terms if combined and met else national+(" "+terms if combined else "")
		if not combined and met:
			policy_line = "지금의 배치라면 이 방침을 지킬 수 있겠소. 상황이 달라지면 먼저 알려 주시오."
		_dialogue_bubble(parent,"대표자 · "+str(head[2]),"diplomacy","“"+policy_line+"”","상부 지시" if combined else "국가 방침",_leader_speaker(head))
	if not cabinet.is_empty():
		_dialogue_bubble(parent,"내각책임자 · "+str(cabinet[2]),"home","“"+terms+"”","상부 지시",_leader_speaker(cabinet))
	elif head.is_empty():
		_label(parent,national+" "+terms)
	var effects := _paper(parent,Color("#263943"),true)
	effects.name = "HeadquartersDirectiveTerms"
	_display_heading(_label(effects,"이행 조건 · %s" % ["현재 충족" if met else "아직 미충족"]),15)
	var detail := "지금 상태를 보고 기한까지 유지하세요." if met else strategy_trial.order_explanation(kind,campaign)
	if not detail.is_empty():
		_label(effects,detail)

func _directive_staff_voice(kind: String) -> String:
	match kind:
		"fortify": return "“부두 자체를 방비하면 함대를 여기 붙들어 둘 필요는 없습니다.”"
		"ready": return "“어느 항구에서 함대를 데려올까요? 그곳의 경계를 맡을 전력도 남겨야 합니다.”"
		"fuel": return "“급하지 않은 출항을 미룰 수는 있습니다. 다만 외곽 거점에서 연락이 오면 바로 갈 함대는 남겨야 합니다.”"
		"reserve": return "“수리와 보급을 모두 미룰 수는 없습니다. 이번 달 출항에 필요한 것부터 예산에 넣시죠.”"
	return ""

func _render_directive() -> void:
	var o: Dictionary = strategy_trial.directive
	var policy: Dictionary = strategy_trial.board_policy(campaign)
	if strategy_trial.warning_turn==campaign.turn:
		var warning := _paper(advisor_details,Color("#553b30"),true)
		_display_heading(_label(warning,"해임 위험 · 다음 달 재심사"),16)
		_label(warning,"신임 %d 이상 필요 · 현재 %d" % [int(policy["threshold"])+1,strategy_trial.confidence])
		_label(warning,strategy_trial.recovery_text(campaign))
	if not strategy_trial.review_reason.is_empty():
		_label(advisor_details,"지난 평가: "+strategy_trial.review_reason)
	if o.is_empty():
		return
	var card := _paper(advisor_details,Color("#303e42"),true)
	card.name = "CouncilCurrentDirective"
	var kind: String = str(o["kind"])
	var met: bool = strategy_trial.order_is_met(campaign)
	_display_heading(_label(card,"상부 지시 이행 · %d턴까지" % (int(o["deadline"])-1)),16)
	_label(card,"%s · %s" % [strategy_trial.order_title(kind),"현재 요건 충족" if met else "미충족"])
	_label(card,strategy_trial.order_explanation(kind,campaign))
	var estimate := BudgetPlan.forecast(campaign)
	var report := strategy_trial.conditional_report_line()
	var checkpoint: Dictionary = o.get("conditional_report",{})
	if not report.is_empty():
		_label(card,report)
	if checkpoint.get("state","")=="pending":
		_label(card,"다음 달 예상 잔액 %d백만 · 목표 %d백만. 다른 지출에 따라 달라집니다." % [estimate["cash_due"],checkpoint["cash_floor"]])
	var hearing: Dictionary = o.get("hearing",{})
	if not hearing.is_empty():
		_label(card,"상부 회신 · "+("채택" if hearing["approved"] else "원안 유지")+" · "+hearing["decision"])
	if not met and o.get("response","")=="" and hearing.is_empty():
		_button(card,"원안 수용 · 지휘력 소모 없음",_refresh_order_from_council.bind("accept"))
		for option: Dictionary in strategy_trial.hearing_options(campaign,estimate):
			_button(card,option["title"]+" · 검토",_open_directive_hearing.bind(option.duplicate(true))).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not met:
		var operations := _council_speaker("operations")
		var operational: String = _directive_staff_voice(kind)
		if not operations.is_empty() and not operational.is_empty():
			_dialogue_bubble(card,COUNCIL_OFFICES["operations"],OFFICE_ICONS["operations"],operational,"작전 검토",operations)
		var finance := _council_speaker("finance")
		if not finance.is_empty():
			var funds: String = "“예비금을 남겨 두면 당장 쓸 돈이 줄어듭니다. 꼭 지출해야 할 곳부터 추리시죠.”" if kind == "reserve" else "“정산액은 아래에 적었습니다. 이번 달에 꼭 할 수리와 교역부터 가려 두시죠.”"
			_dialogue_bubble(card,COUNCIL_OFFICES["finance"],OFFICE_ICONS["finance"],funds,"예산 검토",finance)
			_label(card,"명령 전 월말 예상 잔액 · %d백만" % int(estimate["cash_due"]))
	var award: int = {"extend":3,"conditional":4}.get(o.get("response",""),5)
	_label(card,"기한 평가: 충족 +%d / 미충족 -6 · 다른 전황과 별개" % award)
	if checkpoint.get("state","")=="missed":
		_label(card,"중간 보고 결과는 확정됐습니다. 이제 본거지 강화 여부는 남은 작전 계획으로 판단하세요." if kind=="fortify" else "중간 보고 결과는 확정됐습니다. 남은 명령은 작전 계획에 따라 따로 검토하세요.")
		return
	if not met and kind=="fortify":
		_button(card,_with_cp("요새 강화 · %d백만" % (60*(int(campaign.ports[int(campaign.goal["home"])].get("fort",0))+1)),_cp("fortify")),
			_commit_council_defense.bind(campaign.turn,int(o["issued"])))
	if not met and kind in ["fuel","reserve"] and campaign.economy.gold>=int(o["cash_floor"]):
		_button(card,"예비금 설정 · 지휘력 소모 없음",_commit_council_budget_order.bind(campaign.turn,kind))
	elif not met:
		var move := _directive_move_offer()
		if not move.is_empty():
			var label := "제%d함대 · %s → %s · 석유 200톤 · 지휘력 소모 없음" % [int(move["fleet"]),_port_name(move["origin"]),_port_name(move["port"])]
			_button(card,label+" · 검토",_open_advisor_role.bind("operations",move)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			_label(card,"이번 달 다른 항구에 쓸 함대를 남겨두려면 이동을 보류하세요.")
		else:
			_label(card,"항구 관리에서 본거지 방어를 강화하세요." if kind=="fortify" else "현재 참모회의에서 제안할 가용 함대가 없습니다. 함대 화면에서 보급과 위치를 확인하세요.")


func _toggle_victory_progress() -> void:
	council_victory_expanded = not council_victory_expanded
	_refresh_first_turn()

func _victory_home_offer() -> Dictionary:
	var id: int = int(campaign.goal["home"])
	var port: Dictionary = campaign.ports[id]
	if not playtest_session or port["owner"]!=campaign.side or strategy_trial.remaining()<_cp("commerce"):
		return {}
	var cost: int = campaign.economy.development_cost(port,"commerce")
	var budget := BudgetPlan.forecast(campaign)
	if cost<0 or campaign.government.used.get(str(id),0)==campaign.turn or int(budget["cash_now"])-cost<int(budget["reserve"]):
		return {}
	var exposure := 0
	for near: int in campaign.ai.adjacent_ports(id):
		var owner: String = campaign.ports[near]["owner"]
		exposure += int(owner!=campaign.side and campaign.diplomacy.relation(campaign.side,owner)=="war")
	return {"port":id,"cost":cost,"exposure":exposure,"victory_home":true,
		"direct":strategy_trial.posting(campaign,"administration").is_empty()}

func _council_home_map() -> void:
	_close_council()
	_set_game_page(-1)
	_focus_home()

# Only public port ownership and graph adjacency enter the recommendation.
# A candidate is preparation, never a claim that an unresolved attack will win.
func _victory_operations() -> Array[Dictionary]:
	var plans: Array[Dictionary] = []
	if not playtest_session or not _action_allowed():
		return plans
	var need_owned := false
	var need_region := false
	var need_home := false
	for row: Dictionary in campaign.victory.council_progress(campaign)["rows"]:
		if int(row["missing"])<=0:
			continue
		need_owned = need_owned or row["name"]=="자국 항구"
		need_region = need_region or row["name"]=="해역 확보"
		need_home = need_home or row["name"]=="본토 유지"
	if not (need_owned or need_region or need_home):
		return plans
	var region: int = campaign.goal["region"]
	var home: int = campaign.goal["home"]
	var oil: int = campaign.economy.resources["oil"]
	var best_by_target: Dictionary = {}
	for fleet: Dictionary in campaign.naval.fleets:
		if not _advisor_base_fleet_ok(fleet) or int(fleet["used"])==campaign.turn:
			continue
		var origin: int = fleet["port"]
		var supply: int = fleet["supply"]
		for target: int in campaign.ai.adjacent_ports(origin):
			var owner: String = campaign.ports[target]["owner"]
			for next_target: int in ([target] if owner!=campaign.side else campaign.ai.adjacent_ports(target)):
				var objective: Dictionary = campaign.ports[next_target]
				var holder: String = objective["owner"]
				if holder in [campaign.side,"neutral"] or campaign.diplomacy.relation(campaign.side,holder)!="war":
					continue
				var counts_home: bool = need_home and next_target==home
				var counts_region: bool = need_region and int(objective["region"])==region
				if not (counts_home or counts_region or need_owned):
					continue
				var staging: bool = target!=next_target
				# Do not rank unavailable orders ahead of actions that can be prepared now.
				if (staging and (oil<2 or supply<10)) or (not staging and (oil<3 or supply<25)):
					continue
				var id: int = fleet["id"]
				var score := 500*int(counts_home) + 150*int(counts_region) + 120*int(not staging) + supply
				var proposal := {"turn":campaign.turn,"fleet":id,"origin":origin,"port":target,
					"objective":next_target,"home":counts_home,"regional":counts_region,"staging":staging,"score":score}
				var previous: Dictionary = best_by_target.get(next_target,{})
				if previous.is_empty() or score>int(previous["score"]) or (score==int(previous["score"]) and id<int(previous["fleet"])):
					best_by_target[next_target] = proposal
	for proposal: Dictionary in best_by_target.values():
		plans.append(proposal)
	plans.sort_custom(func(a: Dictionary,b: Dictionary): return int(a["objective"])<int(b["objective"]) if a["score"]==b["score"] else int(a["score"])>int(b["score"]))
	if plans.size()>2:
		plans.resize(2)
	return plans

func _prepare_victory_operation(plan: Dictionary) -> void:
	if not advisor_dialog.visible or plan not in _victory_operations():
		return
	if not _select_value(fleet_choice,plan["fleet"]):
		_refresh_fleets()
	if not _select_value(fleet_choice,plan["fleet"]):
		return
	_fleet_details()
	if not _select_value(destination_choice,plan["port"]):
		return
	_close_council()
	_open_tab(0)
	if plan["staging"]:
		action_feedback.text = "출항 준비: 이동은 아직 실행하지 않았습니다."
	else:
		action_feedback.text = "점령 준비: 방어 상황을 확인하고 점령을 누르면 상부 승인 절차로 이어집니다."

func _render_victory_operations(panel: VBoxContainer, plans: Array[Dictionary]) -> void:
	for plan: Dictionary in plans:
		var objective := _port_name(plan["objective"])
		var result := "본토 회복" if plan["home"] else ("목표 해역 확보에 기여" if plan["regional"] else "자국 항구 확보에 기여")
		_label(panel,"제%d함대 · %s · %s" % [plan["fleet"],objective,result])
		var cost := "이동 석유 200톤" if plan["staging"] else "점령 석유 300톤"
		var label := "%s 경유 준비" % _port_name(plan["port"]) if plan["staging"] else "%s 점령 준비" % objective
		_button(panel,label+" · "+cost,_prepare_victory_operation.bind(plan.duplicate(true))).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_label(panel,"이동만으로 승리 수치는 늘지 않습니다." if plan["staging"] else "점령 가능 여부는 방어 전력과 상부 승인에 따라 결정됩니다.")

func _regular_goal_progress_line(row: Dictionary) -> String:
	var label: String = row["name"]
	var unit: String = {"자국 항구":"곳","해역 확보":"곳","본토 상업":"단계","보유 자금":"백만",
		"경과 턴":"턴","국가 발전 과제":"개"}.get(label,"")
	if label in ["본토 유지","비교전 상태"]:
		return label+" · "+("충족" if int(row["missing"])==0 else "미충족")
	var text := "%s · %d%s / %d%s" % [_goal_measure_label(label),row["actual"],unit,row["target"],unit]
	if int(row["missing"])==0:
		return text+" · 충족"
	return text+(" · %d턴 더 진행" % row["missing"] if label=="경과 턴" else " · %d%s 부족" % [row["missing"],unit])

func _compact_victory_agenda(goal: String) -> Dictionary:
	match goal:
		"본토 유지":
			return {"label":"지도에서 본토 확인","kind":"map"}
		"자국 항구":
			return {"label":"함대·군수 안건 검토","kind":"fleets"}
		"해역 확보", "비교전 상태":
			return {"label":"외교·정보 안건 검토","kind":"foreign"}
		"본토 상업", "보유 자금", "국가 발전 과제":
			return {"label":"내정·재정 안건 검토","kind":"home"}
	return {}

func _render_victory_progress() -> void:
	var data: Dictionary = campaign.victory.council_progress(campaign)
	var panel := _paper(advisor_details,Color("#263b49"),true)
	panel.name = "CouncilVictoryProgress"
	var toggle := _button(panel,"승리까지 · 남은 조건 %d개 · %s" % [data["remaining"],"접기" if council_victory_expanded else "보기"],_toggle_victory_progress)
	toggle.name = "CouncilVictoryToggle"
	toggle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not playtest_session:
		toggle.custom_minimum_size.y = 44
	var next_operations := _victory_operations()
	if not council_victory_expanded:
		if not next_operations.is_empty():
			_render_victory_operations(panel,[next_operations[0]])
		if not playtest_session:
			var unmet: Array = data["rows"].filter(func(row): return int(row["missing"])>0)
			if not unmet.is_empty():
				var actionable: Array = unmet.filter(func(row): return row["name"]!="경과 턴")
				var first: Dictionary = unmet[0] if actionable.is_empty() else actionable[0]
				_label(panel,_regular_goal_progress_line(first)).name = "CouncilVictorySummary"
				var shortcut := _compact_victory_agenda(str(first["name"]))
				if not shortcut.is_empty():
					var kind: String = shortcut["kind"]
					var callback: Callable = _council_home_map if kind=="map" else _choose_advisor_category.bind(kind)
					var open_agenda := _button(panel,str(shortcut["label"]),callback)
					open_agenda.name = "CouncilVictoryCompactAgenda"
					open_agenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					open_agenda.custom_minimum_size.y = 44

			else:
				_label(panel,"현재 승리 조건 충족").name = "CouncilVictorySummary"
		return
	_display_heading(_label(panel,data["title"]),16)
	if not next_operations.is_empty():
		_display_heading(_label(panel,"승리 우선 안건"),15)
		_render_victory_operations(panel,next_operations)
	var categories: Dictionary = {}
	for row: Dictionary in data["rows"]:
		var name: String = row["name"]
		var missing: int = row["missing"]
		var gap := "충족" if missing==0 else ("%d턴 더 진행" % missing if name=="경과 턴" else "%d 부족" % missing)
		_label(panel,("%s · %d / %d · %s" % [_goal_measure_label(name),row["actual"],row["target"],gap]) if playtest_session else _regular_goal_progress_line(row))
		if missing==0:
			continue
		match name:
			"본토 유지":
				_button(panel,"지도에서 본토 보기",_council_home_map)
			"자국 항구":
				_label(panel,"직접 보유한 항구만 집계합니다. 이동만으로는 항구가 늘지 않습니다.")
				categories["fleets"] = "함대·군수 안건"
			"해역 확보":
				_label(panel,"목표 해역의 자국·동맹 항구를 함께 셉니다.")
				categories["foreign"] = "외교·정보 안건"
			"경과 턴":
				_label(panel,"기한이 아니라 최소 경과 기간입니다.")
			"본토 상업":
				var offer := _victory_home_offer()
				if offer.is_empty():
					categories["home"] = "내정·재정 안건"
				else:
					_button(panel,_with_cp("본토 상업 투자 검토",_advisor_points("administration",offer)),_open_advisor_role.bind("administration",offer))
			"보유 자금":
				_label(panel,"실제 현금 잔고입니다. 예비금 설정만으로 자금이 늘지 않습니다.")
				categories["home"] = "내정·재정 안건"
			"국가 발전 과제":
				_label(panel,"항구 개발·방어 시설·민생 사업·유효한 통상협정·인물 승진 중 충족한 항목을 셉니다. 보직 발령은 승진과 다릅니다.")
				categories["home"] = "내정·재정 안건"
			"비교전 상태":
				categories["foreign"] = "외교·정보 안건"
	for category: String in categories:
		var shortcut := _button(panel,categories[category],_choose_advisor_category.bind(category))
		shortcut.name = "CouncilVictoryAgenda_"+category
		shortcut.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if not playtest_session:
			shortcut.custom_minimum_size.y = 44
	if not playtest_session:
		return
	for entry: Dictionary in council_choices.victory_changes:
		_label(panel,"%d턴 %s · %s %+d (%d/%d)" % [entry["turn"],entry["source"],entry["name"],entry["change"],entry["actual"],entry["target"]])

func _render_priorities(proposals: Dictionary) -> void:
	var estimate := BudgetPlan.forecast(campaign)
	_render_directive()
	_render_opening_port_warnings()
	_render_victory_progress()
	_render_reserve_pledge_report()
	_render_deferred_move()
	if not council_month_result.is_empty() and campaign.turn > 1:
		_label(advisor_details,council_month_result)
	_render_choice_summary()
	var future_oil: int = estimate["resources"]["oil"]
	var need: int = estimate["fleet_oil"]
	var heading := "이번 달, 무엇을 우선할까요?"
	_display_heading(_label(advisor_details,heading),17)
	_label(advisor_details,"보류 기준: 다음 달 자금 %d백만 · 석유 %s · 부품 %s" % [estimate["cash_due"],_tonnes(future_oil),_tonnes(estimate["resources"]["parts"])])
	if need>0 and int(estimate["delta"]["oil"])<need:
		_label(advisor_details,"각 함대가 한 번씩 움직이면 석유 %s 필요. 정산 순유입 %s." % [_tonnes(need),_tonnes(estimate["delta"]["oil"],true)])
	var count := 0
	var finance: Dictionary = proposals.get("finance",{})
	if not finance.is_empty():
		_priority_card("석유 수입 확보" if finance.get("action","")=="oil_route" else "교역 예비금 지키기","finance",finance,estimate)
		count += 1
		if finance.get("action","") == "oil_route":
			var reserve := _finance_offer()
			if not reserve.is_empty():
				_priority_card("현금 비축: 새 수입로는 열지 않기","finance",reserve,estimate)
				count += 1
	for role: String in ["logistics","administration","shipyard"]:
		var p: Dictionary = proposals.get(role,{})
		if role == "administration" and p.is_empty():
			p = _direct_commerce(estimate)
		if count >= 3 or p.is_empty():
			continue
		_priority_card({"logistics":"보급을 먼저","administration":"항구 수익에 투자","shipyard":"함대 정비·건조"}[role],role,p,estimate)
		count += 1
	if count == 0:
		_label(advisor_details,"지금은 집행할 만한 재정·보급 안건이 없습니다. 함대·외교 탭을 보거나 이번 달은 보류하세요.")
	_label(advisor_details,"예상치는 현재 생산과 교역 기준입니다. 전황과 새 명령은 반영하지 않습니다.")

func _smoke_council() -> bool:
	var snapshot := JSON.stringify(saver.snapshot(campaign))
	var proposals := _staff_proposals()
	if not advisor_dialog.visible or not advisor_dialog.title.contains("7개 보직") or proposals.size() != 7:
		return false
	_choose_advisor_category("foreign")
	var foreign_panel := advisor_details.find_child("ForeignCouncilLink",true,false)
	var expected_panel: bool = not playtest_session and campaign.foreign_council_enabled()
	if not advisor_category_buttons["foreign"].button_pressed or (foreign_panel!=null)!=expected_panel:
		return false
	if foreign_panel!=null and (foreign_panel.get_parent().get_parent()!=advisor_details or foreign_panel.find_child("ForeignCivilCouncil",true,false)==null):
		return false
	# Keep the original limit for standard cards while checking the common foreign desk separately.
	if advisor_details.get_child_count()-int(foreign_panel!=null)>3 or JSON.stringify(saver.snapshot(campaign))!=snapshot:
		return false
	for role: String in proposals:
		if proposals[role].is_empty():
			continue
		_open_advisor_role(role)
		if not advisor_decision.visible or advisor_details.get_child_count() < 2 or JSON.stringify(saver.snapshot(campaign)) != snapshot:
			return false
		_reconsider_advice()
		if advisor_decision.visible or _execute_advice() or JSON.stringify(saver.snapshot(campaign)) != snapshot:
			return false
	_choose_advisor_category("fleets")
	var offer: Dictionary = proposals["operations"]
	if offer.is_empty():
		return false
	var coverage_probe := offer.duplicate()
	coverage_probe["supply"] = 95
	coverage_probe["source_risk"] = 0
	coverage_probe["focus"] = "reinforce"
	var clear_reply := _council_reactions("operations",coverage_probe,{"fleet_oil":0},{})
	coverage_probe["supply"] = 20
	coverage_probe["source_risk"] = 1
	var warning_reply := _council_reactions("operations",coverage_probe,{"fleet_oil":999},{})
	if clear_reply.size()!=2 or warning_reply.size()!=2 or clear_reply[0]["stance"]!="찬성" or warning_reply[0]["stance"]!="반대" or warning_reply[1]["stance"]!="반대" or JSON.stringify(saver.snapshot(campaign)) != snapshot:
		return false
	var fleet: Dictionary = campaign.naval.find_fleet(offer["fleet"])
	var oil: int = int(campaign.economy.resources["oil"])
	var active_turn: int = campaign.turn
	_open_advisor_role("operations")
	if _execute_advice() or int(fleet["port"]) != int(offer["origin"]):
		return false
	_proceed_advice_scene()
	if advisor_scene_step==1:
		_proceed_advice_scene()
	campaign.economy.resources["oil"] = oil-1
	if _execute_advice() or int(fleet["port"]) != int(offer["origin"]):
		return false
	campaign.economy.resources["oil"] = oil
	_open_advisor_role("operations")
	_proceed_advice_scene()
	if advisor_scene_step==1:
		_proceed_advice_scene()
	if not _execute_advice() or _execute_advice() or int(fleet["port"]) != int(offer["port"]) or int(campaign.economy.resources["oil"]) != oil-2 or campaign.turn != active_turn:
		return false
	var old_gold: int = campaign.economy.gold
	_open_advisor_role("finance")
	_proceed_advice_scene()
	if advisor_scene_step==1:
		_proceed_advice_scene()
	if not _execute_advice() or campaign.trade.policy != "liquidity" or campaign.economy.gold != old_gold:
		return false
	if _council_quality("operations",{"command":90,"maneuver":60}) != 81 or _council_quality("finance",{"politics":40,"diplomacy":70}) != 49:
		return false
	if campaign.staff_council_enabled and (_council_quality("finance",{"publicFinance":90,"politics":70})!=84 or _council_quality("shipyard",{"navalEngineering":90,"logistics":70})!=84 or _council_quality("shipyard",{"logistics":80,"maneuver":60})!=74):
		return false
	_close_council()
	var restored := CampaignState.new()
	if not saver.restore(restored,JSON.parse_string(snapshot)):
		return false
	campaign = restored
	_refresh_campaign()
	return true

func _prepare_first_move() -> void:
	var offer := _first_move_offer()
	if offer.is_empty() or not _select_value(fleet_choice,offer["fleet"]):
		_refresh_first_turn()
		return
	_fleet_details()
	_map_port(offer["port"])
	map_view.focus_port(offer["origin"])
	_open_tab(0)
	action_feedback.add_theme_font_override("font",theme.default_font)
	action_feedback.text = "이동 준비 · %s → %s" % [_port_name(offer["origin"]),_port_name(offer["port"])]

func _home_tile(parent: Control, name: String, subtitle: String, symbol: String, go: Callable, primary: bool = false) -> Button:
	var b := _button(parent,name+"\n"+subtitle,go)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(0,65)
	b.add_theme_font_size_override("font_size",15)
	_mark(b,symbol,primary)
	return b

func _show_academy() -> void:
	home_screen.hide()
	academy.show()
	_setup_columns()
	call_deferred("_scroll_top")

func _read_type_choice() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://sd-ui.cfg") == OK:
		type_choice = clampi(int(cfg.get_value("appearance","font",1)),0,2)
		feedback_sound.set_level(int(cfg.get_value("audio","feedback",2)))

func _set_type_choice(value: int) -> void:
	type_choice = clampi(value,0,2)
	var body: Font = BodyFont
	body.fallbacks = [LatinFont]
	theme.default_font = TechFont if type_choice == 2 else BodyFont
	if setup_theme != null:
		setup_theme.default_font = theme.default_font
	var technical: Font = TechFont
	technical.fallbacks = [BodyFont,LatinFont]
	var serif: Font = DisplayFont
	serif.fallbacks = [BodyFont,LatinFont]
	ThemeDB.fallback_font = BodyFont
	for title in get_tree().get_nodes_in_group("sd_display_font"):
		if title is Label and is_ancestor_of(title):
			title.add_theme_font_override("font",theme.default_font if type_choice == 0 else DisplayFont)
	if map_view != null:
		map_view.chart_font = theme.default_font
		map_view.queue_redraw()

func _font_settings() -> void:
	if has_node("FontOptions"):
		return
	var veil := ColorRect.new()
	veil.name = "FontOptions"
	veil.color = Color(0.02,0.06,0.10,0.76)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	veil.z_index = 4
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	veil.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sheet := _paper(center,Color("#19323e"))
	sheet.custom_minimum_size.x = minf(320,get_viewport_rect().size.x-38)
	_display_heading(_label(sheet,"옵션 · 글꼴·소리"),24)
	var copy := _label(sheet,"목록을 고르면 아래 예시만 바뀝니다. 적용해야 화면에 반영되며, 정규 캠페인에서는 이 기기에 저장됩니다.")
	var choice := _option(sheet,"글꼴")
	for caption in ["고딕 전체","명조 제목 · 고딕 본문","명조 제목 · 고정폭 고딕"]:
		choice.add_item(caption)
	choice.select(type_choice)
	var sample := _label(sheet,"해양패권 · 작전 지도
항구 12개 · 석유 4,500톤 · 1942년 8월")
	sample.add_theme_font_size_override("font_size",19)
	_label(sheet,"회의·명령 효과음")
	var sound_choice := _option(sheet,"효과음 음량")
	for caption in ["끔","낮게","보통","높게"]:
		sound_choice.add_item(caption)
	sound_choice.select(feedback_sound.level)
	var actions := _row(sheet)
	_mark(_button(actions,"적용",func():
		_set_type_choice(choice.selected)
		feedback_sound.set_level(sound_choice.selected)
		var cfg := ConfigFile.new()
		cfg.load("user://sd-ui.cfg")
		cfg.set_value("appearance","font",type_choice)
		cfg.set_value("audio","feedback",feedback_sound.level)
		copy.text = "글꼴과 효과음 설정을 저장했습니다." if not playtest_session and cfg.save("user://sd-ui.cfg") == OK else "이번 실행에만 적용했습니다."
	),"next",true)
	_button(actions,"닫기",veil.queue_free)
	choice.item_selected.connect(func(i): sample.add_theme_font_override("font",BodyFont if i == 0 else (DisplayFont if i == 1 else TechFont)))
	choice.grab_focus()

func _pick_chart_filter(key: String) -> void:
	map_view.set_relation_filter(key)
	_update_chart_caption()

func _update_chart_caption() -> void:
	if chart_state == null:
		return
	var id: int = map_view.selected_port
	var captions := {"all":"전체","own":"자국","war":"교전","ally":"동맹","neutral":"중립","other":"그 외","unclaimed":"미확보"}
	for key in chart_buttons:
		var active: bool = map_view.relation_filter == str(key)
		chart_buttons[key].add_theme_stylebox_override("normal",_command_style(Color("#43535a") if active else Color("#233b4a"),RELATION_INKS.get(key,Color("#b69c67")) if active else Color("#738b91")))
		for state in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
			chart_buttons[key].add_theme_color_override(state,RELATION_INKS.get(key,Color("#e4ebee")))
	var text: String = "보기: " + captions.get(map_view.relation_filter,"전체")
	if id >= 0 and id < map_view.current_ports.size():
		var port: Dictionary = map_view.current_ports[id]
		text += " · %s · %s" % [port["name"],captions.get(map_view.relation_kind(str(port["owner"])),"그 외")]
	chart_state.text = text
