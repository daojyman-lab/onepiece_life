extends RefCounted
const CrewStatus=preload("res://crew_status.gd")

const Support=preload("res://boss_support.gd")
const Parts=preload("res://boss_parts.gd")
const BossPhase=preload("res://boss_phase.gd")
const NAMES = ["선장", "검사", "공용"]
# 비용, 타격당 피해, 타격 수, 방어
const ROLE_DECK = [
	["돌풍","비구름","번개구름","물대포","순풍","풍벽","속공","물대포"],
	["난무","칼등치기","연속 베기","발도","받아넘기기","검풍","흘리기","찌르기"],
	["긴급 수술","응급 봉합","처방","지혈","보호 붕대","속공","메스","응급 이송"],
	["삼점 사격","조준 사격","표식탄","산탄","긴급 회피","속공","관통탄","권총 사격"],
	["특제 정식","배식","간식","식칼질","철판 방어","밑간","볶아치기","야식"],
	["버팀대","흘리기","버티기","견제","방패 돌진","호위","쌍격","강타"],
	["연환권","잽","속공","받아넘기기","파고들기","쌍격","버티기","마무리 일격"]
]
const ROLE_POOL = [
	["낙뢰","폭풍의 눈","전투 준비","기압 읽기"],
	["방패 돌진","연격","전투 준비","납도"],
	["응급처치","버티기","전투 준비","진단"],
	["난사","일점 돌파","전투 준비","장전"],
	["응급처치","속공","전투 준비","보호 붕대"],
	["받아넘기기","속공","전투 준비","일점 돌파"],
	["연속 베기","흘리기","전투 준비","방패 돌진"]
]
const TACTICS = ["진단","장전","납도","기압 읽기"]
const TACTIC_CARDS = ["정리","파도 방벽","긴급 인양","진단","장전","납도","기압 읽기","전투 준비","각오","작전 지시","비상식량","순풍","비상 노질","집중 신호"]
const SWORD_ATTACKS = ["베기","베기+","쌍격","연격","난무","칼등치기","연속 베기","발도","검풍","찌르기","파도 가르기","추격 베기"]
const ICE_ATTACKS = ["얼음 송곳","냉각탄","우박","서릿발"]
const LIGHTNING_ATTACKS = ["번개구름","낙뢰","방전"]
# true for personal installations, false for crew-wide effects.
const RolePowers=preload("res://role_powers.gd")
static var POWERS=RolePowers.flags(BASE_POWERS)
const BASE_POWERS = {
	"잔향":false,"집중 포화":false,"검은 계약":false,"뒤늦은 지원":false,"격리":false,"화덕":false,
	"칼날 춤":true,"예비 동력":true,"긴 호흡":true,"조준경":true
}
const CURSE_EXHAUST={"후유증":true,"빚 독촉":true,"불면":false,"심해의 낙인":false}
const CURSES = {"후유증":false,"빚 독촉":true,"불면":true,"심해의 낙인":false}
const FRUIT_SKILLS = {
	"ember":"불꽃 주먹","shell":"갑각 방벽","lynx":"살쾡이 연타","mist":"안개 장막","tide":"밀물 강타",
	"frost":"서릿발","hawk":"급강하","resin":"수지 갑옷","eel":"방전","echo":"반향타"
}
const FIRE_ATTACKS = ["볶아치기","불꽃 주먹","도화선 점화"]
const CAPTAIN_COMBOS = ["파도 가르기","추격 베기","닻 내리기","돌파 명령","쌍돛 연격","최후의 포성","폭풍 연타","철벽 돌파","파도 방벽","긴급 인양","마무리"]
const SHARED_COMBOS = ["조명탄","비상 노질","나란히 막기","도화선 점화","구조 밧줄","집중 신호","만선 포격","추적 포화","기억의 파도","재점화","정리"]
const Signatures=preload("res://signatures.gd")
const REPLAYS=["기억의 파도","재점화"]
const X_CARDS={"폭풍 연타":0,"철벽 돌파":0,"만선 포격":2,"추적 포화":2}

static func cost_text(card:String) -> String:
	return "X" if card in X_CARDS or card=="재점화" else str(CARDS[card][0])

