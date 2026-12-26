extends RefCounted

const KEYS=["투명한 피리","별빛 유리병","불씨 통","돌아오는 단추","깃털 부채","돌고래 이빨","길잡이 종","봉인된 금고","낡은 나침반","금이 간 망원경"]
const INK=Color("#101932")
const GOLD=Color("#ffc052")
const CREAM=Color("#fff0b2")
const ICE=Color("#cfffff")
const SEA=Color("#39cedb")
const BLUE=Color("#2866aa")
const RED=Color("#ef4855")
const BRONZE=Color("#a75529")

static func _poly(c,coords,fill,edge=2.2):
	var p=PackedVector2Array()
	for i in range(0,coords.size(),2): p.append(Vector2(coords[i],coords[i+1]))
	c.draw_colored_polygon(p,fill)
	if edge>0:
		p.append(p[0])
		c.draw_polyline(p,INK,edge,true)

static func _line(c,x,y,u,v,color,w=2.0):
	c.draw_line(Vector2(x,y),Vector2(u,v),color,w,true)

static func _disc(c,x,y,r,fill,edge=2.0):
	c.draw_circle(Vector2(x,y),r,fill,true,-1,true)
	if edge>0: c.draw_circle(Vector2(x,y),r,INK,false,edge,true)

static func _spark(c,x,y,r,color):
	_poly(c,[x,y-r,x+r*0.28,y-r*0.25,x+r,y,x+r*0.28,y+r*0.25,x,y+r,x-r*0.28,y+r*0.25,x-r,y,x-r*0.28,y-r*0.25],color,0)

