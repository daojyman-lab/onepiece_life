extends Control

const Profiles=preload("res://crew_profiles.gd")
const V=preload("res://gift_icons_b.gd")
const INK=V.INK
const GOLD=V.GOLD
const LIGHT=V.LIGHT
const COATS=["198197","59429a","4bad95","43639f","cb5241","af642c","922e55"]
const HAIR=["422836","dc6840","22304d","663b26","b85465","493976","d49447","244d54","bbc5d4","612338"]
const SKIN=["efae75","b96d46","f9c89f","8f5041","d99160","a85f41","f1bb85"]

var weapon:String=""
var profile:int=0:
	set(value):
		profile=clampi(value,0,99)
		queue_redraw()

func _init():
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func _draw():
	var s=minf(size.x,size.y)/96.0
	if s<=0: return
	draw_set_transform(size*0.5-Vector2(48,48)*s,0,Vector2.ONE*s)
	var job=Profiles.role(profile)
	var hair=Color(HAIR[profile%10])
	var skin=Color(SKIN[(profile*3+floori(profile/10.0))%7])
	var coat=Color(COATS[job]).lightened((profile%3)*0.09)
	var style=(profile*3+floori(profile/10.0))%5
	var jaw=9+(profile*7)%10
	var tilt=profile%4-1
	V.dot(self,48,47,45,coat.darkened(0.66),2)
	draw_arc(Vector2(48,47),43,0,TAU,60,GOLD,1.5,true)
	var art=preload("res://pixel_assets.gd")
	var face=art.texture("ninja/"+art.recruit(profile)+"_Faceset")
	if face:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		art.face_disc(self,face,Vector2(48,47),41,art.tint(profile))
		if weapon!="":
			V.dot(self,78,76,16,INK,1)
			draw_set_transform(size*0.5+Vector2(30,28)*s,0,Vector2.ONE*s)
			preload("res://held_weapon.gd").paint(self,weapon,30)
		return
	# Back hair and silhouette.
	match style:
		0:
			V.dot(self,24,50,15,hair,2)
			V.dot(self,74,56,13,hair,2)
		1:
			V.dot(self,70,23,14,hair,2)
			V.dot(self,73,21,8,hair.lightened(0.16))
		2: V.poly(self,[21,26,74,26,82,75,61,70,45,79,14,71],hair)
		3:
			for x in [25,42,59,73]: V.dot(self,x,28+abs(x-48)*0.4,13,hair,2)
		4: V.poly(self,[23,47,12,25,28,28,31,9,47,20,64,7,63,23,82,17,71,52],hair)
	V.dot(self,48,39,29,hair,2)
	# Shoulder panels, shirt and neck.
	V.poly(self,[6,89,13,75,36,65,60,65,83,75,90,89,72,93,24,93],coat)
	V.poly(self,[26,72,48,80,69,72,59,92,38,92],LIGHT,1.5)
	V.poly(self,[36,58,60,58,61,72,49,83,35,73],skin.darkened(0.16),2)
	V.poly(self,[22,64,34,66,48,92,29,81,32,77,15,77],coat.lightened(0.24),2)
	V.poly(self,[74,64,62,66,49,92,67,81,64,77,81,77],coat.lightened(0.24),2)
	for x in [21,75]: V.dot(self,x,84,3,GOLD,1)
	# Face and ear jewellery.
	for x in [24,72]:
		V.dot(self,x,49,7,skin,2)
		V.dot(self,x,50,3,skin.darkened(0.2))
	V.poly(self,[24,28,47,18,72,29,70,55,48+jaw,65,51,72,42,71,48-jaw,65,26,55],skin,2)
	V.poly(self,[26,35,31,43,31,54,54-jaw,64,48,70,42,70,49-jaw,64,27,54],skin.darkened(0.13),0)
	if profile%3!=1: draw_arc(Vector2(19,56),4,-0.8,4.5,16,GOLD,2.4,true)
	if profile%3==2: V.dot(self,76,56,3,V.AQUA,1)
	for x in [37,59]:
		var direction=1 if x==37 else -1
		V.line(self,x-7*direction,38-tilt,x+6*direction,38+tilt,hair.darkened(0.45),3.5)
		if profile%8==2:
			draw_arc(Vector2(x,49),5,PI,TAU,12,INK,2.5,true)
		else:
			V.dot(self,x,46,5,LIGHT)
			V.dot(self,x+1,46,4,INK)
			V.dot(self,x,44,1.5,Color.WHITE)
		if profile%4==0:
			for offset in [-3,2]: V.dot(self,x+offset,54+(offset%2),1,skin.darkened(0.38))
	V.line(self,49,49,47,54,skin.darkened(0.3),2)
	V.line(self,47,54,51,54,skin.darkened(0.3),2)
	match profile%3:
		0: draw_arc(Vector2(48,55),7,0.5,2.64,14,INK,2,true)
		1: V.line(self,43,61,54,60,INK,2)
		2: V.poly(self,[40,59,57,58,53,64,46,64],LIGHT,1.5)
	if profile%7==3: V.line(self,61,51,65,59,skin.darkened(0.45),2)
	if profile%6==5: V.poly(self,[39,66,48,68,57,65,50,75,45,74],hair,1.5)
	# Fringe.
	if style in [0,2]:
		V.poly(self,[21,37,28,20,55,14,71,24,74,40,61,30,47,35,51,27,30,36,25,48],hair,1.5)
	else:
		V.poly(self,[21,36,27,21,64,17,74,31,69,39,60,29,52,35,43,27,34,35,34,29],hair,1.5)
	V.line(self,30,26,41,22,hair.lightened(0.27),3)
	# Role-specific equipment.
	match job:
		0,5:
			V.line(self,20,25,76,25,INK,11)
			V.line(self,20,25,76,25,coat,7)
			if job==0:
				for x in [37,58]:
					V.dot(self,x,24,9,GOLD,2)
					V.dot(self,x,24,6,V.BLUE)
					V.line(self,x-4,26,x+2,20,V.AQUA,3)
			else:
				V.poly(self,[20,23,25,11,46,6,66,11,76,24],GOLD,2)
				V.line(self,46,8,46,21,LIGHT,4)
				V.line(self,18,25,78,25,GOLD,4)
		1,6:
			V.poly(self,[23,20,9,12,13,23,6,30,24,29],coat)
			V.poly(self,[20,19,49,23,75,18,77,28,47,32,19,28],coat,2)
			V.line(self,25,24,58,27,GOLD,2)
			if job==6:
				V.line(self,58,54,70,58,LIGHT,6)
				V.line(self,61,53,60,57,V.PAPER,1.5)
		2:
			for x in [37,59]: draw_arc(Vector2(x,46),9,0,TAU,24,INK,1.6,true)
			V.line(self,46,45,50,45,INK)
			V.poly(self,[22,26,29,9,65,9,74,27],LIGHT,2)
			V.dot(self,48,18,6,coat)
			V.line(self,44,18,52,18,LIGHT,2)
		3:
			V.poly(self,[22,23,29,8,62,6,74,21],coat,2)
			V.poly(self,[9,23,54,18,85,20,78,27,30,31,15,29],coat.lightened(0.18),2)
			V.dot(self,65,23,5,GOLD,1.5)
		4:
			for x in [31,48,65]: V.dot(self,x,15,11,LIGHT,2)
			V.poly(self,[22,16,74,16,71,28,24,28],LIGHT,1.5)
			V.line(self,26,24,70,24,coat,3)
			V.poly(self,[31,72,48,79,65,72,56,86,48,83,40,86],V.RED,1.5)
