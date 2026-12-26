extends RefCounted
const Book=preload("res://memory_book.gd")

# Only offer rewards with a live implementation. Remaining encounters use
# the prototype reward, and show that exact reward before selection.
const BONUSES = {
	"다음 미확인 사건 2곳을 공개한다.":"scout",
	"이번 해역 남은 강적의 구성을 공개한다.":"elite_map",
	"다음 정비에서 수련 대신 수레를 수리하면 공용 공동 방어 +1.":"repair",
	"이번 해역 상점 한 곳의 카드 1장 가격 −30%.":"coupon",
	"요리사 영입 기회.":"cook",
	"20만 베리 지불. 출전 전원 체력 6 회복.":"paid_rest",
	"공용 물통 강화 기회. 사용 후 개인 1장 뽑기.":"water",
	"공용 연막 습득 기회.":"smoke",
	"선장 호위 강화. 방어 +3.":"escort",
	"아군 한 명의 병약 제거. 병약이 없으면 체력 6 회복.":"cure",
	"선의 영입 기회.":"doctor",
	"선의 단이 영입 기회.":"doctor",
	"선장 흘리기 강화. 반격 3 → 6.":"parry",
	"공용 붕대 강화. 회복 +3.":"bandage",
	"이번 해역 미확인 사건 2곳 공개.":"scout",
	"선장 체력 4 지불. 항해사 영입 기회.":"paid_nav",
	"이번 해역 다음 강적의 행동 덱 공개.":"elite_plan",
	"다음 전투에서 행동자가 바뀔 때마다 그 인물 방어 +3.":"switch_guard",
	"선택 결투 승리 시 선장 속공 사용 후 방어 +3.":"duel",
	"공용 작전 지시 강화. 버린 뒤 개인 2장 뽑기.":"order",
	"다음 전투 재굴림 +1.":"reroll",
	"다음 보상에서 공용 카드 후보 1개 추가. 최대 6개.":"more",
	"다음 전투 첫 피격 대상에게 피격 직전 보호막 6.":"first_guard",
	"무기 획득 기회. 귀향검 · 장착자 첫 검술 타격 피해 +3, 매 턴 적용.":"sword",
	"선장 쌍격 습득 기회.":"double",
	"검사 영입 기회.":"fencer",
	"공용 물통 습득 기회.":"bottle",
	"항해사 영입 기회.":"navigator",

	"공용 엄호 강화. 방어 +2.":"cover",
	"공용 엄호의 방어 +2.":"cover",
	"다음 전투 첫 턴 개인 1장 추가 드로우.":"draw",
	"모의전 승리 시 개인 공격 카드 하나 강화.":"training",
	"다음 일반전에서 적 전체 약화 1턴.":"weak",
	"다음 일반전 첫 턴 적 전체 약화 1턴.":"weak",
	"다음 일반전 첫 턴 에너지 +1.":"energy",
	"다음 일반전 적 전체 젖음 2턴.":"wet",
	"다음 일반전 시작 시 전원 보호막 3.":"guard",
	"보스전 시작 시 공용 1장 추가 드로우.":"shared",
	"보스전 시작 시 적 전체 취약 1턴.":"vulnerable",
	"보스전 시작 시 아군 전원 보호막 5.":"shield",
	"보스전 시작 시 출전 동료 한 명당 선장 방어 +3.":"crew",
	"보스전 첫 회복량 +8.":"heal_bonus"
}
const INSTANT = {
	"선장 체력 5 회복.":["captain",5],"선장 체력 8 회복.":["captain",8],"선장 체력 12 회복.":["captain",12],
	"선장 최대 체력 +3.":["max",3],"선장 최대 체력 +4.":["max",4],
	"아군 전원 체력 4 회복.":["all",4],"아군 전원 체력 8 회복.":["all",8],
	"30만 베리 획득.":["gold",30],"60만 베리 획득.":["gold",60]
}

const RECRUITS={"doctor":2,"cook":4,"fencer":1,"navigator":0,"paid_nav":0}
const CARDS={"water":[2,"물통"],"bottle":[2,"물통"],"smoke":[2,"연막"],"escort":[0,"호위"],"parry":[0,"흘리기"],"bandage":[2,"붕대"],"order":[2,"작전 지시"],"double":[0,"쌍격"],"duel":[0,"속공"]}

static func allowed(t,first):
	var key=BONUSES.get(Book.entry(t.life,t.links[t.step],first).benefit,"")
	if key=="paid_rest": return t.gold>=20
	if key=="paid_nav" and 0 not in t.roles: return t.health[0]>4
	return true

static func overflow_card(t,first):
	var key=BONUSES.get(Book.entry(t.life,t.links[t.step],first).benefit,"")
	if key not in CARDS: return ""
	var spec=CARDS[key]
	if spec[0]!=0 or not t.full_deck(0) or spec[1] in t.decks[0] or spec[1] in t.reserve[0]: return ""
	return spec[1]