const BASE_CARDS = {
	"정리":[1,0,0,0],"마무리":[1,7,1,0],
	"파도 방벽":[1,0,0,0],"긴급 인양":[0,0,0,0],
	"기억의 파도":[0,1,1,0],"재점화":[0,1,1,0],
	"폭풍 연타":[0,4,1,0],"철벽 돌파":[0,2,1,0],"만선 포격":[0,3,1,0],"추적 포화":[0,2,1,0],
	"서릿발":[1,5,1,0],"급강하":[1,7,1,0],"수지 갑옷":[1,0,0,6],
	"방전":[1,3,2,0],"반향타":[1,5,1,0],
	"파도 가르기":[1,6,1,0],"추격 베기":[1,5,1,0],"닻 내리기":[1,0,0,6],
	"돌파 명령":[1,0,0,0],"쌍돛 연격":[2,3,3,0],"최후의 포성":[2,10,1,0],
	"조명탄":[0,0,0,0],"비상 노질":[0,0,0,0],"나란히 막기":[2,0,0,4],
	"도화선 점화":[1,5,1,0],"구조 밧줄":[1,0,0,6],"집중 신호":[1,0,0,0],
	"불꽃 주먹":[1,6,1,0],"갑각 방벽":[1,0,0,8],"살쾡이 연타":[1,3,2,0],
	"안개 장막":[1,0,0,5],"밀물 강타":[1,5,1,0],
	"베기+":[1,8,1,0],"강타+":[2,14,1,0],"예비 탄환+":[1,6,1,0],
	"엄호+":[1,0,0,9],"공동 방어+":[2,0,0,7],
	"후유증":[0,0,0,0],"빚 독촉":[0,0,0,0],"불면":[0,0,0,0],"심해의 낙인":[0,0,0,0],
	"잔향":[2,0,0,0],"집중 포화":[1,0,0,0],"검은 계약":[1,0,0,0],"뒤늦은 지원":[1,0,0,0],
	"격리":[1,0,0,0],"화덕":[1,0,0,0],"칼날 춤":[1,0,0,0],
	"예비 동력":[1,0,0,0],"긴 호흡":[2,0,0,0],"조준경":[1,0,0,0],
	"얼음 송곳":[1,5,1,0],"냉각탄":[1,4,1,0],"우박":[1,3,2,0],
	"독침":[1,3,1,0],"독병":[1,0,0,0],"쇠약 가루":[0,0,0,0],
	"물통":[0,0,0,0],"연막":[1,0,0,0],"작전 지시":[0,0,0,0],"붕대":[1,0,0,0],
	"특제 정식":[2,0,0,0],"배식":[0,0,0,0],"간식":[1,0,0,0],"식칼질":[1,3,2,0],
	"철판 방어":[1,0,0,7],"밑간":[0,0,0,0],"볶아치기":[1,6,1,0],"야식":[1,0,0,0],
	"버팀대":[1,0,0,8],"견제":[1,4,1,0],"호위":[1,0,0,7],"쌍격":[1,3,2,0],
	"연환권":[1,2,3,0],"잽":[0,2,1,0],"파고들기":[1,5,1,0],"마무리 일격":[2,10,1,0],
	"진단":[0,0,0,0], "장전":[0,0,0,0], "납도":[0,0,0,0], "기압 읽기":[0,0,0,0],
	"돌풍":[1,4,1,0], "비구름":[1,0,0,0], "번개구름":[2,9,1,0],
	"물대포":[1,5,1,0], "순풍":[0,0,0,0], "풍벽":[1,0,0,5],
	"낙뢰":[2,11,1,0], "폭풍의 눈":[2,6,1,0],
	"난무":[1,2,3,0], "칼등치기":[1,4,1,0], "검풍":[2,8,1,0],
	"긴급 수술":[2,0,0,0], "응급 봉합":[1,0,0,0], "처방":[0,0,0,0],
	"지혈":[1,0,0,5], "보호 붕대":[1,0,0,4], "메스":[1,5,1,0],
	"응급 이송":[1,0,0,9], "응급처치":[1,0,0,0],
	"삼점 사격":[1,2,3,0], "조준 사격":[2,10,1,0], "표식탄":[0,0,0,0],
	"산탄":[1,2,4,0], "긴급 회피":[1,0,0,4], "관통탄":[2,10,1,0], "권총 사격":[1,5,1,0],
	"난사":[2,3,4,0], "일점 돌파":[2,13,1,0],
	"속공":[1,4,1,0], "전투 준비":[1,0,0,0], "방패 돌진":[1,4,1,0],
	"각오":[0,0,0,0], "결산":[2,6,1,0], "빈틈 만들기":[0,0,0,0],
	"비상식량":[0,0,0,0], "투척":[0,3,1,0], "연속 베기":[1,3,2,0],
	"발도":[0,5,1,0], "받아넘기기":[1,0,0,5],
	"베기":[1,6,1,0], "강타":[2,12,1,0], "버티기":[1,0,0,6],
	"연격":[1,3,2,0], "찌르기":[1,5,1,0], "흘리기":[1,0,0,4],
	"엄호":[1,0,0,7], "예비 탄환":[1,4,1,0], "공동 방어":[2,0,0,5]
}
static var CARDS=RolePowers.catalog(Signatures.catalog(BASE_CARDS))
const TEXT = {
	"정리":"개인 1장 선택 소멸 후 개인 1장 뽑기",
	"마무리":"피해 7 · 처치 시 지불한 에너지 1까지 환급",
	"파도 방벽":"개인 3장 뽑기 · 넘친 카드는 버리고 장당 방어 +2",
	"긴급 인양":"개인 3장 뽑기 · 넘친 카드는 버림 · 소멸",
	"폭풍 연타":"피해 4 × X · 에너지 전부 사용",
	"철벽 돌파":"피해 2 × X · 자신 방어 +3 × X",
	"만선 포격":"피해 3 × X · 에너지 전부 사용",
	"기억의 파도":"이번 턴 직전 X 공격을 원래 X로 무료 복제 · 원본당 1회",
	"재점화":"이번 턴 직전 X 공격을 남은 에너지로 복제 · 원본당 1회",
	"추적 포화":"피해 2 × X · 표식이면 타격마다 +3",
	"서릿발":"얼음 피해 5 · 약화 시 +3 · 젖음 소모 시 빙결 1턴",
	"급강하":"피해 7 · 표식이 있으면 개인 1장 뽑기",
	"수지 갑옷":"방어 6 · 적에게 기름이 있으면 +4",
	"방전":"번개 피해 3×2 · 젖음 소모 시 첫 타격 +6",
	"반향타":"피해 5 · 이번 턴 세 번째 카드면 +7",
	"파도 가르기":"피해 6 · 적이 젖으면 개인 1장 뽑기",
	"추격 베기":"피해 5 · 적이 약화 상태면 +5",
	"닻 내리기":"방어 6 · 이번 턴 첫 카드면 +4",
	"돌파 명령":"표식 2턴 · 이번 턴 취약 · 소멸",
	"쌍돛 연격":"피해 3×3 · 기술 직후 +1타",
	"최후의 포성":"피해 10 · 남은 에너지를 다 쓰면 +8",
	"조명탄":"표식 2턴 · 이미 표식이 있으면 개인 1장 뽑기 · 소멸",
	"비상 노질":"공격 직후 에너지 +1 · 소멸",
	"나란히 막기":"전원 방어 4 · 적이 약화 상태면 +3",
	"도화선 점화":"화염 피해 5 · 기름 소모 +6",
	"구조 밧줄":"최저 체력 아군 방어 6 · 부상 시 개인 1장 뽑기",
	"집중 신호":"개인 2장 뽑기 · 이번 턴 3타 이상이면 에너지 +1 · 소멸",
	"불꽃 주먹":"화염 피해 6 · 기름 소모 +6","갑각 방벽":"방어 8 · 반격 3",
	"살쾡이 연타":"피해 3×2 · 공격 직후 +1타","안개 장막":"방어 5 · 약화 1턴",
	"밀물 강타":"피해 5 · 젖음 2턴",
	"엄호+":"대상 방어 9","공동 방어+":"전원 방어 7",
	"후유증":"사용 불가 · 정규 전투 3승 후 자동 해제",
	"빚 독촉":"사용 불가 · 턴 종료 시 손에 있으면 행동자 체력 −2 (최소 1)",
	"불면":"사용 불가 · 턴 시작 손패에 있으면 에너지 −1",
	"심해의 낙인":"사용 불가 · 덱에서 제거 불가",
	"집중 포화":"해적단 · 매 턴 세 번째 타격 후 피해 5",
	"검은 계약":"해적단 · 소멸 시 피해 3 · 턴당 3회",
	"뒤늦은 지원":"해적단 · 교대 시 이전 행동자 방어 3",
	"격리":"해적단 · 첫 중독 부여 시 약화 1턴",
	"잔향":"해적단 · 행동자 교체 시 직전 행동자의 마지막 공격 실피해 절반을 복제 · 전투당 2회",
	"화덕":"해적단 · 화염 공격 후 최저 체력 아군 2 회복 · 턴당 2회",
	"칼날 춤":"개인 · 매 턴 세 번째 타격 후 개인 1장",
	"예비 동력":"개인 · 손패를 버리면 에너지 +1 · 턴당 1회",
	"긴 호흡":"개인 · 행동 시작 시 개인 1장 추가",
	"조준경":"개인 · 매 턴 표식 대상 첫 공격 후 에너지 +1",
	"얼음 송곳":"피해 5 · 젖음 소모 시 빙결 1턴","냉각탄":"피해 4 · 젖음 소모 시 빙결 1턴",
	"우박":"피해 3×2 · 젖음 소모 시 빙결 1턴",
	"메스":"피해 5 · 병약 2턴","쇠약 가루":"병약 2턴 · 중독 부여 시 즉시 피해 3",
	"독침":"피해 3 · 중독 2턴 · 병약 소모 시 추가 피해 3",
	"독병":"중독 3턴 · 병약 소모 시 즉시 피해 3",
	"물통":"젖음 2턴","연막":"약화 1턴 · 소멸","작전 지시":"개인 1장 버리고 1장 뽑기","붕대":"대상 체력 5 회복",
	"특제 정식":"전원 체력 5 회복","배식":"이번 턴 다음 회복 +4 · 소멸",
	"간식":"대상 체력 4 회복 · 끝맺음 +4","밑간":"기름 3턴 · 개인 1장 · 소멸",
	"볶아치기":"피해 6 · 기름 소모 +6","야식":"다음 턴 대상 체력 7 회복",
	"견제":"피해 4 · 공격 예고 시 방어 4","호위":"대상 방어 7",
	"연환권":"피해 2×3 · 공격 직후 +1타","잽":"피해 2 · 소멸",
	"파고들기":"피해 5 · 공격 직후 방어 4","마무리 일격":"피해 10 · 이번 턴 타격당 +2",
	"진단":"개인 1장 · 회복이면 비용 −1 · 소멸",
	"장전":"개인 1장 · 공격이면 보존 · 소멸",
	"납도":"공격 버리고 개인 2장 · 소멸",
	"기압 읽기":"위 2장 중 1장 뽑기 · 소멸",
	"돌풍":"피해 4 · 젖으면 약화 1턴", "비구름":"젖음 2턴",
	"번개구름":"피해 9 · 젖음 소모 +6", "물대포":"피해 5 · 젖음 2턴",
	"순풍":"기술 직후 에너지 +1 · 소멸", "풍벽":"방어 5 · 젖으면 +2",
	"낙뢰":"피해 11 · 젖음 소모 +6", "폭풍의 눈":"피해 6 · 젖으면 에너지 +1",
	"칼등치기":"피해 4 · 적 공격 −2",
	"긴급 수술":"대상 체력 8 회복", "응급 봉합":"대상 체력 5 회복",
	"처방":"다음 회복 +3 · 소멸", "응급처치":"대상 체력 8 회복",
	"보호 붕대":"대상 방어 4 · 부상 시 +3", "응급 이송":"최저 체력 아군 방어 9",
	"조준 사격":"피해 10 · 표식 시 +6", "표식탄":"표식 2턴", "긴급 회피":"방어 4 · 표적이면 +4",
	"관통탄":"방어 무시 피해 10", "권총 사격":"피해 5 · 끝맺음 +1타",
	"속공":"피해 4 · 개인 1장", "전투 준비":"개인 3장 뽑기", "방패 돌진":"피해 4 + 내 방어",
	"각오":"체력 −5 · 에너지 +2 · 소멸", "결산":"피해 6 + 소멸당 3 (최대 +18)",
	"빈틈 만들기":"이번 턴 취약 · 소멸", "비상식량":"체력 −3 · 개인 1장 · 소멸",
	"투척":"피해 3 · 셋째면 공용 1장 · 소멸", "연속 베기":"피해 3×2 · 공격 직후 +1타",
	"발도":"첫 카드만 · 피해 5", "받아넘기기":"방어 5 · 전부 막으면 반격 4",
	"흘리기":"방어 4 · 반격 3","찌르기":"방어 3 제거 · 피해 5","공동 방어":"전원 방어 5"
}
static func category_of(card) -> String:
	if card in CURSES: return "저주"
	if card in POWERS: return "지속"
	if card in TACTIC_CARDS: return "전술"
	if CARDS[card][1]>0: return "공격"
	if CARDS[card][3]>0: return "방어"
	return "기술"

static func describe(card):
	if card in CURSES: return TEXT[card]+(" · 전투 중 소멸 가능" if CURSE_EXHAUST[card] else " · 전투 중 소멸 불가")
	if card in RolePowers.ids: return RolePowers.describe(card)
	if card in Signatures.specs: return Signatures.describe(card)
	var d = CARDS[card]
	return TEXT.get(card,"피해 %d × %d" % [d[1],d[2]] if d[1] else "방어 %d" % d[3])

const START = [
	["베기","베기","강타","버티기","버티기","베기","강타","베기","버티기","베기"],
	["연격","찌르기","흘리기","연격","연격","찌르기","흘리기","흘리기"],
	["엄호","예비 탄환","공동 방어","엄호","예비 탄환","공동 방어"]
]
var max_hp = [42,30]
var oil = 0
var meal_bonus = 0
var meal_used = false
var serving = 0
var supper = []
var wet = 0
var weak = 0
var mark = 0
var reduction = 0
var echoes = {}
var birth=-1
var talent=-1
var cover_bonus=0
var slash_bonus=0
var healing_bonus = 0
var previous_skill = false
var piles = []
var ashes = []
# Slots are local to the acting character and move with their cards.
var discounts = []
var retained = []
var held = [[],[]]
var vulnerable = false
var previous_attack = false
var used = 0
var counter = [0,0]
var discard = [[],[],[]]
var hands = [[],[],[]]
var hp = [42,30]
var block = [0,0]
var chapter = 1
var kind = ""
var hits = 0
var boss = -1
var armor = 0
var power = 0
var weapon_bonus = [0,0]
var guard = 0
var lead = 0
const PATTERNS = [
	[[0,1,4],[1,1,10],[2,1,3]],
	[[0,1,4],[1,3,3],[2,1,3]],
	[[0,1,5],[1,1,12],[0,0,0]],
	[[0,0,0],[0,1,8],[1,1,7]]
]
var enemy = 45
var enemy_max = 0
var cannon_disabled = false
var turn = 0
const TurnOdds=preload("res://turn_odds.gd")
var wait_turns={}
var actor = 0
var energy = 3
var reroll = true
var bonus_roll = false
var played = false
var target = 0
var mentor = -1
var active_used = false

const ROLE_PASSIVES=[
	"재굴림 후 새 행동자 방어 +2",
	"턴 시작 행동자일 때 자신 방어 +2",
	"초과 회복량을 대상 방어로 전환",
	"턴 시작 행동자일 때 자신 방어 +2",
	"매 턴 첫 실제 회복량만큼 다음 공격 강화",
	"전투 시작 시 생존 아군 방어 +3",
	"매 턴 3타 달성 시 행동자 방어 +3"
]
var crew_roles=[]

func _init(life=null, current_hp=[], decks=START, roles=[], forecast_only=false):
	if forecast_only: return
	crew_roles=roles.duplicate()
	piles = decks.duplicate(true)
	if life != null:
		boss = life.boss
		hp[0] += life.stats["최대 체력"]
		power = life.stats["힘"]
		guard = life.stats["기량"]
		lead = life.stats["통솔"]
	max_hp = hp.duplicate()
	if not current_hp.is_empty():
		hp = current_hp.duplicate()
	# Slot 2 stays reserved for the shared deck and never acts or takes damage.
	assert(piles.size()==maxi(3,hp.size()))
	while hands.size()<piles.size():
		hands.append([])
		discard.append([])
	while block.size()<hp.size():
		var k=block.size()
		block.append(0)
		counter.append(0)
		weapon_bonus.append(0)
		held.append([])
		max_hp.append(0 if k==2 else maxi(30,hp[k]))
	for pile in piles:
		pile.shuffle()
	start_turn()
	if has_specialist("버팀대"):
		for k in living(): block[k]+=3

