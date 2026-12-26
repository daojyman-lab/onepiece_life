extends RefCounted

const KEYS=["쾌속 깃발","난파선의 약병","구조용 부표","승전 북","귀환의 매듭","닳은 잔돈함","훈련용 모래시계","탐사 수첩","환영의 찻잔","보물지기 약통"]
const INK=Color("#101932")
const GOLD=Color("#ffc052")
const IVORY=Color("#fff0c7")
const ICE=Color("#cfffff")
const SEA=Color("#39cedb")
const BLUE=Color("#275b99")
const RED=Color("#ef4855")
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

static func _ring(c,x,y,r,color,w):
	c.draw_circle(Vector2(x,y),r,INK,false,w+4,true)
	c.draw_circle(Vector2(x,y),r,color,false,w,true)

static func paint(c:Control,key:String) -> void:
	match key:
		"쾌속 깃발":
			_line(c,9,58,20,8,INK,7)
			_line(c,9,58,20,8,GOLD,3)
			_poly(c,[19,11,34,10,48,15,60,13,48,25,55,36,43,38,27,32,14,34],RED)
			_poly(c,[41,15,48,17,55,16,46,25,52,34,42,36],Color("#aa2853"),0)
			_poly(c,[22,16,41,22,24,29,29,23],IVORY,0)
			_line(c,23,39,39,44,SEA,3)
			_line(c,20,45,31,49,ICE)
			_disc(c,20,8,4,GOLD)
		"난파선의 약병":
			_poly(c,[33,6,48,12,43,22,29,16],WOOD)
			_poly(c,[29,10,49,18,46,25,43,24,41,30,48,39,45,50,37,57,22,56,12,49,10,39,16,29,30,25,32,20,26,17],ICE)
			_poly(c,[14,37,27,39,39,34,45,40,42,49,35,54,22,53,14,47],Color("#34c384"),0)
			_line(c,28,17,45,24,GOLD,4)
			_line(c,25,30,15,47,WOOD,3)
			_line(c,16,29,24,39,WOOD,2)
			_disc(c,31,42,8,IVORY,1)
			_line(c,31,37,31,47,RED,3)
			_line(c,26,42,36,42,RED,3)
			_disc(c,50,33,3,SEA,1)
			_disc(c,56,26,2,ICE,1)
		"구조용 부표":
			_ring(c,32,32,26,GOLD,2)
			_ring(c,32,32,18,RED,12)
			for i in range(4):
				var angle=PI*0.5*i
				c.draw_arc(Vector2(32,32),18,angle-0.34,angle+0.34,14,IVORY,12,true)
				c.draw_arc(Vector2(32,32),21,angle+0.49,angle+0.98,10,Color("#ffaba2"),2,true)
				var knot=Vector2(32,32)+Vector2.RIGHT.rotated(angle+PI/4)*24
				_disc(c,knot.x,knot.y,3,GOLD,1)
		"승전 북":
			_poly(c,[9,27,55,27,53,51,43,57,21,57,11,51],RED)
			for x in [12,25,38]:
				_line(c,x,33,x+6,52,IVORY)
				_line(c,x+6,52,x+13,33,IVORY)
			_poly(c,[10,45,22,50,42,50,54,45,53,51,43,57,21,57,11,51],GOLD)
			_poly(c,[8,22,21,16,43,16,56,22,56,30,44,36,20,36,8,30],GOLD)
			_poly(c,[8,22,21,16,43,16,56,22,44,30,20,30],IVORY)
			for side in [-1,1]:
				for w in [6,3]: _line(c,32+side*24,6,32+side*6,21,INK if w==6 else WOOD,w)
				_disc(c,32+side*6,21,5,RED)
		"귀환의 매듭":
			_ring(c,21,25,13,GOLD,6)
			_ring(c,43,25,13,GOLD,6)
			for side in [-1,1]:
				for w in [10,6]:
					_line(c,32-side*10,16,32+side*14,53,INK if w==10 else GOLD,w)
				_line(c,32+side*9,47,32+side*16,43,RED,4)
				_line(c,32+side*14,52,32+side*17,57,IVORY,4)
			_poly(c,[24,22,40,22,40,36,24,36],RED)
			_line(c,26,26,38,26,IVORY)
			_line(c,26,32,38,32,GOLD)
		"닳은 잔돈함":
			_disc(c,38,16,11,GOLD)
			_disc(c,38,16,7,WOOD,1)
			_poly(c,[38,10,42,16,38,22,34,16],IVORY,0)
			_poly(c,[8,28,18,21,48,21,56,28,55,53,9,53],WOOD)
			_poly(c,[8,28,18,21,48,21,56,28,47,34,17,34],GOLD)
			_line(c,22,26,44,26,INK,4)
			_poly(c,[9,30,16,34,16,47,24,47,24,53,9,53],GOLD)
			_poly(c,[55,30,48,34,48,47,40,47,40,53,55,53],GOLD)
			_line(c,22,37,19,42,IVORY)
			_line(c,26,37,23,41,IVORY)
			_disc(c,34,42,5,GOLD)
		"훈련용 모래시계":
			for x in [14,50]:
				_line(c,x,10,x,54,INK,7)
				_line(c,x,10,x,54,WOOD,3)
			_poly(c,[19,13,45,13,44,22,35,32,44,42,45,52,19,52,20,42,29,32,20,22],SEA)
			_poly(c,[21,19,43,19,42,22,32,32,22,22],IVORY,0)
			_poly(c,[21,50,22,46,32,40,42,46,43,50],GOLD,0)
			_line(c,32,30,32,44,GOLD)
			for y in [6,51]:
				_poly(c,[10,y,54,y,54,y+7,10,y+7],GOLD)
				_line(c,13,y+2,39,y+2,IVORY)
		"탐사 수첩":
			_poly(c,[10,12,42,6,51,11,55,51,20,58,14,54],IVORY)
			_poly(c,[10,12,42,6,48,46,14,54],BLUE)
			_poly(c,[10,12,17,11,22,52,14,54],WOOD)
			_poly(c,[32,14,36,24,44,26,36,29,34,41,29,31,22,29,29,25],GOLD)
			_disc(c,33,28,3,SEA,1)
			for y in [17,27,37,47]: _line(c,7+y/10.0,y,17+y/10.0,y-2,GOLD,3)
			_poly(c,[31,51,40,49,41,60,36,57,32,61],RED,1)
		"환영의 찻잔":
			_ring(c,48,34,9,GOLD,4)
			_poly(c,[5,49,57,49,46,56,17,56],GOLD)
			_poly(c,[8,26,48,26,46,40,39,49,17,49,10,40],ICE)
			_poly(c,[8,26,16,21,40,21,48,26,40,31,16,31],GOLD)
			_poly(c,[13,26,19,24,38,24,43,26,38,29,18,29],WOOD,0)
			_poly(c,[18,36,28,39,38,36,28,45],SEA,0)
			for x in [21,33]:
				_line(c,x,18,x-3,13,ICE,3)
				_line(c,x-3,13,x+1,7,ICE,3)
		"보물지기 약통":
			_poly(c,[21,7,43,7,43,19,51,25,51,52,45,57,19,57,13,52,13,25,21,19],Color("#178d89"))
			_poly(c,[17,7,47,7,47,17,17,17],GOLD)
			for x in [21,27,33,39]: _line(c,x,9,x,15,WOOD,2)
			_line(c,18,27,18,47,SEA,3)
			_poly(c,[13,31,51,31,51,44,13,44],WOOD)
			_poly(c,[32,22,45,28,43,44,32,52,21,44,19,28],GOLD)
			_disc(c,32,36,9,IVORY,1)
			_line(c,32,30,32,42,RED,4)
			_line(c,26,36,38,36,RED,4)
