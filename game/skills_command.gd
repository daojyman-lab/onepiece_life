extends RefCounted

# Each block unlocks in chapters 2, 2, 3, 3, 4, 5.
const ROWS = [
	# Captain
	["선두 정찰",1,3,1,3,"open","mark",2],
	["교차 포격",1,2,2,2,"marked","shared",1],
	["진형 전환",1,0,0,3,"chain","team",3],
	["방패 틈 반격",2,5,2,2,"guarded","energy",1],
	["퇴로 차단",2,11,1,2,"weak","draw",2],
	["기함 일제사격",3,5,4,0,"marked","energy",2],
	# Shared
	["소화조 출동",1,0,0,2,"open","wet",3],
	["그물 투척",1,3,1,2,"wet","weak",2],
	["기름통 굴리기",1,2,2,1,"combo","oil",3],
	["미끄럼 기습",1,5,1,1,"oil","draw",2],
	["후위 구출",2,0,0,12,"hurt","heal",6],
	["철수 엄호사격",2,3,3,2,"finish","team",4]
]
