extends SceneTree
const Game=preload("res://scripts/core/campaign_state.gd")
const Scene=preload("res://scenes/main.tscn")
class TestSave extends "res://scripts/save/campaign_save.gd":
	var available:=true
	var flushes:=0
	var corrupt_stage_suffix:=""
	var replacements:=0
	func replace_cloud_campaign(game,restored,update_undo:bool)->bool:
		replacements+=1
		return super.replace_cloud_campaign(game,restored,update_undo)
	func _write_stage_text(path:String,text:String)->bool:
		if not corrupt_stage_suffix.is_empty() and path.ends_with(corrupt_stage_suffix):
			corrupt_stage_suffix=""
			# Simulate an acknowledged but incomplete disk write.
			return super._write_stage_text(path,text.substr(0,7))
		return super._write_stage_text(path,text)
	func device_storage_available()->bool:
		return available
	func _flush_device_storage()->void:
		flushes+=1
class MockCloud extends "res://scripts/save/cloud_dialog.gd":
	signal response(value:Dictionary)
	var requests:Array[String]=[]
	var last_payload:Dictionary={}
	func _request(path:String, _method:int, _payload:Dictionary={}) -> Dictionary:
		requests.append(path)
		if path.contains('/rpc/sea_godot_save'):last_payload=_payload.get('p_payload',{}).duplicate(true)
		var result:Dictionary=await response
		return result
var checks:=0
var failures:=0
func _initialize()->void:
	call_deferred("_run")
