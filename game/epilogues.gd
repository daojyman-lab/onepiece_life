extends RefCounted

# Stable archive IDs. The first matching story wins.
const STORIES = [
	["한밤의 종소리","백발의 선장은 아직도 썰물마다 손등의 낙인이 욱신거렸다. 그럴 때면 지팡이로 부두의 종을 세 번 쳤다. 마을 아이들은 안개 속에서 배가 돌아올 때 나는 소리라고 배웠다.","심해의 낙인을 지닌 채 귀환"],
	["빚 없는 아침","늙은 선장은 시장 한구석에 해묵은 계약서를 가져오면 찢어 주는 가게를 열었다. 첫 손님이 값을 묻자 그는 주전자에 물을 더 부었다. “차 한 잔 같이 마실 시간은 있소?”","상점에서 저주를 한 번 이상 해제"],
	["답장이 닿는 섬","노년의 선장은 어린 시절 살던 집 앞에 우편함을 달았다. 바다에서 다시 만난 이들이 보낸 편지로 금세 가득 찼다. 한 통씩 답장을 쓰다 보니 어느새 봄이 두 번 지났다.","인연 사건 두 건 이상 해결"],
	["빈 의자 하나","항구에 작은 국숫집을 낸 늙은 선장은 문가 한 자리를 늘 비워 두었다. 어느 비 오는 밤, 낯익은 목소리가 등 뒤에서 들렸다. “아직도 국물에 후추를 그렇게 많이 넣나?”","동료와 작별한 기록 보유"],
	["우리 집은 세 블록","나이 든 선장이 아침 산책을 나서면 한 집 건너 한 집에서 옛 동료가 손을 흔들었다. 저마다 차린 가게를 한 바퀴 돌고 나면 점심이었다. 오늘도 마지막 집에서 저녁 약속을 잡았다.","동료 세 명 이상과 귀환"],
	["손끝에 남은 기술","손이 떨리기 시작한 뒤로 선장은 부두에서 아이들을 가르쳤다. 첫 제자가 연습 끝에 자기만의 동작을 보여 준 날, 그는 낡은 수첩에 조심스레 제자의 이름과 동작을 그려 넣었다.","장착한 강화 카드 세 장 이상"],
	["만져도 되는 박물관","늙은 선장의 다락방은 섬에서 가장 작은 박물관이 되었다. 아이들이 진열장 앞에서 뒷짐을 지자 그는 유리문을 활짝 열었다. “이건 귀에 대고 흔들어 봐야 제맛이지.”","시작 선물을 포함해 유물 네 개 이상 보유"],
	["뱃삯은 한 푼","노선장은 남은 재산으로 섬들을 잇는 나룻배를 마련했다. 뱃삯은 딱 한 푼이었다. 주머니가 빈 아이를 만나면 그는 난간 밑에 늘 한 푼씩 떨어져 있다며 슬쩍 눈을 찡긋했다.","450만 베리 이상 보유"],
	["폭풍 대피소","은퇴한 선장은 절벽 아래에 태풍을 견딜 집을 지었다. 첫 폭풍이 지나간 아침, 마을 사람들은 처마 밑에서 코를 골며 자는 그를 발견했다. 안쪽 침대는 모두 표류자들 차지였다.","방어 성장치 6 이상"],
	["내일도 밀물","머리가 하얗게 센 선장은 고향 모래사장에 앉아 종이배를 접었다. 파도가 배를 다시 발치에 내려놓자 그가 웃었다. “그래, 오늘은 여기서 자고 가자.”","다른 결말 조건 없이 귀환"]
]

static func select(t) -> int:
	if t==null: return 9
	var decks=t.get("decks")
	if decks is Array and not decks.is_empty() and "심해의 낙인" in decks[0]: return 0
	var history=t.get("history")
	var parted=false
	if history is Array:
		for line in history:
			if str(line).begins_with("저주 해제 · "): return 1
			if str(line).ends_with("와 작별"): parted=true
	var journal=t.get("journal")
	if journal is Array and journal.size()>=2: return 2
	if parted: return 3
	# Slot 0 is the captain and slot 2 is the common deck.
	var roles=t.get("roles")
	if roles is Array and roles.size()>=5: return 4
	var upgraded=0
	if decks is Array:
		for deck in decks:
			for card in deck:
				if str(card).ends_with("+"): upgraded+=1
	if upgraded>=3: return 5
	var relics=t.get("relics")
	if relics is Array:
		var origin=t.get("life")
		var gift=origin.get("gift") if origin!=null else ""
		if relics.size()+int(gift!="" and gift not in relics)>=4: return 6
	if t.get("gold")!=null and t.get("gold")>=450: return 7
	if t.get("defense")!=null and t.get("defense")>=6: return 8
	return 9
