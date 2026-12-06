extends Node3D
# Порт-Нова: оригинальная игра в духе open-world. Поставь SHADOWS=false, если лагает.
const SHADOWS: bool = true
const W_PRICE := [0, 600, 900, 1500, 2200, 3500]
const AMMO_PRICE := [100, 100, 120, 150, 200, 400]
const PACK := [30, 60, 12, 60, 10, 4]
const PORT: int = 7777
const W_COL := [Color(1.0, 0.9, 0.3), Color(1.0, 0.7, 0.2), Color(1.0, 0.5, 0.2), Color(0.6, 1.0, 0.4), Color(0.4, 0.8, 1.0), Color(1.0, 0.3, 0.1)]
const W_TH := [1.0, 0.8, 2.5, 1.2, 1.6, 4.0]
const W_DESC := ["слабый, надёжный", "очень быстрый", "мощный вблизи", "быстрый и дальний", "дальний, урон 6", "взрыв по площади"]
const TALK := ["Волки засели на складе на юго-востоке. Без пистолета не ходи.", "В парках и на улицах валяются монеты, смотри под ноги.", "Дрифтуй на пустых перекрёстках: за заносы платят.", "Ночью включай фары, иначе в кого-нибудь влетишь.", "В казино на западе иногда везёт. Иногда.", "Мастерская с зелёным столбом смоет твой розыск.", "Говорят, в башне на северо-востоке сидит сам Рустам.", "Тюнинг-мастерская может разогнать любую тачку."]
const CAR_TOP := [26.0, 40.0, 22.0, 34.0]
const CAR_ACC := [9.0, 16.0, 6.0, 14.0]
const CAR_GRIP := [5.0, 3.5, 7.0, 3.0]
const CAR_HP := [100.0, 80.0, 180.0, 110.0]
const CAR_PRICE := [0, 3500, 1200, 2000]
const CAR_NAMES := ["Седан", "Спорткар", "Грузовик", "Купе"]
const CAR_COL := [Color(0.8, 0.05, 0.05), Color(0.95, 0.8, 0.05), Color(0.2, 0.3, 0.25), Color(0.1, 0.25, 0.8)]
const SHIRT_NAMES := ["Красная", "Синяя", "Чёрная", "Белая", "Зелёная", "Жёлтая"]
const SHIRT_COLS := [Color(0.8, 0.1, 0.1), Color(0.1, 0.3, 0.9), Color(0.05, 0.05, 0.05), Color(0.95, 0.95, 0.95), Color(0.1, 0.6, 0.2), Color(0.95, 0.85, 0.1)]
const DIRS := [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]

class Minimap extends Control:
	var main
	var p: Vector3 = Vector3.ZERO
	var sc: float = 1.0
	var c: Vector2 = Vector2.ZERO
	func _pt(w: Vector3, col: Color, r: float) -> void:
		var v: Vector2 = Vector2(w.x - p.x, w.z - p.z) * sc
		var lim: float = size.x / 2.0 - 6.0
		if absf(v.x) > lim or absf(v.y) > lim:
			v = v * (lim / maxf(absf(v.x), absf(v.y)))
		draw_circle(c + v, r, col)
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.6))
		if main == null:
			return
		c = size / 2.0
		sc = size.x / 260.0
		p = main.focus
		for k in range(-6, 6):
			var w: float = 20.0 + 40.0 * k
			var sx: float = c.x + (w - p.x) * sc
			var sy: float = c.y + (w - p.z) * sc
			if sx > 0.0 and sx < size.x:
				draw_line(Vector2(sx, 0), Vector2(sx, size.y), Color(0.35, 0.35, 0.4), 5.0)
			if sy > 0.0 and sy < size.y:
				draw_line(Vector2(0, sy), Vector2(size.x, sy), Color(0.35, 0.35, 0.4), 5.0)
		for i in main.shops.size():
			_pt(main.shops[i], main.shop_cols[main.shop_types[i]], 5.0)
		if main.m_active:
			_pt(main.m_target, Color(1.0, 0.9, 0.1), 6.0)
		for i in main.police.size():
			if main.police_on[i]:
				_pt(main.police[i].position, Color(0.3, 0.3, 1.0), 4.0)
		for i in main.gang.size():
			if main.gang_on[i]:
				_pt(main.gang[i].position, Color.RED, 4.0)
		_pt(main.spray, Color(0.2, 1.0, 0.3), 5.0)
		_pt(p, Color.WHITE, 5.0)

var player: CharacterBody3D
var player_vis: Node3D
var player_shirt: StandardMaterial3D
var car: CharacterBody3D
var cam: Camera3D
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var label: Label
var say_label: Label
var flash: ColorRect
var shop_panel: PanelContainer
var minimap: Control
var tracer: MeshInstance3D
var marker: MeshInstance3D
var marker_mat: StandardMaterial3D
var mat_bulb: StandardMaterial3D
var mat_trunk: StandardMaterial3D
var mat_leaf: StandardMaterial3D
var wall_tex: Array[ImageTexture] = []
var emit_tex: Array[ImageTexture] = []
var wall_mats: Array[StandardMaterial3D] = []
var npcs: Array[CharacterBody3D] = []
var npc_vis: Array[Node3D] = []
var npc_dir: Array[Vector3] = []
var police: Array[CharacterBody3D] = []
var police_hp: Array[int] = []
var police_on: Array[bool] = []
var traffic: Array[CharacterBody3D] = []
var traffic_dir: Array[Vector3] = []
var traffic_cross: Array[float] = []
var gang: Array[CharacterBody3D] = []
var gang_vis: Array[Node3D] = []
var gang_hp: Array[int] = []
var gang_on: Array[bool] = []
var gang_cd: Array[float] = []
var shops: Array[Vector3] = [Vector3(-20, 0, -20), Vector3(100, 0, 60), Vector3(-140, 0, 100), Vector3(180, 0, 20), Vector3(-180, 0, -60), Vector3(60, 0, -180), Vector3(20, 0, 100), Vector3(-100, 0, -20), Vector3(140, 0, -60), Vector3(-60, 0, 180), Vector3(-180, 0, 140), Vector3(100, 0, 140)]
var shop_types: Array[int] = [0, 1, 2, 0, 1, 2, 3, 4, 5, 3, 4, 5]
var shop_cols: Array[Color] = [Color(0.2, 0.5, 1.0), Color(0.8, 0.3, 0.9), Color(1.0, 0.55, 0.1), Color(0.2, 0.9, 0.3), Color(0.8, 0.8, 0.8), Color(1.0, 0.85, 0.1)]
var started: bool = false
var online: bool = false
var dedicated: bool = false
var my_name: String = "Игрок"
var remotes: Dictionary = {}
var net_t: float = 0.0
var menu: ColorRect
var menu_status: Label
var ip_edit: LineEdit
var name_edit: LineEdit
var shop_box: VBoxContainer
var shop_t: int = 0
var shop_i: int = 0
var car_vel: Vector3 = Vector3.ZERO
var hb_held: bool = false
var drift_score: float = 0.0
var drift_gap: float = 0.0
var smoke: CPUParticles3D
var story: Array[Dictionary] = [
	{"t": "goto", "pos": Vector3(-60, 0, 20), "text": "Дойди до кафе дяди Фаруха", "reward": 200, "car": false, "n": 0,
	"say": "Порт-Нова. Ты Артём, приехал в город без гроша. Единственная зацепка: дядя Фарух. Иди в кафе, смотри на жёлтый столб и мини-карту."},
	{"t": "goto", "pos": Vector3(-100, 0, -100), "text": "Отвези посылку в гараж на машине", "reward": 400, "car": true, "n": 0,
	"say": "Фарух: Мне нужен водитель. Возьми красную машину рядом с плазой и отвези посылку в гараж на северо-западе. Совет: можно угнать любую машину на дороге, но получишь розыск."},
	{"t": "race", "pos": Vector3.ZERO, "text": "Уличная гонка", "reward": 800, "car": true, "n": 0, "time": 100.0,
	"pts": [Vector3(100, 0, 20), Vector3(100, 0, -100), Vector3(-60, 0, -100), Vector3(-60, 0, 60), Vector3(20, 0, 60)],
	"say": "Фарух: Местные гонщики не уважают новичков. Проедь пять чекпоинтов за 100 секунд, и они замолчат."},
	{"t": "kill", "pos": Vector3(140, 0, 100), "text": "Зачисти склад Красных Волков", "reward": 700, "car": false, "n": 4, "say": "Фарух: Волки украли мой товар. Склад на юго-востоке. Бери пистолет и зачисти его. Если ранят, заедь в магазин за аптечкой."},
	{"t": "escape", "pos": Vector3.ZERO, "text": "Оторвись от полиции: дождись, пока пропадут звёзды", "reward": 500, "car": false, "n": 0, "say": "Выстрелы подняли на уши весь район! Беги или уезжай от полиции, пока звёзды не пропадут."},
	{"t": "boss", "pos": Vector3(180, 0, -140), "text": "Убей главаря Волков Рустама", "reward": 1500, "car": false, "n": 3, "say": "Фарух: Рустам, главарь Волков, засел в башне на северо-востоке. Это последний шаг."},
	{"t": "goto", "pos": Vector3(-60, 0, 20), "text": "Вернись в кафе к Фаруху", "reward": 1000, "car": false, "n": 0, "say": "Рустам повержен. Возвращайся к дяде Фаруху за наградой."}
]
var cur: Dictionary = {}
var ms: int = 0
var stage_t: float = 0.0
var stage_fail: bool = false
var m_active: bool = false
var m_target: Vector3 = Vector3.ZERO
var m_text: String = ""
var pre: String = ""
var say_t: float = 0.0
var in_car: bool = false
var jump: bool = false
var shop_open: bool = false
var shop_ready: bool = true
var yaw: float = 0.0
var car_yaw: float = 0.0
var car_speed: float = 0.0
var hp: float = 100.0
var money: int = 1500
var wanted: int = 0
var wanted_t: float = 0.0
var day_t: float = 0.4
var anim_t: float = 0.0
var shot_cd: float = 0.0
var tracer_t: float = 0.0
var focus: Vector3 = Vector3.ZERO
var tid: int = -1
var look_id: int = -1
var st: Vector2 = Vector2.ZERO
var joy: Vector2 = Vector2.ZERO
var weapon: int = 0
var w_names: Array[String] = ["Пистолет", "SMG", "Дробовик", "Автомат", "Снайперка", "Ракетомёт"]
var w_cd: Array[float] = [0.3, 0.1, 0.8, 0.12, 1.2, 2.0]
var w_rng: Array[float] = [40.0, 35.0, 14.0, 60.0, 150.0, 90.0]
var w_dmg: Array[int] = [1, 1, 3, 2, 6, 8]
var w_ammo: Array[int] = [30, 0, 0, 0, 0, 0]
var w_own: Array[bool] = [true, false, false, false, false, false]
var fire_held: bool = false
var gun_vis: Node3D
var pitch: float = 0.35
var god: bool = false
var armor: float = 0.0
var jump_v: float = 9.0
var grav: float = 25.0
var run_k: float = 7.0
var coins: Array[Node3D] = []
var npc_role: Array[int] = []
var cheat_panel: PanelContainer
var cheat_edit: LineEdit
var car_hp: float = 100.0
var parked: Array[CharacterBody3D] = []
var npc_flee: Array[float] = []
var headlight: SpotLight3D
var boom: MeshInstance3D
var boom_t: float = 0.0
var spray: Vector3 = Vector3(-100, 0, 60)
var spray_ready: bool = true
var rc_i: int = 0
var rc_time: float = 0.0
var heli: Node3D
var heli_rotor: Node3D
var heli_cd: float = 0.0
var carcols: Array[Color] = [Color(0.1, 0.3, 0.8), Color(0.9, 0.8, 0.1), Color(0.15, 0.6, 0.3), Color(0.8, 0.8, 0.8), Color(0.1, 0.1, 0.1), Color(0.9, 0.4, 0.1)]

