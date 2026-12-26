extends RefCounted

const INK=Color("121c33")
const BRASS=Color("ffb967")
const FOAM=Color("c4f7ed")

static func _face(c:Control,xy:Array,tint:Color):
	var points=PackedVector2Array()
	for i in range(0,xy.size(),2): points.append(Vector2(xy[i],xy[i+1]))
	c.draw_colored_polygon(points,tint)

static func _bolt(c:Control,x:float,rng:RandomNumberGenerator,flash:Color):
	var path=PackedVector2Array([Vector2(x,0)])
	for i in range(1,10):
		x+=rng.randf_range(-19,9)
		path.append(Vector2(x,i*10))
	for width in [17,8,3,1]:
		c.draw_polyline(path,Color(flash,1.0/width),width,false)
	var fork=path[4]
	c.draw_polyline(PackedVector2Array([fork,fork+Vector2(14,4),fork+Vector2(12,12),fork+Vector2(31,25)]),Color(flash,0.7),1.5)

static func _ship(c:Control,x:float,y:float,v:int,light:Color):
	var hull=Color("713d3f")
	var sail=[Color("c1dbd8"),Color("eda366"),Color("d47974")][v%3]
	var tilt=0.065+float(v%5)*0.018
	for wire in [[-68,-16,-21,-81],[-21,-81,19,-62],[19,-62,80,-24],[-23,-74,56,-16]]:
		c.draw_line(Vector2(x+wire[0],y+wire[1]-wire[0]*tilt),Vector2(x+wire[2],y+wire[3]-wire[2]*tilt),INK,1.4)
	for m in [-21,19]:
		var top=-80 if m<0 else -64
		var points=PackedVector2Array()
		for p in [Vector2(-22,6),Vector2(20,6),Vector2(15,15),Vector2(14,24),Vector2(19,33),Vector2(-21,35),Vector2(-26,24),Vector2(-26,16)]:
			p+=Vector2(m,top)
			points.append(Vector2(x+p.x,y+p.y-p.x*tilt))
		c.draw_colored_polygon(points,sail)
		points.append(points[0])
		c.draw_polyline(points,INK,2.0)
		c.draw_line(points[0].lerp(points[6],0.8),points[1].lerp(points[3],0.8),sail.darkened(0.21),4)
		c.draw_line(points[0],points[1],light,1.3)
		var mast=Vector2(x+m,y+top-m*tilt)
		c.draw_line(mast,Vector2(x+m,y-m*tilt),INK,3)
		c.draw_colored_polygon(PackedVector2Array([mast,mast+Vector2(-22,-3),mast+Vector2(-16,3),mast+Vector2(-26,5),mast+Vector2(0,7)]),Color("f45848"))
	_face(c,[x-47,y-32,x-3,y-36,x+4,y-22,x-45,y-17],INK)
	_face(c,[x-43,y-30,x-9,y-33,x-13,y-24,x-40,y-21],sail.darkened(0.15))
	_face(c,[x-68,y-14,x-46,y-8,x+40,y-18,x+72,y-29,x+52,y-1,x+29,y+8,x-41,y+13,x-61,y+4],INK)
	_face(c,[x-60,y-8,x-44,y-4,x+39,y-14,x+62,y-22,x+49,y-5,x-42,y+7],hull)
	c.draw_line(Vector2(x-62,y-11),Vector2(x+47,y-19),BRASS,2)
	for i in range(7):
		var p=Vector2(x-45+i*14,y-1-i*1.45)
		c.draw_rect(Rect2(p,Vector2(5,4)),INK)
		if (i+v)%3!=0: c.draw_rect(Rect2(p+Vector2.ONE,Vector2(3,2)),BRASS)
	c.draw_line(Vector2(x+43,y-18),Vector2(x+86,y-32),INK,2)
	c.draw_circle(Vector2(x+63,y-25),5,Color(BRASS,0.22))
	c.draw_circle(Vector2(x+63,y-25),2,BRASS)

