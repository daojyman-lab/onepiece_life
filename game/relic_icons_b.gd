extends RefCounted

const KEYS=["구급 호루라기","공동 침낭","비상 건빵","파수꾼의 붕대","쇳빛 닻","결전의 북","견습생의 수첩","삼색 신호기","빈 주머니 부적"]
const V=preload("res://gift_icons_b.gd")
const INK=V.INK
const GOLD=V.GOLD
const LIGHT=V.LIGHT
const RED=V.RED
const BLUE=V.BLUE
const STEEL=Color("#9dcce4")
const TAN=Color("#c6783e")

static func paint(c:Control,key:String) -> void:
	match key:
		"구급 호루라기":
			V.dot(c,12,48,7,GOLD,2)
			V.dot(c,12,48,3,INK)
			V.poly(c,[15,26,51,8,59,20,38,36,31,47],RED)
			V.poly(c,[30,20,40,15,44,21,34,26],INK,0)
			V.dot(c,24,37,16,RED,2)
			V.dot(c,24,37,12,Color("#ad284c"))
			V.line(c,17,37,31,37,LIGHT,5)
			V.line(c,24,30,24,44,LIGHT,5)
			V.line(c,46,12,52,23,GOLD,4)
			for x in [10,18,26]: V.line(c,x,15,x+(x-18)*0.6,7,GOLD,3)
		"공동 침낭":
			V.poly(c,[6,42,19,10,28,6,50,10,58,18,48,52,40,58,12,54],BLUE)
			V.poly(c,[17,22,22,12,29,10,49,14,53,19,50,29],LIGHT,2)
			V.line(c,37,12,34,26,TAN,2)
			V.poly(c,[15,21,53,28,45,52,39,55,10,50],Color("#47c199"),1.5)
			for y in [28,36,44]:
				V.line(c,22-y*0.2,y,55-y*0.2,y+6,Color("#21757b"),2)
			V.line(c,35,25,26,54,INK,5)
			V.line(c,35,25,26,54,GOLD,2)
			V.dot(c,33,32,3,GOLD,1)
		"비상 건빵":
			V.poly(c,[6,22,30,10,44,40,18,52],TAN)
			V.poly(c,[18,11,43,5,51,34,25,42],GOLD)
			V.poly(c,[15,30,48,19,58,25,58,48,28,59,18,54],TAN)
			V.poly(c,[15,30,48,19,57,43,25,54],V.PAPER)
			V.line(c,26,56,56,46,GOLD)
			for p in [[24,34],[34,31],[44,28],[29,45],[39,42],[49,39]]:
				V.dot(c,p[0],p[1]+1,2.5,LIGHT)
				V.dot(c,p[0],p[1]-1,2,TAN)
			V.dot(c,10,12,3,GOLD,1)
			V.dot(c,54,13,2,GOLD,1)
		"파수꾼의 붕대":
			V.poly(c,[7,22,21,12,40,8,51,13,56,32,48,43,25,50,13,43],V.PAPER)
			V.poly(c,[20,47,43,35,59,46,45,56,31,52],LIGHT)
			V.dot(c,23,31,18,LIGHT,2)
			V.dot(c,23,31,13,V.PAPER)
			V.dot(c,23,31,8,TAN,1)
			V.dot(c,23,31,4,INK)
			V.poly(c,[32,20,43,15,56,20,55,34,45,44,34,36],RED)
			V.line(c,44,22,45,36,LIGHT,4)
			V.line(c,38,29,51,28,LIGHT,4)
			V.line(c,40,49,47,52,GOLD,2)
		"쇳빛 닻":
			V.dot(c,32,13,9,STEEL,2)
			V.dot(c,32,13,4,INK)
			V.poly(c,[28,21,36,21,36,45,46,40,42,36,59,31,55,49,51,45,32,59,13,45,8,49,5,31,22,36,18,40,28,45],STEEL)
			V.line(c,31,23,31,51,LIGHT,2)
			V.line(c,15,26,49,26,INK,9)
			V.line(c,15,26,49,26,GOLD,5)
			V.dot(c,32,26,4,TAN,1)
			V.line(c,10,36,14,37,LIGHT,2)
			V.line(c,50,37,54,36,LIGHT,2)
		"결전의 북":
			V.poly(c,[7,26,55,21,58,44,52,52,18,57,10,51],RED)
			for x in [12,26,40]:
				V.line(c,x,32,x+9,51,GOLD,3)
				V.line(c,x+9,51,x+14,30,GOLD,3)
			V.poly(c,[6,25,13,17,42,14,54,18,56,25,48,32,18,36,8,32],LIGHT)
			V.line(c,15,54,52,48,INK,3)
			V.line(c,6,9,24,25,INK,6)
			V.line(c,6,9,24,25,TAN,3)
			V.line(c,58,6,37,21,INK,6)
			V.line(c,58,6,37,21,GOLD,3)
			V.dot(c,24,25,4,RED,2)
			V.dot(c,37,21,4,RED,2)
		"견습생의 수첩":
			V.poly(c,[8,17,43,6,55,44,53,50,20,59,14,57],V.PAPER)
			V.poly(c,[6,13,42,5,52,44,16,54],BLUE)
			V.line(c,15,12,25,50,V.AQUA,3)
			for y in [18,28,38,48]:
				V.line(c,y/4,y+2,y/4+10,y,INK,5)
				V.line(c,y/4,y+2,y/4+10,y,GOLD,2)
			V.dot(c,31,28,9,GOLD,1)
			V.star(c,31,28)
			V.poly(c,[37,53,39,41,54,11,60,15,46,46],GOLD)
			V.poly(c,[37,53,39,42,46,46],LIGHT,1.5)
			V.line(c,51,17,57,21,RED,4)
		"삼색 신호기":
			V.line(c,8,57,55,9,INK,6)
			V.line(c,8,57,55,9,GOLD,3)
			for i in range(3):
				var x=12+16*i
				var y=53-16*i
				V.poly(c,[x,y,x+12,y-12,x+14,y+6],[RED,GOLD,V.AQUA][i],2)
				V.line(c,x+6,y-3,x+11,y+1,LIGHT,2)
			V.dot(c,55,9,4,GOLD,2)
			V.dot(c,8,57,3,GOLD,1)
			V.star(c,16,14)
		"빈 주머니 부적":
			V.poly(c,[19,15,24,6,32,11,40,6,45,15,39,22,54,38,51,52,35,59,15,54,9,39,24,22],Color("#934bb6"))
			V.poly(c,[24,25,39,24,50,39,46,49,32,54,16,49,14,40],Color("#512e88"),0)
			V.line(c,18,20,46,20,INK,8)
			V.line(c,18,20,46,20,GOLD,4)
			V.dot(c,31,40,11,GOLD,1.5)
			V.dot(c,31,40,7,Color("#512e88"))
			V.line(c,42,21,54,32,GOLD,2)
			V.dot(c,54,32,3,LIGHT,1)
			V.poly(c,[51,35,57,35,60,46,50,46],RED,1.5)
			V.star(c,22,33)
