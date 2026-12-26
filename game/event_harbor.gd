extends RefCounted

const V=preload("res://gift_icons_b.gd")
const DARK=Color("#25243f")
const WOOD=Color("#703d41")
const LAMP=Color("#ffcf70")
const CANVAS=["d45250","309898","795995","dd833d","376ea3","b43f69"]
const SKY=["524880","375b8a","79557e"]
const DAWN=["ffb577","ffd298","ff9983"]

static func _rect(c,x,y,w,h,col):
	c.draw_rect(Rect2(x,y,w,h),col)

static func _house(c,x,y,w,shade,style):
	_rect(c,x,y,w,114-y,shade)
	V.poly(c,[x-3,y+1,x+w*0.4,y-10-style*3,x+w+3,y+1],shade,0)
	_rect(c,x+4,y-9,3,11,shade)
	for j in range(2):
		for i in range(3):
			if (i+j+style)%3!=0:
				_rect(c,x+4+i*w*0.29,y+4+j*9,3,5,LAMP.darkened(0.16*j))

static func _boat(c,x,y,s,tint):
	V.line(c,x,y,x,y-69*s,DARK,2)
	V.poly(c,[x+1,y-68*s,x+18*s,y-64*s,x+1,y-60*s],tint,0)
	V.poly(c,[x+3,y-58*s,x+31*s,y-12*s,x+3,y-9*s],Color("#ffe0ae"),1.2)
	V.poly(c,[x-3,y-48*s,x-23*s,y-11*s,x-3,y-9*s],Color("#de9a78"),1.2)
	V.poly(c,[x-34*s,y-6*s,x+35*s,y-7*s,x+24*s,y+4*s,x-22*s,y+4*s],WOOD,1.5)
	V.line(c,x-27*s,y-4*s,x+27*s,y-5*s,LAMP,1.5)
	V.line(c,x-23*s,y+7*s,x+10*s,y+7*s,DARK,2)
	V.line(c,x-5*s,y+10*s,x+18*s,y+10*s,DARK,1)

static func _stall(c,x,y,index):
	var cloth=Color(CANVAS[index%6])
	_rect(c,x,y+30,124,76,DARK)
	for dx in [4,115]:
		_rect(c,x+dx,y,6,105,WOOD)
		_rect(c,x+dx,y,2,105,LAMP)
	for i in range(7):
		var color=cloth if i%2==0 else Color("#ffdfa8")
		var a=x+i*17-5
		var b=x+i*19-5
		V.poly(c,[a,y,a+17,y,b+19,y+30,b,y+30],color,1)
		V.poly(c,[b,y+30,b+19,y+30,b+19,y+37,b+10,y+42,b,y+37],color.darkened(0.16),1)
	V.line(c,x-6,y,x+115,y,WOOD,4)
	for dx in [17,104]:
		V.line(c,x+dx,y+39,x+dx,y+52,LAMP,1)
		V.dot(c,x+dx,y+55,9,Color(1,0.56,0.18,0.16))
		V.dot(c,x+dx,y+55,5,LAMP,1.5)
		V.dot(c,x+dx,y+54,2,V.LIGHT)
	for i in range(3):
		var fruit=Color(["ffb43d","a7be57","f26454","986691"][(index+i)%4])
		for row in range(3):
			for k in range(4-row):
				var px=x+13+i*37+k*8+row*4
				var py=y+81-row*7
				V.dot(c,px,py,4.7,fruit,0.8)
				V.dot(c,px-1,py-2,1.2,V.LIGHT)
		_rect(c,x+7+i*37,y+83,35,13,WOOD)
		_rect(c,x+7+i*37,y+83,35,3,Color("#ce8055"))
	_rect(c,x-3,y+96,128,22,WOOD)
	_rect(c,x-4,y+96,130,4,Color("#eca365"))

