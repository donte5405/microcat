extends RichTextLabel


func _init():
	text = ""


func _on_Input_TapeIssued(_tape: String):
	text += _tape + "\n"


func CopyTape() -> void:
	OS.clipboard = str("```\n", text, "```")
