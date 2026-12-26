extends RefCounted

# Each group unlocks in chapters 3, 4, 5.
const ROWS = [
	# 격투가
	["흉갑 울리기",1,5,1,2,"armored","weak",1],
	["휘청이는 다리 걸기",1,3,2,1,"wounded_foe","draw",1],
	["갈비뼈 노린 세 주먹",2,4,3,2,"exposed","energy",1],
	# 선장
	["장갑 이음새 조준",1,4,1,3,"armored","mark",2],
	["패주로 봉쇄",2,10,1,3,"wounded_foe","shared",2],
	["백병전 개시 신호",2,7,2,0,"exposed","team",4],
	# 공용
	["방패 위로 기름 붓기",1,2,1,4,"armored","oil",3],
	["추격조에 밧줄 넘기기",1,0,0,6,"wounded_foe","draw",2],
	["사각에서 쏜 쇠뇌",2,13,1,1,"exposed","shield",6]
]