# The first slot of each companion deck is fixed throughout the voyage.
func has_specialist(signature:String) -> bool:
	for k in living():
		if k==0: continue
		if k<crew_roles.size() and crew_roles[k] in range(ROLE_DECK.size()):
			if ROLE_DECK[crew_roles[k]][0]==signature: return true
			continue
		if signature in piles[k] or signature in hands[k] or signature in discard[k] or signature in held[k]:
			return true
	return false

const HEAL_CARDS=["붕대","긴급 수술","응급 봉합","응급처치","특제 정식","간식"]

func heal_amount(card:String,finisher:bool) -> int:
	match card:
		"붕대": return (8 if "bandage" in echoes else 5)+int(birth==4)
		"긴급 수술","응급처치": return 8+int(card=="응급처치" and birth==17)
		"간식": return 8 if finisher else 4
	return 5

func preview_heal(owner:int,index:int) -> Dictionary:
	if owner<0 or owner>=hands.size() or not can_play_at(owner,index): return {}
	var card=hands[owner][index]
	if card not in HEAL_CARDS: return {}
	# Resolve the same ordered effects as play: direct heal, overflow, then powers.
	var copy=forecast_copy()
	copy.play(owner,index)
	return {"health":copy.hp,"block":copy.block,"meal_bonus":copy.meal_bonus,
		"meal_used":copy.meal_used,"medic_used":copy.echoes.has("talent_medic") and not echoes.has("talent_medic")}

func recovery_result(patients:Array,amount:int,chef_acting:bool,owner:int,health:Array) -> Dictionary:
	var shields=block.duplicate()
	var fed=meal_used
	var bonus=meal_bonus
	var medic_used=false
	var recovery=maxi(0,amount+healing_bonus+serving-(2 if kind=="갈증" else 0))
	if talent==56 and has_specialist("긴급 수술"): recovery+=2
	if talent==43 and owner not in [0,2] and not echoes.has("talent_medic"):
		recovery+=4
		medic_used=true
	for k in patients:
		if k not in living(): continue
		var previous=health[k]
		health[k]=mini(max_hp[k],previous+recovery)
		if previous+recovery>max_hp[k] and has_specialist("긴급 수술"):
			shields[k]+=previous+recovery-max_hp[k]
		if talent==62 and previous+recovery>max_hp[k]:
			var weakest=-1
			for ally in living():
				if ally!=0 and (weakest<0 or health[ally]<health[weakest]): weakest=ally
			if weakest>=0: health[weakest]=mini(max_hp[weakest],health[weakest]+2)
		if health[k]>previous and not fed and (chef_acting or has_specialist("특제 정식")):
			fed=true
			bonus=health[k]-previous
	return {"health":health,"block":shields,"meal_bonus":bonus,"meal_used":fed,"medic_used":medic_used}

func recover(patients:Array,amount:int,chef_acting=false,owner=0):
	var result=recovery_result(patients,amount,chef_acting,owner,hp)
	block.assign(result.block)
	meal_bonus=result.meal_bonus
	meal_used=result.meal_used
	if result.medic_used: echoes.talent_medic=true
	healing_bonus=0
	serving=0

func living() -> Array:
	var alive=[]
	for k in range(hp.size()):
		if k!=2 and hp[k]>0: alive.append(k)
	return alive

# Cycle through surviving companions without changing the forecast on redraw.
func companion_target(period:int) -> int:
	var mates=living()
	mates.erase(0)
	if mates.is_empty(): return 0
	return mates[floori(float(turn-1)/period)%mates.size()]

func draw_preview(card:String) -> Dictionary:
	var available=mini(3,piles[actor].size()+discard[actor].size())
	# Playing the draw card frees one slot before the draw resolves.
	var gained=mini(available,maxi(0,11-hands[actor].size()-hands[2].size()))
	var excess=0 if card=="전투 준비" else available-gained
	return {"gained":gained,"excess":excess,"shield":2*excess if card=="파도 방벽" else 0}

func draw(owner:int, amount:int,from_effect=false,overflow="stop") -> int:
	var gained=0
	var excess=[]
	for i in range(amount):
		var full=hands[actor].size()+hands[2].size()>=10
		if full and overflow not in ["guard","discard"]: break
		if piles[owner].is_empty():
			piles[owner].append_array(discard[owner])
			discard[owner].clear()
			if not has_meta("forecast"): piles[owner].shuffle()
		if piles[owner].is_empty():
			break
		var card=piles[owner].pop_back()
		if full:
			excess.append(card)
		else:
			hands[owner].append(card)
			gained+=1
	# A discarded overflow card cannot be recycled within this draw.
	discard[owner].append_array(excess)
	if overflow=="guard": block[actor]+=2*excess.size()
	if owner==actor and gained>0 and has_meta("count_private"):
		set_meta("count_private",get_meta("count_private")+gained)
	if gained>0 and from_effect and talent==27 and not echoes.has("talent_draw"):
		echoes.talent_draw=true
		draw(actor,1)
	return gained

func has_power(card) -> bool:
	return echoes.get("powers",{}).get(card,-2) in [-1,actor]

func deal_personal():
	# A retained card follows its owner, even when somebody else acts next.
	while not held[actor].is_empty() and hands[actor].size()+hands[2].size()<10:
		hands[actor].append(held[actor].pop_front())
	draw(actor,maxi(0,4-hands[actor].size()))
	if has_power("긴 호흡"): draw(actor,1,true)

func on_switch(previous_actor):
	if previous_actor==actor or finished(): return
	# Consume the outgoing actor's attack once. Rerolls cannot replay an echo.
	var damage=floori(echoes.get("last_attack_loss",0)*0.5)
	echoes.erase("last_attack_loss")
	if damage>0 and has_power("잔향") and echoes.get("echo_used",0)<2:
		echoes.echo_used=echoes.get("echo_used",0)+1
		enemy=maxi(0,enemy-damage)
		if finished(): return
	if has_power("뒤늦은 지원") and hp[previous_actor]>0: block[previous_actor]+=3
	if "switch_guard" in echoes: block[actor]+=3
	match talent:
		3: echoes.talent_relay=true
		36:
			if not echoes.has("talent_relay"):
				var mate=actor if actor!=0 else companion_target(1)
				if mate!=0:
					block[mate]+=5
					echoes.talent_relay=true
		81: block[actor]+=2

func fruit_of(owner:int) -> String:
	return echoes.get("fruits",{}).get(owner,"")

func apply_fruit_guard():
	if not echoes.has("fruits"): return
	for k in living():
		if fruit_of(k)=="shell": block[k]+=4
		if echoes.get("fruit_paths",{}).get(k,"")=="guard": block[k]+=2

func start_turn():
	var stored_energy=RolePowers.reserved_energy(self)
	echoes.erase("replay_source")
	turn += 1
	for key in ["fired","contract_count","hearth_count","reserve_used","scope_used"]: echoes.erase(key)
	echoes.erase("lesson_sword")
	echoes.erase("resin_used")
	echoes.erase("lesson_redirect")
	echoes.erase("blade_used")
	echoes.erase("talent_sword")
	echoes.erase("talent_cover")
	if talent==3: echoes.erase("talent_relay")
	if talent==83: echoes.erase("talent_types")
	meal_bonus=0
	meal_used=false
	serving=0
	cannon_disabled = false
	hits = 0
	energy = 5 if talent==28 and turn>1 and not played else 3
	energy+=stored_energy
	if echoes.erase("finisher_energy"): energy+=1
	if talent==99 and living().size()==1: energy+=1
	played = false
	used = 0
	vulnerable = false
	previous_attack = false
	previous_skill = false
	echoes.erase("previous_tactic")
	echoes.erase("previous_shared")
	for key in ["switches","shelf_used","belt_used"]: echoes.erase(key)
	counter.fill(0)
	block.fill(0)
	for patient in supper: recover([patient],7,false,actor)
	supper.clear()
	apply_fruit_guard()
	# Dodge happens after player actions. Grant its shield after the turn reset.
	for recipient in echoes.get("dodge_guard",[]): block[recipient]+=4
	echoes.erase("dodge_guard")
	if echoes.get("gift","")=="돌고래 이빨" and hp[0]*2<=max_hp[0]: block[0]+=3
	var previous_actor=actor
	var eligible=living()
	if turn>1:
		var next_wait={}
		for k in eligible: next_wait[k]=TurnOdds.waited(self,k,false)
		wait_turns=next_wait
	actor=TurnOdds.pick(self,eligible) if turn>1 else (eligible.pick_random() if eligible.size()>1 else 0)
	if actor>0 and actor<crew_roles.size() and crew_roles[actor] in [1,3]: block[actor]+=2
	if turn>1 and actor!=previous_actor: on_switch(previous_actor)
	if finished(): return
	deal_personal()
	draw(2,2-hands[2].size())
	if echoes.erase("talent_survival"): draw(actor,2)
	# Opening hand only. Rerolls and mid-turn draws do not repeat the penalty.
	energy=maxi(0,energy-hands[actor].count("불면"))

func roll():
	var alternatives=living()
	alternatives.erase(actor)
	if CrewStatus.frozen(self) or played or not reroll or alternatives.is_empty() or finished():
		return
	echoes.erase("opening_actor")
	if echoes.get("reroll",0)>0:
		echoes.reroll-=1
	elif bonus_roll:
		bonus_roll=false
	else:
		reroll = false
	while not hands[actor].is_empty():
		var source=source_deck(actor,hands[actor].size()-1)
		piles[source].append(hands[actor].pop_back())
	echoes.erase("borrowed")
	var previous_actor=actor
	actor=TurnOdds.pick(self,alternatives)
	if has_specialist("돌풍"): block[actor]+=2
	on_switch(previous_actor)
	if finished(): return
	if echoes.get("gift","")=="손때 묻은 주사위" and not echoes.has("gift_roll"):
		block[actor]+=5
		echoes.gift_roll=true
	if birth==11 and not echoes.has("birth_roll"):
		block[actor]+=3
		echoes.birth_roll=true
	deal_personal()
	if talent==78: draw(2,1)