func check(ok:bool,note:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(note)
func _run()->void:
	root.size=Vector2i(390,844)
	var ui=Scene.instantiate()
	root.add_child(ui)
	await process_frame
	var save=TestSave.new()
	save.save_path="user://save-integrity-%d.json"%Time.get_ticks_usec()
	ui.saver=save
	ui.playtest_session=false
	ui.campaign=Game.new()
	ui.campaign.start("uk",0,["uk","de","jp","us"])
	ui._show_game()
	ui._refresh_campaign()
	await process_frame
	check(save.save(ui.campaign) and save.flushes==1,"ordinary and auto save share persistence")
	var original:=FileAccess.get_file_as_string(save.save_path)
	save.available=false
	check(not save.save(ui.campaign) and not save.archive_current_campaign(save.current_snapshot_digest()) and not save.save_before_cloud_replace(ui.campaign),"unavailable storage rejects all write routes")
	check(FileAccess.get_file_as_string(save.save_path)==original and save.flushes==1 and save.read_before_cloud().is_empty(),"blocked save leaves exact device bytes and backup")
	ui.message.hide()
	ui._autosave()
	check(ui.message.visible and ui.message.text.contains("자동 저장 실패") and FileAccess.get_file_as_string(save.save_path)==original,"failed automatic save shows a visible actionable warning")
	save.available=true
	check(save.archive_current_campaign(save.current_snapshot_digest()) and save.save_before_cloud_replace(ui.campaign) and save.flushes==3,"archive and cloud backup use same persistence route")
	check(FileAccess.get_file_as_string(save.save_path)==original,"archive and cloud backup leave active save untouched")
	# Make two valid snapshots so that the rotating fallback also has
	# distinct bytes. Test invalid content and short writes without touching
	# real user storage or changing the campaign's gameplay rules.
	var prior_gold=ui.campaign.economy.gold
	ui.campaign.economy.gold+=1
	check(save.save(ui.campaign),"valid changed campaign is saved")
	var active_bytes:=FileAccess.get_file_as_string(save.save_path)
	var fallback_bytes:=FileAccess.get_file_as_string(save.save_path+".bak")
	var undo_bytes:=FileAccess.get_file_as_string(save.save_path+".before-cloud")
	var before_failures:int=save.flushes
	check(active_bytes!=fallback_bytes and fallback_bytes==original,"rotating fallback contains exact prior valid snapshot")
	var invalid:Dictionary=save.snapshot(ui.campaign)
	invalid["turn"]=0
	check(not save._write_snapshot(save.save_path,invalid,true) and FileAccess.get_file_as_string(save.save_path)==active_bytes and FileAccess.get_file_as_string(save.save_path+".bak")==fallback_bytes,"invalid incoming snapshot cannot replace valid active or fallback data")
	save.corrupt_stage_suffix=".json.tmp"
	check(not save.save(ui.campaign) and FileAccess.get_file_as_string(save.save_path)==active_bytes and FileAccess.get_file_as_string(save.save_path+".bak")==fallback_bytes and not FileAccess.file_exists(save.save_path+".tmp"),"short primary write is rejected before any existing slot is touched")
	save.corrupt_stage_suffix=".bak.tmp"
	check(not save.save(ui.campaign) and FileAccess.get_file_as_string(save.save_path)==active_bytes and FileAccess.get_file_as_string(save.save_path+".bak")==fallback_bytes and not FileAccess.file_exists(save.save_path+".bak.tmp") and not FileAccess.file_exists(save.save_path+".tmp"),"short fallback write preserves both slots and discards candidates")
	save.corrupt_stage_suffix=".before-cloud.tmp"
	check(not save.save_before_cloud_replace(ui.campaign) and FileAccess.get_file_as_string(save.save_path+".before-cloud")==undo_bytes and save.flushes==before_failures,"short cloud undo slot write leaves independent backup and rejects success")
	ui.campaign.economy.gold=prior_gold
	check(save.save(ui.campaign),"normal saves resume after failed staging")
	ui._open_cloud()
	ui._open_cloud()
	await process_frame
	var real_windows:Array=ui.get_children().filter(func(n):return n is AcceptDialog and n.title=="Godot 클라우드 저장")
	check(real_windows.size()==1,"rapid repeated cloud menu opens only one dialog")
	for window in real_windows:window.close_button.pressed.emit()
	await process_frame
	var cloud=MockCloud.new()
	ui.add_child(cloud)
	cloud.open_for(ui)
	await process_frame
	cloud.token="synthetic-only"
	cloud.revision=1
	cloud._buttons()
	cloud.upload.pressed.emit()
	cloud.upload.pressed.emit()
	check(cloud.busy and cloud.close_button.disabled and cloud.requests.size()==1,"repeated upload produces exactly one request")
	cloud.close_button.pressed.emit()
	cloud.canceled.emit()
	await process_frame
	check(is_instance_valid(cloud) and cloud.busy and cloud.visible,"close and cancel cannot discard pending upload result")
	cloud.response.emit({"ok":true,"data":[{"revision":2}]})
	await process_frame
	check(cloud.requests.size()==2 and cloud.busy,"upload awaits independent server status")
	ui.campaign.turn+=1
	cloud.response.emit({"ok":true,"data":[{"revision":2,"updated_at":"2026-12-30T22:00:00Z","payload":JSON.parse_string(JSON.stringify(cloud.last_payload))}]})
	await process_frame
	check(not cloud.busy and not cloud.close_button.disabled and cloud.revision==2 and cloud.notice.text.contains("업로드 완료"),"terminal server receipt shown before close enabled")
	check(cloud.notice.text.contains("현재 진행은 서버에 포함되지 않았습니다") and int(cloud.last_payload["turn"])==ui.campaign.turn-1,"successful older upload explicitly distinguishes live progress")
	var remote=Game.new()
	remote.start("se",0,["se","de","jp","us"])
	cloud.download.pressed.emit()
	ui.campaign.turn+=1
	var after_turn:int=ui.campaign.turn
	cloud.response.emit({"ok":true,"data":[{"revision":2,"payload":save.snapshot(remote)}]})
	await process_frame
	check(not cloud.busy and ui.campaign.side=="uk" and ui.campaign.turn==after_turn and cloud.notice.text.contains("진행이 바뀌었습니다"),"stale download cannot overwrite changed game")
	check(save.read_snapshot().get("side")=="uk" and save.read_before_cloud().get("side")=="uk","stale response preserves device and undo backup")
	# A stale undo confirmation must not replace progress, and double
	# signals on a fresh confirmation must consume exactly one save.
	cloud.undo_button.pressed.emit()
	check(is_instance_valid(cloud.undo_confirmation) and cloud.upload.disabled and cloud.download.disabled,"undo and server writes use one pending action")
	var before_undo_bytes:=FileAccess.get_file_as_string(save.save_path)
	ui.campaign.turn+=1
	var changed_turn:int=ui.campaign.turn
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(ui.campaign.turn==changed_turn and FileAccess.get_file_as_string(save.save_path)==before_undo_bytes and cloud.notice.text.contains("진행이 바뀌었습니다"),"old undo cannot overwrite changed campaign")
	cloud.undo_button.pressed.emit()
	var before_replace:int=save.replacements
	var button:Button=cloud.undo_ok
	button.pressed.emit()
	button.pressed.emit()
	await process_frame
	check(save.replacements==before_replace+1 and ui.campaign.turn==int(save.read_before_cloud()["turn"]),"fresh double undo writes precisely once")
	# Valid server payload is only a preview until the second explicit action.
	var request_before:int=cloud.requests.size()
	var bytes_before:=FileAccess.get_file_as_string(save.save_path)
	var old_undo:=FileAccess.get_file_as_string(save.save_path+".before-cloud")
	var old_fallback:=FileAccess.get_file_as_string(save.save_path+".bak")
	cloud.download.pressed.emit()
	cloud.response.emit({"ok":true,"data":[{"revision":3,"payload":save.snapshot(remote),"updated_at":"2026-12-31T14:00:00Z"}]})
	await process_frame
	check(is_instance_valid(cloud.undo_confirmation) and cloud.undo_prompt.text.contains("영국") and cloud.undo_prompt.text.contains("1939년") and cloud.undo_prompt.text.contains("버전 3") and cloud.undo_prompt.text.contains("23:00:00 KST"),"download preview identifies both campaigns, game date, revision and actual server KST time")
	check(FileAccess.get_file_as_string(save.save_path)==bytes_before and cloud.requests.size()==request_before+1 and cloud.upload.disabled,"preview does not write, request again, or enable competing action")
	cloud.undo_cancel.pressed.emit()
	await process_frame
	check(not is_instance_valid(cloud.undo_confirmation) and ui.campaign.side=="uk" and FileAccess.get_file_as_string(save.save_path)==bytes_before,"cancelled preview retains current save")
	cloud.download.pressed.emit()
	cloud.response.emit({"ok":true,"data":[{"revision":3,"payload":save.snapshot(remote)}]})
	await process_frame
	ui.campaign.turn+=1
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(ui.campaign.side=="uk" and FileAccess.get_file_as_string(save.save_path)==bytes_before and cloud.notice.text.contains("바뀌었습니다"),"confirmation refuses modified live game")
	# Inject failed staging at the actual download confirmation entry point.
	cloud.download.pressed.emit()
	cloud.response.emit({"ok":true,"data":[{"revision":3,"payload":save.snapshot(remote)}]})
	await process_frame
	save.corrupt_stage_suffix=".before-cloud.tmp"
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(ui.campaign.side=="uk" and FileAccess.get_file_as_string(save.save_path)==bytes_before and FileAccess.get_file_as_string(save.save_path+".before-cloud")==old_undo and FileAccess.get_file_as_string(save.save_path+".bak")==old_fallback,"failed undo stage protects all old slots")
	var live_uk:=JSON.stringify(save.snapshot(ui.campaign))
	cloud.download.pressed.emit()
	cloud.response.emit({"ok":true,"data":[{"revision":3,"payload":save.snapshot(remote)}]})
	await process_frame
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(ui.campaign.side=="se" and save.read_campaign_archive(live_uk.sha256_text()).get("side")=="uk" and save.read_campaign_archive(old_undo.sha256_text()).get("side")=="uk" and save.read_campaign_archive(old_fallback.sha256_text()).get("side")=="uk","first replacement archives live, prior undo and fallback")
	var previous_remote:=FileAccess.get_file_as_string(save.save_path)
	var next_remote=Game.new()
	next_remote.start("us",0,["us","de","se","jp"])
	cloud.download.pressed.emit()
	cloud.response.emit({"ok":true,"data":[{"revision":4,"payload":save.snapshot(next_remote)}]})
	await process_frame
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(ui.campaign.side=="us" and save.read_campaign_archive(previous_remote.sha256_text()).get("side")=="se" and save.read_campaign_archive(live_uk.sha256_text()).get("side")=="uk","second replacement retains both older campaigns")
	var latest_remote:=FileAccess.get_file_as_string(save.save_path)
	var prior_undo:=FileAccess.get_file_as_string(save.save_path+".before-cloud")
	cloud.undo_button.pressed.emit()
	await process_frame
	save.corrupt_stage_suffix=".json.tmp"
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(ui.campaign.side=="us" and FileAccess.get_file_as_string(save.save_path)==latest_remote and FileAccess.get_file_as_string(save.save_path+".before-cloud")==prior_undo,"failed undo has no active or undo overwrite")
	cloud.undo_button.pressed.emit()
	await process_frame
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(ui.campaign.side=="se" and save.read_campaign_archive(latest_remote.sha256_text()).get("side")=="us" and FileAccess.get_file_as_string(save.save_path+".before-cloud")==prior_undo,"successful undo archives displaced cloud campaign without changing undo")
	var archive_count:int=save.list_campaign_archives().size()
	cloud.undo_button.pressed.emit()
	await process_frame
	cloud.undo_ok.pressed.emit()
	await process_frame
	check(save.list_campaign_archives().size()==archive_count,"repeated identical undo creates no duplicate archive")
	var exact_digest:String=save.current_snapshot_digest()
	var exact_count:int=save.list_campaign_archives().size()
	check(save.archive_current_campaign(exact_digest) and save.archive_current_campaign(exact_digest) and save.list_campaign_archives().size()==exact_count and not save.read_campaign_archive(exact_digest).is_empty(),"identical exact-byte save reuses existing archive key")
	# A matching revision without matching data is not a successful readback.
	cloud.upload.pressed.emit()
	cloud.response.emit({"ok":true,"data":[{"revision":5}]})
	await process_frame
	cloud.response.emit({"ok":true,"data":[{"revision":5,"payload":save.snapshot(next_remote),"updated_at":"2026-12-31T14:00:00Z"}]})
	await process_frame
	check(not cloud.busy and cloud.revision==-1 and cloud.notice.text.contains("재조회 불일치") and cloud.upload.disabled,"mismatched payload does not certify cloud save")
	var request_count:int=cloud.requests.size()
	cloud.upload.pressed.emit()
	check(cloud.requests.size()==request_count,"ambiguous server receipt cannot trigger automatic or repeated upload")
	check(cloud._verified_row({"ok":true,"data":[{"revision":1.5}]}).is_empty() and cloud._verified_row({"ok":true,"data":[{}]}).is_empty(),"malformed server revision rejected")
	cloud.close_button.pressed.emit()
	await process_frame
	check(not is_instance_valid(cloud),"close works after pending request terminates")
	ui.queue_free()
	await process_frame
	print("SAVE_ACTION_INTEGRITY ",checks," checks ",failures," failures")
	quit(1 if failures else 0)
