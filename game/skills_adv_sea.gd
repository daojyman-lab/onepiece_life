extends RefCounted

# Each role unlocks one additional skill in chapters 3, 4 and 5.
const ROWS = [
	# 항해사
	["밀물 예측",1,4,1,4,"tactic","wet",3],
	["재의 풍향계",1,0,0,7,"ashes","shared",2],
	["돛 가득 순풍",2,5,2,5,"full","energy",2],
	# 검사
	["허초 간파",1,3,2,1,"tactic","mark",2],
	["잿빛 칼등",1,8,1,2,"ashes","weak",2],
	["일곱 갈래 검풍",2,2,7,0,"full","shield",8],
	# 선의
	["맥박 판독",1,0,0,6,"tactic","draw",2],
	["잔불 소독",1,0,0,5,"ashes","heal",6],
	["가득 찬 왕진 가방",2,0,0,11,"full","team",6]
]
