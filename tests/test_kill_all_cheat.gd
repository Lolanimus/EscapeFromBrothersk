extends SceneTree

## Typing "qwer" during any level kills every policeman in it and opens the exit.

const LEVEL_PATHS: Array[String] = [
	"res://scenes/level_1.tscn",
	"res://scenes/level_2.tscn",
	"res://scenes/level_3.tscn",
]

var _failures := 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	for path in LEVEL_PATHS:
		await _test_cheat_kills_every_policeman(path)
	await _test_other_typing_kills_no_one()
	if _failures == 0:
		print("PASS: all kill-all cheat tests passed")
	else:
		push_error("FAIL: %d kill-all cheat test(s) failed" % _failures)
	quit(_failures)


func _test_cheat_kills_every_policeman(path: String) -> void:
	var level := await _start(path)
	var police := _police(level)
	_type("qwer")
	await physics_frame
	await physics_frame
	_expect(police.size() > 0 and police.all(func(node: Node) -> bool: return (node as Enemy).life_state == &"dead"),
		"typing qwer kills all %d policemen in %s" % [police.size(), path.get_file()])
	await _free(level)


func _test_other_typing_kills_no_one() -> void:
	var level := await _start(LEVEL_PATHS[0])
	_type("qwe rqwr")
	await physics_frame
	_expect(_police(level).all(func(node: Node) -> bool: return (node as Enemy).life_state == &"living"),
		"typing anything other than qwer in a row kills no one")
	await _free(level)


func _start(path: String) -> Node:
	var level := (load(path) as PackedScene).instantiate()
	root.add_child(level)
	current_scene = level
	await process_frame
	for policeman in _police(level):
		(policeman as Enemy).process_mode = Node.PROCESS_MODE_DISABLED
	return level


func _type(text: String) -> void:
	for character in text:
		var key := InputEventKey.new()
		key.pressed = true
		key.unicode = character.unicode_at(0)
		root.push_input(key)


func _police(level: Node) -> Array[Node]:
	return get_nodes_in_group("police").filter(func(node: Node) -> bool: return level.is_ancestor_of(node))


func _free(level: Node) -> void:
	level.queue_free()
	await process_frame


func _expect(condition: bool, description: String) -> void:
	if condition:
		print("PASS: " + description)
	else:
		_failures += 1
		push_error("FAIL: " + description)
