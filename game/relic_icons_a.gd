extends RefCounted

const KEYS=["승선 명부","해적단 깃발","대형 식탁","교대 종","비상 식량통","경비대 배지","은빛 나침반","새벽 장터 표찰","수집가의 안경","단골 도장"]
const INK=Color("251d35")
const GOLD=Color("ef9e37")
const SUN=Color("ffe489")
const RED=Color("eb4553")
const SKY=Color("88e6ed")
const BLUE=Color("28779e")
const PAPER=Color("ffefc5")
const SILVER=Color("a8bfd9")
const WHITE=Color("f5fcff")
const OAK=Color("a25036")

static func _path(coords:Array) -> PackedVector2Array:
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2): points.append(Vector2(coords[i],coords[i+1]))
	return points

static func _face(c,coords:Array,tint:Color,edge=true):
	var points=_path(coords)
	c.draw_colored_polygon(points,tint)
	if edge:
		points.append(points[0])
		c.draw_polyline(points,INK,2.5,true)

static func _line(c,coords:Array,tint:Color,width:float=2.0):
	c.draw_polyline(_path(coords),tint,width,true)

static func _dot(c,x:float,y:float,r:float,tint:Color):
	c.draw_circle(Vector2(x,y),r,tint,true,-1.0,true)

static func _stud(c,x:float,y:float,r:float):
	_dot(c,x,y,r+1.7,INK)
	_dot(c,x,y,r,GOLD)
	_dot(c,x-r*0.22,y-r*0.26,r*0.55,SUN)

