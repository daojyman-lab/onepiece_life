extends RefCounted

const MENTORS = {
	6:["포술 교관 · 젖은 심지","난사","화약 봉투","이번 턴 에너지 +1."],
	8:["결투가 · 흉터","연격","정면 승부","선장 체력 3 지불 후 이번 턴 에너지 +2."],
	10:["방패병 · 돌담","방패 돌진","둥근 방패","출전 전원 방어 +5."],
	14:["경비대장 · 순찰길","난사","뒤집은 탄띠","공용 카드 2장 뽑기."],
	15:["재단사 · 솔기","일점 돌파","약점 노출","적 취약 1턴."],
	0:["검사 · 갈라진 목검","연격","집중 베기","이번 턴 다음 선장 검술 첫 타격 +4."],
	1:["항해사 · 돌아오는 별","순풍","집결","동료의 뽑을 더미에서 1장을 골라 행동자의 손에 추가."],
	2:["호위병 · 한 걸음 앞","방패 돌진","대신 맞기","이번 적 턴의 다음 단일 공격을 선장에게 돌리고 선장에게 방어 6."],
	3:["사냥꾼 · 숨을 멈추는 순간","쌍격","조준 신호","적 표식 2턴과 다음 공격 첫 타격 +3."],
	4:["추적자 · 발자국","마무리 일격","막판 추격","적 체력이 절반 이하일 때 피해 9."],
	5:["기상 관측원 · 먹구름","낙뢰","비 부르기","적 젖음 2턴. 개인 카드 1장 뽑기."],
	7:["광부 · 깨진 바위","일점 돌파","장갑 파쇄","적 방어 전부 제거. 제거한 만큼 선장 방어 획득."],
	9:["전술가 · 빈 지도","순풍","작전 변경","이번 전투 재굴림 +1."],
	11:["극단장 · 가면","쌍격","눈속임","적 약화 2턴."],
	12:["약초꾼 · 푸른 잎","마무리 일격","비밀 약초","선택한 아군 체력 8 회복."],
	13:["등대지기 · 푸른 불꽃","낙뢰","벼락 전조","젖은 적에게 피해 12. 젖음 소모."],
	16:["검술 사범 · 거울","연격","칼날 되돌리기","선장 방어 +3. 다음 피격 때 반격 6."],
	17:["도선사 · 바람길","순풍","돛 접기","개인 카드 2장 뽑기."],
	18:["성문지기 · 빗장","방패 돌진","마지막 보루","선장 체력 절반 이하일 때 방어 14."],
	19:["악단장 · 첫 박자","쌍격","뱃고동","다음 한 번의 공격 첫 타격 +6."]
}
const FRIENDS = [
	["항해사","사라진 등대지기를 찾겠다며 혼자 노를 젓고 있다.","돌풍 · 비용 1, 적 전체 피해 4. 젖은 적에 약화 1턴.","함께 암초 너머로 수색하러 간다",0],
	["검사","빼앗긴 도장의 현판을 찾아 산길로 향한다.","난무 · 비용 1, 피해 2씩 3회.","산적의 본거지까지 동행한다",1],
	["선의","해적선의 포로들을 치료할 약이 더 필요하다.","긴급 수술 · 비용 2, 아군 하나 체력 8 회복.","해적선에 올라 포로들을 탈출시킨다",2],
	["저격수","부당한 명령을 거부하고 무기를 내려놓았다.","삼점 사격 · 비용 1, 피해 2씩 3회.","해군 포위망을 함께 돌파한다",3]
]
const GIFTS = {
	"수선 가위":"공용 엄호 한 장 강화 · 방어 7 → 9",
	"훈련 목검":"선장 베기 한 장 강화 · 피해 6 → 8",
	"검은 깃펜":"선장 덱에 저주가 있으면 첫 턴 에너지 +2 · 보물에서 계약 가능",
	"낚싯바늘":"전투 첫 공격에 출혈 1턴 · 적 행동 전 피해 2",
	"서리 핀":"전투 첫 빙결 시 행동자 방어 +6",
	"물결 동전": "일반전 승리 베리 +10%",
	"도금 단추": "첫 상점에서 카드 하나 무료",
	"두꺼운 붕대": "휴식 회복량 +3",
	"종이 갈매기": "해역 첫 전투 재굴림 +1",
	"붉은 끈": "전투 시작 시 선장 보호막 3",
	"깨진 모래병": "전투 첫 턴 에너지 +1. 최대 체력 −4",
	"접이식 지도": "2장 첫 두 사건의 제목을 미리 본다",
	"손때 묻은 주사위": "첫 재굴림 시 행동자 방어 5",
	"단단한 조개": "최대 체력 +6",
	"파도 유리": "전투 시작 시 적 하나 젖음 2턴",
	"꽃잎 주머니": "첫 동료 최대 체력 +5",
	"고양이 눈": "첫 개인 덱 위 최대 3장의 순서를 정한다",
	"대금 영수증": "자금 +150만. 다음 상점 이용 불가",
	"백지 수표": "자금 +200만. 첫 3회 전투 베리 미획득",
	"너덜너덜한 깃발": "동료 합류 시 선장 체력 5 회복",
	"투명한 피리": "첫 기술 사용 후 개인 1장 뽑기",
	"별빛 유리병": "전투 첫 공용 카드 비용 −1",
	"불씨 통": "첫 화염 공격 피해 +4",
	"돌아오는 단추": "첫 소멸 후 개인 2장 뽑기",
	"깃털 부채": "처음 공격받을 때 피해 −4",
	"돌고래 이빨": "선장 체력이 절반 이하일 때 턴 시작 방어 3",
	"길잡이 종": "첫 강적 승리 시 유물 추가 1개",
	"봉인된 금고": "출항 자금 100만 베리 추가",
	"낡은 나침반": "해역 첫 사건의 내용과 결과를 미리 본다",
	"금이 간 망원경": "출항 때 무작위 희귀 유물 1개 획득"
}
var run_id=Crypto.new().generate_random_bytes(16).hex_encode()
var crew_level=1
var card_level=1
var mentor_limit=20
var ascension=0
var gift_options = []
var gift = ""
var background=-1
var talent=-1
const Birth=preload("res://birth.gd")

