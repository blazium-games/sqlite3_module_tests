extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.get_sqlite().close()
		db = null

func test_syntax_error() -> void:
	var q = db.create_query("SELECT * FROM non_existent_table")
	var res = q.execute([])
	assert_ne(res.get_error_code(), 0, "Should have error code")
	assert_ne(res.get_error(), "", "Should output error message")

func test_raw_execute_query() -> void:
	var res = db.execute_query("CREATE TABLE raw (id INTEGER PRIMARY KEY);")
	assert_eq(res.get_error_code(), 0)
	
	var tbs = db.get_tables()
	assert_true(tbs.has("raw"))
