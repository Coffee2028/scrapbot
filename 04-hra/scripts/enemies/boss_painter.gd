extends Boss
## Boss Lakovny: lakovací robot „Lakýrník“. Střídá tři útoky:
##   1. přejede stříkací pistolí obloukem a zasype ho kapkami barvy,
##   2. hodí několik plechovek barvy – po dopadu rozstříknou kapky a nechají kaluže,
##   3. prudce se přesune na druhou stranu, nechá za sebou pruh barvy a vystřelí vějíř.
## Rozzuřený stříká dvěma oblouky naráz.

const TEX := preload("res://assets/sprites/boss_painter_anim.png")
const T_PAINT := preload("res://assets/sprites/bullet_paint.png")
const PUDDLE := preload("res://scripts/paint_puddle.gd")

enum Mode { MOVE, SWEEP, BOMBS, DASH }

var mode := Mode.MOVE
var timer := 1.5
var _last := -1
var _target := Vector2.ZERO
var _angle := 0.0          # kam právě míří pistole (při oblouku)
var _base := 0.0
var _shot := 0.0
var _left := 0             # kolik plechovek ještě hodí


func _init() -> void:
	super._init()
	boss_name = "LAKÝRNÍK"
	hp = 55.0
	texture = TEX
	frames = 2


func _ready() -> void:
	super._ready()
	_target = position


func think(delta: float) -> void:
	timer -= delta
	_shot -= delta
	var p := pace()
	sprite.frame = 1 if mode != Mode.MOVE else int(Time.get_ticks_msec() / 400) % 2
	match mode:
		Mode.MOVE:
			velocity = position.direction_to(_target) * 30.0 * p if position.distance_to(_target) > 3.0 else Vector2.ZERO
			if timer <= 0.0:
				_next()
		Mode.SWEEP:
			velocity = Vector2.ZERO
			_angle += 1.7 * delta * p
			if _shot <= 0.0:
				_shot = 0.08 / p
				shoot(Vector2.RIGHT.rotated(_angle), 70.0, 3.0, T_PAINT)
				if angry():                               # zrcadlový druhý oblouk
					shoot(Vector2.RIGHT.rotated(2.0 * _base - _angle), 70.0, 3.0, T_PAINT)
				Sfx.play("enemy_shoot", -10.0)
			if timer <= 0.0:
				_rest()
		Mode.BOMBS:
			velocity = Vector2.ZERO
			if _shot <= 0.0 and _left > 0 and player:
				_shot = 0.28
				_left -= 1
				var aim: Vector2 = player.position + (Vector2.ZERO if _left == 0 else
					Vector2(randf_range(-40, 40), randf_range(-30, 30)))
				var lob := Lob.new().setup(position + Vector2(10, -12), aim, T_PAINT, 0.85)
				lob.bullets = 4
				lob.bullet_speed = 45.0 * level_speed
				lob.puddle = true
				room.add_child(lob)
			if _left <= 0 and _shot <= 0.0:
				_rest()
		Mode.DASH:
			velocity = position.direction_to(_target) * 150.0 * p
			if _shot <= 0.0:
				_shot = 0.1
				room.add_child(PUDDLE.new().setup(position + Vector2(0, 10)))
			if position.distance_to(_target) < 6.0 or timer <= 0.0:
				fan(5 + extra(), 72.0, 14.0, T_PAINT)
				_rest()


func _next() -> void:
	var options := [Mode.SWEEP, Mode.BOMBS, Mode.DASH]
	options.erase(_last)                 # nikdy dvakrát stejný útok za sebou
	mode = options.pick_random()
	_last = mode
	match mode:
		Mode.SWEEP:
			_base = direction_to_player().angle()
			_angle = _base - 1.1
			timer = 2.2 / (1.7 * pace())          # pistole přejede oblouk asi 2,2 radiánu (126°)
			Sfx.play("paint")
		Mode.BOMBS:
			_left = 3 + tier + (1 if angry() else 0)
			_shot = 0.3
		Mode.DASH:
			var top: float = room.inside.position.y               # přejede na druhou stranu místnosti
			_target = Vector2(room.center.x * 2.0 - position.x, randf_range(top + 28, top + 60)).clamp(
				room.inside.position + Vector2(24, 24), Vector2(room.inside.end.x - 24, top + 64))
			timer = 1.5
			Sfx.play("boss_charge")


func _rest() -> void:
	mode = Mode.MOVE
	timer = randf_range(1.0, 1.6) / pace()
	var top: float = room.inside.position.y
	_target = Vector2(randf_range(room.inside.position.x + 44, room.inside.end.x - 44), randf_range(top + 28, top + 60))