func finished() -> bool:
	return enemy <= 0 or hp[0] <= 0

func gather(ally:int,card:String) -> bool:
	if mentor!=1 or not can_activate() or ally==0 or ally not in living() or card not in piles[ally]: return false
	echoes.erase("opening_actor")
	echoes.borrowed=hands[actor].size()
	echoes.lender=ally
	piles[ally].erase(card)
	hands[actor].append(card)
	active_used=true
	return true

func source_deck(owner:int,index:int):
	if owner==actor and index==echoes.get("borrowed",-1): return echoes.lender
	return owner

func can_activate() -> bool:
	if finished() or active_used:
		return false
	match mentor:
		0: return actor==0
		1: return hands[actor].size()+hands[2].size()<10 and living().any(func(k): return k!=0 and not piles[k].is_empty())
		2,3,5,6,10,11,15,16,19: return true
		4: return enemy*2<=enemy_max
		7: return armor>0
		8: return hp[0] > 3
		9: return not played and living().size()>1
		12: return target in living() and hp[target]<max_hp[target]
		13: return wet>0
		14,17:
			var deck=2 if mentor==14 else actor
			return hands[actor].size()+hands[2].size()<10 and (not piles[deck].is_empty() or not discard[deck].is_empty())
		18: return hp[0]*2<=max_hp[0]
	return false

func activate() -> bool:
	if not can_activate():
		return false
	match mentor:
		0: echoes.lesson_sword=true
		1: return false
		2:
			echoes.lesson_redirect=true
			block[0]+=6
		3:
			mark=2
			echoes.lesson_bonus=3
		4: enemy=maxi(0,enemy-9)
		5:
			wet=2
			draw(actor,1,true)
		6: energy += 1
		7:
			block[0]+=armor
			armor=0
		8:
			hp[0] -= 3
			if talent==30 and hp[0]<=10 and hp[0]+3>10: draw(actor,2)
			energy += 2
		9:
			if reroll: echoes.reroll=echoes.get("reroll",0)+1
			else: reroll=true
		10:
			for k in range(hp.size()):
				if hp[k]>0: block[k] += 5
		11: weak=2
		12: hp[target]=mini(max_hp[target],hp[target]+8)
		13:
			wet=0
			enemy=maxi(0,enemy-12)
		14: draw(2,2,true)
		15: vulnerable = true
		16:
			block[0]+=3
			echoes.lesson_counter=true
		17: draw(actor,2,true)
		18: block[0]+=14
		19: echoes.lesson_bonus=6
	active_used = true
	return true

func health_cost(card) -> int:
	var cost = {"각오":5,"비상식량":3}.get(card,0)
	return cost

func trait_discount(card):
	if echoes.has("talent_discount"): return 0
	return int((talent==4 and card in SWORD_ATTACKS) or (talent==24 and card in TACTIC_CARDS))

func card_cost(card,owner):
	if card in X_CARDS or card=="재점화": return maxi(1,energy)
	var bottle=owner==2 and echoes.get("gift","")=="별빛 유리병" and not echoes.has("gift_bottle")
	return maxi(0,CARDS[card][0]-trait_discount(card)-int(bottle))

func can_play(card,owner=-1):
	if card=="정리" and (owner not in [-1,2] or not hands[actor].any(func(n):return CURSE_EXHAUST.get(n,true))): return false
	if card in REPLAYS and (owner not in [-1,2] or echoes.get("replay_source","") not in X_CARDS or echoes.get("last_x",0)<=0): return false
	if card in CURSES or card in echoes.get("powers",{}): return false
	return energy>=card_cost(card,owner) and hp[actor]>health_cost(card) and (card!="발도" or not played)

static func exhausts(card) -> bool:
	if card in ["긴급 인양","돌파 명령","조명탄","비상 노질","집중 신호"]: return true
	return card in TACTICS or card in ["연막","배식","밑간","잽","각오","비상식량","투척","빈틈 만들기","순풍","처방"]

func exhaust_card(card):
	ashes.append(card)
	if contract_ready():
		echoes.contract_count=echoes.get("contract_count",0)+1
		enemy=maxi(0,enemy-3)
	if talent==31 and ashes.size()==1: draw(2,1)
	if talent==33: block[actor]+=1
	if ashes.size()==1 and echoes.get("gift","")=="돌아오는 단추": draw(actor,2,true)

func contract_ready() -> bool:
	return has_power("검은 계약") and echoes.get("contract_count",0)<3

func contract_triggers(card) -> bool:
	return contract_ready() and (exhausts(card) or card=="정리")

# Calculate from the current turn without consuming cards or advancing the RNG.
func attack_result(owner:int, card:String, finisher=null,play_number=-1,x=-1) -> Dictionary:
	if card in REPLAYS:
		if card=="기억의 파도": x=echoes.last_x
		finisher=card=="재점화"
		card=echoes.replay_source
	if x<0: x=energy
	if play_number<0: play_number=used+1
	if finisher==null: finisher=energy>0 and energy==card_cost(card,owner)
	var stats = CARDS[card]
	var count = stats[2]+(1 if card in ["연속 베기","연환권","살쾡이 연타"] and previous_attack else 0)
	if card in X_CARDS: count=x
	if card=="권총 사격" and finisher: count+=1
	if card=="쌍돛 연격" and previous_skill: count+=1
	var remaining = enemy
	var shield = maxi(0,armor-3) if card=="찌르기" else armor
	if card in ICE_ATTACKS and wet>0 and echoes.get("boss_resist",false):
		shield=maxi(0,shield-5)
	var total_hits = hits
	var bonus = power if owner==0 else (0 if owner==2 else lead)
	if hits==0:
		if fruit_of(actor)=="ember": bonus+=3
		if echoes.get("fruit_paths",{}).get(actor,"")=="power": bonus+=2
	bonus+=echoes.get("lesson_bonus",0)
	if owner==0 and card in SWORD_ATTACKS and echoes.has("lesson_sword"): bonus+=4
	bonus += meal_bonus
	var first = not echoes.has("talent_hit")
	match talent:
		0:
			if owner==0 and card in SWORD_ATTACKS and not echoes.has("talent_sword"): bonus+=2
		3:
			if owner==2 and echoes.get("talent_relay",false): bonus+=2
		5:
			if weapon_bonus[actor]==0 and echoes.get("homeblade",-1)!=actor: bonus+=2
		6:
			if first: shield=maxi(0,shield-4)
		8:
			if (x if card in X_CARDS else stats[0])>=2: bonus+=3
		9:
			if echoes.get("chase",false): bonus+=4
		10:
			if previous_attack: bonus+=1
		11:
			if turn==1 and hits==0: bonus+=2
		12:
			if hp[0]*2<=max_hp[0]: bonus+=3
		37:
			if first and owner==0 and living().size()==2: bonus+=2
		42:
			if owner not in [0,2] and not echoes.has("talent_ally"): bonus+=3
		46:
			if card in ICE_ATTACKS: bonus+=2
		47:
			if card in FIRE_ATTACKS: bonus+=2
		80:
			if mark>0: bonus+=3
		95:
			if first: bonus+=5
	if chapter==1:
		if birth==10 and owner not in [0,2] and not echoes.has("birth_hit"): bonus+=3
		if birth==18 and owner==2: bonus+=2
	if birth==26 and card=="속공": bonus+=1
	if echoes.get("homeblade",-1)==owner and card in SWORD_ATTACKS and not echoes.has("blade_used"): bonus+=3
	if card in FIRE_ATTACKS and oil>0: bonus+=6
	if card in FIRE_ATTACKS and echoes.get("gift","")=="불씨 통" and not echoes.has("gift_fire"): bonus+=4
	if card=="마무리 일격": bonus+=hits*2
	if card in ["베기","베기+"] and owner==0: bonus+=slash_bonus
	if hits==0:
		bonus+=weapon_bonus[actor]
		var weapon=echoes.get("conditional_weapons",{}).get(actor,"")
		if weapon!="": bonus+=preload("res://weapon_traits.gd").bonus(self,weapon,card,x)
	if card=="조준 사격" and mark>0: bonus+=6
	if card=="추격 베기" and weak>0: bonus+=5
	if card=="최후의 포성" and finisher: bonus+=8
	if card=="서릿발" and weak>0: bonus+=3
	if card=="반향타" and play_number==3: bonus+=7
	if card in LIGHTNING_ATTACKS and wet>0: bonus+=10 if fruit_of(actor)=="eel" else 6
	if card=="결산": bonus += mini(18,ashes.size()*3)
	if card=="방패 돌진": bonus += block[actor]
	for i in range(count):
		var raw = stats[1]+(2 if chapter>=4 else 0)
		if card=="추적 포화" and mark>0: raw+=3
		if i==0: raw += bonus+(2 if chapter>=2 else 0)
		if chapter==5 and total_hits==0: raw *= 2
		total_hits += 1
		if talent==74 and total_hits%3==0: raw+=2
		if chapter>=3 and total_hits%3==0: raw += 5
		if vulnerable: raw = floori(raw*1.5)
		if card=="관통탄" or (total_hits==1 and has_haki(actor,"무장색")):
			remaining = maxi(0,remaining-raw)
		else:
			remaining = maxi(0,remaining-maxi(0,raw-shield))
			shield = maxi(0,shield-raw)
	if hits<3 and total_hits>=3 and has_power("집중 포화"): remaining=maxi(0,remaining-5)
	if talent==13 and finisher and count>0: remaining=maxi(0,remaining-4)
	if card in ["독침","독병"] and "sick" in echoes: remaining=maxi(0,remaining-3)
	return {"health":remaining,"armor":shield,"hits":total_hits}

func preview_damage(owner:int, card:String) -> int:
	if finished() or owner not in [actor,2] or not CARDS.has(card):
		return 0
	if not can_play(card,owner): return 0
	var remaining=enemy
	if CARDS[card][1]>0 or card=="독병": remaining=attack_result(owner,card).health
	if contract_triggers(card): remaining=maxi(0,remaining-3)
	return enemy-remaining

func price(owner:int,index:int) -> int:
	var card=hands[owner][index]
	if card in X_CARDS or card in REPLAYS: return card_cost(card,owner)
	return maxi(0,card_cost(card,owner)-int(owner==actor and index in discounts))

