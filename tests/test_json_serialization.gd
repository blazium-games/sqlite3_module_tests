extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("c_str", TYPE_STRING, null, false, false, false, false)
	db.create_table("json_test", [col1, col2]).execute([])

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_json_methods() -> void:
	db.insert_row("json_test", {"c_str": "First"}).execute([])
	db.insert_row("json_test", {"c_str": "Second"}).execute([])
	
	# Test Export
	var exported: String = db.export_to_json("json_test")
	assert_not_null(exported)
	assert_true(exported.contains("First"))
	assert_true(exported.contains("Second"))
	
	# Test Import
	db.create_table("json_imported", [SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true), SQLiteColumnSchema.create("c_str", TYPE_STRING, null, false, false, false, false)]).execute([])
	var success: bool = db.import_from_json("json_imported", exported)
	assert_true(success)
	
	var sel_res = db.select_rows("json_imported", "").execute([]).get_result()
	assert_eq(sel_res.size(), 2)
	assert_eq(sel_res[1].c_str, "Second")
