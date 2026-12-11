extends Area2D
## Podstavec s předmětem (v pokladové místnosti zdarma, v obchodě za šrouby).
## Předmět se bere tlačítkem „vzít / koupit“ (F / RB), když robot stojí u podstavce –
## jen projít kolem nestačí, aby ho hráč omylem nekoupil.

signal taken(pedestal)

const TEX_PEDESTAL := preload("res://assets/sprites/pedestal.png")

var data: Dictionary          # {"id", "pos", "price"}
var item_sprite: Sprite2D
var _info: Label
var _t := 0.0
var _cooldown := 0.0


var _for: Node = null

func setup(item_data: Dictionary) -> void:
	data = item_data
	position = data["pos"]


func _ready() -> void:
	var base := Sprite2D.new()
	base.texture = TEX_PEDESTAL
	base.position = Vector2(0, 4)
	add_child(base)
	item_sprite = Sprite2D.new()
	item_sprite.texture = Items.ALL[data["id"]]["icon"]
	item_sprite.position = Vector2(0, -6)
	add_child(item_sprite)
	var shape := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(14, 16)
	shape.shape = r
	add_child(shape)
	collision_layer = 32
	collision_mask = 2
	if data.get("price", 0) > 0:
		var label := Label.new()
		label.text = Fx.screws(data["price"])
		label.label_settings = Fx.small_text(Color(1, 0.8, 0.2))
		label.position = Vector2(-30, 12)
		label.size = Vector2(60, 10)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(label)
	# blokuje cestu jako malá bedna, aby do něj robot jen „ťukl“
	var solid := StaticBody2D.new()
	var sshape := CollisionShape2D.new()
	var sr := RectangleShape2D.new()
	sr.size = Vector2(10, 6)
	sshape.shape = sr
	sshape.position = Vector2(0, 6)
	solid.add_child(sshape)
	add_child(solid)
	# popis předmětu: ukáže se, když robot stojí blízko (ať ví, co bere nebo kupuje)
	_info = Label.new()
	_info.label_settings = Fx.small_text(Color(0.85, 0.95, 1.0), 6)
	_info.position = Vector2(-70, -44)
	_info.size = Vector2(140, 28)
	_info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_info.z_index = 20
	_info.visible = false
	add_child(_info)


func _process(delta: float) -> void:
	_t += delta
	_cooldown -= delta
	item_sprite.position.y = -7.0 + sin(_t * 3.0) * 1.5
	var p := Fx.nearest_robot(self)
	var near: bool = p != null and global_position.distance_to(p.global_position) < 30.0
	if near and (not _info.visible or _for != p):       # ve hře ve dvou: popis pro bližšího robota
		_for = p
		var item: Dictionary = Items.ALL[data["id"]]
		var prompt := tr("%s: koupit" if data.get("price", 0) > 0 else "%s: vzít") % Controls.key_name("interact", Controls.using_pad, p.who)
		_info.text = "%s\n%s\n%s" % [tr(item["name"]), tr(item["desc"]), prompt]
	_info.visible = near
	if near and Input.is_action_just_pressed(p.act("interact")):
		_take(p)


func _take(body: Node) -> void:
	var price: int = data.get("price", 0)
	if price > body.screws:
		if _cooldown <= 0.0:
			_cooldown = 1.0
			Fx.float_text(get_parent(), position + Vector2(0, -10), "Málo šroubů", Color(1, 0.5, 0.4))
		return
	body.screws -= price
	body.apply_item(data["id"])
	Stats.items_taken.append(Items.ALL[data["id"]]["name"])
	Sfx.play("item")
	Fx.sparks(get_parent(), position, "turquoise", 18, 90.0)
	taken.emit(self)
	queue_free()
