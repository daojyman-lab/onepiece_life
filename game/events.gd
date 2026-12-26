extends RefCounted

const Armory=preload("res://armory.gd")
const CREW_START=62
const CREW=preload("res://events_crew.gd").ROWS
const LESSON_START=69
const ENCORE_START=76
const EXTRA=preload("res://events_trade.gd").ROWS+preload("res://events_storm.gd").ROWS+preload("res://events_rescue.gd").ROWS+preload("res://events_shrine.gd").ROWS+CREW+preload("res://events_lessons.gd").ROWS+preload("res://events_encore.gd").ROWS
const LESSONS={"smoke":"연막","water":"물통","breach":"빈틈 만들기","orders":"작전 지시","bandage":"붕대","ration":"비상식량","toss":"투척"}
const LABEL={
	"smoke":"공용 보관함 · 연막","water":"공용 보관함 · 물통","breach":"공용 보관함 · 빈틈 만들기",
	"orders":"공용 보관함 · 작전 지시","bandage":"공용 보관함 · 붕대","ration":"공용 보관함 · 비상식량","toss":"공용 보관함 · 투척",
	"purify":"선장 저주 해제",
	"supply":"전원 체력 +8 · 다음 전투 개인 +1장",
	"invest":"다음 장 시작 시 30만 베리 회수","payout":"즉시 20만 베리 회수",
	"salvage":"미보유 무기 1개 발견 · 5만 베리 획득",
	"shelter":"전원 체력 +8 · 다음 일반전 전원 방어 +3",
	"drill":"다음 전투 재굴림 +1 · 개인 +1장",
	"chart":"이번 장 다음 사건 2개 정찰 · 다음 전투 개인 +1장",
	"feast":"전원 최대 체력과 현재 체력 +1",
	"aid":"현재 체력 최저 아군 20 회복 · 5만 베리 획득",
	"weapon":"미보유 무기 1개 발견",
	"heal":"전원 체력 +16","heal_small":"전원 체력 +6","cash":"10만 베리 획득",
	"guard":"다음 일반전 전원 방어 +6","guard_small":"다음 일반전 전원 방어 +3",
	"draw":"다음 전투 개인 +1장","draw2":"다음 전투 개인 +2장",
	"max":"선장 최대 체력과 현재 체력 +2","coupon":"이번 해역 공용 카드 30% 할인권",
	"reroll":"다음 전투 재굴림 +1"
}

static func removable(t) -> String:
	for card in t.decks[0]:
		if t.Combat.CURSES.get(card,false): return card
	return ""

static func reward(t,first:bool):
	var code=t.data.adventures[t.events.back()][4 if first else 5]
	if code in LESSONS and (LESSONS[code] in t.decks[2] or LESSONS[code] in t.reserve[2]): return "draw2"
	if code=="purify" and removable(t)=="": return "heal"
	if code=="invest" and t.chapter>=5: return "payout"
	if code in ["weapon","salvage"]:
		# Check availability without drawing or changing the next random choice.
		if Armory.valid(t.items):
			for name in Armory.WEAPONS:
				if name not in t.items.gear and name not in t.items.bag: return code
		return "draw2"
	if code not in ["coupon","chart"]: return code
	var at=t.step
	while at<t.road.size() and "사건" not in t.road[at]: at+=1
	if code=="chart": return code if t.road.slice(at+1).any(func(nodes): return "사건" in nodes) else "draw2"
	if t.boons.has("coupon") or not t.road.slice(at+1).any(func(nodes): return "상점" in nodes):
		return "draw2"
	return code

static func specialist(t):
	var role=t.events.back()-CREW_START
	return role if role in range(CREW.size()) and role in t.roles else -1

static func route_pool(t) -> Array:
	var visited=t.boons.get("visited_events",[])
	var pool=range(ENCORE_START).filter(func(id): return id not in visited)
	pool.shuffle()
	# Half the time, move an unseen matching apprenticeship near the front.
	# Leave one opening for a returning performer without displacing it.
	if pool.size()>2 and randf()<0.5:
		for index in range(pool.size()):
			var id=pool[index]
			if id>=CREW_START and id<LESSON_START and id-CREW_START in t.roles:
				pool.remove_at(index)
				pool.insert(pool.size()-randi_range(0,1),id)
				break
	var pending=[]
	for id in range(ENCORE_START,t.data.adventures.size()):
		if id not in visited and LESSON_START+id-ENCORE_START in visited: pending.append(id)
	if pending:
		# The next two event stops are read from the back of the array.
		pool.insert(maxi(0,pool.size()-randi_range(0,1)),pending.pick_random())
	return pool

static func first_meeting(t) -> String:
	var id=t.events.back()-ENCORE_START
	if id<0 or id>=preload("res://events_lessons.gd").ROWS.size(): return ""
	var choice=t.boons.get("event_choices",{}).get(LESSON_START+id)
	if choice not in [1,2]: return ""
	var row=preload("res://events_lessons.gd").ROWS[id]
	return "첫 만남 · "+row[0]+"    /    "+row[choice+1]

static func memory_pairs(choices) -> Dictionary:
	var pairs={}
	if not choices is Dictionary: return pairs
	for i in range(ENCORE_START-LESSON_START):
		var first=choices.get(LESSON_START+i)
		var second=choices.get(ENCORE_START+i)
		if first is int and second is int and first in [1,2] and second in [1,2]:
			pairs[i]=(first-1)*2+second-1
	return pairs

