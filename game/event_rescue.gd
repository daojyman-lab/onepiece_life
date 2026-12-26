extends RefCounted

const INK=Color("#0b1c37")
const ROCK=Color("#213656")
const SLATE=Color("#3a5270")
const LAMP=Color("#fff1ac")
const WHITE=Color("#fff5d8")
const RED=Color("#f75a42")
const YELLOW=Color("#ffb74d")
const SKIES=[Color("#44427c"),Color("#124d74"),Color("#122747")]
const HAZE=[Color("#ff9b72"),Color("#94e1dd"),Color("#aa8abd")]
const WATER=[Color("#5c537c"),Color("#258893"),Color("#355078")]

static func _p(c,a,fill):
	var pts=PackedVector2Array()
	for i in range(0,a.size(),2): pts.append(Vector2(a[i],a[i+1]))
	c.draw_colored_polygon(pts,fill)

static func _r(c,x,y,w,h,fill):
	c.draw_rect(Rect2(x,y,w,h),fill)

static func _l(c,x,y,u,v,fill,w=1.5):
	c.draw_line(Vector2(x,y),Vector2(u,v),fill,w,true)

static func _d(c,x,y,r,fill):
	c.draw_circle(Vector2(x,y),r,fill,true,-1,true)

static func _sky(c,v,t):
	for y in range(0,96,2):
		_r(c,0,y,960,2,SKIES[t].lerp(HAZE[t],y/96.0))
	if t==2:
		for i in range(40):
			_d(c,5+(i*107+v*47)%950,3+(i*i*13+v)%69,0.6+i%3*0.28,Color("#fffee2b5"))
	var sun=340+(v*53)%175
	var h=62+(v*17)%18
	for i in range(4,0,-1): _d(c,sun,h,20+i*9,Color(1,0.81,0.56,0.065))
	_d(c,sun,h,21,ICE if t==2 else LAMP)
	for i in range(10):
		var x=(i*193+v*17)%805
		var y=6+(i*17+v*7)%65
		_p(c,[x,y+7,x+43,y+4,x+60,y,x+90,y+5,x+150,y+9,x+66,y+10],Color(1,0.9,0.8,0.13))
	for j in range(2):
		var ridge=[0,98]
		for i in range(25):
			var altitude=13+int(11*sin(i*0.75+v))+((v+7*i)%13)
			ridge.append_array([i*40,92-altitude*(0.35+j*0.34)])
		ridge.append_array([960,98])
		_p(c,ridge,SKIES[t].lerp(HAZE[t],0.65-0.21*j))
	_p(c,[740,97,785,87,824,86,842,63,859,59,868,74,900,78,925,49,960,34,960,97],SLATE)
	_p(c,[804,96,846,87,858,70,861,88,919,79,945,45,960,47,960,96],ROCK)
	for i in range(3+v%5):
		var x=225+(v*13+i*91)%252
		var y=13+(v*9+i*17)%34
		_l(c,x-5,y-2,x,y+1,INK)
		_l(c,x,y+1,x+4,y-3,INK)
	return sun

const ICE=Color("#c8f6ff")

static func _water(c,v,t,sun):
	for y in range(96,160,2):
		_r(c,0,y,960,2,WATER[t].lerp(INK,(y-96)/64.0))
	for i in range(105):
		var x=(i*79+v*17)%908
		var y=97+(i*i*13+v+i*3)%60
		_r(c,x,y,6+(i*11)%45,1+i%2,Color(0.6,0.97,1,0.18))
	for i in range(16):
		var spread=28+i*3
		var x=sun-spread/2+(i*11+v)%23-11
		_r(c,x,97+i*3,spread,1+i%2,Color(1,0.87,0.56,0.8-i*0.042))

