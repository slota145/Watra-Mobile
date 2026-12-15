class_name Fx
## Pomocnik efektów z kreatora PixelLab (arkusze z tools/vfx_art.py w assets/effects/: jeden rząd klatek).
## Wzorowane na SkillEffects.sheet_once z Watry.


## Ile efektów `once` z danym arkuszem trwa teraz (identyfikator tekstury -> liczba) - `crowded`.
static var _live := {}


## Czy efektów `once` z arkuszem `texture` jest już co najmniej `cap` naraz. Drobne efekty trafień (rozbryzgi,
## iskry, płomyki) przy tłumie 150-250 potworów szły w setki naraz (560 rozbryzgów hydrosfery) - wtedy się je
## pomija, i tak ich nie widać w kłębowisku (tools/combat_bench.gd, 20.11.2026).
static func crowded(texture: Texture2D, cap := HIT_CAP) -> bool:
	return _live.get(texture.get_instance_id(), 0) >= cap


## Dźwięk niezależny od węzła, który go wywołał: odtwarzacz trafia do sceny (nie do `from`), więc gra do końca,
## nawet gdy przedmiot, potwór albo boss zaraz znika (dawniej np. podniesienie legendy urywało się po 1 s).
## Gra też przy zatrzymanej grze (PROCESS_MODE_ALWAYS) - okno zwycięstwa pauzuje grę zaraz po ryku ginącego bossa.
## Odtwarzacz usuwa się sam po skończeniu. Zwraca odtwarzacz.
static func sound(from: Node, stream: AudioStream, volume_db := 0.0, pitch := 1.0) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	var tree := from.get_tree()
	var host: Node = tree.current_scene if tree.current_scene else tree.root
	host.add_child(player)
	player.play()
	player.finished.connect(player.queue_free)
	return player


## Domyślny limit drobnych efektów trafień jednego rodzaju naraz (`crowded`).
const HIT_CAP := 40


## Odtwarza arkusz raz w punkcie `at` (współrzędne świata) i usuwa efekt. `anchor` - punkt zaczepienia w klatce
## (z pixellab_src/vfx/ids.json), `size` - skala efektu. Zwraca węzeł efektu (np. do obrócenia).
static func once(parent: Node, texture: Texture2D, frames: int, fps: float, at: Vector2, anchor: Vector2,
		z := 20, size := 1.0) -> Sprite2D:
	var fx := Sprite2D.new()
	fx.texture = texture
	fx.hframes = frames
	fx.centered = false
	fx.offset = -anchor
	fx.z_index = z
	fx.scale = Vector2.ONE * size
	parent.add_child(fx)
	fx.global_position = at
	var key := texture.get_instance_id()
	_live[key] = _live.get(key, 0) + 1
	fx.tree_exiting.connect(func() -> void: _live[key] = _live.get(key, 1) - 1)
	var tween := fx.create_tween()
	tween.tween_property(fx, "frame", frames - 1, (frames - 1) / fps).from(0)
	tween.tween_interval(1.0 / fps)
	tween.tween_callback(fx.queue_free)
	return fx


## Zapętlony arkusz (aura, smuga) jako dziecko `parent` w jego współrzędnych `at`; trwa, aż ktoś go usunie.
static func loop(parent: Node, texture: Texture2D, frames: int, fps: float, at: Vector2, anchor: Vector2,
		z := 0, size := 1.0) -> Sprite2D:
	var fx := Sprite2D.new()
	fx.texture = texture
	fx.hframes = frames
	fx.centered = false
	fx.offset = -anchor
	fx.z_index = z
	fx.scale = Vector2.ONE * size
	fx.position = at
	parent.add_child(fx)
	var tween := fx.create_tween().set_loops()
	tween.tween_property(fx, "frame", frames - 1, (frames - 1) / fps).from(0)
	tween.tween_interval(1.0 / fps)
	return fx
