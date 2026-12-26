extends RefCounted

# Each role unlocks its three personal powers in chapters 2, 3 and 4.
const ROWS = [
	# 저격수
	["가늠쇠의 붉은 점",1,"attack","mark",2],
	["조준선 너머",1,"marked","shared",1],
	["탄띠 되감기",2,"multi","shared",2],
	# 요리사
	["곁들임 한 접시",1,"shared","heal",3],
	["지글대는 기름솥",1,"oil","draw",1],
	["마지막 배식",2,"finish","team",3],
	# 선목수
	["겹쳐 댄 판재",1,"guard","team",2],
	["돌려 쓰는 연장",1,"shared","draw",1],
	["세 번째 버팀목",2,"third","team",4],
	# 격투가
	["연타 뒤의 호흡",1,"combo","shield",3],
	["상대의 중심 읽기",1,"guard","weak",1],
	["막판 기합",2,"combo","energy",1]
]
