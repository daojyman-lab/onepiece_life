extends RefCounted

# Each group unlocks in chapters 3, 4, 5.
const ROWS = [
	# 격투가
	["팔꿈치로 길 열기",1,3,1,3,"open","draw",1],
	["턱밑 두 번 치기",1,3,2,0,"combo","weak",2],
	["회전 뒤꿈치차기",2,7,2,1,"weak","energy",1],
	# 선장
	["돛대 위의 수신호",1,3,1,2,"shared_hand","mark",2],
	["집중 사격 명령",2,3,4,0,"marked","shared",1],
	["승선 돌격 나팔",2,6,2,2,"many_hits","team",4],
	# 공용
	["물통 릴레이",1,0,0,4,"stored","wet",2],
	["젖은 갑판 쓸기",1,2,2,2,"wet","weak",2],
	["양현 협공",2,4,3,0,"weak","draw",2]
]
