extends AcceptDialog
# Godot saves use a separate table/RPC. No access to legacy sea_campaigns.
const CONFIG = preload("res://data/cloud_public.json")
var main
var email: LineEdit
var password: LineEdit
var notice: Label
var upload: Button
var download: Button
var login: Button
var server_saved_at := ""
var http: HTTPRequest
var token: String = ""
var revision: int = -1
var busy: bool = false
var body_scroll: ScrollContainer
var close_button: Button
var undo_button: Button
var undo_confirmation: AcceptDialog
var undo_ok: Button
var undo_cancel: Button
var undo_prompt: Label

func open_for(owner: Control) -> void:
	main = owner
	title = "Godot 클라우드 저장"
	get_ok_button().hide()
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation",6)
	add_child(layout)
	body_scroll = ScrollContainer.new()
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_scroll.follow_focus = true
	layout.add_child(body_scroll)
	close_button = Button.new()
	close_button.text = "닫기"
	close_button.custom_minimum_size.y = 44
	close_button.pressed.connect(_request_close)
	layout.add_child(close_button)
	var panel := VBoxContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_constant_override("separation",6)
	body_scroll.add_child(panel)
	email = LineEdit.new()
	email.placeholder_text = "이메일"
	panel.add_child(email)
	password = LineEdit.new()
	password.placeholder_text = "비밀번호"
	password.secret = true
	panel.add_child(password)
	login = Button.new()
	login.text = "로그인 및 저장 상태 확인"
	panel.add_child(login)
	login.pressed.connect(_login)
	download = Button.new()
	download.text = "클라우드 불러오기 (현재 로컬 백업)"
	panel.add_child(download)
	download.pressed.connect(_download)
	upload = Button.new()
	upload.text = "현재 캠페인 명시적 업로드"
	panel.add_child(upload)
	upload.pressed.connect(_upload)
	undo_button = Button.new()
	undo_button.text = "클라우드 복원 전으로 되돌리기"
	panel.add_child(undo_button)
	undo_button.pressed.connect(_confirm_undo)
	notice = Label.new()
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.text = "기기 저장과는 별개입니다. 로그인한 뒤 서버 저장 여부를 확인합니다."
	panel.add_child(notice)
	for field in [email,password,login,download,upload,undo_button]:
		field.custom_minimum_size.y = 44
	for action in [login,download,upload,undo_button]:
		action.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	http = HTTPRequest.new()
	http.timeout = 20
	http.body_size_limit = 3000000
	add_child(http)
	confirmed.connect(_request_close)
	canceled.connect(_request_close)
	close_requested.connect(_request_close)
	_buttons()
	main.get_viewport().size_changed.connect(_fit_dialog,CONNECT_DEFERRED)
	var desired := _dialog_size()
	_fit_body(desired)
	popup_centered(desired)
	_fit_dialog.call_deferred()

func _dialog_size() -> Vector2i:
	var area: Vector2 = main.get_viewport_rect().size
	return Vector2i(int(minf(420,area.x-28)),int(minf(412,area.y-50))).max(Vector2i(1,1))

func _fit_body(desired: Vector2i) -> void:
	# Reserve space for the fixed footer and the AcceptDialog margins.
	body_scroll.custom_minimum_size = Vector2i(maxi(1,desired.x-16),maxi(1,desired.y-92))

func _fit_dialog() -> void:
	if not visible:
		return
	var desired := _dialog_size()
	_fit_body(desired)
	size = desired
	move_to_center()

func _request_close() -> void:
	if is_instance_valid(undo_confirmation):
		_cancel_undo()
		return
	if busy:
		# A server write may already have happened even if its response is
		# still pending. Keep the status available until the request settles.
		if not visible:show()
		return
	if not is_queued_for_deletion():
		queue_free()

func _buttons() -> void:
	var action_pending:=busy or is_instance_valid(undo_confirmation)
	close_button.disabled=action_pending
	close_button.text="처리 중 · 잠시 기다려 주세요" if busy else "닫기"
	dialog_close_on_escape=not busy
	login.disabled = action_pending
	download.disabled = action_pending or token.is_empty() or revision <= 0
	upload.disabled = action_pending or token.is_empty() or revision < 0 or main.campaign.side.is_empty() or main.campaign.battle_active
	undo_button.disabled = action_pending or main.campaign.battle_active or main.saver.read_before_cloud().is_empty()

func _adopt(restored) -> void:
	main.campaign = restored
	main.chosen_side = restored.side
	main.chosen_year = restored.YEARS.find(restored.year)
	main._show_game()
	main._refresh_campaign()

