extends Node
## Zvukové efekty a hudba. Kdekoli ve hře stačí napsat Sfx.play("shoot")
## nebo Sfx.music("boss"). Efekty hrají přes sběrnici „SFX“, hudba přes „Music“.

const SOUNDS := {
	"shoot": preload("res://assets/sfx/shoot.wav"),
	"enemy_shoot": preload("res://assets/sfx/enemy_shoot.wav"),
	"hit": preload("res://assets/sfx/hit.wav"),
	"explode": preload("res://assets/sfx/explode.wav"),
	"hurt": preload("res://assets/sfx/hurt.wav"),
	"pickup": preload("res://assets/sfx/pickup.wav"),
	"item": preload("res://assets/sfx/item.wav"),
	"door": preload("res://assets/sfx/door.wav"),
	"emp": preload("res://assets/sfx/emp.wav"),
	"boss_charge": preload("res://assets/sfx/boss_charge.wav"),
	"boss_die": preload("res://assets/sfx/boss_die.wav"),
	"blip": preload("res://assets/sfx/blip.wav"),
	"crate": preload("res://assets/sfx/crate.wav"),
	"paint": preload("res://assets/sfx/paint.wav"),
	"teleport": preload("res://assets/sfx/teleport.wav"),
	"laser": preload("res://assets/sfx/laser.wav"),
	"fire": preload("res://assets/sfx/fire.wav"),
	"grade": preload("res://assets/sfx/grade.wav"),
	"record": preload("res://assets/sfx/record.wav"),
	"shield": preload("res://assets/sfx/shield.wav"),
	"jet": preload("res://assets/sfx/jet.wav"),
	"clunk": preload("res://assets/sfx/clunk.wav"),
	"charge": preload("res://assets/sfx/charge.wav"),
	"beam": preload("res://assets/sfx/beam.wav"),
	"zap_laser": preload("res://assets/sfx/zap_laser.wav"),
	"saw": preload("res://assets/sfx/saw.wav"),
	"flame": preload("res://assets/sfx/flame.wav"),
	"zap": preload("res://assets/sfx/zap.wav"),
}
const MUSIC := {
	"sklad": preload("res://assets/sfx/music_sklad.wav"),
	"lakovna": preload("res://assets/sfx/music_lakovna.wav"),
	"slevarna": preload("res://assets/sfx/music_slevarna.wav"),
	"jadro": preload("res://assets/sfx/music_jadro.wav"),
	"boss": preload("res://assets/sfx/music_boss.wav"),
}

var _players: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _music_name := ""
var _fade: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # zvuky menu hrají i při pauze
	for i in 14:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	for stream: AudioStreamWAV in MUSIC.values():       # hudba hraje dokola
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = int(stream.get_length() * stream.mix_rate)


func play(sound: String, volume_db := 0.0, pitch_jitter := 0.08) -> void:
	var stream: AudioStream = SOUNDS.get(sound)
	if stream == null:
		return
	for p in _players:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume_db
			p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
			p.play()
			return


## Přepne hudbu (krátké ztlumení a nová smyčka). "" = hudba ztichne.
## Když už daná hudba hraje, nic se nestane.
func music(name: String) -> void:
	if name == _music_name:
		return
	_music_name = name
	if _fade:
		_fade.kill()
	_fade = create_tween()
	_fade.tween_property(_music, "volume_db", -40.0, 0.4)
	_fade.tween_callback(func():
		_music.stop()
		if name != "":
			_music.stream = MUSIC[name]
			_music.volume_db = -40.0
			_music.play())
	if name != "":
		_fade.tween_property(_music, "volume_db", 0.0, 0.6)
