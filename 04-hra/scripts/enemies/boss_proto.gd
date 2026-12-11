extends Boss
## Tajný boss PROTOTYP: první, rezavá verze robota, kterou továrna zavřela do tajné
## místnosti na patře Jádra. Útoky se střídají:
##   1. výpad: zabliká a červená čára ukáže, kudy pojede; o zeď se rozprskne kruhem střel,
##   2. salvy jako robot: 6× za sebou 4 střely (kříž a úhlopříčky střídavě, rozzuřený 8),
##   3. EMP: kolem sebe nabíjí fialový kruh – kdo je uvnitř, když bouchne, dostane zásah.
## Pod polovinou životů jednou zavolá dva Endoskelety.

const TEX := preload("res://assets/sprites/boss_proto.png")   # 2 snímky: normální / nabitý
const PULSE_R := 52.0
const PULSE_TIME := 1.1

enum Mode { WALK, AIM, DASH, VOLLEY, PULSE }

var mode := Mode.WALK
var timer := 1.5
var _last := -1
var _dir := Vector2.RIGHT
var _shot := 0.0
var _volleys := 0
var _pulse := 0.0
var _called := false


func _init() -> void:
	super._init()
	boss_name = "PROTOTYP"
	hp = 110.0
	texture = TEX
	frames = 2


func think(delta: float) -> void:
	timer -= delta
	_shot -= delta
	var p := pace()
	if angry() and not _called:
		_called = true
		for side in [-1.0, 1.0]:
			summon("endo", position + Vector2(28.0 * side, 0.0))
	match mode:
		Mode.WALK:
			velocity = direction_to_player() * 26.0
			sprite.frame = 0
			if timer <= 0.0:
				_next()
		Mode.AIM:
			velocity = Vector2.ZERO
			sprite.frame = int(timer * 16.0) % 2
			if timer <= 0.0:
				mode = Mode.DASH
				timer = 0.6
				Sfx.play("jet")
		Mode.DASH:
			velocity = _dir * 210.0 / level_speed            # výpad je stejně rychlý v každém patře
			if get_slide_collision_count() > 0 or timer <= 0.0:
				if get_slide_collision_count() > 0:
					ring(10 + extra(), 60.0, randf() * TAU)
					Fx.sparks(get_parent(), position + _dir * 12.0, "orange", 16, 90.0)
					if room:
						room.shake(4.0)
				_to_walk(p)
		Mode.VOLLEY:
			velocity = Vector2.ZERO
			if _shot <= 0.0:
				_shot = 0.28 / p
				var n := 8 if angry() else 4
				var base := 0.0 if _volleys % 2 == 0 else PI / 4.0
				for i in n:
					shoot(Vector2.RIGHT.rotated(base + TAU * i / n), 80.0)
				_volleys += 1
				Sfx.play("shoot", -4.0)
				if _volleys >= 6:
					_to_walk(p)
		Mode.PULSE:
			velocity = Vector2.ZERO
			_pulse += delta
			sprite.frame = 1
			if _pulse >= PULSE_TIME:
				Sfx.play("emp")
				Fx.sparks(get_parent(), position, "violet", 30, 140.0)
				for r in get_tree().get_nodes_in_group("player"):
					if r.position.distance_to(position) <= PULSE_R + 4.0 and r.flight <= 0.0:
						r.take_damage(1)
				_pulse = 0.0
				_to_walk(p)
	queue_redraw()


func _to_walk(p: float) -> void:
	mode = Mode.WALK
	timer = randf_range(0.8, 1.3) / p
	sprite.frame = 0


func _next() -> void:
	var options := [Mode.AIM, Mode.VOLLEY, Mode.PULSE]
	options.erase(_last)
	mode = options.pick_random()
	_last = mode
	match mode:
		Mode.AIM:
			_dir = direction_to_player()
			timer = 0.6
			Sfx.play("boss_charge")
		Mode.VOLLEY:
			_volleys = 0
			_shot = 0.3
		Mode.PULSE:
			_pulse = 0.0
			Sfx.play("charge")


## Varování: čára výpadu a nabíjející se kruh EMP.
func _draw() -> void:
	if mode == Mode.AIM:
		draw_line(Vector2.ZERO, _dir * 160.0, Color(1.0, 0.2, 0.25, 0.55), 1.0)
	if mode == Mode.PULSE:
		draw_arc(Vector2.ZERO, PULSE_R, 0.0, TAU, 40, Color(0.6, 0.4, 1.0, 0.5), 1.0)
		draw_circle(Vector2.ZERO, PULSE_R * clampf(_pulse / PULSE_TIME, 0.0, 1.0), Color(0.6, 0.4, 1.0, 0.2))
