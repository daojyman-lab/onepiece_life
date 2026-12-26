extends AudioStreamPlayer

# Short mono Foley bursts. A private generator keeps combat rolls untouched.
const RATE=22050
const LENGTHS={"card":0.105,"hit":0.16,"block":0.12,"heal":0.23}
var clips={}

func cue(kind:String):
	if not clips.has(kind): clips[kind]=synthesize(kind)
	stream=clips[kind]
	volume_db=-11
	play()

func feedback(events:Array,spent:bool):
	for kind in ["hit","break","block","heal"]:
		for event in events:
			if event[1]==kind:
				cue("block" if kind=="break" else kind)
				return
	if spent: cue("card")

static func synthesize(kind:String) -> AudioStreamWAV:
	var rng=RandomNumberGenerator.new()
	rng.seed=71231
	var samples=int(RATE*LENGTHS[kind])
	var data=PackedByteArray()
	data.resize(samples*2)
	var low=0.0
	var slow=0.0
	for i in range(samples):
		var u=float(i)/(samples-1)
		var noise=rng.randf_range(-1.0,1.0)
		low+=0.27*(noise-low)
		slow+=0.045*(low-slow)
		var value=0.0
		match kind:
			"card": value=(low-slow)*sin(PI*u)*(0.6+0.4*cos(10*u))
			"hit": value=(slow*3.6+noise*0.32*exp(-30*u))*exp(-4*u)
			"block": value=(low+noise*0.3)*(exp(-16*u)+0.6*exp(-35*absf(u-0.24)))
			"heal": value=slow*1.7*sin(PI*u)*(0.65+0.35*cos(17*u))
		var edge=clampf(mini(i,samples-1-i)/24.0,0.0,1.0)
		data.encode_s16(i*2,roundi(30000*tanh(value)*edge))
	var clip=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=RATE
	clip.data=data
	return clip
