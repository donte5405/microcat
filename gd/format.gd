extends Node

# TODO: Learn how Claude wrote this and rewrite.


signal Formatted(_text)
signal LineAdded(_index)
signal LineRemoved(_index)

var _CurrentLines := [ [] ]

var _ObservingIndex := 0
var _ObservingLines := [ [] ]

var _TrailingWordRegex := _CompileRegex("[\\w'\\-]+[^\\w\\s]*$")
var _TrailingNumberRegex := _CompileRegex("(\\d[\\d,]*)(\\.\\d+)?$")
var _TrailingLettersRegex := _CompileRegex("[A-Za-z]+$")


class Sequence extends Reference:
	const BEL := char(7)

	const CAP_NONE := 0
	const CAP_LOWER := 1
	const CAP_FRONT := 2
	const CAP_ALL := 3

	var Text := ""
	var Token := ""
	var Kind := "text"
	var Glue := false
	var Carry := false
	var CapLevel := 0
	var JoinLeft := false
	var JoinRight := false
	var OrthoAware := false
	var SubSequences := []


	func BE(_name) -> String:
		return str(BEL, _name, BEL)


	func Tokenize(_token: String) -> void:
		Token = _token

		if _token.empty():
			return

		if _token.length() > 1 and _token[0] == "=":
			var _isLetter: bool = _token[1].to_lower() != _token[1].to_upper()

			if _isLetter:
				match _token.to_lower():
					"=retro_insert_space", "=retrospective_insert_space":
						_AddSubSequence("retro_space", "?")
					"=retro_delete_space", "=retrospective_delete_space":
						_AddSubSequence("retro_space", "!")
				return

		_token = _token.replace("\\{", BE(0))
		_token = _token.replace("\\}", BE(1))

		var _i := 0
		var _buffer := ""
		var _insideBraces := false

		while _i <= _token.length():
			var _character := ""
			if _i < _token.length():
				_character = _token.substr(_i, 1)

			var _isEscape := _character == "\\" and _i + 1 < _token.length()
			var _isEndOfToken := _character == ""
			var _isOpeningBrace := _character == "{" and !_insideBraces
			var _isClosingBrace := _character == "}" and _insideBraces

			if _isEscape:
				_i += 1
				var _escaped: String = _token[_i]

				if _escaped == "n":
					_buffer += "\n"
				elif _escaped == "t":
					_buffer += "\t"
				else:
					_buffer += _escaped

			elif _isEndOfToken or _isOpeningBrace or _isClosingBrace:
				_buffer = _buffer.replace(BE(0), "{")
				_buffer = _buffer.replace(BE(1), "}")

				if _isClosingBrace:
					_ParseBraceTokens(_buffer)
				else:
					while _buffer.begins_with(" "):
						_buffer = _buffer.right(1)

					while _buffer.ends_with(" "):
						_buffer = _buffer.left(_buffer.length() - 1)

					if !_buffer.empty():
						_AddSubSequence("text", _buffer)

				_buffer = ""
				_insideBraces = _isOpeningBrace

			else:
				_buffer += _character

			_i += 1

		var _isNumber := Token.is_valid_integer()

		if _isNumber:
			var _hasSign: bool = Token[0] == "+" or Token[0] == "-"

			if !_hasSign:
				for _part in SubSequences:
					_part.Glue = true


	func _AddSubSequence(_kind: String, _text: String):
		var _part = get_script().new()
		_part.Kind = _kind
		_part.Text = _text
		SubSequences.push_back(_part)
		return _part


	func _ParseBraceTokens(_body: String) -> void:
		if _body.length() > 1 and _body[0] == ":":
			var _pieces := _body.right(1).split(":", true, 1)
			var _command: String = _pieces[0].to_lower()

			var _argument := ""
			if _pieces.size() > 1:
				_argument = _pieces[1]

			match _command:
				"attach":
					if _pieces.size() == 1:
						_body = "^"
					elif _argument.begins_with("^") or _argument.ends_with("^"):
						_body = _argument
					else:
						_body = str("^", _argument, "^")

				"glue":
					_body = "&" + _argument

				"stop", "comma":
					_body = _argument

				"case", "retro_case":
					var _caseName := _argument.to_lower()

					if _caseName == "cap_first_word":
						_body = "-|"
					elif _caseName == "lower_first_char":
						_body = ">"
					elif _caseName == "upper_first_word":
						_body = "<"
					else:
						return

					if _command == "retro_case":
						_body = "*" + _body

				"retro_currency":
					_body = str("*(", _argument, ")")

				"if_next_matches":
					_body = "=" + _argument

				"mode":
					_body = "mode:" + _argument

				_:
					return

		var _lowerBody := _body.to_lower()

		var _isShortcut := _body.begins_with("#")
		var _isPloverCommand := _lowerBody.begins_with("plover:")
		var _isStrokeOperator := _body == "$" or _body == "*" or _body == "*+"

		if _isShortcut or _isPloverCommand or _isStrokeOperator:
			return

		if _body.empty():
			_AddSubSequence("cancel", "")

		elif _body == "." or _body == "?" or _body == "!":
			var _ending = _AddSubSequence("text", _body)
			_ending.JoinLeft = true

			var _capitalize = _AddSubSequence("case", "")
			_capitalize.CapLevel = CAP_FRONT

		elif _body == "," or _body == ":" or _body == ";":
			var _punctuation = _AddSubSequence("text", _body)
			_punctuation.JoinLeft = true

		elif _body == "-|":
			var _capFront = _AddSubSequence("case", "")
			_capFront.CapLevel = CAP_FRONT

		elif _body == ">":
			var _capLower = _AddSubSequence("case", "")
			_capLower.CapLevel = CAP_LOWER

		elif _body == "<":
			var _capAll = _AddSubSequence("case", "")
			_capAll.CapLevel = CAP_ALL

		elif _body == "*-|":
			var _retroFront = _AddSubSequence("retro_case", "")
			_retroFront.CapLevel = CAP_FRONT

		elif _body == "*>":
			var _retroLower = _AddSubSequence("retro_case", "")
			_retroLower.CapLevel = CAP_LOWER

		elif _body == "*<":
			var _retroAll = _AddSubSequence("retro_case", "")
			_retroAll.CapLevel = CAP_ALL

		elif _body == "*?" or _body == "*!":
			var _symbol := _body.right(1)
			_AddSubSequence("retro_space", _symbol)

		elif _body.begins_with("*(") and _body.ends_with(")"):
			var _currencyFormat := _body.substr(2, _body.length() - 3)
			_AddSubSequence("currency", _currencyFormat)

		elif _lowerBody.begins_with("mode:"):
			var _modeName := _body.right(5)
			_AddSubSequence("mode", _modeName)

		elif _body.begins_with("="):
			var _lookaheadRule := _body.right(1)
			_AddSubSequence("lookahead", _lookaheadRule)

		elif _body.begins_with("&"):
			var _glued = _AddSubSequence("text", _body.right(1))
			_glued.Glue = true

		else:
			var _carry := false
			var _joinLeft := false
			var _joinRight := false

			if _body.begins_with("^~|"):
				_carry = true
				_joinLeft = true
				_body = _body.right(3)

			elif _body.begins_with("~|"):
				_carry = true
				_body = _body.right(2)

			elif _body.begins_with("^"):
				_joinLeft = true
				_joinRight = _body == "^"
				_body = _body.right(1)

			if _body.ends_with("^"):
				_joinRight = true
				_body = _body.left(_body.length() - 1)

			var _part = _AddSubSequence("text", _body)
			_part.Carry = _carry
			_part.JoinLeft = _joinLeft
			_part.JoinRight = _joinRight

			if _joinLeft and !_carry and !_body.empty():
				var _startsWithLetter: bool = _body[0].to_lower() != _body[0].to_upper()
				_part.OrthoAware = _startsWithLetter


	func _init(_token: String = "") -> void:
		Tokenize(_token)


