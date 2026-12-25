extends Node


signal Submitted()

var _Enabled := true

export var _TextPath: NodePath

export(Array, NodePath) var _RespectElements := []

onready var _Text: RichTextLabel = get_node(_TextPath)


func Enable():
	_Enabled = true


func Disable():
	_Enabled = false


func _Respect():
	for _path in _RespectElements:
		var _item: CanvasItem = get_node(_path)
		if _item.visible:
			print(_item.visible)
			return true
	return false


func Submitted():
	OS.window_minimized = true
	emit_signal("Submitted")


func _input(_e: InputEvent) -> void:
	if !_Enabled:
		return

	if _e.is_action_pressed("ui_accept"):
		if _Text.text:
			OS.clipboard = _Text.text
			PasteClipboard()
		Submitted()
		return
	
	if _e.is_action_pressed("ui_cancel"):
		if !_Respect():
			Submitted()


func PasteClipboard():
	yield(get_tree().create_timer(0.2), "timeout")
	OS.execute("xdotool", [ "key", "ctrl+v" ]) # TODO: make it more configurable.
