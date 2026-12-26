extends ScrollContainer
var content=VBoxContainer.new()
var preferences
var options=preload("res://preferences.gd").DEFAULTS.duplicate()
var settings_open=false
var return_scroll=0
var return_caret=-1
var return_index=-1
const Combat = preload("res://combat.gd")
const Childhood = preload("res://childhood.gd")
var life = Childhood.new()
const Voyage = preload("res://voyage.gd")
const Checkpoint = preload("res://checkpoint.gd")
var checkpoint = Checkpoint.new()
const Epilogues=preload("res://epilogues.gd")
const Collection=preload("res://collection.gd")
var ledger
var reader
var archive_page=0
var archive_id=""
var endings
var gallery=-2
var show_enemy_action=false
const Feedback=preload("res://combat_feedback.gd")
var visual_changes=[]
var inspected_encounter=null

func inspect_enemy(show:bool):
	inspected_encounter=state if show else null

func card_end_hint(owner,index,choice=-1):
	return end_hint(state.after_card(owner,index,choice),"사용 후 턴 종료 시")

func end_hint(result,prefix):
	if result.is_empty(): return ""
	var lines=PackedStringArray()
	if result.health[0]<=0: lines.append("패배 예상")
	elif result.enemy<=0: lines.append("승리 예상")
	elif result.phase>state.echoes.get("phase",1): lines.append("다음 턴 보스 %d단계"%result.phase)
	for k in state.living():
		if state.hp[k]!=result.health[k]:
			lines.append("%s %d → %d"%[owner_name(k),state.hp[k],result.health[k]])
	if lines.is_empty(): lines.append("아군 체력 유지")
	return prefix+" · "+" · ".join(lines)

func enemy_forecast(line):
	var result=state.preview_enemy()
	var changes=[]
	var critical=result.health[0]<=0
	if critical: changes.append("패배 예상")
	elif result.enemy<=0: changes.append("승리 예상")
	for k in state.living():
		if state.hp[k]!=result.health[k]:
			changes.append("%s %d → %d"%[owner_name(k),state.hp[k],result.health[k]])
	if changes.is_empty(): changes.append("체력 유지")
	if result.enemy!=state.enemy: changes.append("적 %d → %d"%[state.enemy,result.enemy])
	var forecast=Label.new()
	forecast.text="턴 종료 시    "+"    ·    ".join(changes)
	forecast.size_flags_horizontal=SIZE_EXPAND_FILL
	forecast.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	forecast.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	forecast.add_theme_font_size_override("font_size",21 if options.large else 17)
	line.add_child(forecast)
	forecast.modulate=Color("#ff9988" if critical else "#ffda8a")

func finish_player_turn():
	inspect_enemy(false)
	state.end_turn()
	show_enemy_action=not state.finished()
var relic_group="전체"
var weapon_page=0
var relic_page=0
const Trials=preload("res://hidden_boss.gd")

func trial_menu():
	caption("숨겨진 결전    /    한 번의 도전",28)
	caption("전원 체력을 회복하고 시작합니다. 패배하거나 물러나도 원래 결말과 항해 기록은 유지됩니다.",17)
	var choices=Trials.eligible(trip)
	for id in range(Trials.BOSSES.size()):
		var boss=Trials.BOSSES[id]
		var label=boss[0] if id in choices else "미개방"
		var line=row()
		browse_button(line,label+"    ·    "+boss[3],-10-id)
		line.get_child(0).disabled=id not in choices
	browse_button(row(),"도전하지 않고 돌아가기",-2)

func trial_preview(id):
	var boss=Trials.BOSSES[id]
	caption("숨겨진 결전    /    적 체력을 0으로 만들기",26)
	var preview={"life":life,"boss":boss,"chapter":5,"health":trip.maximum,"boons":trip.boons}
	for line in preload("res://boss_brief.gd").lines(preview): caption(line,18)
	caption(Combat.BossPhase.brief(5)+"    ·    "+Combat.BossPhase.milestones(5,boss[1]),17)
	caption("시작하면 이번 항해에서 다른 결전은 선택할 수 없습니다.",17)
	var actions=row()
	browse_button(actions,"목록으로",-4)
	button(actions,"도전 시작",begin_trial.bind(id))

func begin_trial(id):
	if Trials.start(trip,id):
		gallery=-2
		state=trip.fight()

func finish_trial():
	if Trials.finish(trip,state):
		gallery=-2
		state=null

func record_ending():
	if not trip or trip.page!="ending": return
	if not trip.boons.has("epilogue"): trip.boons.epilogue=Epilogues.select(trip)
	if endings: endings.unlock(trip.boons.epilogue,life.ascension)
	if ledger: settle_run(true)

func browse(id:int):
	gallery=id
	render()

# Browsing never replaces the previous autosave.
func browse_button(box,label,id):
	var b=Button.new()
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.text=label
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.custom_minimum_size.y=52
	b.pressed.connect(browse.bind(id))
	box.add_child(b)

func settle_run(win):
	if trip and trip.port=="재회전": return
	if not ledger or not trip: return
	if not win and (not state or not state.finished() or state.hp[0]>0 or trip.boons.has("trial_id")): return
	if ledger.read_entry(life.run_id).is_empty():
		var entry=preload("res://settlement.gd").build(trip,win)
		if not win:
			entry.defeat=preload("res://turn_damage.gd").recap(state)
			for card in state.echoes.get("plays",{}):
				entry.plays[card]=entry.plays.get(card,0)+state.echoes.plays[card]
		var previous=[]
		var prior_xp=0
		for id in ledger.ids():
			var past=ledger.read_entry(id)
			if past.is_empty(): continue
			previous.append(past)
			prior_xp+=past.xp
		entry.new_titles=preload("res://achievements.gd").new_titles(previous,entry)
		entry.level_before=1+floori(prior_xp/200.0)
		entry.level_after=1+floori((prior_xp+entry.xp)/200.0)
		if not ledger.record(life.run_id,entry): return
	if not win: gallery=-6

func apply_level():
	if ledger:
		var level=ledger.summary().level
		life.card_level=mini(5,level)
		life.mentor_limit=15+life.card_level
		life.crew_level=mini(13,level)

func archive_button(box,label,callback,locked=false):
	var b=Button.new()
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.text=label
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.custom_minimum_size.y=52
	b.disabled=locked
	b.pressed.connect(func():
		callback.call()
		render())
	box.add_child(b)

func open_reader(tab):
	reader=preload("res://archive_reader.gd").new()
	if tab>=2:
		reader.load_entry(ledger.read_entry(life.run_id if trip else archive_id),tab)
	else:
		var entries=[]
		for id in ledger.ids(): entries.append(ledger.read_entry(id))
		reader.load_catalog(entries,tab)

func ledger_view():
	if reader:
		reader.show(self)
		return
	var totals=ledger.summary()
	caption("항해 기록부    ·    레벨 %d    /    다음 레벨까지 %d XP"%[totals.level,200-totals.xp%200],25)
	caption("인생 %d회    완주 %d회    최고 승천 %d    결말 %d / 10"%[totals.lives,totals.wins,totals.best,endings.unlocked().size()],18)
	if ledger.warning!="": caption(ledger.warning,16)
	var unlocks=preload("res://card_unlocks.gd")
	var upcoming=unlocks.gains(totals.level,totals.level+1)
	if upcoming!="": caption("레벨 %d에서 %s 개방    ·    다음 인생부터 등장"%[totals.level+1,upcoming],17)
	else:
		var counts=unlocks.counts(totals.level)
		caption("동료 %d명 · 스승 %d명 · 연계·직업·지속 카드 %d장 개방"%[counts.crew,counts.mentors,counts.cards],17)
	if trip or archive_id!="":
		var entry=ledger.read_entry(life.run_id if trip else archive_id)
		if not entry.is_empty():
			caption("%s    ·    %d장 %s    +%d XP"%[entry.title,entry.chapter,"완주" if entry.win else "패배",entry.xp],23)
			if not entry.get("new_titles",[]).is_empty():
				caption("이번 인생에서 달성한 업적    "+" · ".join(entry.new_titles),18)
			if entry.get("level_after",0)>entry.get("level_before",0):
				var gains=unlocks.gains(entry.level_before,entry.level_after)
				caption("레벨 %d → %d"%[entry.level_before,entry.level_after]+("    ·    다음 인생부터 "+gains+" 개방" if gains!="" else ""),18)
			var parts=[]
			for field in entry.scores: parts.append("%s %d"%[field,entry.scores[field]])
			caption("   /   ".join(parts),17)
			caption(" → ".join(entry.notes),17)
			caption("유물    "+" · ".join(entry.relics),16)
			caption("방문 %d곳    전투 %d승    보스 %d승    승리한 전투 총 %d턴"%[entry.get("route",[]).size(),entry.victories.size(),entry.bosses,entry.turns],16)
			archive_button(row(),"상세 기록",open_reader.bind(2))
		if trip and trip.page!="ending":
			button(row(),"새 인생",restart)
		elif trip: browse_button(row(),"돌아가기",-2)
		else: archive_button(row(),"목록으로",func(): archive_id="")
		return
	var links=row()
	archive_button(links,"항해 통계",func():
		reader=preload("res://voyage_stats.gd").new()
		for id in ledger.ids(): reader.entries.append(ledger.read_entry(id)))
	archive_button(links,"업적",open_reader.bind(0))
	archive_button(links,"발견 도감",open_reader.bind(1))
	archive_button(links,"레벨별 개방",func(): reader=preload("res://progression.gd").new(totals))
	var ids=ledger.ids()
	for id in ids.slice(archive_page*4,archive_page*4+4):
		var entry=ledger.read_entry(id)
		if entry.is_empty(): continue
		archive_button(row(),"%s    %s    %d장    %s    +%d XP"%[entry.title,level_name(entry.ascension),entry.chapter,"완주" if entry.win else "패배",entry.xp],open_entry.bind(id))
	var nav=row()
	archive_button(nav,"이전",func(): archive_page-=1,archive_page==0)
	browse_button(nav,"돌아가기",-2)
	archive_button(nav,"다음",func(): archive_page+=1,(archive_page+1)*4>=ids.size())

func open_entry(id):
	archive_id=id

func gallery_view():
	if gallery==-6:
		ledger_view()
		return
	if gallery==-4:
		trial_menu()
		return
	if gallery<=-10:
		trial_preview(-10-gallery)
		return
	if gallery==-5:
		caption("이번 도전을 마칠까요?",28)
		caption("다시 도전할 수 없습니다. 일반 결말은 그대로 남습니다.",18)
		var controls=row()
		browse_button(controls,"전투 계속",-2)
		button(controls,"물러나기 확정",finish_trial)
		return
	if gallery==-3:
		log_view()
		return
	var known=endings.unlocked()
	caption("결말 도감    /    %d개 발견 · 총 10개"%known.size(),26)
	if endings.warning!="": caption(endings.warning,16)
	if gallery==-1:
		caption("여러 조건을 충족하면 앞 번호의 결말을 봅니다. 미발견 항목을 누르면 단서를 볼 수 있습니다.",17)
		var line
		for i in range(Epilogues.STORIES.size()):
			if i%2==0: line=row()
			var label=Epilogues.STORIES[i][0] if i in known else "미발견"
			browse_button(line,"%02d    %s"%[i+1,label],i)
		browse_button(row(),"돌아가기",-2)
	else:
		var story=Epilogues.STORIES[gallery]
		caption("제%d화    %s"%[gallery+1,story[0] if gallery in known else "미발견"],26)
		if gallery in known:
			content.add_child(preload("res://old_harbor.gd").new())
			caption(story[1],20)
		caption("단서    "+story[2],18)
		browse_button(row(),"결말 목록",-1)
var trip
var state
var pending = []
var mentor_page=0
const Status=preload("res://status_guide.gd")
var crew_open=false

func toggle_crew():
	crew_open=not crew_open

func open_crew_tool(k,weapon):
	crew_open=false
	if weapon: select_holder(k)
	else: inventory(k)

var fruit_journal=false
var fruit_menu=preload("res://fruit_menu.gd").new()
var haki_student=-1
const HAKI={
	"무장색":"행동자일 때 매 턴 첫 공격의 첫 타격이 적 방어를 무시합니다.",
	"견문색":"전투마다 한 번, 한 번에 피해 10 이상인 단발 공격을 회피합니다.",
	"패왕색":"생존 중 적의 타격당 피해와 방어 획득량을 2 낮춥니다. 중첩되지 않습니다."
}

func haki_summary(k):
	var learned=trip.boons.get("haki",{}).get(k,[])
	return " · ".join(learned) if not learned.is_empty() else "미습득"

func choose_student(k):
	haki_student=k

func learn_passive(kind):
	trip.learn_haki(haki_student,kind)
	haki_student=-1

