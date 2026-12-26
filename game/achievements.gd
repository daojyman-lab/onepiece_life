extends RefCounted

const HIDDEN="숨겨진 업적"

static func _row(category:String,title:String,hint:String,current:int,target:int) -> Dictionary:
	return {
		"category":category,"title":"???" if category==HIDDEN and current<target else title,
		"hint":hint,"current":clampi(current,0,target),"target":target
	}

static func evaluate(entries:Array) -> Array:
	var performers=preload("res://events.gd").collection(entries)
	var variants=0
	for paths in performers.values(): variants=maxi(variants,paths.size())
	var voyages=0
	var chapter=0
	var battles=0
	var bosses=0
	var crew=0
	var paired=0
	var upgrades=0
	var masters=0
	var reunions=0
	var promises=0
	var relics={}
	var fruits={}
	var gold=0
	var fortune=0
	var ascension=0
	var ascended_wins=0
	var barehanded=0
	var branded=0
	var wins=0
	var endings={}
	for entry in entries:
		if not entry is Dictionary or not entry.get("win") is bool: continue
		voyages+=1
		chapter=maxi(chapter,entry.get("chapter",0))
		battles+=entry.get("victories",[]).size()
		bosses+=entry.get("bosses",0)
		var roles=entry.get("roles",[])
		crew=maxi(crew,roles.size()-1-int(roles.size()>2))
		for id in entry.get("consumed",[]): fruits[id]=true
		var owners=entry.get("fruits",{})
		var haki=entry.get("haki",{})
		for owner in owners:
			fruits[owners[owner]]=true
			if not haki.get(owner,[]).is_empty(): paired=1
		for learned in haki.values(): masters=maxi(masters,learned.size())
		var enhanced=0
		var curse=false
		for deck in entry.get("decks",[]):
			for card in deck:
				if card.ends_with("+"): enhanced+=1
				if card=="심해의 낙인": curse=true
		upgrades=maxi(upgrades,enhanced)
		var meetings=entry.get("journal",[]).size()
		reunions+=meetings
		promises=maxi(promises,meetings)
		for relic in entry.get("relics",[]): relics[relic]=true
		gold=maxi(gold,entry.get("gold",0))
		fortune+=entry.get("gold",0)
		if not entry.win: continue
		wins+=1
		var id=int(entry.get("ending",-1))
		if id in range(10): endings[id]=true
		var tier=int(entry.get("ascension",0))
		ascension=maxi(ascension,tier)
		if tier>0: ascended_wins+=1
		var gear=entry.get("items",{}).get("gear",[])
		if not gear.is_empty() and gear.all(func(weapon): return weapon==""): barehanded=1
		if curse: branded=1
	return [
		_row("진행","첫 항해 일지","첫 인생 결산하기",voyages,1),
		_row("진행","먼 바다로","4장 도달하기",chapter,4),
		_row("전투","파도를 넘어","전투에서 누적 20승 달성하기",battles,20),
		_row("전투","다섯 번의 결전","장 보스 누적 5회 격파하기",bosses,5),
		_row("조합","북적이는 갑판","동료 3명과 함께 결산하기",crew,3),
		_row("조합","두 힘의 주인","한 인물에게 열매와 패기를 함께 갖추기",paired,1),
		_row("성장","단련의 흔적","한 인생의 최종 덱에 강화 카드 3장 넣기",upgrades,3),
		_row("성장","세 가지 기백","한 인물에게 패기 3종 가르치기",masters,3),
		_row("인연","다시 만난 날","재회 사건 1회 기록하기",reunions,1),
		_row("인연","이어진 약속","한 인생에서 재회 2회 기록하기",promises,2),
		_row("수집","유물 진열장","여러 인생에서 유물 5종 모으기",relics.size(),5),
		_row("수집","다섯 가지 맛","여러 인생에서 열매 5종 먹기",fruits.size(),5),
		_row("경제","두둑한 주머니","결산 때 베리 250 이상 보유하기",gold,250),
		_row("경제","천금의 기록","결산 잔액 합계 1,000 베리 모으기",fortune,1000),
		_row("특수 도전","거센 물살","승천 항해 1회 완주하기",ascended_wins,1),
		_row("특수 도전","폭풍의 정상","승천 10단계 완주하기",ascension,10),
		_row(HIDDEN,"맨손의 전설","마지막 전투에서 모두의 무기 칸을 비워 보세요.",barehanded,1),
		_row(HIDDEN,"낙인과 함께","지워지지 않는 저주를 덱에 품고 완주해 보세요.",branded,1),
		_row("엔딩","노년의 첫 장","첫 인생 완주하기",wins,1),
		_row("엔딩","열 갈래 삶","서로 다른 결말 10개 기록하기",endings.size(),10),
		_row("항구","단골 관객","여러 인생에 걸쳐 항구 공연자 7명과 각각 재회하기",performers.size(),7),
		_row("항구","네 갈래 추억","같은 공연자와의 두 선택을 바꿔 가며 노년의 회상 4종 모으기",variants,4)
	]

static func new_titles(previous:Array,entry:Dictionary) -> Array:
	var before=evaluate(previous)
	var after=evaluate(previous+[entry])
	var titles=[]
	for i in range(after.size()):
		if before[i].current<before[i].target and after[i].current==after[i].target:
			titles.append(after[i].title)
	return titles
