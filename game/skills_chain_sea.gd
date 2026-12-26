extends RefCounted

# Each role unlocks one additional skill in chapters 3, 4 and 5.
const ROWS = [
	# 항해사
	["소나기 항법",1,2,2,3,"open","wet",2],
	["물길 잇기",1,5,1,3,"wet","shared",2],
	["폭풍 뒤의 순풍",2,6,2,2,"shared_hand","energy",1],
	# 검사
	["검끝 흘리기",1,3,2,2,"combo","mark",2],
	["빈틈 잇는 칼날",1,2,3,1,"marked","draw",2],
	["일섬 되감기",2,16,1,0,"many_hits","energy",2],
	# 선의
	["동맥 압박",1,0,0,5,"hurt","heal",5],
	["맥박 되살리기",1,0,0,6,"guarded","shared",2],
	["교대 응급반",2,0,0,9,"shared_hand","heal",11]
]
