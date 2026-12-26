extends RefCounted

const Turn=preload("res://turn_odds.gd")
const Draw=preload("res://draw_odds.gd")
var reroll=false
var owner=-1
var combined=false

static func project(c,rolling:bool):
	if rolling: return c
	var forecast=c.forecast_copy()
	forecast.resolve_enemy()
	return forecast

static func hand(c,k:int,rolling:bool) -> Dictionary:
	if not Turn.odds(c,rolling).has(k): return {}
	var pile=c.piles[k].duplicate()
	var discard=c.discard[k].duplicate()
	var guaranteed=c.held[k].duplicate()
	# A reroll returns the borrowed card on top of the lender's deck.
	for i in range(c.hands[c.actor].size()):
		var card=c.hands[c.actor][i]
		if not rolling and i in c.retained:
			if k==c.actor: guaranteed.append(card)
		elif c.source_deck(c.actor,i)==k:
			if rolling: guaranteed.append(card)
			else: discard.append(card)
	var total=Turn.draws(c,k,rolling)
	var chances=Draw.chances(pile,discard,maxi(0,total-guaranteed.size()))
	for card in guaranteed.slice(0,total): chances[card]=1.0
	return chances

static func refill(c,k:int,rolling:bool) -> Dictionary:
	if not Turn.odds(c,rolling).has(k) or Turn.echo_finishes(c,k): return {}
	var requested=int(c.talent==78) if rolling else 2-c.hands[2].size()
	var amount=mini(requested,10-c.hands[2].size()-Turn.draws(c,k,rolling))
	if amount<=0: return {}
	return Draw.chances(c.piles[2],c.discard[2],amount)

static func mixed(c,rolling:bool,shared=false) -> Dictionary:
	var weights=Turn.odds(c,rolling)
	var result={}
	for k in weights:
		if Turn.echo_finishes(c,k): continue
		var chances=refill(c,k,rolling) if shared else hand(c,k,rolling)
		for card in chances:
			if chances[card]<=0: continue
			result[card]=result.get(card,0.0)+weights[k]*chances[card]
	return result

func mode(value):
	combined=false
	reroll=value
	owner=-1

func show(ui):
	var c=project(ui.state,reroll)
	var chances=Turn.odds(c,reroll)
	ui.caption("행동 주사위   ·   %d턴"%c.turn,26)
	var tabs=ui.row()
	ui.archive_button(tabs,"다음 턴",mode.bind(false),not reroll)
	ui.archive_button(tabs,"지금 재굴림",mode.bind(true),reroll)
	if reroll:
		ui.caption("현재 생존 인원과 손패를 기준으로 계산합니다.",16)
	else:
		var lost=PackedStringArray()
		for k in ui.state.living():
			if c.hp[k]<=0: lost.append(ui.owner_name(k))
		var note="지금 턴을 끝냈을 때 적 행동과 상태 효과를 반영합니다."
		if not lost.is_empty(): note+="    ·    전투 불능 예상   "+", ".join(lost)
		ui.caption(note,16)
	if chances.is_empty():
		ui.caption(Turn.reason(c) if reroll else ("선장 쓰러짐 예상 · 다음 턴 없음" if c.hp[0]<=0 else "적 격파 예상 · 다음 턴 없음"),20)
	else:
		if not chances.has(owner): owner=chances.keys()[0]
		var timing="지금 재굴림 · 현재 행동자 제외" if reroll else "다음 턴 예상 · 적 행동 이후"
		ui.caption(timing+"    /    턴 종료 시 최종 행동자만 대기 0턴으로 초기화됩니다.",16)
		ui.archive_button(tabs,"전원 합산",func(): combined=true,combined)
		var actors=ui.row()
		for k in chances:
			var label="%s  %.1f%%\n대기 %d턴 · 가중치 %s"%[ui.owner_name(k),100.0*chances[k],Turn.waited(c,k,reroll),str(Turn.weight(c,k,reroll))]
			ui.archive_button(actors,label,select.bind(k),not combined and owner==k)
		if combined:
			ui.caption("행동자 추첨까지 반영한 개인 카드별 획득 확률",20)
			var lethal=0.0
			for k in chances:
				if Turn.echo_finishes(c,k): lethal+=chances[k]
			if lethal>0: ui.caption("교대 시 잔향으로 적 격파 · 추가 뽑기 없음 %.1f%%"%(100*lethal),17)
		else: ui.caption("%s 행동 시 개인 손패 %d장    ·    카드별 한 장 이상 받을 확률"%[ui.owner_name(owner),Turn.draws(c,owner,reroll)],20)
		ui.caption("더미의 순서를 모른다고 가정한 추정치입니다. 보존 카드를 포함하며 더미가 비면 버린 카드를 섞습니다.",16)
		var cards=mixed(c,reroll) if combined else hand(c,owner,reroll)
		var names=cards.keys()
		if combined: names.sort_custom(func(a,b): return a<b if cards[a]==cards[b] else cards[a]>cards[b])
		else: names.sort()
		var line=[]
		for key in names:
			if cards[key]<=0: continue
			line.append("%s  %.1f%%"%[key,100.0*cards[key]])
			if line.size()==3:
				ui.caption("      ·      ".join(line),18)
				line.clear()
		if line.size()>0: ui.caption("      ·      ".join(line),18)
		ui.caption("유지되는 공용 손패    "+ui.pile_summary(c.hands[2]),17)
		var additions=mixed(c,reroll,true) if combined else refill(c,owner,reroll)
		var shared=PackedStringArray()
		for card in additions:
			if additions[card]>0: shared.append("%s %.1f%%"%[card,100.0*additions[card]])
		if shared: ui.caption("공용 보충 확률    "+" · ".join(shared),17)
		if not combined and Turn.echo_finishes(c,owner): ui.caption("교대 시 잔향으로 적 격파 · 추가 뽑기 없음",17)
	ui.archive_button(ui.row(),"전투로 돌아가기",func(): ui.odds_panel=null)

func select(k):
	combined=false
	owner=k
