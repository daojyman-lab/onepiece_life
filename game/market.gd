extends RefCounted

const COMMON = ["물통","연막","붕대","작전 지시","빈틈 만들기","비상식량","투척","엄호","공동 방어","예비 탄환"]

static func offer(t) -> Array:
	var choices = COMMON.filter(func(card): return card not in t.decks[2] and card not in t.reserve[2])
	choices.shuffle()
	var count := 2 if t.life.talent == 65 and not t.boons.has("shop_seen") else 1
	return choices.slice(0, count)

static func rest_bonus(t) -> int:
	var bonus=3 if "두꺼운 붕대" in t.relics else 0
	if "구급 호루라기" in t.relics and t.health[0]<=15: bonus+=6
	if "공동 침낭" in t.relics and t.crew().size()>=4: bonus+=4
	if "비상 건빵" in t.relics and t.gold<30: bonus+=5
	return bonus

static func price(t, base:int, kind:String) -> int:
	var first := not bool(t.boons.has("shop_seen"))
	var factors := []
	if kind == "card":
		if first and t.life.get("gift")=="도금 단추": return 0
		if first and t.life.background == 9: factors.append(85)
		if t.life.talent == 64: factors.append(95)
		if t.boons.get("coupon", false): factors.append(70)
	if kind == "relic" and first and t.life.talent == 93: factors.append(75)
	if t.life.talent == 71 and not t.boons.has("purchased"): factors.append(90)
	if t.life.talent == 98: factors.append(105)
	if t.life.get("ascension")!=null and t.life.ascension>=5: factors.append(110)
	var owned=t.get("relics")
	if owned is Array:
		if kind=="card" and "새벽 장터 표찰" in owned and not t.boons.has("purchased"): factors.append(80)
		if kind=="relic" and "수집가의 안경" in owned and owned.size()>=3: factors.append(85)
		if kind=="training" and "단골 도장" in owned and t.boons.has("purchased"): factors.append(90)
	var denominator := 1
	for factor in factors:
		base *= factor
		denominator *= 100
	return ceili(float(base) / denominator)
