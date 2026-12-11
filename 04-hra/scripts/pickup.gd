extends Area2D
## Věci na zemi: článek baterie (+1 život), šroub (peníze), EMP nálož.
## V obchodě mají cenu ve šroubech a kupují se tlačítkem „vzít / koupit“ (F / RB);
## věci zdarma robot sebere, když přes ně projde.

signal collected(pickup)

const TEXTURES := {
	"battery": preload("res://assets/sprites/pickup_battery.png"),
	"screw": preload("res://assets/sprites/pickup_screw.png"),
	"emp": preload("res://assets/sprites/pickup_emp.png"),
}

var data: Dictionary          # záznam v datech místnosti: {"kind", "pos", "price"}
var sprite: Sprite2D
var _t := 0.0
var _cooldown := 0.0
var _price_label: Label       # jen u zboží v obchodě


func setup(pickup_data: Dictionary) -> void:
	data = pickup_data
	position = data["pos"]


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture = TEXTURES[data["kind"]]
	add_child(sprite)
	var shape := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 7.0
	shape.shape = c
	add_child(shape)
	collision_layer = 32
	collision_mask = 2
	body_entered.connect(_on_body)
	_t = randf() * TAU
	if data.get("price", 0) > 0:
		var label := Label.new()
		label.text = Fx.screws(data["price"])
		label.label_settings = Fx.small_text(Color(1, 0.8, 0.2))
		label.position = Vector2(-30, 6)
		label.size = Vector2(60, 10)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(label)
		_price_label = label
	# při vypadnutí z nepřítele malý poskok
	scale = Vector2(0.3, 0.3)
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK)


func _process(delta: float) -> void:
	_t += delta
	_pull_to_magnet(delta)
	if _price_label:
		_buy_prompt()
	_cooldown -= delta
	sprite.position.y = sin(_t * 4.0) * 1.0


## Magnet na šrouby: věc zdarma v okolí robota se k němu přitáhne
## (baterie jen tehdy, když ji robot potřebuje).
func _pull_to_magnet(delta: float) -> void:
	if data.get("price", 0) > 0:
		return
	var p := get_tree().get_first_node_in_group("player")
	if p == null or not p.magnet or p.is_dead():
		return
	if data["kind"] == "battery" and p.cells >= p.max_cells:
		return
	if global_position.distance_to(p.global_position) < 60.0:
		global_position = global_position.move_toward(p.global_position, 110.0 * delta)
		data["pos"] = position          # ať je věc po návratu do místnosti tam, kam dojela


## Zboží v obchodě: když robot stojí u něj, cenovka ukáže i tlačítko („F: koupit“).
func _buy_prompt() -> void:
	var p := get_tree().get_first_node_in_group("player")
	var near: bool = p != null and not p.is_dead() and global_position.distance_to(p.global_position) < 18.0
	var price_text := Fx.screws(data["price"])
	_price_label.text = (tr("%s: koupit") % Controls.key_name("interact") + "\n" + price_text) if near else price_text
	if near and Input.is_action_just_pressed("interact"):
		_try_collect(p)


func _on_body(body: Node) -> void:
	if body.has_method("apply_item") and data.get("price", 0) == 0:
		_try_collect(body)


func _try_collect(player) -> void:
	var price: int = data.get("price", 0)
	if price > player.screws:
		if _cooldown <= 0.0:
			_cooldown = 1.0
			Fx.float_text(get_parent(), position, "Málo šroubů", Color(1, 0.5, 0.4))
		return
	var ok := true
	match data["kind"]:
		"battery":
			ok = player.heal(1)
			if not ok and _cooldown <= 0.0:
				_cooldown = 1.0
				Fx.float_text(get_parent(), position, "Baterie je plná", Color(0.7, 0.9, 1))
		"screw":
			player.screws += 2 if player.golden else 1      # Zlatý šroub: dvojnásobek
		"emp":
			player.emps += 1
	if not ok:
		return
	player.screws -= price
	player.stats_changed.emit()
	Sfx.play("pickup")
	Fx.sparks(get_parent(), position, "white", 6, 40.0)
	collected.emit(self)
	queue_free()