func begin(index:int):
	if not choose_gift(index): return
	var rng=RandomNumberGenerator.new()
	rng.randomize()
	var picks=Birth.roll(rng)
	background=picks[0]
	talent=picks[1]
	if talent==87: stats["집중"]+=1
	if talent==88: stats["행운"]+=1

func birth_text():
	if background<0: return ""
	var home=Birth.data.backgrounds[background]
	var trait_info=Birth.data.talents[talent]
	return "%s · %s    %s\n%s 재능 · %s    %s" % [home[0],home[1],home[2],Birth.rarity(talent),trait_info[0],trait_info[1]]
var mentor = -1
var friend_id = -1
var promised = false
var data = JSON.parse_string(FileAccess.get_file_as_string("res://childhood.json"))
var homes = []
var events = []
var memories = []
var boss = -1
var notes = []
var stats = {"힘":0,"기량":0,"통솔":0,"집중":0,"행운":0,"최대 체력":0}

func _init():
	var ids = range(data.stories.size())
	ids.shuffle()
	events = ids.slice(0,2)
	ids = range(data.origins.size())
	ids.shuffle()
	homes = ids.slice(0,3)
	# Independent draws preserve the seeded route and combat sequence.
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var pool = GIFTS.keys()
	for i in range(3):
		gift_options.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))

func choose_gift(index:int) -> bool:
	if not gift.is_empty() or index<0 or index>=gift_options.size():
		return false
	gift = gift_options[index]
	return true

func choose_mentor(id:int) -> bool:
	if notes.size()!=3 or mentor!=-1 or not MENTORS.has(id) or MENTORS.keys().find(id)>=mentor_limit:
		return false
	mentor = id
	return true

func choose_friend(index:int) -> bool:
	if not MENTORS.has(mentor) or friend_id!=-1 or promised or index<0 or index>=FRIENDS.size():
		return false
	friend_id = index
	return true

func promise(intervene:bool) -> bool:
	if not MENTORS.has(mentor) or friend_id<0 or friend_id>=FRIENDS.size() or promised:
		return false
	if intervene:
		boss = FRIENDS[friend_id][4]
	promised = true
	return true

func choose(index:int):
	var step = notes.size()
	if step >= 3 or index < 0 or index >= 3:
		return
	var entry
	if step == 0:
		entry = data.origins[homes[index]].slice(2)
	else:
		var id = events[step-1]
		var option = data.stories[id][2][index]
		entry = option.slice(1)
		memories.append({"id":id,"branch":index,"chapter":data.reunions[id][0]})
	if entry.size()>1 and entry[1]!=null:
		boss = int(entry[1])
	notes.append(entry[0])
	for key in stats:
		var marker = key+" +"
		if marker in entry[0]:
			stats[key] += entry[0].split(marker)[1].to_int() if key=="최대 체력" else 1