static func _CompileRegex(_pattern: String) -> RegEx:
	var _regex := RegEx.new()
	if _regex.compile(_pattern) != OK:
		return null
	return _regex


func SetLines(_translatedLines: Array) -> void:
	var _lineCount := _translatedLines.size()
	_ObservingLines = _translatedLines
	_ObservingIndex = _lineCount - 1

	while _CurrentLines.size() < _lineCount:
		emit_signal("LineAdded", _CurrentLines.size())
		_CurrentLines.push_back([])

	while _CurrentLines.size() > _lineCount:
		_CurrentLines.pop_back()
		emit_signal("LineRemoved", _CurrentLines.size())


func _Render(_sequences: Array) -> String:
	var _output := ""
	var _space := " "
	var _mode := ""
	var _capLevel := 0
	var _skipNextSpace := true
	var _previousIsGlue := false
	var _lastTextStart := 0
	var _lookaheads := []
	var _regex := RegEx.new()

	for _sequence in _sequences:
		var _sequenceStart := -1

		for _part in _sequence.SubSequences:
			match _part.Kind:
				"case":
					_capLevel = _part.CapLevel

				"cancel":
					_capLevel = Sequence.CAP_NONE
					_skipNextSpace = false
					_previousIsGlue = false

				"mode":
					var _modeName: String = _part.Text.to_lower()

					if _modeName.begins_with("set_space:"):
						_space = _part.Text.right(10)
					elif _modeName == "reset_space":
						_space = " "
					elif _modeName == "reset_case":
						_mode = ""
					elif _modeName == "caps" or _modeName == "title" or _modeName == "lower":
						_mode = _modeName
					elif _modeName == "camel":
						_mode = "title"
						_space = ""
					elif _modeName == "snake":
						_space = "_"

				"retro_space":
					var _hasSpace := false
					if !_space.empty():
						_hasSpace = _output.substr(_lastTextStart, _space.length()) == _space

					if _part.Text == "!" and _hasSpace:
						_output.erase(_lastTextStart, _space.length())
					elif _part.Text == "?" and !_hasSpace and _lastTextStart > 0:
						_output = _output.insert(_lastTextStart, _space)

				"retro_case":
					var _found := _TrailingWordRegex.search(_output)

					if _found:
						var _word := _found.get_string()

						if _part.CapLevel == Sequence.CAP_ALL:
							_word = _word.to_upper()
						elif _part.CapLevel == Sequence.CAP_FRONT:
							_word = _word.left(1).to_upper() + _word.right(1)
						else:
							_word = _word.left(1).to_lower() + _word.right(1)

						var _textBefore := _output.left(_found.get_start())
						_output = _textBefore + _word

				"currency":
					var _found := _TrailingNumberRegex.search(_output)
					var _placeholder: int = _part.Text.find("c")

					if _found and _placeholder >= 0:
						var _number := _found.get_string().replace(",", "")
						var _decimals := ""

						if "." in _number:
							_number = "%.2f" % float(_number)
							var _dot := _number.find(".")
							_decimals = _number.right(_dot)
							_number = _number.left(_dot)

						var _commaPosition := _number.length() - 3
						while _commaPosition > 0:
							_number = _number.insert(_commaPosition, ",")
							_commaPosition -= 3

						var _textBefore := _output.left(_found.get_start())
						var _symbolBefore: String = _part.Text.left(_placeholder)
						var _symbolAfter: String = _part.Text.right(_placeholder + 1)
						_output = str(_textBefore, _symbolBefore, _number, _decimals, _symbolAfter)

				"text", "lookahead":
					var _isText: bool = _part.Kind == "text"
					var _text: String = _part.Text

					if _isText and _text.empty():
						if _part.JoinLeft or _part.JoinRight:
							_skipNextSpace = true
						continue

					if _isText and !_part.Carry:
						if _mode == "caps":
							_text = _text.to_upper()

						elif _mode == "lower":
							_text = _text.to_lower()

						elif _mode == "title":
							var _words: Array = Array(_text.split(" "))

							var _firstIndex := 0
							if _part.JoinLeft:
								_firstIndex = 1

							for _i in range(_firstIndex, _words.size()):
								var _word: String = _words[_i]
								_words[_i] = _word.left(1).to_upper() + _word.right(1)

							_text = PoolStringArray(_words).join(" ")

						if _capLevel == Sequence.CAP_FRONT:
							_text = _text.left(1).to_upper() + _text.right(1)

						elif _capLevel == Sequence.CAP_LOWER:
							_text = _text.left(1).to_lower() + _text.right(1)

						elif _capLevel == Sequence.CAP_ALL:
							var _wordEnd := _text.find(" ")
							if _wordEnd < 0:
								_wordEnd = _text.length()

							var _firstWord := _text.left(_wordEnd).to_upper()
							var _remainder := _text.right(_wordEnd)
							_text = _firstWord + _remainder

						_text = _text.replace(" ", _space)

					if _sequenceStart < 0:
						_sequenceStart = _output.length()

					var _needsSpace := true
					if _skipNextSpace:
						_needsSpace = false
					elif _part.JoinLeft:
						_needsSpace = false
					elif _part.Glue and _previousIsGlue:
						_needsSpace = false

					if _needsSpace:
						_output += _space

					if !_isText:
						var _marker := str(Sequence.BEL, _lookaheads.size(), Sequence.BEL)
						var _entry := [_marker, _part.Text, _capLevel, _mode]
						_lookaheads.push_back(_entry)
						_text = _marker

					elif _part.OrthoAware:
						var _found := _TrailingLettersRegex.search(_output)

						if _found:
							_output = _output.left(_found.get_start())
							_text = Orthography.Process(_found.get_string(), _text)

					_output += _text
					_skipNextSpace = _part.JoinRight
					_previousIsGlue = _part.Glue

					if !_part.Carry:
						_capLevel = Sequence.CAP_NONE

		if _sequenceStart >= 0:
			_lastTextStart = _sequenceStart

	for _i in range(_lookaheads.size() - 1, -1, -1):
		var _entry: Array = _lookaheads[_i]
		var _marker: String = _entry[0]
		var _rule: String = _entry[1]
		var _savedCapLevel: int = _entry[2]
		var _savedMode: String = _entry[3]

		var _options: PoolStringArray = _rule.split("/")
		var _word := ""

		if _options.size() == 3:
			var _pattern: String = "^(?:" + _options[0] + ")"
			var _afterStart := _output.find(_marker) + _marker.length()
			var _textAfter := _output.right(_afterStart).strip_edges()

			_word = _options[2]
			if _regex.compile(_pattern) == OK:
				if _regex.search(_textAfter) != null:
					_word = _options[1]

		if _savedMode == "caps" or _savedCapLevel == Sequence.CAP_ALL:
			_word = _word.to_upper()
		elif _savedMode == "title" or _savedCapLevel == Sequence.CAP_FRONT:
			_word = _word.left(1).to_upper() + _word.right(1)

		_output = _output.replace(_marker, _word)

	return _output


func _process(_delta: float):
	if _ObservingLines.empty():
		return

	var _current: Array = _CurrentLines[_ObservingIndex]
	var _observing: Array = _ObservingLines[_ObservingIndex]

	var _isStale := _current.size() > _observing.size()
	var _sharedCount := int(min(_current.size(), _observing.size()))

	for _i in range(_sharedCount):
		if _current[_i].Token != _observing[_i]:
			_isStale = true
			break

	if _isStale:
		_current.pop_back()

	elif _current.size() < _observing.size():
		var _nextToken = _observing[_current.size()]
		var _newSequence = Sequence.new(_nextToken)
		_current.push_back(_newSequence)

	else:
		return

	var _text := _Render(_current)
	emit_signal("Formatted", _text)
