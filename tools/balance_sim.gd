extends SceneTree
## Pomiar balansu: bot gra nową postacią od 1. poziomu lochu w górę, tak jak gracz - Horda, pasek żaru, boss, skrzynia,
## po śmierci jeszcze raz (doświadczenie zostaje). Wypisuje dla każdego poziomu: ile prób, poziom postaci, czas do
## pełnego paska, czas walki z bossem, ile zdrowia zostało. Kończy na „ścianie” - poziomie nie do przejścia w `proby` prób.
## Profile (ile postać korzysta z systemów gry):
##   naga  - tylko poziom postaci i mistrzostwo broni (umiejętności odblokowane, bez ulepszeń), zero przedmiotów,
##   zar   - jak naga + żar wydawany na ulepszenia umiejętności,
##   lup   - jak zar + zakłada lepsze przedmioty z łupu, talizmany i aury (bez kamieni, kowala i targu).
## Bot gra jak przeciętny gracz (reaguje co 0,2 s): unika ciosów, czerwonych pól, strzał i celów na mapie, krąży z tłumem
## za plecami, bossa trzyma pod bronią, używa umiejętności. Nie zna specjalnych ataków bossów dalszych lochów.
## Użycie (szybko, bez okna):
##   godot --headless --fixed-fps 30 --path . -s res://tools/balance_sim.gd -- profil=naga bron=sword do=30 proby=4 ziarno=1
## Wiersze `ROW;…` to dane do tabeli (tools/balance_table.py).

const HORDE_SCENE := "res://scenes/horde.tscn"
## Co ile sekund bot zmienia decyzję (czas reakcji gracza).
const REACTION := 0.2
## Potwór bliżej niż tyle - bot się odsuwa.
const TOO_CLOSE := 30.0
## Najdłuższa próba (s) - dłuższa liczy się jako porażka („za wolno”).
var cap := 600.0

var profile := "naga"
var weapon_id := "sword"
var last_level := 30
var first_level := 1
var max_attempts := 4
var tag := ""
## Poziom postaci na start (0 - nowa postać); do sprawdzania pojedynczych poziomów.
var start_hero := 0
## Wypisuje każdy cios w postać (do sprawdzania bota).
var debug := false

var _game: Node
var _arena: Node
var _dir := Vector2.ZERO
var _think := 0.0
var _release := 0.0
var _hurt := 0
var _low := 1.0
var _dbg_n := 0
var _dbg_in := 0
var _dbg_danger := 0
var _dbg_still := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() != 2:
			continue
		match kv[0]:
			"profil": profile = kv[1]
			"bron": weapon_id = kv[1]
			"do": last_level = int(kv[1])
			"od": first_level = int(kv[1])
			"proby": max_attempts = int(kv[1])
			"ziarno": seed(int(kv[1]))
			"limit": cap = float(kv[1])
			"postac": start_hero = int(kv[1])
			"tag": tag = kv[1]
			"debug": debug = kv[1] == "1"
	if tag == "":
		tag = "%s_%s" % [profile, weapon_id]
	_game = root.get_node("Game")
	var path := "user://test_sim_%s.json" % tag
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	_game.save_path = path
	_run.call_deferred()


