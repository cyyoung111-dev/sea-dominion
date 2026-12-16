extends RefCounted
# Original low-resolution schematic illustrations. No fabricated historical likeness.
static func _rect(image: Image, x: int, y: int, w: int, h: int, color: String) -> void:
	image.fill_rect(Rect2i(x,y,w,h),Color(color))
static func _base() -> Image:
	var image := Image.create_empty(144,64,false,Image.FORMAT_RGBA8)
	image.fill(Color("#142b36"))
	for i in range(6):
		_rect(image,0,40+i*4,144,1,"#355766")
	return image
static func ship(spec: Dictionary) -> Texture2D:
	var image := _base()
	var kind: String = spec["abbr"]
	var width: int = 68 + int(spec["len"])*9
	var x: int = (144-width)/2
	_rect(image,x+5,42,width-10,5,"#101e26")
	_rect(image,x,37,width,6,"#879392")
	_rect(image,x+5,34,width-10,4,"#c0b9a0")
	if kind == "CV":
		_rect(image,x,29,width,6,"#756f59")
		_rect(image,x+7,30,width-14,1,"#ddcf9e")
		_rect(image,x+width-27,20,12,10,"#9ca39a")
		for offset in range(12,width-30,15):
			_rect(image,x+offset,25,7,2,"#b8c5bd")
			_rect(image,x+offset+2,23,2,6,"#b8c5bd")
	elif kind == "SS":
		_rect(image,x+6,32,width-12,9,"#4e6267")
		_rect(image,x+width/2-8,27,16,8,"#82918a")
		_rect(image,x+width/2,22,2,5,"#b1b9ad")
	elif kind == "AO":
		for off in range(10,width-27,15):
			_rect(image,x+off,28,12,7,"#818e82")
			_rect(image,x+off+2,26,8,2,"#c0b9a0")
		_rect(image,x+width-24,18,13,17,"#aeb5a3")
		_rect(image,x+width-18,13,4,8,"#625d50")
	else:
		var heavy: bool = kind in ["BB","CA"]
		var tower: int = 18 if heavy else 12
		var center: int = x + width/2
		_rect(image,center-15,35-tower,30,tower,"#8d9a97")
		_rect(image,center-6,28-tower,9,9,"#c1bda5")
		_rect(image,center-2,20-tower,1,9,"#d3c9a9")
		_rect(image,center+8,22,5,12,"#bdad8f")
		if kind in ["BB","CA","CL"]:
			_rect(image,center+15,21,4,12,"#bdad8f")
		var turrets: Array = [10,22,width-22,width-34] if kind == "BB" else ([10,22,width-22] if kind == "CA" else [12,width-22])
		for off in turrets:
			var y: int = 26 if off in [22,width-34] else 30
			_rect(image,x+off,y,10,5,"#a7ad9e")
			_rect(image,x+off-6 if off < width/2 else x+off+9,y+1,7,2,"#c3bfa9")
	_rect(image,0,49,144,1,"#66868a")
	return ImageTexture.create_from_image(image)

static func harbor(port: Dictionary) -> Texture2D:
	var title: String = str(port.get("name",""))
	var kind: String = str(port.get("kind",""))
	var plate: String = ""
	if "웨이크" in title:
		plate = "wake"
	elif "진주만" in title:
		plate = "oahu-expanded" if int(port.get("port",0)) >= 5 else "oahu"
	elif "마닐라" in title:
		plate = "monsoon-expanded" if int(port.get("commerce",0)) >= 5 else "monsoon"
	elif "나르비크" in title or "더치하버" in title:
		plate = "north-expanded" if int(port.get("industry",0)) >= 4 else "north"
	elif "군항" in kind:
		plate = "base"
	elif kind == "무역항":
		plate = "trade"
	elif kind == "전초기지":
		plate = "outpost"
	if not plate.is_empty() and int(port.get("damage",0)) < 40:
		return load("res://assets/harbor/%s.webp" % plate) as Texture2D
	return _harbor_diagram(port)

