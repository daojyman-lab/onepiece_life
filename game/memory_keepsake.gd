extends Control

const V=preload("res://gift_icons_b.gd")
const INK=V.INK
const GOLD=V.GOLD
const LIGHT=V.LIGHT
const BRONZE=Color("#a45227")
const FACES=["164666","393461","195653","5f354f","32437a","753e36"]
const GEMS=["67f3df","efaaff","ffe981","ffc082","77d8ff","ff97a0"]

var memory_id:int=0:
	set(value):
		memory_id=value
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _ring(center:Vector2,radius:float,col:Color,width:float):
	draw_arc(center,radius,0,TAU,64,col,width,true)

func _hand(center:Vector2,angle:float,length:float,w:float,col:Color):
	var direction=Vector2.from_angle(angle)
	var across=direction.orthogonal()*w
	var tip=center+direction*length
	var base=center+direction*length*0.32
	var tail=center-direction*length*0.22
	var a=base+across
	var b=base-across
	V.poly(self,[tip.x,tip.y,a.x,a.y,tail.x,tail.y,b.x,b.y],col,1)

func _draw():
	var s=minf(size.x,size.y)/104.0
	if s<=0: return
	draw_set_transform(size*0.5-Vector2(52,52)*s,0,Vector2.ONE*s)
	var index=posmod(memory_id,6)
	var face=Color(FACES[index])
	var gem=Color(GEMS[index])
	var minute=TAU*posmod(memory_id*17+9,60)/60.0-PI/2
	var hour=TAU*posmod(memory_id*5+10,12)/12.0-PI/2
	var bearing=TAU*posmod(memory_id*11+4,37)/37.0-PI/2
	var center=Vector2(43,55)
	# A loose brass chain loops behind the winding crown.
	for i in range(10):
		var a=-PI+PI*i/10.0
		var link=Vector2(69+22*cos(a),26+18*sin(a))
		_ring(link,4,INK,4)
		_ring(link,4,GOLD if i%2==0 else BRONZE,2)
	for i in range(6):
		var link=Vector2(91-2*sin(i),26+i*7)
		_ring(link,4,INK,4)
		_ring(link,4,GOLD,2)
	_ring(Vector2(43,12),8,INK,6)
	_ring(Vector2(43,12),8,GOLD,3)
	V.poly(self,[35,16,51,16,49,25,37,25],BRONZE,2)
	for x in [38,42,46,49]: V.line(self,x,17,x,22,GOLD,2)
	V.dot(self,43,57,38,BRONZE,2)
	V.dot(self,43,54,37,GOLD,1.5)
	draw_arc(center,35,3.25,5.85,32,LIGHT,3,true)
	_ring(center,32,BRONZE,2)
	V.dot(self,43,55,30,face,1.5)
	_ring(center,27,gem.darkened(0.42),1)
	for i in range(36):
		var direction=Vector2.from_angle(TAU*i/36.0)
		var major=i%3==0
		draw_line(center+direction*(21 if major else 24),center+direction*26,LIGHT if major else GOLD,2.6 if major else 1,true)
	# Small paper boat suspended above the waves.
	V.poly(self,[32,66,53,66,48,71,37,71],gem,0)
	V.poly(self,[41,59,41,65,34,65],LIGHT,0)
	V.poly(self,[43,57,43,65,50,65],GOLD,0)
	V.line(self,37,73,47,73,gem,1.2)
	_hand(center,hour,18,3.5,GOLD)
	_hand(center,minute,24,2,LIGHT)
	V.dot(self,43,55,4,GOLD,1)
	V.dot(self,43,55,2,gem)
	V.star(self,18,30)
	# The smaller compass hangs over the lower bezel.
	var compass=Vector2(78,76)
	V.dot(self,78,77,22,BRONZE,2)
	V.dot(self,78,75,21,GOLD,1)
	V.dot(self,78,76,17,LIGHT,2)
	for i in range(8):
		var d=Vector2.from_angle(TAU*i/8.0)
		draw_line(compass+d*11,compass+d*16,face,2,true)
	_hand(compass,bearing+PI,15,4,face)
	_hand(compass,bearing,16,4,V.RED)
	V.dot(self,78,76,3,GOLD,1)
	V.star(self,92,60)
