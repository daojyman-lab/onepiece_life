extends RefCounted

const KEYS=["무명 검","양업물 검","대업물 검","이름난 강철창","최상대업물 검","흑도","가죽 장갑","강철 너클","거인족의 건틀릿","낡은 권총"]
const INK=Color("211d33")
const BRASS=Color("e99e39")
const GLINT=Color("fff1a0")
const STEEL=Color("8da9c7")
const EDGE=Color("e9fbff")
const LEATHER=Color("91432d")
const RED=Color("e44250")
const TEAL=Color("27b6ac")

static func _path(xy:Array) -> PackedVector2Array:
	var p=PackedVector2Array()
	for i in range(0,xy.size(),2): p.append(Vector2(xy[i],xy[i+1]))
	return p

static func _plate(c,xy:Array,color:Color,outline=true):
	var p=_path(xy)
	c.draw_colored_polygon(p,color)
	if outline:
		p.append(p[0])
		c.draw_polyline(p,INK,2.4,true)

static func _line(c,xy:Array,color:Color,width:float=2.0):
	c.draw_polyline(_path(xy),color,width,true)

static func _pin(c,x:float,y:float,r:float=3.0):
	c.draw_circle(Vector2(x,y),r+1.3,INK,true,-1.0,true)
	c.draw_circle(Vector2(x,y),r,BRASS,true,-1.0,true)
	c.draw_circle(Vector2(x-0.6,y-0.6),r*0.52,GLINT,true,-1.0,true)

static func _grip(c,wrap:Color):
	_plate(c,[6,51,22,35,29,42,13,58],LEATHER)
	for i in range(4):
		_line(c,[10+i*3,49-i*3,15+i*3,54-i*3],wrap,2.5)
	_plate(c,[4,52,8,48,16,56,12,60],BRASS)
	_line(c,[7,52,12,57],GLINT,1.5)