func _run() -> void:
	_game.start_weapon = weapon_id
	_game.reset_hero()
	_game.embers = 0
	_game.best_level = first_level - 1
	if start_hero > 1:
		_game.dev_mode = true
		_game.dev_set_level(start_hero)
		_game.dev_mode = false
	print("BALANS: profil %s, broń %s, poziomy %d-%d, prób na poziom: %d" % [profile, weapon_id, first_level, last_level, max_attempts])
	var level := first_level
	while level <= last_level:
		var attempts := 0
		var res := {}
		while attempts < max_attempts:
			attempts += 1
			res = await _attempt(level)
			_base()
			if res.won:
				break
		print("ROW;%s;%s;%d;%d;%d;%d;%.0f;%.0f;%.0f;%.2f;%.2f;%s" % [profile, weapon_id, level, attempts, res.hero_level,
				1 if res.won else 0, res.bar_time, res.boss_time, res.time, res.hurt, res.low, res.why])
		print("POZIOM %2d (%s): %s, prób %d, postać %d poz., pasek %.0f s, boss %.0f s, strata %.1f paska zdrowia, najmniej zdrowia %d%%%s" % [
				level, Dungeons.for_level(level), "PRZESZEDŁ" if res.won else "ŚCIANA", attempts, res.hero_level,
				res.bar_time, res.boss_time, res.hurt, roundi(res.low * 100.0), (" (" + res.why + ")") if res.why != "" else ""])
		if not res.won:
			break
		level += 1
	print("KONIEC: profil %s, broń %s - ostatni przebity poziom %d, postać %d poz., mistrzostwo %d, żar %d" % [profile,
			weapon_id, _game.best_level, _game.hero_level, _game.mastery_level(), _game.embers])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(_game.save_path))
	quit()


## Jedna wyprawa na poziom `level`. Zwraca wynik: won, czasy, stratę zdrowia (w paskach) i najniższy stan zdrowia.
func _attempt(level: int) -> Dictionary:
	_game.dungeon_level = level
	_arena = load(HORDE_SCENE).instantiate()
	root.add_child(_arena)
	await process_frame
	var hero: ProtoHero = _arena.hero
	var horde: ProtoHorde = _arena.horde_spawner
	_arena.weapon.auto_attack = true
	_hurt = 0
	_low = 1.0
	hero.hurt.connect(func(amount: int) -> void:
		_hurt += amount
		if debug:
			var near := 0
			for t in get_nodes_in_group(ProtoWeapon.TARGETS):
				if is_instance_valid(t) and t is Node2D and hero.position.distance_to(t.position) < 40.0:
					near += 1
			print("  cios -%d w %.1f s (%s), zdrowie %d/%d, potworów obok %d, żyje %d" % [amount, _arena._time, _arena.phase, hero.hp, hero.max_hp, near, horde._alive])
		_low = minf(_low, float(hero.hp) / hero.max_hp))
	if profile == "lup":
		horde.loot_spawned.connect(_grab)
	var bar_time := -1.0
	var boss_from := -1.0
	var boss_time := -1.0
	var time := 0.0
	var why := ""
	var chest_linked := false
	while true:
		await process_frame
		var delta: float = _arena._time - time
		time = _arena._time
		if hero.dead:
			why = "śmierć: %s" % ("boss" if _arena.phase == "boss" else "Horda")
			break
		if _arena.phase == "won":
			break
		if time > cap:
			why = "za wolno"
			break
		horde.reach = 3000.0  # żar sam leci do postaci - bot nie biega po iskry
		if _arena.phase == "horde" and horde.embers >= _arena._summon_cost():
			bar_time = time
			_arena.summon_chief()
			boss_from = time
		if _arena.phase == "loot" and boss_time < 0.0:
			boss_time = time - boss_from
		if _arena.chest and not chest_linked and profile == "lup":
			chest_linked = true
			_arena.chest.loot_spawned.connect(_grab)
		_bot(delta)
		if debug and _arena.phase == "boss" and int(time / 20.0) != int((time - delta) / 20.0) and is_instance_valid(_arena.chief):
			print("  boss %d/%d w %.0f s, odległość %.0f, żyje %d" % [_arena.chief.hp, _arena.chief.max_hp, time,
					hero.position.distance_to(_arena.chief.position), horde._alive])
	var won: bool = _arena.phase == "won"
	var out := {"won": won, "bar_time": bar_time, "boss_time": boss_time, "time": time, "hurt": float(_hurt) / hero.max_hp,
			"low": _low, "why": why, "hero_level": _game.hero_level}
	paused = false
	_arena.queue_free()
	_arena = null
	await process_frame
	await process_frame
	paused = false
	return out


## Łup sam leci do postaci (bot nie zbiera go ręcznie), przy pełnej torbie od razu na rudę.
func _grab(loot: ProtoLoot) -> void:
	loot.magnet = 5000.0
	loot.sell_if_full = true


