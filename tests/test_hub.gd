extends SceneTree
## Test grodu Ostoi w bazie (ProtoHub): ziemia grodu zamiast trawy, palisada i budynki na miejscu, postać chodzi
## tylko w palisadzie, a budynki i drobiazgi nie zasłaniają drogi do Watry, skrzyni, kamienia run, kowala, kupca,
## targu, kukieł i Czarnej Watry (punkt podejścia pod każdym jest wolny i w palisadzie). Postać dochodzi gałką
## do Watry i kowala bez zaklinowania.

var _failed := 0


func _initialize() -> void:
	root.get_node("Game").save_path = "user://test_savegame.json"
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		_failed += 1
	print(("OK   " if ok else "FAIL ") + what)


func _blocked(hero: ProtoHero, p: Vector2) -> bool:
	return hero._push_out(p).distance_to(p) > 0.5


func _run() -> void:
	var game: Node = root.get_node("Game")
	DirAccess.remove_absolute(game.save_path)
	game.load_game()
	game.reset_hero()
	var data := ProtoHub.layout()
	_check(not data.is_empty() and data.sprites.size() > 30 and data.blocks.size() > 50, "układ grodu (layout.json) wczytany")
	var arena: Node = load("res://scenes/prototype.tscn").instantiate()
	root.add_child(arena)
	await process_frame
	var hero: ProtoHero = arena.hero
	_check(arena.has_node("HubGround") and arena.get_node("World").has_node("Hub"), "ziemia i gród w bazie")
	var walls: Rect2 = hero.bounds
	_check(walls.size.x < arena.ARENA.size.x and walls.has_point(hero.position), "postać chodzi tylko w palisadzie")
	_check(not _blocked(hero, hero.position), "miejsce startu wolne")
	var spots := {"Watra": arena.WATRA_POS + Vector2(0, ProtoWatra.RADIUS / 2.0 + 6.0), "skrzynia": arena.STASH_POS,
			"kamień run": arena.RUNE_POS, "kowal": arena.SMITH_POS, "kupiec": arena.SHOP_POS, "targ": arena.MARKET_POS,
			"Czarna Watra": arena.DEEP_WATRA_POS + Vector2(0, ProtoWatra.RADIUS / 2.0 + 6.0)}
	for i in arena.DUMMIES.size():
		spots["kukła %d" % (i + 1)] = arena.DUMMIES[i]
	for what: String in spots:
		var p: Vector2 = spots[what]
		if what != "Watra" and what != "Czarna Watra":
			p += Vector2(0, ProtoStash.RADIUS / 2.0 + 6.0)  # tuż pod postacią / rzeczą
		var free := true
		for b: Array in data.blocks:  # przeszkody grodu (bez samych postaci i Watry)
			if Vector2(p.x - b[0], (p.y - b[1]) * 2.0).length() < b[2]:
				free = false
		_check(free and walls.has_point(p), "%s: podejście wolne (%s)" % [what, p])
	# gałką do Watry: idzie w górę, aż stanie przy ogniu
	hero.position = Vector2(0, 40)
	arena.joystick.vector = Vector2.UP
	await create_timer(1.5).timeout
	_check(hero.position.distance_to(arena.WATRA_POS) < ProtoWatra.RADIUS + 20.0, "postać doszła do Watry (%s)" % hero.position)
	# do kowala: w lewo po placu
	hero.position = Vector2(-60, -20)
	arena.joystick.vector = Vector2.LEFT
	await create_timer(1.5).timeout
	_check(hero.position.distance_to(arena.SMITH_POS) < 40.0, "postać doszła do kowala (%s)" % hero.position)
	arena.joystick.vector = Vector2.ZERO
	DirAccess.remove_absolute(game.save_path)
	DirAccess.remove_absolute(game.settings_path)
	print("WYNIK: %s" % ("wszystko OK" if _failed == 0 else "%d błędów" % _failed))
	quit(1 if _failed else 0)
