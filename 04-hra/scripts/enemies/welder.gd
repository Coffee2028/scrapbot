extends Enemy
## Svářeč (Slévárna): přijde k robotovi, chvíli nabíjí hořák (bliká) a pak máchne
## obloukem jisker před sebou. Kde oblouk skončí, zůstane na 3 s hořící podlaha.

const TEX := preload("res://assets/sprites/welder.png")
const T_FIRE := preload("res://assets/sprites/bullet_fire.png")
const HAZARD := preload("res://scripts/hazard.gd")
const SPEED := 30.0

enum Mode { WALK, CHARGE, SWEEP, REST }

var mode := Mode.WALK
var timer := 0.0
var _aim := Vector2.RIGHT
var _shot_t := 0.0


func _init() -> void:
	hp = 5.0
	texture = TEX
	frames = 2
	radius = 6.5


func think(delta: float) -> void:
	timer -= delta
	match mode:
		Mode.WALK:
			velocity = path_to_player(delta) * SPEED
			sprite.frame = 0
			if player and position.distance_to(player.position) < 50.0:
				mode = Mode.CHARGE
				timer = 0.7
				Sfx.play("charge", -12.0)
		Mode.CHARGE:
			velocity = Vector2.ZERO
			_aim = direction_to_player()
			sprite.frame = int(timer * 20.0) % 2
			if timer <= 0.0:
				mode = Mode.SWEEP
				timer = 0.6
		Mode.SWEEP:
			velocity = Vector2.ZERO
			sprite.frame = 1
			_shot_t -= delta
			if _shot_t <= 0.0:
				_shot_t = 0.05
				var k := 1.0 - timer / 0.6                       # 0..1 – kde v oblouku jsme
				shoot(_aim.rotated(lerpf(-1.0, 1.0, k)), 95.0, 0.5, T_FIRE)
				if int(k * 10.0) % 3 == 0:
					Sfx.play("flame", -12.0, 0.2)
			if timer <= 0.0:
				if room:
					room.add_child.call_deferred(HAZARD.new().setup({"kind": "fire", "pos": position + _aim * 34.0}))
				mode = Mode.REST
				timer = 2.0
		Mode.REST:
			velocity = path_to_player(delta) * SPEED * 0.4
			sprite.frame = 0
			if timer <= 0.0:
				mode = Mode.WALK
	var face := _aim.x if mode != Mode.WALK else velocity.x
	if face != 0.0:
		sprite.flip_h = face < 0.0