func haki_view():
	caption("패기 수련    /    "+owner_name(haki_student),28)
	caption("한 명이 한 가지를 익힙니다. 전투 중 에너지와 선장 기술 횟수를 쓰지 않고 자동으로 발동합니다.",17)
	var tabs=row()
	for k in trip.crew():
		button(tabs,owner_name(k),choose_student.bind(k),k==haki_student)
	caption("배운 패기    "+haki_summary(haki_student),18)
	var options=trip.haki_options(haki_student)
	for kind in options:
		button(row(),kind+"    ·    "+HAKI[kind],learn_passive.bind(kind))
	if options.is_empty(): caption("현재 배울 수 있는 패기가 없습니다.",18)
	button(row(),"수련 선택으로",choose_student.bind(-1))

var training_card=false
var training_page=0

func train_slot(owner,slot):
	training_card=false
	trip.train_card(owner,slot)

func training_view():
	caption("카드 한 장 강화",28)
	caption("현재 덱에서 한 장을 고르세요. 이미 강화한 카드는 다시 강화할 수 없습니다.",18)
	var choices=[]
	var seen=[]
	for option in trip.upgrade_options():
		var card=trip.decks[option[0]][option[1]]
		if [option[0],card] in seen: continue
		seen.append([option[0],card])
		choices.append(option)
	var pages=maxi(1,ceili(choices.size()/6.0))
	training_page=clampi(training_page,0,pages-1)
	for option in choices.slice(training_page*6,training_page*6+6):
		var owner=option[0]
		var slot=option[1]
		var card=trip.decks[owner][slot]
		var label=Combat.describe(card)+"    →    "+Combat.describe(card+"+")
		if card in Combat.Signatures.Skills.ids:
			label=Combat.Signatures.Training.delta(Combat.Signatures.specs[card])+"    ·    "+Combat.describe(card+"+")
		button(row(),"%s    ·    %s    %s"%[owner_name(owner),card,label],train_slot.bind(owner,slot))
	if pages>1:
		var nav=row()
		archive_button(nav,"이전 카드",func(): training_page-=1,training_page==0)
		archive_button(nav,"%d / %d"%[training_page+1,pages],func(): pass,true)
		archive_button(nav,"다음 카드",func(): training_page+=1,training_page==pages-1)
	button(row(),"수련 선택으로",func(): training_card=false)

var confirming_pact=false
var temporary_pact=false
const PACT_REWARDS={"후유증":"40만 베리","빚 독촉":"70만 베리","불면":"선장 최대 체력과 현재 체력 +6","심해의 낙인":"해적단 공격 +2"}

func accept_pact():
	confirming_pact=false
	if temporary_pact: trip.take_aftershock()
	else: trip.take_pact()
	temporary_pact=false

func pact_view():
	var curse="후유증" if temporary_pact else trip.pact_card()
	caption("저주 계약    /    "+curse,30)
	caption("보물을 대신해 "+PACT_REWARDS[curse]+" 보상을 받습니다.",20)
	caption("선장 덱에 사용할 수 없는 저주 한 장이 추가됩니다.",18)
	caption(Combat.describe(curse),20)
	if temporary_pact: caption("상점 해제 불가 · 재회전과 도전 전투는 승수에서 제외합니다.",18)
	else: caption("상점이나 정화 사건에서 비용을 내고 제거할 수 있습니다." if Combat.CURSES[curse] else "이번 항해가 끝날 때까지 제거할 수 없습니다.",18)
	if life.gift=="검은 깃펜": caption("검은 깃펜    ·    저주가 하나 이상이면 첫 턴 에너지 +2",18)
	var actions=row()
	button(actions,"다른 보물 보기",func(): confirming_pact=false; temporary_pact=false)
	button(actions,"계약 확정",accept_pact)

var reading_status=false
var odds_panel
var deck_tab=-1
var turn_log_page=0

func inspect_deck(tab:int):
	deck_tab=tab
	turn_log_page=0

func pile_summary(cards):
	var counts={}
	for card in cards: counts[card]=counts.get(card,0)+1
	var names=counts.keys()
	names.sort()
	var entries=[]
	for card in names: entries.append(card+(" ×%d"%counts[card] if counts[card]>1 else ""))
	return "    ·    ".join(entries) if entries else "없음"

func turn_log():
	var damage=state.echoes.get("turn_damage",{})
	var sequences=state.echoes.get("turn_cards",{})
	var pages=maxi(1,ceili(state.turn/5.0))
	turn_log_page=clampi(turn_log_page,0,pages-1)
	var newest=state.turn-5*turn_log_page
	caption("카드로 줄인 적 체력    ·    반격과 턴 종료 피해 제외    ·    %d / %d쪽"%[turn_log_page+1,pages],16)
	for n in range(newest,maxi(0,newest-5),-1):
		var sequence=sequences.get(n,[])
		var display=" → ".join(sequence) if sequence else "사용한 카드 없음"
		if state.echoes.has("partial_damage") or state.echoes.has("partial_combo"):
			display="이전 저장에서 불러온 전투 · 일부 기록 없음    "+(" → ".join(sequence))
		var value=str(damage.get(n,0))
		if state.echoes.has("partial_damage") and n not in damage: value="미기록"
		caption("%d턴 · 피해 %s    |    %s"%[n,value,display],17)
	var nav=row()
	archive_button(nav,"이전 5턴",func(): turn_log_page+=1,turn_log_page+1>=pages)
	archive_button(nav,"최근 5턴",func(): turn_log_page-=1,turn_log_page==0)

func battle_decks():
	var powers=state.echoes.get("powers",{})
	caption("전투 기록    /    %d턴"%state.turn,26)
	var tabs=row()
	button(tabs,"지속 %d"%powers.size(),inspect_deck.bind(-2),deck_tab==-2)
	button(tabs,"소멸 %d"%state.ashes.size(),inspect_deck.bind(-3),deck_tab==-3)
	for k in range(state.hands.size()):
		button(tabs,owner_name(k),inspect_deck.bind(k),deck_tab==k)
	archive_button(row(),"턴별 피해와 카드 순서",inspect_deck.bind(-4),deck_tab==-4)
	if deck_tab==-4:
		turn_log()
	elif deck_tab==-2:
		var rows=Voyage.Relics.Relay.status(state)
		if rows:
			var last="공용" if state.echoes.get("previous_shared",false) else "개인"
			if not state.echoes.has("previous_shared"): last="없음"
			caption("손패 유물    ·    직전 카드 %s    ·    이번 턴 전환 %d회"%[last,state.echoes.get("switches",0)],18)
			for text in rows: caption(text,16)
		caption("지속 카드는 이번 전투 동안 유지됩니다. 같은 이름의 카드는 한 번만 설치할 수 있습니다.",17)
		if powers.is_empty(): caption("설치된 카드가 없습니다.",18)
		for card in powers:
			var k=powers[card]
			var who="해적단" if k==-1 else owner_name(k)
			var status=" · 발동 완료" if card in state.echoes.get("fired",[]) else ""
			caption("%s    ·    %s%s    %s"%[who,card,status,Combat.describe(card)],17)
	elif deck_tab==-3:
		caption("이번 전투에서 소멸한 카드",20)
		caption(pile_summary(state.ashes),18)
	else:
		var k=deck_tab
		caption("손패 %d    /    "%state.hands[k].size()+pile_summary(state.hands[k]),18)
		caption("뽑을 더미 %d    /    가나다순"%state.piles[k].size(),20)
		caption(pile_summary(state.piles[k]),18)
		caption("버린 더미 %d    /    "%state.discard[k].size()+pile_summary(state.discard[k]),18)
		if k!=2 and not state.held[k].is_empty(): caption("보존    /    "+pile_summary(state.held[k]),18)
	archive_button(row(),"결과로 돌아가기" if state.finished() else "전투로 돌아가기",inspect_deck.bind(-1))
var gathering=false
var gather_from=-1

func show_mentors(page:int):
	mentor_page=page

func request_gather():
	gathering=true
	gather_from=-1

func gather_view():
	caption("집결    ·    동료의 덱에서 한 장을 가져옵니다",26)
	var line=row()
	for k in state.living():
		if k==0 or state.piles[k].is_empty(): continue
		if gather_from<0: gather_from=k
		button(line,("✓ " if gather_from==k else "")+owner_name(k),func(): gather_from=k)
	if gather_from>=0:
		var shown=[]
		for card in state.piles[gather_from]:
			if card not in shown: shown.append(card)
		shown.sort()
		for i in range(shown.size()):
			if i%2==0: line=row()
			var card=shown[i]
			button(line,"%s   ·   비용 %s\n%s"%[card,Combat.cost_text(card),Combat.describe(card)],gather_card.bind(card))
	button(row(),"취소",func(): gathering=false)

func gather_card(card):
	if state.gather(gather_from,card): gathering=false

func restart():
	practice_results.clear()
	gallery=-2
	archive_id=""
	archive_page=0
	mentor_page=0
	gathering=false
	life = Childhood.new()
	apply_level()
	trip = null
	state = null

func owner_name(k):
	if trip and k not in [0,2]: return trip.crew_name(k)
	if k==1 and life.friend_id>=0: return Childhood.FRIENDS[life.friend_id][0]
	return Combat.NAMES[k]

func prologue():
	var step = life.notes.size()
	if step==0 and life.gift=="":
		var art = preload("res://swaddle.gd").new()
		content.add_child(art)
		caption("포대기 속에 무엇이 들어 있었을까?",30)
		content.get_child(-1).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		caption("한 가지를 골라 항해를 시작하세요.",18)
		content.get_child(-1).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		var gifts=row()
		for i in range(life.gift_options.size()):
			var gift=life.gift_options[i]
			var tile=preload("res://gift_choice.gd").new()
			tile.setup(gift,Childhood.GIFTS[gift],options)
			tile.pressed.connect(commit.bind(life.begin.bind(i)))
			gifts.add_child(tile)
		if endings:
			var tools=row()
			browse_button(tools,"결말 도감    %d / 10"%endings.unlocked().size(),-1)
			if ledger: browse_button(tools,"항해 기록부",-6)
			archive_button(tools,"설정  Esc",toggle_settings)
			if endings.highest>0: button(tools,"난이도 변경    ·    "+level_name(life.ascension),func(): choosing_level=true)
		return
	var candidate = life.data.bosses[life.boss] if life.boss>=0 else "미정"
	caption("제1장    /    "+life.gift+"                        예상 상대    "+candidate,22)
	if step == 0:
		if life.background>=0: caption(life.birth_text(),19)
		caption("어디에서 자랐을까?",36)
		for i in range(3):
			var home = life.data.origins[life.homes[i]]
			button(row(),home[0]+"    ·    "+home[2]+"\n"+home[1],life.choose.bind(i))
	elif step < 3:
		var event = life.data.stories[life.events[step-1]]
		caption(str(6+2*step)+"세    "+event[0],32)
		caption(event[1],18)
		for i in range(3):
			var option = event[2][i]
			var next = candidate
			if option.size()>2 and option[2]!=null:
				next = life.data.bosses[int(option[2])]
			button(row(),option[0]+"    →    "+next+"\n"+option[1],life.choose.bind(i))
	elif life.mentor==-1:
		caption("12세    누구에게 배우겠습니까?",30)
		caption("베기 한 장이 바뀝니다. 배운 기술은 전투마다 한 번 무료로 사용할 수 있습니다.",17)
		var pages=ceili(life.mentor_limit/5.0)
		for id in Childhood.MENTORS.keys().slice(0,life.mentor_limit).slice(mentor_page*5,mentor_page*5+5):
			var lesson=Childhood.MENTORS[id]
			var card=lesson[1]
			button(row(),"%s     ·     %s  (비용 %s)    %s\n%s    %s" % [lesson[0],card,Combat.cost_text(card),Combat.describe(card),lesson[2],lesson[3]],life.choose_mentor.bind(id))
		var tabs=row()
		for p in range(pages):
			button(tabs,"스승 %d–%d"%[5*p+1,mini(5*p+5,life.mentor_limit)],show_mentors.bind(p),p==mentor_page)
		return
	elif life.friend_id<0:
		caption("14세    첫 인연",32)
		for id in range(Childhood.FRIENDS.size()):
			var friend=Childhood.FRIENDS[id]
			button(row(),friend[0]+"    ·    "+friend[1]+"\n"+friend[2],life.choose_friend.bind(id))
		return
	elif not life.promised:
		var friend=Childhood.FRIENDS[life.friend_id]
		caption("14세    "+friend[0]+"와의 약속",32)
		caption(friend[1],20)
		button(row(),friend[3]+"    →    "+life.data.bosses[friend[4]],life.promise.bind(true))
		button(row(),"안전한 곳에서 함께 출항을 약속한다    →    "+candidate,life.promise.bind(false))
		return
	else:
		var end = life.data.endings[life.boss]
		caption("15세    "+end[0],32)
		caption(end[1],18)
		caption(end[2],20)
		caption("힘 %d     기량 %d     통솔 %d     추가 체력 %d" % [life.stats["힘"],life.stats["기량"],life.stats["통솔"],life.stats["최대 체력"]],20)
		caption("스승    "+Childhood.MENTORS[life.mentor][0]+"    ·    "+Childhood.MENTORS[life.mentor][2],18)
		button(row(),owner_name(1)+" 동행    ·    출항    ·    "+candidate,depart)
	caption("집중 %d    전투마다 재굴림 +%d        행운 %d    보물 유물 후보 +%d" % [life.stats["집중"],life.stats["집중"],life.stats["행운"],mini(2,life.stats["행운"])],16)


