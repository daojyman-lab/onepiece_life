extends RefCounted

const KEYS=["수비대의 언월도","요리사의 대형 포크","해무 작살","사냥꾼의 장총","잔불 곡도","흑산호 철퇴","파수꾼의 대검","해독사의 단검","새벽 쌍검","결전의 전투도끼","귀향검"]
const INK=Color("#101932")
const GOLD=Color("#ffc052")
const IVORY=Color("#fff2bf")
const ICE=Color("#d8fcff")
const STEEL=Color("#789ac7")
const SEA=Color("#33d8d8")
const BLUE=Color("#24568c")
const RED=Color("#e64b58")
const WOOD=Color("#9f5032")

static func _poly(c,coords,color,edge=2.0):
	var p=PackedVector2Array()
	for i in range(0,coords.size(),2): p.append(Vector2(coords[i],coords[i+1]))
	c.draw_colored_polygon(p,color)
	if edge>0:
		p.append(p[0])
		c.draw_polyline(p,INK,edge,true)

static func _line(c,x,y,u,v,color,w=2.0):
	c.draw_line(Vector2(x,y),Vector2(u,v),color,w,true)

static func _disc(c,x,y,r,color,edge=2.0):
	c.draw_circle(Vector2(x,y),r,color,true,-1,true)
	if edge>0: c.draw_circle(Vector2(x,y),r,INK,false,edge,true)

static func _grip(c,start,end,color):
	_line(c,start,64-start,end,64-end,INK,9)
	_line(c,start,64-start,end,64-end,color,5)
	for i in range(start+4,end,5): _line(c,i-2,62-i,i+2,66-i,GOLD,1.5)
	_disc(c,start,64-start,4,GOLD)

