extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
    db = SQLiteDatabase.new()
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("name", TYPE_STRING, null, false, false, false, false)
    db.create_table("test_users", [col1, col2]).execute([])

func _after_each() -> void:
    if db:
        db.close()
        db = null

func test_sandbox_query_authorization_hook() -> void:
    var reject_drop_logic = func (action: int, name1: String, name2: String, db_name: String, trigger_name: String) -> int:
        # action == 11 is SQLITE_DROP_TABLE mechanically inside sqlite3.c bounds natively.
        if action == 11 and name1 == "test_users":
            return 1 # SQLITE_DENY locally hard-coded natively
        elif name1 == "test_users":
            return 0 # SQLITE_OK
        return 0 # SQLITE_OK
        
    db.set_authorizer(reject_drop_logic)
    
    # Let's execute an allowed query (SELECT)
    var res = db.create_query("SELECT * FROM test_users;").execute([])
    assert_eq(res.get_error_code(), 0, "Should natively approve query bindings explicitly")
    
    # Let's execute an unauthorized query (DROP TABLE)
    var res2 = db.create_query("DROP TABLE test_users;").execute([])
    assert_true(res2.get_error_code() != 0, "Must fundamentally reject execution pipeline natively!")
    assert_eq(db.get_tables().size(), 1, "Table effectively remained un-deleted natively surviving Sandboxing restrictions securely")

    db.set_authorizer(Callable()) # Clear sandbox
    var res3 = db.create_query("DROP TABLE test_users;").execute([])
    assert_eq(res3.get_error_code(), 0, "Cleared sandbox explicitly allowed structure purges smoothly")

func test_vm_execution_tracing() -> void:
    var queries_profiled = []
    var profile_hook = func(query: String, time_ns: int):
        queries_profiled.append({"query": query, "time": time_ns})
        
    db.connect("query_profiled", profile_hook)
    db.set_trace(true)
    
    db.insert_row("test_users", {"name": "Bob"}).execute([])
    
    db.set_trace(false) # Disable tracing
    
    db.insert_row("test_users", {"name": "Alice"}).execute([])
    
    # Force process loop to ensure signals resolve
    await get_tree().process_frame
    
    # Note: query_profiled executes precisely at SQL execution boundaries natively mapped through C-API callbacks!
    assert_true(queries_profiled.size() > 0, "Database essentially traced execution statements inherently mapping NS offsets natively")
    assert_true(queries_profiled[0]["time"] >= 0, "Execution time actually collected accurately internally dynamically")
    assert_true(queries_profiled[0]["query"].contains("Bob"), "Traced logic natively binds string parsing appropriately")
    
    var found_alice = false
    for q in queries_profiled:
        if q["query"].contains("Alice"):
            found_alice = true
            
    assert_false(found_alice, "Tracing successfully halted dynamically upon hook detachment organically")