func choice_options(owner:int,index:int) -> Array:
	var options = []
	if owner not in [actor,2] or index<0 or index>=hands[owner].size(): return options
	if owner==2:
		if hands[owner][index] in REPLAYS and can_play_at(owner,index):
			if has_meta("forecast"): return [[0,""]]
			var copy=hands[owner][index]
			var cost=price(owner,index)
			var count=cost if copy=="재점화" else echoes.last_x
			var guard_gain=preview_guard(owner,index)[actor]-block[actor]
			return [[0,"%s × %d · 에너지 %d 지불 · 피해 %d · 방어 +%d"%[echoes.replay_source,count,cost,preview_damage(owner,copy),guard_gain]]]
		if hands[owner][index]=="정리":
			for i in range(hands[actor].size()):
				var target_card=hands[actor][i]
				if CURSE_EXHAUST.get(target_card,true):
					options.append([i,"%d번째 · %s 소멸" % [i+1,target_card]])
		if hands[owner][index]=="작전 지시":
			for i in range(hands[actor].size()):
				options.append([i,"%d번째 · %s 버리기" % [i+1,hands[actor][i]]])
		return options
	match hands[owner][index]:
		"납도":
			for i in range(hands[actor].size()):
				var name = hands[actor][i]
				if CARDS[name][1]>0:
					options.append([i,"%d번째 · %s 버리기" % [i+1,name]])
		"기압 읽기":
			for i in range(mini(2,piles[actor].size())):
				options.append([i,"%s 뽑기" % piles[actor][-1-i]])
	return options

func can_play_at(owner:int,index:int) -> bool:
	if finished() or owner not in [actor,2] or index < 0 or index >= hands[owner].size():
		return false
	var card = hands[owner][index]
	if card in REPLAYS and (owner not in [-1,2] or echoes.get("replay_source","") not in X_CARDS or echoes.get("last_x",0)<=0): return false
	if card in CURSES or card in echoes.get("powers",{}): return false
	if card in ["붕대","호위","야식","간식","엄호","엄호+","보호 붕대","긴급 수술","응급 봉합","응급처치"] and target not in living(): return false
	if card=="정리" and owner!=2: return false
	if card in ["납도","작전 지시","정리"] and choice_options(owner,index).is_empty(): return false
	if card in TACTICS and owner!=actor: return false
	return price(owner,index)<=energy and hp[actor]>health_cost(card) and (card!="발도" or not played)

func remove_slot(owner:int,index:int):
	hands[owner].pop_at(index)
	if owner!=actor: return
	if echoes.get("borrowed",-1)==index: echoes.erase("borrowed")
	elif echoes.get("borrowed",-1)>index: echoes.borrowed-=1
	for slots in [discounts,retained]:
		slots.erase(index)
		for j in range(slots.size()):
			if slots[j]>index: slots[j]-=1

func play(owner:int, index:int, choice:int=-1):
	if not can_play_at(owner,index): return
	var options = choice_options(owner,index)
	if choice==-1 and not options.is_empty(): choice=options[0][0]
	if choice!=-1 and not options.any(func(option): return option[0]==choice): return
	var card = hands[owner][index]
	var stats = CARDS[card]
	var source=source_deck(owner,index)
	var paid=price(owner,index)
	var hp_before_card=enemy
	var trigger=Signatures.active(self,card,paid)
	energy-=paid
	var original=card
	var magnitude=paid
	if card in X_CARDS:
		echoes.last_x=paid
		echoes.replay_source=card
	elif card in REPLAYS:
		if card=="기억의 파도": magnitude=echoes.last_x
		card=echoes.replay_source
		echoes.last_x=magnitude
		echoes.erase("replay_source")
	var finisher=paid>0 and energy==0
	if talent==77 and finisher and not echoes.has("finisher_used"):
		echoes.finisher_used=true
		echoes.finisher_energy=true
	if owner==2 and card not in X_CARDS and echoes.get("gift","")=="별빛 유리병": echoes.gift_bottle=true
	if trait_discount(card)>0: echoes.talent_discount=true
	hp[actor] -= health_cost(card)
	played = true
	if talent==61 and card=="붕대" and target==0: echoes.get("ailments",{}).erase("출혈")
	CrewStatus.on_play(self)
	if not echoes.has("plays"): echoes.plays={}
	echoes.plays[original]=echoes.plays.get(original,0)+1
	used += 1
	remove_slot(owner,index)
	if talent==30 and actor==0 and hp[0]<=10 and hp[0]+health_cost(card)>10: draw(actor,2)
	match card:
		"파도 가르기":
			if wet>0: draw(actor,1,true)
		"돌파 명령":
			mark=2
			vulnerable=true
		"조명탄":
			if mark>0: draw(actor,1,true)
			mark=2
		"비상 노질":
			if previous_attack: energy+=1
		"집중 신호":
			draw(actor,2,true)
			if hits>=3: energy+=1
		"물통":
			wet=2
			if "water" in echoes: draw(actor,1,true)
		"연막": weak=1
		"붕대","긴급 수술","응급 봉합","응급처치","특제 정식","간식":
			var team=card=="특제 정식"
			recover(living() if team else [target],heal_amount(card,finisher),team,owner)
		"정리":
			var removed=hands[actor][choice]
			remove_slot(actor,choice)
			exhaust_card(removed)
			draw(actor,1,true)
		"작전 지시":
			discard[source_deck(actor,choice)].append(hands[actor][choice])
			remove_slot(actor,choice)
			draw(actor,2 if "order" in echoes else 1,true)
		"진단","장전":
			var slot=hands[actor].size()
			draw(actor,1,true)
			if hands[actor].size()>slot:
				var drawn=hands[actor][slot]
				if card=="진단" and drawn in ["간식","특제 정식","야식","긴급 수술","응급 봉합","응급처치"]: discounts.append(slot)
				if card=="장전" and CARDS[drawn][1]>0: retained.append(slot)
		"기압 읽기":
			if choice==1:
				var top=piles[actor][-1]
				piles[actor][-1]=piles[actor][-2]
				piles[actor][-2]=top
			draw(actor,1,true)
		"납도":
			var slot=choice-1 if choice>index else choice
			discard[source_deck(actor,slot)].append(hands[actor][slot])
			remove_slot(actor,slot)
			draw(actor,2,true)
		"비구름","물대포","밀물 강타": wet=2
		"돌풍":
			if wet>0: weak=1
		"순풍":
			if previous_skill: energy+=1
		"폭풍의 눈":
			if wet>0: energy+=1
		"표식탄": mark=2
		"칼등치기": reduction=2
		"처방": healing_bonus=maxi(healing_bonus,3)
		"배식": serving=4
		"야식": supper.append(target)
		"밑간":
			oil=3
			draw(actor,1,true)
		"견제":
			if plan()[1]>0: block[actor]+=4+int(birth==27)-2*int(talent==94)
		"파고들기":
			if previous_attack: block[actor]+=4-2*int(talent==94)
		"각오":
			energy += 2
		"비상식량":
			draw(actor,1,true)
		"속공":
			draw(actor,1,true)
			if owner==0 and "speed" in echoes: block[actor]+=3
		"파도 방벽": draw(actor,3,true,"guard")
		"긴급 인양": draw(actor,3,true,"discard")
		"전투 준비": draw(actor,3,true)
		"투척":
			if used==3: draw(2,1,true)
		"빈틈 만들기": vulnerable=true
		"갑각 방벽": counter[actor]=3
		"안개 장막": weak=maxi(weak,1)
		"흘리기": counter[actor]=6 if owner==0 and "parry" in echoes else 3
		"받아넘기기": counter[actor]=4
	if stats[1]>0:
		var result = attack_result(owner,card,finisher,used,magnitude)
		block[actor]+=attack_guard(card,magnitude,result.hits)
		if card=="급강하" and mark>0: draw(actor,1,true)
		if talent==9: echoes.erase("chase")
		if echoes.get("gift","")=="낚싯바늘" and not echoes.has("gift_hook"):
			echoes.gift_hook=true
			echoes.bleed=1
		if card in ICE_ATTACKS and wet>0:
			wet=0
			if echoes.get("boss_resist",false):
				weak=maxi(weak,1)
			else:
				echoes.frozen=1
				if echoes.get("gift","")=="서리 핀" and not echoes.has("gift_frost"):
					echoes.gift_frost=true
					block[actor]+=6
		echoes.erase("lesson_bonus")
		if owner==0 and card in SWORD_ATTACKS: echoes.erase("lesson_sword")
		if card in FIRE_ATTACKS and echoes.get("gift","")=="불씨 통": echoes.gift_fire=true
		if talent==3 and owner==2: echoes.erase("talent_relay")
		if talent==0 and owner==0 and card in SWORD_ATTACKS: echoes.talent_sword=true
		if talent==7 and not echoes.has("talent_hit"): weak=maxi(weak,1)
		if talent in [6,7,37,95]: echoes.talent_hit=true
		if talent==42 and owner not in [0,2]: echoes.talent_ally=true
		if talent==45 and wet>0 and card in LIGHTNING_ATTACKS: block[actor]+=3
		if birth==10 and chapter==1 and owner not in [0,2]: echoes.birth_hit=true
		if echoes.get("homeblade",-1)==owner and card in SWORD_ATTACKS: echoes.blade_used=true
		if card in LIGHTNING_ATTACKS: wet=0
		meal_bonus=0
		if card in FIRE_ATTACKS: oil=0
		if hits<3 and result.hits>=3 and has_power("칼날 춤"): draw(actor,1,true)
		if mark>0 and has_power("조준경") and not echoes.has("scope_used"):
			echoes.scope_used=true
			energy+=1
		if card in FIRE_ATTACKS and has_power("화덕") and echoes.get("hearth_count",0)<2:
			echoes.hearth_count=echoes.get("hearth_count",0)+1
			var patient=0
			for k in living():
				if hp[k]<hp[patient]: patient=k
			hp[patient]=mini(max_hp[patient],hp[patient]+2)
		echoes.last_attack_loss=enemy-result.health
		enemy = result.health
		if card=="마무리" and enemy<=0: energy+=mini(1,paid)
		armor = result.armor
		if hits==0:
			match fruit_of(actor):
				"lynx": energy+=1
				"tide": wet=2
				"hawk": mark=maxi(mark,2)
		hits = result.hits
	if card in ["쇠약 가루","메스"]: echoes.sick=2
	if card in ["독침","독병"]:
		if card=="독병": enemy=attack_result(owner,card,finisher).health
		echoes.erase("sick")
		var duration=2 if card=="독침" else 3
		if talent==48 and not echoes.has("talent_poison"):
			duration+=1
			echoes.talent_poison=true
		echoes.poison=maxi(duration,echoes.get("poison",0))
		if has_power("격리") and not echoes.has("isolation_used"):
			echoes.isolation_used=true
			weak=maxi(weak,1)
	previous_attack = stats[1]>0
	if card in ["납도","작전 지시"] and has_power("예비 동력") and not echoes.has("reserve_used"):
		echoes.reserve_used=true
		energy+=1
	if talent==25 and card in ["납도","작전 지시"] and not echoes.has("talent_discard"):
		echoes.talent_discard=true
		energy+=1
	if talent==83 or (talent==26 and used==3):
		var category=category_of(card)
		if talent==26 and category=="기술": draw(actor,1)
		if talent==83:
			if not echoes.has("talent_types"): echoes.talent_types=[]
			# Preserve category codes stored in existing mid-turn saves.
			var code={"공격":"attack","방어":"guard","전술":"tactic","기술":"skill","지속":"power"}[category]
			if code not in echoes.talent_types: echoes.talent_types.append(code)
	previous_skill = category_of(card)=="기술"
	echoes.previous_tactic=category_of(card)=="전술"
	if stats[3]>0:
		var defense=guard_result(owner,card,hp,used)
		if defense.draw: draw(actor,1,true)
		for k in living(): block[k]+=defense.block[k]-defense.before[k]
		if defense.guard_used: echoes.talent_guard=true
		if defense.cover_used: echoes.talent_cover=true
	if trigger: Signatures.apply(self,card,owner)
	if stats[3]>0 and fruit_of(actor)=="resin" and not echoes.has("resin_used"):
		echoes.resin_used=true
		oil=3
	if used==3 and fruit_of(actor)=="echo": energy+=1
	if card in POWERS:
		if not echoes.has("powers"): echoes.powers={}
		echoes.powers[card]=actor if POWERS[card] else -1
	elif exhausts(card):
		exhaust_card(card)
	else:
		discard[source].append(original)
	if talent==29 and owner==2 and not echoes.has("talent_common"):
		echoes.talent_common=true
		draw(actor,1)
	if previous_skill and echoes.get("gift","")=="투명한 피리" and not echoes.has("gift_flute"):
		echoes.gift_flute=true
		draw(actor,1,true)

	preload("res://relic_relay.gd").after(self,owner)
	echoes.previous_shared=owner==2
	if card not in POWERS: RolePowers.after(self,owner,card)
	if stats[1]>0: Support.attack(self)
	if not has_meta("forecast"):
		if not echoes.has("turn_cards"): echoes.turn_cards={}
		if not echoes.turn_cards.has(turn): echoes.turn_cards[turn]=[]
		echoes.turn_cards[turn].append(original)
		if not echoes.has("turn_damage"): echoes.turn_damage={}
		echoes.turn_damage[turn]=echoes.turn_damage.get(turn,0)+maxi(0,hp_before_card-maxi(0,enemy))

