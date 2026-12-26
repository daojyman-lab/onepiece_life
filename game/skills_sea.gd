extends RefCounted

# Each group unlocks in chapters 2, 2, 3, 3, 4, 5.
const ROWS = [
	# 항해사
	["비구름 견인",1,3,1,2,"always","wet",2],
	["맞바람 읽기",1,3,1,4,"weak","draw",2],
	["조류 역전",1,4,1,3,"wet","energy",1],
	["우현 피항",2,0,0,9,"open","team",4],
	["뇌우 전선",2,4,3,1,"wet","weak",2],
	["태풍의 항로",2,7,2,1,"weak","shared",2],
	# 검사
	["검집 밀치기",1,4,1,1,"open","shield",5],
	["엇갈린 검끝",1,2,2,2,"combo","draw",1],
	["칼등 되치기",1,5,1,2,"guarded","mark",2],
	["낮게 깔린 검무",2,3,3,3,"chain","energy",1],
	["등불 끊기",1,7,1,1,"third","weak",2],
	["월영 사연참",2,4,4,0,"finish","shield",7],
	# 선의
	["청진과 문진",1,0,0,3,"hurt","draw",2],
	["임시 부목",1,2,1,3,"hurt","heal",5],
	["열 내리는 침",1,3,1,3,"always","weak",1],
	["갑판 진료소",2,0,0,10,"weak","heal",8],
	["야간 회진",2,0,0,12,"finish","heal",8],
	["선상 구호망",2,0,0,13,"hurt","team",5]
]
