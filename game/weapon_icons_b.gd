extends RefCounted

const KEYS=["플린트록 쌍권총","장거리 저격총","장날의 나무 새총","눈금 새긴 길잡이봉","목수장의 낡은 망치","수련용 외날검","한 쌍의 실전검","맞춤 손잡이 삼검","손에 맞춘 발도검","스승이 다듬은 장창"]
const V=preload("res://gift_icons_b.gd")
const INK=V.INK
const GOLD=V.GOLD
const LIGHT=V.LIGHT
const STEEL=Color("#acdbed")
const WOOD=Color("#ae5b34")
const TEAL=Color("#15858c")

static func rod(c,a,b,x,y,w,col):
	V.line(c,a,b,x,y,INK,w+4)
	V.line(c,a,b,x,y,col,w)

static func blade(c,sign_x,col):
	var x=32+sign_x*11
	var h=32+sign_x*22
	var end=32-sign_x*26
	V.poly(c,[x-sign_x*4,37,end,5,end+sign_x*11,7,x+sign_x*4,33],STEEL)
	V.line(c,x,34,end+sign_x*7,9,LIGHT,2)
	rod(c,x,36,h,55,6,col)
	rod(c,x-sign_x*10,41,x+sign_x*9,31,4,GOLD)
	V.dot(c,h,55,4,GOLD,1.5)
	V.line(c,x+sign_x*2,46,x+sign_x*9,42,LIGHT,2)

static func paint(c:Control,key:String) -> void:
	match key:
		"플린트록 쌍권총":
			for s in [-1,1]:
				var x=32+s*13
				var muzzle=32-s*24
				V.dot(c,x-s*6,40,6,GOLD,2)
				V.dot(c,x-s*6,40,3,INK)
				rod(c,x,35,muzzle,10,7,STEEL)
				V.line(c,muzzle,8,x,33,LIGHT,2)
				rod(c,muzzle-s*3,16,muzzle+s*4,5,4,GOLD)
				V.poly(c,[x-s*12,34,x-s*5,26,x+s*7,34,x+s*2,46,x+s*7,54,x-s*2,58,x-s*8,47,x-s*5,39],WOOD)
				V.line(c,x,53,x+s*6,50,GOLD,3)
				rod(c,x,32,x+s*2,23,3,GOLD)
				V.dot(c,x,35,3,GOLD,1)
		"장거리 저격총":
			rod(c,23,41,56,8,6,STEEL)
			rod(c,49,9,56,16,4,GOLD)
			V.poly(c,[5,49,17,41,19,35,36,24,39,28,24,44,16,57,10,59],WOOD)
			V.line(c,9,48,17,54,GOLD,3)
			rod(c,26,24,33,31,3,GOLD)
			rod(c,17,29,39,7,7,TEAL)
			rod(c,34,13,40,7,11,GOLD)
			V.dot(c,41,8,4,V.AQUA,2)
			V.dot(c,23,40,2,GOLD)
			V.line(c,12,49,20,43,V.PAPER,2)
		"장날의 나무 새총":
			V.poly(c,[8,12,18,9,27,29,36,29,46,9,56,13,43,36,37,40,39,57,26,58,26,40,19,36],WOOD)
			V.line(c,14,16,24,34,V.PAPER,2)
			V.line(c,49,16,39,33,V.PAPER,2)
			for s in [-1,1]:
				rod(c,32+s*19,14,32,21,3,GOLD)
				rod(c,32+s*23,16,32+s*13,12,4,V.RED)
			V.dot(c,32,21,6,STEEL,2)
			V.dot(c,30,19,2,LIGHT)
			for y in [41,46,51]: V.line(c,27,y+3,37,y,TEAL,4)
			V.line(c,26,56,38,55,GOLD,3)
		"눈금 새긴 길잡이봉":
			rod(c,9,55,45,19,7,TEAL)
			for i in range(6):
				var x=14+i*5
				V.line(c,x-2,62-x,x+1+i%2,65-x+i%2,LIGHT,2)
			V.dot(c,9,55,4,GOLD,2)
			V.dot(c,46,18,13,GOLD,2)
			V.dot(c,46,18,10,LIGHT,1)
			V.poly(c,[53,11,49,21,39,25,43,15],V.RED,1.5)
			V.dot(c,46,18,2,INK)
		"목수장의 낡은 망치":
			rod(c,10,55,43,18,8,WOOD)
			V.line(c,10,52,37,21,V.PAPER,2)
			rod(c,9,47,18,55,3,GOLD)
			V.poly(c,[21,15,31,5,41,9,53,21,58,37,48,30,52,42,38,34,32,23],STEEL)
			V.poly(c,[18,14,30,4,37,12,26,24],TEAL)
			V.line(c,23,15,30,9,LIGHT,2)
			V.dot(c,41,21,4,GOLD,1.5)
			V.line(c,35,31,40,35,V.RED,3)
		"수련용 외날검":
			V.poly(c,[14,38,49,7,59,6,55,18,24,47],STEEL)
			V.poly(c,[19,39,55,9,51,17,24,43],LIGHT,0)
			rod(c,9,55,23,40,7,WOOD)
			rod(c,10,32,31,51,4,GOLD)
			V.dot(c,9,55,4,TEAL,2)
			V.line(c,12,47,17,52,V.PAPER,2)
		"한 쌍의 실전검":
			blade(c,-1,TEAL)
			blade(c,1,V.RED)
		"맞춤 손잡이 삼검":
			blade(c,1,TEAL)
			blade(c,-1,WOOD)
			V.poly(c,[27,35,27,12,32,4,37,12,37,35],LIGHT)
			V.line(c,32,11,32,34,STEEL,3)
			rod(c,32,35,32,56,6,V.RED)
			rod(c,21,35,43,35,4,GOLD)
			for y in [40,46]: V.line(c,29,y,35,y+3,LIGHT)
			V.dot(c,32,55,4,GOLD,2)
		"손에 맞춘 발도검":
			V.poly(c,[6,49,27,37,52,13,59,17,34,43,11,58],TEAL)
			V.line(c,10,51,30,39,V.AQUA,2)
			rod(c,7,48,13,57,3,GOLD)
			V.poly(c,[17,30,42,14,54,4,52,15,23,39],STEEL)
			V.line(c,25,33,49,14,LIGHT,2)
			rod(c,6,43,21,33,6,V.RED)
			rod(c,15,24,27,42,4,GOLD)
			V.line(c,11,36,15,42,LIGHT)
			V.dot(c,54,17,4,GOLD,1.5)
		"스승이 다듬은 장창":
			rod(c,7,57,43,21,5,WOOD)
			V.line(c,12,50,40,22,V.PAPER,1.5)
			V.poly(c,[31,23,40,23,33,12,13,12,22,16,12,21,26,19],V.RED,2)
			V.poly(c,[32,21,43,10,60,4,54,21,43,32],STEEL)
			V.poly(c,[36,21,45,12,56,7,39,25],LIGHT,0)
			rod(c,29,23,41,35,4,GOLD)
			V.dot(c,35,29,3,TEAL,1)
			rod(c,8,50,14,56,3,GOLD)