func attack_guard(card:String,paid:int,total_hits:int) -> int:
	var amount=3*paid if card=="철벽 돌파" else 0
	if talent==75 and hits==0 and (paid if card in X_CARDS else CARDS[card][0])>=2: amount+=3
	if hits<3 and total_hits>=3 and (card=="연환권" or has_specialist("연환권")): amount+=3
	if fruit_of(actor)=="frost" and wet>0: amount+=3
	return amount

func has_guard_power():
	for key in echoes.get("powers",{}):
		if key not in RolePowers.ids or not has_power(key) or key in echoes.get("fired",[]): continue
		if RolePowers.ROWS[RolePowers.ids[key]][3] in ["team","shield","heal"]: return true
	return false

func preview_guard(owner:int,index:int) -> Array:
	if owner<0 or owner>=hands.size() or not can_play_at(owner,index): return []
	var card=hands[owner][index]
	var knot="쌍매듭 끈" in echoes.get("relay_relics",[]) and not echoes.has("switches") and echoes.get("previous_shared",owner==2)!=(owner==2)
	if knot or (has_guard_power() and card not in POWERS):
		var copy=forecast_copy()
		copy.play(owner,index)
		if copy.block!=block or card in X_CARDS or card in REPLAYS or CARDS[card][3]>0:
			return copy.block
		return []
	if card in X_CARDS or card in REPLAYS:
		var after=block.duplicate()
		var resolved=echoes.replay_source if card in REPLAYS else card
		var magnitude=echoes.last_x if card=="기억의 파도" else price(owner,index)
		after[actor]+=attack_guard(resolved,magnitude,attack_result(owner,card).hits)
		return after
	var spec=Signatures.specs.get(card,[])
	var trigger=not spec.is_empty() and Signatures.active(self,card,price(owner,index))
	var extra=trigger and spec[6] in ["shield","team"]
	var overflow=trigger and spec[6]=="heal" and has_specialist("긴급 수술")
	var bonus=0
	if CARDS[card][1]>0:
		bonus=attack_guard(card,price(owner,index),attack_result(owner,card).hits)
		if talent==45 and wet>0 and card in LIGHTNING_ATTACKS: bonus+=3
	if CARDS[card][3]<=0 and not extra and not overflow and bonus==0: return []
	var health=hp.duplicate()
	if CrewStatus.bleeds_on_play(self): health[0]-=1
	var forecast=guard_result(owner,card,health,used+1) if CARDS[card][3]>0 else {"block":block.duplicate(),"cover_used":false}
	forecast.block[actor]+=bonus
	if overflow:
		var patient=0
		for ally in living():
			if health[ally]<health[patient]: patient=ally
		var recovery=recovery_result([patient],spec[7],false,owner,health)
		forecast.block[patient]+=recovery.block[patient]-block[patient]
	if extra:
		for k in living():
			if k==actor or spec[6]=="team": add_guard(forecast,owner,k,spec[7])
	return forecast.block

func guard_result(owner:int,card:String,health:Array,play_number:int) -> Dictionary:
	var result={"before":block.duplicate(),"block":block.duplicate(),"guard_used":false,"cover_used":false,"draw":false}
	var defense=CARDS[card][3]
	if defense>0:
		if talent==14 and not echoes.has("talent_guard"):
			defense+=3
			result.guard_used=true
		if talent==17 and health[0]*2<=max_hp[0]: defense+=2
	if card=="나란히 막기":
		for k in living(): add_guard(result,owner,k,defense+(3 if weak>0 else 0))
	elif card in ["공동 방어","공동 방어+"]:
		if talent==41: result.block[actor]+=3
		for k in living():
			add_guard(result,owner,k,defense+int(birth==25)+(1 if owner==2 and "team" in echoes else 0))
	else:
		var recipient = target if card in ["엄호","엄호+","보호 붕대","호위"] else actor
		if card in ["응급 이송","구조 밧줄"]:
			recipient = 0
			for k in living():
				if health[k]<health[recipient]: recipient=k
		var amount = defense+(guard if owner==0 else 0)
		if card=="닻 내리기" and play_number==1: amount+=4
		if card=="수지 갑옷" and oil>0: amount+=4
		if card=="구조 밧줄" and health[recipient]<max_hp[recipient]: result.draw=true
		if (birth==8 and card=="버티기") or (birth==24 and card=="흘리기") or (birth==29 and card=="호위"):
			amount+=1
		if card=="호위" and owner==0 and "escort" in echoes: amount+=3
		if card in ["엄호","엄호+"] and owner==2: amount+=cover_bonus
		if card=="풍벽" and wet>0: amount+=2
		if card=="보호 붕대" and health[target]<max_hp[target]: amount+=3
		if card=="긴급 회피" and plan()[0] in [actor,2] and plan()[1]>0: amount+=4
		add_guard(result,owner,recipient,amount)
	return result

func add_guard(result,owner,recipient,amount):
	if talent==2 and owner==0 and recipient!=0 and not echoes.has("talent_cover") and not result.cover_used:
		amount+=3
		result.cover_used=true
	result.block[recipient]+=maxi(0,amount-2*int(talent==94))

func grant_defense(owner,recipient,amount):
	var result={"block":block,"cover_used":false}
	add_guard(result,owner,recipient,amount)
	if result.cover_used: echoes.talent_cover=true

func can_disable_cannon() -> bool:
	return kind=="포격" and turn%3==0 and not cannon_disabled and not finished() and energy>=2 and not echoes.has("frozen")

func disable_cannon():
	if can_disable_cannon():
		energy-=2
		cannon_disabled=true

func ascension_damage() -> int:
	var tier=echoes.get("ascension",0)
	if tier>=3 and echoes.get("boss_resist",false):
		return 3 if tier>=6 and turn%3==0 else 1
	return int(tier>=2 and chapter>=2 and kind=="전투")

func ascension_sweep() -> bool:
	return chapter>=2 and echoes.get("ascension",0)>=9 and echoes.get("boss_resist",false)

static func basic_rules(card:String) -> Array:
	var rules=[]
	if card in LIGHTNING_ATTACKS or card in ICE_ATTACKS or card in ["돌풍","풍벽"]: rules.append("wet")
	if card in ["추격 베기","서릿발","나란히 막기"]: rules.append("weak")
	if card in FIRE_ATTACKS or card=="수지 갑옷": rules.append("oil")
	if card in ["독침","독병"]: rules.append("sick")
	if card in ["조준 사격","추적 포화","급강하"]: rules.append("marked")
	return rules

func condition_ready(rule:String) -> bool:
	match rule:
		"wet": return wet>0
		"weak": return weak>0
		"oil": return oil>0
		"marked": return mark>0
		"exposed": return vulnerable
		"sick": return echoes.get("sick",0)>0
	return false

static func shop_links(decks:Array,setup:String) -> PackedStringArray:
	var links=PackedStringArray()
	var rule=Signatures.SETUPS.get(setup,"")
	if rule=="": return links
	for deck in decks:
		for card in deck:
			if card in links: continue
			var spec=Signatures.specs.get(card,[])
			var condition="marked" if rule=="mark" else rule
			if condition in basic_rules(card) or (not spec.is_empty() and spec[5]==condition): links.append(card)
	return links