## Sterowanie postacią: co REACTION s bot ocenia 16 kierunków i stanie w miejscu - gdzie za chwilę będzie najmniej
## potworów w zasięgu ciosu, bez czerwonych pól i pocisków, a cel dalej pod bronią - i idzie w najlepszy.
func _bot(delta: float) -> void:
	var hero: ProtoHero = _arena.hero
	var joy: Joystick = _arena.joystick
	_think -= delta
	if _release > 0.0:
		_release -= delta
		if _release <= 0.0:
			_arena._on_skill_released()
	if _think > 0.0:
		joy.vector = _dir
		return
	_think = REACTION
	var p := hero.position
	if _arena.phase == "loot" and _arena.chest:
		_dir = (_arena.chest.position - p).normalized()
		joy.vector = _dir
		return
	var dangers := _dangers()
	var foes: Array = []
	var best_d := INF
	for t in get_nodes_in_group(ProtoWeapon.TARGETS):
		if not is_instance_valid(t) or not (t is Node2D) or (t.has_method("alive") and not t.alive()) or t is ProtoSkarbnik:
			continue
		var d: float = p.distance_to(t.position)
		best_d = minf(best_d, d)
		if d < 220.0:
			foes.append(t)
	var arrows: Array = []
	for n in _arena.get_node("World").get_children():
		if n is ProtoArrow and not n._done:
			arrows.append(n)
	if _inside(dangers, p):  # w czerwonym polu: najkrótszą drogą na zewnątrz, reszta nieważna
		_dir = _escape(dangers, p)
		joy.vector = _dir
		return
	var reach := _reach()
	var area: Rect2 = _arena.area.grow(-36)
	var speed: float = ProtoHero.SPEED * hero.move_mult * (1.0 - hero.chill)
	var safe := 27.0  # gobliny trafiają z 22 px
	var boss: Node2D = _arena.chief if _arena.phase == "boss" and is_instance_valid(_arena.chief) \
			and _arena.chief.is_in_group(ProtoWeapon.TARGETS) else null
	# środek pobliskiego tłumu: bot trzyma go po jednej stronie, zamiast dać się otoczyć
	var mass := Vector2.ZERO
	var mass_n := 0
	for f: Node2D in foes:
		if p.distance_to(f.position) < 140.0:
			mass += f.position
			mass_n += 1
	if mass_n > 0:
		mass /= mass_n
	# w tłumie bot krąży po polanie (tłum ciągnie się za nim, broń tnie tych z przodu) - jak gracz w grach tego typu
	var from_mid: Vector2 = p - _arena.area.get_center()
	var orbit := from_mid.orthogonal().normalized() if from_mid.length() > 1.0 else Vector2.RIGHT
	var ring: float = minf(_arena.area.size.x, _arena.area.size.y) * 0.3
	orbit = (orbit + from_mid.normalized() * clampf((ring - from_mid.length()) / 80.0, -1.0, 1.0)).normalized()
	var best := INF
	var pick := Vector2.ZERO
	for i in 17:
		var dir := Vector2.ZERO if i == 16 else Vector2.RIGHT.rotated(TAU * i / 16.0)
		var cost := -0.2 * dir.dot(_dir) if i < 16 else -0.3  # bez miotania się; stanie w miejscu jest dobre, gdy bezpieczne
		var q: Vector2 = p + dir * speed * 0.45
		var q2: Vector2 = p + dir * speed * 1.0
		var near := INF
		var in_reach := 0
		for f: Node2D in foes:
			var fs: float = f.speed if "speed" in f else 42.0
			var d: float = q.distance_to(f.position.move_toward(q, fs * 0.45))
			near = minf(near, d)
			var keep := 16.0 if f is ProtoChief else safe  # boss bije tylko z ostrzeżeniem - można stać blisko
			if d < keep:
				cost += 1.0 + 3.0 * (keep - d) / keep
			elif d < reach * 0.95:
				in_reach += 1
			if q2.distance_to(f.position) < 60.0:
				cost += 0.06  # dalej woli luźniejsze miejsce niż środek tłumu
		if mass_n >= 8 and _arena.phase == "horde":
			cost -= 0.6 * dir.dot(orbit)
		if mass_n >= 6:
			cost += 1.5 * minf(mass_n / 20.0, 1.5) * clampf((80.0 - q2.distance_to(mass)) / 80.0, 0.0, 1.0)
		cost -= 0.35 * mini(in_reach, 4)  # potwory pod bronią, ale poza zasięgiem ich ciosu
		if boss:  # walka z bossem: trzymać go pod bronią (inaczej jego pomocnicy tylko się mnożą)
			var bd: float = q.distance_to(boss.position)
			if bd > reach * 0.85:
				cost += minf((bd - reach * 0.85) / 20.0, 4.0)
		if in_reach == 0 and near > reach * 0.95:
			cost += minf((near - reach * 0.95) / 60.0, 3.0)
		for point: Vector2 in [q, q2]:
			var weight := 1.0 if point == q else 0.5
			if _inside(dangers, point):
				cost += weight * 12.0
			if not area.has_point(point):
				cost += weight * 2.5
		for g in _arena.goals:  # cele na mapie (obóz Napadu, Krąg Żertwy, Kryształ) ściągają fale - bot je omija
			if is_instance_valid(g) and not (g is ProtoSkarbnik) and q2.distance_to(g.position) < 100.0:
				cost += 3.0
		for a: ProtoArrow in arrows:
			var to: Vector2 = q - (a.position + a.direction * a.speed * 0.2)
			var along: float = to.dot(a.direction)
			if along > -10.0 and along < 120.0 and absf(to.dot(a.direction.orthogonal())) < 12.0:
				cost += 4.0
		if cost < best:
			best = cost
			pick = dir
	if debug and _arena.phase == "boss" and is_instance_valid(_arena.chief):
		_dbg_n += 1
		_dbg_in += 1 if p.distance_to(_arena.chief.position) <= reach else 0
		_dbg_danger += 1 if not dangers.is_empty() else 0
		_dbg_still += 1 if pick == Vector2.ZERO else 0
		if _dbg_n % 100 == 0:
			print("  boss: w zasięgu %d%%, czerwone pole %d%%, stoi %d%%, stan %s" % [_dbg_in, _dbg_danger, _dbg_still, _arena.chief.state])
			_dbg_in = 0
			_dbg_danger = 0
			_dbg_still = 0
	if debug and boss and boss.state == "slam":
		print("    slam t=%.2f odl=%.0f groźne=%d wybór=%s koszt=%.1f chill=%.2f" % [boss._timer, p.distance_to(boss.position), dangers.size(), pick, best, hero.chill])
	_dir = pick
	joy.vector = pick
	if best_d < maxf(reach, 70.0):
		_cast(hero)