static func paint(c:Control,variant:int) -> void:
	var n=posmod(variant,54)
	var sky=Color(SKY[n%3])
	var dawn=Color(DAWN[n%3])
	for i in range(52):
		_rect(c,0,2*i,960,2,sky.lerp(dawn,pow(i/51.0,0.8)))
	var sun=406+(n*37)%150
	V.dot(c,sun,81,58,Color(1,0.83,0.48,0.11))
	V.dot(c,sun,81,42,Color(1,0.85,0.48,0.2))
	V.dot(c,sun,81,30,Color("#fff0ab"))
	for i in range(15):
		var x=15+(i*193+n*23)%795
		var y=11+(i*37+n)%54
		V.poly(c,[x,y,x+23,y-3,x+45,y-3,x+56,y-6,x+84,y-2,x+130,y],Color(1,0.83,0.76,0.32),0)
	for i in range(12):
		var x=i*80
		var y=61+(i*17+n*5)%32
		V.poly(c,[x,104,x,y+8,x+37,y,x+55,y+3,x+80,y+12,x+80,104],sky.lerp(dawn,0.47),0)
	for i in range(32):
		if i in range(12,20): continue
		_house(c,i*30,48+(i*23+n*7)%37,31,sky.darkened(0.22+0.06*(i%3)),i%3)
	# Breakwater and lighthouse.
	var tower=340 if n%2==0 else 620
	V.poly(c,[tower-13,103,tower-6,44,tower+6,44,tower+13,103],Color("#ffdaad"),1.5)
	_rect(c,tower-8,61,16,10,Color("#ca5551"))
	_rect(c,tower-9,34,18,12,DARK)
	_rect(c,tower-5,36,10,8,LAMP)
	V.poly(c,[tower-13,34,tower,24,tower+13,34],WOOD,1)
	V.line(c,tower-13,46,tower+13,46,DARK,3)
	V.star(c,tower,40)
	for i in range(28):
		_rect(c,0,104+2*i,960,2,Color("#568da1").lerp(Color("#253753"),i/27.0))
	for i in range(86):
		var x=235+(i*117+n*5)%470
		var y=106+i*17%54
		var col=dawn if abs(x-sun)<58 else Color("#8ababf")
		V.line(c,x,y,x+7+i%22,y,col,1.5)
	for i in range(18):
		var x=sun-18+(i*41+n)%36
		V.line(c,x,105+3*i,x+28-i,105+3*i,V.LIGHT,2)
	_boat(c,305+n%23,119,1.08,Color(CANVAS[n%6]))
	_boat(c,650-n%31,123,0.88,Color(CANVAS[(n+2)%6]))
	_boat(c,388+n*13%165,110,0.42,WOOD)
	for i in range(4+n%4):
		var x=364+(i*73+n*9)%220
		var y=17+(i*13+n)%30
		V.line(c,x-6,y-3,x,y,DARK,1.5)
		V.line(c,x,y,x+5,y-4,DARK,1.5)
	# Perspective market piers.
	for side in [0,1]:
		var a=0 if side==0 else 960
		var d=1 if side==0 else -1
		V.poly(c,[a,115,a+d*250,115,a+d*395,160,a,160],WOOD,0)
		for j in range(7):
			V.line(c,a,117+j*7,a+d*(254+j*22),117+j*7,Color("#bd7150"),3)
		for j in range(3):
			var x=a+d*(260+j*49)
			var y=122+j*15
			_rect(c,x-5,y-23,10,26,DARK)
			_rect(c,x-5,y-19,10,4,LAMP)
			if j<2:
				V.line(c,x,y-18,x+d*22,y+1,DARK,3)
				V.line(c,x+d*22,y+1,x+d*49,y-3,DARK,3)
	_stall(c,124,40,n+2)
	_stall(c,718,40,n+3)
	_stall(c,6,31,n)
	_stall(c,831,31,n+1)
	for i in range(30):
		var x=120+i*24
		var y=4+sin(PI*i/30.0)*17
		var end_y=4+sin(PI*(i+1)/30.0)*17
		V.line(c,x,y,x+24,end_y,DARK,2)
		if i%3!=1:
			V.poly(c,[x+2,y,x+20,end_y,x+10,y+12+(n+i)%7],Color(CANVAS[(n+i)%6]),1)

