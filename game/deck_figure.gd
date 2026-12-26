extends Control

const Art=preload("res://pixel_assets.gd")
var variant=0
var profile=-1
const HeldWeapon=preload("res://held_weapon.gd")
var weapon:String="":
	set(value):
		weapon=value
		queue_redraw()
var role=-1:
	set(value):
		role=value
		queue_redraw()
var enemy=false:
	set(value):
		enemy=value
		queue_redraw()
var active=false:
	set(value):
		active=value
		queue_redraw()
var fallen=false:
	set(value):
		fallen=value
		queue_redraw()

const INK=Color("#19172d")
const BRASS=Color("#ffc75a")
const PALE=Color("#fff0ce")
const STEEL=Color("#a6d8ea")
const LEATHER=Color("#763e39")
const COATS=["ab3046","128285","6452aa","d7e9e9","466443","f6cf94","ba602f","295ea8","25345a"]
const HAIR=["452734","ea8c45","212038","62435c","793f37","403241","cc6137","32243b","c6cbd9"]
const SKINS=["d78959","f0ae77","ac6445","f5b68e","894937","cb8455","ad6045","d88352","9f6141"]

func _shape(coords:Array,fill:Color,width=1.8):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2):
		points.append(Vector2(coords[i],coords[i+1]))
	draw_colored_polygon(points,fill)
	if width>0:
		points.append(points[0])
		draw_polyline(points,INK,width,true)

func _oval(x,y,rx,ry,fill:Color,width=1.8):
	var points=[]
	for i in range(28):
		var angle=TAU*i/28.0
		points.append(x+rx*cos(angle))
		points.append(y+ry*sin(angle))
	_shape(points,fill,width)

func _bar(x,y,u,v,w,col:Color,edge=1.6):
	var a=Vector2(x,y)
	var b=Vector2(u,v)
	if edge>0: draw_line(a,b,INK,w+edge*2,true)
	draw_line(a,b,col,w,true)

var attacking=false
var reacting=false
var attack_motion:Tween
var hit_motion:Tween
var reach=0.0:
	set(value):
		reach=value
		queue_redraw()
var recoil=0.0:
	set(value):
		recoil=value
		queue_redraw()