# ---------- текстуры ----------
func _fill(img: Image, x0: int, y0: int, x1: int, y1: int, col: Color) -> void:
	for x in range(x0, x1):
		for y in range(y0, y1):
			img.set_pixel(x, y, col)

func _tex_asphalt() -> Texture2D:
	if ResourceLoader.exists("res://tex/road.png"):
		return load("res://tex/road.png")
	var img := Image.create_empty(256, 256, false, Image.FORMAT_RGBA8)
	for x in 256:
		for y in 256:
			var v: float = 0.13 + randf() * 0.07
			if randf() < 0.03:
				v += 0.12
			img.set_pixel(x, y, Color(v, v, v + 0.015))
	for k in 14:
		var cx: int = randi() % 256
		var cy: int = randi() % 256
		var rr: int = 6 + randi() % 10
		for x in range(-rr, rr):
			for y in range(-rr, rr):
				if x * x + y * y < rr * rr:
					var px: int = (cx + x + 256) % 256
					var py: int = (cy + y + 256) % 256
					var c0: Color = img.get_pixel(px, py)
					img.set_pixel(px, py, Color(c0.r * 0.7, c0.g * 0.7, c0.b * 0.7))
	var yel := Color(0.9, 0.75, 0.1)
	var whi := Color(0.85, 0.85, 0.85)
	for i in 256:
		if (i / 20) % 2 == 0:
			for t in 4:
				img.set_pixel(i, t, yel)
				img.set_pixel(t, i, yel)
		if i > 44 and i < 212:
			img.set_pixel(i, 26, whi)
			img.set_pixel(i, 230, whi)
			img.set_pixel(26, i, whi)
			img.set_pixel(230, i, whi)
	for u in range(38, 52):
		for v in range(-28, 29):
			if absi(v / 4) % 2 == 0:
				var vv: int = (v + 256) % 256
				img.set_pixel(u, vv, whi)
				img.set_pixel(255 - u, vv, whi)
				img.set_pixel(vv, u, whi)
				img.set_pixel(vv, 255 - u, whi)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _tex_grass() -> Texture2D:
	if ResourceLoader.exists("res://tex/grass.png"):
		return load("res://tex/grass.png")
	var img := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	for x in 128:
		for y in 128:
			var n: float = randf() * 0.15
			var g := Color(0.1 + n * 0.5, 0.35 + n, 0.08 + n * 0.3)
			if randf() < 0.004:
				g = Color(0.95, 0.85, 0.2)
			img.set_pixel(x, y, g)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _tex_concrete() -> Texture2D:
	if ResourceLoader.exists("res://tex/sidewalk.png"):
		return load("res://tex/sidewalk.png")
	var img := Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
	for x in 128:
		for y in 128:
			var t: float = float(((x / 32) * 7 + (y / 32) * 13) % 5) * 0.015
			var v: float = 0.55 + t + randf() * 0.05
			if x % 32 < 2 or y % 32 < 2:
				v = 0.38
			img.set_pixel(x, y, Color(v, v, v * 0.97))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _make_wall(kind: int) -> Array[ImageTexture]:
	var S: int = 256
	var img := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	var em := Image.create_empty(S, S, false, Image.FORMAT_RGBA8)
	em.fill(Color.BLACK)
	var streak: Array[float] = []
	for x in S:
		streak.append(randf() * 0.08)
	for x in S:
		for y in S:
			var n: float = randf() * 0.05
			var col: Color
			if kind == 0:
				var row: int = y / 12
				var xo: int = x + (row % 2) * 14
				if y % 12 < 2 or xo % 28 < 2:
					col = Color(0.64, 0.62, 0.58)
				else:
					var tint: float = float((row * 31 + (xo / 28) * 17) % 13) / 13.0 * 0.14
					col = Color(0.5 + tint + n, 0.24 + tint * 0.4 + n * 0.5, 0.17 + tint * 0.3 + n * 0.4)
			elif kind == 1:
				col = Color(0.2 + n, 0.3 + n, 0.42 + n)
			else:
				col = Color(0.8 + n, 0.74 + n, 0.62 + n)
			var sk: float = streak[x] * float(y) / float(S)
			img.set_pixel(x, y, Color(col.r - sk, col.g - sk, col.b - sk))
	if kind == 1:
		for cx in 8:
			for cy in 8:
				var lit: bool = randf() < 0.3
				var x0: int = cx * 32
				var y0: int = cy * 32
				for x in range(2, 30):
					for y in range(2, 30):
						var tt: float = float(y) / 30.0
						var gc := Color(0.14 + 0.12 * tt, 0.24 + 0.16 * tt, 0.38 + 0.2 * tt)
						if lit:
							gc = Color(1.0, 0.9 - 0.2 * tt, 0.55)
							em.set_pixel(x0 + x, y0 + y, Color(1.0, 0.85, 0.4))
						img.set_pixel(x0 + x, y0 + y, gc)
	else:
		for cx in 4:
			for cy in 4:
				var lit2: bool = randf() < 0.35
				var x0: int = cx * 64 + 12
				var y0: int = cy * 64 + 8
				_fill(img, x0 - 4, y0 - 4, x0 + 44, y0 + 40, Color(0.88, 0.88, 0.85))
				var gcol := Color(0.1, 0.15, 0.25)
				if lit2:
					gcol = Color(1.0, 0.88, 0.5)
				_fill(img, x0, y0, x0 + 18, y0 + 36, gcol)
				_fill(img, x0 + 22, y0, x0 + 40, y0 + 36, gcol)
				if lit2:
					_fill(em, x0, y0, x0 + 18, y0 + 36, Color(1.0, 0.85, 0.4))
					_fill(em, x0 + 22, y0, x0 + 40, y0 + 36, Color(1.0, 0.85, 0.4))
					if randf() < 0.5:
						_fill(img, x0, y0, x0 + 18, y0 + 12, Color(0.8, 0.45, 0.3))
				_fill(img, x0 - 6, y0 + 40, x0 + 46, y0 + 44, Color(0.45, 0.45, 0.45))
				if kind == 2:
					for bx in range(x0 - 6, x0 + 46, 5):
						_fill(img, bx, y0 + 44, bx + 2, y0 + 56, Color(0.2, 0.2, 0.22))
					_fill(img, x0 - 6, y0 + 44, x0 + 46, y0 + 47, Color(0.2, 0.2, 0.22))
	img.generate_mipmaps()
	em.generate_mipmaps()
	var out: Array[ImageTexture] = [ImageTexture.create_from_image(img), ImageTexture.create_from_image(em)]
	return out

func _noise_normal(freq: float, bump: float) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	var t := NoiseTexture2D.new()
	t.width = 256
	t.height = 256
	t.noise = n
	t.seamless = true
	t.as_normal_map = true
	t.bump_strength = bump
	return t

func _mat(tex: Texture2D, col: Color, sc: float, off: float, nrm: Texture2D = null) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = col
	m.roughness = 0.85
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = 1.0
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(sc, sc, sc)
	m.uv1_offset = Vector3(off, off, off)
	return m

func _flat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m

