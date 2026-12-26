extends RefCounted

# Each role unlocks one relay skill in chapters 3, 4 and 5.
const ROWS = [
	# 항해사
	["노잡이의 물보라",1,3,2,1,"after_shared","wet",2],
	["교차 항로 판독",1,0,0,7,"after_shared","draw",2],
	["앞돛에서 뒷돛까지",2,5,2,4,"after_shared","energy",1],
	# 검사
	["어깨 너머 찌르기",1,7,1,0,"after_shared","mark",3],
	["빈자리 파고들기",1,2,3,2,"after_shared","weak",2],
	["쌍현 돌려베기",2,4,4,0,"after_shared","shield",7],
	# 선의
	["들것 인계",1,0,0,4,"after_shared","heal",6],
	["구급낭 돌리기",1,0,0,6,"after_shared","shared",2],
	["갑판 방역선",2,0,0,10,"after_shared","team",5]
]
