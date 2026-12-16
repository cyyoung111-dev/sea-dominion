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
	var image := _base()
	_rect(image,0,32,144,9,"#777c61")
	_rect(image,0,38,144,3,"#b3a688")
	var level: int = clampi(int(port.get("port",port.get("size",1))),1,6)
	for i in range(level):
		var x: int = 7+i*22
		_rect(image,x,23,17,12,"#8f9782")
		_rect(image,x-2,20,21,4,"#c3ae84")
		_rect(image,x+4,27,3,5,"#293e43")
		_rect(image,x+10,27,3,5,"#293e43")
		_rect(image,x+7,41,5,15,"#a19b83")
	# Industry adds shipyard cranes; commercial development adds warehouse roofs.
	for i in range(clampi(int(port.get("industry",1)),1,5)):
		var x: int = 12+i*26
		_rect(image,x,12,2,21,"#bc9d69")
		_rect(image,x,12,12,2,"#bc9d69")
		_rect(image,x+10,14,1,8,"#bc9d69")
	if int(port.get("damage",0)) >= 40:
		_rect(image,66,16,12,4,"#a26b53")
		_rect(image,70,10,8,5,"#6f6459")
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
