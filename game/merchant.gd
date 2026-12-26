extends Control

var message:String = "먼 길을 왔구나. 자, 마음에 드는 걸 골라 보렴.":
	set(value):
		message=value
		queue_redraw()

const INK=Color("101d32")
const GOLD=Color("ffd386")
const Pixels=preload("res://pixel_assets.gd")

func _init():
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	custom_minimum_size=Vector2(0,130)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	resized.connect(queue_redraw)

func _oval(x:float,y:float,rx:float,ry:float,color:Color):
	var points=PackedVector2Array()
	for i in range(48):
		points.append(Vector2(x,y)+Vector2.from_angle(TAU*i/48.0)*Vector2(rx,ry))
	draw_colored_polygon(points,color)
	points.append(points[0])
	draw_polyline(points,color,1.0,true)

func _portrait():
	var face=Pixels.texture("ninja/Noble_Faceset")
	if face:
		# Preserve the 38 px portrait at an integer scale.
		draw_texture_rect(face,Rect2(33,8,114,114),false)
		return
	var skin=Color("e29a6b")
	var scarf=Color("e25e49")
	var hair=Color("e8e3c9")
	# Wide coat and knotted neckerchief.
	_oval(90,137,76,42,INK)
	_oval(90,139,71,40,Color("217785"))
	_oval(90,105,36,13,scarf)
	_oval(90,101,26,10,Color("a93e32"))
	_oval(109,111,10,9,Color("ff8860"))
	draw_colored_polygon(PackedVector2Array([Vector2(111,114),Vector2(131,126),Vector2(114,136)]),scarf)
	for x in [43,137]:
		draw_line(Vector2(x,113),Vector2(x+4,130),GOLD,3,true)
	# Silver curls, brass hoop and sun-browned cheeks.
	_oval(90,63,54,43,INK)
	for x in [49,131]:
		_oval(x,61,14,20,hair)
		_oval(x,76,12,11,skin)
	draw_arc(Vector2(45,86),7,0,TAU,24,GOLD,3,true)
	_oval(90,68,40,39,skin)
	_oval(90,61,37,33,Color("f2b47b"))
	for x in [71,109]:
		_oval(x,55,9,3,hair)
		draw_arc(Vector2(x,68),6,PI+0.28,TAU-0.28,12,INK,3,true)
		_oval(x,74,9,4,Color("e57a5b"))
	# A grin under the forked moustache.
	_oval(90,90,10,8,Color("723331"))
	draw_line(Vector2(84,89),Vector2(96,89),Color.WHITE,4,true)
	for x in [76,104]:
		_oval(x,83,16,7,hair)
	_oval(90,74,10,7,Color("dc7651"))
	_oval(88,72,6,3,Color("ffc58a"))
	# Indigo wool cap with a stitched sun badge.
	_oval(85,30,47,25,Color("355078"))
	_oval(86,36,52,14,INK)
	_oval(86,33,50,13,Color("426998"))
	for x in range(48,126,9):
		draw_line(Vector2(x,28),Vector2(x+2,38),Color("6489a7"),2,true)
	draw_circle(Vector2(111,32),10,INK)
	draw_circle(Vector2(111,32),8,GOLD)
	draw_circle(Vector2(111,32),4,scarf)

func _draw():
	if size.x<=0: return
	draw_rect(Rect2(0,0,size.x,130),Color("11283e"))
	draw_rect(Rect2(0,84,size.x,46),Color("17384d"))
	for i in range(3):
		var y=91+i*14
		for x in range(i*27,int(size.x),116):
			draw_line(Vector2(x,y),Vector2(x+51,y),Color("255064"),1.5,true)
	draw_line(Vector2(0,1),Vector2(size.x,1),Color("457184"),2)
	_portrait()
	var coin=Pixels.texture("icons/Golden Coin")
	if coin and size.x>=180:
		draw_texture(coin,Vector2(143,17))
	if size.x<=216: return
	var font=get_theme_default_font()
	var width=size.x-210
	draw_string(font,Vector2(184,42),"항구 상인  ·  누리",HORIZONTAL_ALIGNMENT_LEFT,width,18,GOLD)
	draw_multiline_string(font,Vector2(184,78),message,HORIZONTAL_ALIGNMENT_LEFT,width,21,2,Color("f5f5e9"),TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE)

func describe(value):
	message=value

func reset():
	message="한 번에 한 가지를 고를 수 있네. 가격을 잘 살펴보게."

func offer(tile,t,title:String,base:int,price:int):
	var line=title
	if price!=base: line+="    정가 %d만 → %d만 베리"%[base,price]
	if price>t.gold:
		line+="    %d만 베리가 더 필요해."%(price-t.gold)
	else:
		var balance=t.balance_after(price)
		var refund=balance-t.gold+price
		if refund>0: line+="    %d만 환급"%refund
		line+="    구입 후 잔액 %d만 베리"%balance
	tile.mouse_entered.connect(describe.bind(line))
	tile.focus_entered.connect(describe.bind(line))
	tile.mouse_exited.connect(reset)
	tile.focus_exited.connect(reset)
