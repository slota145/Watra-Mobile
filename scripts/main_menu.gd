extends Control
## Ekran startowy: tytuł, hasło gry, „Graj” (prototyp walki), aktualizacja wersji testowej i numer wersji.
## „Aktualizuj” pojawia się tylko w wyeksportowanej grze (Updater.enabled): menu samo sprawdza, czy jest
## nowa kompilacja, a przycisk pobiera paczkę z grą (kilka MB zamiast całego apk).
## Przy pierwszym uruchomieniu (język niewybrany) najpierw wybór języka (LanguagePicker); przycisk języka pod „Graj”
## otwiera go ponownie, a po zmianie menu wczytuje się od nowa, żeby wszystkie napisy były w nowym języku.
## „Twórcy” - okno CreditsWindow (autorzy, narzędzia, dźwięki, licencje silnika).

## „Graj” otwiera wybór postaci (CharacterSelect, wiele postaci); wybrana postać wchodzi do bazy (prototyp).
const PROTOTYPE_SCENE := "res://scenes/prototype.tscn"

var update_button: Button
var language_button: Button
var credits_button: Button
var credits: CreditsWindow
var characters: CharacterSelect
var languages: LanguagePicker

@onready var _play: Button = %Play
@onready var _version: Label = %Version
@onready var _note: Label = %Note


func _ready() -> void:
	_play.pressed.connect(_on_play)
	characters = CharacterSelect.new()
	characters.visible = false
	characters.play.connect(_on_character)
	$SafeArea.add_child(characters)
	update_button = Button.new()
	update_button.custom_minimum_size = Vector2(200, 44)
	update_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	update_button.pressed.connect(_on_update_pressed)
	_play.add_sibling(update_button)
	language_button = Button.new()
	language_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # wzór tłumaczony niżej
	language_button.text = tr("Język: %s") % Lang.LANGUAGES.get(Lang.current(), "")
	language_button.custom_minimum_size = Vector2(200, 44)
	language_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	language_button.pressed.connect(open_languages)
	update_button.add_sibling(language_button)
	credits_button = Button.new()
	credits_button.text = tr("Twórcy")
	credits_button.custom_minimum_size = Vector2(200, 44)
	credits_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	credits_button.pressed.connect(open_credits)
	language_button.add_sibling(credits_button)
	if Game.language == "":
		open_languages()
	_show_version()
	Updater.state_changed.connect(_on_update_state)
	_on_update_state(Updater.state)
	if Updater.enabled and Updater.state == "idle":
		Updater.check()


func _process(_delta: float) -> void:
	if Updater.state == "downloading":
		_note.text = tr("Pobieranie... %d%%") % roundi(Updater.progress() * 100.0)


func _show_version() -> void:
	_version.text = tr("Wersja %s") % Game.version()
	if Updater.build > 0:
		_version.text += " " + tr("(kompilacja %d)") % Updater.build


func _on_play() -> void:
	characters.open()


## Pokazuje okno „Twórcy” na cały ekran.
func open_credits() -> void:
	if credits == null:
		credits = CreditsWindow.new()
		$SafeArea.add_child(credits)
	credits.open()


## Pokazuje wybór języka na cały ekran.
func open_languages() -> void:
	if languages == null:
		languages = LanguagePicker.new()
		languages.chosen.connect(_on_language)
		$SafeArea.add_child(languages)
	languages.visible = true


## Wybrany język: zapis i ponowne wczytanie menu (napisy ustawione w kodzie same się nie zmienią).
func _on_language(code: String) -> void:
	var changed := code != Lang.current()
	Game.set_language(code)
	languages.visible = false
	if changed:
		get_tree().reload_current_scene()


func _on_character(id: String) -> void:
	Game.select_character(id)
	Game.change_scene(PROTOTYPE_SCENE)


## Przycisk „wstecz” na Androidzie: zamyka formularz albo wybór postaci (wybór języka - tylko gdy język już jest).
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and credits and credits.visible:
		credits.close()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and languages and languages.visible and Game.language != "":
		languages.visible = false
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and characters and characters.visible:
		if characters.form.visible:
			characters.form.visible = false
		else:
			characters.visible = false


func _on_update_pressed() -> void:
	match Updater.state:
		"available":
			Updater.download()
		"ready":
			get_tree().quit()  # nowa wersja wczyta się przy następnym uruchomieniu
		"need_apk":
			OS.shell_open(Updater.APK_URL)
		"error", "up_to_date":
			Updater.check()


func _on_update_state(state: String) -> void:
	update_button.visible = Updater.enabled and state not in ["idle", "checking", "downloading"]
	var remote_build := int(Updater.remote.get("build", 0))
	match state:
		"checking":
			_note.text = tr("Sprawdzam, czy jest nowa wersja...")
		"up_to_date":
			_note.text = tr("Masz najnowszą wersję.")
			update_button.text = tr("Sprawdź ponownie")
		"available":
			_note.text = tr("Jest nowa wersja (kompilacja %d)!") % remote_build
			update_button.text = tr("Aktualizuj")
		"ready":
			_note.text = tr("Pobrano! Zamknij grę i otwórz ją ponownie.")
			update_button.text = tr("Zamknij grę")
		"need_apk":
			_note.text = tr("Ta wersja wymaga pobrania całej gry.")
			update_button.text = tr("Pobierz całą grę")
		"error":
			_note.text = tr("Nie udało się pobrać aktualizacji. Sprawdź internet.")
			update_button.text = tr("Spróbuj ponownie")
		_:
			_note.text = ""
