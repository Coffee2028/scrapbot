extends Enemy
## Štítový dron (Jádro): krouží kolem robota a míří na něj štítem. Střely zepředu
## se od štítu odrazí – musíš ho obejít a trefit ze strany nebo zezadu (EMP projde vždy).
## Štít se otáčí jen pomalu a po 10 zásazích praskne (za 4 s se obnoví),
## takže ani dron zahnaný do rohu není nesmrtelný.

const TEX := preload("res://assets/sprites/shield_anim.png")
const SPEED := 34.0
const TURN := 1.0               # jak rychle se otáčí štít (radiány za sekundu)
const SHIELD_HITS := 10         # kolik střel štít vydrží
const SHIELD_BACK := 4.0        # za kolik sekund se rozbitý štít obnoví

var facing := Vector2.LEFT
var cooldown := 2.0
var _orbit := 1.0
var shield := SHIELD_HITS
var _broken := 0.0


func _init() -> void:
	hp = 5.0
	texture = TEX
	frames = 2
	anim_fps = 3.0
	radius = 6.5
	flying = true


func _ready() -> void:
	super._ready()
	_orbit = [-1.0, 1.0].pick_random()
	cooldown = randf_range(1.0, 2.5)


func think(delta: float) -> void:
	var to_player := direction_to_player()
	var dist := global_position.distance_to(player.global_position) if player else 0.0
	# krouží asi 55 px od robota
	velocity = (to_player.orthogonal() * _orbit + to_player * clampf((dist - 55.0) / 30.0, -1.0, 1.0)) * SPEED
	if get_slide_collision_count() > 0:
		_orbit = -_orbit
	if _broken > 0.0:
		_broken -= delta
		if _broken <= 0.0:
			shield = SHIELD_HITS
			sprite.modulate = Color.WHITE
			Sfx.play("shield", -6.0)
	facing = facing.rotated(clampf(facing.angle_to(to_player), -TURN * delta, TURN * delta))
	sprite.rotation = facing.angle()
	cooldown -= delta
	if cooldown <= 0.0:
		cooldown = 2.2 / level_speed
		shoot(to_player, 75.0)
		Sfx.play("enemy_shoot", -8.0)


func hit(damage: float, from_dir := Vector2.ZERO, pierce := false, quiet := false) -> void:
	if not pierce and _broken <= 0.0 and from_dir.dot(facing) < -0.45:     # střela letí proti štítu
		shield -= 1
		if shield <= 0:                                 # štít praskl
			_broken = SHIELD_BACK
			sprite.modulate = Color(0.55, 0.55, 0.65)
			Sfx.play("explode", -8.0)
			Fx.sparks(get_parent(), position + facing * 7.0, "turquoise", 16, 100.0)
			Fx.float_text(get_parent(), position + Vector2(0, -10), tr("Štít rozbit!"), Color(0.6, 0.9, 1.0), 6)
			return
		Sfx.play("shield", -4.0)
		Fx.sparks(get_parent(), position + facing * 7.0, "white", 8, 70.0)
		_flash = 0.06                                   # štít blikne
		var game: Node = room.game if room else null
		if game and not game.shield_hint:               # poprvé v pokusu: nápověda
			game.shield_hint = true
			game.hud.show_banner("Štít! Obejdi ho, nebo ho rozstřílej (vydrží 10 ran). EMP projde vždy.", 3.0)
		knockback += from_dir * 25.0
		return
	super.hit(damage, from_dir, pierce, quiet)