func _cancel_undo() -> void:
	var dialog:=undo_confirmation
	undo_confirmation=null
	if is_instance_valid(dialog) and not dialog.is_queued_for_deletion():
		dialog.hide()
		dialog.queue_free()
	_buttons()

func _local_time(before_cloud:bool=false) -> String:
	var stamp:int=main.saver.snapshot_modified_at(before_cloud)
	return Time.get_datetime_string_from_unix_time(stamp+9*3600,true)+" KST" if stamp>0 else "저장 시각 미확인"

func _summary(data:Dictionary) -> String:
	if data.is_empty():return "저장 없음"
	var turn:=int(data["turn"])
	var date:Array=preload("res://scripts/core/campaign_state.gd").date_for_turn(int(data["year"]),int(data.get("start_month",1)),turn)
	return "%s · %d년 %02d월 · %d턴" % [main._nation_name(str(data["side"])),date[0],date[1],turn]

func _local_summary() -> String:
	if main.campaign.side.is_empty():
		return _summary(main.saver.read_snapshot())+"\n기기 저장: "+_local_time()
	return _summary(main.saver.snapshot(main.campaign))+"\n마지막 기기 저장: "+_local_time()

func _confirm_replace(action:String,prompt:String,on_accept:Callable) -> void:
	if busy or is_instance_valid(undo_confirmation):return
	undo_confirmation=AcceptDialog.new()
	var dialog:=undo_confirmation
	dialog.title="캠페인 교체 확인"
	add_child(dialog)
	dialog.get_ok_button().hide()
	var area:Vector2=main.get_viewport_rect().size
	var width:=mini(420,int(area.x)-28)
	var content:=VBoxContainer.new()
	content.custom_minimum_size.x=width-24
	dialog.add_child(content)
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size=Vector2(width-24,minf(240,maxf(92,area.y-140)))
	content.add_child(scroll)
	undo_prompt=Label.new()
	undo_prompt.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	undo_prompt.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	undo_prompt.text=prompt
	scroll.add_child(undo_prompt)
	var actions:=HBoxContainer.new()
	content.add_child(actions)
	undo_cancel=Button.new()
	undo_cancel.text="취소"
	undo_ok=Button.new()
	undo_ok.text=action
	for button in [undo_cancel,undo_ok]:
		button.custom_minimum_size.y=44
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		actions.add_child(button)
	undo_cancel.pressed.connect(func():
		if dialog==undo_confirmation:_cancel_undo())
	dialog.canceled.connect(func():
		if dialog==undo_confirmation:_cancel_undo())
	dialog.close_requested.connect(func():
		if dialog==undo_confirmation:_cancel_undo())
	undo_ok.pressed.connect(func():
		if dialog!=undo_confirmation or not is_instance_valid(dialog) or dialog.is_queued_for_deletion():return
		_cancel_undo()
		on_accept.call())
	_buttons()
	dialog.popup_centered(Vector2i(width,int(scroll.custom_minimum_size.y)+90))
	undo_cancel.grab_focus()

func _unchanged(expected_game:int,expected_digest:String,expected_payload:Dictionary) -> bool:
	return not busy and not main.campaign.battle_active and main.campaign.get_instance_id()==expected_game and main.saver.current_snapshot_digest()==expected_digest and main.saver.snapshot(main.campaign)==expected_payload

func _confirm_undo() -> void:
	if busy or is_queued_for_deletion() or main.campaign.battle_active or is_instance_valid(undo_confirmation):return
	var backup:Dictionary=main.saver.read_before_cloud()
	if backup.is_empty():
		_buttons()
		return
	var expected_game:int=main.campaign.get_instance_id()
	var expected_payload:Dictionary=main.saver.snapshot(main.campaign)
	var expected_digest:String=main.saver.current_snapshot_digest()
	var server_text:=_server_status(revision,server_saved_at) if revision>0 else "서버 저장 정보 미확인"
	_confirm_replace("되돌리기","현재 기기\n"+_local_summary()+"\n\n복원할 기기 저장\n"+_summary(backup)+"\n복구본 저장: "+_local_time(true)+"\n\n"+server_text+" (변경 없음)\n기존 복구본은 보관함에 남습니다.",func():
		if not _unchanged(expected_game,expected_digest,expected_payload):
			notice.text="되돌리기 확인 중 기기 진행이 바뀌었습니다. 현재 게임을 유지합니다."
			return
		_restore_local_backup(backup))