static func memories(choices) -> Array:
	var lines=[]
	var rows=preload("res://encore_memories.gd").ROWS
	var pairs=memory_pairs(choices)
	for i in pairs: lines.append(rows[i][pairs[i]])
	return lines

static func collection(entries:Array) -> Dictionary:
	var found={}
	for entry in entries:
		if not entry is Dictionary or not entry.get("win") is bool: continue
		var pairs=memory_pairs(entry.get("event_choices",{}))
		for id in pairs:
			if not found.has(id): found[id]={}
			if entry.win: found[id][pairs[id]]=true
	return found

static func returning_student(t) -> bool:
	var id=t.events.back()
	if id<ENCORE_START: return false
	return (t.boons.get("event_choices",{}).get(LESSON_START+id-ENCORE_START,0) & 1)!=0

static func fee(t):
	return 5 if specialist(t)>=0 or returning_student(t) else 10

static func effect(t,first:bool) -> String:
	var code=reward(t,first)
	var job=specialist(t)
	var help=(t.JOBS[job]+" 도움 · ") if first and job>=0 else ""
	if first and returning_student(t): help="수강생 할인 · "
	return help+("%d만 베리 지불 · "%fee(t) if first else "")+detail_text(t,code)

static func detail_text(t,code):
	if code in LESSONS: return LABEL[code]+" · "+t.Combat.describe(LESSONS[code])
	return LABEL[code]+(" · "+removable(t) if code=="purify" else "")

const INCOME={"payout":20,"salvage":5,"aid":5,"cash":10}
const HEAL={"supply":8,"shelter":8,"heal":16,"heal_small":6}

static func aid_target(t):
	var target=0
	for k in t.crew():
		if t.health[k]<t.health[target]: target=k
	return target

static func outcome(t,first:bool) -> Dictionary:
	if first and t.gold<fee(t): return {}
	var code=reward(t,first)
	var hp=t.health.duplicate()
	if code in HEAL:
		for k in t.crew(): hp[k]=mini(t.maximum[k],hp[k]+HEAL[code])
	elif code=="aid":
		var k=aid_target(t)
		hp[k]=mini(t.maximum[k],hp[k]+20)
	elif code=="feast":
		for k in t.crew(): hp[k]+=1
	elif code=="max" or (code in ["weapon","salvage"] and t.life.talent==70 and not t.boons.has("weapon_growth")):
		hp[0]+=2
	return {"gold":t.gold+INCOME.get(code,0)-(fee(t) if first else 0),"health":hp,"code":code}

static func preview(t) -> String:
	return "%s   %s / %s"%[t.data.adventures[t.events.back()][0],effect(t,true),effect(t,false)]

static func resolve(t,first:bool) -> bool:
	if t.events.is_empty() or (first and t.gold<fee(t)): return false
	var id=t.events.back()
	var code=reward(t,first)
	var detail=detail_text(t,code)
	if code in ["weapon","salvage"]:
		var weapon=Armory.discover(t.items)
		if weapon.is_empty(): return false
		t.found=weapon
		t.on_weapon()
		detail="무기 발견 · "+weapon+(" · 5만 베리 획득" if code=="salvage" else "")
	t.gold+=INCOME.get(code,0)-(fee(t) if first else 0)
	if t.boons.has("scout"):
		t.boons.scout-=1
		if t.boons.scout<=0: t.boons.erase("scout")
	if code in LESSONS:
		t.reserve[2].append(LESSONS[code])
		if t.boons.has("wares"): t.boons.wares.erase(LESSONS[code])
	match code:
		"purify": t.decks[0].erase(removable(t))
		"invest": t.boons.investment=t.boons.get("investment",0)+30
		"supply","chart","drill":
			t.boons.draw=t.boons.get("draw",0)+1
			if code=="supply": t.heal(HEAL[code])
			if code=="chart": t.boons.scout=2
			if code=="drill": t.boons.reroll=t.boons.get("reroll",0)+1
		"shelter":
			t.heal(HEAL[code])
			t.boons.guard=t.boons.get("guard",0)+1
		"feast":
			for k in t.crew():
				t.maximum[k]+=1
				t.health[k]+=1
		"aid":
			var target=aid_target(t)
			t.health[target]=mini(t.maximum[target],t.health[target]+20)
		"heal","heal_small": t.heal(HEAL[code])
		"max":
			t.maximum[0]+=2
			t.health[0]+=2
		"coupon": t.boons.coupon=1
		"guard","guard_small": t.boons.guard=t.boons.get("guard",0)+(2 if code=="guard" else 1)
		"draw","draw2": t.boons.draw=t.boons.get("draw",0)+(2 if code=="draw2" else 1)
		"reroll": t.boons.reroll=t.boons.get("reroll",0)+1
	if not t.boons.has("visited_events"): t.boons.visited_events=[]
	t.boons.visited_events.append(id)
	if not t.boons.has("event_choices"): t.boons.event_choices={}
	t.boons.event_choices[id]=t.boons.event_choices.get(id,0) | (1 if first else 2)
	if first and specialist(t)>=0: detail+=" · "+t.JOBS[specialist(t)]+" 도움으로 5만 베리 절약"
	if first and returning_student(t): detail+=" · 수강생 할인 5만 베리"
	t.history.append(t.data.adventures[id][0]+" · "+detail)
	return true