static func paint(c:Control,key:String) -> void:
	match key:
		"승선 명부":
			_face(c,[10,10,46,6,51,10,55,51,18,58,13,54],OAK)
			_face(c,[15,48,52,43,53,50,18,56],PAPER)
			_face(c,[10,10,47,6,52,44,15,50],BLUE)
			_line(c,[16,11,21,48],INK,3)
			_line(c,[20,13,44,10,48,40,25,44],SUN,1.5)
			_face(c,[24,17,42,15,43,22,25,24],PAPER)
			for y in [29,35]:
				_dot(c,28,y,1.5,SUN)
				_line(c,[32,y,43,y-2],PAPER,1.5)
			_face(c,[36,48,43,47,44,58,40,55,37,60],RED)
		"해적단 깃발":
			_line(c,[14,57,9,9],INK,8)
			_line(c,[14,57,9,9],GOLD,3.5)
			_face(c,[10,12,26,7,42,14,58,11,50,24,59,36,43,40,27,33,13,39],Color("4b3866"))
			_face(c,[12,13,26,9,42,16,55,13,52,18,42,20,26,13,12,17],RED,false)
			_line(c,[18,34,27,31,43,38,53,35],SUN,1.8)
			_face(c,[21,22,32,23,37,16,43,30,33,27,26,30],PAPER)
			_dot(c,36,23,1.7,INK)
			_stud(c,9,8,4)
			_line(c,[9,48,17,47],SUN,3)
		"대형 식탁":
			for x in [11,43]:
				_face(c,[x,30,x+9,30,x+8,54,x+2,54],OAK)
				_line(c,[x+3,37,x+4,51],GOLD)
			_face(c,[5,28,59,28,59,36,5,36],OAK)
			_face(c,[5,28,15,12,49,12,59,28],Color("e58d44"))
			_line(c,[7,30,57,30],SUN)
			_face(c,[24,12,38,12,42,41,33,46,22,41],RED)
			_line(c,[24,37,40,37],SUN,2.5)
			for x in [16,48]:
				_dot(c,x,23,5.5,INK)
				_dot(c,x,23,4.2,PAPER)
				_dot(c,x,23,2.3,GOLD)
			_face(c,[26,22,27,17,31,14,36,16,38,22],SUN)
			_line(c,[30,17,32,20],OAK)
		"교대 종":
			_stud(c,32,11,6)
			_dot(c,32,10,3,INK)
			_stud(c,32,50,6)
			_face(c,[9,46,16,37,18,24,23,17,32,14,41,17,46,24,48,37,55,46],GOLD)
			_face(c,[18,40,21,25,26,19,32,18,27,26,25,40],SUN,false)
			_face(c,[36,18,43,23,46,39,40,39],OAK,false)
			_face(c,[9,43,55,43,56,49,8,49],SUN)
			_line(c,[17,37,47,37],OAK,2.5)
			_line(c,[6,32,6,24,10,18],SUN,3)
			_line(c,[58,32,58,24,54,18],SUN,3)
		"비상 식량통":
			_face(c,[10,17,54,17,51,52,45,56,19,56,13,52],BLUE)
			_face(c,[15,22,22,22,24,52,18,51],SKY,false)
			_face(c,[8,11,55,11,57,20,7,20],SILVER)
			_line(c,[11,14,53,14],WHITE,2)
			_face(c,[10,27,54,27,52,46,12,46],PAPER)
			_face(c,[18,36,25,31,34,31,40,35,46,31,46,42,40,38,34,42,25,42],RED)
			_dot(c,26,35,1.6,INK)
			_line(c,[15,51,49,51],SUN,2)
			_line(c,[23,11,25,6,39,6,41,11],INK,3)
		"경비대 배지":
			_face(c,[32,5,44,12,56,13,53,34,46,47,32,58,18,47,11,34,8,13,20,12],GOLD)
			_face(c,[32,11,42,16,50,18,47,34,42,42,32,51,22,42,17,34,14,18,22,16],BLUE)
			_face(c,[32,12,32,49,23,41,18,33,15,19,23,17],Color("409bc0"),false)
			_face(c,[32,16,36,25,46,26,38,33,40,43,32,37,24,43,26,33,18,26,28,25],SUN)
			_dot(c,32,30,4,GOLD)
			_line(c,[11,15,20,14,31,8],PAPER,2)
		"은빛 나침반":
			_dot(c,32,9,7,INK)
			_dot(c,32,9,5,SILVER)
			_dot(c,32,9,3,INK)
			_dot(c,32,35,25,INK)
			_dot(c,32,35,22,SILVER)
			_dot(c,32,35,18.5,INK)
			_dot(c,32,35,16.5,Color("244568"))
			c.draw_arc(Vector2(32,35),20.5,3.1,5.4,28,WHITE,2.5,true)
			for i in range(12):
				var ray=Vector2.UP.rotated(i*TAU/12)
				c.draw_line(Vector2(32,35)+ray*15,Vector2(32,35)+ray*(11 if i%3==0 else 13),SUN,1.5,true)
			_face(c,[42,19,37,38,22,51,27,32],WHITE)
			_face(c,[42,19,37,38,27,32],RED)
			_stud(c,32,35,3)
		"새벽 장터 표찰":
			_line(c,[35,18,38,7,50,5,55,11,49,21],INK,5)
			_line(c,[35,18,38,7,50,5,55,11,49,21],SUN)
			_face(c,[5,36,31,11,53,16,58,35,32,59],OAK)
			_face(c,[6,34,31,10,52,15,56,33,30,56],GOLD)
			_face(c,[11,34,32,15,48,19,51,32,30,51],PAPER,false)
			_dot(c,42,23,5,INK)
			_dot(c,42,23,3,GOLD)
			_dot(c,27,34,8,RED)
			_face(c,[16,35,38,35,29,46],BLUE,false)
			_line(c,[17,35,37,35],INK,2)
			_line(c,[27,22,27,25],OAK)
			_line(c,[17,27,20,29],OAK)
		"수집가의 안경":
			_line(c,[6,34,15,13,22,12],INK,5)
			_line(c,[58,34,49,13,42,12],INK,5)
			_line(c,[23,34,32,28,41,34],INK,7)
			_line(c,[23,34,32,28,41,34],GOLD,3)
			for x in [18,46]:
				_dot(c,x,36,14,INK)
				_dot(c,x,36,12,GOLD)
				_dot(c,x,36,9.5,INK)
				_dot(c,x,36,8,BLUE)
				_line(c,[x-6,38,x+1,30],SKY,3)
				_line(c,[x-2,42,x+5,34],SKY,1.5)
				_dot(c,x-3,32,2,WHITE)
			_dot(c,32,29,2,SUN)
		"단골 도장":
			_face(c,[9,41,53,41,56,53,51,57,13,57,8,53],RED)
			_face(c,[9,38,55,38,58,48,6,48],OAK)
			_line(c,[10,44,54,44],GOLD,3)
			_line(c,[13,52,51,52],Color("ff98a0"),2)
			_face(c,[18,39,24,32,23,24,19,19,20,12,25,7,39,7,44,12,45,19,41,24,40,32,46,39],Color("b93344"))
			_face(c,[22,16,25,10,35,9,29,15,28,24,24,21],Color("ff7170"),false)
			_face(c,[22,25,42,25,42,30,22,30],SUN)
			_stud(c,34,17,4)
