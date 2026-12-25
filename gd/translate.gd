extends Node
class_name StrokeTranslator


const DIGITS := "12.3.4.50...6.7.8.9..."
const ORDER := "STKPWHRAO*EUFRPBLGTSDZ"

signal Translated(_lines)

var RecentlyTranslatedLines := [ [] ]

var _MaximumStrokeLength := 1
var _TranslationTable := {}


func SetMaximumStrokeLength(_len: int) -> void:
	_MaximumStrokeLength = _len


func SetTranslationTable(_table: Dictionary) -> void:
	_TranslationTable = _table


func Translate(_strokes: Array) -> Array:
	var _recentSize := _strokes.size()
	var _lastPos = _recentSize - 1
	while _recentSize > RecentlyTranslatedLines.size():
		RecentlyTranslatedLines.push_back([])
	while _recentSize < RecentlyTranslatedLines.size():
		RecentlyTranslatedLines.pop_back()
	_strokes = _strokes[_lastPos]

	var _totalStrokes := _strokes.size()
	var _translatedLines := []
	var _index := 0
	while _index < _totalStrokes:
		var _begin: String = _strokes[_index]
		if _begin.length() > 2 && _begin[0] == "|" && _begin[_begin.length() - 1] == "|":
			_translatedLines.push_back(_begin.substr(1, _begin.length() - 2))
			_index += 1
			continue
		var _currentLength := int(min(_MaximumStrokeLength, _totalStrokes - _index))
		var _foundWord = null
		var _key: String = _strokes[_index]
		for _i in range(_index + 1, _index + _currentLength):
			_key += "/" + _strokes[_i]
		while _currentLength > 0:
			_foundWord = TranslateStrokes(_key)
			if _foundWord:
				break
			_currentLength -= 1
			if _currentLength > 0:
				_key = _key.left(_key.length() - _strokes[_index + _currentLength].length() - 1)
		if _foundWord:
			_translatedLines.push_back(_foundWord)
			_index += _currentLength
		else:
			_translatedLines.push_back(_strokes[_index])
			_index += 1

	RecentlyTranslatedLines[_lastPos] = _translatedLines
	emit_signal("Translated", RecentlyTranslatedLines)
	return RecentlyTranslatedLines


func TranslateStrokes(_strokes: String):
	if _strokes.begins_with("#"):
		var _slice := _strokes.split("/")
		_slice[0] = _ConvertPloverStroke(_slice[0])
		return _TranslationTable.get(_strokes, _TranslationTable.get("/".join(_slice)))
	return _TranslationTable.get(_strokes)


func _ConvertPloverStroke(_stroke: String) -> String:
	var _result = ""
	var _position = 0
	var _hasDigit = false
	var _hasMiddle = false
	var _hasHyphen = false

	for i in range(1, _stroke.length()):
		var key = _stroke[i]
		if key == "-":
			if _position > 12:
				return _stroke
			_position = 12
			continue

		var index = ORDER.find(key, _position)
		if index == -1:
			return _stroke
		_position = index + 1

		if index >= 7 and index <= 11:
			_hasMiddle = true
		if index >= 12 and not _hasMiddle and not _hasHyphen:
			_result += "-"
			_hasHyphen = true

		if DIGITS[index] == ".":
			_result += key
		else:
			_result += DIGITS[index]
			_hasDigit = true

	if not _hasDigit:
		return _stroke
	return _result
