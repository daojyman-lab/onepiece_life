extends RefCounted

# Each group unlocks in chapters 3, 4, 5.
const ROWS = [
	# 격투가
	["동료의 등 너머로",1,5,1,1,"after_shared","draw",1],
	["맞잡은 팔로 던지기",1,6,1,2,"after_shared","weak",1],
	["어깨 밟고 삼연각",2,5,3,0,"after_shared","shared",1],
	# 선장
	["보고 즉시 반격",1,2,2,2,"after_shared","mark",2],
	["엄호조 재배치",1,0,0,5,"after_shared","team",3],
	["두 번째 발포 명령",2,6,2,1,"after_shared","energy",1],
	# 공용
	["빈자리 메우기",1,3,1,3,"after_personal","shield",4],
	["뒤따르는 작살",1,7,1,0,"after_personal","wet",2],
	["교대조의 일제사격",2,3,4,2,"after_personal","draw",2]
]
