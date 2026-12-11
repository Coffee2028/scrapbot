extends Boss
## Boss Slévárny: chodící tavicí pec „Pec“. Střídá tři útoky:
##   1. ohnivé kruhy s mezerou – mezerou se dá proběhnout,
##   2. hodí několik pánví roztaveného kovu na robota (místo dopadu je vidět),
##   3. vyplivne malé kapky Taveniny (nejvýš tři naráz).
## Rozzuřená vypustí o kruh víc a hází víc pánví.

const TEX := preload("res://assets/sprites/boss_furnace_anim.png")
const T_FIRE := preload("res://assets/sprites/bullet_fire.png")

enum Mode { WALK, RINGS, LOBS, SUMMON }

var mode := Mode.WALK
var timer := 1.5
var _last := -1
var _left := 0


func _init() -> void:
	super._init()
	boss_name = "PEC"
	hp = 65.0
	texture = TEX
	frames = 2


func think(delta: float) -> void:
	timer -= delta
	var p := pace()
	sprite.frame = 0 if mode == Mode.WALK else 1          # při útoku se tlama rozžhaví
	match mode:
		Mode.WALK:
			velocity = direction_to_player() * 16.0 * p
			if timer <= 0.0:
				_next()
		Mode.RINGS:
			velocity = Vector2.ZERO
			if timer <= 0.0:
				timer = 0.65 / p
				_left -= 1
				ring(18 + extra(), 46.0, randf() * TAU, 3, T_FIRE)
				Sfx.play("fire", -2.0)
				if _left <= 0:
					_rest()
		Mode.LOBS:
			velocity = Vector2.ZERO
			if timer <= 0.0 and player:
				timer = 0.32
				_left -= 1
				var aim: Vector2 = player.position + Vector2(randf_range(-16, 16), randf_range(-12, 12))
				var lob := Lob.new().setup(position + Vector2(0, -10), aim, T_FIRE, 0.9)
				lob.bullets = 5 + tier
				lob.bullet_speed = 46.0 * level_speed
				room.add_child(lob)
				Sfx.play("fire", -6.0)
				if _left <= 0:
					_rest()
		Mode.SUMMON:
			velocity = Vector2.ZERO
			if timer <= 0.0:
				for side in [-1.0, 1.0]:
					summon("blob", position + Vector2(18.0 * side, 10.0), {"small": not angry()})
				Sfx.play("fire")
				_rest()


func _next() -> void:
	var options := [Mode.RINGS, Mode.LOBS, Mode.SUMMON]
	options.erase(_last)
	if minions() >= 3:
		options.erase(Mode.SUMMON)
	mode = options.pick_random()
	_last = mode
	match mode:
		Mode.RINGS:
			_left = 3 + (1 if angry() else 0)
			timer = 0.4
		Mode.LOBS:
			_left = 3 + tier + (1 if angry() else 0)
			timer = 0.3
		Mode.SUMMON:
			timer = 0.5
			Sfx.play("boss_charge")


func _rest() -> void:
	mode = Mode.WALK
	timer = randf_range(1.2, 1.8) / pace()
