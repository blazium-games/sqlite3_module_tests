extends AutoworkTest

func test_node_creation_and_access() -> void:
	var sqlite_node = SQLite.new()
	var db = SQLiteDatabase.new()
	sqlite_node.set_database(db)
	
	assert_eq(sqlite_node.get_database(), db)
	
	db.create_table("dummy", [SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)]).execute([])
	var dict = db.get_tables()
	assert_true(dict.has("dummy"))
	
	sqlite_node.free()
