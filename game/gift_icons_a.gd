extends RefCounted

const KEYS=["수선 가위","훈련 목검","검은 깃펜","낚싯바늘","서리 핀","물결 동전","도금 단추","두꺼운 붕대","종이 갈매기","붉은 끈"]
const INK=Color("241e37")
const GOLD=Color("ffbc40")
const SUN=Color("fff3a2")
const STEEL=Color("9dbbde")
const LIGHT=Color("edfcff")
const RED=Color("fa4857")

static func _points(coords:Array) -> PackedVector2Array:
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2): points.append(Vector2(coords[i],coords[i+1]))
	return points

static func _poly(c,coords:Array,color:Color,outline=true):
	var points=_points(coords)
	c.draw_colored_polygon(points,color)
	if outline:
		points.append(points[0])
		c.draw_polyline(points,INK,2.4,true)

static func _line(c,coords:Array,color:Color,w:float):
	c.draw_polyline(_points(coords),color,w,true)

static func _dot(c,x:float,y:float,r:float,color:Color):
	c.draw_circle(Vector2(x,y),r,color,true,-1.0,true)

static func _eye(c,x:float,y:float,r:float):
	_dot(c,x,y,r+2,INK)
	_dot(c,x,y,r,GOLD)
	_dot(c,x,y,r-3,INK)
	c.draw_arc(Vector2(x,y),r-1,3.35,5.25,12,SUN,1.6,true)

static func paint(c:Control,key:String) -> void:
	match key:
		"수선 가위":
			_poly(c,[21,47,36,25,51,8,49,19,26,50],STEEL)
			_poly(c,[43,49,17,20,14,7,32,24,47,44],LIGHT)
			_line(c,[20,17,39,41],STEEL,2)
			_eye(c,20,48,9)
			_eye(c,46,48,9)
			_dot(c,33,32,5,INK)
			_dot(c,33,32,3,GOLD)
			_dot(c,32,31,1,SUN)
		"훈련 목검":
			_poly(c,[8,51,23,35,29,41,14,57],Color("873f34"))
			for i in range(3): _line(c,[12+i*3,49-i*3,16+i*3,53-i*3],GOLD,1.7)
			_poly(c,[21,34,46,7,56,7,55,17,30,43],Color("df8643"))
			_poly(c,[23,34,47,9,53,9,26,38],Color("ffd182"),false)
			_line(c,[32,34,48,18],Color("ab5533"),1.6)
			_poly(c,[13,30,18,26,38,46,34,51,24,43],GOLD)
			_line(c,[17,30,33,46],SUN,2)
			_dot(c,26,38,3,INK)
		"검은 깃펜":
			_poly(c,[17,46,15,35,20,23,23,28,25,17,36,10,36,16,41,8,56,5,54,21,43,27,50,27,42,36,31,38,35,41],Color("40335f"))
			_poly(c,[19,39,26,30,28,21,36,16,34,23,50,10],Color("9076bb"),false)
			_line(c,[24,40,37,32,44,30],Color("7664a8"),2)
			_line(c,[9,57,25,36,47,15],INK,5)
			_line(c,[9,57,25,36,47,15],GOLD,2.2)
			_poly(c,[7,59,10,49,16,47,15,54],SUN)
		"낚싯바늘":
			var hook=[22,16,19,39,21,47,27,53,36,54,43,51,48,44,49,33]
			_line(c,hook,INK,10)
			_line(c,hook,STEEL,5.5)
			_line(c,[21,22,19,39,22,47,27,51,36,52],LIGHT,1.6)
			_poly(c,[39,36,50,20,53,40,49,37,47,33],LIGHT)
			_eye(c,23,12,6)
			for i in range(3): _line(c,[17,19+i*3,26,20+i*3],RED,2.3)
		"서리 핀":
			_poly(c,[26,34,35,37,19,59],STEEL)
			for i in range(6):
				var ray=Vector2.RIGHT.rotated(i*PI/3)
				var base=Vector2(35,26)
				var tip=base+ray*20
				var fork=base+ray*11
				var branch=ray.orthogonal()*5
				for color in [INK,Color("7ceaff")]:
					var w=6.0 if color==INK else 2.6
					c.draw_line(base,tip,color,w,true)
					for signum in [-1,1]: c.draw_line(fork,tip-ray*4+branch*signum,color,w,true)
			_poly(c,[35,16,44,26,35,36,26,26],GOLD)
			_poly(c,[35,20,40,26,35,32,30,26],LIGHT,false)
		"물결 동전":
			_dot(c,32,34,25,INK)
			_dot(c,32,34,22,Color("be662b"))
			_dot(c,32,30,23,INK)
			_dot(c,32,30,21,GOLD)
			_dot(c,32,30,16,Color("9b4a27"))
			_dot(c,32,30,14,Color("227e9f"))
			_poly(c,[19,35,23,33,28,24,34,21,40,23,43,27,36,26,34,30,37,34,44,33,40,39,31,39,27,36],SUN,false)
			c.draw_arc(Vector2(32,30),19,3.4,5.45,20,SUN,2.4,true)
		"도금 단추":
			_dot(c,32,33,24,INK)
			_dot(c,32,33,21,GOLD)
			_dot(c,32,33,17,Color("b16931"))
			_dot(c,32,33,15,Color("ffdb72"))
			for i in range(16):
				var p=Vector2(32,33)+Vector2.RIGHT.rotated(i*PI/8)*19
				_dot(c,p.x,p.y,1.3,SUN)
			for x in [26,38]:
				for y in [27,39]: _dot(c,x,y,4,INK)
			_line(c,[26,27,38,39],Color("a53641"),4)
			_line(c,[26,39,38,27],RED,4)
			_line(c,[26,38,37,27],Color("ffb69d"),1.2)
		"두꺼운 붕대":
			_poly(c,[24,33,54,26,59,41,48,48,28,52],Color("ffe8b2"))
			_poly(c,[8,24,30,12,40,14,47,23,47,35,42,42,21,52,12,48,7,38],Color("fff3ce"))
			for x in [13,20,27]: _line(c,[x,23,x+8,25,x+13,36,x+12,43],Color("d9ae86"),1.8)
			_poly(c,[19,19,27,15,39,43,31,47],Color("e8bc8d"),false)
			_dot(c,19,37,15,INK)
			_dot(c,19,37,13,Color("ffdfaf"))
			_dot(c,19,37,9,Color("c6835c"))
			_dot(c,19,37,7,SUN)
			_dot(c,19,37,4,INK)
			_poly(c,[38,18,48,15,50,24,41,27],GOLD)
		"종이 갈매기":
			_poly(c,[8,29,15,21,26,22,21,6,44,25,57,21,49,32,56,38,38,39,25,54,24,36],STEEL)
			_poly(c,[16,22,27,23,44,26,25,35],LIGHT)
			_poly(c,[25,35,52,10,43,34,25,54],Color("d2ecff"))
			_poly(c,[28,35,49,15,35,36],LIGHT,false)
			_poly(c,[6,30,15,22,20,27],GOLD)
			_dot(c,20,25,1.5,INK)
		"붉은 끈":
			var loops=[[32,30,18,14,10,15,7,23,11,31,19,33,32,30,44,14,52,13,57,20,55,27,48,32,32,30],[31,32,24,45,15,53],[34,32,42,42,50,47]]
			for w in [9,5,1.5]:
				for loop in loops: _line(c,loop,INK if w==9 else (RED if w==5 else Color("ff9580")),w)
			_eye(c,32,31,7)
			_poly(c,[10,51,15,48,20,54,14,58],GOLD)
			_poly(c,[46,49,50,42,56,46,53,53],GOLD)
