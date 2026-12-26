extends RefCounted

const KEYS=["쌍매듭 끈","교대 북","빈 탄띠","회전 책꽂이"]
const Art=preload("res://relic_icons_c.gd")
const INK=Art.INK
const GOLD=Art.GOLD
const SEA=Art.SEA
const RED=Art.RED
const IVORY=Art.IVORY

static func paint(c:Control,key:String) -> void:
	match key:
		"쌍매듭 끈":
			for side in [-1,1]:
				var x=32+side*15
				var tone=RED if side<0 else SEA
				Art._line(c,32,29,x,49,INK,10)
				Art._line(c,32,29,x,49,tone,6)
				Art._poly(c,[x,43,x+7,56,x-7,56],tone)
				Art._disc(c,x,45,4,GOLD)
				Art._ring(c,32+side*11,23,11,tone,6)
				Art._line(c,30+side*11,12,25+side*11,15,IVORY)
			Art._poly(c,[22,24,31,18,42,26,33,35],GOLD)
			Art._poly(c,[22,30,36,18,42,23,28,36],IVORY)
			Art._line(c,29,26,33,30,GOLD,3)
		"교대 북":
			Art._poly(c,[9,24,55,24,51,49,41,54,23,54,13,49],Art.BLUE)
			for x in [13,25,37]:
				Art._line(c,x,30,x+6,48,GOLD,3)
				Art._line(c,x+6,48,x+12,30,SEA,3)
			Art._poly(c,[12,45,25,50,39,50,52,45,51,51,39,56,25,56,13,51],RED)
			Art._poly(c,[8,21,17,16,47,16,56,21,56,29,43,34,21,34,8,29],RED)
			Art._poly(c,[8,21,18,15,46,15,56,21,45,28,19,28],IVORY)
			for side in [-1,1]:
				Art._line(c,32+side*19,6,32+side*6,21,INK,6)
				Art._line(c,32+side*19,6,32+side*6,21,GOLD,3)
				Art._disc(c,32+side*6,21,4,SEA)
		"빈 탄띠":
			Art._poly(c,[5,40,44,6,59,22,20,57,6,55],Art.WOOD)
			Art._line(c,9,41,44,10,GOLD)
			Art._line(c,20,53,55,22,GOLD)
			for i in range(4):
				var x=11+i*8
				var y=36-i*7
				Art._poly(c,[x,y,x+7,y-5,x+17,y+8,x+11,y+13],Color("#d58345"))
				Art._poly(c,[x,y,x+2,y-5,x+8,y-5,x+6,y],INK)
				Art._line(c,x+4,y+2,x+10,y+9,IVORY)
			Art._disc(c,12,49,4,GOLD)
			Art._disc(c,12,49,1,INK,0)
		"회전 책꽂이":
			Art._poly(c,[25,43,39,43,39,51,48,55,48,58,16,58,16,55,25,51],GOLD)
			Art._poly(c,[9,16,32,10,55,16,55,44,32,51,9,44],Art.WOOD)
			for side in [-1,1]:
				for i in range(3):
					var x=32+side*(2+i*7)
					var y=25-i*2
					var w=side*6
					var tone=[SEA,RED,Art.BLUE][i if side==1 else 2-i]
					Art._poly(c,[x,y,x+w,y-2,x+w,y+18,x,y+20],tone)
					Art._line(c,x,y+4,x+w,y+2,GOLD)
			Art._poly(c,[7,16,32,9,57,16,57,20,32,27,7,20],GOLD)
			Art._line(c,10,17,32,23,IVORY)
			Art._disc(c,32,10,5,GOLD)
			Art._poly(c,[5,45,14,48,12,51,23,53,13,54,10,58],SEA)
