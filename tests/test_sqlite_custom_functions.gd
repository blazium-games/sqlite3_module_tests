extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
	db = SQLiteDatabase.new()

func _after_each() -> void:
	if db:
		db.close()
		db = null

func complex_godot_math(base_value: int, multiplier: float, label: String) -> String:
	var result = base_value * multiplier
	return label + ": " + str(result)

func test_callable_in_sqlite() -> void:
	db.create_function("calc_complex", 3, Callable(self, "complex_godot_math"))
	
	var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
	var col2 = SQLiteColumnSchema.create("base", TYPE_INT, null, false, false, true, false)
	var col3 = SQLiteColumnSchema.create("mult", TYPE_FLOAT, null, false, false, true, false)
	var col4 = SQLiteColumnSchema.create("label", TYPE_STRING, null, false, false, true, false)
	
	db.create_table("scores", [col1, col2, col3, col4]).execute([])
	
	db.insert_row("scores", {"base": 100, "mult": 1.5, "label": "PlayerA"}).execute([])
	db.insert_row("scores", {"base": 50, "mult": 2.0, "label": "PlayerB"}).execute([])
	
	var q = db.create_query("SELECT id, calc_complex(base, mult, label) AS generated_string FROM scores;")
	var res = q.execute([])
	assert_eq(res.get_error_code(), 0, "No SQL error invoking custom function")
	
	var rows = res.get_result()
	print("CUSTOM FUNCTION ROW 0: ", rows[0]["generated_string"])
	print("CUSTOM FUNCTION ROW 1: ", rows[1]["generated_string"])
	
	assert_eq(rows.size(), 2, "Should return 2 rows")
	
	assert_eq(rows[0]["generated_string"], "PlayerA: 150.0")
	assert_eq(rows[1]["generated_string"], "PlayerB: 100.0")
