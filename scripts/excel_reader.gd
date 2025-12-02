extends Node
class_name ExcelReader

var worksheet: Dictionary

func _init(file_path: String) -> void:
	if not FileAccess.file_exists(file_path):
		push_error(["No such file or directory", file_path])
		return
	var shared_string: Array
	var zip = ZIPReader.new()
	zip.open(file_path)
	var parser_shared_string = XMLParser.new()
	parser_shared_string.open_buffer(zip.read_file('xl/sharedStrings.xml'))
	while parser_shared_string.read() != ERR_FILE_EOF:
		if parser_shared_string.get_node_type() == XMLParser.NODE_ELEMENT and parser_shared_string.get_node_name() == 't':
			parser_shared_string.read()
			if parser_shared_string.get_node_type() == XMLParser.NODE_TEXT:
				shared_string.append(parser_shared_string.get_node_data())
			else:
				shared_string.append('')
	for file in zip.get_files():
		if file.begins_with('xl/worksheets'):
			var sheet = file.get_file().get_basename()
			worksheet[sheet] = {'max_row': 0}
			var parser = XMLParser.new()
			parser.open_buffer(zip.read_file(file))
			var err: Error = parser.read()
			while err != ERR_FILE_EOF:
				if parser.get_node_type() == XMLParser.NODE_ELEMENT and parser.get_node_name() == 'c':
					var attributes_dict: Dictionary
					for idx in range(parser.get_attribute_count()):
						attributes_dict[parser.get_attribute_name(idx)] = parser.get_attribute_value(idx)
					err = parser.read()
					if parser.get_node_type() == XMLParser.NODE_ELEMENT and parser.get_node_name() == 'v':
						parser.read()
						if parser.get_node_type() == XMLParser.NODE_TEXT:
							if attributes_dict.get('t'):
								worksheet[sheet][attributes_dict['r']] = shared_string[int(parser.get_node_data())]
							else:
								worksheet[sheet][attributes_dict['r']] = parser.get_node_data()
					else:
						continue
				elif parser.get_node_type() == XMLParser.NODE_ELEMENT and parser.get_node_name() == 'dimension':
					for idx in range(parser.get_attribute_count()):
						if parser.get_attribute_name(idx) == 'ref':
							var end = parser.get_attribute_value(idx).split(":")[1]
							var regex = RegEx.new()
							regex.compile('\\d+')
							var result = regex.search(end)
							if result:
								worksheet[sheet]['max_row'] = int(result.get_string())
				err = parser.read()
