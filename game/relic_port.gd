extends RefCounted

const CATALOG = {
	"닳은 잔돈함":["상점을 떠날 때 보유금이 20만 베리 미만이면 8만 베리를 얻는다.",30],
	"훈련용 모래시계":["정비에서 수련을 마치고 떠나면 다음 전투 재굴림 +1.",40],
	"탐사 수첩":["사건을 마치면 다음 전투에서 개인 카드를 1장 더 뽑는다.",55],
	"환영의 찻잔":["선술집에서 새 동료를 영입하면 전원이 체력 8을 회복한다.",35],
	"보물지기 약통":["보물에서 떠날 때 선장 체력이 절반 이하면 전원이 체력 10을 회복한다.",35]
}

static func treasure_heal(t,hp:Array) -> int:
	return 10 if "보물지기 약통" in t.relics and hp[0]*2<=t.maximum[0] else 0

# Read the committed visit before finish_port clears the current choices.
static func apply(t) -> void:
	if t.page!="visit": return
	match t.port:
		"상점":
			if "닳은 잔돈함" in t.relics and t.gold<20: t.gold+=8
		"정비":
			if "훈련용 모래시계" in t.relics and "수련" in t.serviced:
				t.boons.reroll=t.boons.get("reroll",0)+1
		"사건":
			if "탐사 수첩" in t.relics:
				t.boons.draw=t.boons.get("draw",0)+1
		"선술집":
			if "환영의 찻잔" in t.relics and t.recruit_id in t.candidates and t.recruit_id in t.roles:
				t.heal(8)
		"보물":
			if "보물지기 약통" in t.relics and t.health[0]*2<=t.maximum[0]:
				t.heal(10)
