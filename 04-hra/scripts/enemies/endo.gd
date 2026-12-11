extends Enemy
## Endoskelet: holá kovová kostra, jde pomalu k robotovi. Když ho „zničíš“, rozpadne se
## na hromádku dílů – a za 3 s se zase poskládá (s polovinou životů). Vstane jen jednou.
## Aby nevstal, rozstřílej hromádku (nebo na ni hoď EMP), dokud leží. Hromádka nebolí.

const TEX := preload("res://assets/sprites/endo.png")   # 3 snímky: 2× chůze, hromádka
const SPEED := 32.0
const PILE_TIME := 3.0

var _pile := 0.0               # > 0: leží jako hromádka dílů (kolik sekund ještě)
var _rose := false             # už jednou vstal


func _init() -> void:
	hp = 4.0
	texture = TEX
	frames = 3
	radius = 6.0


func think(delta: float) -> void:
	if _pile > 0.0:
		velocity = Vector2.ZERO
		knockback = Vector2.ZERO
		_pile -= delta
		sprite.frame = 2
		sprite.position.x = sin(_pile * 60.0) * 0.8 if _pile < 0.8 else 0.0   # před vstáním se třese
		if _pile <= 0.0:
			_rise()
		return
	velocity = path_to_player(delta) * SPEED
	_anim += delta * 5.0
	sprite.frame = int(_anim) % 2
	if velocity.x != 0.0:
		sprite.flip_h = velocity.x < 0.0


func die() -> void:
	if _dead:
		return
	if not _rose and _pile <= 0.0:          # poprvé se jen rozpadne
		_pile = PILE_TIME
		harmless = true
		hp = 2.0 * (1.0 + 0.3 * (level - 1))
		Sfx.play("crate", -2.0, 0.3)
		Fx.sparks(get_parent(), position, "white", 8, 50.0)
		return
	super.die()


func _rise() -> void:
	_rose = true
	harmless = false
	hp = max_hp * 0.5
	sprite.position.x = 0.0
	_flash = 0.15
	Sfx.play("blip", -4.0)
	Fx.sparks(get_parent(), position, "orange", 8, 50.0)
