extends RefCounted

# The compact action cycle describes the base hit before combat modifiers.
# Do not instantiate a fight while rendering the map: that would shuffle the decks.
const ELITES = [[],[],["항로 경비대",55],["사막의 약탈단",90],["설원 순찰대",145],["결전의 선봉",220]]
const CYCLES = [[],[],[5,5,20],[7,8,12],[8,10,14],[10,12,16]]

static func elite_guard(t) -> String:
	if _ascension(t)<8: return ""
	var haki=t.boons.get("haki",{}) if t.get("boons")!=null else {}
	for k in range(t.health.size() if t.get("health")!=null else 0):
		if k!=2 and t.health[k]>0 and "패왕색" in haki.get(k,[]):
			return "매 턴 종료 시 적 방어 2 획득 (패왕색 적용)"
	return "매 턴 종료 시 적 방어 4 획득"

const STATUS_HELP={
	49:"첫 빙결 면역",50:"첫 젖음 면역",51:"첫 화상 면역",
	52:"첫 중독 제거",61:"붕대 사용 시 출혈 제거"
}

static func _ascension(t) -> int:
	var life=t.get("life")
	if life==null or life.get("ascension")==null: return 0
	return life.ascension

static func node_hint(t,level:int,kind:String) -> String:
	if t==null: return kind
	var current=t is Object and t.get("step")==level and t.get("page")=="map"
	if kind=="사건":
		var hint=kind
		if _ascension(t)>=10 and level==t.boons.get("danger_step",-1):
			hint="위험 사건 · 진입 시 선장 체력 −5 (최소 1)"
		if current and not t.events.is_empty():
			var first=not t.boons.has("event_seen") and (t.life.talent==68 or t.life.gift=="낡은 나침반")
			if first: hint+="\n"+preload("res://events.gd").preview(t)
			elif t.boons.get("scout",0)>0: hint+=" · "+t.data.adventures[t.events.back()][0]
		return hint
	if current:
		match kind:
			"상점":
				var status=" · 공용 카드 30% 할인권 보유" if t.boons.has("coupon") else ""
				if t.shop_locked(): status=" · 대금 영수증으로 이번 상점 이용 불가"
				return "상점 · 보유 %d만 베리"%t.gold+status
			"선술집":
				var occupied=t.crew().size()-1
				return "선술집 · 동료 %d/%d"%[occupied,t.capacity()]+(" · 영입 시 기존 동료와 작별" if occupied>=t.capacity() else "")
			"정비":
				var lines=["정비 · "+("서로 다른 행동 2회 · 각 회복량은 현재 기준" if "교대 종" in t.relics else "행동 1회")]
				for action in ["휴식","의무실"]:
					var result=t.camp_outcome(action)
					if result.is_empty(): continue
					var gain=0
					for k in t.crew(): gain+=result.health[k]-t.health[k]
					var note=" · 선장 최대 체력 +2" if result.maximum[0]>t.maximum[0] else ""
					lines.append("%s 합계 +%d"%[action,gain]+note)
				lines.append("수련 · "+t.training_effect())
				return "\n".join(lines)
			"수련":
				return "수련 · 강화 가능한 장착 카드 %d장"%t.upgrade_candidates().size()
	if kind=="강적":
		var hint="강적"
		if _ascension(t)>=8: hint+=" · "+elite_guard(t)
		hint+="\n선장 직접 피해 시 젖음 → 빙결 → 화상 → 중독 → 출혈 순환"
		var life=t.get("life")
		if life!=null and STATUS_HELP.has(life.get("talent")):
			hint+="\n"+STATUS_HELP[life.talent]
		return hint
	return kind

static func lines(t) -> Array[String]:
	var result:Array[String]=[]
	if t.chapter<2 or t.chapter>=ELITES.size(): return result
	var count=0
	var elite_steps:Array[String]=[]
	for i in range(t.step,t.road.size()):
		if "사건" in t.road[i]: count+=1
		if "강적" in t.road[i]: elite_steps.append(str(i+1))

	# The voyage consumes an event from the back only when the player visits it.
	# Skipping a node does not consume its story, so only show titles in order.
	var revealed=mini(mini(2,t.boons.get("scout",0)),mini(count,t.events.size()))
	var titles:Array[String]=[]
	for i in range(revealed):
		var id=t.events[-1-i]
		if id in range(t.data.adventures.size()): titles.append(t.data.adventures[id][0])
	if not titles.is_empty(): result.append("다음 사건   "+" → ".join(titles))
	if count>0 and not t.events.is_empty() and t.get("life")!=null and (t.life.get("talent")==68 or t.life.get("gift")=="낡은 나침반") and not t.boons.has("event_seen"):
		var preview = preload("res://events.gd").preview(t)
		if t.life.get("gift")=="낡은 나침반": result.append(t.data.adventures[t.events.back()][1])
		if not preview.is_empty(): result.append(preview)

	if t.boons.has("investment"): result.append("다음 장에 회수할 투자금   %d만 베리"%t.boons.investment)
	if elite_steps.is_empty(): return result
	if t.boons.get("elite_map",0)>0:
		var foe=ELITES[t.chapter]
		result.append("강적   %s번째 지점   ·   %s  체력 %d" % ["·".join(elite_steps),foe[0],foe[1]])
	if t.boons.get("elite_plan",0)>0:
		var hits=CYCLES[t.chapter]
		var second="동료" if t.health.slice(1).any(func(hp): return hp>0) else "선장"
		result.append("다음 강적   선장 %d → %s %d → %s %d" % [hits[0],second,hits[1],"전원" if t.chapter>=4 else "선장",hits[2]])
	if _ascension(t)>=8 and (t.boons.get("elite_map",0)>0 or t.boons.get("elite_plan",0)>0):
		result[-1]+=" · "+elite_guard(t)
	return result

static func pending(boons:Dictionary) -> String:
	var parts=[]
	if boons.get("draw",0)>0: parts.append("다음 전투 개인 +%d장"%boons.draw)
	if boons.get("reroll",0)>0: parts.append("다음 전투 재굴림 +%d"%boons.reroll)
	if boons.get("guard",0)>0: parts.append("다음 일반전 전원 방어 +%d"%(3*boons.guard))
	if boons.get("energy",0)>0: parts.append("다음 일반전 에너지 +%d"%boons.energy)
	return "    ·    ".join(parts)