func strike():
	if fallen: return
	if attack_motion: attack_motion.kill()
	attacking=true
	reach=0.0
	attack_motion=create_tween()
	attack_motion.tween_property(self,"reach",-0.24,0.04)
	attack_motion.tween_property(self,"reach",1.0,0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	attack_motion.tween_property(self,"reach",0.0,0.16).set_trans(Tween.TRANS_SINE)
	attack_motion.tween_callback(func(): attacking=false; queue_redraw())

func react():
	if fallen: return
	if hit_motion: hit_motion.kill()
	reacting=true
	recoil=1.0
	hit_motion=create_tween()
	hit_motion.tween_property(self,"recoil",0.0,0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	hit_motion.tween_callback(func(): reacting=false)

func _draw():
	var s=minf(size.x/90.0,size.y/120.0)
	if s<=0: return
	var base=Vector2(size.x*0.5,size.y)
	draw_set_transform(base,0,Vector2(s,s))
	_oval(0,-6,34,5,Color(0.03,0.04,0.1,0.52),0)
	if active and not fallen:
		_oval(0,-6,39,6,Color(1,0.67,0.12,0.27),0)
		draw_arc(Vector2.ZERO+Vector2(0,-6),1,0,TAU,16,BRASS,1.0)
		for side in [-1,1]:
			_bar(side*30,-9,side*30,-19,2,BRASS,0)
			_bar(side*27,-14,side*33,-14,1.5,PALE,0)
		for i in range(44):
			var a=TAU*i/44.0
			var b=TAU*(i+1)/44.0
			_bar(38*cos(a),-6+5*sin(a),38*cos(b),-6+5*sin(b),1.7,BRASS,0)
	var sprite=Art.texture("ninja/"+Art.actor(role,enemy,variant,profile)+("_Attack" if attacking else "_Idle"))
	if sprite:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		var width=maxf(16,floorf(minf(size.y-4,size.x*(1.12 if enemy else 0.98))/16)*16)
		var shift=roundf((-1 if enemy else 1)*minf(width,144)*(0.12*reach-0.08*recoil))
		draw_set_transform(base.round()+Vector2(shift,-5),-PI/2 if fallen else 0,Vector2.ONE)
		var rect=Rect2(-width if fallen else -width/2,-width/2 if fallen else -width,width,width)
		if fallen: rect.position.x=0
		draw_texture_rect_region(sprite,rect,Rect2(32 if enemy else 48,0,16,16),Color(0.52,0.52,0.6) if fallen else Art.tint(profile).lerp(Color(1.5,0.4,0.35),recoil))
		if not fallen and (enemy or weapon!=""):
			var side=-1 if enemy else 1
			var length=roundf(width*(0.38+0.17*maxf(reach,0)))
			var hand=Vector2(side*width*0.34,-width*0.27)
			draw_set_transform((base+hand+Vector2(shift,-6)).round(),side*(0.44*reach-0.12),Vector2(side,1))
			if enemy:
				HeldWeapon.paint(self,"결전의 전투도끼",length)
			else:
				HeldWeapon.paint(self,weapon,length)
		return
	var scale_xy=Vector2(-s if enemy else s,s)
	if fallen: scale_xy*=Vector2(0.88,0.67)
	draw_set_transform(base-Vector2(0,120*scale_xy.y),0,scale_xy)
	var r=7 if enemy else clampi(role,-1,6)
	var coat=Color(COATS[r+1])
	var hair=Color(HAIR[r+1])
	var skin=Color(SKINS[r+1])
	# Split tails, wide stance and cuffed sea boots.
	if r in [-1,1,7]:
		_shape([-18,48,15,49,28,99,0,87,-32,102],coat.darkened(0.42))
		_bar(-29,98,-17,93,2,BRASS,0)
	for side in [-1,1]:
		var x=side*13
		_bar(side*7,78,x,102,13,Color("#353252"))
		_shape([x-7,96,x+6,96,x+7,105,x+13,109,x+13,114,x-8,114],LEATHER)
		_bar(x-8,98,x+8,98,4,LEATHER.lightened(0.18))
		_bar(x-7,112,x+12,112,2,INK,0)
		_bar(x+1,99,x+5,99,2,BRASS,0)
	_shape([-18,51,15,50,21,86,-24,86],coat)
	_shape([-17,55,-10,63,-9,84,-22,84],coat.darkened(0.24),0)
	_shape([-8,51,10,51,4,77],PALE,1)
	_bar(-20,76,19,76,6,LEATHER)
	_shape([-2,72,6,72,6,80,-2,80],BRASS,1)
	_bar(0,76,4,76,3,LEATHER,0)
	for y in [62,69]:
		_oval(-6,y,1.5,1.5,BRASS,0)
		_oval(10,y,1.5,1.5,BRASS,0)
	_bar(-17,56,-25,72,12,coat)
	_oval(-24,76,6,6,skin)
	if r in [-1,7]:
		_shape([-33,55,-22,48,-11,51,-16,60,-32,61],BRASS)
		for x in [-29,-24,-19]: _bar(x,59,x,65,2,BRASS,0)
	if r in [2,5]:
		_bar(12,50,-16,76,5,LEATHER)
		_shape([-25,70,-11,70,-10,84,-25,84],LEATHER)
		_bar(-23,75,-13,75,2,BRASS,0)
	if r==4: _shape([-12,76,12,76,16,93,-15,93],PALE)
	# Hair silhouette, ear, turned face.
	_oval(-3,36,21,21,hair)
	if r in [0,2]:
		_oval(-23,44,9,12,hair)
		_oval(-26,55,6,7,hair)
	_oval(3,38,17,17,skin)
	_oval(-13,42,5,5,skin)
	_oval(-14,47,2,3,BRASS,1)
	_shape([-19,26,11,22,18,28,6,29,-4,37,-3,30,-13,40],hair,1)
	if enemy:
		_shape([-9,33,18,30,23,39,11,56,-5,50],STEEL)
		_shape([-5,36,7,39,21,34,19,41,6,44,-4,41],INK,0)
		_bar(1,39,6,40,2,Color.TOMATO,0)
		_bar(13,39,18,37,2,Color.TOMATO,0)
		for x in [5,10,15]: _bar(x,45,x,49,1.6,INK,0)
	else:
		for x in [3,15]:
			if fallen:
				_bar(x-3,40,x+2,40,1.6,INK,0)
			else:
				_oval(x,39,2,3,INK,0)
				_oval(x+0.6,38,0.7,0.8,PALE,0)
				_bar(x-4,33,x+2,35,1.6,INK,0)
		_bar(6,48,13,46,1.6,INK,0)
		if r==2:
			for x in [3,15]: draw_arc(Vector2(x,39),5,0,TAU,20,INK,1.4,true)
	# Headgear and tools identify jobs at small scale.
	match r:
		-1,7:
			_shape([-28,27,-29,13,-15,17,-7,5,9,5,20,16,29,12,23,27],coat)
			_bar(-26,23,23,23,3,BRASS,0)
			_shape([-6,15,1,7,8,15,1,23],BRASS,1)
			if enemy:
				_shape([-20,18,-32,5,-15,8,-10,18],PALE)
		0,5:
			_oval(-2,22,21,11,coat)
			_bar(-21,25,26,25,5,BRASS)
			for x in [-9,6]: _oval(x,23,6,5,STEEL)
		1,6:
			_shape([-16,23,-37,15,-30,24,-39,31,-15,29],coat)
			_bar(-21,26,20,26,6,coat)
			_bar(-4,26,8,26,2,BRASS,0)
		2:
			_shape([-18,27,-17,13,14,11,19,26],PALE)
			_oval(1,20,5,5,coat.darkened(0.4),1)
			_bar(-2,20,4,20,2,PALE,0)
		3:
			_oval(-2,21,19,10,coat)
			_oval(0,26,29,5,coat)
			_bar(-16,20,14,20,3,LEATHER,0)
		4:
			for x in [-13,0,13]: _oval(x,13,10,9,PALE)
			_shape([-18,15,18,15,17,27,-17,27],PALE,1)
	_bar(17,57,26,69,11,coat)
	match r:
		-1,1,7:
			_shape([25,64,35,20,42,10,39,33,31,65],STEEL)
			_bar(19,61,37,65,4,BRASS)
			_bar(28,64,25,80,5,LEATHER)
		0:
			_bar(24,72,38,46,7,BRASS)
			_oval(38,46,5,6,STEEL)
		2:
			_shape([25,55,35,55,35,62,41,70,38,79,23,79,20,70,25,62],STEEL)
			_oval(31,72,8,6,Color("#cc5088"),0)
			_bar(24,55,36,55,4,LEATHER)
		3:
			_bar(18,84,39,26,6,STEEL)
			_bar(21,78,31,50,8,LEATHER)
			_bar(34,25,44,29,4,INK,0)
		4:
			_bar(26,77,34,44,4,LEATHER)
			_oval(34,43,10,13,INK)
			_oval(34,43,7,10,Color("#54516a"),0)
		5:
			_bar(24,80,32,39,6,LEATHER)
			_shape([20,34,43,38,40,52,17,47],STEEL)
		6:
			_oval(-25,74,10,10,LEATHER)
			_oval(30,60,12,13,LEATHER)
			_bar(21,69,34,73,6,PALE)
	if r!=6: _oval(26,69,6,6,skin)