func _restore_local_backup(expected: Dictionary) -> void:
	if busy or main.campaign.battle_active:return
	var backup:Dictionary=main.saver.read_before_cloud()
	var restored=preload("res://scripts/core/campaign_state.gd").new()
	if backup.is_empty() or backup!=expected or not main.saver.restore(restored,backup) or not main.saver.replace_cloud_campaign(main.campaign,restored,false):
		notice.text="기기 저장을 되돌리지 못했습니다. 현재 캠페인을 유지합니다."
	else:
		_adopt(restored)
		notice.text="복원 전 기기 저장으로 돌아왔습니다. 기존 복구본은 보관함에 남고 서버 저장은 그대로입니다."
	_buttons()

func _request(path: String, method: int, payload: Dictionary = {}) -> Dictionary:
	var headers := PackedStringArray(["apikey: " + str(CONFIG.data["key"]), "Content-Type: application/json"])
	if not token.is_empty():
		headers.append("Authorization: Bearer " + token)
	var body := "" if method == HTTPClient.METHOD_GET else JSON.stringify(payload)
	if http.request(str(CONFIG.data["url"]) + path, headers, method, body) != OK:
		return {"ok": false}
	var result: Array = await http.request_completed
	return {"ok": int(result[0]) == HTTPRequest.RESULT_SUCCESS and int(result[1]) >= 200 and int(result[1]) < 300, "data": JSON.parse_string(result[3].get_string_from_utf8())}

# PostgREST exposes the existing updated_at value; never substitute the device clock.
func _server_save_time(value: String) -> String:
	var pattern := RegEx.new()
	pattern.compile("^(\\d{4}-\\d{2}-\\d{2})[T ](\\d{2}:\\d{2}:\\d{2})(?:\\.\\d+)?(Z|[+-]\\d{2}:\\d{2})$")
	var match_value := pattern.search(value)
	if match_value == null:
		return ""
	var zone := match_value.get_string(3)
	var offset := 0
	if zone != "Z":
		var hours := int(zone.substr(1,2))
		var minutes := int(zone.substr(4,2))
		if hours > 23 or minutes > 59:
			return ""
		offset = (hours*3600+minutes*60) * (-1 if zone.begins_with("-") else 1)
	var when := Time.get_unix_time_from_datetime_string(match_value.get_string(1)+"T"+match_value.get_string(2))
	return Time.get_datetime_string_from_unix_time(when-offset+9*3600,true)+" KST"

func _server_status(version: int, when: String) -> String:
	return "서버 저장 버전 %d" % version + (" · 마지막 저장 %s" % when if not when.is_empty() else " · 마지막 저장 시각 미확인")

# One checked row contract for every server response. A malformed or stale
# response never becomes authorization to overwrite a local/server save.
func _verified_row(result: Dictionary) -> Dictionary:
	if not result.get("ok",false) or not result.get("data") is Array or result["data"].size()!=1 or not result["data"][0] is Dictionary:
		return {}
	var row:Dictionary=result["data"][0]
	var value:Variant=row.get("revision")
	if not (value is int or value is float) or not is_finite(float(value)) or value<=0 or value!=int(value):
		return {}
	return row

func _login() -> void:
	if busy or is_queued_for_deletion() or is_instance_valid(undo_confirmation):return
	busy = true
	token = ""
	revision = -1
	server_saved_at = ""
	notice.text = "로그인하는 중입니다."
	_buttons()
	var result := await _request("/auth/v1/token?grant_type=password", HTTPClient.METHOD_POST, {"email": email.text.strip_edges(), "password": password.text})
	password.clear()
	if result.get("ok", false) and result.get("data") is Dictionary:
		token = str(result["data"].get("access_token", ""))
	if token.is_empty():
		notice.text = "로그인 실패. 계정 또는 연결을 확인하세요."
	else:
		notice.text = "클라우드 저장본을 확인하는 중입니다."
		var remote := await _request("/rest/v1/sea_godot_campaigns?select=revision,updated_at", HTTPClient.METHOD_GET)
		var row:=_verified_row(remote)
		if remote.get("ok",false) and remote.get("data") is Array and remote["data"].is_empty():
			revision=0
			notice.text="연결 성공 · 아직 서버에 저장본이 없습니다."
		elif not row.is_empty():
			revision=int(row["revision"])
			server_saved_at=_server_save_time(str(row.get("updated_at","")))
			notice.text="연결 성공 · "+_server_status(revision,server_saved_at)
		else:
			notice.text = "서버 저장소 초기화 또는 연결 확인 필요. 업로드 차단."
	busy = false
	_buttons()