func _init():
	content.size_flags_horizontal=SIZE_EXPAND_FILL
	content.size_flags_vertical=SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",12)
	add_child(content)

var combat_sfx=preload("res://combat_sfx.gd").new()

func _ready():
	add_child(combat_sfx)
	if checkpoint:
		if not preferences: preferences=preload("res://preferences.gd").new(checkpoint.base+"-settings.bin")
		options=preferences.read()
		if not endings: endings=Collection.new(checkpoint.base+"-endings.json")
		ledger=preload("res://logbook.gd").new(checkpoint.base+"-runs")
		var saved = checkpoint.resume()
		if saved.is_empty(): apply_level()
		if not saved.is_empty():
			life = saved[0]
			trip = saved[1]
			state = saved[2]
			record_ending()
			if state and state.finished() and state.hp[0]<=0 and not trip.boons.has("trial_id") and not ledger.read_entry(life.run_id).is_empty(): gallery=-6
	apply_display()
	render()

func caption(value:String, size:int):
	var label = Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",maxi(21,size+3) if options.large else size)
	content.add_child(label)

func row():
	var box = HBoxContainer.new()
	box.add_theme_constant_override("separation",12)
	content.add_child(box)
	return box

func commit(callback:Callable):
	var old=state if trip and trip.page=="fight" and state and not state.finished() else null
	var before=Feedback.snapshot(old) if old else {}
	var used_before=old.used if old else 0
	callback.call()
	if old and state==old:
		var changes=Feedback.changes(before,state)
		if options.sfx: combat_sfx.feedback(changes,state.used>used_before)
		if not state.finished(): visual_changes=changes
	record_ending()
	if checkpoint: checkpoint.save(life,trip,state)
	render()
	visual_changes=[]

func button(box, value:String, callback:Callable, locked=false):
	var b = Button.new()
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.text = value
	b.disabled = locked
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 56
	b.pressed.connect(commit.bind(callback))
	box.add_child(b)

func style_hand_card(b,shared):
	var accent=Color("#f4c46b") if shared else Color("#69c9d9")
	for mode in ["normal","hover","pressed","disabled","focus"]:
		var frame=StyleBoxFlat.new()
		frame.set_corner_radius_all(6)
		frame.bg_color=Color("#252238") if shared else Color("#102b40")
		frame.border_color=accent
		frame.border_width_top=3
		if mode in ["hover","focus","pressed"]:
			frame.set_border_width_all(2)
			frame.bg_color=frame.bg_color.lightened(0.12)
		elif mode=="disabled":
			frame.bg_color=frame.bg_color.darkened(0.3)
			frame.border_color=accent.darkened(0.55)
		frame.content_margin_top=6
		frame.content_margin_bottom=6
		frame.content_margin_left=4
		frame.content_margin_right=4
		b.add_theme_stylebox_override(mode,frame)
	b.add_theme_color_override("font_disabled_color",Color("#99a3b2"))

var hand_motion=preload("res://hand_motion.gd").new()

func select_card(owner:int,index:int):
	if not state.can_play_at(owner,index): return
	if state.choice_options(owner,index).is_empty():
		if not options.reduced: hand_motion.launch(self,owner,index)
		hand_motion.spent(owner,index)
		state.play(owner,index)
	else:
		pending=[owner,index]

func settle_choice(value:int):
	var pick=pending
	pending=[]
	hand_motion.spent(pick[0],pick[1])
	state.play(pick[0],pick[1],value)

func choice_view():
	var k=pending[0]
	var i=pending[1]
	var name_of_card=state.hands[k][i]
	caption(name_of_card,32)
	caption({"정리":"이번 전투에서 소멸시킬 개인 카드를 선택하세요.","기억의 파도":"무료 복제를 확정하세요.","재점화":"남은 에너지를 모두 사용합니다.","납도":"버릴 개인 공격 카드를 선택하세요.","작전 지시":"버릴 개인 카드를 선택하세요."}.get(name_of_card,"먼저 뽑을 카드를 선택하세요."),20)
	var options=state.choice_options(k,i)
	caption("숫자 1~9, 0으로 대상 선택 · Enter로 확정 · Esc로 취소",17)
	var line
	for j in range(options.size()):
		if j%2==0: line=row()
		var opt=options[j]
		button(line,opt[1],settle_choice.bind(opt[0]))
		if j<10: line.get_child(-1).set_meta("combat_key",KEY_0+(j+1)%10)
		if self.options.tips:
			var hint=card_end_hint(k,i,opt[0])
			line.get_child(-1).tooltip_text=hint if hint else "뽑을 카드에 따라 턴 종료 체력이 달라질 수 있습니다."
	button(row(),"취소",func(): pending.clear())
	content.set_meta("choice_open",true)

var choosing_level=false

func level_name(n):
	return "기본" if n==0 else "승천 %d"%n

func choose_level(n):
	if life.gift=="" and life.notes.is_empty() and n>=0 and n<=endings.highest:
		life.ascension=n
	choosing_level=false

func level_view():
	caption("승천    ·    %s까지 개방"%level_name(endings.highest),28)
	caption("이전 단계의 효과가 누적됩니다. 최고 단계에서 5장을 클리어하면 다음 단계가 열립니다.",17)
	var line
	for n in range(11):
		if n%6==0: line=row()
		button(line,level_name(n)+(" ✓" if n==life.ascension else ""),choose_level.bind(n),n>endings.highest)
	for rule in ["1   각 해역에 강적 선택지 추가       2   일반 전투 피해 +1 / 타격","3   보스 피해 +1 / 타격       4   휴식 회복량 −5","5   상점 가격 +10%       6   보스의 세 번째 공격마다 피해 +2 / 타격","7   선장 시작 체력 −5       8   강적 행동 후 방어 +4","9   2장부터 보스가 매 4턴 전원 공격       10   선장 체력 5를 쓰는 사건 추가"]:
		caption(rule,17)
	button(row(),"돌아가기",func(): choosing_level=false)

func apply_display():
	var skin=Theme.new()
	skin.default_font_size=21 if options.large else 16
	if options.contrast:
		for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
			skin.set_color(key,"Button",Color.WHITE)
		skin.set_color("font_disabled_color","Button",Color("#abb8cc"))
		skin.set_color("font_color","Label",Color.WHITE)
		for key in ["normal","disabled","hover","pressed","focus"]:
			var style=StyleBoxFlat.new()
			style.bg_color=Color("#02060d") if key!="hover" else Color("#12407a")
			style.draw_center=key!="focus"
			style.border_color=Color("#ffdc62") if key in ["focus","hover","pressed"] else Color("#96d9ff" if key=="normal" else "#53627a")
			style.set_border_width_all(3 if key=="focus" else 2)
			style.set_corner_radius_all(5)
			style.content_margin_left=6
			style.content_margin_right=6
			skin.set_stylebox(key,"Button",style)
	content.theme=skin

func toggle_settings():
	if not settings_open:
		return_scroll=scroll_vertical
		var focused=get_viewport().gui_get_focus_owner()
		return_caret=focused.caret_column if focused is LineEdit else -1
		return_index=content.find_children("*","Button",true,false).find(get_viewport().gui_get_focus_owner())
	settings_open=not settings_open

func change_option(key):
	options[key]=not options[key]
	if key=="sfx":
		if options.sfx: combat_sfx.cue("card")
		else: combat_sfx.stop()
	if preferences: preferences.save(options)
	apply_display()

func settings_view():
	caption("화면 설정",30)
	caption("Esc  설정 열기 · 닫기       Tab  선택 이동       Enter  실행",17)
	caption("전투 중 1~9와 0은 손패 1~10번, R은 재굴림, E는 턴 종료로 이동합니다. Enter로 실행합니다.",17)
	caption("지도  숫자로 항로 선택 · Enter로 출항 · Page Up/Down 탐색 · Home으로 복귀",17)
	caption("Q  적과 아군 전환       A / D  이전·다음 생존 아군 선택",17)
	var names={"large":"큰 글씨","contrast":"고대비 버튼","tips":"카드와 인물 도움말","reduced":"전투 모션 줄이기","sfx":"전투 효과음"}
	for key in names:
		archive_button(row(),names[key]+"    ·    "+("켜짐" if options[key] else "꺼짐"),change_option.bind(key))
	if preferences and preferences.warning!="": caption(preferences.warning,16)
	archive_button(row(),"돌아가기",toggle_settings)

func _unhandled_key_input(event):
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.alt_pressed or event.meta_pressed or event.shift_pressed: return
	if event.ctrl_pressed:
		if event.keycode==KEY_F and not settings_open:
			var fields=content.find_children("*","LineEdit",true,false)
			if not fields.is_empty():
				fields[0].grab_focus()
				fields[0].select_all()
				ensure_control_visible(fields[0])
				get_viewport().set_input_as_handled()
		return
	if event.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if not settings_open and content.has_meta("reward_exchange"):
			commit(select_offer.bind(-1))
			return
		if not settings_open and not pending.is_empty() and content.has_meta("choice_open"):
			pending.clear()
		else:
			toggle_settings()
		render()
		return
	if settings_open or get_viewport().gui_get_focus_owner() is LineEdit: return
	var key=event.keycode
	if key in [KEY_Q,KEY_A,KEY_D]:
		var stage=content.get_node_or_null("BattleStage")
		if not stage or not stage.is_visible_in_tree() or not state or state.finished(): return
		get_viewport().set_input_as_handled()
		if key==KEY_Q:
			stage.switch_side(not stage.enemy_side)
			ensure_control_visible(stage)
		else:
			stage.cycle_target(self,1 if key==KEY_D else -1)
		return
	if key>=KEY_KP_0 and key<=KEY_KP_9: key=KEY_0+(key-KEY_KP_0)
	var chart=content.get_node_or_null("RouteMap")
	if chart and chart.is_visible_in_tree() and chart.navigate(key):
		ensure_control_visible(chart)
		get_viewport().set_input_as_handled()
		return
	if key not in [KEY_R,KEY_E] and (key<KEY_0 or key>KEY_9): return
	for b in content.find_children("*","Button",true,false):
		if b.get_meta("combat_key",-1)!=key or b.disabled or not b.is_visible_in_tree(): continue
		b.grab_focus()
		ensure_control_visible(b)
		get_viewport().set_input_as_handled()
		return

func render():
	if inspected_encounter!=state: inspected_encounter=null
	if not trip or trip.page!="relics": filter_relics("전체")
	var old=content.find_children("*","Button",true,false)
	var index=old.find(get_viewport().gui_get_focus_owner()) if is_inside_tree() else -1
	var was_settings=content.has_meta("settings")
	var previous=scroll_vertical
	content.remove_meta("choice_open")
	content.remove_meta("reward_exchange")
	redraw_view()
	var current=content.find_children("*","Button",true,false)
	if settings_open: content.set_meta("settings",true)
	elif was_settings: content.remove_meta("settings")
	if not options.tips:
		for b in current:
			if b.get_parent() is HBoxContainer: b.tooltip_text=""
	if was_settings and not settings_open:
		index=return_index
		previous=return_scroll
	elif settings_open and not was_settings:
		index=0
		previous=0
	elif not settings_open:
		previous=0
	scroll_vertical=previous
	if was_settings and not settings_open and return_caret>=0:
		var fields=content.find_children("*","LineEdit",true,false)
		if not fields.is_empty():
			fields[0].grab_focus()
			fields[0].caret_column=return_caret
			return
	if index>=0 and not current.is_empty():
		for offset in range(current.size()):
			var b=current[(mini(index,current.size()-1)+offset)%current.size()]
			if not b.disabled and b.is_visible_in_tree():
				b.grab_focus()
				break

