extends RichTextLabel


var _currentLine := 0
var _currentLines := [ "" ]


func _on_Formatter_Formatted(_text):
	_currentLines[_currentLine] = _text
	_Render()


func _on_Formatter_LineAdded(_index):
	_currentLine = _index
	while _currentLines.size() <= _index:
		_currentLines.append("")
	_Render()


func _on_Formatter_LineRemoved(_index):
	_currentLine = _index - 1
	while _currentLines.size() > _currentLine + 1:
		_currentLines.pop_back()
	_Render()


func _Render():
	text = "\n".join(_currentLines)


func _ready():
	_Render()