static func paint(c:Control,key:String) -> void:
	match key:
		"무명 검":
			_grip(c,Color("da8552"))
			_plate(c,[19,36,46,9,57,6,54,17,27,44],STEEL)
			_plate(c,[24,39,55,8,52,16,27,41],EDGE,false)
			_line(c,[26,34,46,14],Color("537699"),1.6)
			_plate(c,[12,31,16,27,36,47,32,51],BRASS)
			_line(c,[16,30,33,47],GLINT)
			_pin(c,24,39,2)
		"양업물 검":
			_grip(c,TEAL)
			_plate(c,[18,37,36,15,46,11,59,4,53,17,42,28,27,43],Color("3c8bb6"))
			_plate(c,[25,39,48,17,56,9,51,17,27,42],EDGE,false)
			_line(c,[26,32,38,18,46,14],Color("89eced"),2.5)
			_plate(c,[12,26,21,31,27,36,34,43,38,52,28,46,18,36],BRASS)
			_plate(c,[18,37,25,32,31,39,24,45],TEAL)
			_pin(c,25,38,2)
		"대업물 검":
			_grip(c,RED)
			_plate(c,[16,33,37,10,57,5,54,24,30,47],STEEL)
			_plate(c,[18,33,38,12,54,7,24,39],EDGE,false)
			_plate(c,[28,43,52,17,52,23,30,45],Color("52668c"),false)
			_line(c,[28,35,48,15],INK,3)
			_line(c,[29,34,46,17],BRASS,1.4)
			_plate(c,[9,34,11,24,21,29,34,42,40,52,29,54,28,46,17,35],BRASS)
			_plate(c,[17,39,24,31,32,39,24,47],Color("b52b45"))
			_line(c,[20,39,24,35,27,38],GLINT)
		"이름난 강철창":
			_line(c,[6,58,43,21],INK,9)
			_line(c,[6,58,43,21],LEATHER,5)
			_line(c,[7,56,40,23],BRASS,1.6)
			for i in [0,1,4,5,6]:
				_line(c,[7+i*3,52-i*3,12+i*3,57-i*3],GLINT,2)
			_plate(c,[31,27,30,18,44,14,60,4,52,23,43,33,36,32],STEEL)
			_plate(c,[32,25,32,20,45,16,56,8,36,28],EDGE,false)
			_line(c,[36,28,54,10],INK,1.6)
			_plate(c,[37,28,44,39,53,43,45,44,49,54,36,44,32,33],RED)
			_plate(c,[26,27,31,22,42,33,37,38],BRASS)
			_line(c,[29,26,38,35],GLINT)
		"최상대업물 검":
			_grip(c,Color("a66fde"))
			_plate(c,[17,35,32,12,42,14,57,3,56,20,47,25,49,31,29,46],Color("6651a6"))
			_plate(c,[19,35,33,14,42,16,55,6,38,25,29,28],Color("bea3fa"),false)
			_plate(c,[28,42,44,27,46,30,30,44],EDGE,false)
			_line(c,[28,35,37,23,42,22,52,11],GLINT,2)
			_plate(c,[6,26,19,29,21,22,29,35,41,42,35,45,39,57,25,49,16,39],BRASS)
			_line(c,[10,29,18,36,29,46,35,51],GLINT)
			_plate(c,[17,38,21,30,32,31,33,41,26,46],INK)
			_plate(c,[20,38,23,33,30,33,30,39,26,43],Color("5ce8d9"),false)
			_line(c,[22,38,25,35,28,35],EDGE)
		"흑도":
			_grip(c,INK)
			_plate(c,[18,36,34,25,46,14,57,3,55,16,47,30,28,45],Color("39324b"))
			_plate(c,[26,41,44,28,54,15,47,29,29,44],Color("d0c6f4"),false)
			_line(c,[25,36,37,28,36,31,47,21,52,13],RED,2)
			_plate(c,[11,23,21,30,33,42,40,53,27,48,15,36],INK)
			_line(c,[15,29,34,48],BRASS,3)
			_pin(c,24,39,5)
			c.draw_circle(Vector2(24,39),2.6,RED)
		"가죽 장갑":
			_plate(c,[16,46,9,33,8,18,13,15,17,17,17,11,22,8,28,11,33,7,39,10,45,9,50,14,51,30,55,37,45,51],LEATHER)
			for x in [18,28,39]:
				_line(c,[x,13,x+1,24,x-2,27],INK,2.4)
				_line(c,[x+3,13,x+4,21],Color("ee9757"),2)
			_plate(c,[48,19,55,21,56,30,43,40,28,33,31,26,43,28],Color("bc6039"))
			_line(c,[33,29,42,32,51,25],Color("f9a865"),2)
			_plate(c,[14,42,48,39,50,55,18,58],LEATHER)
			_line(c,[17,47,48,44],INK,4)
			_plate(c,[26,43,39,42,40,52,27,53],BRASS)
			_line(c,[30,48,36,47],INK,3)
			_pin(c,21,52,2)
		"강철 너클":
			_plate(c,[5,27,8,16,18,13,23,9,33,11,42,8,54,13,60,25,56,35,46,40,44,47,49,54,20,54,22,46,15,39,7,36],STEEL)
			_line(c,[8,24,11,18,19,16,24,12,34,14,42,11,52,16],EDGE,2.2)
			_plate(c,[17,37,48,35,40,44,25,45],INK)
			for i in range(4):
				var center=Vector2(14+12*i,[27,23,22,25][i])
				c.draw_circle(center,7,BRASS,true,-1.0,true)
				c.draw_circle(center,5.2,INK,true,-1.0,true)
				c.draw_circle(center,3.7,Color("483c59"),true,-1.0,true)
			_line(c,[24,50,44,49],GLINT,2)
			_pin(c,32,49,2)
		"거인족의 건틀릿":
			_plate(c,[8,25,12,12,22,7,45,7,54,14,57,27,52,42,46,56,17,56,10,41],Color("435374"))
			for i in range(4):
				var x=10+i*11
				var y=[15,10,10,14][i]
				_plate(c,[x,y,x+6,y-4,x+11,y+1,x+10,y+13,x+2,y+14],STEEL)
				_line(c,[x+2,y+1,x+6,y-1,x+9,y+2],EDGE)
				_pin(c,x+6,y+7,2.5)
			_plate(c,[10,30,30,23,55,29,48,42,32,48,15,42],BRASS)
			_plate(c,[20,33,31,26,45,33,32,44],RED)
			_plate(c,[26,33,31,29,37,33,32,39],GLINT,false)
			_plate(c,[13,44,32,49,51,44,48,57,32,60,16,57],STEEL)
			_line(c,[17,48,32,52,47,48],EDGE,2.3)
			_pin(c,32,54,3)
		"낡은 권총":
			_line(c,[23,35,29,43,38,39,36,29],INK,6)
			_line(c,[23,35,29,43,38,39,36,29],BRASS,2)
			_plate(c,[7,48,14,39,13,31,27,24,52,12,56,23,35,34,26,37,20,46,19,56,11,58],LEATHER)
			_plate(c,[21,24,51,9,57,19,26,33],STEEL)
			_line(c,[25,24,51,12],EDGE,2)
			_plate(c,[47,10,53,6,60,19,54,22],BRASS)
			_line(c,[51,10,56,19],GLINT,1.7)
			_plate(c,[17,29,11,21,15,16,21,18,18,21,24,25],STEEL)
			_line(c,[13,45,17,39,18,34],BRASS,2)
			_plate(c,[7,47,20,50,19,57,11,59,5,54],BRASS)
			_pin(c,22,31,5)
			_pin(c,41,25,2)
