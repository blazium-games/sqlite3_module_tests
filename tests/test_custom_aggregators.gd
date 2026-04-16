extends AutoworkTest

var db: SQLiteDatabase

func _before_each() -> void:
    db = SQLiteDatabase.new()
    var col1 = SQLiteColumnSchema.create("id", TYPE_INT, null, true, true, true, true)
    var col2 = SQLiteColumnSchema.create("price", TYPE_FLOAT, null, false, false, false, false)
    db.create_table("sales", [col1, col2]).execute([])

func _after_each() -> void:
    if db:
        db.close()
        db = null

func test_custom_aggregate_function_evaluation() -> void:
    # We will build a 'median' type logic, but simple sum explicitly isolated
    # Since Variant accumulates arrays cleanly!
    
    var step_logic = func (accumulated: Variant, value: Variant) -> Variant:
        var arr = [] if typeof(accumulated) == TYPE_NIL else accumulated as Array
        if typeof(value) == TYPE_FLOAT or typeof(value) == TYPE_INT:
            arr.append(value)
        return arr

    var final_logic = func (accumulated: Variant) -> float:
        if typeof(accumulated) == TYPE_NIL: return 0.0
        var arr = accumulated as Array
        if arr.size() == 0: return 0.0
        
        var sum = 0.0
        for item in arr:
            sum += float(item)
        
        return sum / arr.size() # Custom Avg!
        
    db.create_aggregate("my_custom_avg", 1, step_logic, final_logic)
    
    db.insert_row("sales", {"price": 10.0}).execute([])
    db.insert_row("sales", {"price": 20.0}).execute([])
    db.insert_row("sales", {"price": 60.0}).execute([])

    var res = db.create_query("SELECT my_custom_avg(price) as average FROM sales;").execute([])
    assert_eq(res.get_error_code(), 0, "Execution successfully maps natively")
    
    var results = res.get_result()
    assert_eq(results.size(), 1, "Must return aggregate dynamically")
    assert_eq(results[0]["average"], 30.0, "Accumulation logically binds step/final executions intrinsically cleanly!")