static func paint(c:Control,key:String) -> void:
	match key:
		"수비대의 언월도":
			_grip(c,8,37,WOOD)
			_poly(c,[28,31,35,21,47,18,57,5,56,20,51,30,42,37,35,38],STEEL)
			_poly(c,[34,35,46,30,53,22,56,13,54,24,49,31,41,36],ICE,0)
			_poly(c,[23,31,28,26,39,37,34,42],GOLD)
			_poly(c,[26,30,14,29,5,36,14,34,10,40,24,36],RED)
			_disc(c,31,34,3,RED)
		"요리사의 대형 포크":
			_grip(c,8,28,RED)
			_poly(c,[22,37,27,30,25,23,43,5,32,22,34,24,51,11,40,29,42,31,59,20,42,38,34,36,28,42],ICE)
			_line(c,29,28,35,34,STEEL,3)
			_line(c,19,36,28,45,INK,6)
			_line(c,19,36,28,45,GOLD,3)
			_disc(c,8,56,2,IVORY,0)
		"해무 작살":
			c.draw_arc(Vector2(23,43),15,0,TAU,40,INK,6,true)
			c.draw_arc(Vector2(23,43),15,0,TAU,40,GOLD,2.5,true)
			_grip(c,9,39,BLUE)
			_poly(c,[24,22,57,6,46,38,44,27,38,32,31,25,35,21],SEA)
			_poly(c,[30,21,54,9,39,23],ICE,0)
			_line(c,35,27,52,12,BLUE,2)
			_disc(c,33,31,4,GOLD)
		"사냥꾼의 장총":
			_disc(c,31,40,7,GOLD)
			_disc(c,31,40,4,INK,0)
			_line(c,32,36,30,41,STEEL)
			_poly(c,[20,35,50,5,59,14,29,44],BLUE)
			_line(c,29,30,51,8,ICE)
			_poly(c,[45,9,50,4,60,14,55,19],GOLD)
			_poly(c,[5,44,15,43,23,33,29,34,38,25,43,30,33,39,26,40,20,44,18,59,13,58],WOOD)
			_line(c,8,45,17,57,GOLD,3)
			_line(c,12,47,20,43,IVORY,1.5)
			_poly(c,[17,31,32,16,38,22,23,37],INK)
			_line(c,21,28,28,21,STEEL)
			_line(c,29,17,37,25,GOLD,3)
			_disc(c,25,36,3,GOLD)
		"잔불 곡도":
			_grip(c,10,23,WOOD)
			_poly(c,[18,37,32,30,45,18,49,4,56,14,55,28,45,40,29,45],RED)
			_poly(c,[28,42,39,35,40,30,43,33,51,24,53,15,54,26,45,38],GOLD,0)
			_poly(c,[11,30,16,30,34,48,33,54,23,50,14,40],GOLD)
			_disc(c,23,41,4,RED)
			_poly(c,[24,22,27,12,30,18],GOLD,0)
			_poly(c,[35,14,38,5,40,10],RED,0)
		"흑산호 철퇴":
			_grip(c,9,33,BLUE)
			_poly(c,[22,28,12,23,24,19,23,8,33,13,42,4,44,13,56,10,53,22,60,30,48,32,45,43,36,37,31,42],Color("#493568"))
			_poly(c,[24,27,34,15,45,14,51,25,42,35,33,35],INK)
			_poly(c,[29,24,36,17,40,22,45,18,43,28,37,32],Color("#ce79ff"),0)
			_line(c,36,22,38,27,ICE,2)
			_poly(c,[18,34,23,29,35,41,30,46],GOLD)
			_disc(c,26,37,3,BLUE)
		"파수꾼의 대검":
			_grip(c,8,24,BLUE)
			_poly(c,[15,34,39,10,58,6,54,25,30,49],STEEL)
			_poly(c,[18,34,40,12,55,9,24,40],ICE,0)
			_poly(c,[24,34,47,17,30,40],BLUE,0)
			_poly(c,[8,24,17,28,22,36,28,42,36,47,40,56,27,51,13,37],GOLD)
			_disc(c,23,41,6,BLUE)
			_disc(c,22,40,2,SEA,0)
		"해독사의 단검":
			_grip(c,13,29,Color("#289465"))
			_poly(c,[20,32,33,18,53,9,47,28,33,42],ICE)
			_poly(c,[26,33,48,14,42,28,32,38],Color("#36ca81"),0)
			_line(c,16,25,40,49,INK,7)
			_line(c,16,25,40,49,GOLD,4)
			_disc(c,28,37,5,Color("#36ca81"))
			_poly(c,[52,31,58,42,56,47,49,47,46,42],Color("#36ca81"))
			_line(c,50,40,51,44,ICE)
		"새벽 쌍검":
			for side in [-1,1]:
				var origin=32-side*21
				_line(c,origin,54,32-side*11,40,INK,8)
				_line(c,origin,54,32-side*11,40,RED if side==1 else BLUE,4)
				_disc(c,origin,54,3,GOLD)
				_poly(c,[32-side*15,39,32+side*12,9,32+side*22,5,32+side*18,18,32-side*7,44],ICE if side==1 else STEEL)
				_line(c,32-side*9,38,32+side*15,15,SEA if side==1 else ICE)
				for w in [6,3]: _line(c,32-side*19,35,32-side*3,46,INK if w==6 else GOLD,w)
		"결전의 전투도끼":
			_grip(c,8,48,WOOD)
			_poly(c,[11,10,25,5,40,13,51,24,59,40,56,54,41,51,31,41,40,31,33,24,23,32,14,23],STEEL)
			_poly(c,[13,11,16,21,23,29,27,25,22,20],ICE,0)
			_poly(c,[34,41,42,49,55,52,43,44,39,36],ICE,0)
			_poly(c,[28,18,40,9,54,23,45,35],GOLD)
			_disc(c,41,22,6,RED)
			_disc(c,40,20,2,IVORY,0)
		"귀향검":
			_grip(c,8,23,RED)
			_poly(c,[18,38,42,18,57,5,53,18,42,30,26,46],ICE)
			_line(c,25,39,48,19,STEEL,2)
			_poly(c,[11,32,16,29,35,48,32,53,22,46],GOLD)
			_disc(c,23,41,4,RED)
			_line(c,10,53,27,53,INK,5)
			_line(c,10,53,27,53,RED,3)
			_poly(c,[25,50,39,49,49,55,41,55,43,60,27,55],RED)
			_disc(c,27,53,3,GOLD)
