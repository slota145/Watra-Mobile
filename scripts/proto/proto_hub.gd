class_name ProtoHub
extends RefCounted
## Gród Ostoi w bazie (prośba autora 15.12.2026 - „ładny hub” przed wydaniem na itch.io): ziemia z placem
## i ścieżkami, palisada z wieżami i bramą, budynki (kuźnia, sklep, chata mędrca, magazyn, chaty) i drobiazgi
## z Watry. Grafiki i układ robi `tools/hub_art.py` (assets/hub/, layout.json) - tu tylko się je rozstawia.
## Postacie i Watra stoją w miejscach z arena.gd (WATRA_POS, SMITH_POS, ...), zgodnych z układem w hub_art.py.

const DIR := "res://assets/hub/"
const LAYOUT := DIR + "layout.json"


## Układ z layout.json (pusty słownik, gdy pliku brak).
static func layout() -> Dictionary:
	if not FileAccess.file_exists(LAYOUT):
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))
	return data if data is Dictionary else {}


## Rozstawia gród: ziemię pod spodem (`under`, z_index `ground_z`), grafiki w świecie sortowanym po Y (`world`),
## przeszkody dla postaci (`hero.obstacles`). Zwraca prostokąt, po którym chodzi postać (wnętrze palisady;
## pusty, gdy brak układu).
static func build(under: Node, world: Node2D, hero: ProtoHero, ground_z: int) -> Rect2:
	var data := layout()
	if data.is_empty():
		return Rect2()
	var ground := Sprite2D.new()
	ground.name = "HubGround"
	ground.texture = load(DIR + str(data.ground.file))
	ground.centered = false
	ground.position = Vector2(data.ground.pos[0], data.ground.pos[1])
	ground.z_index = ground_z
	under.add_child(ground)
	var decor := Node2D.new()  # bez własnego sortowania - dzieci sortują się razem ze światem
	decor.name = "Hub"
	decor.y_sort_enabled = true
	world.add_child(decor)
	for s: Dictionary in data.sprites:
		var sprite := Sprite2D.new()
		sprite.texture = load(DIR + str(s.file))
		sprite.centered = false
		sprite.position = Vector2(s.pos[0], s.pos[1])
		sprite.offset = Vector2(s.offset[0], s.offset[1])
		decor.add_child(sprite)
	for b: Array in data.blocks:
		hero.obstacles.append(Vector3(b[0], b[1], b[2]))
	var r: Array = data.bounds
	return Rect2(r[0], r[1], r[2], r[3])
