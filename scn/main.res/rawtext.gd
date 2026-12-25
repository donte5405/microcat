extends Node


signal DirectTextSubmitted(_txt)


func SubmitText(_txt: String) -> void:
	emit_signal("DirectTextSubmitted", "|" + _txt + "|")