## Zasięg głównego ataku broni (łuk i księga biją z daleka).
func _reach() -> float:
	var w: ProtoWeapon = _arena.weapon
	if Skills.has(w.main_skill) and Skills.DATA[w.main_skill].has("range"):
		return float(Skills.DATA[w.main_skill].range)
	return ProtoWeapon.REACH


## Umiejętności z małych przycisków: pierwsza gotowa, na którą starcza many.
func _cast(hero: ProtoHero) -> void:
	if _release > 0.0:
		return
	var w: ProtoWeapon = _arena.weapon
	for slot in range(1, Skills.SLOTS):
		var id: String = _game.skill_slots[slot]
		if id == "" or not _game.slot_open(slot):
			continue
		if w.cooldown_left(id) > 0.0 or not hero.can_pay(w.mana_cost(id)):
			continue
		_arena._on_skill_pressed(slot)
		_release = 0.5
		return


## Czerwone pola (zapowiedzi ataków przed uderzeniem) i płonąca ziemia.
func _dangers() -> Array:
	var out := []
	for n in _arena.get_node("World").get_children():
		if n is ProtoTelegraph and n.progress < 1.0:
			# groźne dopiero, gdy czasu zostaje tyle, ile trzeba na wyjście (gracz bije bossa do ostatniej chwili)
			if (1.0 - n.progress) * n.duration < _exit_dist(n, _arena.hero.position) / ProtoHero.SPEED + 0.6:
				out.append(n)
		elif n is ProtoFirePatch:
			out.append(n)
	# wir Wodnika: kręci się w miejscu, wciąga i rani - trzeba z niego wyjść i trzymać się z dala
	var chief = _arena.chief
	if is_instance_valid(chief) and chief is ProtoWodnik and chief._vortex != null:
		out.append(_Zone.new(chief._vortex_at, ProtoWodnik.VORTEX_RADIUS + 14.0))
	return out


