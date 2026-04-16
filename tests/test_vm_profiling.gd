extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
    db = SQLiteDatabase.new()
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("indexed_val", TYPE_INT, null, false, false, false, false)
    var col3 = SQLiteColumnSchema.create("unindexed_val", TYPE_INT, null, false, false, false, false)
    db.create_table("profiler", [col1, col2, col3]).execute([])

func _after_each() -> void:
    if db:
        db.get_sqlite().close()
        db = null

func test_global_memory_diagnostics() -> void:
    var SQLITE_STATUS_MEMORY_USED = 0
    var memory_used = SQLiteDatabase.get_global_status(SQLITE_STATUS_MEMORY_USED, false)
    assert_true(memory_used > 0, "SQLite global statuses correctly return numeric profiling")

func test_database_diagnostics() -> void:
    var SQLITE_DBSTATUS_CACHE_USED = 1
    var cache_used = db.get_db_status(SQLITE_DBSTATUS_CACHE_USED)
    assert_true(cache_used >= 0, "Resource layer intercepts SQLite3 db level metrics")

func test_statement_profiling_diagnostics() -> void:
    # 1. Load data
    for i in range(100):
        db.insert_row("profiler", {"indexed_val": i, "unindexed_val": i}).execute([])
        
    db.create_index("idx_prof", "profiler", ["indexed_val"]).execute([])
    
    # 2. Run query leveraging index natively
    var indexed_query = db.create_query("SELECT id FROM profiler WHERE indexed_val = 50")
    indexed_query.execute([])
    var SQLITE_STMTSTATUS_FULLSCAN_STEP = 1
    
    # Check that Fullscan was absolutely skipped
    var indexed_fullscans = indexed_query.get_stmt_status(SQLITE_STMTSTATUS_FULLSCAN_STEP)
    assert_eq(indexed_fullscans, 0, "Indexed lookup skipped fullscan entirely")

    # 3. Run query missing index
    var unindexed_query = db.create_query("SELECT id FROM profiler WHERE unindexed_val = 50")
    unindexed_query.execute([])
    
    # Check that Fullscans were made
    var unindexed_fullscans = unindexed_query.get_stmt_status(SQLITE_STMTSTATUS_FULLSCAN_STEP)
    assert_true(unindexed_fullscans > 0, "Unindexed lookup was correctly traced by SQLite Query Profiler reporting a fullscan evaluation!")
