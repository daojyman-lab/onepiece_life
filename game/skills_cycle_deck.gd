extends RefCounted

# Each group unlocks in chapters 3, 4, 5.
const ROWS = [
	# 저격수
	["빈 탄피로 유인",1,4,1,2,"spent_pile","mark",2],
	["탄창 바닥의 은탄",1,7,1,0,"thin_pile","energy",1],
	["교차 사선 확보",2,4,3,0,"shared_spent","shared",2],
	# 요리사
	["남은 뼈로 우린 국물",1,0,0,5,"spent_pile","heal",6],
	["찬장 비우기",1,2,2,1,"thin_pile","draw",2],
	["빈 그릇 돌려받기",2,0,0,10,"shared_spent","team",4],
	# 선목수
	["폐목재로 만든 방패",1,3,1,3,"spent_pile","shield",5],
	["마지막 쐐기 박기",1,3,2,0,"thin_pile","weak",1],
	["헌 통발 개조",2,8,1,4,"shared_spent","wet",3]
]