func redraw_view():
	content.add_theme_constant_override("separation",12)
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()
	if settings_open:
		settings_view()
		return
	if checkpoint and checkpoint.warning!="": caption(checkpoint.warning,16)
	if choosing_level:
		level_view()
		return
	if gallery!=-2:
		gallery_view()
		return
	if crew_open:
		preload("res://crew_panel.gd").show_roster(self)
		return
	if fruit_journal:
		fruit_menu.journal(self)
		return
	if fruit_menu.student>=0 or fruit_menu.reveal>=0:
		fruit_menu.show(self)
		return
	if haki_student>=0:
		haki_view()
		return
	if training_card:
		training_view()
		return
	if confirming_pact:
		pact_view()
		return
	if not replacement.is_empty():
		replacement_view()
		return
	if odds_panel:
		odds_panel.show(self)
		return
	if deck_tab!=-1:
		battle_decks()
		return
	if reading_status:
		caption("적 상태    ·    "+trip.foe[0],28)
		caption("숫자는 남은 턴입니다. 같은 상태를 다시 걸면 지속 시간만 갱신됩니다.",17)
		for line in Status.lines(state): caption(line,17)
		for line in Combat.CrewStatus.lines(state): caption(line,17)
		button(row(),"전투로 돌아가기",func(): reading_status=false)
		return
	if gathering:
		gather_view()
		return
	if not pending.is_empty():
		choice_view()
		return
	if trip and trip.page != "fight":
		journey()
		return
	if state == null:
		prologue()
		return
	var challenge=trip.port=="재회전" and trip.foe==Years.CHALLENGE
	if challenge:
		var bar=row()
		var goal=Label.new()
		goal.text="심화 모의전    ·    %d턴    ·    "%state.turn+("목표 시간 경과 · 계속 전투 가능" if state.turn>Years.GOAL else "%d턴 이내 승리 목표"%Years.GOAL)
		goal.size_flags_horizontal=SIZE_EXPAND_FILL
		goal.add_theme_font_size_override("font_size",21)
		bar.add_child(goal)
		var gauge=preload("res://drill_gauge.gd").new()
		gauge.turn=state.turn
		gauge.custom_minimum_size=Vector2(180,24)
		bar.add_child(gauge)
	else:
		caption("항해록     /     %d장                                      %d 턴" % [trip.chapter,state.turn],22)
	if state.finished():
		if trip.port=="재회전":
			caption(("심화 모의전" if challenge else "등대 모의전")+"    ·    "+Years.grade(state),30)
			caption("%d턴    ·    훈련선 피해 %d / %d    ·    선장 체력 %d / %d"%[state.turn,state.enemy_max-state.enemy,state.enemy_max,state.hp[0],state.max_hp[0]],19)
			var stats=preload("res://turn_damage.gd")
			var current=stats.recap(state)
			for line in stats.recap_lines(current).slice(1): caption(line,18)
			practice_comparison(challenge,current)
			caption("체력과 보유품은 그대로입니다. 마지막 모의전 결과만 항해 기록에 남습니다.",17)
			var leave=row()
			button(leave,"4장 항해 시작",Years.finish_duel.bind(trip,state))
			archive_button(leave,"턴별 피해 기록",inspect_deck.bind(-4))
			var drills=row()
			button(drills,"등대 모의전 연습 · 체력 %d"%Years.DUEL[1],practice_again.bind(false))
			button(drills,"심화 모의전 연습 · 체력 %d · %d턴 목표"%[Years.CHALLENGE[1],Years.GOAL],practice_again.bind(true))
			return
		caption("승리" if state.enemy == 0 and state.hp[0]>0 else "패배",42)
		if trip.boons.has("trial_id"):
			button(row(),"결말로 돌아가기",finish_trial)
			return
		var damage=preload("res://turn_damage.gd")
		for line in damage.recap_lines(damage.recap(state)): caption(line,18)
		if state.enemy==0 and state.hp[0]>0:
			button(row(),"전리품 확인",trip.victory.bind(state))
			archive_button(row(),"턴별 피해 기록",inspect_deck.bind(-4))
		else:
			button(row(),"다시 도전",func(): state = trip.fight())
			archive_button(row(),"턴별 피해 기록",inspect_deck.bind(-4))
			if ledger:
				if ledger.warning!="": caption(ledger.warning,16)
				button(row(),"재도전 포기 · 결산 확정",settle_run.bind(false))
				return
		button(row(),"새 인생",restart)
		return
	content.add_theme_constant_override("separation",7)
	var phase=Combat.BossPhase.detail(state)
	caption("%s     %d / %d      방어 %d    %s" % [trip.foe[0],state.enemy,int(trip.foe[1]),state.armor,phase],26 if phase!="" else 32)
	if state.echoes.has("support_hp"): caption(Combat.Support.detail(state),16)
	if state.echoes.has("part_hp"):
		var part_actions=row()
		button(part_actions,Combat.Parts.detail(state)+("    ·    부위 공격  1 에너지" if state.echoes.part_hp>0 else ""),Combat.Parts.strike.bind(state),not Combat.Parts.can_strike(state))
		part_actions.get_child(-1).custom_minimum_size.y=38
	var plan = state.plan()
	var intent = "방어 %d"%state.enemy_guard_gain() if state.boss==3 else "휴식"
	if state.echoes.has("frozen"): intent="빙결로 행동 불가"
	elif plan[1]:
		intent = "%s에게 피해 %d × %d" % [("전원" if plan[0]==2 else owner_name(plan[0])),plan[2],plan[1]]
	if plan[0]!=2 and state.will_dodge(plan[0]): intent=owner_name(plan[0])+" 견문색 회피 · 피해 0"
	var line=row()
	var incoming=Label.new()
	incoming.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	incoming.size_flags_horizontal=SIZE_EXPAND_FILL
	incoming.add_theme_font_size_override("font_size",23 if options.large else 20)
	line.add_child(incoming)
	incoming.text=(level_name(life.ascension)+"    " if life.ascension else "")+"다음 행동    "+intent+"     소멸 %d장" % state.ashes.size()+("    취약" if state.vulnerable else "")
	enemy_forecast(line)
	var warnings=Combat.CrewStatus.lines(state)
	if not warnings.is_empty(): caption("    /    ".join(warnings),16)
	var detail = state.intent_detail()
	if detail!="": caption(detail,16)
	var stage=preload("res://battle_stage.gd").new()
	content.add_child(stage)
	stage.setup(self,show_enemy_action)
	stage.feedback(visual_changes,trip.crew(),options.reduced)
	show_enemy_action=false
	var stored=Combat.RolePowers.reserved_energy(state)
	var reserve_hint="    ·    다음 턴 에너지 +%d"%stored if stored>0 else ""
	caption("%s 행동      에너지 %d     ·     %s" % [owner_name(state.actor),state.energy,weapon_label(trip.items.gear[state.actor])]+reserve_hint,22)
	var opening=preload("res://opening_traits.gd")
	var remaining=opening.sortable(state)
	if remaining>0:
		var choices=row()
		var pile=state.piles[state.actor]
		var offset=mini(3,pile.size())-remaining
		for i in range(remaining):
			button(choices,"고양이 눈 · %d번째  %s"%[offset+1,pile[-1-offset-i]],opening.sort_pick.bind(state,i))
	if opening.available(state):
		var choices=row()
		var pile=state.piles[state.actor]
		if state.talent==1:
			for i in [0,1]:
				button(choices,"다음 순서   %s → %s"%[pile[-1-i],pile[-2+i]],opening.choose.bind(state,i))
		else:
			for i in range(state.hands[state.actor].size()):
				button(choices,"%s ↔ %s"%[state.hands[state.actor][i],pile[-1]],opening.choose.bind(state,i))
	var cards = row()
	hand_motion.begin(state)
	var slots={}
	var links={}
	var visible_count = 0
	for owner in [state.actor,2]:
		for i in range(state.hands[owner].size()):
			if visible_count>0 and visible_count%6==0: cards=row()
			visible_count+=1
			var card = state.hands[owner][i]
			var category=Combat.category_of(card)
			var effect = Combat.describe(card)
			if card in Combat.ICE_ATTACKS and state.echoes.get("boss_resist",false): effect=effect.replace("빙결 1턴","약화 1턴 · 방어 −5")
			var title = card
			var recovery_lines=[]
			if owner==state.actor and i in state.retained: title+="  · 보존"
			if state.can_play_at(owner,i):
				var after=[] if card in Combat.HEAL_CARDS else state.preview_guard(owner,i)
				if card in Combat.HEAL_CARDS:
					var forecast=state.preview_heal(owner,i)
					var gain=0
					var guard=0
					for k in state.living():
						gain+=forecast.health[k]-state.hp[k]
						guard+=forecast.block[k]-state.block[k]
						if forecast.health[k]!=state.hp[k] or forecast.block[k]!=state.block[k]:
							recovery_lines.append("%s · 체력 %d → %d · 방어 %d → %d"%[owner_name(k),state.hp[k],forecast.health[k],state.block[k],forecast.block[k]])
					var bleeding=state.CrewStatus.bleeds_on_play(state) and not (state.talent==61 and card=="붕대" and state.target==0)
					var combined=card=="특제 정식" or state.talent==62 or bleeding or state.living().any(func(k):return k!=state.target and (forecast.health[k]!=state.hp[k] or forecast.block[k]!=state.block[k]))
					effect=("전원 합계 " if combined else owner_name(state.target)+" ")+("체력 변화 %+d"%gain if bleeding else "회복 +%d"%gain)
					if state.talent==61 and card=="붕대" and state.target==0: effect+=" · 출혈 해제"
					if guard: effect+=" · 방어 +%d"%guard
					if forecast.meal_bonus>state.meal_bonus: effect+=" · 다음 공격 +%d"%forecast.meal_bonus
				if card in ["파도 방벽","긴급 인양","전투 준비"]:
					var draw_result=state.draw_preview(card)
					effect="개인 %d장 뽑기"%draw_result.gained
					if draw_result.excess: effect+=" · 초과 %d장 버림"%draw_result.excess
					if draw_result.shield and after.is_empty(): effect+=" · 방어 +%d"%draw_result.shield
					if Combat.exhausts(card): effect+=" · 소멸"
				if card in Combat.X_CARDS or card in Combat.REPLAYS:
					var copied=card in Combat.REPLAYS
					var attack=state.echoes.replay_source if copied else card
					var magnitude=state.echoes.last_x if card=="기억의 파도" else state.energy
					var gained=after[state.actor]-state.block[state.actor]
					effect=(attack+" · " if copied else "")+"피해 %d × %d"%[Combat.CARDS[attack][1]+(3 if attack=="추적 포화" and state.mark>0 else 0),magnitude]
					if gained>0: effect+=" · 방어 +%d"%gained
					var allies=0
					for k in state.living():
						if k!=state.actor: allies+=after[k]-state.block[k]
					if allies>0: effect+=" · 동료 합계 +%d"%allies
				var spec=Combat.Signatures.specs.get(card,[])
				var guard_chain=not spec.is_empty() and spec[6] in ["shield","team"] and Combat.Signatures.active(state,card,state.price(owner,i))
				if card in Combat.HEAL_CARDS: pass
				elif Combat.CARDS[card][3]<=0 and not guard_chain:
					if not after.is_empty() and after!=state.block and card not in Combat.X_CARDS and card not in Combat.REPLAYS:
						for k in state.living():
							if after[k]>state.block[k]: effect+=" · %s 방어 +%d"%[owner_name(k),after[k]-state.block[k]]
				else:
					var total=0
					var recipient=state.actor
					for k in state.living():
						var delta=after[k]-state.block[k]
						total+=delta
						if delta>0: recipient=k
					var team=card in ["나란히 막기","공동 방어","공동 방어+"] or (guard_chain and spec[6]=="team") or state.living().filter(func(k):return after[k]>state.block[k]).size()>1
					var who="전원 합계" if team else owner_name(recipient)
					var extra=""
					if card in ["갑각 방벽","안개 장막","받아넘기기","흘리기","구조 밧줄"]:
						extra=" · "+effect.get_slice(" · ",1)
					if card=="흘리기" and owner==0 and "parry" in state.echoes: extra=" · 반격 6"
					effect="%s 방어 +%d"%[who,total]+extra
					if not spec.is_empty() and not guard_chain: effect+=" · "+Combat.describe(card).split(" · ")[-1]
				var predicted=state.preview_damage(owner,card)
				if predicted>0: title+="   → %d"%predicted
				if state.echoes.get("support_hp",0)>0 and Combat.CARDS[card][1]>0:
					title+=" · 증원 격파 +1 에너지" if state.echoes.support_hp==1 else " · 증원 −1"
				if card in Combat.Signatures.specs and Combat.Signatures.specs[card][5]!="always" and Combat.Signatures.active(state,card,state.price(owner,i)):
					title+=" · 연계 가능"
			if card in Combat.Signatures.ids: title+=" · 고유"
			if category=="지속" and card in state.echoes.get("powers",{}): title+=" · 설치됨"
			var cost_label="사용 불가" if card in Combat.CURSES else str(state.price(owner,i))
			if Combat.cost_text(card)=="X": cost_label="X = %d"%state.energy
			button(cards,"%s   ·   %s\n%s\n%s" % [owner_name(owner)+" · "+category,cost_label,title,effect],select_card.bind(owner,i),not state.can_play_at(owner,i))
			var hand_button=cards.get_child(-1)
			hand_motion.attach(hand_button,owner,i,options.reduced)
			hand_button.set_meta("combat_key",KEY_0+visible_count%10)
			hand_button.text="[%d] "%(visible_count%10)+hand_button.text
			if not options.contrast: style_hand_card(hand_button,owner==2)
			cards.get_child(-1).tooltip_text = (Combat.describe(card)+"\n" if Combat.CARDS[card][3]>0 or card in Combat.X_CARDS or card in Combat.REPLAYS or card in ["파도 방벽","긴급 인양","전투 준비"] else "")+Status.tip(card)
			if recovery_lines: hand_button.tooltip_text=("\n".join(recovery_lines)+"\n"+hand_button.tooltip_text).strip_edges()
			slots[Vector2i(owner,i)]=hand_button
			var source={}
			var hint=Combat.Signatures.hand_hint(state,owner,i,source) if options.tips else ""
			if source:
				links[hand_button]=source.slot
				if not source.ending.is_empty(): hint+="\n"+end_hint(source.ending,"연계 후 턴 종료 시")
			if options.tips:
				var ending=card_end_hint(owner,i)
				if ending: hint=(hint+"\n"+("단독 "+ending if source else ending)).strip_edges()
				var gap=state.chain_gap(card)
				if gap: hint=(hint+"\n"+gap).strip_edges()
				var relic_hint=Voyage.Relics.Relay.hint(state,owner,i)
				if relic_hint: hint=(hint+"\n"+relic_hint).strip_edges()
			if hint!="": hand_button.tooltip_text=(hint+"\n"+hand_button.tooltip_text).strip_edges()
			cards.get_child(-1).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			cards.get_child(-1).add_theme_font_size_override("font_size",20 if options.large else 15)
	for target in links:
		hand_motion.link_cards(target,slots[links[target]])
	var actions = row()
	button(actions,"재굴림   %d" % (int(state.reroll)+int(state.bonus_roll)+state.echoes.get("reroll",0)),state.roll,preload("res://turn_odds.gd").reason(state)!="")
	actions.get_child(-1).set_meta("combat_key",KEY_R)
	actions.get_child(-1).tooltip_text=preload("res://turn_odds.gd").reason(state)
	if state.mentor!=-1:
		var skill=Childhood.MENTORS[state.mentor]
		button(actions,skill[2]+("   ·   사용 완료" if state.active_used else "   ·   무료"),request_gather if state.mentor==1 else state.activate,not state.can_activate())
		actions.get_child(-1).tooltip_text=skill[3]
	if state.can_disable_cannon(): button(actions,"포대 파괴 · 에너지 2",state.disable_cannon)
	button(actions,"덱 · 지속 %d"%state.echoes.get("powers",{}).size(),inspect_deck.bind(-2))
	archive_button(actions,"주사위 확률",func(): odds_panel=preload("res://odds_panel.gd").new())
	button(actions,"상태 설명",func(): reading_status=true)
	if trip.boons.has("trial_id"): browse_button(actions,"물러나기",-5)
	button(actions,"턴 종료",finish_player_turn)
	actions.get_child(-1).set_meta("combat_key",KEY_E)
	actions.get_child(-1).tooltip_text="E로 이동 · Enter로 턴 종료"

