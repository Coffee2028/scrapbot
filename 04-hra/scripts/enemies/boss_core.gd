extends Boss
## Boss Jádra: umělá inteligence „Jádro“ v kovové kouli. Střídá útoky:
##   1. laser: nejdřív tenké čáry ukážou, kudy povedou paprsky, pak se paprsky pomalu
##      otáčí a robot před nimi musí utíkat,
##   2. spirála střel,
##   3. vyvolá Jiskry (od MK.II i Štítový dron).
## Po každém útoku se přenese jinam a při objevení vystřelí kruh střel.

const TEX := preload("res://assets/sprites/boss_core_anim.png")

enum Mode { FLOAT, AIM, LASER, SPIRAL, SUMMON, BLINK }

var mode := Mode.FLOAT
var timer := 1.8
var _last := -1
var _beams: Array[float] = []        # úhly paprsků
var _spin := 1.0
var _shot := 0.0
var _arm := 0.0
var _target := Vector2.ZERO
var _layer: Node2D                   # paprsky se kreslí nad roboty


func _init() -> void:
	super._init()
	boss_name = "JÁDRO"
	hp = 75.0
	texture = TEX
	frames = 2
	anim_fps = 3.0


func _ready() -> void:
	super._ready()
	_target = position
	_layer = Node2D.new()
	_layer.z_index = 6
	_layer.draw.connect(_draw_beams)
	add_child(_layer)


func think(delta: float) -> void:
	timer -= delta
	_shot -= delta
	var p := pace()
	sprite.position.y = sin(Time.get_ticks_msec() / 300.0) * 1.5    # vznáší se
	velocity = Vector2.ZERO
	match mode:
		Mode.FLOAT:
			velocity = position.direction_to(_target) * 20.0 if position.distance_to(_target) > 3.0 else Vector2.ZERO
			if timer <= 0.0:
				_next()
		Mode.AIM:
			if timer <= 0.0:
				mode = Mode.LASER
				timer = 3.2
				Sfx.play("laser")
		Mode.LASER:
			for i in _beams.size():
				_beams[i] += _spin * 0.6 * (1.0 + 0.1 * tier) * delta
			_hurt_by_beams()
			if _shot <= 0.0:
				_shot = 0.5
				Sfx.play("laser", -8.0)
			if timer <= 0.0:
				_beams.clear()
				_blink()
		Mode.SPIRAL:
			if _shot <= 0.0:
				_shot = 0.1 / p
				var arms := 2 + (1 if angry() else 0) + mini(tier, 2)
				for i in arms:
					shoot(Vector2.RIGHT.rotated(_arm + TAU * i / arms), 62.0)
				_arm += 0.33 * _spin
				Sfx.play("enemy_shoot", -10.0)
			if timer <= 0.0:
				_blink()
		Mode.SUMMON:
			if timer <= 0.0:
				for side in [-1.0, 1.0]:
					var kind := "shield" if tier > 0 and side > 0.0 else "spark"
					summon(kind, position + Vector2(24.0 * side, 6.0))
				_blink()
		Mode.BLINK:
			_layer.queue_redraw()
			if timer <= 0.0:
				sprite.visible = true
				collision_layer = 4
				ring(8 + extra(), 55.0, randf() * TAU)
				Fx.sparks(get_parent(), position, "turquoise", 16, 90.0)
				mode = Mode.FLOAT
				timer = randf_range(1.0, 1.5) / p
	_layer.queue_redraw()


func _next() -> void:
	var options := [Mode.AIM, Mode.SPIRAL, Mode.SUMMON]
	options.erase(_last)
	if minions() >= 3:
		options.erase(Mode.SUMMON)
	mode = options.pick_random()
	_last = mode
	_spin = [-1.0, 1.0].pick_random()
	match mode:
		Mode.AIM:
			var n := mini(2 + (1 if angry() else 0) + tier, 4)
			var start := randf() * TAU
			_beams.clear()
			for i in n:
				_beams.append(start + TAU * i / n)
			timer = 0.9
			Sfx.play("boss_charge")
		Mode.SPIRAL:
			timer = 2.4
			_arm = randf() * TAU
		Mode.SUMMON:
			timer = 0.5
			Sfx.play("teleport")


## Přenese se jinam: na chvíli zmizí a nové místo bliká.
func _blink() -> void:
	mode = Mode.BLINK
	timer = 0.6
	sprite.visible = false
	collision_layer = 0
	Sfx.play("teleport")
	Fx.sparks(get_parent(), position, "turquoise", 12, 70.0)
	var area: Rect2 = room.inside
	var spot := Vector2(randf_range(area.position.x + 44, area.end.x - 44), randf_range(area.position.y + 24, area.position.y + 84))
	if player and spot.distance_to(player.position) < 50.0:       # ne robotovi na hlavu
		spot = room.center * 2.0 - spot
	position = spot.clamp(area.position + Vector2(24, 20), area.end - Vector2(24, 40))
	_target = position


func is_active() -> bool:
	return super.is_active() and mode != Mode.BLINK


## Konec paprsku: tam, kde narazí do zdi.
func _beam_end(angle: float) -> Vector2:
	var d := Vector2.RIGHT.rotated(angle)
	var t := INF
	for axis in 2:
		if absf(d[axis]) > 0.001:
			var bound: float = (room.inside.end[axis] if d[axis] > 0.0 else room.inside.position[axis])
			t = minf(t, (bound - position[axis]) / d[axis])
	return position + d * maxf(t, 0.0)


func _hurt_by_beams() -> void:
	for p in get_tree().get_nodes_in_group("player"):      # ve hře ve dvou pálí oba roboty
		for a in _beams:
			var closest := Geometry2D.get_closest_point_to_segment(p.position, position, _beam_end(a))
			if closest.distance_to(p.position) < 5.0:
				p.take_damage(1)
				break


func _draw_beams() -> void:
	if mode == Mode.BLINK and int(timer * 12) % 2 == 0:
		_layer.draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, Color(0.1, 0.9, 0.85, 0.8), 1.0)
	for a in _beams:
		var end := _beam_end(a) - position
		if mode == Mode.AIM:
			_layer.draw_line(Vector2.ZERO, end, Color(1.0, 0.3, 0.3, 0.5), 1.0)       # varování
		elif mode == Mode.LASER:
			var flicker := 0.8 + 0.2 * sin(Time.get_ticks_msec() / 30.0)
			_layer.draw_line(Vector2.ZERO, end, Color(0.1, 0.9, 0.85, 0.35 * flicker), 7.0)
			_layer.draw_line(Vector2.ZERO, end, Color(0.85, 1.0, 1.0, flicker), 3.0)