func _download() -> void:
	if busy or is_queued_for_deletion() or is_instance_valid(undo_confirmation) or token.is_empty() or revision<=0 or main.campaign.battle_active:return
	var expected_game:int=main.campaign.get_instance_id()
	var expected_digest:String=main.saver.current_snapshot_digest()
	var expected_payload:Dictionary=main.saver.snapshot(main.campaign)
	var expected_revision:=revision
	var expected_token:=token
	busy=true
	notice.text="클라우드 저장본을 내려받는 중입니다."
	_buttons()
	var remote:=await _request("/rest/v1/sea_godot_campaigns?select=revision,payload,updated_at",HTTPClient.METHOD_GET)
	var row:=_verified_row(remote)
	var restored=preload("res://scripts/core/campaign_state.gd").new()
	busy=false
	if not _unchanged(expected_game,expected_digest,expected_payload):
		notice.text="불러오기 중 기기 진행이 바뀌었습니다. 현재 게임을 유지합니다."
	elif not row.is_empty() and int(row["revision"])>=expected_revision and row.get("payload") is Dictionary and main.saver.restore(restored,row["payload"]):
		var downloaded_revision:=int(row["revision"])
		var downloaded_time:=_server_save_time(str(row.get("updated_at","")))
		notice.text="내려받은 저장본을 확인하세요. 아직 기기 저장을 변경하지 않았습니다."
		_confirm_replace("불러오기","현재 기기\n"+_local_summary()+"\n\n내려받은 서버 저장\n"+_summary(row["payload"])+"\n"+_server_status(downloaded_revision,downloaded_time)+"\n\n확인한 버전으로 기기 진행을 바꿉니다. 기존 복구본은 보관함에 남습니다.",func():
			if not _unchanged(expected_game,expected_digest,expected_payload) or revision!=expected_revision or token!=expected_token:
				notice.text="불러오기 확인 중 기기 진행 또는 연결이 바뀌었습니다. 현재 게임을 유지합니다."
				return
			if not main.saver.replace_cloud_campaign(main.campaign,restored,true):
				notice.text="기기 저장 또는 복구본 보호 실패. 불러오기 중단."
			else:
				revision=downloaded_revision
				_adopt(restored)
				server_saved_at=downloaded_time
				notice.text="클라우드 복원 완료 · "+_server_status(revision,server_saved_at)
			_buttons())
	else:
		notice.text="클라우드 저장 검증 실패."
	_buttons()

func _upload() -> void:
	if busy or is_queued_for_deletion() or is_instance_valid(undo_confirmation) or token.is_empty() or revision<0:return
	if main.campaign.side.is_empty() or main.campaign.battle_active or not main.saver.save(main.campaign):
		notice.text = "로컬 저장 실패. 업로드 중단."
		return
	busy = true
	notice.text = "기기에 저장했습니다. 명시적으로 요청한 클라우드 업로드를 진행합니다."
	_buttons()
	var expected_revision:=revision
	var sent_campaign_id:int=main.campaign.get_instance_id()
	var sent_payload:Dictionary=main.saver.snapshot(main.campaign)
	var result := await _request("/rest/v1/rpc/sea_godot_save",HTTPClient.METHOD_POST,{"p_expected":expected_revision,"p_payload":sent_payload})
	var ack:=_verified_row(result)
	if not ack.is_empty() and int(ack["revision"])==expected_revision+1:
		server_saved_at=""
		notice.text="서버 저장 응답 수신 · 원본 재조회 중"
		var remote:=await _request("/rest/v1/sea_godot_campaigns?select=revision,payload,updated_at",HTTPClient.METHOD_GET)
		var row:=_verified_row(remote)
		# Compare the exact JSON value sent rather than the potentially changed
		# live campaign or a revision alone. No automatic retry on ambiguity.
		if not row.is_empty() and int(row["revision"])==expected_revision+1 and row.get("payload") is Dictionary and row["payload"]==JSON.parse_string(JSON.stringify(sent_payload)):
			revision=int(row["revision"])
			server_saved_at=_server_save_time(str(row.get("updated_at","")))
			notice.text="업로드 완료 · "+_server_status(revision,server_saved_at)
			if main.campaign.get_instance_id()!=sent_campaign_id or main.saver.snapshot(main.campaign)!=sent_payload:
				notice.text+="\n요청 뒤 바뀐 현재 진행은 서버에 포함되지 않았습니다. 필요하면 다시 업로드하세요."
		else:
			revision=-1
			notice.text="서버 저장 응답은 받았으나 원본 재조회 불일치 또는 확인 실패. 재시도하지 않고 다시 로그인하여 확인하세요."
	else:
		revision=-1
		notice.text="충돌 또는 연결 실패. 자동 재시도하지 않습니다. 다시 로그인하여 확인하세요."
	busy=false
	_buttons()
