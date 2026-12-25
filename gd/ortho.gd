class_name Orthography


static func Process(_word: String, _suffix: String) -> String:
	var _rules := [
		{"word": "[^aeiou]y$", "suffix": "^s$", "cut": 1, "add": "ie"},
		{"word": "(s|x|z|ch|sh)$", "suffix": "^s$", "cut": 0, "add": "e"},
		{"word": "ie$", "suffix": "^ing$", "cut": 2, "add": "y"},
		{"word": "[^aeiou]y$", "suffix": "^[^i']", "cut": 1, "add": "i"},
		{"word": "e$", "suffix": "^e", "cut": 1, "add": ""},
		{"word": "[cg]e$", "suffix": "^[ao]", "cut": 0, "add": ""},
		{"word": "([^aeiouy]|u)e$", "suffix": "^[aeiouy]", "cut": 1, "add": ""},
		{"word": "^([^aeiou]*|[^aeiou]*qu)[aeiou][bdgklmnprt]$", "suffix": "^[aeiouy]", "cut": 0, "add": "*"},
	]
	var _regex := RegEx.new()

	for _rule in _rules:
		_regex.compile("(?i)" + _rule["word"])
		if !_regex.search(_word):
			continue

		_regex.compile("(?i)" + _rule["suffix"])
		if !_regex.search(_suffix):
			continue

		var _lettersToAdd: String = _rule["add"]

		if _lettersToAdd == "*":
			_lettersToAdd = _word.right(_word.length() - 1)

		var _isAllCaps := _word == _word.to_upper() and _word.length() > 1
		if _isAllCaps:
			_lettersToAdd = _lettersToAdd.to_upper()

		var _lengthToKeep: int = _word.length() - _rule["cut"]
		var _stem := _word.left(_lengthToKeep)
		return _stem + _lettersToAdd + _suffix

	return _word + _suffix
