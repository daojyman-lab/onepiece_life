extends RefCounted

# Six cards per role. Unlock chapters within each group: 2, 2, 3, 3, 4, 5.
const ROWS = [
	# 저격수
	["붉은 예광탄",1,4,1,0,"always","mark",2],
	["엄폐 후 장전",1,0,0,6,"marked","draw",1],
	["돛줄 끊는 쌍탄",1,3,2,0,"marked","weak",1],
	["불발탄 회수",1,0,0,5,"chain","shared",2],
	["파도 너머 정조준",2,11,1,0,"guarded","mark",3],
	["연막 속 사연발",2,3,4,0,"marked","energy",1],
	# 요리사
	["팬에 기름 두르기",1,0,0,5,"always","oil",3],
	["갓 튀긴 어묵",1,4,1,0,"oil","heal",6],
	["칼등으로 다지기",1,2,3,0,"combo","oil",2],
	["야간 당직 간식",1,0,0,6,"finish","shared",2],
	["갑판 위 철판구이",2,5,2,0,"oil","team",3],
	["마지막 한 솥",2,0,0,10,"third","heal",11],
	# 선목수
	["쐐기 두드리기",1,3,2,0,"open","shield",4],
	["예비 널판 끼우기",1,0,0,6,"guarded","draw",1],
	["기울어진 난간",1,4,1,3,"wet","weak",1],
	["돛대 받침 보강",2,0,0,9,"open","team",3],
	["쇠못 되뽑기",1,6,1,0,"guarded","energy",1],
	["비상 격벽 닫기",2,0,0,11,"finish","team",4],
	# 격투가
	["턱 밑 짧은 훅",1,5,1,0,"combo","weak",1],
	["뒷발로 거리 벌리기",1,0,0,5,"weak","draw",2],
	["양팔 교차 막기",1,0,0,6,"chain","shield",5],
	["연속 무릎 차기",1,3,2,0,"third","energy",1],
	["빈틈 파고드는 장타",2,13,1,0,"weak","draw",2],
	["회오리 오연권",2,2,5,0,"chain","shield",7]
]