static func recruit_links(personal:Array,shared:Array,card:String) -> String:
	var sources=PackedStringArray()
	for deck in [personal,shared]:
		for setup in deck:
			if setup==card or setup not in Signatures.SETUPS: continue
			if card not in shop_links([[card]],setup): continue
			var source=("개인 " if is_same(deck,personal) else "공용 ")+setup
			if source not in sources: sources.append(source)
	var result=[]
	if sources.size()>0: result.append("먼저 사용 · "+", ".join(sources))
	var targets=shop_links([personal,shared],card)
	if targets.size()>0: result.append("이후 연계 · "+", ".join(targets))
	return "    /    ".join(result)

func chain_plan(owner:int,index:int,with_outcome:bool=false) -> Dictionary:
	if owner not in [actor,2] or index not in range(hands[owner].size()): return {}
	var card=hands[owner][index]
	var rules=[Signatures.specs[card][5]] if card in Signatures.specs else basic_rules(card)
	var best={}
	for rule in rules:
		if rule not in ["exposed","wet","weak","oil","marked","sick"] or condition_ready(rule): continue
		var plan=_setup_plan(owner,index,card,rule,with_outcome)
		if not plan.is_empty() and (best.is_empty() or plan.shortfall<best.shortfall): best=plan
	return best

func _setup_plan(owner,index,card,rule,with_outcome) -> Dictionary:
	var needed="mark" if rule=="marked" else rule
	var best={}
	for source in [actor,2]:
		for j in range(hands[source].size()):
			if source==owner and j==index: continue
			var name=hands[source][j]
			var matches=Signatures.SETUPS.get(name)==needed or (name=="돌풍" and wet>0 and rule=="weak")
			if not matches and name in Signatures.specs and Signatures.specs[name][6]==needed:
				matches=Signatures.active(self,name,price(source,j))
			if not matches or not can_play_at(source,j): continue
			var copy=forecast_copy()
			copy.set_meta("count_private",0)
			copy.play(source,j)
			if copy.get_meta("count_private")>0 and ("빚 독촉" in piles[actor] or "빚 독촉" in discard[actor]): continue
			var slot=index-int(source==owner and j<index)
			if copy.finished() or slot>=copy.hands[owner].size() or copy.hands[owner][slot]!=card: continue
			var cost=copy.price(owner,slot)
			if not copy.condition_ready(rule): continue
			var gap=maxi(0,cost-copy.energy)
			copy.energy+=gap
			if not copy.can_play_at(owner,slot): continue
			if best.is_empty() or gap<best.shortfall:
				best={"owner":source,"index":j,"shortfall":gap}
				if gap==0:
					if with_outcome:
						copy.play(owner,slot)
						var uncertain=copy.get_meta("count_private")>0 and ("빚 독촉" in piles[actor] or "빚 독촉" in discard[actor])
						if not uncertain:
							best.damage=maxi(0,enemy-copy.enemy)
							best.energy=copy.energy
							if rule=="sick" and not copy.finished(): best.poison=copy.echoes.get("poison",0)
							best.ending=copy._forecast_end()
					return best
	return best

func chain_gap(card:String) -> String:
	if card not in Signatures.specs or Signatures.active(self,card,0): return ""
	var rule=Signatures.specs[card][5]
	match rule:
		"chain","many_hits": return "%d타 더 적중시키세요."%((2 if rule=="chain" else 4)-hits)
		"shared_hand": return "공용 손패가 %d장 더 필요합니다."%(2-hands[2].size())
		"third","fifth":
			if rule=="third" and used>2: return "이번 턴의 세 번째 사용 기회가 지났습니다."
			return "먼저 카드 %d장을 더 사용하세요."%((2 if rule=="third" else 4)-used)
		"open": return "이번 턴의 첫 카드 기회가 지났습니다."
		"early": return "이번 전투의 초반 연계 기회가 지났습니다."
		"late": return "%d턴 뒤부터 가능합니다."%(4-turn)
		"full": return "손패가 %d장 더 필요합니다."%(7-hands[actor].size()-hands[2].size())
		"low_hand": return "손패를 %d장 더 줄이세요."%(hands[actor].size()+hands[2].size()-3)
		"wounded_foe": return "적 체력을 %d 더 줄이세요."%(enemy-floori(enemy_max*0.5)) if enemy_max>0 else ""
		"after_shared": return "직전에 공용 카드를 사용하세요."
		"after_personal": return "직전에 개인 카드를 사용하세요."
	return ""

func child_pattern() -> String:
	if chapter!=1 or boss<0 or boss>=PATTERNS.size(): return ""
	var steps=PackedStringArray()
	for i in range(3):
		var a=PATTERNS[boss][i]
		var label="공격 없음"
		if a[1]>0:
			var target=["선장","동료","전원"][a[0]]
			if a[0]==1 and companion_target(3)==0: target="선장"
			label=target+" "+str(a[2])
			if a[1]>1: label+="×"+str(a[1])
		elif boss==3: label="방어 +5"
		steps.append(("▶ " if i==(turn-1)%3 else "")+label)
	return "기본 3턴 주기   "+" → ".join(steps)

func intent_detail() -> String:
	var parts = []
	if echoes.get("ascension",0)>0 and not echoes.has("frozen"):
		if ascension_damage()>0 and base_plan()[1]>0:
			parts.append("승천 · 타격당 +%d 적용" % ascension_damage())
		if kind=="강적" and echoes.ascension>=8:
			parts.append("승천 · 다음 턴 적 방어 %d" % enemy_guard_gain())
		if ascension_sweep():
			var wait=(4-turn%4)%4
			parts.append("승천 · 이번 턴 전원 공격" if wait==0 else "승천 · %d턴 뒤 전원 공격" % wait)
	if has_power("잔향"): parts.append("잔향 · 남은 %d회" % (2-echoes.get("echo_used",0)))
	if "fruits" in echoes:
		if hits==0:
			match fruit_of(actor):
				"ember": parts.append("첫 타격 +3")
				"lynx": parts.append("첫 공격 후 에너지 +1")
				"tide": parts.append("첫 공격 후 젖음 2턴")
				"hawk": parts.append("첫 공격 후 표식 2턴")
			if echoes.get("fruit_paths",{}).get(actor,"")=="power": parts.append("열매 강화 · 첫 타격 +2")
		match fruit_of(actor):
			"frost":
				if wet>0: parts.append("젖은 적 공격 시 방어 +3")
			"resin":
				if not echoes.has("resin_used"): parts.append("첫 방어 카드 후 기름 3턴")
			"eel":
				if wet>0: parts.append("번개 첫 타격 +4")
			"echo":
				if used<3: parts.append("세 번째 카드 후 에너지 +1")
		var incoming=before_dodge()
		for k in living():
			if incoming[0] in [k,2] and incoming[1]>0 and incoming[2]>0 and mist_ready(k) and not will_dodge(k,incoming):
				var who="선장" if k==0 else "동료 %d" % (k if k==1 else k-1)
				parts.append("%s 안개 · 첫 피격 피해 %d" % [who,maxi(0,incoming[2]-6)])
	if echoes.get("boss_resist",false): parts.append("보스 빙결 저항 · 타격 전 방어 −5 · 약화 1턴")
	if hits==0 and has_haki(actor,"무장색"): parts.append("무장색 · 첫 타격 방어 무시")
	if has_conqueror(): parts.append("패왕색 · 적 공격 및 방어 획득 −2")
	if "haki" in echoes:
		for k in living():
			if will_dodge(k):
				var who="선장" if k==0 else "동료 %d" % (k if k==1 else k-1)
				parts.append("%s 견문색 회피%s" % [who," · 다음 턴 방어 +4" if talent==21 else ""])
	if "frozen" in echoes: parts.append("빙결 · 행동 불가")
	if "sick" in echoes: parts.append("병약 %d턴" % echoes.sick)
	if "poison" in echoes: parts.append("중독 3 × %d턴" % echoes.poison)
	if "bleed" in echoes: parts.append("출혈 2 × %d턴" % echoes.bleed)
	if "lesson_bonus" in echoes: parts.append("다음 공격 +%d" % echoes.lesson_bonus)
	if "lesson_sword" in echoes: parts.append("선장 검술 +4")
	if "lesson_counter" in echoes: parts.append("선장 반격 6")
	if meal_bonus>0: parts.append("다음 공격 +%d" % meal_bonus)
	if oil>0: parts.append("기름 %d" % oil)
	if wet>0: parts.append("젖음 %d" % wet)
	if mark>0: parts.append("표식 %d" % mark)
	if weak>0: parts.append("약화 %d" % weak)
	var special = special_detail()
	if special!="": parts.append(special)
	return " · ".join(parts)

func special_detail() -> String:
	if "frozen" in echoes and kind!="갈증": return ""
	var wait = (3-turn%3)%3
	if chapter==5:
		match kind:
			"폭풍핵": return "폭풍핵 · %d회 연속 공격" % base_plan()[1]
			"산호성": return "산호성 · 다음 턴 적 방어 %d" % enemy_guard_gain()
			"검은달":
				var until=(5-turn%3)%3
				return "검은달 · 행동 후 선장 체력 −5 (최소 1)" if until==0 else "%d턴 뒤 검은달 · 선장 체력 −5" % until
			"백야": return "백야 · 행동 후 적 체력 16 회복" if wait==0 else "%d턴 뒤 백야 · 적 체력 16 회복" % wait
	match kind:
		"갈증": return "갈증 · 회복량 −2"
		"분신 방어": return "다음 턴 적 방어 %d" % enemy_guard_gain()
		"흡수": return "행동 후 적 체력 5 회복"
		"한파": return "한파 · 전원 공격" if turn%3==2 else "두 번째 턴 한파"
		"연격": return "연격 · 3회 공격" if turn%3==2 else "두 번째 턴 연격"
		"광역": return "전원 공격" if wait==0 else "%d턴 뒤 전원 공격" % wait
		"강공": return "강공 · 피해 +5 적용" if wait==0 else "%d턴 뒤 강공" % wait
		"낙뢰": return "낙뢰 · 피해 +5 적용" if wait==0 else "%d턴 뒤 낙뢰" % wait
		"독무": return "독무 · 선장 체력 −3 (최소 1)" if wait==0 else "%d턴 뒤 독무" % wait
		"포격":
			if wait>0: return "%d턴 뒤 포격" % wait
			return "이번 포격 약화" if cannon_disabled else "포격 · 에너지 2로 약화"
	return ""

func has_haki(owner:int, name:String) -> bool:
	return name in echoes.get("haki",{}).get(owner,[])

func has_conqueror() -> bool:
	if "haki" in echoes:
		for k in living():
			if has_haki(k,"패왕색"): return true
	return false