func depart():
	practice_results.clear()
	trip = Voyage.new(life)
	state = trip.fight()

func close_management():
	trip.page="briefing" if trip.boons.has("preparing") else "map"

func leave_briefing():
	trip.boons.erase("preparing")
	trip.page="map"

func fight_boss():
	if trip.page!="briefing" or "보스" not in trip.road[trip.step]: return
	leave_briefing()
	trip.enter("보스")
	state=trip.fight()

func briefing_view():
	caption("결전 준비    /    적 체력을 0으로 만들기",27)
	for line in preload("res://boss_brief.gd").lines(trip): caption(line,18)
	caption(Combat.BossPhase.brief(trip.chapter)+"    ·    "+Combat.BossPhase.milestones(trip.chapter,trip.boss[1]),17)
	caption(Combat.Parts.brief(trip.chapter),17)
	caption(Combat.Support.brief(trip.chapter),17)
	var gear=[]
	for k in trip.crew():
		var item=trip.items.gear[k]
		gear.append(owner_name(k)+" · "+(item if item!="" else "맨손"))
	caption("장비    "+"    /    ".join(gear),16)
	button(row(),"결전 시작",fight_boss)
	var tools=row()
	button(tools,"덱 관리",inventory.bind(0))
	archive_button(tools,"해적단",toggle_crew)
	button(tools,"무기 교체",select_holder.bind(0))
	button(tools,"유물 확인",func(): trip.page="relics")
	button(tools,"항로로",leave_briefing)

func arrive(node):
	if trip.page!="map" or node not in trip.road[trip.step]: return
	if node=="보스":
		trip.boons.preparing=true
		trip.page="briefing"
		return
	trip.enter(node)
	if trip.page=="fight":
		state = trip.fight()

var replacement=[]
var forget_index=-1

func pick_replacement(slot):
	var offer=trip.offers[trip.selected]
	if trip.full_deck(offer[0]): replacement=[offer[0],offer[1],slot]
	else: trip.equip(slot)

func visit_choice(first):
	if trip.port=="인연":
		var card=Voyage.Reunions.overflow_card(trip,first)
		if card!="":
			replacement=[0,card,-1,first]
			return
	trip.resolve(first)

func finish_replacement(accept):
	var choice=replacement
	replacement=[]
	var index=forget_index
	forget_index=-1
	if not accept: return
	if choice[2]>=0:
		trip.equip(choice[2],index)
	elif trip.page=="visit" and trip.port=="인연" and Voyage.Reunions.allowed(trip,choice[3]):
		if index>=0:
			if not trip.can_forget(0,index) or Voyage.Reunions.overflow_card(trip,choice[3])!=choice[1]: return
			trip.reserve[0][index]=choice[1]
		trip.resolve(choice[3])

func replacement_view():
	var k=replacement[0]
	caption("%s 보관 한도 도달    ·    %d / %d장"%[owner_name(k),trip.decks[k].size()+trip.reserve[k].size(),trip.card_limit(k)],24)
	caption("새 카드    "+replacement[1]+"    ·    "+Combat.describe(replacement[1]),18)
	if forget_index<0:
		caption("영구히 잊을 보관 카드를 고르세요. 저주와 열매 전용 카드는 잊을 수 없습니다.",17)
		for i in range(trip.reserve[k].size()):
			var card=trip.reserve[k][i]
			archive_button(row(),card+"    ·    "+Combat.describe(card),mark_forgotten.bind(i),not trip.can_forget(k,i))
		if replacement[2]<0: button(row(),"카드 없이 인연 진행",finish_replacement.bind(true))
	else:
		caption(trip.reserve[k][forget_index]+" 카드를 영구히 잊습니다.",21)
		if replacement[2]>=0: caption("보관함으로 이동    "+trip.decks[k][replacement[2]],18)
		button(row(),"잊고 습득 확정",finish_replacement.bind(true))
		archive_button(row(),"다시 선택",mark_forgotten.bind(-1))
	archive_button(row(),"취소",finish_replacement.bind(false))

func mark_forgotten(i):
	forget_index=i

func select_offer(i):
	trip.selected=i

func inventory(k):
	pair_panel=null
	reserve_page=0
	trip.inventory_owner=k
	trip.bag_slot=-1
	trip.page="inventory"

func choose_stored(i):
	trip.bag_slot=i

func weapon_label(weapon):
	if weapon=="귀향검" or weapon in Voyage.Armory.Traits.DATA: return weapon+" · "+Voyage.Armory.description(weapon)
	if weapon=="": return "맨손"
	return "%s  +%d" % [weapon,Voyage.Armory.bonus(weapon)]

func armory_view():
	var t=trip
	caption("무기    ·    한 사람당 한 개    |    행동자의 첫 공격 첫 타격에만 피해를 더합니다. 공용 공격도 적용됩니다.",17)
	var people=row()
	for k in t.crew():
		if k==5: people=row()
		button(people,owner_name(k)+"    "+(t.items.gear[k] if t.items.gear[k] else "맨손"),select_holder.bind(k),k==t.weapon_owner)
	var held=t.items.gear[t.weapon_owner]
	var current=row()
	if held:
		var icon=preload("res://gift_badge.gd").new()
		icon.key=held
		current.add_child(icon)
	var summary=Label.new()
	summary.text=owner_name(t.weapon_owner)+"    ·    "+weapon_label(held)
	summary.size_flags_horizontal=SIZE_EXPAND_FILL
	summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	current.add_child(summary)
	var actions=row()
	button(actions,"장착 해제",t.change_weapon.bind(-1),t.items.gear[t.weapon_owner]=="")
	for k in t.crew():
		if k!=t.weapon_owner:
			button(actions,owner_name(k)+"와 교환",t.trade_weapons.bind(t.weapon_owner,k),not t.items.gear[k] and not t.items.gear[t.weapon_owner])
	var bag=t.items.bag
	var pages=maxi(1,ceili(bag.size()/6.0))
	weapon_page=clampi(weapon_page,0,pages-1)
	var hint=Label.new()
	var idle="보관함 %d개    ·    %d / %d    ·    선택하면 바로 장착합니다."%[bag.size(),weapon_page+1,pages]
	hint.text=idle
	hint.modulate=Color("#f4c46b")
	content.add_child(hint)
	var line
	for i in range(weapon_page*6,mini(bag.size(),weapon_page*6+6)):
		if i%3==0: line=row()
		var key=bag[i]
		button(line,weapon_label(key),t.change_weapon.bind(i))
		var b=line.get_child(-1)
		b.custom_minimum_size.y=72
		for mode in ["normal","hover","pressed","focus"]:
			var frame=StyleBoxFlat.new()
			frame.bg_color=Color.TRANSPARENT if mode=="focus" else Color("#20384f" if mode=="normal" else "#34556d")
			frame.set_corner_radius_all(7)
			frame.set_border_width_all(1)
			frame.border_color=Color("#54758a" if mode=="normal" else "#f4c46b")
			frame.content_margin_left=66
			frame.content_margin_right=8
			b.add_theme_stylebox_override(mode,frame)
		var badge=preload("res://gift_badge.gd").new()
		badge.key=key
		b.add_child(badge)
		badge.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		badge.size=Vector2(56,56)
		badge.position=Vector2(5,b.size.y/2-28)
		var diff="검술 효과 별도 적용" if "귀향검" in [held,key] else "기본 첫 타격 변화 %+d"%(Voyage.Armory.bonus(key)-Voyage.Armory.bonus(held))
		var compare=func(): hint.text=key+"    ·    "+diff+"    ·    "+Voyage.Armory.description(key)
		var reset=func(): hint.text=idle
		b.mouse_entered.connect(compare)
		b.focus_entered.connect(compare)
		b.mouse_exited.connect(reset)
		b.focus_exited.connect(reset)
	var nav=row()
	if pages>1:
		archive_button(nav,"이전 무기",func(): weapon_page-=1,weapon_page==0)
		archive_button(nav,"다음 무기",func(): weapon_page+=1,weapon_page==pages-1)
	if t.items.bag.is_empty(): hint.text="보관 중인 무기가 없습니다."
	button(nav,"결전 준비로" if t.boons.has("preparing") else "항로로",close_management)

func select_holder(k):
	weapon_page=0
	trip.weapon_owner=k
	trip.page="armory"

func filter_relics(group):
	relic_group=group
	relic_page=0

func relic_view():
	caption("유물    ·    항해 중 자동 적용",26)
	if life.background>=0: caption(life.birth_text(),16)
	if life.gift!="":
		var line=row()
		var badge=preload("res://gift_badge.gd").new()
		badge.key=life.gift
		line.add_child(badge)
		var label=Label.new()
		label.text=life.gift+"    "+Childhood.GIFTS[life.gift]
		label.size_flags_horizontal=SIZE_EXPAND_FILL
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line.add_child(label)
	var filters=row()
	for group in Voyage.Relics.GROUPS:
		archive_button(filters,group,filter_relics.bind(group),group==relic_group)
	var entries=[]
	for key in trip.relics:
		if relic_group!="전체" and Voyage.Relics.group(key)!=relic_group: continue
		if key==life.gift: continue
		entries.append(key)
	var pages=maxi(1,ceili(entries.size()/6.0))
	relic_page=clampi(relic_page,0,pages-1)
	if entries.is_empty():
		caption("강적을 이기거나 보물과 상점에서 유물을 찾을 수 있습니다." if trip.relics.is_empty() else "이 분류의 유물이 없습니다.",18)
	else:
		var grid=GridContainer.new()
		grid.columns=2
		grid.add_theme_constant_override("h_separation",18)
		grid.add_theme_constant_override("v_separation",10)
		content.add_child(grid)
		for key in entries.slice(6*relic_page,6*relic_page+6):
			var line=HBoxContainer.new()
			line.size_flags_horizontal=SIZE_EXPAND_FILL
			grid.add_child(line)
			var icon=preload("res://gift_badge.gd").new()
			icon.key=key
			icon.custom_minimum_size=Vector2(64,64)
			line.add_child(icon)
			var label=Label.new()
			label.text=key+"    ·    "+Voyage.Relics.group(key)+"\n"+Voyage.Relics.CATALOG[key][0]
			label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			label.size_flags_horizontal=SIZE_EXPAND_FILL
			line.add_child(label)
	if pages>1:
		caption("%d / %d    ·    %d개"%[relic_page+1,pages,entries.size()],16)
		var nav=row()
		archive_button(nav,"이전 유물",func(): relic_page-=1,relic_page==0)
		archive_button(nav,"다음 유물",func(): relic_page+=1,relic_page==pages-1)
	button(row(),"결전 준비로" if trip.boons.has("preparing") else "항로로",close_management)

