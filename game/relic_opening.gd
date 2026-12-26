extends RefCounted

const CATALOG={
	"파수꾼의 붕대":["전투 시작 시 선장 체력이 절반 이하면 선장 방어 +6",45],
	"쇳빛 닻":["강적과 전투 시작 시 적에게 약화 1턴 부여",50],
	"결전의 북":["보스전 첫 턴 에너지 +1",65],
	"견습생의 수첩":["전투 시작 시 첫 행동자가 동료라면 개인 카드 1장 추가",40],
	"삼색 신호기":["전투 시작 시 생존 동료가 2명 이상이면 아군 전원 방어 +2",45],
	"빈 주머니 부적":["전투 시작 시 30만 베리 미만이면 공용 카드 1장 추가",35]
}

static func apply(t,c) -> void:
	if "파수꾼의 붕대" in t.relics and c.hp[0]*2<=c.max_hp[0]:
		c.block[0]+=6
	if "쇳빛 닻" in t.relics and t.get("port")=="강적":
		c.weak=maxi(1,c.weak)
	if "결전의 북" in t.relics and (t.get("chapter")==1 or t.get("port")=="보스"):
		c.energy+=1
	if "견습생의 수첩" in t.relics and c.actor!=0:
		c.draw(c.actor,1)
	if "삼색 신호기" in t.relics:
		var living=c.living()
		if living.size()>=3:
			for k in living: c.block[k]+=2
	if "빈 주머니 부적" in t.relics and t.get("gold")!=null and t.gold<30:
		c.draw(2,1)
