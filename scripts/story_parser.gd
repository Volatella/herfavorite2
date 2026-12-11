class_name StoryParser
extends RefCounted
## Parses the plain-text .story format into a flat command list.
##
## Format summary (see story/README_FORMAT.md for the full reference):
##   # comment
##   @command positional args key=value
##   > narration
##   ~ an interior voice (thought)
##   Name: spoken line          Name[mood]: line with a portrait variant
##   @choice / * option / * ~locked option / @end
##   @walk ... / @at <distance> / @endwalk
##   @chapter Chapter One | The Storm

const PAGE_CHARS := 190

static func parse(text: String) -> Dictionary:
	var out: Array = []
	var chapters: Array = []
	var choice_stack: Array = []
	var walk = null
	var event = null
	var line_no := 0
	for raw in text.split("\n"):
		line_no += 1
		var line := raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		if line.begins_with("@walk"):
			walk = _cmd(line)
			walk["t"] = "walk"
			walk["events"] = []
			event = null
			continue
		if walk != null:
			if line.begins_with("@at"):
				event = {"at": float(line.substr(3).strip_edges()), "cmds": []}
				walk["events"].append(event)
				continue
			if line.begins_with("@endwalk"):
				out.append(walk)
				walk = null
				continue
			var target: Array = event["cmds"] if event != null else []
			if event == null:
				event = {"at": 0.0, "cmds": target}
				walk["events"].append(event)
			for c in _line(line):
				target.append(c)
			continue
		if line == "@choice":
			out.append({"t": "choice", "opts": []})
			choice_stack.append({"idx": out.size() - 1, "ends": [], "open": false})
			continue
		if line.begins_with("* ") and not choice_stack.is_empty():
			var st: Dictionary = choice_stack.back()
			if st["open"]:
				out.append({"t": "goto", "target": -1})
				st["ends"].append(out.size() - 1)
			var label := line.substr(2).strip_edges()
			var disabled := label.begins_with("~")
			if disabled:
				label = label.substr(1).strip_edges()
			out[st["idx"]]["opts"].append({"text": label, "disabled": disabled, "target": out.size()})
			st["open"] = true
			continue
		if line == "@end" and not choice_stack.is_empty():
			var st2: Dictionary = choice_stack.pop_back()
			if st2["open"]:
				out.append({"t": "goto", "target": -1})
				st2["ends"].append(out.size() - 1)
			for e in st2["ends"]:
				out[e]["target"] = out.size()
			continue
		if line.begins_with("@chapter"):
			var parts := line.substr(8).split("|")
			var num := parts[0].strip_edges()
			var title := parts[1].strip_edges() if parts.size() > 1 else ""
			chapters.append({"num": num, "title": title, "index": out.size()})
			out.append({"t": "chapter", "num": num, "title": title})
			continue
		for c in _line(line):
			out.append(c)
	return {"cmds": out, "chapters": chapters}


static func _line(line: String) -> Array:
	if line.begins_with("@"):
		return [_cmd(line)]
	if line.begins_with(">"):
		return _pages("", "", line.substr(1).strip_edges(), "narr")
	if line.begins_with("~"):
		return _pages("", "", line.substr(1).strip_edges(), "thought")
	var re := RegEx.new()
	re.compile("^([A-Za-z' .]+?)(?:\\[([a-z_]+)\\])?:\\s+(.*)$")
	var m := re.search(line)
	if m:
		return _pages(m.get_string(1), m.get_string(2), m.get_string(3), "say")
	return _pages("", "", line, "narr")


static func _cmd(line: String) -> Dictionary:
	var body := line.substr(1)
	var sp := body.find(" ")
	var name := body if sp < 0 else body.substr(0, sp)
	var rest := "" if sp < 0 else body.substr(sp + 1).strip_edges()
	var args: Array = []
	var kv: Dictionary = {}
	# quoted strings survive as one argument
	var re := RegEx.new()
	re.compile("\"([^\"]*)\"|(\\S+)")
	for m in re.search_all(rest):
		var tok := m.get_string(1) if m.get_string(1) != "" else m.get_string(2)
		if m.get_string(1) == "" and tok.find("=") > 0:
			var k := tok.substr(0, tok.find("="))
			kv[k] = tok.substr(tok.find("=") + 1)
		else:
			args.append(tok)
	return {"t": name, "args": args, "kv": kv, "rest": rest}


static func _pages(who: String, mood: String, text: String, kind: String) -> Array:
	var chunks: Array = []
	var plain_len := _strip_bb(text).length()
	if plain_len <= PAGE_CHARS:
		chunks.append(text)
	else:
		# split at sentence ends, packing sentences into pages
		var re := RegEx.new()
		re.compile("[^.!?]+[.!?]+[\"')\\]]*\\s*|[^.!?]+$")
		var cur := ""
		for m in re.search_all(text):
			var s := m.get_string()
			if cur != "" and _strip_bb(cur + s).length() > PAGE_CHARS:
				chunks.append(cur.strip_edges())
				cur = ""
			cur += s
		if cur.strip_edges() != "":
			chunks.append(cur.strip_edges())
	var res: Array = []
	for ch in chunks:
		res.append({"t": "say", "who": who.strip_edges(), "mood": mood, "text": ch, "kind": kind})
	return res


static func _strip_bb(s: String) -> String:
	var re := RegEx.new()
	re.compile("\\[[^\\]]*\\]")
	return re.sub(s, "", true)
