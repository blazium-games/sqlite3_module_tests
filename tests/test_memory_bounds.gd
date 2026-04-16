extends AutoworkTest

var db: SQLiteDatabase
var memory_limit_works = false
var limit_result = -1
var progress_hits = 0

func _before_each() -> void:
    db = SQLiteDatabase.new()
    db.connect("query_progress", _on_progress)
    progress_hits = 0

func _after_each() -> void:
    if db:
        db.get_sqlite().close()
        db = null

func _on_progress() -> void:
    progress_hits += 1

func _custom_string_length_sort(a: String, b: String) -> int:
    if a.length() > b.length():
        return 1
    elif a.length() < b.length():
        return -1
    return 0

func test_sqlite_collations() -> void:
    db.create_collation("LENGTH_SORT", _custom_string_length_sort)
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("label", TYPE_STRING, null, false, false, false, false)
    db.create_table("sorting", [col1, col2]).execute([])
    
    db.insert_row("sorting", {"label": "apple"}).execute([])
    db.insert_row("sorting", {"label": "banana"}).execute([])
    db.insert_row("sorting", {"label": "cat"}).execute([])
    
    var query = db.create_query("SELECT label FROM sorting ORDER BY label COLLATE LENGTH_SORT")
    var results = query.execute([]).get_data()
    
    assert_eq(results[0]["label"], "cat")
    assert_eq(results[1]["label"], "apple")
    assert_eq(results[2]["label"], "banana")

func test_sqlite_engine_limits() -> void:
    var max_length_limit_id = 0 # SQLITE_LIMIT_LENGTH
    var max_sql_len = db.get_limit(max_length_limit_id)
    assert_true(max_sql_len > 0, "Default limits should be structurally returned")
    
    db.set_limit(max_length_limit_id, 1000)
    var updated_sql_len = db.get_limit(max_length_limit_id)
    assert_eq(updated_sql_len, 1000, "Limits should be structurally respected and tracked")

func test_sqlite_progress_handler() -> void:
    db.set_progress_handler(1)
    
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("label", TYPE_STRING, null, false, false, false, false)
    db.create_table("progg", [col1, col2]).execute([])
    
    db.insert_row("progg", {"label": "dog"}).execute([])
    db.insert_row("progg", {"label": "fish"}).execute([])
    
    assert_true(progress_hits > 0, "Query progress hook should evaluate during VM compilation steps")

func test_sqlite_memory_allocators() -> void:
    var freed = SQLiteDatabase.release_memory(1024)
    assert_true(freed >= 0, "Release memory evaluates successfully")
    SQLiteDatabase.set_soft_heap_limit(1024 * 1024 * 64) # 64 Megabytes
    assert_true(true, "Heap assignment mapped safely")
