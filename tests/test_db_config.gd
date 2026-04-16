extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
    db = SQLiteDatabase.new()
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("ref", TYPE_INT, null, false, false, false, false)
    db.create_table("config", [col1, col2]).execute([])

func _after_each() -> void:
    if db:
        db.get_sqlite().close()
        db = null

func test_db_config_mappings() -> void:
    # SQLITE_DBCONFIG_DEFENSIVE = 1010
    var defensive_op = 1010
    
    # 1. Check Default State
    var initial_defensive = db.get_db_config(defensive_op)
    assert_eq(initial_defensive, 0, "Defensive mode should be disabled natively by default")
    
    # 2. Toggle Configuration Natively
    var success = db.set_db_config(defensive_op, 1)
    assert_true(success, "Configuration toggle evaluates safely onto the PRAGMA wrapper")
    
    # 3. Read Verification
    var modified_defensive = db.get_db_config(defensive_op)
    assert_eq(modified_defensive, 1, "Native defensive constraint actively overridden by custom wrapper!")

func test_foreign_keys_pragma() -> void:
    # 1. Enable Foreign keys seamlessly
    db.set_foreign_keys_enabled(true)
    
    # FKEY is disabled by default natively. In tests memory, FKEY enforcement pragma executes quietly but enforces constraints. 
    # Let's read PRAGMA foreign_keys
    var query = db.create_query("PRAGMA foreign_keys;")
    var res = query.execute([]).get_result()
    assert_eq(res[0]["foreign_keys"], 1, "Godot helper function seamlessly evaluated raw PRAGMA onto DB context!")
    
    db.set_foreign_keys_enabled(false)
    var query_off = db.create_query("PRAGMA foreign_keys;")
    var res_off = query_off.execute([]).get_result()
    assert_eq(res_off[0]["foreign_keys"], 0, "Helper method toggled pragma effectively natively off")
