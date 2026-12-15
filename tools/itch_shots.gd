extends SceneTree
## Zrzuty do galerii strony na itch.io: postać „w połowie gry” (30. poziom, umiejętności w miejscach, założony łup),
## tłum potworów i czary w ruchu. Jedna scena na uruchomienie (można puścić kilka naraz).
## Użycie: SCRIPT=tools/itch_shots.gd tools/screenshot.sh <prefiks> <scena> [język: pl/en, domyślnie pl]
## Sceny: grod (gród Ostoi), horda (gobliny i Młynek miecza), ogien (Wulkaniczne równiny, glewia ognia),
## zmij (Żmij Gorynycz zionie), kosciej (Wieża Kościeja, Słoneczna włócznia), postac (okno „Postać” z łupem).
## Plik: <prefiks>_<scena>.png (bez podpowiedzi sterowania)

var _prefix := "/tmp/itch"
var _scene := "grod"
var _lang := "pl"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		_prefix = args[0]
	if args.size() > 1:
		_scene = args[1]
	if args.size() > 2:
		_lang = args[2]
	root.get_node("Game").save_path = "user://itch_shots_%s.json" % _scene
	_run.call_deferred()


func _shot() -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s_%s.png" % [_prefix, _scene])


func _wait(s: float) -> void:
	await create_timer(s).timeout


## Postać „w połowie gry”: poziom, broń z wszystkimi umiejętnościami, założone przedmioty (unikaty i rzadkie).
func _hero(game: Node, weapon: String, level: int) -> void:
	game.reset_hero()
	game.best_level = level
	game.dungeon_level = level
	if not game.weapons_bought.has(weapon):
		game.weapons_bought.append(weapon)
	game.set_weapon(weapon)
	game.dev_set_level(30)
	game.dev_skills()
	game.dev_uniques()
	game.dev_items(8)
	for i in range(game.bag.size() - 1, -1, -1):
		var item: Dictionary = game.bag[i]
		if not game.equipped.has(item.slot):
			game.equip(i)
	game.unlocks_seen = 999  # bez „Nowość!” nad Watrą
	game.save_game()


## Ukrywa podpowiedź sterowania z bazy (na zrzucie do sklepu zbędna).
func _hide_hint(n: Node) -> void:
	for c in n.get_children():
		if c is Label and ((c as Label).text.begins_with("Przeciągnij palcem") or (c as Label).text.begins_with("Drag your finger")):
			c.visible = false
		_hide_hint(c)


## Loch: arena z postacią (nieśmiertelną) i potworami stojącymi wokół (ogłuszone, żeby nie uciekły z kadru).
func _dungeon(game: Node, around: Array, kinds: Array) -> Node:
	var arena: Node = load("res://scenes/horde.tscn").instantiate()
	root.add_child(arena)
	await _wait(0.4)
	var hero: ProtoHero = arena.hero
	hero.immortal = true
	arena.horde_spawner.running = false
	arena.weapon.auto_attack = false
	for i in around.size():
		var g: ProtoGoblin = arena.horde_spawner.spawn_at(hero.position + around[i], kinds[i % kinds.size()])
		g._stunned = 60.0
	return arena


## Pierścienie potworów wokół postaci (odległości `radii`, po `per` na pierścień, przesunięte o pół kroku).
func _rings(radii: Array, per: int) -> Array:
	var out := []
	for r in radii.size():
		for i in per:
			var a := TAU * (i + 0.5 * (r % 2)) / per + randf_range(-0.15, 0.15)
			out.append(Vector2.from_angle(a) * float(radii[r]) * Vector2(1.0, 0.8))
	return out


func _run() -> void:
	seed(7)
	var game: Node = root.get_node("Game")
	game.language = _lang  # bez zapisu w ustawieniach
	Lang.set_language(_lang)
	match _scene:
		"grod":
			_hero(game, "sword", 12)
			var base: Node = load("res://scenes/prototype.tscn").instantiate()
			root.add_child(base)
			await _wait(0.6)
			_hide_hint(base)
			base.hero.position = Vector2(-30, 10)
			await _wait(0.4)
			await _shot()
		"horda":
			_hero(game, "sword", 4)
			var arena: Node = await _dungeon(game, _rings([45, 75, 105, 140], 9), ["goblin", "goblin", "archer", "goblin", "brute"])
			var w: ProtoWeapon = arena.weapon
			w.cast("spectral_blades")
			w.cast("steel_ring")
			await _wait(0.3)
			w.whirl_held = true
			w.cast("whirl")
			await _wait(0.9)
			await _shot()
		"ogien":
			_hero(game, "glaive", 28)
			var arena: Node = await _dungeon(game, _rings([50, 85, 120, 150], 8), ["goblin", "archer", "goblin", "brute"])
			var w: ProtoWeapon = arena.weapon
			w.cast("g_sweep")
			await _wait(0.25)
			w.cast("g_pillar")
			await _wait(0.45)
			await _shot()
		"zmij":
			_hero(game, "katana", 34)
			game.zmij_keys = {"34": 1}
			game.pinnacle_key = 34
			var arena: Node = load("res://scenes/horde.tscn").instantiate()
			root.add_child(arena)
			await _wait(0.1)
			var hero: ProtoHero = arena.hero
			hero.immortal = true
			arena.weapon.auto_attack = false
			var z := arena.chief as ProtoZmij
			z.passive = true
			await _wait(ProtoChief.ENTER_TIME + 0.5)
			z.take_damage(roundi(z.max_hp * 0.25), hero.global_position)
			hero.position = z.position + Vector2(-70, 120)
			await _wait(0.3)
			z.start_attack("breath")
			await _wait(0.9)
			arena.weapon.cast("k_perun")
			await _wait(0.25)
			await _shot()
		"kosciej":
			_hero(game, "spear", 53)
			var arena: Node = await _dungeon(game, _rings([60, 100, 140], 8), ["goblin", "archer", "goblin", "brute"])
			var w: ProtoWeapon = arena.weapon
			w.cast("p_zenith")
			await _wait(0.5)
			w.cast("p_wheel")
			await _wait(0.35)
			await _shot()
		"postac":
			_hero(game, "sword", 30)
			var base: Node = load("res://scenes/prototype.tscn").instantiate()
			root.add_child(base)
			await _wait(0.5)
			base.stats_window.open()
			await _wait(0.4)
			await _shot()
	DirAccess.remove_absolute(game.save_path)
	quit()
