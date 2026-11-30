extends Node

## 菜单流程冒烟：Menu → 开始游戏 → Main → 返回菜单。
##
##   godot --headless --path . res://tests/Flow.tscn
##
## 检查器挂在 root 上，切换场景时不会被释放。

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Profile.manual_aim = false
	Profile.game_mode = 0
	var watcher := Node.new()
	watcher.name = "FlowWatcher"
	watcher.set_script(load("res://tests/FlowWatcher.gd"))
	get_tree().root.add_child.call_deferred(watcher)
	get_tree().change_scene_to_file.call_deferred("res://scenes/Menu.tscn")
