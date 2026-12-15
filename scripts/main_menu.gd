extends Control
## Ekran startowy: tło z grodem o zmierzchu (wygenerowane przez autora w Gemini w stylu tła menu Watry,
## docs/referencje/menu_tlo_gemini.jpg -> assets/menu/background.png 360x800, przycięte do ekranu), logo z Watry
## z płomieniami, żywe ognisko (MenuFire), hasło gry, „Graj” (prototyp walki), aktualizacja wersji testowej i numer wersji.
## „Aktualizuj” pojawia się tylko w wyeksportowanej grze (Updater.enabled): menu samo sprawdza, czy jest
## nowa kompilacja, a przycisk pobiera paczkę z grą (kilka MB zamiast całego apk).
## Przy pierwszym uruchomieniu (język niewybrany) najpierw wybór języka (LanguagePicker); przycisk języka pod „Graj”
## otwiera go ponownie, a po zmianie menu wczytuje się od nowa, żeby wszystkie napisy były w nowym języku.
## „Twórcy” - okno CreditsWindow (autorzy, narzędzia, dźwięki, licencje silnika).

## Ognisko na obrazku tła (assets/menu/background.png, 360x800) - ułamek szerokości i wysokości obrazka.
const FIRE_UV := Vector2(0.5, 0.572)

## „Graj” otwiera wybór postaci (CharacterSelect, wiele postaci); wybrana postać wchodzi do bazy (prototyp).
const PROTOTYPE_SCENE := "res://scenes/prototype.tscn"

var update_button: Button
var language_button: Button
var credits_button: Button
var credits: CreditsWindow
var characters: CharacterSelect
var languages: LanguagePicker
## Żywe ognisko na tle (iskry i migotanie) w miejscu ogniska na obrazku.
var fire: MenuFire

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
	update_button.custom_minimum_size = Vector2(220, 44)
	update_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	update_button.pressed.connect(_on_update_pressed)
	_play.add_sibling(update_button)
	var row := HBoxContainer.new()  # „Język” i „Twórcy” obok siebie - niżej, nie zasłaniają grodu na tle
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	update_button.add_sibling(row)
	language_button = Button.new()
	language_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED  # wzór tłumaczony niżej
	language_button.text = tr("Język: %s") % Lang.LANGUAGES.get(Lang.current(), "")
	language_button.custom_minimum_size = Vector2(156, 44)
	language_button.pressed.connect(open_languages)
	row.add_child(language_button)
	credits_button = Button.new()
	credits_button.text = tr("Twórcy")
	credits_button.custom_minimum_size = Vector2(156, 44)
	credits_button.pressed.connect(open_credits)
	row.add_child(credits_button)
	for b: Button in [_play, update_button, language_button, credits_button]:
		_style(b, b == _play)
	fire = MenuFire.new()
	%Background.add_child(fire)
	%Background.resized.connect(_place_fire)
	_place_fire.call_deferred()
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


## Ognisko w miejscu ogniska na tle: tło wypełnia ekran z zachowaniem proporcji (przycięte po bokach albo
## u góry i dołu), więc pozycja liczona jak w TextureRect (STRETCH_KEEP_ASPECT_COVERED).
func _place_fire() -> void:
	var bg: TextureRect = %Background
	var tex := bg.texture.get_size()
	var scale := maxf(bg.size.x / tex.x, bg.size.y / tex.y)
	var offset := (bg.size - tex * scale) / 2.0
	fire.position = offset + FIRE_UV * tex * scale
	fire.scale = Vector2.ONE * scale


## Przycisk menu: ciemny, półprzezroczysty (widać las pod spodem), złota ramka; „Graj” wyraźniejszy.
static func _style(b: Button, main: bool) -> void:
	var gold := Color(1, 0.78, 0.35)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = Color(0.1, 0.06, 0.07, 0.86 if state != "pressed" else 0.95)
		if state == "hover":
			box.bg_color = Color(0.16, 0.1, 0.09, 0.9)
		box.border_color = Color(gold, 0.9 if main else 0.55)
		box.set_border_width_all(2 if main else 1)
		box.set_corner_radius_all(4)
		box.set_content_margin_all(6)
		if state == "focus":
			box.draw_center = false
		b.add_theme_stylebox_override(state, box)
	b.add_theme_color_override("font_color", gold if main else Color(1, 0.92, 0.78))
	b.add_theme_color_override("font_hover_color", gold)
	b.add_theme_color_override("font_pressed_color", Color(1, 0.95, 0.8))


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