static func option(t,first):
	var record=Book.entry(t.life,t.links[t.step],first)
	var text=record.benefit
	if text in BONUSES:
		var key=BONUSES[text]
		if key in RECRUITS and RECRUITS[key] in t.roles: text="이미 합류한 동료와 휴식 · 전원 체력 15 회복"
		elif key=="sword" and ("귀향검" in t.items.gear or "귀향검" in t.items.bag): text="귀향검 보유 중 · 추가 획득 없음"
		elif key in ["double","smoke","bottle"] and (CARDS[key][1] in t.decks[CARDS[key][0]] or CARDS[key][1] in t.reserve[CARDS[key][0]]):
			text=CARDS[key][1]+" 보유 중 · 추가 획득 없음"
		elif key=="duel": text="다음 전투 승리 후 선장 속공 사용 시 방어 +3"
		elif key=="cure": text="가장 많이 다친 아군 체력 6 회복"
		elif key=="training": text="다음 전투 승리 후 선장 베기 피해 +2"
	elif text not in INSTANT:
		text="공격 +1" if first else "전원 체력 15 회복"
	if overflow_card(t,first)!="": text+=" · 보관 한도 도달, 교체 선택"
	return record.action+"    ·    "+text

static func resolve(t,first):
	var record=Book.entry(t.life,t.links[t.step],first)
	t.journal.append(record)
	t.history.append(record.title)
	var text=record.benefit
	if text in BONUSES:
		var key=BONUSES[text]
		if key in CARDS:
			var spec=CARDS[key]
			if not t.full_deck(spec[0]) and spec[1] not in t.decks[spec[0]] and spec[1] not in t.reserve[spec[0]]:
				t.reserve[spec[0]].append(spec[1])
		if key in RECRUITS:
			var id=RECRUITS[key]
			if id in t.roles: t.heal(15)
			else:
				if key=="paid_nav": t.health[0]-=4
				t.port="선술집"
				t.candidates=[id]
		elif key=="paid_rest":
			t.gold-=20
			t.heal(6)
		elif key=="cure":
			var patient=0
			for k in t.crew():
				if t.health[k]>0 and t.maximum[k]-t.health[k]>t.maximum[patient]-t.health[patient]: patient=k
			t.health[patient]=mini(t.maximum[patient],t.health[patient]+6)
		elif key=="sword":
			if "귀향검" not in t.items.bag and "귀향검" not in t.items.gear:
				t.items.bag.append("귀향검")
				t.on_weapon()
		elif key not in ["double","smoke","bottle"]:
			t.boons[key]=t.boons.get(key,0)+(2 if key=="scout" else 1)
	elif text in INSTANT:
		var reward=INSTANT[text]
		var n=reward[1]
		match reward[0]:
			"captain": t.health[0]=mini(t.maximum[0],t.health[0]+n)
			"all": t.heal(n)
			"gold": t.gold+=n
			"max":
				t.maximum[0]+=n
				t.health[0]+=n
	elif first: t.strength+=1
	else: t.heal(15)

static func start(t,c):
	var b=t.boons
	c.echoes=b.duplicate(true)
	c.echoes.erase("plays") # Only the current fight is merged on victory.
	if "귀향검" in t.items.gear: c.echoes.homeblade=t.items.gear.find("귀향검")
	c.cover_bonus=2*b.get("cover",0)
	c.slash_bonus=2*b.get("slash",0)
	c.draw(c.actor,b.get("draw",0))
	if t.port=="전투":
		if b.has("weak"): c.weak=1
		if b.has("wet"): c.wet=2
		c.energy+=b.get("energy",0)
		for k in c.living(): c.block[k]+=3*b.get("guard",0)
	if t.port=="보스":
		c.draw(2,b.get("shared",0))
		if b.has("vulnerable"): c.vulnerable=true
		for k in c.living(): c.block[k]+=5*b.get("shield",0)
		c.block[0]+=3*b.get("crew",0)*(c.living().size()-1)
		c.healing_bonus+=8*b.get("heal_bonus",0)

static func won(t):
	var b=t.boons
	for key in ["draw","switch_guard","first_guard","reroll"]: b.erase(key)
	if b.has("duel"):
		b.speed=1
		b.erase("duel")
	if t.port=="강적": b.erase("elite_plan")
	if b.has("training"):
		b.slash=b.get("slash",0)+b.training
		b.erase("training")
	if t.port=="전투":
		for key in ["weak","wet","energy","guard"]: b.erase(key)
	if t.port=="보스":
		for key in ["shared","vulnerable","shield","crew","heal_bonus"]: b.erase(key)
