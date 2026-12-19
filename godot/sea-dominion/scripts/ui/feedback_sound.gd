extends AudioStreamPlayer
## Two original UI signals. No music, loops or audio loading at startup.

const SAMPLE_RATE := 22050
const LEVEL_DB := [-80.0, -22.0, -14.0, -8.0]
var level := 2
var cues: Dictionary = {}

func set_level(value: int) -> void:
	level = clampi(value, 0, LEVEL_DB.size()-1)
	volume_db = LEVEL_DB[level]
	if level == 0:
		stop()

func _ready() -> void:
	set_level(level)

func play_cue(cue: String) -> void:
	if level == 0 or not is_inside_tree() or cue not in ["command","council"]:
		return
	if not cues.has(cue):
		cues[cue] = _make_cue(cue == "council")
	stop()
	stream = cues[cue]
	play()

static func _make_cue(council: bool) -> AudioStreamWAV:
	var beat := 0.085 if council else 0.062
	var length := 0.29 if council else 0.18
	var notes := [392.0,523.25] if council else [554.37,739.99]
	var samples := PackedByteArray()
	var count := int(length*SAMPLE_RATE)
	samples.resize(count*2)
	for i in range(count):
		var t := float(i)/SAMPLE_RATE
		var mixed := 0.0
		for j in range(2):
			var age := t-j*beat
			if age >= 0.0:
				var phase: float = TAU*notes[j]*age
				var envelope := minf(age/0.007,1.0)*maxf(0.0,1.0-age/(length-beat))*exp(-18.0*age)
				mixed += (sin(phase)+0.12*sin(phase*2.0))*envelope
		samples.encode_s16(i*2,int(clampf(mixed*0.45,-1.0,1.0)*32767.0))
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = SAMPLE_RATE
	wave.data = samples
	return wave
