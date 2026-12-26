extends RefCounted

# Ordered like Voyage.JOBS. Each choice pairs its visible promise with a reward.
const STORIES = [
	["거꾸로 흐르는 물길",
	"항해사가 빈 병을 바다에 띄웠다. 병이 파도를 거슬러 옆 포구로 흘러간다. “한 시간은 아끼겠는데요?”",
	["늦은 우편선을 대신해 편지를 나른다","gold",25],
	["남는 시간에 모두 낮잠을 잔다","heal",8]],
	["칼집에 남은 흠집",
	"검사가 칼집의 흠집을 엄지로 짚었다. “첫 대련 때 생겼어. 그때는 칼을 뽑기도 전에 졌지.”",
	["선장이 먼저 달려들어 발도를 연습시킨다","strength",1],
	["검사와 칼집으로 공격을 흘리는 법을 익힌다","defense",1]],
	["선의의 빈 진료표",
	"진료표에서 선의의 이름만 빠졌다. 선장이 빈칸을 가리키자 선의가 청진기를 내민다. “그럼 오늘은 누가 의사지?”",
	["선의를 첫 환자로 맞는다","owner",6],
	["서로의 맥을 짚고 전원 검진을 한다","heal",10]],
	["종을 울리는 탄환",
	"방파제 끝의 작은 종이 울리자 저격수가 씩 웃었다. “세 번 더 맞히면 상금이래. 아니면 선장도 한 발 쏴 볼래?”",
	["저격수에게 남은 세 발을 맡긴다","gold",30],
	["호흡을 멈추고 함께 조준한다","strength",1]],
	["냄비 바닥의 쪽지",
	"요리사가 낡은 냄비 밑에서 스승의 쪽지를 발견했다. ‘고된 날엔 제일 먼저 숟가락을 놓는 사람을 보렴.’",
	["늘 먼저 자리를 뜨던 선장에게 한 그릇 더 준다","captain",4],
	["설거지를 맡고 요리사도 식탁에 앉힌다","owner",7]],
	["파도 소리 나는 널판",
	"선목수가 남은 널판을 두드렸다. 낮고 긴 울림에 부두의 악기상이 고개를 내민다. “그거 한 장만 팔지 않겠소?”",
	["악기상에게 울림판을 깎아 준다","gold",25],
	["널판을 덧대 선장이 설 자리를 보강한다","defense",1]],
	["모래 위의 발자국",
	"격투가가 백사장에 두 줄의 발자국을 남겼다. “파도가 지우기 전에 내 보폭을 따라와 봐.”",
	["끝까지 따라가 선장의 지구력을 기른다","captain",4],
	["선두를 바꿔 격투가에게 긴 보폭을 가르친다","owner",6]]
]
const LABELS={
	"gold":"%d만 베리 획득","heal":"전원 체력 %d 회복",
	"strength":"공격력 +%d","defense":"선장 방어 카드 방어 +%d",
	"captain":"선장 최대·현재 체력 +%d","owner":"해당 동료 최대·현재 체력 +%d"
}

static func scene(role:int) -> Array:
	if role<0 or role>=STORIES.size(): return []
	var story=STORIES[role]
	var result=[story[0],story[1]]
	for option in story.slice(2):
		result.append(option[0]+"    ·    "+LABELS[option[1]]%option[2])
	return result

static func preview(t,owner:int,first:bool) -> Dictionary:
	if owner<=0 or owner==2 or owner>=t.roles.size() or owner>=t.health.size(): return {}
	var role=t.roles[owner]
	if role<0 or role>=STORIES.size(): return {}
	var result={"health":t.health.duplicate(),"maximum":t.maximum.duplicate(),"gold":t.gold,"strength":t.strength,"defense":t.defense}
	var reward=STORIES[role][2 if first else 3]
	var amount=reward[2]
	match reward[1]:
		"gold","strength","defense": result[reward[1]]+=amount
		"heal":
			for k in t.crew(): result.health[k]=mini(result.maximum[k],result.health[k]+amount)
		"owner","captain":
			var k=owner if reward[1]=="owner" else 0
			result.maximum[k]+=amount
			result.health[k]+=amount
	return result

static func apply(t,owner:int,first:bool) -> void:
	var result=preview(t,owner,first)
	if result.is_empty(): return
	t.health=result.health
	t.maximum=result.maximum
	t.gold=result.gold
	t.strength=result.strength
	t.defense=result.defense

const BASE_STORIES=preload("res://profile_stories_a.gd").DATA+preload("res://profile_stories_b.gd").DATA
const Directory=preload("res://crew_profiles.gd")
static var PROFILES=Directory.DATA
static var PERSONAL=build_stories()

static func build_stories():
	var rows=BASE_STORIES.duplicate()
	for row in Directory.EXTRA: rows.append(row.slice(4))
	return rows

static func personal(id:int) -> Array:
	if id not in range(PERSONAL.size()): return []
	var row=PERSONAL[id].slice(0,4)
	for i in [2,3]:
		var reward=STORIES[Directory.role(id)][i]
		row[i]+="    ·    "+LABELS[reward[1]]%reward[2]
	return row

static func endings(choices:Dictionary) -> Array:
	var lines=[]
	for id in choices:
		if not id is int or id not in range(PERSONAL.size()) or not choices[id] is bool: continue
		lines.append(PROFILES[id][0]+"    ·    "+PERSONAL[id][4 if choices[id] else 5])
	return lines
