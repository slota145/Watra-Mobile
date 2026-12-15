extends SceneTree
## Test wyboru języka: przy pierwszym uruchomieniu menu pokazuje wybór języka (LanguagePicker), stuknięcie
## „English” zapisuje język w ustawieniach i wczytuje menu od nowa po angielsku; przycisk języka w menu otwiera wybór
## ponownie; kolejność przycisków zaczyna się od języka telefonu. Ustawienia testowe (user://test_settings.cfg).

const MENU := "res://scenes/main_menu.tscn"

var _failed := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		_failed += 1
	print(("OK   " if ok else "FAIL ") + what)


func _run() -> void:
	var game: Node = root.get_node("Game")
	game.save_path = "user://test_savegame.json"  # ustawienia testowe
	DirAccess.remove_absolute(game.settings_path)
	game.load_settings()
	_check(game.language == "", "bez ustawień język jest niewybrany")

	change_scene_to_file(MENU)
	await process_frame
	await process_frame
	var menu: Node = current_scene
	_check(menu.languages != null and menu.languages.visible, "pierwsze uruchomienie: wybór języka na cały ekran")
	var picker: LanguagePicker = menu.languages
	_check(picker.buttons.size() == Lang.LANGUAGES.size(), "przycisk dla każdego języka")
	_check(LanguagePicker.order()[0] == OS.get_locale_language() or not Lang.LANGUAGES.has(OS.get_locale_language()),
			"język telefonu na pierwszym miejscu")
	for b: Button in picker.buttons.values():
		_check(b.custom_minimum_size.y >= 44, "przycisk %s ma co najmniej 44 px" % b.text)

	picker.buttons["en"].pressed.emit()
	await process_frame
	await process_frame
	_check(game.language == "en" and Lang.current() == "en", "stuknięcie English ustawia angielski")
	var cfg := ConfigFile.new()
	cfg.load(game.settings_path)
	_check(cfg.get_value("general", "language", "") == "en", "język zapisany w ustawieniach")
	_check(Lang.t("Graj") == "Play", "napisy po angielsku")
	menu = current_scene
	_check(menu.languages == null, "menu wczytane od nowa bez wyboru języka")
	_check(menu.language_button.text.contains("English"), "przycisk języka pokazuje obecny język")
	var play: Button = menu.get_node("%Play")
	_check(play.atr(play.text) == "Play", "„Graj” po angielsku (napis sceny tłumaczy się sam)")

	game.language = ""
	game.load_settings()
	_check(game.language == "en", "język wczytany z ustawień")
	game.save_settings()
	cfg = ConfigFile.new()
	cfg.load(game.settings_path)
	_check(cfg.get_value("general", "language", "") == "en", "zapis innych ustawień nie gubi języka")

	menu.language_button.pressed.emit()
	_check(menu.languages != null and menu.languages.visible, "przycisk języka otwiera wybór")
	menu.languages.buttons["pl"].pressed.emit()
	await process_frame
	await process_frame
	play = current_scene.get_node("%Play")
	_check(Lang.current() == "pl" and play.atr(play.text) == "Graj", "powrót do polskiego")

	DirAccess.remove_absolute(game.settings_path)
	DirAccess.remove_absolute("user://test_savegame.json")
	print("WYNIK: %s" % ("wszystko OK" if _failed == 0 else "%d błędów" % _failed))
	quit(1 if _failed else 0)
