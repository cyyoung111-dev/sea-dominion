extends SceneTree

const Campaign = preload("res://scripts/core/campaign_state.gd")
const Budget = preload("res://scripts/core/council_budget.gd")
const Scene = preload("res://scenes/main.tscn")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(note)

func _run() -> void:
	var peers := ["uk","de","jp","us","fi","su"]
	for side: String in ["uk","jp","fi","us","de"]:
		var game = Campaign.new()
		check(game.start(side,0,peers),"campaign starts: "+side)
		var old_recipe = preload("res://scripts/economy/economy_state.gd").new()
		old_recipe.nation = side
		old_recipe.settle(game.ports,side,game.naval.lengths(side))
		var forecast: Dictionary = Budget.forecast(game)
		var original: int = game.economy.gold
		check(game.advance(),"first month settles: "+side)
		var actual: int = game.economy.gold-original
		check(forecast["cash_delta"]==actual and forecast["income"]==game.economy.last_income,"live settlement matches forecast: "+side)
		check(game.economy.last_income==roundi(old_recipe.last_income*0.25) and game.economy.last_upkeep==old_recipe.last_upkeep,"command allocation, not fleet cost, adjusted: "+side)
		print("MONTH ",side," old=",old_recipe.last_income-old_recipe.last_upkeep," current=",actual)
	root.size = Vector2i(430,740)
	var ui = Scene.instantiate()
	root.add_child(ui)
	await process_frame
	ui.campaign.start("uk",0,peers)
	ui._refresh_campaign()
	var found := false
	for port in range(ui.build_port.item_count):
		ui.build_port.select(port)
		ui._build_choices()
		for i in range(ui.build_ship.item_count):
			if ui.build_ship.get_item_metadata(i)!="ukSheffield":
				continue
			ui.build_ship.select(i)
			var quote: Dictionary = ui._spending_quote("build")
			var label: String = ui.build_ship.get_item_text(i)
			var port_id: int = ui.build_port.get_item_metadata(port)
			var funds: int = ui.campaign.economy.gold
			var steel: int = ui.campaign.economy.resources["steel"]
			check(label.begins_with("70백만") and label.contains("HMS Sheffield"),"selected hull and price share a row")
			check(quote.get("cash")==70 and quote.get("steel")==15,"confirmation quote derived from the selected hull")
			check(ui.campaign.naval.order_ship("ukSheffield","uk",port_id,1939,1,ui.campaign.ports,ui.campaign.economy),"exact hull ordered")
			check(funds-ui.campaign.economy.gold==quote.get("cash") and steel-ui.campaign.economy.resources["steel"]==quote.get("steel"),"actual charge equals quote")
			found = true
			break
		if found:
			break
	check(found,"Sheffield is present in at least one eligible shipyard")
	var summary: String = ui._settlement_cash_summary({"before":{"gold":80},"after":{"gold":241},"income":210,"upkeep":9})
	check(summary.contains("교역 등 -40") and summary.contains("자금 +161백만"),"monthly cash breakdown balances")
	print("MONTHLY_COMMAND_BUDGET_CHECKS ",checks," failures ",failures)
	quit(1 if failures else 0)