func enemy_guard_gain() -> int:
	if "frozen" in echoes: return 0
	return base_guard_gain()+Support.armor(self)

func base_guard_gain() -> int:
	if kind=="강적" and echoes.get("ascension",0)>=8: return 2 if has_conqueror() else 4
	if chapter==5 and kind=="산호성": return 8 if has_conqueror() else 10
	if (boss==3 and turn%3==1) or kind=="분신 방어":
		return 3 if has_conqueror() else 5
	return 0

func will_dodge(k:int, action:Array=[]) -> bool:
	if not has_haki(k,"견문색") or k not in living() or k in echoes.get("dodged",[]): return false
	if action.is_empty(): action=before_dodge()
	return action[0] in [k,2] and action[1]==1 and dodge_threshold(action)

# Breaking a part must not turn a previously avoidable hit into a forced hit.
func dodge_threshold(action:Array) -> bool:
	return action[2]>=10 or (echoes.get("part_hp",-1)==0 and action[2]>=8)

func mist_ready(k:int) -> bool:
	return fruit_of(k)=="mist" and k not in echoes.get("mist_spent",[])

func plan() -> Array:
	var action=before_dodge()
	if "haki" in echoes and action[1]==1 and dodge_threshold(action):
		var targets=living() if action[0]==2 else [action[0]]
		if targets.all(func(k): return will_dodge(k,action)): action[2]=0
	if action[1]==1 and action[0]!=2 and mist_ready(action[0]): action[2]=maxi(0,action[2]-6)
	return action

func before_dodge() -> Array:
	if "frozen" in echoes: return [0,0,0]
	var action = BossPhase.modify(self,base_plan())
	if action[1]>0:
		action[2]+=ascension_damage()
		if ascension_sweep() and turn%4==0: action[0]=2
	if "lesson_redirect" in echoes and action[0]!=2: action[0]=0
	if weak>0: action[2]=floori(action[2]*0.75)
	action[2]=maxi(0,action[2]-reduction-(2 if has_conqueror() else 0))
	return Parts.modify(self,action)

const HIDDEN_CYCLES={
	"폭풍핵":[[0,3,5],[1,3,6],[2,2,9]],
	"산호성":[[0,1,14],[1,1,16],[2,1,18]],
	"검은달":[[0,1,11],[2,1,12],[2,1,20]],
	"백야":[[0,1,15],[1,1,18],[2,1,21]]
}

func base_plan() -> Array:
	if kind=="재회전":
		match turn%3:
			1: return [0,1,8]
			2: return [companion_target(3),2,6]
			_: return [2,1,10]
	if chapter==5 and kind in HIDDEN_CYCLES:
		var action=HIDDEN_CYCLES[kind][(turn-1)%3].duplicate()
		if action[0]==1: action[0]=companion_target(3)
		return action
	if chapter>1:
		var phase = (turn-1)%3
		var damage = [[6,6,24],[8,10,14],[10,12,17],[12,15,20]][chapter-2][phase]
		var who = companion_target(3) if phase==1 else 0
		if phase==2 and (chapter>=4 or kind=="광역"): who=2
		if phase==1 and kind=="한파": who=2
		if chapter==2 and phase==2 and kind not in ["전투","강적","포격"]:
			damage=13
		if kind=="포격" and cannon_disabled and phase==2: damage=6
		if kind=="전투": damage = ceili(damage*0.55)
		if kind=="강적": damage = ceili(damage*0.8)
		if phase==2 and kind in ["강공","낙뢰"]: damage += 5
		if phase==1 and kind=="연격": return [who,3,ceili(damage*0.45)]
		return [who,1,damage]
	if boss < 0:
		return [companion_target(2) if turn%2==0 else 0,1,6+turn]
	var action = PATTERNS[boss][(turn-1)%3].duplicate()
	if action[0]==1: action[0]=companion_target(3)
	return action

func resolve_enemy() -> bool:
	if finished(): return false
	if talent==15: block[actor]+=3*energy
	if talent==23:
		for k in living():
			if block[k]>=10: block[k]+=2
	var prior_health=hp[0]
	CrewStatus.tick(self)
	if hp[actor]>0: hp[actor]=maxi(1,hp[actor]-2*hands[actor].count("빚 독촉"))
	if talent==83 and echoes.get("talent_types",[]).size()>=3: hp[0]=mini(max_hp[0],hp[0]+2)
	var action = before_dodge()
	var next_armor=enemy_guard_gain()
	var frozen=echoes.erase("frozen")
	for status in ["poison","bleed","sick"]:
		if not echoes.has(status): continue
		if status=="poison": enemy=maxi(0,enemy-3)
		if status=="bleed": enemy=maxi(0,enemy-2)
		echoes[status]-=1
		if echoes[status]<=0: echoes.erase(status)
	if enemy==0: return false
	for k in living():
		if hp[k]>0 and action[1]>0 and action[0] in [2,k]:
			if will_dodge(k,action):
				if not echoes.has("dodged"): echoes.dodged=[]
				echoes.dodged.append(k)
				if talent==21:
					if not echoes.has("dodge_guard"): echoes.dodge_guard=[]
					echoes.dodge_guard.append(k)
				continue
			if "first_guard" in echoes and action[2]>0:
				block[k]+=6
				echoes.erase("first_guard")
			var shield=block[k]
			var damage=0
			for i in range(action[1]):
				if hp[k]<=0 or (talent==16 and enemy<=0): break
				var incoming=action[2]
				if incoming>0 and mist_ready(k):
					if not echoes.has("mist_spent"): echoes.mist_spent=[]
					echoes.mist_spent.append(k)
					incoming=maxi(0,incoming-6)
				if talent in [18,95] and not echoes.has("talent_hurt") and incoming>0:
					incoming=maxi(0,incoming+(-3 if talent==18 else 2))
					echoes.talent_hurt=true
				if talent==19 and shield==0: incoming=maxi(0,incoming-1)
				if action[2]>0 and echoes.get("gift","")=="깃털 부채" and not echoes.has("gift_fan"):
					incoming=maxi(0,incoming-4)
					echoes.gift_fan=true
				var loss=maxi(0,incoming-shield)
				damage+=loss
				var before=hp[k]
				hp[k]=maxi(0,before-loss)
				shield=maxi(0,shield-incoming)
				if incoming<=0: continue
				match talent:
					16:
						if loss==0: enemy=maxi(0,enemy-2)
					22:
						echoes.talent_impacts=echoes.get("talent_impacts",0)+1
						if int(echoes.talent_impacts)%2==0: shield+=2
					35:
						if k!=0 and before*2>max_hp[k] and hp[k]*2<=max_hp[k] and not echoes.has("talent_saved"):
							shield+=4
							echoes.talent_saved=true
					57:
						if loss>0 and hp[k]>0 and not echoes.has("talent_heal"):
							hp[k]=mini(max_hp[k],hp[k]+3)
							echoes.talent_heal=true
			if k==0 and damage>0: CrewStatus.apply_hit(self)
			if counter[k] in [3,6] or (counter[k]==4 and damage==0):
				enemy = maxi(0,enemy-counter[k])
			if k==0 and action[2]>0 and echoes.erase("lesson_counter"):
				enemy=maxi(0,enemy-6)
			if talent==63 and hp[k]==0 and not echoes.has("talent_survive"):
				hp[k]=1
				echoes.talent_survive=true
	if not finished():
		BossPhase.advance(self)
		Support.advance(self)
	armor = next_armor
	if not frozen and not finished():
		if chapter==5 and kind=="검은달" and turn%3==2: hp[0]=maxi(1,hp[0]-5)
		if chapter==5 and kind=="백야" and turn%3==0 and enemy_max>0: enemy=mini(enemy_max,enemy+16)
		if kind=="독무" and turn%3==0: hp[0]=maxi(1,hp[0]-3)
		if kind=="흡수" and enemy_max>0: enemy=mini(enemy_max,enemy+5)
	if talent==30 and prior_health>10 and hp[0]<=10: echoes.talent_survival=true
	oil=maxi(0,oil-1)
	wet=maxi(0,wet-1)
	weak=maxi(0,weak-1)
	mark=maxi(0,mark-1)
	if action[1]>0: reduction=0
	if target not in living():
		target = 0
	return true

# Simulate only deterministic effects. Do not shuffle, roll or draw the next hand.
func forecast_copy():
	var forecast=get_script().new(null,[],[],[],true)
	for property in get_property_list():
		if not property.usage & PROPERTY_USAGE_SCRIPT_VARIABLE: continue
		var value=get(property.name)
		if value is Array or value is Dictionary: value=value.duplicate(true)
		forecast.set(property.name,value)
	forecast.set_meta("forecast",true)
	return forecast

func after_card(owner:int,index:int,choice:int=-1) -> Dictionary:
	if not can_play_at(owner,index): return {}
	var card=hands[owner][index]
	if choice!=-1 or card in ["납도","작전 지시","정리","기압 읽기"]:
		if not choice_options(owner,index).any(func(option): return option[0]==choice): return {}
	var copy=forecast_copy()
	copy.set_meta("count_private",0)
	copy.play(owner,index,choice)
	if not copy.finished():
		# Only the two revealed cards of 기압 읽기 are public before the draw.
		var drawn=copy.get_meta("count_private")
		var revealed=mini(2,piles[actor].size()) if card=="기압 읽기" else 0
		if drawn>revealed:
			if "빚 독촉" in piles[actor].slice(0,piles[actor].size()-revealed): return {}
			if drawn>piles[actor].size():
				if "빚 독촉" in discard[actor]: return {}
				if card=="작전 지시" and hands[actor][choice]=="빚 독촉": return {}
	return copy._forecast_end()

func _forecast_end() -> Dictionary:
	if not finished(): resolve_enemy()
	return {"health":hp,"enemy":enemy,"phase":echoes.get("phase",1)}

func preview_enemy() -> Dictionary:
	var forecast=forecast_copy()
	forecast.resolve_enemy()
	return {"health":forecast.hp,"enemy":forecast.enemy}

func end_turn():
	if not resolve_enemy(): return
	for i in range(hands[actor].size()):
		if i in retained: held[actor].append(hands[actor][i])
		else: discard[source_deck(actor,i)].append(hands[actor][i])
	echoes.erase("borrowed")
	retained.clear()
	discounts.clear()
	hands[actor].clear()
	if not finished():
		start_turn()