## Ile pikseli trzeba przejść z punktu `p`, żeby wyjść z pola `n` (0 - punkt jest poza nim).
func _exit_dist(n: Node2D, p: Vector2) -> float:
	if not n.contains(p):
		return 20.0  # pole obok: zapas, żeby nie wejść w nie tuż przed uderzeniem
	for dist: float in [8.0, 16.0, 24.0, 34.0, 46.0, 60.0, 80.0, 110.0]:
		for i in 12:
			if not n.contains(p + Vector2.RIGHT.rotated(TAU * i / 12.0) * dist):
				return dist
	return 140.0


## Kierunek, w którym najbliżej do wyjścia z czerwonych pól (przy remisie - ten, w którym bot już idzie).
func _escape(dangers: Array, p: Vector2) -> Vector2:
	var best := INF
	var pick := Vector2.ZERO
	for i in 16:
		var dir := Vector2.RIGHT.rotated(TAU * i / 16.0)
		var dist := 6.0
		while dist < 160.0 and _inside(dangers, p + dir * dist):
			dist += 6.0
		if not _arena.area.grow(-16).has_point(p + dir * dist):
			dist += 200.0
		var cost := dist - 4.0 * dir.dot(_dir)
		if cost < best:
			best = cost
			pick = dir
	return pick


func _inside(dangers: Array, point: Vector2) -> bool:
	for d in dangers:
		if (d is _Zone or is_instance_valid(d)) and d.contains(point):
			return true
	return false


## Między wyprawami (baza): wolne miejsca na umiejętności, a wg profilu - ulepszenia za żar i lepsze przedmioty.
func _base() -> void:
	# odblokowane umiejętności w wolne otwarte miejsca
	for id: String in _game.skills_owned:
		if _game.skill_slots.has(id) or Skills.weapon_of(id) != _game.weapon:
			continue
		for slot in range(1, Skills.SLOTS):
			if _game.slot_open(slot) and _game.skill_slots[slot] == "":
				_game.assign_skill(id, slot)
				break
	if profile == "naga":
		return
	if profile == "lup":
		var i := 0
		while i < _game.bag.size():
			var item: Dictionary = _game.bag[i]
			if item.has("slot") and Items.is_upgrade(item, _game.equipped.get(item.slot, {})):
				_game.equip(i)
			else:
				i += 1
		while not _game.bag.is_empty():
			_game.dismantle(0)
		for id: String in _game.auras:
			if not _game.auras_on.has(id):
				_game.toggle_aura(id)
	# żar: najtańsze ulepszenie wśród umiejętności na przyciskach, dopóki starcza
	while true:
		var pick := ""
		var price := 0
		for id: String in _game.skill_slots:
			if id == "" or _game.skill_upgrade_problem(id) != "":
				continue
			var c: int = _game.skill_upgrade_cost(id)
			if pick == "" or c < price:
				pick = id
				price = c
		if pick == "" or not _game.upgrade_skill(pick):
			break


## Okrągła strefa do omijania (zagrożenie bez czerwonego pola, np. wir Wodnika).
class _Zone:
	var at: Vector2
	var radius: float

	func _init(p: Vector2, r: float) -> void:
		at = p
		radius = r

	func contains(point: Vector2) -> bool:
		var local := point - at
		local.y /= ProtoTelegraph.SQUASH
		return local.length() <= radius