static func paint(c:Control,key:String) -> void:
	match key:
		"투명한 피리":
			_poly(c,[6,48,45,9,56,7,54,17,15,57],Color("#85eaf5ba"))
			_line(c,11,47,46,12,ICE,2.5)
			for i in [19,25,31,37]: _disc(c,i,64-i,2,BLUE,1)
			_poly(c,[4,48,9,43,20,54,15,59],GOLD)
			_line(c,7,48,14,55,CREAM)
			_poly(c,[39,15,44,10,53,19,48,24],GOLD)
			_spark(c,23,14,7,ICE)
			_spark(c,48,39,5,GOLD)
		"별빛 유리병":
			_poly(c,[25,7,39,7,37,19,27,19],BRONZE)
			_poly(c,[23,14,41,14,41,20,38,20,38,24,49,30,53,43,48,54,40,58,24,58,16,54,11,43,15,30,26,24,26,20,23,20],SEA)
			_disc(c,32,41,16,Color("#5646af"),0)
			_line(c,25,21,39,21,GOLD,4)
			_spark(c,32,40,12,GOLD)
			_spark(c,32,40,6,CREAM)
			_spark(c,43,33,4,ICE)
			_spark(c,21,46,3,ICE)
			_line(c,17,36,21,30,ICE,3)
		"불씨 통":
			_poly(c,[11,26,18,19,46,19,53,26,49,53,42,57,22,57,15,53],BRONZE)
			_poly(c,[11,26,18,19,46,19,53,26,46,32,18,32],INK)
			_poly(c,[22,30,19,21,24,13,27,20,34,4,39,18,44,14,46,24,41,30],RED,1.5)
			_poly(c,[27,30,29,21,32,25,36,16,39,25,36,30],GOLD,0)
			_poly(c,[12,32,52,32,50,40,14,40],GOLD)
			_line(c,17,35,41,35,CREAM)
			_line(c,18,51,46,51,GOLD,3)
			for x in [23,32,41]: _disc(c,x,46,2,INK,0)
		"돌아오는 단추":
			_disc(c,32,34,19,GOLD)
			_disc(c,32,34,14,RED)
			for x in [27,37]:
				for y in [29,39]: _disc(c,x,y,2.8,INK,0)
			_line(c,27,29,37,39,CREAM,3)
			_line(c,27,39,37,29,CREAM,3)
			for w in [7,3.5]: c.draw_arc(Vector2(32,34),25,PI*0.82,PI*1.83,28,INK if w==7 else SEA,w,true)
			_poly(c,[46,8,58,22,41,19],SEA)
			_spark(c,13,51,6,ICE)
		"깃털 부채":
			for i in [-2,-1,0,1,2]:
				var joint=Vector2(32,50)
				var tip=joint+Vector2(0,-44+abs(i)*5).rotated(i*0.44)
				var side=(tip-joint).orthogonal().normalized()*8
				var mid=joint.lerp(tip,0.66)
				var pts=PackedVector2Array([joint,mid+side,tip,mid-side])
				c.draw_colored_polygon(pts,SEA if i%2==0 else BLUE)
				pts.append(joint)
				c.draw_polyline(pts,INK,2,true)
				c.draw_line(joint,joint.lerp(tip,0.85),ICE,1.5,true)
			_poly(c,[27,48,37,48,36,59,28,59],BRONZE)
			_disc(c,32,48,6,GOLD)
			_disc(c,32,48,2.5,RED,0)
		"돌고래 이빨":
			c.draw_arc(Vector2(37,19),13,PI*0.45,PI*2.3,30,INK,6,true)
			c.draw_arc(Vector2(37,19),13,PI*0.45,PI*2.3,30,GOLD,2.8,true)
			_poly(c,[27,21,48,27,46,38,40,47,29,54,12,57,21,47,25,36],ICE)
			_poly(c,[45,32,44,38,38,46,28,53,17,55,32,46],Color("#7ac4d5"),0)
			_poly(c,[26,18,51,25,48,33,24,26],GOLD)
			_disc(c,37,25,4,SEA)
			_spark(c,13,33,6,CREAM)
		"길잡이 종":
			_disc(c,32,11,6,GOLD)
			_disc(c,32,11,2.5,INK,0)
			_disc(c,32,51,7,BRONZE)
			_poly(c,[9,45,16,37,19,22,25,16,39,16,45,22,48,37,55,45,55,50,9,50],GOLD)
			_poly(c,[38,18,44,23,47,38,51,43,40,43],BRONZE,0)
			_line(c,11,44,53,44,INK)
			_line(c,22,34,25,23,CREAM,4)
			_spark(c,33,31,7,CREAM)
			for x in [-1,1]:
				_line(c,32+19*x,21,32+24*x,16,SEA,3)
				_line(c,32+20*x,28,32+27*x,27,SEA,3)
		"봉인된 금고":
			_poly(c,[7,13,48,13,57,20,57,54,15,54,7,47],BLUE)
			_poly(c,[7,13,48,13,57,20,15,20],SEA)
			_poly(c,[15,20,57,20,57,54,15,54],GOLD)
			_poly(c,[20,25,52,25,52,49,20,49],Color("#294471"))
			_line(c,22,26,49,48,RED,5)
			_line(c,49,26,22,48,RED,5)
			_disc(c,36,37,10,GOLD)
			_disc(c,36,35,3,INK,0)
			_line(c,36,36,36,43,INK,3)
			_spark(c,15,19,7,CREAM)
		"낡은 나침반":
			_disc(c,32,10,6,GOLD)
			_disc(c,32,10,3,INK,0)
			_disc(c,32,35,24,BRONZE)
			_disc(c,32,34,22,GOLD)
			_disc(c,32,34,18,Color("#21426b"))
			for i in range(8):
				var d=Vector2.RIGHT.rotated(i*PI/4)
				c.draw_line(Vector2(32,34)+d*13,Vector2(32,34)+d*17,CREAM,2,true)
			_poly(c,[19,49,27,30,37,38],ICE)
			_poly(c,[27,30,45,19,37,38],RED)
			_disc(c,32,34,4,GOLD)
			_line(c,15,24,18,27,BRONZE)
		"금이 간 망원경":
			_poly(c,[8,45,31,26,40,37,17,56],BRONZE)
			_poly(c,[4,44,10,39,22,54,16,59],GOLD)
			_poly(c,[17,33,38,14,52,32,30,48],BLUE)
			_line(c,21,34,37,20,SEA,3)
			_poly(c,[25,24,30,20,45,38,40,42],GOLD)
			_disc(c,44,20,15,GOLD)
			_disc(c,44,20,11,SEA)
			_line(c,38,17,42,13,ICE,3)
			_line(c,49,11,43,21,INK)
			_line(c,43,21,49,22,INK)
			_line(c,49,22,43,31,INK)
			_line(c,44,21,35,25,INK,1.5)
