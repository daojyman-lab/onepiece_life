extends RefCounted
const Odds=preload("res://draw_odds.gd")
var actor=0
var selected=[]
var enemy_armor=0
var defensive=false

func change_actor(k):
	actor=k
	selected.clear()

func pick(k,i):
	var slot=[k,i]
	if slot in selected:
		selected.erase(slot)
		return
	if selected.size()==3: selected.pop_front()
	selected.append(slot)

func relay_note(names):
	var notes=[]
	var specs=preload("res://signatures.gd").specs
	for i in range(names.size()):
		if names[i] not in specs: continue
		var rule=specs[names[i]][5]
		if rule not in ["after_shared","after_personal"]: continue
		var matches=i>0 and (selected[i-1][0]==2)==(rule=="after_shared")
		notes.append("%d번 %s"%[i+1,"충족" if matches else "미충족"])
	return "선택 순서대로 사용 시 교대 조건    "+" · ".join(notes)+"    (비용 제외)" if notes else ""

func sample(names:Array,owners:Array) -> Dictionary:
	var c=preload("res://combat.gd").new(null,[],[],[],true)
	c.set_meta("forecast",true)
	c.actor=1 if actor!=0 or owners.any(func(k): return k not in [0,2]) else 0
	c.target=c.actor
	c.turn=1
	c.enemy=10000
	c.enemy_max=c.enemy
	c.armor=enemy_armor
	c.piles=[[],[],[]]
	var result={"played":0,"damage":0,"energy":3,"triggers":[],"reason":""}
	for i in range(names.size()):
		c.hands[2 if owners[i]==2 else c.actor].append(names[i])
	for k in [c.actor,2]:
		var filler="엄호" if k==2 else "베기"
		while c.hands[k].size()<(2 if k==2 else 4): c.hands[k].append(filler)
		for j in range(8): c.piles[k].append(filler)
	for i in range(names.size()):
		var owner=2 if owners[i]==2 else c.actor
		var card=names[i]
		if card in ["작전 지시","정리","납도","기압 읽기"]:
			result.reason="대상 선택 필요"
			break
		var slot=c.hands[owner].find(card)
		if not c.can_play_at(owner,slot):
			result.reason="에너지 부족" if slot>=0 and c.price(owner,slot)>c.energy else "사용 조건 미충족"
			break
		if card in c.Signatures.specs and c.Signatures.specs[card][5]!="always" and c.Signatures.active(c,card,c.price(owner,slot)):
			result.triggers.append(i+1)
		c.play(owner,slot)
		result.played+=1
	result.damage=10000-c.enemy
	result.energy=c.energy
	result.guard=c.block[c.actor]
	result.armor=c.armor
	return result

func best_order(names:Array,owners:Array) -> Array:
	if names.size()!=owners.size() or names.size() not in [2,3] or owners.count(2)>2: return []
	var orders=[[0,1],[1,0]] if names.size()==2 else [[0,1,2],[0,2,1],[1,0,2],[1,2,0],[2,0,1],[2,1,0]]
	var best=[]
	var score=[]
	for order in orders:
		var run=sample(order.map(func(i): return names[i]),order.map(func(i): return owners[i]))
		if run.played!=names.size(): continue
		var rank=[run.damage,run.energy,run.triggers.size()]
		if defensive: rank.push_front(run.guard)
		if best.is_empty() or rank>score:
			best=order
			score=rank
	return best

func apply_order(order:Array):
	selected=order.map(func(i): return selected[i])

