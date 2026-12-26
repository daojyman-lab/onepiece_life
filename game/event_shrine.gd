extends RefCounted

const V=preload("res://gift_icons_b.gd")
const INK=Color("#171b39")
const TILE=Color("#324062")
const GOLD=Color("#edb571")
const LAMP=Color("#fff1ba")
const CEDAR=Color("#9d4644")
const DUSK=["44386b","293b6c","514179"]
const HAZE=["ffad83","e3acc7","fc9c92"]

static func _rect(c,x,y,w,h,col):
	c.draw_rect(Rect2(x,y,w,h),col)

static func _light(c,x,y):
	V.dot(c,x,y,12,Color(1,0.55,0.16,0.16))
	V.dot(c,x,y,7,Color(1,0.75,0.26,0.34))
	_rect(c,x-4,y-5,8,11,GOLD)
	_rect(c,x-2,y-4,4,9,LAMP)
	V.line(c,x-6,y-5,x+6,y-5,INK,2)
	V.line(c,x-5,y+6,x+5,y+6,INK,2)

static func _roof(c,x,y,w):
	V.poly(c,[x-w,y-6,x-w+24,y-3,x-18,y-19,x,y-28,x+18,y-19,x+w-24,y-3,x+w,y-6,x+w-12,y+5,x-w+12,y+5],INK,0)
	V.poly(c,[x-w+23,y-2,x,y-21,x+w-23,y-2,x,y-9],TILE,0)
	V.line(c,x-w+13,y+3,x+w-13,y+3,GOLD,1.5)

static func _pine(c,x,y,d):
	V.poly(c,[x-11*d,y,x+5*d,y-44,x-9*d,y-79,x-2*d,y-80,x+18*d,y-43,x+6*d,y],INK,0)
	for j in range(4):
		var side=d if j%2==0 else -d
		var h=y-38-15*j
		var end=x+side*(46-j*6)
		V.line(c,x+6*d,h+13,end,h,INK,5)
		for i in range(5):
			V.dot(c,end+(i-2)*11,h-abs(i-2)*-3,12-i%2*3,INK)

static func paint(c:Control,variant:int) -> void:
	var n=posmod(variant,54)
	var sky=Color(DUSK[n%3])
	var haze=Color(HAZE[n%3])
	var moon=564+n*23%106
	for y in range(101):
		_rect(c,0,y,960,1,sky.lerp(haze,y/100.0))
	for i in range(42):
		V.dot(c,5+(i*149+n*17)%950,4+(i*7+n)%39,0.6+i%3*0.2,LAMP)
	V.dot(c,moon,41,37,Color(1,0.88,0.68,0.08))
	V.dot(c,moon,41,26,Color(1,0.88,0.68,0.14))
	V.dot(c,moon,41,17,LAMP)
	for i in range(9):
		var x=5+(n*19+i*173)%799
		var y=29+(11*i+n)%41
		V.poly(c,[x,y,x+32,y-4,x+62,y-3,x+85,y-8,x+114,y-3,x+154,y],Color(1,0.8,0.76,0.26),0)
	for i in range(8):
		var x=i*120
		var y=54+(17*i+n)%25
		V.poly(c,[x,101,x,y+18,x+24,y+11,x+64,y,x+84,y+9,x+120,y+14,x+120,101],sky.lerp(haze,0.42),0)
	for i in range(60):
		_rect(c,0,100+i,960,1,sky.lerp(haze,0.5-i*0.008))
	for i in range(110):
		var x=12+(i*101+n*5)%910
		var y=102+(i*17)%57
		V.line(c,x,y,x+7+i%23,y,sky.lerp(haze,0.61),1)
	for i in range(18):
		var x=moon-12+(i*23+n)%21
		V.line(c,x,102+3*i,x+7+i%5*5,102+3*i,LAMP,1.3)
	# Tidal sanctuary on a low island, with an unlit path between two lamps.
	V.poly(c,[0,85,181,99,297,84,397,101,505,114,383,121,206,116,0,132],TILE,0)
	_pine(c,177,105,1)
	_pine(c,433,102,-1)
	_rect(c,243,58,134,49,INK)
	_rect(c,254,67,112,33,CEDAR)
	for i in range(14):
		_rect(c,256+8*i,71,5,23,GOLD if i not in [5,6,7,8] else INK)
	_rect(c,249,82,120,2,INK)
	for x in [238,277,343,382]:
		_rect(c,x-4,61,8,45,CEDAR)
		_rect(c,x-5,102,10,5,GOLD)
	_rect(c,268,37,84,23,CEDAR)
	_roof(c,310,39,79)
	_roof(c,310,62,110)
	V.dot(c,310,10,4,GOLD)
	for x in [222,398]:
		V.line(c,x,67,x,77,INK,1)
		_light(c,x,82)
	for i in range(5):
		_rect(c,283-7*i,101+3*i,54+14*i,3,TILE)
		_rect(c,283-7*i,101+3*i,54+14*i,1,GOLD)
	# Stone causeway and floating offerings.
	V.poly(c,[154,160,263,116,361,116,476,160],INK,0)
	for i in range(7):
		var y=117+i*6
		var x=262-i*15
		_rect(c,x,y,100+30*i,4,TILE)
		_rect(c,301+13*(i%2),y,3,4,INK)
	for x in [235,389]:
		_rect(c,x-4,112,8,19,INK)
		_light(c,x,109)
		V.poly(c,[x-11,104,x,97,x+11,104],INK,0)
	for i in range(3):
		var x=503+i*115+(n*7+i*13)%47
		var y=118+(i*17+n)%25
		V.poly(c,[x-14,y,x+14,y,x+7,y+5,x-7,y+5],INK,0)
		_light(c,x,y-6)
		V.line(c,x-6,y+9,x+7,y+9,GOLD,2)
	V.poly(c,[765,160,832,126,917,94,960,88,960,160],INK,0)
	V.poly(c,[0,160,0,89,81,107,180,160],INK,0)
	c.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	var art=preload("res://pixel_assets.gd")
	art.prop(c,Rect2(12,6,133,153),Rect2(5,-4,133,153),true)
	art.prop(c,Rect2(146,8,115,150),Rect2(835,0,115,150),true)
	art.prop(c,Rect2(443,16,49,80),Rect2(759,66,49,80))
	for i in range(5):
		var x=448+i*21
		var y=26+(n+i*7)%20
		V.line(c,x-5,y-3,x,y,INK,1.5)
		V.line(c,x,y,x+5,y-3,INK,1.5)