func merchandise(actions):
	var t=trip
	var merchant=null
	if t.port=="상점":
		if t.shop_locked():
			caption("대금 영수증 · 첫 상점은 이용할 수 없습니다.",20)
			return
		merchant=preload("res://merchant.gd").new()
		merchant.name="ShopMerchant"
		merchant.offer(actions.get_child(0),t,"공격 훈련",30,Voyage.Market.price(t,30,"training"))
		merchant.message="한 번에 한 가지를 고를 수 있네. 가격을 잘 살펴보게."
		var curses=t.decks[0].filter(func(n): return Combat.CURSES.get(n,false))
		if not curses.is_empty():
			var removal=actions
			var fee=Voyage.Market.price(t,30,"training")
			for curse in curses:
				button(removal,"%s 제거   ·   %d만 베리"%[curse,fee],t.remove_curse.bind(curse),t.gold<fee)
				merchant.offer(removal.get_child(-1),t,curse+" 제거",30,fee)
		var price=Voyage.Market.price(t,20,"card")
		if not t.shop_cards().is_empty() or t.boons.has("fruit_offer"):
			var shelf=row()
			if t.boons.has("fruit_offer"):
				fruit_menu.entry(self,shelf)
				if shelf.get_child_count(): merchant.offer(shelf.get_child(-1),t,"열매",90,t.fruit_price())
			for card in t.shop_cards():
				button(shelf,"%d만 베리   %s 보관\n%s"%[price,card,Combat.describe(card)],t.buy_card.bind(card),t.gold<price)
				merchant.offer(shelf.get_child(-1),t,card,20,price)
				if options.tips:
					var links=Combat.shop_links(t.decks,card)
					var hint="구입 후 덱 관리에서 공용 덱에 장착하세요."
					if not links.is_empty(): hint+="\n장착 카드와 연계 · "+", ".join(links)
					shelf.get_child(-1).tooltip_text=hint
	var display=row() if not t.stock.is_empty() else null
	for key in t.stock:
		var info=Voyage.Relics.CATALOG[key]
		var price=Voyage.Market.price(t,info[1],"relic") if t.port=="상점" else 0
		var tile=preload("res://gift_choice.gd").new()
		tile.merchandise(key,info[0],options,price,t.gold)
		tile.pressed.connect(commit.bind(t.acquire.bind(key)))
		display.add_child(tile)
		if merchant:
			merchant.offer(tile,t,key+" · "+Voyage.Relics.group(key),info[1],price)
	if merchant:
		if t.stock.is_empty(): merchant.message="유물은 다 팔렸네. 훈련을 받고 가겠나?"
		content.add_child(merchant)

const DeckAnalysis=preload("res://deck_analysis.gd")
var reserve_page=0
var pair_panel=null

func deck_management():
	if pair_panel:
		pair_panel.show(self)
		return
	var t=trip
	var tabs=row()
	for owner in range(t.decks.size()):
		button(tabs,owner_name(owner),inventory.bind(owner),t.inventory_owner==owner)
	var k=t.inventory_owner
	if t.bag_slot<0:
		archive_button(tabs,"조합 확률",func():
			pair_panel=preload("res://pair_panel.gd").new()
			pair_panel.change_actor(0 if k==2 else k))
	var cards=t.decks[k]
	var stored=t.reserve[k]
	if k!=2:
		var powers=fruit_menu.summary(t,k)
		if t.boons.get("haki",{}).has(k): powers+="    ·    패기    "+haki_summary(k)
		caption(powers,16)
	var panel=row()
	var chart=preload("res://deck_curve.gd").new()
	chart.cards=cards
	chart.custom_minimum_size=Vector2(300,90)
	panel.add_child(chart)
	var summary=Label.new()
	summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	summary.size_flags_horizontal=SIZE_EXPAND_FILL
	var base=DeckAnalysis.describe(cards)
	summary.text=base
	panel.add_child(summary)
	var info=Label.new()
	info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	info.custom_minimum_size.y=44
	info.modulate=Color("#ffcf65")
	content.add_child(info)
	var draws=2 if k==2 else 4
	var odds=preload("res://draw_odds.gd").chances(cards,[],draws)
	var swapping=t.bag_slot>=0
	var incoming=stored[t.bag_slot] if swapping else ""
	var idle="장착할 카드    "+incoming+"    ·    교체할 카드를 선택하세요" if swapping else "장착 카드를 가리키거나 선택하면 효과를 확인합니다."
	info.text=idle
	var line
	for j in range(cards.size()):
		if j%5==0: line=row()
		var n=cards[j]
		var preview=t.exchange_preview(j)
		var tile=Button.new()
		tile.size_flags_horizontal=SIZE_EXPAND_FILL
		tile.custom_minimum_size.y=43
		tile.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		tile.text=n+"    ·    "+Combat.cost_text(n)
		style_hand_card(tile,k==2)
		line.add_child(tile)
		var effect="%s    ·    %s    %s    |    기본 %d장 중 1장 이상 %.1f%%"%[Combat.category_of(n),n,Combat.describe(n),draws,100*odds[n]]
		if n=="후유증": effect+=" · 해제까지 %d승"%t.boons.aftershock
		elif n in Combat.CURSES: effect+="    /    상점·정화 사건 제거 가능" if Combat.CURSES[n] else "    /    제거 불가"
		var inspect=func():
			if not swapping:
				info.text=effect
				if options.tips:
					var hint=Combat.Signatures.reward_hint(t.decks,k,j,n)
					if hint: info.text+="\n"+hint
			elif not preview.is_empty():
				chart.cards=preview
				summary.text="교체 후    "+DeckAnalysis.describe(preview)
				info.text="%s → %s    ·    평균 비용 %.2f → %.2f    |    %s"%[n,incoming,DeckAnalysis.summarize(cards).average,DeckAnalysis.summarize(preview).average,Combat.describe(incoming)]
				var chance=preload("res://draw_odds.gd").chances(preview,[],draws)[incoming]
				info.text+="    |    기본 %d장 중 1장 이상 %.1f%%"%[draws,100*chance]
				if options.tips:
					var hint=Combat.Signatures.reward_hint(t.decks,k,j,incoming)
					if hint: info.text+="\n"+hint
		tile.focus_entered.connect(inspect)
		tile.mouse_entered.connect(inspect)
		if swapping:
			var reset=func():
				chart.cards=cards
				summary.text=base
				info.text=idle
			tile.mouse_exited.connect(reset)
			tile.focus_exited.connect(reset)
			tile.disabled=preview.is_empty()
			tile.tooltip_text=effect
			if tile.disabled: tile.text=n+" · 고정"
			tile.pressed.connect(commit.bind(t.exchange.bind(j)))
		else: tile.pressed.connect(inspect)
	if swapping:
		button(row(),"취소",choose_stored.bind(-1))
		return
	var count=cards.size()+stored.size()
	var capacity="%d / %d장"%[count,t.card_limit(k)] if t.card_limit(k)>0 else "%d장"%count
	var pages=maxi(1,ceili(stored.size()/6.0))
	reserve_page=clampi(reserve_page,0,pages-1)
	caption("보관함    ·    장착 포함 "+capacity+("    ·    %d / %d쪽"%[reserve_page+1,pages] if pages>1 else ""),17)
	if stored.is_empty(): caption("보관 중인 카드가 없습니다.",16)
	for i in range(reserve_page*6,mini(stored.size(),reserve_page*6+6)):
		if i%3==0: line=row()
		var n=stored[i]
		button(line,n+"    비용 %s\n"%Combat.cost_text(n)+Combat.describe(n),choose_stored.bind(i))
	var nav=row()
	if pages>1:
		archive_button(nav,"이전 카드",func(): reserve_page-=1,reserve_page==0)
		archive_button(nav,"다음 카드",func(): reserve_page+=1,reserve_page==pages-1)
	button(nav,"결전 준비로" if t.boons.has("preparing") else "항로로",close_management)

func reward_tile(box,index):
	var offer=trip.offers[index]
	var k=offer[0]
	var card=offer[1]
	var kind=Combat.category_of(card)
	var title=owner_name(k)+" · "+kind+"   "+card+"    비용 %s"%Combat.cost_text(card)
	if index<10: title=str((index+1)%10)+"   "+title
	button(box,title+"\n"+Combat.describe(card),select_offer.bind(index))
	var tile=box.get_child(-1)
	if index<10: tile.set_meta("combat_key",KEY_0+(index+1)%10)
	tile.tooltip_text=Status.tip(card)
	tile.custom_minimum_size.y=92
	style_hand_card(tile,k==2)
	for mode in ["normal","hover","focus","pressed","disabled"]:
		tile.get_theme_stylebox(mode).content_margin_left=76
	var badge=preload("res://reward_icon.gd").new()
	badge.category=kind
	badge.custom_minimum_size=Vector2(60,60)
	tile.add_child(badge)
	badge.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	badge.position=Vector2(8,tile.size.y/2-30)

func reward_exchange():
	content.set_meta("reward_exchange",true)
	var t=trip
	var offer=t.offers[t.selected]
	var k=offer[0]
	var card=offer[1]
	caption("%s    ·    %s    비용 %s    |    %s"%[owner_name(k),card,Combat.cost_text(card),Combat.describe(card)],19)
	var limit=t.card_limit(k)
	var capacity="%d / %d장"%[t.decks[k].size()+t.reserve[k].size(),limit] if limit else "보관 제한 없음"
	caption(capacity+"    ·    "+("보관 카드를 한 장 잊어야 합니다." if t.full_deck(k) else "교체할 기존 카드는 보관함으로 이동합니다."),16)
	var comparison=Label.new()
	comparison.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	comparison.modulate=Color("#ffcf65")
	comparison.text="숫자로 기존 카드 비교 · Enter로 교체 진행 · Esc로 취소"
	content.add_child(comparison)
	var line
	for j in range(t.decks[k].size()):
		if j%3==0: line=row()
		var old=t.decks[k][j]
		var preview=t.reward_preview(t.selected,j)
		var cost="교체 불가" if preview.is_empty() else "비용 %s"%Combat.cost_text(old)
		button(line,old+"    ·    "+cost+"\n"+Combat.describe(old),pick_replacement.bind(j),preview.is_empty())
		var tile=line.get_child(-1)
		if j<10: tile.set_meta("combat_key",KEY_0+(j+1)%10)
		tile.tooltip_text=Status.tip(old)
		if preview.is_empty(): continue
		var inspect=func():
			comparison.text="%s → %s    |    비용 %s → %s"%[old,card,Combat.cost_text(old),Combat.cost_text(card)]
			if Combat.cost_text(old)!="X" and Combat.cost_text(card)!="X": comparison.text+=" (%+d)"%preview.delta
			if options.tips:
				var synergy=Combat.Signatures.reward_hint(t.decks,k,j,card)
				if synergy: comparison.text+="\n"+synergy
		tile.mouse_entered.connect(inspect)
		tile.focus_entered.connect(inspect)
	button(row(),"취소",select_offer.bind(-1))

func treasure_view():
	var t=trip
	var header=row()
	var chest=preload("res://treasure_chest.gd").new()
	chest.custom_minimum_size=Vector2(100,80)
	header.add_child(chest)
	var title=Label.new()
	title.text="보물    ·    아래 보상 중 하나를 선택하세요"
	title.add_theme_font_size_override("font_size",23 if not options.large else 26)
	title.size_flags_horizontal=SIZE_EXPAND_FILL
	title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	header.add_child(title)
	if t.found!="":
		var badge=preload("res://gift_badge.gd").new()
		badge.key=t.found
		badge.custom_minimum_size=Vector2(64,64)
		header.add_child(badge)
		var found=Label.new()
		found.text="보관함에 자동 추가\n"+weapon_label(t.found)
		found.modulate=Color("#ffcf65")
		found.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		found.size_flags_horizontal=SIZE_EXPAND_FILL
		header.add_child(found)
	var choices=row()
	for first in [true,false]:
		var result=t.treasure_preview(first)
		var label="30만 베리    ·    선택 후 %d만 베리"%result.gold if first else "전원 체력 12 회복"
		if not first or result.bonus:
			label+="\n체력 증가 합계 +%d"%result.gain
			if result.bonus: label+="    ·    보물지기 약통 포함"
		button(choices,label,visit_choice.bind(first))
	merchandise(choices)
	if t.can_take_aftershock():
		button(row(),"후유증 계약 검토 · 40만 베리 · 정규 전투 3승 후 해제 · 전투 소멸 가능",func(): temporary_pact=true; confirming_pact=true)
	var curse=t.pact_card()
	if t.boons.has("fruit_offer") or curse!="":
		var extra=row()
		if t.boons.has("fruit_offer"): fruit_menu.entry(self,extra)
		if curse!="":
			var note="상점·정화 사건 제거 가능" if Combat.CURSES[curse] else "제거 불가"
			note+=" · 전투 소멸 가능" if Combat.CURSE_EXHAUST[curse] else " · 전투 소멸 불가"
			button(extra,"저주 계약 검토    ·    %s (%s)    /    %s"%[curse,note,PACT_REWARDS[curse]],func(): confirming_pact=true)

