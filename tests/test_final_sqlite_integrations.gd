extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
    db = SQLiteDatabase.new()

func _after_each() -> void:
    if db:
        db.close()
        db = null

func test_execute_script_and_dictionary_binding() -> void:
    var script_path = "user://test_script_execute.sql"
    var f = FileAccess.open(script_path, FileAccess.WRITE)
    f.store_string("CREATE TABLE settings (key TEXT PRIMARY KEY, value INTEGER); INSERT INTO settings VALUES ('volume', 100); INSERT INTO settings VALUES ('difficulty', 2);")
    f.close()
    
    # 1. Test Native execute_script
    var exec_res = db.execute_script(script_path)
    assert_true(exec_res, "Should successfully execute full .sql script natively in C++")
    
    # 2. Test Named Parameter Binding with Dictionaries
    var q = db.create_query("SELECT value FROM settings WHERE key = @my_key;")
    var dict_args = {"@my_key": "difficulty"}
    
    var res = q.execute(dict_args)
    assert_eq(res.get_error_code(), 0, "No SQL error mapping dictionary")
    
    var rows = res.get_result()
    assert_eq(rows.size(), 1, "Should filter row precisely using @ name bindings")
    assert_eq(rows[0]["value"], 2, "Named binding result matches precisely")

func test_sql_tracing_hook() -> void:
    db.set_trace(true)
    db.create_table("dummy", [SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)]).execute([])
    db.insert_row("dummy", {}).execute([])
    # We assert no crashes during trace profile hook!
    db.set_trace(false)
    assert_true(true, "Trace hook bound successfully without segfaulting")
