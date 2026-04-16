extends AutoworkTest

func test_node_forwarding() -> void:
	var node = SQLite.new()
	var db = SQLiteDatabase.new()
	node.set_database(db)
	
	var col = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	# Direct node mapping test
	var r = node.create_table("users", [col]).execute([])
	assert_eq(r.get_error_code(), 0)
	
	node.insert_row("users", {"id": 1}).execute([])
	var query = node.select_rows("users", "")
	var sel_res = query.execute([])
	var list = sel_res.get_result()
	
	assert_eq(list.size(), 1)
	assert_true(list[0].has("id"))
	
	var tables = node.get_tables()
	assert_true(tables.has("users"))
	
	node.free()