func reunion_view():
	var t=trip
	var m=t.links[t.step]
	var story=life.data.stories[m.id]
	var memory=story[2][m.branch]
	var reunion=life.data.reunions[m.id]
	var past=row()
	var keepsake=preload("res://memory_keepsake.gd").new()
	keepsake.memory_id=m.id
	keepsake.custom_minimum_size=Vector2(104,104)
	keepsake.size_flags_vertical=SIZE_SHRINK_CENTER
	past.add_child(keepsake)
	var note=Label.new()
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.size_flags_horizontal=SIZE_EXPAND_FILL
	note.modulate=Color("#ffcf65")
	note.text="유년기    ·    "+story[0]+"\n“"+memory[0]+"”"
	past.add_child(note)
	var toggle=Button.new()
	toggle.text="그날 돌아보기"
	toggle.toggle_mode=true
	toggle.custom_minimum_size=Vector2(180,48)
	toggle.size_flags_vertical=SIZE_SHRINK_CENTER
	past.add_child(toggle)
	caption(story[1],18)
	var flashback=content.get_child(-1)
	flashback.visible=false
	toggle.toggled.connect(func(open):
		flashback.visible=open
		toggle.text="기억 접기" if open else "그날 돌아보기")
	caption("%d장    ·    "%t.chapter+reunion[1],26)
	caption(reunion[2][m.branch][0],20)
	for first in [true,false]:
		var enabled=Voyage.Reunions.allowed(t,first)
		var line=row()
		button(line,Voyage.Reunions.option(t,first),visit_choice.bind(first),not enabled)
		line.get_child(0).custom_minimum_size.y=70
		if not enabled: caption("지불할 베리가 부족합니다." if Voyage.Reunions.Book.entry(life,m,first).benefit.begins_with("20만") else "선장 체력이 5 이상이어야 합니다.",16)

func event_view():
	var t=trip
	var id=t.events.back()
	var event=t.data.adventures[id]
	var banner=preload("res://event_banner.gd").new()
	banner.event_id=id
	content.add_child(banner)
	caption(event[0],26)
	var memory=Voyage.Events.first_meeting(t)
	if memory: caption(memory,16)
	caption(event[1],19)
	var job=Voyage.Events.specialist(t)
	if job>=0:
		var slot=t.roles.find(job)
		var profile=t.boons.get("profiles",{}).get(slot,-1)
		var speaker=row()
		speaker.name="EventSpeaker"
		if profile>=0:
			var portrait=preload("res://inn_portrait.gd").new()
			portrait.profile=profile
			portrait.custom_minimum_size=Vector2(56,56)
			speaker.add_child(portrait)
		var quote=Label.new()
		quote.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		quote.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		quote.modulate=Color("#ffcf65")
		quote.text=owner_name(slot)+"    “"+preload("res://event_dialogue.gd").LINES[job]+"”"
		speaker.add_child(quote)
	for first in [true,false]:
		var forecast=Voyage.Events.outcome(t,first)
		var label=event[2 if first else 3]+"    ·    "+Voyage.Events.effect(t,first)
		if forecast.is_empty():
			label+="\n%d만 베리 부족"%(Voyage.Events.fee(t)-t.gold)
		else:
			label+="\n선택 후 %d만 베리"%forecast.gold
			var gain=0
			for k in t.crew(): gain+=forecast.health[k]-t.health[k]
			if gain or forecast.code in Voyage.Events.HEAL or forecast.code=="aid":
				label+="    ·    체력 증가 합계 +%d"%gain
			if forecast.code=="aid": label+="    ·    "+owner_name(Voyage.Events.aid_target(t))
		var line=row()
		button(line,label,visit_choice.bind(first),forecast.is_empty())
		var option=line.get_child(0)
		option.custom_minimum_size.y=82
		option.set_meta("combat_key",KEY_1 if first else KEY_2)
		option.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		option.icon=preload("res://pixel_assets.gd").texture("icons/Golden Coin" if first else "icons/Scroll")
		option.tooltip_text="숫자 %d로 선택 · Enter로 결정"%(1 if first else 2)

func camp_view():
	var t=trip
	var bell="교대 종" in t.relics
	caption("교대 종    ·    서로 다른 행동 %d회 남음"%(2-t.serviced.size()) if bell else "이번 정비에서 한 가지 행동을 선택하세요.",18)
	var choices=row()
	var forecast=Label.new()
	forecast.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	forecast.custom_minimum_size.y=51
	forecast.modulate=Color("#ffcf65")
	content.add_child(forecast)
	var first=""
	for action in ["휴식","수련","의무실"]:
		var result=t.service_preview(action)
		var effect=""
		match action:
			"휴식":
				effect="전원 체력 %d 회복"%t.rest_amount()
				if not result.is_empty() and result.maximum[0]>t.maximum[0]: effect+=" · 선장 최대 체력 +2"
			"수련":
				effect=t.training_effect()
			"의무실": effect="전원 체력 전부 회복" if 2 in t.roles else "선의 필요"
		if action in t.serviced: effect="정비 완료"
		var column=VBoxContainer.new()
		column.size_flags_horizontal=SIZE_EXPAND_FILL
		choices.add_child(column)
		var icon=preload("res://camp_icon.gd").new()
		icon.action=action
		icon.custom_minimum_size=Vector2(76,76)
		icon.size_flags_horizontal=SIZE_SHRINK_CENTER
		column.add_child(icon)
		button(column,action+"\n"+effect,t.service.bind(action),result.is_empty())
		var tile=column.get_child(-1)
		tile.custom_minimum_size.y=75
		if result.is_empty():
			icon.modulate.a=0.35
			continue
		var parts=[]
		var total=0
		for k in t.crew():
			var gain=result.health[k]-t.health[k]
			if gain>0:
				total+=gain
				parts.append("%s +%d"%[owner_name(k),gain])
		var info=action+"    ·    "+("실제 회복 합계 %d    |    "%total+"    ".join(parts) if total else "체력 변화 없음")
		if first=="": first=info
		var inspect=func(): forecast.text=info
		tile.mouse_entered.connect(inspect)
		tile.focus_entered.connect(inspect)
	forecast.text=first
	if t.serviced.size(): button(row(),"정비 마치기",t.finish_port)

func inn_face(profile):
	var face=preload("res://inn_portrait.gd").new()
	face.profile=profile
	face.custom_minimum_size=Vector2(96,96)
	return face

func recruit_face(profile,weapon):
	var face=inn_face(profile)
	face.weapon=weapon
	return face

func inn_offer(id):
	var t=trip
	var profile=t.candidate_profile(id)
	var person=Voyage.Profiles.DATA[profile]
	var signature=Combat.Signatures.ROWS[profile][0]
	var weapon=person[2]
	if weapon in t.items.gear or weapon in t.items.bag: weapon=""
	var line=row()
	var title=Voyage.JOBS[id]+" "+person[0]+"    ·    "+weapon_label(weapon)
	button(line,title+"\n“"+person[1]+"”\n"+signature+"    "+Combat.describe(signature),t.choose_recruit.bind(id))
	var offer=line.get_child(0)
	offer.alignment=HORIZONTAL_ALIGNMENT_LEFT
	offer.custom_minimum_size.y=106
	for mode in ["normal","hover","pressed","focus"]:
		var frame=StyleBoxFlat.new()
		frame.bg_color=Color.TRANSPARENT if mode=="focus" else Color("#192e44" if mode=="normal" else "#2c4b60")
		frame.set_corner_radius_all(8)
		frame.set_border_width_all(1)
		frame.border_color=Color("#46647c" if mode=="normal" else "#ffce70")
		frame.content_margin_left=120
		frame.content_margin_right=16
		offer.add_theme_stylebox_override(mode,frame)
	var face=recruit_face(profile,weapon)
	offer.add_child(face)
	face.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	face.position=Vector2(9,offer.size.y/2-48)

func inn_deck(id):
	var profile=trip.candidate_profile(id)
	var person=Voyage.Profiles.DATA[profile]
	var header=row()
	var bio=Label.new()
	bio.size_flags_horizontal=SIZE_EXPAND_FILL
	bio.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var weapon=person[2]
	if weapon in trip.items.gear or weapon in trip.items.bag: weapon=""
	header.add_child(recruit_face(profile,weapon))
	bio.text=Voyage.JOBS[id]+" "+person[0]+"    ·    "+weapon_label(weapon)+"\n“"+person[1]+"”"
	bio.text+="\n"+Combat.ROLE_PASSIVES[id]
	header.add_child(bio)
	var cards=trip.candidate_deck(id)
	var detail=Label.new()
	detail.modulate=Color("#ffcf65")
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size.y=48
	content.add_child(detail)
	var counts={}
	for card in cards: counts[card]=counts.get(card,0)+1
	var line
	var signature=Combat.Signatures.ROWS[profile][0]
	for i in range(counts.size()):
		if i%4==0: line=row()
		var card=counts.keys()[i]
		var tile=Button.new()
		tile.size_flags_horizontal=SIZE_EXPAND_FILL
		tile.custom_minimum_size.y=44
		tile.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		tile.text=card+(" ×%d"%counts[card] if counts[card]>1 else "")
		var links=Combat.recruit_links(cards,trip.decks[2],card) if options.tips else ""
		var inspect=func():
			detail.text="%s    ·    비용 %s    ·    %s"%[card,Combat.cost_text(card),Combat.describe(card)]
			if links: detail.text+="\n"+links
		tile.mouse_entered.connect(inspect)
		tile.focus_entered.connect(inspect)
		tile.pressed.connect(inspect)
		if card==signature:
			tile.modulate=Color("#ffcf65")
			inspect.call()
		line.add_child(tile)

func farewell_summary(k:int) -> String:
	var t=trip
	var losses=["장착 %d장"%t.decks[k].size(),"보관 %d장"%t.reserve[k].size()]
	var fruit=t.boons.get("fruits",{}).get(k,"")
	if fruit in fruit_menu.DATA: losses.append(fruit_menu.DATA[fruit][0]+" (재획득 불가)")
	for power in t.boons.get("haki",{}).get(k,[]): losses.append(power)
	if k in t.boons.get("discipline",[]): losses.append("기초 단련")
	if k in t.boons.get("year_guard",[]): losses.append("첫 턴 방어 +3")
	var line=owner_name(k)+" 작별 시 사라짐 · "+" / ".join(losses)
	if t.items.gear[k]!="": line+="\n무기 보관함으로 이동 · "+t.items.gear[k]
	return line

func inn_view():
	var t=trip
	var count=t.crew().size()-1
	caption("선술집    ·    동료   %d / %d" % [count,t.capacity()],26)
	if t.recruit_id<0:
		for id in t.candidates: inn_offer(id)
		button(row(),"떠나기",t.resolve.bind(false))
		return
	var role=Voyage.JOBS[t.recruit_id]
	inn_deck(t.recruit_id)
	if count==t.capacity() and t.farewell<0:
		caption("정원이 가득 찼습니다. 작별할 동료를 고르세요.",18)
		var choices
		for i in range(count):
			if i%2==0: choices=row()
			var k=t.crew()[i+1]
			button(choices,owner_name(k)+"   체력 %d / %d"%[t.health[k],t.maximum[k]],t.replace_member.bind(k))
	else:
		if t.farewell>=0:
			caption(farewell_summary(t.farewell),17)
			var confirm=row()
			button(confirm,"작별 대상 변경",func(): t.farewell=-1)
			button(confirm,role+" 영입 확정",t.sign_on)
		else:
			button(row(),role+" 영입 확정",t.sign_on)
	button(row(),"후보 다시 보기",func(): t.recruit_id=-1; t.farewell=-1)

const Years=preload("res://year_flow.gd")

var practice_results={}

func practice_comparison(challenge:bool,current:Dictionary):
	var previous=practice_results.get(challenge,{})
	if previous.is_empty() or current.is_empty(): return
	var mode="심화" if challenge else "등대"
	caption("직전 %s 모의전 · %s → %s    |    %d → %d턴    |    최고 피해 %d → %d"%[mode,previous.grade,Years.grade(state),previous.turns,current.turns,previous.peak,current.peak],17)
	if previous.cards.size()>0:
		caption("직전 최고 피해 조합    "+" → ".join(previous.cards),16)

func practice_again(challenge:bool):
	if not trip or trip.page!="fight" or trip.port!="재회전": return
	if not state or state.kind!="재회전" or not state.finished(): return
	var result=preload("res://turn_damage.gd").recap(state)
	if not result.is_empty(): result.grade=Years.grade(state)
	practice_results[trip.foe==Years.CHALLENGE]=result
	trip.foe=(Years.CHALLENGE if challenge else Years.DUEL).duplicate()
	state=trip.fight()

func next_return(challenge=false):
	Years.welcome(trip,challenge)
	if trip.page=="fight": state=trip.fight()