static func _beacon(c,v):
	_p(c,[0,57,42,62,60,52,111,72,182,77,216,93,225,108,272,121,0,121],ROCK)
	for i in range(5):
		var x=9+i*19
		var y=55+(i*5+v)%11
		_r(c,x,y,18,17,SLATE)
		_p(c,[x-3,y,x+8,y-8,x+21,y],INK)
		_r(c,x+6,y+4,4,6,YELLOW)
	_r(c,102,62,42,26,WHITE)
	_p(c,[97,62,109,52,139,52,146,62],RED)
	_r(c,109,68,12,14,INK)
	_r(c,126,67,7,8,YELLOW)
	_p(c,[131,84,143,35,165,35,177,84],WHITE)
	_p(c,[132,78,135,65,169,51,172,63],RED)
	_p(c,[131,84,143,35,152,35,147,84],Color("#1c305a78"))
	_r(c,150,71,9,14,INK)
	_r(c,152,45,5,8,INK)
	_r(c,133,32,42,5,INK)
	_r(c,141,17,26,15,INK)
	_r(c,144,18,20,12,YELLOW)
	_p(c,[137,17,154,6,171,17],RED)
	_l(c,154,3,154,9,INK,2)
	for x in [135,140,168,173]: _r(c,x,26,1,7,INK)
	_r(c,134,26,40,1,INK)
	var end=48+v%6*8
	_p(c,[154,21,697,end-31,697,end+27,154,26],Color("#fff7ad27"))
	_p(c,[154,22,685,end-8,685,end+8,154,25],Color("#ffefba20"))
	_d(c,154,24,17,Color("#ffbe5c45"))
	_d(c,154,24,6,LAMP)
	_p(c,[0,72,32,78,60,74,98,87,128,80,172,83,191,85,202,106,258,118,315,139,0,139],INK)
	_p(c,[105,91,151,85,187,88,169,96,164,117,137,123,150,98],SLATE)
	_p(c,[171,124,194,108,211,113,244,126],ROCK)
	_p(c,[0,87,54,89,80,111,47,104,27,133,0,137],ROCK)
	_p(c,[90,134,220,130,284,137,331,141,226,143],Color("#80ded3"))

static func _launch(c,x,v):
	# Taut rigging and a windblown signal pennant above the wheelhouse.
	_l(c,x-95,106,x-7,49,INK,1)
	_l(c,x-7,49,x+64,104,INK,1)
	_r(c,x-9,38,4,56,INK)
	_r(c,x-24,60,36,3,INK)
	_p(c,[x-5,40,x+24,37,x+35,44,x+14,43,x-5,49],RED)
	_d(c,x-7,38,3,LAMP)
	_r(c,x+25,69,16,34,INK)
	_r(c,x+25,74,16,8,RED)
	_p(c,[x-51,108,x-37,78,x+18,78,x+24,106],WHITE)
	_r(c,x-42,74,65,6,RED)
	_r(c,x-19,69,21,5,INK)
	_d(c,x-15,68,4,YELLOW)
	for i in range(3):
		var w=x-32+i*14
		_p(c,[w,83,w+10,83,w+8,94,w-3,94],BLUE)
		_l(c,w+1,85,w+6,85,ICE)
	_r(c,x+9,82,5,17,RED)
	_r(c,x+3,88,17,5,RED)
	for i in range(2+v%3):
		var k=x+41+i*10
		_d(c,k,92,4,INK)
		_r(c,k-4,96,8,11,YELLOW)
		_r(c,k-4,99,8,2,WHITE)
	_p(c,[x-110,98,x-50,101,x+2,106,x+89,104,x+72,131,x-81,131],INK)
	_p(c,[x-104,101,x-49,104,x+2,109,x+84,107,x+79,115,x-92,115],RED)
	_l(c,x-84,124,x+71,124,WHITE,2)
	for i in range(3): _d(c,x-80+i*13,111,3,LAMP)
	for k in [x-27,x+33]:
		c.draw_circle(Vector2(k,111),8,WHITE,false,5,true)
		for side in [-1,1]: _r(c,k+side*8-2,108,4,6,RED)
	_p(c,[x-147,133,x-108,126,x-101,118,x-86,125,x-73,123,x-45,130,x+70,128,x+85,122,x+116,129,x+153,132,x+48,136],ICE)
	_l(c,x-81,140,x+69,140,Color("#67d9e5"),2)

const BLUE=Color("#19486d")

static func paint(c:Control,variant:int):
	var v=posmod(variant,54)
	var t=v%3
	var sun=_sky(c,v,t)
	_water(c,v,t,sun)
	_beacon(c,v)
	_launch(c,608+(v*23)%142,v)
	var buoy=308+(v*37)%166
	_r(c,buoy-2,94,4,28,INK)
	_d(c,buoy,94,7,Color("#ffbd574f"))
	_d(c,buoy,94,3,LAMP)
	_p(c,[buoy-12,122,buoy-5,109,buoy+5,109,buoy+12,122],RED)
	_r(c,buoy-8,115,16,3,WHITE)
	_r(c,buoy-17,122,34,2,ICE)
	_p(c,[0,132,82,142,145,141,242,155,382,150,460,160,0,160],INK)
	_p(c,[555,160,691,147,773,152,858,139,960,143,960,160],INK)
	for i in range(7):
		var x=11+i*132
		_l(c,x,149+i%2*5,x+19+v%28,147+i%2*5,SLATE,2)
