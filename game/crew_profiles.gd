extends RefCounted

# Preserve the original 21 save IDs. Each subsequent group repeats the seven roles.
const ORIGINAL = [
	# 항해사
	["하늬","아버지의 기압 일지에서 빈 사흘을 채우고 싶어.","눈금 새긴 길잡이봉","기압 읽기"],
	["노을","번개가 늘 같은 곳에 떨어지는 섬을 찾고 있어.","해무 작살","낙뢰"],
	["여울","태풍 한가운데서 들은 노랫소리를 다시 듣고 싶어.","","폭풍의 눈"],
	# 검사
	["도겸","칼집에 새긴 약속을 지키러 고향에 돌아가야 해.","무명 검","납도"],
	["이솔","스승님이 끝내 보여 주지 않은 세 번째 칼길을 찾겠어.","한 쌍의 실전검","연격"],
	["무진","다음 습격에는 내가 방패를 들고 앞장설 거야.","파수꾼의 대검","방패 돌진"],
	# 선의
	["해온","섬 아이들만 앓는 열병의 원인을 알아내고 싶어.","","진단"],
	["소담","구조선이 오기 전에 한 명이라도 더 살려야지.","해독사의 단검","응급처치"],
	["유건","밤새 노를 저어도 새벽 진료는 꼭 열고 싶어.","","버티기"],
	# 저격수
	["시우","첫 신호탄을 놓친 날부터 장전 연습을 하루도 안 쉬었어.","낡은 권총","장전"],
	["단비","약탈선의 돛줄만 끊어서 포로들을 구할 거야.","사냥꾼의 장총","일점 돌파"],
	["재운","우리 어선을 덮친 바다벌 떼를 이번엔 쫓아내겠어.","장날의 나무 새총","난사"],
	# 요리사
	["온유","폭풍이 오기 전에 서른 명 몫을 차려 보고 싶어.","요리사의 대형 포크","속공"],
	["나린","화상 입은 견습생도 다시 칼을 쥘 수 있게 돕고 싶어.","","보호 붕대"],
	["두리","어느 섬에서든 사흘 치 식량을 꾸리는 법을 배울래.","","전투 준비"],
	# 선목수
	["건우","파도에 밀려도 부서지지 않는 부두를 지을 거야.","목수장의 낡은 망치","받아넘기기"],
	["산호","물이 새는 배를 한 호흡에 고치는 기록에 도전할래.","","속공"],
	["태림","갇힌 동료들을 꺼내려면 난파선의 약한 곳부터 찾아야 해.","수련용 외날검","일점 돌파"],
	# 격투가
	["가람","큰 힘도 물처럼 흘리는 권법을 완성하고 싶어.","가죽 장갑","흘리기"],
	["한결","수비대가 버린 방패로 마을 입구를 지킬 거야.","","방패 돌진"],
	["보름","맨손으로 떨어지는 갈대 잎을 연달아 갈라 볼래.","","연속 베기"]
]

const EXTRA=preload("res://recruits_c.gd").ROWS+preload("res://recruits_d.gd").ROWS+preload("res://recruits_e.gd").ROWS+preload("res://recruits_f.gd").ROWS+preload("res://recruits_g.gd").ROWS+preload("res://recruits_h.gd").ROWS+preload("res://recruits_i.gd").ROWS
static var DATA=build()

static func build():
	var rows=ORIGINAL.duplicate()
	for row in EXTRA: rows.append(row.slice(0,4))
	return rows

static func role(id:int) -> int:
	if id>=84: return (id-84)%7
	return (id%21)/3

static func level(id:int) -> int:
	if id>=84: return 11+(id-84)/7
	return 1 if id<21 else 2+id%3+3*(id/21-1)

static func pool(job:int,unlocked:int) -> Array:
	var result=[]
	for id in range(DATA.size()):
		if role(id)==job and level(id)<=unlocked: result.append(id)
	return result