func return_view():
	var t=trip
	var index=t.boons.return_index
	var k=t.crew()[index]
	var banner=preload("res://training_shore.gd").new()
	banner.site=3
	content.add_child(banner)
	caption("등대에서 다시 만난 날    ·    %d / %d"%[index+1,t.crew().size()],24)
	var line=row()
	var profile=t.boons.get("profiles",{}).get(k,-1)
	var face
	if profile>=0: face=inn_face(profile)
	else:
		face=preload("res://deck_figure.gd").new()
		face.role=t.roles[k]
	face.custom_minimum_size=Vector2(110,110)
	line.add_child(face)
	var words=Label.new()
	words.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	words.size_flags_horizontal=SIZE_EXPAND_FILL
	words.text=t.boons.year_log[index+1]+"\n“"+preload("res://reunion_line.gd").dialogue(t,k)+"”"
	line.add_child(words)
	if index+1==t.crew().size():
		caption("등대지기의 훈련선과 모의전을 치릅니다. 승패와 관계없이 체력과 자원을 유지하고 4장을 시작합니다.",18)
		var modes=row()
		button(modes,"등대 모의전 시작    ·    체력 %d"%Years.DUEL[1],next_return)
		button(modes,"심화 모의전    ·    체력 %d    ·    %d턴 이내 승리 목표"%[Years.CHALLENGE[1],Years.GOAL],next_return.bind(true))
	else: button(row(),"다음 동료 맞이하기",next_return)

func year_view():
	var t=trip
	var y=t.boons.year
	var done=y.index==t.crew().size()
	var banner=preload("res://training_shore.gd").new()
	banner.site=3 if done else y.site
	content.add_child(banner)
	if done:
		caption("2년 뒤    ·    약속한 등대",24)
		for line in t.boons.year_log.slice(1): caption(line,17)
		button(row(),"17세에 다시 모인다"+("    ·    %d만 베리 회수"%y.income if y.income else ""),Years.reunite.bind(t))
		return
	var k=t.crew()[y.index]
	caption("각자의 2년    ·    %s    %d / %d"%[owner_name(k),y.index+1,t.crew().size()],24)
	if y.index==0: caption(t.boons.year_log.front()+"  2년 뒤 등대에서 만나기로 했다.",17)
	if y.site==0:
		button(row(),"절벽 훈련장    ·    체력과 실전 기술",Years.select_site.bind(t,1))
		button(row(),"해안 사원    ·    방어와 패기",Years.select_site.bind(t,2))
		return
	caption(Years.SITES[y.site]+"    ·    하나를 선택하면 수련을 마칩니다.",17)
	var choices=Years.Training.options(t,k,y.site)
	for i in range(3 if y.paid else 2):
		var actions=row()
		var label=choices[i][1]+"    ·    "+choices[i][2]
		if choices[i][0].begins_with("fruit:"):
			var hint=fruit_menu.awakening_hint(self,k)
			if hint: label+="\n"+hint
		button(actions,label,Years.choose.bind(t,i))
		if choices[i][0].begins_with("skill:"):
			actions.get_child(0).size_flags_stretch_ratio=2.5
			button(actions,"새 기술만 보관 · 기존 덱 유지",Years.choose.bind(t,i,true))
	var tools=row()
	if not y.paid:
		var types={"fruit":"열매 강화","haki":"패기","upgrade":"카드 강화","skill":"직업 기술","guard":"방어","hp":"체력","reserve":"일손 돕기"}
		var kind=types.get(choices[2][0].get_slice(":",0),"수련")
		var balance=t.gold-Years.FEE
		var note="잔액 %d만"%balance if balance>=0 else "%d만 부족"%(-balance)
		button(tools,"추가 후보 공개 · %s · %d만 베리 (%s)"%[kind,Years.FEE,note],Years.invest.bind(t),balance<0)
		tools.get_child(-1).tooltip_text="이 인물은 한 번 결제하면 양쪽 장소에서 추가 후보를 확인할 수 있습니다."
	button(tools,"다른 장소 보기",Years.select_site.bind(t,3-y.site))

func log_view():
	var turns=0
	var bosses=[]
	for win in trip.victories:
		turns+=win[2]
		if win[3]: bosses.append("%d장    %s    ·    %d턴"%[win[0],win[1],win[2]])
	caption("항해 기록    /    기록된 승리 %d회    ·    %d턴"%[trip.victories.size(),turns],25)
	caption("귀환 자금 %d만 베리    ·    공격 성장 +%d    ·    방어 성장 +%d"%[trip.gold,trip.strength,trip.defense],18)
	if bosses.size()<5: caption("이전 버전에서 진행한 전투는 일부 기록이 없습니다.",16)
	for line in bosses: caption(line,18)
	for line in trip.boons.get("year_log",[]): caption(line,16)
	var roles=[]
	for k in trip.crew(): roles.append(owner_name(k))
	caption("마지막 해적단    "+" · ".join(roles),18)
	caption("결말 조건    "+Epilogues.STORIES[trip.boons.epilogue][2],18)
	browse_button(row(),"노년의 항해록으로",-2)

func journey():
	var t = trip
	if t.page!="ending":
		var header=preload("res://voyage_header.gd").new()
		content.add_child(header)
		header.setup(self)
	match t.page:
		"briefing": briefing_view()
		"ending":
			content.add_child(preload("res://old_harbor.gd").new())
			var id=t.boons.get("epilogue",Epilogues.select(t))
			var story=Epilogues.STORIES[id]
			caption("노년의 항해록    /    %02d   %s"%[id+1,story[0]],26)
			caption(story[1],18)
			if endings and endings.highest: caption("%s 완료    ·    승천 %d까지 개방"%[level_name(life.ascension),endings.highest],16)
			if endings and endings.warning!="": caption(endings.warning,16)
			if ledger and ledger.warning!="": caption(ledger.warning,16)
			for memory in Voyage.Reunions.Book.summary(life,t.journal):
				caption(memory,18)
			for line in Voyage.Stories.endings(t.boons.get("conversations",{})): caption(line,17)
			for line in Voyage.Events.memories(t.boons.get("event_choices",{})): caption(line,17)
			caption("첫 결투    "+t.history.front()+"     /     마지막 결투    "+t.history.back(),18)
			var controls=row()
			button(controls,"새 인생",restart)
			browse_button(controls,"항해 기록",-3)
			if ledger: browse_button(controls,"결산",-6)
			if endings: browse_button(controls,"결말 도감",-1)
			if t.boons.has("trial_result"):
				var result=t.boons.trial_result
				caption("%s    ·    %s    ·    %d턴"%[Trials.BOSSES[result[0]][0],"승리" if result[1] else "도전 종료",result[2]],17)
			else: browse_button(controls,"숨겨진 결전",-4)
		"growth":
			if t.boons.has("return_index"):
				return_view()
				return
			if t.boons.has("year"):
				year_view()
				return
			caption("격동의 바다    ·    2년 수련을 앞두고 해적단의 훈련 방향을 고르세요." if t.chapter==3 else "새로운 바다로",30)
			button(row(),"공격 훈련    공격 +1",Years.begin.bind(t,true) if t.chapter==3 else t.advance.bind(true))
			button(row(),"방어 훈련    선장 방어 +2",Years.begin.bind(t,false) if t.chapter==3 else t.advance.bind(false))
		"map":
			var hints=preload("res://forecast.gd").lines(t)
			var pending=preload("res://forecast.gd").pending(t.boons)
			if pending!="": hints.append(pending)
			if t.boons.has("aftershock"): hints.append("후유증 해제까지 정규 전투 %d승"%t.boons.aftershock)
			if t.port=="사건" and t.found!="": hints.append("무기 발견    "+weapon_label(t.found)+"    ·    보관함에 추가")
			if t.step==t.boons.get("danger_step",-1): hints.append("위험 사건 진입 시 선장 체력 −5 (최소 1)")
			if t.boons.has("preview"):
				var goods=t.boons.preview.filter(func(key): return key not in t.relics)+t.boons.wares.filter(func(card): return card not in t.decks[2] and card not in t.reserve[2])
				hints.append("첫 상점  ·  "+" / ".join(goods))
			if not hints.is_empty(): caption("\n".join(hints),15)
			var chart = preload("res://route_map.gd").new()
			chart.name="RouteMap"
			content.add_child(chart)
			chart.setup(t.road,t.step,t)
			chart.selected.connect(func(node): commit(arrive.bind(node)))
			var tools=row()
			button(tools,"덱 관리     ·     공격 +%d     선장 방어 +%d" % [t.strength,t.defense],inventory.bind(0))
			archive_button(tools,"해적단",toggle_crew)
			button(tools,"무기    ·    보관 %d개" % t.items.bag.size(),select_holder.bind(0))
			button(tools,"유물    ·    %d개" % t.relic_count(),func(): t.page="relics")
			archive_button(tools,"열매 수첩",func(): fruit_journal=true)
			archive_button(tools,"설정  Esc",toggle_settings)
		"relics":
			relic_view()
		"armory":
			armory_view()
		"inventory":
			deck_management()
		"reward":
			caption("카드 한 장 교체",28)
			if t.selected<0:
				var summary=preload("res://turn_damage.gd").chapter_summary(t)
				if summary:
					caption(summary,16)
					var peak=t.boons.get("peak_combos",{}).get(t.chapter)
					if peak and options.tips:
						var line=content.get_child(-1)
						line.mouse_filter=Control.MOUSE_FILTER_PASS
						line.tooltip_text="최고 피해 · %s %d턴\n%s"%[peak.foe,peak.turn," → ".join(peak.cards)]
			var loot=[]
			if t.history.back()==t.elite_mark(): loot.append("첫 강적 격파 · 공격 +1")
			if not t.boons.get("loot",[]).is_empty(): loot.append("유물 획득    "+" · ".join(t.boons.loot))
			if not loot.is_empty(): caption("    /    ".join(loot),17)
			if t.selected<0:
				if t.found!="": caption("무기 발견    "+weapon_label(t.found)+"    ·    보관함에 추가",18)
				caption("숫자로 보상 선택 · Enter로 교체할 카드 확인",16)
				var count=t.offers.size()
				var rows=ceili(float(count)/(3 if count>6 else 2))
				var next=0
				for remaining in range(rows,0,-1):
					var offer_row=row()
					var width=ceili(float(count-next)/remaining)
					for i in range(width):
						reward_tile(offer_row,next)
						next+=1
				var footer=row()
				var gain=0
				for k in t.crew(): gain+=mini(5,t.maximum[k]-t.health[k])
				button(footer,"건너뛰기    전원 체력 5 회복    ·    실제 합계 +%d"%gain,t.resolve.bind(false))
				var skip=footer.get_child(-1)
				skip.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
				skip.icon=preload("res://pixel_assets.gd").texture("icons/Heart")
				if t.boons.has("fruit_offer"): fruit_menu.entry(self,footer)
			else:
				reward_exchange()
		"visit":
			var options = []
			var cost = 0
			if t.port=="보물":
				treasure_view()
				return
			if not t.at_inn(): caption(t.port,28)
			if t.at_inn():
				inn_view()
				return
			if t.found!="": caption("무기 발견    "+weapon_label(t.found)+"    ·    보관함에 추가",18)
			match t.port:
				"정비":

					camp_view()
					var listener=t.story_owner()
					if listener>=0:
						var eligible=t.listeners()
						if eligible.size()>1:
							var names=row()
							for k in eligible:
								button(names,t.crew_name(k),t.select_listener.bind(k),listener==k)
						var scene=Voyage.Stories.personal(t.boons.profiles[listener])
						caption(t.crew_name(listener)+"    ·    "+scene[0]+"    /    한 명과 대화 가능 · 정비 행동 소모 없음",18)
						caption(scene[1],17)
						var answers=row()
						for first in [true,false]:
							var result=Voyage.Stories.preview(t,listener,first)
							var label=scene[2 if first else 3]
							if result.gold!=t.gold:
								label+="\n대화 후 %d만 베리"%result.gold
							elif result.strength==t.strength and result.defense==t.defense:
								var gain=0
								for k in t.crew(): gain+=result.health[k]-t.health[k]
								label+="\n실제 체력 증가 합계 +%d"%gain
							button(answers,label,t.listen.bind(listener,first))
					return
				"수련": options=["공격 +1","선장 방어 +1"]
				"상점":
					cost=Voyage.Market.price(t,30,"training")
					options=["%d만 베리   공격 +1"%cost,"떠나기"]
				"사건":
					event_view()
					return
				"인연":
					reunion_view()
					return
			var actions=row()
			button(actions,options[0],visit_choice.bind(true),t.gold<cost or (t.port=="상점" and t.shop_locked()))
			button(actions if t.port=="상점" else row(),options[1],visit_choice.bind(false))
			if t.port=="수련":
				var studies=row()
				fruit_menu.entry(self,studies)
				button(studies,"카드 한 장 강화",func(): training_page=0; training_card=true,t.upgrade_options().is_empty())
				if t.chapter>=3:
					var students=t.crew().filter(func(k): return not t.haki_options(k).is_empty())
					button(studies,"패기 수련",choose_student.bind(students.front() if not students.is_empty() else -1),students.is_empty())
			if t.port=="상점": merchandise(actions)