static func _harbor_diagram(port: Dictionary) -> Texture2D:
	var image := _base()
	var seed: int = absi(str(port.get("name","")).hash())
	var kind: String = port.get("kind","")
	# Distant coastline, layered docks, ripples and individual windows.
	for x in range(0,144,4):
		var ridge: int = 8 + int((sin(float(x+seed%31)*0.11)+1)*6)
		_rect(image,x,24-ridge,4,ridge+8,"#414f4d")
		_rect(image,x,28-ridge/2,4,ridge/2+5,"#697366")
	_rect(image,0,32,144,9,"#777c61")
	_rect(image,0,38,144,3,"#b3a688")
	_rect(image,0,41,144,2,"#545f55")
	var level: int = clampi(int(port.get("port",port.get("size",1))),1,5)
	for i in range(level):
		var x: int = 9+i*25
		var h: int = 8+(seed+i*7)%9
		_rect(image,x,35-h,18,h,"#abb1a0")
		_rect(image,x+13,35-h,5,h,"#667b76")
		_rect(image,x-2,32-h,21,3,"#b9986d")
		for dx in [3,8]:
			_rect(image,x+dx,37-h,3,4,"#30474c")
		_rect(image,x+7,41,5,12,"#aa9c81")
		_rect(image,x+10,43,1,10,"#dae1c0")
		_rect(image,x+2,53,15,2,"#566b64")
	for i in range(clampi(int(port.get("commerce",1)),1,5)):
		_rect(image,8+i*10,36,7,2,"#c7a577")
	if kind == "유전":
		for x in [22,60,100]:
			_rect(image,x,17,2,19,"#b8a77e")
			_rect(image,x-5,27,12,2,"#b8a77e")
			_rect(image,x-2,21,6,2,"#d1c09a")
			_rect(image,x-6,31,14,4,"#876e50")
	elif kind == "전초기지":
		_rect(image,103,13,18,20,"#a5a892")
		_rect(image,100,12,24,3,"#6f7967")
		_rect(image,112,6,2,8,"#b8b19b")
		_rect(image,114,6,8,3,"#c6b177")
	else:
		for i in range(clampi(int(port.get("industry",1)),1,5)):
			var x: int = 12+i*26
			_rect(image,x,12,2,21,"#bc9d69")
			_rect(image,x,12,12,2,"#bc9d69")
			_rect(image,x+10,14,1,8,"#bc9d69")
		if kind == "조선소":
			_rect(image,46,45,43,9,"#8e8873")
			_rect(image,51,46,33,4,"#343f43")
		if kind == "무역항":
			for i in range(5):
				_rect(image,84+i*8,35,6,3,["#a96b52","#b4a776","#687f79"][i%3])
	for i in range(clampi(int(port.get("fort",0)),0,3)):
		_rect(image,6+i*12,29,10,6,"#59645e")
		_rect(image,9+i*12,27,5,3,"#b1aa8b")
		_rect(image,13+i*12,28,5,1,"#d1c7a5")
	for i in range(28):
		var x: int = (i*47+seed%79)%136
		var y: int = 45+(i*7)%18
		_rect(image,x,y,4+i%4,1,"#62828a")
	if int(port.get("damage",0)) >= 40:
		for i in range(3):
			var x: int = 23+i*39
			_rect(image,x,23,10,7,"#504e45")
			_rect(image,x+2,18,7,6,"#797468")
			_rect(image,x+4,13,4,5,"#a18b6e")
	return ImageTexture.create_from_image(image)

# Original overhead naval tokens, with alpha and recognisable class silhouettes.
static func tactical_icon(spec: Dictionary) -> Texture2D:
	var image := Image.create_empty(30,18,false,Image.FORMAT_RGBA8)
	var kind: String = spec["abbr"]
	var length: int = 14+int(spec["len"])*3
	var start: int = (30-length)/2
	_rect(image,start+2,4,length-4,10,"#52656a")
	_rect(image,start,7,length,4,"#667d83")
	_rect(image,start+3,5,length-6,8,"#bbc7be")
	_rect(image,start+4,6,length-8,6,"#8e9d94")
	if kind == "CV":
		_rect(image,start+2,4,length-4,10,"#b5a98b")
		_rect(image,start+3,8,length-6,1,"#fff2b7")
		_rect(image,start+length-9,4,5,3,"#d1d9c9")
	elif kind == "SS":
		_rect(image,start+2,7,length-4,4,"#5e767b")
		_rect(image,13,6,5,6,"#d2d6c4")
	elif kind == "AO":
		for i in range(3):
			_rect(image,start+3+i*5,6,4,6,"#d8d0a7")
	else:
		_rect(image,12,6,6,6,"#eef0c9")
		for x in [start+5,start+length-8]:
			_rect(image,x,7,4,4,"#d7dabe")
			_rect(image,x-2,8,5,1,"#e9eacb")
		if kind == "BB":
			_rect(image,8,5,4,3,"#d7dabe")
	return ImageTexture.create_from_image(image)

static func insignia(key: String, rank: int) -> Texture2D:
	var image := _base()
	var tint: String = ["#3c545b","#455448","#4d5269","#5c4d41"][absi(key.hash())%4]
	_rect(image,22,13,100,39,"#ad9d79")
	_rect(image,24,15,96,35,tint)
	for i in range(clampi(rank+1,1,4)):
		_rect(image,33+i*20,23,14,17,"#e5c98d")
		_rect(image,36+i*20,26,8,11,"#8c754a")
		_rect(image,39+i*20,29,2,5,"#f0deb2")
	return ImageTexture.create_from_image(image)
