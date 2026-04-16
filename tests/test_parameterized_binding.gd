extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("val", TYPE_STRING, null, false, false, false, false)
	db.create_table("binding_test", [col1, col2]).execute([])

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_parameterized_binding() -> void:
	# Raw array binding correctly executes securely
	var insert_query = db.create_query("INSERT INTO binding_test (val) VALUES (?)")
	insert_query.execute(["first"])
	insert_query.execute(["second"])
	insert_query.execute(["third"])
	
	var res = db.select_rows("binding_test", "").execute([]).get_result()
	assert_eq(res.size(), 3)
	
	# Mismatched bindings failure (too few arguments)
	var fail_query = db.create_query("SELECT * FROM binding_test WHERE val = ? AND id = ?", ["first"])
	var fail_res = fail_query.execute([])
	# Should return an error because it expects 2, passed 1
	assert_ne(fail_res.get_error_code(), 0)
	assert_true(fail_res.get_error().contains("expected 2"))