static func _swell(c:Control,y:float,phase:float,amp:float,tint:Color,freq:float):
	var line=PackedVector2Array()
	for x in range(0,961,4):
		var a=x*freq+phase
		var h=sin(a)+0.45*sin(2*a+0.9)+0.18*sin(3*a+2.1)
		line.append(Vector2(x,y+h*amp))
	var water=line.duplicate()
	water.append(Vector2(960,160))
	water.append(Vector2(0,160))
	c.draw_colored_polygon(water,tint)
	c.draw_polyline(line,Color(FOAM,0.27),1.2)
	for i in range(1,line.size()-2):
		if line[i].y<y-amp and line[i].y<=line[i-1].y and line[i].y<line[i+1].y:
			var p=line[i]
			var x=p.x
			if x<20 or x>940: continue
			_face(c,[x-14,p.y+5,x-4,p.y-2,x+6,p.y-4,x+11,p.y-2,x+4,p.y,x+18,p.y+6,x,p.y+2],Color(FOAM,0.81))
			c.draw_rect(Rect2(x+12,p.y-6,3,1.6),FOAM)
			c.draw_rect(Rect2(x-6,p.y-5,2,1.5),FOAM)

static func paint(c:Control,variant:int) -> void:
	var v=posmod(variant,54)
	var rng=RandomNumberGenerator.new()
	rng.seed=3947+v*137
	var glow=[Color("75cbd6"),Color("cf92b2"),Color("97abef")][v%3]
	var deep=[Color("173956"),Color("382e58"),Color("2b376c")][v%3]
	var flash=glow.lightened(0.74)
	c.draw_rect(Rect2(0,0,960,160),INK)
	for y in range(0,102,3):
		c.draw_rect(Rect2(0,y,960,3),deep.lerp(glow,pow(y/102.0,1.5)))
	var ship_x=235+v%9*61
	var strike=ship_x+(154 if ship_x<480 else -154)+rng.randi_range(-40,40)
	for i in range(7):
		var half=120-i*14
		_face(c,[strike-half,0,strike+half,0,strike+half+36,98,strike-half-36,98],Color(flash,0.035))
	_bolt(c,strike,rng,flash)
	if v%2==1: _bolt(c,860 if ship_x<480 else 130,rng,flash)
	for layer in range(3):
		var base=deep.lerp(INK,0.18+0.3*layer)
		var cloud=PackedVector2Array([Vector2(0,0)])
		for x in range(0,961,24):
			var h=42-13*layer+sin(x*0.027+v+layer)*7+rng.randf_range(-5,6)
			cloud.append(Vector2(x,h))
		cloud.append(Vector2(960,0))
		c.draw_colored_polygon(cloud,base)
	for i in range(2):
		var px=80 if i==0 else 868
		var h=rng.randi_range(18,39)
		_face(c,[px-78,103,px-62,91,px-38,89,px-26,100-h,px-7,96-h,px+9,82,px+27,75,px+45,97,px+74,103],deep.darkened(0.19))
		_face(c,[px-24,102-h,px-9,99-h,px-13,84,px-39,98],Color(glow,0.24))
	_swell(c,99,v*1.23,4.5,deep,0.047)
	_swell(c,111,v*0.71,6.5,Color("235776"),0.056)
	_ship(c,ship_x,118+v%4,v,flash)
	_swell(c,126,v*0.43,7.5,Color("17627a"),0.043)
	_swell(c,139,v*0.82,8.0,Color("153951"),0.065)
	_swell(c,152,v*0.34,5.0,INK,0.037)
	for i in range(116):
		var p=Vector2(rng.randi_range(18,954),rng.randi_range(2,137))
		c.draw_line(p,p+Vector2(-8-v%5,14)*rng.randf_range(0.45,1.38),Color(flash,rng.randf_range(0.1,0.34)),1)