func _emit(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 2.0
	return m

func _glow(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, 0.35)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 1.5
	return m

func _mi(size: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	m.mesh = bm
	return m

func _cyl(r: float, h: float, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.material = mat
	m.mesh = cm
	return m

func _add(parent: Node3D, child: Node3D, at: Vector3) -> void:
	child.position = at
	parent.add_child(child)

func _body(size: Vector3, mat: Material, pos: Vector3, character: bool) -> PhysicsBody3D:
	var b: PhysicsBody3D
	if character:
		b = CharacterBody3D.new()
	else:
		b = StaticBody3D.new()
	var c := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	c.shape = bs
	b.add_child(_mi(size, mat))
	b.add_child(c)
	b.position = pos
	add_child(b)
	return b

func _cbody(size: Vector3, pos: Vector3) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	var c := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	c.shape = bs
	b.add_child(c)
	b.position = pos
	add_child(b)
	return b

# ---------- модели ----------
func _limb(size: Vector3, mat: Material, at: Vector3) -> Node3D:
	var pv := Node3D.new()
	pv.position = at
	var m := _mi(size, mat)
	m.position = Vector3(0, -size.y / 2.0, 0)
	pv.add_child(m)
	return pv

func _human(shirt: Material, scl: float) -> Node3D:
	var h := Node3D.new()
	var skin := _flat(Color(0.85, 0.66, 0.5))
	var pants := _flat(Color(0.15, 0.17, 0.28))
	h.add_child(_limb(Vector3(0.3, 0.85, 0.32), pants, Vector3(-0.17, 0.85, 0)))
	h.add_child(_limb(Vector3(0.3, 0.85, 0.32), pants, Vector3(0.17, 0.85, 0)))
	var al := _limb(Vector3(0.22, 0.7, 0.24), shirt, Vector3(-0.47, 1.6, 0))
	var hl := _mi(Vector3(0.2, 0.2, 0.22), skin)
	hl.position = Vector3(0, -0.72, 0)
	al.add_child(hl)
	h.add_child(al)
	var ar := _limb(Vector3(0.22, 0.7, 0.24), shirt, Vector3(0.47, 1.6, 0))
	var hr := _mi(Vector3(0.2, 0.2, 0.22), skin)
	hr.position = Vector3(0, -0.72, 0)
	ar.add_child(hr)
	h.add_child(ar)
	_add(h, _mi(Vector3(0.7, 0.75, 0.38), shirt), Vector3(0, 1.22, 0))
	_add(h, _mi(Vector3(0.36, 0.38, 0.36), skin), Vector3(0, 1.78, 0))
	_add(h, _mi(Vector3(0.38, 0.14, 0.38), _flat(Color(0.1, 0.08, 0.06))), Vector3(0, 1.98, 0))
	h.scale = Vector3(scl, scl, scl)
	return h

func _anim_human(h: Node3D, t: float, amt: float) -> void:
	(h.get_child(0) as Node3D).rotation.x = sin(t) * amt
	(h.get_child(1) as Node3D).rotation.x = -sin(t) * amt
	(h.get_child(2) as Node3D).rotation.x = -sin(t) * amt
	(h.get_child(3) as Node3D).rotation.x = sin(t) * amt

func _vehicle(color: Color, pos: Vector3, cop: bool) -> CharacterBody3D:
	var v := _cbody(Vector3(2.0, 1.2, 4.2), pos)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = color
	bm.metallic = 0.6
	bm.roughness = 0.3
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.12, 0.18)
	glass.metallic = 0.8
	glass.roughness = 0.1
	var tire := _flat(Color(0.05, 0.05, 0.05))
	_add(v, _mi(Vector3(2.0, 0.6, 4.2), bm), Vector3(0, -0.05, 0))
	_add(v, _mi(Vector3(1.75, 0.5, 2.1), glass), Vector3(0, 0.5, 0.25))
	_add(v, _mi(Vector3(1.8, 0.08, 2.2), bm), Vector3(0, 0.78, 0.25))
	for sx in [-1.0, 1.0]:
		for sz in [-1.35, 1.35]:
			var w := _cyl(0.38, 0.3, tire)
			w.rotation_degrees = Vector3(0, 0, 90)
			w.position = Vector3(sx * 1.0, -0.22, sz)
			v.add_child(w)
	var hlm := _emit(Color(1.0, 0.95, 0.7))
	var tlm := _emit(Color(1.0, 0.1, 0.1))
	for sx in [-0.65, 0.65]:
		_add(v, _mi(Vector3(0.4, 0.18, 0.1), hlm), Vector3(sx * 1.0, 0.0, -2.12))
		_add(v, _mi(Vector3(0.4, 0.18, 0.1), tlm), Vector3(sx * 1.0, 0.0, 2.12))
	if cop:
		_add(v, _mi(Vector3(2.02, 0.22, 2.4), _flat(Color(0.05, 0.05, 0.08))), Vector3(0, -0.05, 0.4))
		_add(v, _mi(Vector3(0.7, 0.16, 0.35), _emit(Color(1.0, 0.1, 0.1))), Vector3(-0.4, 0.9, 0.25))
		_add(v, _mi(Vector3(0.7, 0.16, 0.35), _emit(Color(0.1, 0.3, 1.0))), Vector3(0.4, 0.9, 0.25))
	v.set_meta("body_mat", bm)
	return v

func _tree(pos: Vector3) -> void:
	var tr := _body(Vector3(0.5, 3.0, 0.5), mat_trunk, pos + Vector3(0, 1.5, 0), false)
	var cr := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.9
	sm.height = 3.8
	sm.material = mat_leaf
	cr.mesh = sm
	cr.position = Vector3(0, 2.6, 0)
	tr.add_child(cr)

func _lamp(pos: Vector3) -> void:
	_add(self, _mi(Vector3(0.2, 6.0, 0.2), _flat(Color(0.15, 0.15, 0.17))), pos + Vector3(0, 3.0, 0))
	_add(self, _mi(Vector3(0.7, 0.25, 0.7), mat_bulb), pos + Vector3(0, 6.1, 0))

# ---------- мир ----------
func _spawn_pos() -> Vector3:
	if randf() < 0.5:
		return Vector3(20 + 40 * randi_range(-6, 5), 1.2, randf_range(-240.0, 240.0))
	return Vector3(randf_range(-240.0, 240.0), 1.2, 20 + 40 * randi_range(-6, 5))

func _rand_dir() -> Vector3:
	var dd: Vector3 = DIRS[randi() % 4]
	return dd

func _rand_corner() -> Vector3:
	return Vector3(20 + 40 * randi_range(-5, 5), 0, 20 + 40 * randi_range(-5, 5))

func _right(dv: Vector3) -> Vector3:
	return Vector3(-dv.z, 0, dv.x)

func _ready() -> void:
	randomize()
	my_name = "Игрок%d" % (randi() % 900 + 100)
	if OS.get_cmdline_user_args().has("--server"):
		dedicated = true
		_host()
		return
	sky_mat = ProceduralSkyMaterial.new()
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.003
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = SHADOWS
	sun.directional_shadow_max_distance = 80.0
	add_child(sun)
	mat_trunk = _flat(Color(0.35, 0.22, 0.12))
	mat_leaf = _flat(Color(0.18, 0.5, 0.18))
	mat_bulb = _emit(Color(1.0, 0.9, 0.6))
	mat_bulb.emission_energy_multiplier = 0.0
	for k in 3:
		var pr: Array[ImageTexture] = _make_wall(k)
		wall_tex.append(pr[0])
		emit_tex.append(pr[1])
	var t_road := _tex_asphalt()
	var road_n := _noise_normal(0.4, 2.5)
	var wall_n := _noise_normal(0.25, 3.0)
	var slab := _mat(_tex_concrete(), Color.WHITE, 0.25, 0.0)
	var grass := _mat(_tex_grass(), Color.WHITE, 0.3, 0.0)
	var roof_m := _flat(Color(0.3, 0.3, 0.32))
	var ac_m := _flat(Color(0.6, 0.6, 0.62))
	_body(Vector3(600, 1, 600), _mat(t_road, Color.WHITE, 0.025, 0.5, road_n), Vector3(0, -0.5, 0), false)
	for x in range(-6, 7):
		for z in range(-6, 7):
			var park: bool = (x * 3 + z * 7) % 11 == 0
			var slabmat: Material = slab
			if park:
				slabmat = grass
			_body(Vector3(30, 0.2, 30), slabmat, Vector3(x * 40, 0.1, z * 40), false)
			if x == 0 and z == 0:
				var fb := _body(Vector3(5, 0.8, 5), _flat(Color(0.6, 0.6, 0.62)), Vector3(0, 0.6, 0), false)
				_add(fb, _cyl(1.8, 0.2, _emit(Color(0.2, 0.5, 0.9))), Vector3(0, 0.45, 0))
				continue
			if park:
				for k in 6:
					_tree(Vector3(x * 40 + randf_range(-11.0, 11.0), 0.2, z * 40 + randf_range(-11.0, 11.0)))
				continue
			var kind: int = randi() % 3
			var h: float = 10.0 + randf() * 15.0
			if kind == 1:
				h = 25.0 + randf() * 45.0
			elif kind == 2:
				h = 14.0 + randf() * 22.0
			var g: float = 0.75 + randf() * 0.4
			var wm := _mat(wall_tex[kind], Color(g, g, g), 0.125, 0.0, wall_n)
			wm.emission_enabled = true
			wm.emission_texture = emit_tex[kind]
			wm.emission_energy_multiplier = 0.0
			wall_mats.append(wm)
			var b := _body(Vector3(24, h, 24), wm, Vector3(x * 40, 0.2 + h / 2.0, z * 40), false)
			_add(b, _mi(Vector3(25, 0.6, 25), roof_m), Vector3(0, h / 2.0 + 0.3, 0))
			_add(b, _mi(Vector3(3, 1.5, 3), ac_m), Vector3(randf_range(-6.0, 6.0), h / 2.0 + 1.3, randf_range(-6.0, 6.0)))
	for kx in range(-6, 6, 2):
		for kz in range(-6, 6, 2):
			_lamp(Vector3(40 * kx + 14, 0.2, 40 * kz + 14))
	player_shirt = _flat(Color(0.1, 0.7, 0.8))
	player = _cbody(Vector3(0.7, 1.9, 0.6), Vector3(20, 1.2, 20))
	player_vis = _human(player_shirt, 1.0)
	player_vis.position = Vector3(0, -0.95, 0)
	gun_vis = Node3D.new()
	_add(player_vis, gun_vis, Vector3(0.45, 1.25, -0.3))
	_set_gun()
	player.add_child(player_vis)
	car = _vehicle(Color(0.8, 0.05, 0.05), Vector3(20, 0.7, 28), false)
	parked.append(car)
	for i in 3:
		police.append(_vehicle(Color(0.95, 0.95, 0.97), Vector3(20 + 10 * i, 0.7, -280), true))
		police_hp.append(6)
		police_on.append(false)
	for i in 30:
		var n := _cbody(Vector3(0.7, 1.9, 0.5), _spawn_pos())
		var hv := _human(_flat(Color(randf(), randf(), randf())), 1.0)
		hv.position = Vector3(0, -0.95, 0)
		n.add_child(hv)
		npcs.append(n)
		npc_vis.append(hv)
		npc_dir.append(_rand_dir())
		npc_flee.append(0.0)
		var role: int = 0
		var rl: float = randf()
		if rl < 0.2:
			role = 1
		elif rl < 0.35:
			role = 2
		npc_role.append(role)
		if role > 0:
			var tg := Label3D.new()
			tg.text = "Продавец" if role == 1 else "Информатор"
			tg.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			tg.no_depth_test = true
			tg.pixel_size = 0.008
			tg.font_size = 40
			tg.modulate = Color(0.5, 1.0, 0.6) if role == 1 else Color(0.6, 0.8, 1.0)
			tg.position = Vector3(0, 1.4, 0)
			n.add_child(tg)
	for i in 7:
		var boss: bool = i == 0
		var gs := Vector3(0.7, 1.9, 0.5)
		var scl: float = 1.0
		var shirt := _flat(Color(0.75, 0.05, 0.05))
		if boss:
			gs = Vector3(0.85, 2.3, 0.6)
			scl = 1.2
			shirt = _flat(Color(0.05, 0.05, 0.05))
		var gb := _cbody(gs, Vector3(0, -100, 0))
		var gv := _human(shirt, scl)
		gv.position = Vector3(0, -gs.y / 2.0, 0)
		gv.visible = false
		gb.add_child(gv)
		gang.append(gb)
		gang_vis.append(gv)
		gang_hp.append(3)
		gang_on.append(false)
		gang_cd.append(1.0)
	for i in 14:
		_spawn_traffic()
	marker_mat = _glow(Color(1.0, 0.9, 0.1))
	marker = _cyl(2.0, 60.0, marker_mat)
	add_child(marker)
	for i in shops.size():
		var shm := _cyl(3.0, 10.0, _glow(shop_cols[shop_types[i]]))
		shm.position = Vector3(shops[i].x, 5.0, shops[i].z)
		add_child(shm)
	var spm := _cyl(3.5, 8.0, _glow(Color(0.2, 1.0, 0.3)))
	spm.position = Vector3(spray.x, 4.0, spray.z)
	add_child(spm)
	boom = MeshInstance3D.new()
	var bsm := SphereMesh.new()
	bsm.material = _emit(Color(1.0, 0.5, 0.1))
	boom.mesh = bsm
	boom.visible = false
	add_child(boom)
	headlight = SpotLight3D.new()
	headlight.spot_range = 45.0
	headlight.spot_angle = 38.0
	headlight.light_energy = 0.0
	car.add_child(headlight)
	headlight.position = Vector3(0, 0.1, -2.2)
	_build_extras()
	_make_smoke()
	_make_heli()
	tracer = _mi(Vector3(0.06, 0.06, 1.0), _emit(Color(1.0, 0.9, 0.3)))
	tracer.visible = false
	add_child(tracer)
	cam = Camera3D.new()
	cam.far = 400.0
	add_child(cam)
	cam.current = true
	_build_ui()
	_begin_stage()

# ---------- интерфейс ----------
func _btn(text: String, size: Vector2, fn: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", 24)
	b.pressed.connect(fn)
	return b

func _build_ui() -> void:
	var ui := CanvasLayer.new()
	add_child(ui)
	flash = ColorRect.new()
	flash.color = Color(1, 0, 0, 0)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(flash)
	label = Label.new()
	label.position = Vector2(20, 15)
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(label)
	say_label = Label.new()
	say_label.position = Vector2(30, 560)
	say_label.custom_minimum_size = Vector2(880, 0)
	say_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	say_label.add_theme_font_size_override("font_size", 24)
	say_label.add_theme_constant_override("outline_size", 8)
	say_label.add_theme_color_override("font_outline_color", Color.BLACK)
	ui.add_child(say_label)
	minimap = Minimap.new()
	minimap.main = self
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minimap.anchor_left = 1.0
	minimap.anchor_right = 1.0
	minimap.offset_left = -230
	minimap.offset_right = -20
	minimap.offset_top = 20
	minimap.offset_bottom = 230
	ui.add_child(minimap)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.anchor_left = 1.0
	grid.anchor_right = 1.0
	grid.anchor_top = 1.0
	grid.anchor_bottom = 1.0
	grid.offset_left = -360
	grid.offset_top = -400
	grid.offset_right = -30
	grid.offset_bottom = -30
	ui.add_child(grid)
	grid.add_child(_btn("Машина", Vector2(160, 80), _toggle))
	grid.add_child(_btn("Прыжок", Vector2(160, 80), func(): jump = true))
	var fb := Button.new()
	fb.text = "Огонь"
	fb.custom_minimum_size = Vector2(160, 80)
	fb.add_theme_font_size_override("font_size", 24)
	fb.button_down.connect(func(): fire_held = true)
	fb.button_up.connect(func(): fire_held = false)
	grid.add_child(fb)
	grid.add_child(_btn("Оружие", Vector2(160, 80), _next_weapon))
	var hbb := Button.new()
	hbb.text = "Дрифт"
	hbb.custom_minimum_size = Vector2(160, 80)
	hbb.add_theme_font_size_override("font_size", 24)
	hbb.button_down.connect(func(): hb_held = true)
	hbb.button_up.connect(func(): hb_held = false)
	grid.add_child(hbb)
	grid.add_child(_btn("Меню", Vector2(160, 80), _to_menu))
	grid.add_child(_btn("Говорить", Vector2(160, 80), _talk))
	grid.add_child(_btn("Читы", Vector2(160, 80), _toggle_cheat))
	shop_panel = PanelContainer.new()
	shop_panel.anchor_left = 0.5
	shop_panel.anchor_right = 0.5
	shop_panel.anchor_top = 0.5
	shop_panel.anchor_bottom = 0.5
	shop_panel.offset_left = -230
	shop_panel.offset_right = 230
	shop_panel.offset_top = -285
	shop_panel.offset_bottom = 285
	shop_panel.visible = false
	ui.add_child(shop_panel)
	shop_box = VBoxContainer.new()
	shop_panel.add_child(shop_box)
	_build_cheat(ui)
	_build_menu(ui)

func say(text: String) -> void:
	say_label.text = text
	say_t = 9.0
	say_label.visible = true

func _buy_ammo() -> void:
	var price: int = AMMO_PRICE[weapon]
	if money >= price:
		money -= price
		w_ammo[weapon] += PACK[weapon]
	_open_shop(shop_t)

func _buy_weapon(i: int) -> void:
	var price: int = W_PRICE[i]
	if not w_own[i] and money >= price:
		money -= price
		w_own[i] = true
		w_ammo[i] = PACK[i] * 2
		weapon = i
		_set_gun()
	_open_shop(shop_t)

func _gp(size: Vector3, col: Color, at: Vector3) -> void:
	_add(gun_vis, _mi(size, _flat(col)), at)

func _set_gun() -> void:
	for c in gun_vis.get_children():
		c.queue_free()
	var dk := Color(0.08, 0.08, 0.1)
	if weapon == 0:
		_gp(Vector3(0.1, 0.14, 0.4), dk, Vector3(0, 0, -0.2))
		_gp(Vector3(0.09, 0.22, 0.1), dk, Vector3(0, -0.15, -0.05))
	elif weapon == 1:
		_gp(Vector3(0.1, 0.16, 0.6), Color(0.2, 0.2, 0.25), Vector3(0, 0, -0.3))
		_gp(Vector3(0.07, 0.32, 0.1), dk, Vector3(0, -0.22, -0.25))
		_gp(Vector3(0.12, 0.06, 0.12), Color(1.0, 0.7, 0.2), Vector3(0, 0.1, -0.1))
	elif weapon == 2:
		_gp(Vector3(0.12, 0.14, 0.5), Color(0.35, 0.22, 0.1), Vector3(0, 0, -0.1))
		_gp(Vector3(0.07, 0.07, 0.9), Color(0.6, 0.6, 0.65), Vector3(0, 0.03, -0.75))
	elif weapon == 3:
		_gp(Vector3(0.1, 0.16, 0.9), Color(0.2, 0.32, 0.15), Vector3(0, 0, -0.45))
		_gp(Vector3(0.08, 0.3, 0.1), dk, Vector3(0, -0.22, -0.4))
		_gp(Vector3(0.1, 0.2, 0.3), Color(0.35, 0.22, 0.1), Vector3(0, -0.02, 0.15))
	elif weapon == 4:
		_gp(Vector3(0.06, 0.06, 1.5), dk, Vector3(0, 0, -0.75))
		_gp(Vector3(0.1, 0.14, 0.5), Color(0.15, 0.2, 0.15), Vector3(0, 0, -0.1))
		_gp(Vector3(0.08, 0.08, 0.35), Color(0.4, 0.8, 1.0), Vector3(0, 0.12, -0.4))
	else:
		_gp(Vector3(0.28, 0.28, 1.1), Color(0.9, 0.45, 0.1), Vector3(0, 0.1, -0.5))
		_gp(Vector3(0.18, 0.18, 0.25), Color(0.9, 0.1, 0.1), Vector3(0, 0.1, -1.15))

func _next_weapon() -> void:
	for k in range(1, 7):
		var i: int = (weapon + k) % 6
		if w_own[i]:
			weapon = i
			_set_gun()
			say("%s: %s" % [w_names[i], W_DESC[i]])
			return

func _buy_heal() -> void:
	if money >= 80:
		money -= 80
		hp = 100.0
	_open_shop(shop_t)

func _buy_cloth() -> void:
	if money >= 50:
		money -= 50
		player_shirt.albedo_color = Color(randf(), randf(), randf())

func _close_shop() -> void:
	shop_open = false
	shop_ready = false
	shop_panel.visible = false

# ---------- действия ----------
func _toggle() -> void:
	if in_car:
		in_car = false
		car.set_meta("hp", car_hp)
		car_speed = 0.0
		var fw := Vector3(-sin(car_yaw), 0, -cos(car_yaw))
		player.position = car.position + _right(fw) * 3.0 + Vector3(0, 1, 0)
		player.visible = true
		if not parked.has(car):
			parked.append(car)
		return
	var best: float = 6.0
	var pick: CharacterBody3D = null
	var ti: int = -1
	for c in parked:
		var dd: float = c.position.distance_to(player.position)
		if dd < best:
			best = dd
			pick = c
			ti = -1
	for i in traffic.size():
		var dt: float = traffic[i].position.distance_to(player.position)
		if dt < best:
			best = dt
			pick = traffic[i]
			ti = i
	if pick == null:
		return
	if ti >= 0:
		traffic.remove_at(ti)
		traffic_dir.remove_at(ti)
		traffic_cross.remove_at(ti)
		_spawn_traffic()
		_add_wanted()
		say("Угон! Водитель сбежал, полиция уже в курсе.")
	else:
		parked.erase(pick)
	car = pick
	car_yaw = car.rotation.y
	car_speed = 0.0
	car_vel = Vector3.ZERO
	car_hp = car.get_meta("hp", CAR_HP[int(car.get_meta("kind", 0))])
	in_car = true
	player.position = Vector3(0, -100, 0)
	player.velocity = Vector3.ZERO
	player.visible = false
	headlight.reparent(car, false)
	headlight.position = Vector3(0, 0.1, -2.2)
	smoke.reparent(car, false)
	smoke.position = Vector3(0, -0.3, 1.9)

func _add_wanted() -> void:
	wanted = mini(wanted + 1, 5)
	wanted_t = 15.0

func _hurt(amount: float) -> void:
	if god:
		return
	var a: float = amount
	if in_car:
		a *= 0.5
		car_hp -= amount * 2.0
	if armor > 0.0:
		var ab: float = minf(armor, a * 0.7)
		armor -= ab
		a -= ab
	hp -= a
	flash.color.a = 0.45
	if hp <= 0.0:
		_die()

func _die() -> void:
	hp = 100.0
	money = maxi(money - 200, 0)
	if in_car and not parked.has(car):
		parked.append(car)
	in_car = false
	car_speed = 0.0
	wanted = 0
	player.visible = true
	player.position = Vector3(20, 1.2, 20)
	player.velocity = Vector3.ZERO
	_begin_stage()
	var s: String = cur["say"]
	say("Тебя подстрелили. Очнулся в больнице, -$200.\n" + s)

func _explode() -> void:
	var p: Vector3 = car.position
	boom.position = p + Vector3(0, 1, 0)
	boom.scale = Vector3.ONE
	boom.visible = true
	boom_t = 0.6
	for i in npcs.size():
		if npcs[i].position.distance_to(p) < 8.0:
			npcs[i].position = _spawn_pos()
			_add_wanted()
	if in_car:
		in_car = false
		player.visible = true
		player.position = p + Vector3(0, 2, 0)
		player.velocity = Vector3.ZERO
		_hurt(50.0)
	car.position = Vector3(20, 0.7, 28)
	car.velocity = Vector3.ZERO
	car.rotation = Vector3.ZERO
	car_yaw = 0.0
	car_speed = 0.0
	car_vel = Vector3.ZERO
	drift_score = 0.0
	car_hp = 100.0
	car.set_meta("hp", 100.0)
	if not parked.has(car):
		parked.append(car)

func _shoot() -> void:
	if in_car or w_ammo[weapon] <= 0 or shot_cd > 0.0:
		return
	shot_cd = w_cd[weapon]
	w_ammo[weapon] -= 1
	var rng: float = w_rng[weapon]
	var org: Vector3 = player.position + Vector3(0, 0.6, 0)
	var fwd: Vector3 = -player.global_transform.basis.z
	var best: float = minf(rng, 50.0)
	var tgt: Node3D = null
	for i in npcs.size():
		var tn: Vector3 = npcs[i].position - player.position
		if tn.length() < 25.0:
			npc_flee[i] = 4.0
		if tn.length() < best and fwd.dot(tn.normalized()) > 0.2:
			best = tn.length()
			tgt = npcs[i]
	for i in police.size():
		if police_on[i]:
			var tp: Vector3 = police[i].position - player.position
			if tp.length() < best and fwd.dot(tp.normalized()) > 0.2:
				best = tp.length()
				tgt = police[i]
	for i in gang.size():
		if gang_on[i]:
			var tg: Vector3 = gang[i].position - player.position
			if tg.length() < best and fwd.dot(tg.normalized()) > 0.2:
				best = tg.length()
				tgt = gang[i]
	var dir: Vector3 = fwd
	if tgt != null:
		dir = (tgt.position + Vector3(0, 0.6, 0) - org).normalized()
		player.rotation.y = atan2(-dir.x, -dir.z)
	var q := PhysicsRayQueryParameters3D.create(org, org + dir * rng)
	var ex: Array[RID] = [player.get_rid()]
	q.exclude = ex
	var r: Dictionary = get_world_3d().direct_space_state.intersect_ray(q)
	var end: Vector3 = org + dir * rng
	if r.size() > 0:
		end = r["position"]
		if weapon == 5:
			_blast(end, 8.0, w_dmg[weapon])
		else:
			_on_hit(r["collider"], w_dmg[weapon])
	elif weapon == 5:
		_blast(end, 8.0, w_dmg[weapon])
	var ln: float = org.distance_to(end)
	if ln > 0.5:
		tracer.position = (org + end) / 2.0
		tracer.look_at(end, Vector3.UP)
		tracer.scale = Vector3(W_TH[weapon], W_TH[weapon], ln)
		var tm: StandardMaterial3D = (tracer.mesh as BoxMesh).material as StandardMaterial3D
		tm.albedo_color = W_COL[weapon]
		tm.emission = W_COL[weapon]
		tracer.visible = true
		tracer_t = 0.06

func _on_hit(col: Object, dmg: int) -> void:
	for id in remotes.keys():
		var rr: Dictionary = remotes[id]
		if col == rr["body"] or col == rr["car"]:
			_send_damage(id, dmg)
			return
	for i in npcs.size():
		if col == npcs[i]:
			money += 30
			npcs[i].position = _spawn_pos()
			_add_wanted()
			return
	for i in gang.size():
		if col == gang[i] and gang_on[i]:
			gang_hp[i] -= dmg
			if gang_hp[i] <= 0:
				gang_on[i] = false
				gang[i].position = Vector3(0, -100, 0)
				gang_vis[i].visible = false
				w_ammo[0] += 10
				if i == 0:
					money += 500
				else:
					money += 100
			return
	for i in police.size():
		if col == police[i]:
			police_hp[i] -= dmg
			if police_hp[i] <= 0:
				police_hp[i] = 6
				police_on[i] = false
				police[i].position = Vector3(20 + 10 * i, 0.7, -280)
				money += 150
				_add_wanted()
			return

func _unhandled_input(e) -> void:
	var s: Vector2 = get_viewport().get_visible_rect().size
	if e is InputEventScreenTouch:
		if e.pressed:
			if e.position.x < s.x / 2.0 and tid == -1:
				tid = e.index
				st = e.position
			elif e.position.x >= s.x / 2.0 and look_id == -1:
				look_id = e.index
		else:
			if e.index == tid:
				tid = -1
				joy = Vector2.ZERO
			if e.index == look_id:
				look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == tid:
			joy = ((e.position - st) / 80.0).limit_length(1.0)
		elif e.index == look_id:
			yaw -= e.relative.x * 0.005
			pitch = clampf(pitch + e.relative.y * 0.004, -0.15, 1.1)

# ---------- игровой цикл ----------
func _physics_process(d: float) -> void:
	if dedicated or not started:
		return
	shot_cd -= d
	tracer_t -= d
	anim_t += d * 9.0
	if boom_t > 0.0:
		boom_t -= d
		boom.scale = Vector3.ONE * (1.0 + (0.6 - boom_t) * 9.0)
		if boom_t <= 0.0:
			boom.visible = false
	if tracer_t <= 0.0:
		tracer.visible = false
	if fire_held or Input.is_action_pressed("ui_accept"):
		_shoot()
	hp = minf(hp + d * 1.5, 100.0)
	flash.color.a = maxf(flash.color.a - d * 1.5, 0.0)
	say_t -= d
	if say_t <= 0.0:
		say_label.visible = false
	var j: Vector2 = joy
	if j == Vector2.ZERO:
		j = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var target: Vector3
	var fov_t: float = 70.0
	if in_car:
		_drive(j, d)
		target = car.position
		fov_t = 70.0 + absf(car_speed) * 0.6
	else:
		var dv: Vector3 = Vector3(j.x, 0, j.y).rotated(Vector3.UP, yaw)
		player.velocity.x = dv.x * run_k
		player.velocity.z = dv.z * run_k
		player.velocity.y -= grav * d
		if jump and player.is_on_floor():
			player.velocity.y = jump_v
		jump = false
		player.move_and_slide()
		if dv.length() > 0.1:
			player.rotation.y = lerp_angle(player.rotation.y, atan2(-dv.x, -dv.z), 10.0 * d)
		_anim_human(player_vis, anim_t, clampf(Vector2(player.velocity.x, player.velocity.z).length() / 7.0, 0.0, 1.0) * 0.8)
		target = player.position
	focus = target
	_update_remotes(d)
	_update_coins(d)
	_net_tick(d)
	_update_npcs(d)
	_update_traffic(d)
	_update_police(d, target)
	_update_gang(d, target)
	_update_heli(d, target)
	_update_mission(d, target)
	_update_shop()
	_update_spray(target)
	_update_day(d)
	_update_hud()
	minimap.queue_redraw()
	cam.fov = lerpf(cam.fov, fov_t, 3.0 * d)
	var off := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * 9.0
	cam.position = target + Vector3(0, 1.5, 0) + off
	cam.look_at(target + Vector3(0, 1.5, 0))

func _update_npcs(d: float) -> void:
	for i in npcs.size():
		var n: CharacterBody3D = npcs[i]
		var nd: Vector3 = npc_dir[i]
		var sp: float = 2.0
		var dist: float = n.position.distance_to(focus)
		if in_car and absf(car_speed) > 8.0 and dist < 12.0:
			npc_flee[i] = 2.0
		if npc_flee[i] > 0.0:
			npc_flee[i] -= d
			var away: Vector3 = n.position - focus
			if absf(away.x) > absf(away.z):
				nd = Vector3(signf(away.x), 0, 0)
			else:
				nd = Vector3(0, 0, signf(away.z))
			npc_dir[i] = nd
			sp = 5.5
		n.velocity.x = nd.x * sp
		n.velocity.z = nd.z * sp
		n.velocity.y -= 25.0 * d
		n.move_and_slide()
		n.rotation.y = atan2(-nd.x, -nd.z)
		if dist < 60.0:
			_anim_human(npc_vis[i], anim_t * sp * 0.35, 0.7)
		if n.is_on_wall() or randf() < 0.005:
			npc_dir[i] = _rand_dir()
		var hit: bool = in_car and absf(car_speed) > 6.0 and car.position.distance_to(n.position) < 2.5
		if hit or n.position.y < -5.0:
			n.position = _spawn_pos()
			if hit:
				_add_wanted()

func _update_traffic(d: float) -> void:
	for i in traffic.size():
		var t: CharacterBody3D = traffic[i]
		var td: Vector3 = traffic_dir[i]
		t.velocity.x = td.x * 9.0
		t.velocity.z = td.z * 9.0
		t.velocity.y -= 25.0 * d
		t.move_and_slide()
		t.rotation.y = atan2(-td.x, -td.z)
		if t.is_on_wall():
			var nd: Vector3 = -td
			traffic_dir[i] = nd
			t.position += _right(nd) * 5.0
			traffic_cross[i] = -9999.0
			continue
		var along_z: bool = absf(td.z) > 0.5
		var along: float = t.position.x
		var lat: float = t.position.z
		if along_z:
			along = t.position.z
			lat = t.position.x
		var sc: float = 20.0 + 40.0 * roundf((along - 20.0) / 40.0)
		if absf(along - sc) < 0.4 and absf(traffic_cross[i] - sc) > 1.0:
			traffic_cross[i] = sc
			if randf() < 0.4:
				var lc: float = 20.0 + 40.0 * roundf((lat - 20.0) / 40.0)
				var ctr: Vector3 = Vector3(lc, t.position.y, sc)
				var nd2: Vector3 = Vector3(-td.z, 0, td.x)
				if randf() < 0.5:
					nd2 = -nd2
				if not along_z:
					ctr = Vector3(sc, t.position.y, lc)
				t.position = ctr + _right(nd2) * 2.5
				traffic_dir[i] = nd2
				traffic_cross[i] = -9999.0

func _update_police(d: float, target: Vector3) -> void:
	if wanted > 0:
		wanted_t -= d
		if wanted_t <= 0.0:
			wanted -= 1
			wanted_t = 15.0
	var n_active: int = 0
	if wanted > 0:
		n_active = (wanted + 1) >> 1
	for i in police.size():
		var p: CharacterBody3D = police[i]
		var should: bool = i < n_active
		if should and not police_on[i]:
			police_on[i] = true
			var sx: float = 20.0 + 40.0 * roundf((target.x - 20.0) / 40.0)
			p.position = Vector3(sx, 1.0, clampf(target.z + 60.0 + i * 15.0, -230.0, 230.0))
		elif not should and police_on[i]:
			police_on[i] = false
			p.position = Vector3(20 + 10 * i, 0.7, -280)
			p.velocity = Vector3.ZERO
		var to: Vector3 = target - p.position
		to.y = 0.0
		var dist: float = to.length()
		if police_on[i] and dist > 0.1:
			var dn: Vector3 = to / dist
			var sp: float = 12.0 + wanted * 3.0
			p.velocity.x = dn.x * sp
			p.velocity.z = dn.z * sp
			p.rotation.y = atan2(-dn.x, -dn.z)
		else:
			p.velocity.x = 0.0
			p.velocity.z = 0.0
		p.velocity.y -= 25.0 * d
		p.move_and_slide()
		if police_on[i] and dist < 3.5:
			wanted = 0
			if in_car and not parked.has(car):
				parked.append(car)
			in_car = false
			car_speed = 0.0
			player.visible = true
			player.position = Vector3(20, 1.2, 20)
			money = maxi(money - 100, 0)
			stage_fail = true
			return

func _update_gang(d: float, target: Vector3) -> void:
	for i in gang.size():
		if not gang_on[i]:
			continue
		var g: CharacterBody3D = gang[i]
		var to: Vector3 = target - g.position
		to.y = 0.0
		var dist: float = to.length()
		var sp: float = 0.0
		if dist > 8.0 and dist < 70.0:
			sp = 4.5
		if sp > 0.0:
			var dn: Vector3 = to / dist
			g.velocity.x = dn.x * sp
			g.velocity.z = dn.z * sp
		else:
			g.velocity.x = 0.0
			g.velocity.z = 0.0
		if dist > 0.1:
			g.rotation.y = atan2(-to.x, -to.z)
		g.velocity.y -= 25.0 * d
		g.move_and_slide()
		if dist < 60.0:
			_anim_human(gang_vis[i], anim_t, 0.6 if sp > 0.0 else 0.0)
		gang_cd[i] -= d
		if dist < 22.0 and gang_cd[i] <= 0.0:
			gang_cd[i] = 1.3
			if randf() < 0.55:
				if i == 0:
					_hurt(10.0)
				else:
					_hurt(6.0)

# ---------- сюжет и задания ----------
func _set_marker(c: Color) -> void:
	marker_mat.albedo_color = Color(c.r, c.g, c.b, 0.35)
	marker_mat.emission = c

func _spawn_gang(center: Vector3, n: int, boss: bool) -> void:
	for i in n + 1:
		if i == 0 and not boss:
			continue
		var dd: Vector3 = DIRS[i % 4]
		var off: float = 7.0 + 4.0 * float(i >> 2)
		gang[i].position = center + dd * off + Vector3(0, 1.2, 0)
		gang[i].velocity = Vector3.ZERO
		if i == 0:
			gang_hp[i] = 10
		else:
			gang_hp[i] = 3
		gang_on[i] = true
		gang_cd[i] = 2.0
		gang_vis[i].visible = true

func _begin_stage() -> void:
	for i in gang.size():
		gang_on[i] = false
		gang[i].position = Vector3(0, -100, 0)
		gang[i].velocity = Vector3.ZERO
		gang_vis[i].visible = false
	stage_t = 0.0
	if ms < story.size():
		cur = story[ms]
	else:
		cur = {"t": "goto", "pos": _rand_corner(), "text": "Подработка: доставка посылки", "reward": 250, "car": false, "n": 0, "say": ""}
	var kind: String = cur["t"]
	var dp: Vector3 = cur["pos"]
	marker.position = Vector3(dp.x, 30.0, dp.z)
	m_target = dp
	m_active = kind != "escape"
	marker.visible = m_active
	if kind == "kill":
		_set_marker(Color(1.0, 0.2, 0.2))
		_spawn_gang(dp, cur["n"], false)
	elif kind == "boss":
		_set_marker(Color(1.0, 0.2, 0.2))
		_spawn_gang(dp, cur["n"], true)
	elif kind == "escape":
		wanted = 3
		wanted_t = 15.0
	elif kind == "race":
		_set_marker(Color(0.2, 0.8, 1.0))
		rc_i = 0
		rc_time = cur["time"]
		var pts: Array = cur["pts"]
		var p0: Vector3 = pts[0]
		m_target = p0
		marker.position = Vector3(p0.x, 30.0, p0.z)
	else:
		_set_marker(Color(1.0, 0.9, 0.1))
	var s: String = cur["say"]
	if s != "" or pre != "":
		say(pre + s)
	pre = ""

func _complete() -> void:
	var r: int = cur["reward"]
	money += r
	pre = "+$%d\n" % r
	ms += 1
	_begin_stage()
	if ms == story.size():
		say("КОНЕЦ ИСТОРИИ. Город Порт-Нова теперь твой, Артём! +$%d\nДальше свободная игра: доставки, перестрелки, погони." % r)

func _update_mission(d: float, target: Vector3) -> void:
	var kind: String = cur["t"]
	if stage_fail:
		stage_fail = false
		if kind == "escape":
			say("Тебя задержали. Задание провалено, пробуй снова.")
			_begin_stage()
			return
	stage_t += d
	var dp: Vector3 = cur["pos"]
	var dm: float = Vector2(target.x - dp.x, target.z - dp.z).length()
	var txt: String = cur["text"]
	if kind == "goto":
		m_text = "%s (%d м)" % [txt, int(dm)]
		var need_car: bool = cur["car"]
		if dm < 5.0:
			if in_car or not need_car:
				_complete()
			else:
				m_text += " — нужна машина!"
	elif kind == "kill" or kind == "boss":
		var alive: int = 0
		for i in gang.size():
			if gang_on[i]:
				alive += 1
		m_text = "%s: осталось %d" % [txt, alive]
		if alive == 0 and stage_t > 1.0:
			_complete()
	elif kind == "escape":
		m_text = txt
		if wanted == 0 and stage_t > 3.0:
			_complete()
	elif kind == "race":
		var pts: Array = cur["pts"]
		rc_time -= d
		var tp: Vector3 = pts[rc_i]
		var dd: float = Vector2(target.x - tp.x, target.z - tp.z).length()
		m_text = "%s: точка %d/%d, %d с" % [txt, rc_i + 1, pts.size(), int(rc_time)]
		if not in_car:
			m_text += " (нужна машина!)"
		if dd < 7.0 and in_car:
			rc_i += 1
			if rc_i >= pts.size():
				_complete()
				return
			tp = pts[rc_i]
			m_target = tp
			marker.position = Vector3(tp.x, 30.0, tp.z)
		elif rc_time <= 0.0:
			say("Время вышло. Гонка проиграна, пробуй снова.")
			_begin_stage()

func _update_shop() -> void:
	var near: int = -1
	if not in_car:
		for i in shops.size():
			if Vector2(player.position.x - shops[i].x, player.position.z - shops[i].z).length() < 4.0:
				near = i
	if near >= 0 and shop_ready and not shop_open:
		shop_open = true
		shop_i = near
		shop_t = shop_types[near]
		_open_shop(shop_t)
		shop_panel.visible = true
	if near < 0:
		shop_ready = true

func _update_day(d: float) -> void:
	day_t = fposmod(day_t + d / 180.0, 1.0)
	var k: float = clampf(-cos(day_t * TAU) * 1.4 + 0.45, 0.05, 1.0)
	sun.light_energy = k
	sun.rotation_degrees = Vector3(-35.0 - 40.0 * k, 30.0, 0.0)
	var hor: Color = Color(0.05, 0.05, 0.12).lerp(Color(0.72, 0.82, 0.95), k)
	sky_mat.sky_top_color = Color(0.02, 0.03, 0.1).lerp(Color(0.25, 0.5, 0.9), k)
	sky_mat.sky_horizon_color = hor
	sky_mat.ground_horizon_color = hor
	sky_mat.ground_bottom_color = hor.darkened(0.5)
	env.fog_light_color = hor
	env.ambient_light_energy = 0.3 + 0.7 * k
	var night: float = 1.0 - k
	for m in wall_mats:
		m.emission_energy_multiplier = night * 2.0
	mat_bulb.emission_energy_multiplier = night * 4.0
	headlight.light_energy = night * 6.0

func _update_hud() -> void:
	var hh: int = int(day_t * 24.0)
	var mm: int = int(fposmod(day_t * 1440.0, 60.0))
	var chap: String = "Свободная игра"
	if ms < story.size():
		chap = "Сюжет %d/%d" % [ms + 1, story.size()]
	var extra: String = ""
	if in_car:
		extra += "   Авто: %d%%" % int(car_hp)
	if armor > 0.0:
		extra += "   Броня: %d" % int(armor)
	if drift_score > 20.0:
		extra += "   ДРИФТ %d" % int(drift_score)
	if online:
		extra += "   Онлайн: %d" % (remotes.size() + 1)
	label.text = "♥ %d   $%d   %s: %d   %02d:%02d%s\nРозыск: %s\n%s: %s" % [int(hp), money, w_names[weapon], w_ammo[weapon], hh, mm, extra, "★".repeat(wanted), chap, m_text]

func _spawn_traffic() -> void:
	var c: float = 20.0 + 40.0 * randi_range(-6, 5)
	var o: float = randf_range(-200.0, 200.0)
	var dv: Vector3
	var pos: Vector3
	if randf() < 0.5:
		dv = Vector3(0, 0, 1) if randf() < 0.5 else Vector3(0, 0, -1)
		pos = Vector3(c, 0.7, o)
	else:
		dv = Vector3(1, 0, 0) if randf() < 0.5 else Vector3(-1, 0, 0)
		pos = Vector3(o, 0.7, c)
	pos += _right(dv) * 2.5
	traffic.append(_vehicle(carcols[randi() % 6], pos, false))
	traffic_dir.append(dv)
	traffic_cross.append(-9999.0)

func _update_spray(target: Vector3) -> void:
	var near: bool = in_car and Vector2(target.x - spray.x, target.z - spray.z).length() < 5.0
	if near and spray_ready:
		spray_ready = false
		if money >= 100:
			money -= 100
			wanted = 0
			car_hp = 100.0
			(car.get_meta("body_mat") as StandardMaterial3D).albedo_color = Color(randf(), randf(), randf())
			say("Мастерская: машина починена и перекрашена, розыск сброшен. -$100")
		else:
			say("Мастерская: нужно $100.")
	if not near:
		spray_ready = true

func _make_heli() -> void:
	heli = Node3D.new()
	var bm := _flat(Color(0.1, 0.12, 0.2))
	heli.add_child(_mi(Vector3(2.0, 1.6, 4.5), bm))
	_add(heli, _mi(Vector3(0.5, 0.5, 4.0), bm), Vector3(0, 0.3, 4.0))
	_add(heli, _mi(Vector3(1.8, 0.8, 1.2), _flat(Color(0.2, 0.35, 0.5))), Vector3(0, 0.2, -1.8))
	heli_rotor = Node3D.new()
	heli_rotor.position = Vector3(0, 1.2, 0)
	heli_rotor.add_child(_mi(Vector3(9.0, 0.08, 0.4), _flat(Color(0.05, 0.05, 0.05))))
	heli_rotor.add_child(_mi(Vector3(0.4, 0.08, 9.0), _flat(Color(0.05, 0.05, 0.05))))
	heli.add_child(heli_rotor)
	heli.position = Vector3(0, -100, 0)
	heli.visible = false
	add_child(heli)

func _update_heli(d: float, target: Vector3) -> void:
	if wanted >= 4:
		if not heli.visible:
			heli.visible = true
			heli.position = target + Vector3(80, 25, 0)
		var goal: Vector3 = target + Vector3(0, 22, 0)
		var to: Vector3 = goal - heli.position
		heli.position += to.normalized() * minf(to.length(), 16.0 * d)
		var hd: float = Vector2(heli.position.x - target.x, heli.position.z - target.z).length()
		if hd > 1.0:
			heli.look_at(Vector3(target.x, heli.position.y, target.z), Vector3.UP)
		heli_rotor.rotation.y += d * 30.0
		heli_cd -= d
		if heli_cd <= 0.0 and hd < 40.0:
			heli_cd = 1.4
			if randf() < 0.6:
				_hurt(5.0)
	else:
		heli.visible = false

func _drive(j: Vector2, d: float) -> void:
	var kind: int = car.get_meta("kind", 0)
	var eng: float = 1.0 + 0.1 * float(car.get_meta("eng", 0))
	var top: float = CAR_TOP[kind] * eng
	var acc: float = CAR_ACC[kind] * eng
	var grip: float = CAR_GRIP[kind]
	var hb: bool = hb_held or Input.is_key_pressed(KEY_SHIFT)
	var fw := Vector3(-sin(car_yaw), 0, -cos(car_yaw))
	var vf: float = car_vel.dot(fw)
	var sf: float = clampf(vf / 7.0, -1.0, 1.0)
	var rate: float = 2.0 * (1.0 - 0.45 * clampf(absf(vf) / top, 0.0, 1.0))
	if hb:
		rate *= 1.8
		sf = signf(vf) * maxf(absf(sf), 0.6)
	car_yaw -= j.x * rate * sf * d
	fw = Vector3(-sin(car_yaw), 0, -cos(car_yaw))
	var rt: Vector3 = _right(fw)
	vf = car_vel.dot(fw)
	var vl: float = car_vel.dot(rt)
	var thr: float = -j.y
	if thr > 0.05:
		vf += acc * 2.0 * thr * d * maxf(1.0 - vf / top, 0.0)
	elif thr < -0.05:
		if vf > 0.5:
			vf = maxf(vf - 30.0 * d, 0.0)
		else:
			vf = maxf(vf + acc * thr * d, -8.0)
	else:
		vf -= vf * 0.35 * d
	var g: float = grip * (1.0 - 0.4 * clampf(absf(vf) / top, 0.0, 1.0))
	if hb:
		vf -= vf * 0.8 * d
		g = 0.5
	vl -= vl * minf(g * d, 1.0)
	car_vel = fw * vf + rt * vl
	car.rotation.y = car_yaw
	car.velocity.x = car_vel.x
	car.velocity.z = car_vel.z
	car.velocity.y -= 25.0 * d
	car.move_and_slide()
	car_vel = Vector3(car.velocity.x, 0, car.velocity.z)
	car_speed = car_vel.dot(fw)
	if car.is_on_wall() and absf(car_speed) > 8.0:
		car_hp -= absf(car_speed) * 1.2
		car_vel *= 0.4
	if car_hp <= 0.0:
		_explode()
		return
	var slip: float = absf(car_vel.dot(rt))
	if slip > 3.5 and absf(car_speed) > 5.0:
		drift_score += d * slip * 12.0
		drift_gap = 0.0
		smoke.emitting = true
	else:
		smoke.emitting = false
		drift_gap += d
		if drift_score > 0.0 and drift_gap > 1.0:
			var pay: int = int(drift_score * 0.2)
			if pay > 0:
				money += pay
				say("Дрифт! +$%d" % pay)
			drift_score = 0.0
	yaw = lerp_angle(yaw, car_yaw, 2.0 * d)

func _make_smoke() -> void:
	smoke = CPUParticles3D.new()
	smoke.amount = 40
	smoke.lifetime = 0.9
	smoke.emitting = false
	smoke.direction = Vector3(0, 1, 0)
	smoke.spread = 40.0
	smoke.initial_velocity_min = 1.0
	smoke.initial_velocity_max = 2.5
	smoke.gravity = Vector3(0, 0.5, 0)
	var sm := SphereMesh.new()
	sm.radius = 0.35
	sm.height = 0.7
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(0.8, 0.8, 0.8, 0.45)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.material = mt
	smoke.mesh = sm
	car.add_child(smoke)
	smoke.position = Vector3(0, -0.3, 1.9)

func _blast(pos: Vector3, radius: float, dmg: int) -> void:
	boom.position = pos
	boom.scale = Vector3.ONE
	boom.visible = true
	boom_t = 0.6
	for i in npcs.size():
		if npcs[i].position.distance_to(pos) < radius:
			_on_hit(npcs[i], dmg)
	for i in gang.size():
		if gang_on[i] and gang[i].position.distance_to(pos) < radius:
			_on_hit(gang[i], dmg)
	for i in police.size():
		if police_on[i] and police[i].position.distance_to(pos) < radius:
			_on_hit(police[i], dmg)
	for id in remotes.keys():
		var rr: Dictionary = remotes[id]
		var b: CharacterBody3D = rr["body"]
		if b.position.distance_to(pos) < radius:
			_on_hit(b, dmg)
	if player.position.distance_to(pos) < 5.0:
		_hurt(25.0)

# ---------- магазины ----------
func _open_shop(t: int) -> void:
	for c in shop_box.get_children():
		c.queue_free()
	var titles: Array[String] = ["Оружейный магазин", "Магазин одежды", "Автосалон", "Закусочная и аптека", "Тюнинг-мастерская", "Казино"]
	var tl := Label.new()
	tl.text = "%s   $%d" % [titles[t], money]
	tl.add_theme_font_size_override("font_size", 28)
	shop_box.add_child(tl)
	if t == 0:
		shop_box.add_child(_btn("Патроны: %s — $%d" % [w_names[weapon], AMMO_PRICE[weapon]], Vector2(0, 50), _buy_ammo))
		for i in range(1, 6):
			var lab: String = "%s — $%d (%s)" % [w_names[i], W_PRICE[i], W_DESC[i]]
			if w_own[i]:
				lab = "%s (куплено)" % w_names[i]
			shop_box.add_child(_btn(lab, Vector2(0, 50), func(): _buy_weapon(i)))
		shop_box.add_child(_btn("Аптечка — $80", Vector2(0, 50), _buy_heal))
	elif t == 1:
		for i in SHIRT_NAMES.size():
			shop_box.add_child(_btn("%s одежда — $50" % SHIRT_NAMES[i], Vector2(0, 50), func(): _buy_shirt(i)))
	elif t == 2:
		for i in range(1, 4):
			shop_box.add_child(_btn("%s — $%d" % [CAR_NAMES[i], CAR_PRICE[i]], Vector2(0, 50), func(): _buy_car(i)))
		shop_box.add_child(_btn("Починить последнюю машину — $150", Vector2(0, 50), _repair_car))
	elif t == 3:
		shop_box.add_child(_btn("Бургер +30 HP — $15", Vector2(0, 50), func(): _buy_food(30.0, 15)))
		shop_box.add_child(_btn("Большой обед +100 HP — $60", Vector2(0, 50), func(): _buy_food(100.0, 60)))
		shop_box.add_child(_btn("Бронежилет +50 — $150", Vector2(0, 50), _buy_armor))
	elif t == 4:
		var le: int = car.get_meta("eng", 0)
		var la: int = car.get_meta("arm", 0)
		shop_box.add_child(_btn("Двигатель +10%% скорости — $400 (%d/3)" % le, Vector2(0, 50), func(): _tune(0)))
		shop_box.add_child(_btn("Броня кузова +50 — $300 (%d/3)" % la, Vector2(0, 50), func(): _tune(1)))
	else:
		shop_box.add_child(_btn("Ставка $100", Vector2(0, 50), func(): _bet(100)))
		shop_box.add_child(_btn("Ставка $500", Vector2(0, 50), func(): _bet(500)))
		shop_box.add_child(_btn("Ставка $2000", Vector2(0, 50), func(): _bet(2000)))
	shop_box.add_child(_btn("Закрыть", Vector2(0, 50), _close_shop))

func _buy_shirt(i: int) -> void:
	if money >= 50:
		money -= 50
		player_shirt.albedo_color = SHIRT_COLS[i]
	_open_shop(shop_t)

func _buy_car(k: int) -> void:
	var price: int = CAR_PRICE[k]
	if money < price:
		say("Не хватает денег.")
		return
	money -= price
	var v := _vehicle(CAR_COL[k], shops[shop_i] + Vector3(8, 0.7, 0), false)
	v.set_meta("kind", k)
	v.set_meta("hp", CAR_HP[k])
	parked.append(v)
	say("%s куплен и стоит рядом с салоном." % CAR_NAMES[k])
	_open_shop(shop_t)

func _repair_car() -> void:
	if money >= 150:
		money -= 150
		var h: float = CAR_HP[int(car.get_meta("kind", 0))]
		car.set_meta("hp", h)
		if in_car:
			car_hp = h
	_open_shop(shop_t)

# ---------- меню ----------
func _build_menu(ui: CanvasLayer) -> void:
	menu = ColorRect.new()
	menu.color = Color(0.03, 0.04, 0.08, 0.94)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(menu)
	var box := VBoxContainer.new()
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -260
	box.offset_right = 260
	box.offset_top = -300
	box.offset_bottom = 300
	menu.add_child(box)
	var tl := Label.new()
	tl.text = "ПОРТ-НОВА"
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tl.add_theme_font_size_override("font_size", 56)
	box.add_child(tl)
	name_edit = LineEdit.new()
	name_edit.text = my_name
	name_edit.placeholder_text = "Твоё имя"
	name_edit.add_theme_font_size_override("font_size", 26)
	box.add_child(name_edit)
	ip_edit = LineEdit.new()
	ip_edit.text = "127.0.0.1"
	ip_edit.placeholder_text = "IP сервера"
	ip_edit.add_theme_font_size_override("font_size", 26)
	box.add_child(ip_edit)
	box.add_child(_btn("Играть / Продолжить (одиночная)", Vector2(0, 62), _start_single))
	box.add_child(_btn("Онлайн: создать сервер (я хост)", Vector2(0, 62), _host))
	box.add_child(_btn("Онлайн: подключиться по IP", Vector2(0, 62), _join))
	box.add_child(_btn("Выход", Vector2(0, 62), func(): get_tree().quit()))
	menu_status = Label.new()
	menu_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	menu_status.add_theme_font_size_override("font_size", 22)
	box.add_child(menu_status)

func _menu_msg(t: String) -> void:
	if menu_status != null:
		menu_status.text = t

func _start_game() -> void:
	var nm: String = name_edit.text.strip_edges()
	if nm != "":
		my_name = nm
	started = true
	menu.visible = false

func _start_single() -> void:
	if online:
		_leave_net()
	_start_game()

func _to_menu() -> void:
	started = false
	menu.visible = true

func _leave_net() -> void:
	multiplayer.multiplayer_peer = null
	for id in remotes.keys():
		_remove_remote(id)
	online = false

# ---------- сеть ----------
func _host() -> void:
	var peer := ENetMultiplayerPeer.new()
	var err: int = peer.create_server(PORT, 16)
	if err != OK:
		_menu_msg("Не удалось создать сервер (порт %d занят?)" % PORT)
		return
	multiplayer.multiplayer_peer = peer
	if not multiplayer.peer_disconnected.is_connected(_on_peer_left):
		multiplayer.peer_disconnected.connect(_on_peer_left)
	online = true
	if not dedicated:
		_start_game()
		say("Сервер запущен на порту %d (UDP). Друзья подключаются по твоему IP." % PORT)

func _join() -> void:
	if online:
		_leave_net()
	var peer := ENetMultiplayerPeer.new()
	var ip: String = ip_edit.text.strip_edges()
	var err: int = peer.create_client(ip, PORT)
	if err != OK:
		_menu_msg("Не удалось подключиться к %s" % ip)
		return
	multiplayer.multiplayer_peer = peer
	if not multiplayer.server_disconnected.is_connected(_on_server_lost):
		multiplayer.server_disconnected.connect(_on_server_lost)
	if not multiplayer.connection_failed.is_connected(_on_server_lost):
		multiplayer.connection_failed.connect(_on_server_lost)
	online = true
	_start_game()
	say("Подключаюсь к %s ..." % ip)

func _on_server_lost() -> void:
	say("Связь с сервером потеряна.")
	_leave_net()

func _on_peer_left(id: int) -> void:
	_remove_remote(id)
	if multiplayer.is_server():
		_s2c_left.rpc(id)

func _net_tick(d: float) -> void:
	if not online:
		return
	net_t -= d
	if net_t > 0.0:
		return
	net_t = 0.05
	if multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var pp: Vector3 = player.position
	if in_car:
		pp = car.position
	if multiplayer.is_server():
		_s2c_state.rpc(1, pp, player.rotation.y, in_car, car.position, car_yaw, my_name)
	else:
		_c2s_state.rpc_id(1, pp, player.rotation.y, in_car, car.position, car_yaw, my_name)

@rpc("any_peer", "unreliable_ordered")
func _c2s_state(pos: Vector3, yw: float, incar: bool, cpos: Vector3, cyw: float, nm: String) -> void:
	if not multiplayer.is_server():
		return
	var id: int = multiplayer.get_remote_sender_id()
	if not dedicated:
		_apply_remote(id, pos, yw, incar, cpos, cyw, nm)
	_s2c_state.rpc(id, pos, yw, incar, cpos, cyw, nm)

@rpc("authority", "unreliable_ordered")
func _s2c_state(id: int, pos: Vector3, yw: float, incar: bool, cpos: Vector3, cyw: float, nm: String) -> void:
	if id != multiplayer.get_unique_id():
		_apply_remote(id, pos, yw, incar, cpos, cyw, nm)

@rpc("any_peer", "reliable")
func _c2s_damage(target: int, dmg: int) -> void:
	if not multiplayer.is_server():
		return
	if target == 1:
		_hurt(float(dmg) * 8.0)
	else:
		_s2c_damage.rpc_id(target, dmg)

@rpc("authority", "reliable")
func _s2c_damage(dmg: int) -> void:
	_hurt(float(dmg) * 8.0)

@rpc("authority", "reliable")
func _s2c_left(id: int) -> void:
	_remove_remote(id)

func _send_damage(id: int, dmg: int) -> void:
	if multiplayer.is_server():
		if id == 1:
			_hurt(float(dmg) * 8.0)
		else:
			_s2c_damage.rpc_id(id, dmg)
	else:
		_c2s_damage.rpc_id(1, id, dmg)

func _make_remote(nm: String) -> Dictionary:
	var b := _cbody(Vector3(0.7, 1.9, 0.5), Vector3(0, 1.2, 0))
	var hv := _human(_flat(Color(randf(), randf(), randf())), 1.0)
	hv.position = Vector3(0, -0.95, 0)
	b.add_child(hv)
	var cv := _vehicle(Color(randf(), randf(), randf()), Vector3(0, -100, 0), false)
	var lb := Label3D.new()
	lb.text = nm
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.no_depth_test = true
	lb.pixel_size = 0.01
	lb.font_size = 48
	lb.modulate = Color(1.0, 1.0, 0.6)
	add_child(lb)
	return {"body": b, "car": cv, "label": lb, "pos": Vector3(0, 1.2, 0), "yaw": 0.0, "incar": false, "cpos": Vector3(0, 0.7, 0), "cyaw": 0.0}

func _apply_remote(id: int, pos: Vector3, yw: float, incar: bool, cpos: Vector3, cyw: float, nm: String) -> void:
	if not remotes.has(id):
		remotes[id] = _make_remote(nm)
	var r: Dictionary = remotes[id]
	r["pos"] = pos
	r["yaw"] = yw
	r["incar"] = incar
	r["cpos"] = cpos
	r["cyaw"] = cyw
	(r["label"] as Label3D).text = nm

func _update_remotes(_d: float) -> void:
	for id in remotes.keys():
		var r: Dictionary = remotes[id]
		var b: CharacterBody3D = r["body"]
		var cv: CharacterBody3D = r["car"]
		var lb: Label3D = r["label"]
		var pos: Vector3 = r["pos"]
		var cp: Vector3 = r["cpos"]
		if r["incar"]:
			b.position = Vector3(cp.x, -100, cp.z)
			if cv.position.y < -50.0:
				cv.position = cp
			cv.position = cv.position.lerp(cp, 0.4)
			cv.rotation.y = lerp_angle(cv.rotation.y, r["cyaw"], 0.4)
			lb.position = cp + Vector3(0, 3.0, 0)
		else:
			cv.position = Vector3(0, -100, 0)
			if b.position.y < -50.0:
				b.position = pos
			b.position = b.position.lerp(pos, 0.4)
			b.rotation.y = lerp_angle(b.rotation.y, r["yaw"], 0.4)
			lb.position = pos + Vector3(0, 1.6, 0)

func _remove_remote(id: int) -> void:
	if remotes.has(id):
		var r: Dictionary = remotes[id]
		(r["body"] as Node).queue_free()
		(r["car"] as Node).queue_free()
		(r["label"] as Node).queue_free()
		remotes.erase(id)

func _buy_food(h: float, price: int) -> void:
	if money >= price:
		money -= price
		hp = minf(hp + h, 100.0)
	_open_shop(shop_t)

func _buy_armor() -> void:
	if money >= 150:
		money -= 150
		armor = minf(armor + 50.0, 100.0)
	_open_shop(shop_t)

func _tune(kind: int) -> void:
	var key: String = "eng"
	var price: int = 400
	if kind == 1:
		key = "arm"
		price = 300
	var lv: int = car.get_meta(key, 0)
	if lv >= 3:
		say("Максимальный уровень.")
	elif money >= price:
		money -= price
		car.set_meta(key, lv + 1)
		if kind == 1:
			car.set_meta("hp", float(car.get_meta("hp", 100.0)) + 50.0)
			if in_car:
				car_hp += 50.0
		say("Тюнинг установлен на последнюю машину.")
	_open_shop(shop_t)

func _bet(a: int) -> void:
	if money < a:
		say("Не хватает денег на ставку.")
	else:
		money -= a
		if randf() < 0.45:
			money += a * 2
			say("Выигрыш! +$%d" % a)
		else:
			say("Проигрыш: -$%d" % a)
	_open_shop(shop_t)

func _talk() -> void:
	if in_car:
		return
	var best: float = 4.0
	var idx: int = -1
	for i in npcs.size():
		var dd: float = npcs[i].position.distance_to(player.position)
		if dd < best:
			best = dd
			idx = i
	if idx < 0:
		say("Рядом никого. Подойди к прохожему на 4 метра.")
		return
	npc_dir[idx] = Vector3.ZERO
	var role: int = npc_role[idx]
	if role == 1:
		if money >= 15:
			money -= 15
			hp = minf(hp + 30.0, 100.0)
			say("Продавец: Держи горячий бургер! +30 HP, -$15")
		else:
			say("Продавец: Без денег еду не даю.")
	elif role == 2:
		var c: Vector3 = npcs[idx].position
		for k in 6:
			var dv: Vector3 = DIRS[randi() % 4]
			coins[k].position = Vector3(c.x, 1.0, c.z) + dv * randf_range(3.0, 10.0)
		say("Информатор: Рядом припрятаны монеты, ищи золотые кружки!")
	else:
		var line: String = TALK[randi() % TALK.size()]
		if randf() < 0.3:
			money += 10
			line += "  (+$10 на кофе)"
		say("Прохожий: " + line)

func _update_coins(d: float) -> void:
	for c in coins:
		c.rotation.y += d * 3.0
		if absf(c.position.x - focus.x) < 2.5 and absf(c.position.z - focus.z) < 2.5:
			money += 50
			c.position = _spawn_pos()

func _spawn_car(k: int, hpv: float) -> void:
	var v := _vehicle(CAR_COL[k], Vector3(focus.x + 5.0, 0.7, focus.z), false)
	v.set_meta("kind", k)
	v.set_meta("hp", hpv)
	parked.append(v)

func _build_cheat(ui: CanvasLayer) -> void:
	cheat_panel = PanelContainer.new()
	cheat_panel.anchor_left = 0.5
	cheat_panel.anchor_right = 0.5
	cheat_panel.anchor_top = 0.5
	cheat_panel.anchor_bottom = 0.5
	cheat_panel.offset_left = -300
	cheat_panel.offset_right = 300
	cheat_panel.offset_top = -190
	cheat_panel.offset_bottom = 190
	cheat_panel.visible = false
	ui.add_child(cheat_panel)
	var v := VBoxContainer.new()
	cheat_panel.add_child(v)
	var l := Label.new()
	l.text = "Читы: MONEY, ARMS, HEAL, NOCOPS, STARS, CAR, TANK, MOON, SPEED, GOD, DAY, NIGHT, NORMAL"
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(560, 0)
	l.add_theme_font_size_override("font_size", 22)
	v.add_child(l)
	cheat_edit = LineEdit.new()
	cheat_edit.placeholder_text = "Введи код"
	cheat_edit.add_theme_font_size_override("font_size", 28)
	v.add_child(cheat_edit)
	v.add_child(_btn("Ввести", Vector2(0, 60), func(): _run_cheat(cheat_edit.text)))
	v.add_child(_btn("Закрыть", Vector2(0, 60), _toggle_cheat))

func _toggle_cheat() -> void:
	cheat_panel.visible = not cheat_panel.visible
	cheat_edit.text = ""

func _run_cheat(raw: String) -> void:
	var c: String = raw.strip_edges().to_upper()
	if c == "MONEY" or c == "ДЕНЬГИ":
		money += 50000
		say("Чит: +$50000")
	elif c == "ARMS" or c == "ОРУЖИЕ":
		for i in 6:
			w_own[i] = true
			w_ammo[i] = 200 if i < 4 else 50
		say("Чит: всё оружие и патроны.")
	elif c == "HEAL":
		hp = 100.0
		armor = 100.0
		say("Чит: здоровье и броня полные.")
	elif c == "NOCOPS":
		wanted = 0
		say("Чит: розыск сброшен.")
	elif c == "STARS":
		wanted = 5
		wanted_t = 30.0
		say("Чит: 5 звёзд, удачи!")
	elif c == "CAR":
		_spawn_car(1, CAR_HP[1])
		say("Чит: спорткар рядом.")
	elif c == "TANK":
		_spawn_car(2, 800.0)
		say("Чит: бронированный грузовик рядом.")
	elif c == "MOON":
		jump_v = 18.0
		grav = 9.0
		say("Чит: низкая гравитация.")
	elif c == "SPEED":
		run_k = 14.0
		say("Чит: суперскорость.")
	elif c == "GOD":
		god = not god
		say("Чит: бессмертие " + ("вкл." if god else "выкл."))
	elif c == "DAY":
		day_t = 0.5
	elif c == "NIGHT":
		day_t = 0.0
	elif c == "NORMAL":
		jump_v = 9.0
		grav = 25.0
		run_k = 7.0
		god = false
		say("Чит-эффекты сброшены.")
	else:
		say("Неизвестный код. Список виден в окне читов.")
	cheat_edit.text = ""
	cheat_panel.visible = false

func _build_extras() -> void:
	var wm := _flat(Color(0.1, 0.3, 0.6))
	wm.metallic = 0.3
	wm.roughness = 0.2
	_add(self, _mi(Vector3(3000, 1, 3000), wm), Vector3(0, -1.6, 0))
	for e in [Vector3(0, 25, 302), Vector3(0, 25, -302), Vector3(302, 25, 0), Vector3(-302, 25, 0)]:
		var ev: Vector3 = e
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(604, 50, 4)
		if absf(ev.x) > 1.0:
			bs.size = Vector3(4, 50, 604)
		cs.shape = bs
		sb.add_child(cs)
		sb.position = ev
		add_child(sb)
	var hm := _flat(Color(0.5, 0.45, 0.2))
	for i in 10:
		var along_z: bool = i % 2 == 0
		var cx: float = 20.0 + 40.0 * randi_range(-6, 5)
		var cz: float = 40.0 + 40.0 * randi_range(-5, 4)
		for sg in [-1.0, 1.0]:
			if along_z:
				var hb := _body(Vector3(9, 0.4, 6), hm, Vector3(cx, 0.35, cz + 2.9 * sg), false)
				hb.rotation_degrees = Vector3(12.0 * sg, 0, 0)
			else:
				var hb2 := _body(Vector3(6, 0.4, 9), hm, Vector3(cz + 2.9 * sg, 0.35, cx), false)
				hb2.rotation_degrees = Vector3(0, 0, -12.0 * sg)
	var crate := _flat(Color(0.5, 0.35, 0.15))
	for i in 40:
		var bx: float = 40.0 * randi_range(-6, 6)
		var bz: float = 40.0 * randi_range(-6, 6)
		var side: float = 13.5 if randf() < 0.5 else -13.5
		_body(Vector3(1.0, 1.0, 1.0), crate, Vector3(bx + side, 0.7, bz + randf_range(-11.0, 11.0)), false)
	for i in 12:
		var bx2: float = 40.0 * randi_range(-6, 6)
		var bz2: float = 40.0 * randi_range(-6, 6)
		var base := Vector3(bx2 + 13.5, 0.2, bz2 + 13.5)
		_add(self, _mi(Vector3(0.3, 8.0, 0.3), _flat(Color(0.2, 0.2, 0.22))), base + Vector3(0, 4.0, 0))
		_add(self, _mi(Vector3(6.0, 3.0, 0.3), _emit(Color(randf(), randf(), randf()).lightened(0.3))), base + Vector3(0, 9.0, 0))
	for i in 60:
		var c := Node3D.new()
		var m := _cyl(0.5, 0.12, _emit(Color(1.0, 0.8, 0.1)))
		m.rotation_degrees = Vector3(90, 0, 0)
		c.add_child(m)
		c.position = _spawn_pos()
		add_child(c)
		coins.append(c)
