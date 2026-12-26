extends Control

const V=preload("res://gift_icons_b.gd")
const DARK=Color("#19233a")
const LIGHT=V.LIGHT
const SKY=["222440","493765","143e65","66436d"]
const HORIZON=["708ba6","ef9a66","aee0c6","ffcb7d"]

var site:int=0:
	set(value):
		site=clampi(value,0,3)
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y=125

func _rect(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)

func _draw():
	if size.x<=0 or size.y<=0: return
	draw_set_transform(Vector2.ZERO,0,Vector2(size.x/960.0,size.y/125.0))
	var sky=Color(SKY[site])
	var sun=Color(HORIZON[site])
	for i in range(41):
		_rect(0,2*i,960,2,sky.lerp(sun,i/40.0))
	if site!=0:
		var x=[0,358,624,480][site]
		V.dot(self,x,59,55,Color(1,0.8,0.45,0.11))
		V.dot(self,x,59,39,Color(1,0.91,0.67,0.18))
		V.dot(self,x,59,28,LIGHT)
	for i in range(12):
		var x=5+(i*227+site*109)%775
		var y=14+(i*41)%47
		V.poly(self,[x,y,x+25,y-4,x+59,y-4,x+74,y-10,x+92,y-9,x+123,y-3,x+173,y],Color(1,0.92,0.78,0.22) if site else Color(0.09,0.13,0.23,0.62),0)
	for i in range(8):
		var x=i*120
		var y=43+(i*19+site*7)%23
		if site==3 and i in [3,4]: continue
		V.poly(self,[x,82,x,y+16,x+32,y+10,x+62,y,x+81,y+9,x+99,y+10,x+120,81],sky.lerp(sun,0.42),0)
	for i in range(44):
		_rect(0,81+i,960,1,sky.lerp(sun,0.53-i/90.0))
	for i in range(147):
		var x=(i*131)%905
		var y=82+(i*29)%42
		var bright=site==3 and abs(x-465)<45 or site==2 and abs(x-610)<30
		V.line(self,x,y,x+9+i%36,y,LIGHT if bright else sky.lerp(sun,0.68),1.4)
	match site:
		0: _storm()
		1: _cliff()
		2: _temple()
		3: _reunion()

func _person(x,y,color,pose):
	V.line(self,x-5,y,x,y-10,DARK,4)
	V.line(self,x+5,y,x,y-10,DARK,4)
	V.poly(self,[x-4,y-19,x+4,y-19,x+7,y-7,x-7,y-7],color,1.5)
	V.dot(self,x,y-22,4,DARK)
	V.line(self,x-4,y-17,x-10,y-11-pose*11,DARK,3)
	V.line(self,x+3,y-17,x+11,y-11-pose*13,DARK,3)
	V.line(self,x-3,y-18,x-15,y-22,color,2)

func _ship(x,y,d):
	V.line(self,x,y,x-7*d,y-62,DARK,4)
	V.poly(self,[x-6*d,y-56,x+29*d,y-22,x-2*d,y-17],Color("#e7ceb0"))
	V.poly(self,[x-10*d,y-48,x-35*d,y-16,x-6*d,y-18],Color("#b89687"))
	V.poly(self,[x-8*d,y-62,x-33*d,y-60,x-17*d,y-54,x-7*d,y-53],V.RED,1)
	V.poly(self,[x-49*d,y-8,x+46*d,y-16,x+28*d,y+3,x-26*d,y+7],DARK,0)
	V.line(self,x-39*d,y-4,x+36*d,y-11,V.GOLD,2)

func _storm():
	V.poly(self,[515,0,475,35,497,33,439,94,510,46,491,51,523,30,497,30,531,0],Color("#c2deff"),0)
	_ship(296,89,-1)
	_ship(685,87,1)
	for i in range(11):
		var x=mini(i*88,872)
		var y=88+(i*17)%18
		V.poly(self,[x,125,x,y+10,x+31,y,x+52,y-8,x+81,y-3,x+57,y+4,x+88,y+19,x+88,125],Color("#203c5c"),0)
		V.line(self,x+31,y,x+52,y-8,V.AQUA,2)
		V.line(self,x+52,y-8,x+81,y-3,LIGHT,2)
	for i in range(94):
		var x=12+(i*137)%948
		var y=(i*31)%105
		V.line(self,x,y,x-10,y+19,Color(0.7,0.86,1,0.4),1.5)

func _cliff():
	V.poly(self,[0,24,126,36,178,69,238,87,209,125,0,125],DARK,0)
	V.poly(self,[355,82,512,72,660,80,821,49,960,36,960,125,426,125,405,99],DARK,0)
	V.poly(self,[355,82,512,72,660,80,821,49,960,36,960,47,822,60,659,88,517,79,382,90],Color("#b95d43"),0)
	for i in range(6):
		var x=452+i*83
		V.poly(self,[x,94,x+36,85,x+19,110,x+2,125],Color("#3f3851"),0)
	for x in [557,600,643]:
		V.line(self,x,78,x,43,DARK,7)
		V.line(self,x-14,56,x+14,56,DARK,6)
		V.line(self,x-4,53,x+4,53,V.GOLD,4)
		V.dot(self,x,42,6,DARK)
	_person(493,74,V.RED,1)
	V.line(self,501,53,531,37,LIGHT,2)
	V.line(self,494,57,507,50,V.GOLD,3)

func _temple():
	V.poly(self,[110,125,211,88,402,73,500,91,637,125],DARK,0)
	for i in range(7):
		_rect(299-9*i,86+6*i,86+18*i,3,Color("#839499"))
	for x in [254,297,388,430]:
		_rect(x,41,9,46,Color("#a34137"))
		_rect(x-3,81,15,6,V.GOLD)
	for i in range(2):
		var y=47-i*18
		var w=123-i*32
		V.poly(self,[342-w,y-11,342-w+29,y-7,342,y-24,342+w-29,y-7,342+w,y-11,342+w-21,y+4,342-w+21,y+4],DARK,0)
		V.line(self,342-w+21,y+2,342+w-21,y+2,V.GOLD,2)
	for x in [279,414]:
		V.line(self,x,50,x,63,DARK,2)
		V.dot(self,x,66,7,V.RED,1.5)
		V.dot(self,x,66,4,V.GOLD)
	_person(343,85,V.BLUE,0)
	_ship(760,100,1)

func _reunion():
	_ship(254,89,1)
	_ship(708,89,-1)
	V.poly(self,[0,112,266,105,396,99,558,99,695,105,960,112,960,125,0,125],DARK,0)
	for i in range(4):
		V.line(self,300,106+i*6,660,106+i*6,Color("#975a4a"),2)
	for i in range(6):
		var x=379+i*36+(22 if i>=3 else 0)
		_person(x,101,[V.BLUE,V.GOLD,V.RED,V.AQUA,V.PINK,Color("#996cc3")][i],i%2)
	for i in range(8):
		var x=318+i*45
		var y=19+(i*7)%17
		V.line(self,x-7,y-4,x,y,DARK,2)
		V.line(self,x,y,x+7,y-4,DARK,2)