func show(ui):
	var decks=ui.trip.decks
	ui.caption("첫 손패 조합 확률",24)
	ui.caption("선택한 인물이 첫 행동자일 때 개인 4장과 공용 2장을 기준으로 계산합니다. 추가 드로우와 시작 효과는 제외합니다. 같은 이름을 두 번 고르면 두 장이 필요합니다.",16)
	var tabs=ui.row()
	for k in ui.trip.crew():
		ui.archive_button(tabs,ui.owner_name(k),change_actor.bind(k),actor==k)
	var names=[]
	for slot in selected: names.append(decks[slot[0]][slot[1]])
	if selected.size()==3:
		var chance=Odds.trio(decks[actor],decks[2],selected)
		ui.caption("%s    ·    동시에 뽑을 확률 %.2f%%"%[" + ".join(names),100*chance],20)
		if selected.all(func(slot): return slot[0]==2):
			ui.caption("공용 첫 손패는 2장이라 세 장을 함께 뽑을 수 없습니다.",16)
	elif selected.size()==2:
		var a=selected[0][0]
		var b=selected[1][0]
		var p=Odds.pair(decks[a],2 if a==2 else 4,names[0],decks[b],2 if b==2 else 4,names[1],a==b)
		ui.caption("%s + %s    ·    동시에 뽑을 확률 %.2f%%"%[names[0],names[1],100*p],22)
	else:
		ui.caption("카드 두 장 또는 세 장을 선택하세요." if names.is_empty() else names[0]+"    ·    한 장 더 선택하세요.",20)
	if names.size()>1 and (names.size()==2 or not selected.all(func(slot): return slot[0]==2)):
		var controls=ui.row()
		ui.archive_button(controls,"피해 우선",func(): defensive=false,not defensive)
		ui.archive_button(controls,"자신 방어 우선",func(): defensive=true,defensive)
		for amount in [0,5,10]:
			ui.archive_button(controls,"적 방어 %d"%amount,func(): enemy_armor=amount,enemy_armor==amount)
		var owners=selected.map(func(slot): return slot[0])
		var run=sample(names,owners)
		var label="연습 피해 %d    ·    자신 방어 %d    ·    남은 에너지 %d"%[run.damage,run.guard,run.energy]
		if enemy_armor: label+="    ·    적 방어 %d 남음"%run.armor
		for n in run.triggers: label+="    ·    %d번 연계"%n
		if run.reason: label+="    ·    %d번 중단 (%s)"%[run.played+1,run.reason]
		ui.caption(label,18)
		var order=best_order(names,owners)
		if order.is_empty():
			ui.caption("이 연습에서는 끝까지 실행할 순서를 찾지 못했습니다. 대상 선택이 필요한 카드는 직접 전투에서 확인하세요.",16)
		elif order!=range(names.size()):
			var alt=sample(order.map(func(i): return names[i]),order.map(func(i): return owners[i]))
			var sequence=" → ".join(order.map(func(i): return names[i]))
			var offer="순서 적용    %s    ·    피해 %d    ·    방어 %d    ·    에너지 %d 남음"%[sequence,alt.damage,alt.guard,alt.energy]
			var actions=ui.row()
			ui.archive_button(actions,offer,apply_order.bind(order))
			actions.get_child(-1).tooltip_text="전부 사용 가능한 순서에서 피해, 남은 에너지, 연계 횟수를 비교합니다. 방어 우선이면 자신의 방어를 먼저 비교합니다."
		ui.caption("기본 에너지 3 · 자신 대상 · 나머지 손패와 뽑기는 베기와 엄호로 가정 · 장비와 성장 효과 제외",15)
	if names.size()>1 and not selected.all(func(slot): return slot[0]==2):
		var note=relay_note(names)
		if note: ui.caption(note,16)
	for k in [actor,2]:
		ui.caption(ui.owner_name(k),18)
		var row
		for i in range(decks[k].size()):
			if i%5==0: row=ui.row()
			var index=selected.find([k,i])
			var card=decks[k][i]
			ui.archive_button(row,("%d · "%(index+1) if index>=0 else "")+card,pick.bind(k,i))
			row.get_child(-1).tooltip_text=ui.Combat.describe(card)
	var nav=ui.row()
	ui.archive_button(nav,"선택 초기화",func(): selected.clear(),selected.is_empty())
	ui.archive_button(nav,"덱 관리로",func(): ui.pair_panel=null)
