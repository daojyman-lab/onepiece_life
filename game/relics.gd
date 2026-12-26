extends RefCounted

# Prices use the voyage's unit of ten thousand berries.
const CREW_RELICS = ["승선 명부","해적단 깃발","대형 식탁"]
const Relay=preload("res://relic_relay.gd")
const Opening=preload("res://relic_opening.gd")
const Victory=preload("res://relic_victory.gd")
const Port=preload("res://relic_port.gd")
const GROUPS=["전체","전투 시작","승리","기항","손패","기타"]
static var CATALOG=build_catalog()

static func build_catalog():
	var result=BASE.duplicate()
	for table in [Opening.CATALOG,Victory.CATALOG,Port.CATALOG,Relay.CATALOG]:
		result.merge(table)
	return result

static func group(key):
	if key in Relay.CATALOG: return "손패"
	if key in Opening.CATALOG or key in ["비상 식량통","경비대 배지","은빛 나침반"]: return "전투 시작"
	if key in Victory.CATALOG or key=="물결 동전": return "승리"
	if key in Port.CATALOG or key in ["교대 종","두꺼운 붕대","새벽 장터 표찰","수집가의 안경","단골 도장","구급 호루라기","공동 침낭","비상 건빵"]: return "기항"
	return "기타"

const BASE = {
	"승선 명부":["동료 정원과 전투 참여 인원 +1",40],
	"해적단 깃발":["동료 정원과 전투 참여 인원 +1",50],
	"대형 식탁":["동료 정원과 전투 참여 인원 +1",60],
	"교대 종":["정비에서 서로 다른 행동을 두 번 선택할 수 있다.",75],
	"두꺼운 붕대":["휴식 시 각자 체력을 3 더 회복한다.",35],
	"물결 동전":["일반 전투 승리 시 베리를 10% 더 받는다.",20],
	"단단한 조개":["획득 시 선장의 최대 체력과 현재 체력이 6 증가한다.",50],
	"꽃잎 주머니":["획득 시 모든 동료의 최대 체력과 현재 체력이 5 증가한다.",40],
	"비상 식량통":["전투 첫 턴에 에너지를 1 더 얻는다.",90],
	"경비대 배지":["전투 시작 시 아군 전원이 방어 3을 얻는다.",65],
	"은빛 나침반":["전투 시작 시 공용 카드를 1장 더 뽑는다.",60],
	"새벽 장터 표찰":["해역 첫 구매로 카드를 고르면 가격이 20% 줄어든다.",30],
	"수집가의 안경":["유물을 3개 이상 보유하면 상점 유물 가격이 15% 줄어든다.",55],
	"단골 도장":["해역 첫 구매 이후 수련·저주 해제·열매 가격이 10% 줄어든다.",40],
	"구급 호루라기":["선장 체력이 15 이하일 때 휴식하면 전원이 6 더 회복한다.",40],
	"공동 침낭":["동료가 3명 이상일 때 휴식하면 전원이 4 더 회복한다.",45],
	"비상 건빵":["보유금이 30만 베리 미만일 때 휴식하면 전원이 5 더 회복한다.",35]
}

static func offer(owned:Array, count:int) -> Array:
	if count<=0:
		return []
	var available = CATALOG.keys().filter(func(key): return key not in owned)
	available.shuffle()
	return available.slice(0,mini(count,available.size()))

static func grant(t, name:String) -> bool:
	if not CATALOG.has(name) or name in t.relics:
		return false
	t.relics.append(name)
	match name:
		"단단한 조개":
			t.maximum[0]+=6
			t.health[0]+=6
		"꽃잎 주머니":
			for k in range(1,t.maximum.size()):
				if k==2: continue
				t.maximum[k]+=5
				t.health[k]+=5
	return true

# Called only for a newly created fight, after initial draws and gift effects.
static func start(t,c):
	if "비상 식량통" in t.relics:
		c.energy+=1
	if "경비대 배지" in t.relics:
		for k in range(c.block.size()):
			if k!=2 and c.hp[k]>0: c.block[k]+=3
	if "은빛 나침반" in t.relics:
		c.draw(2,1)
	Opening.apply(t,c)
