extends Logger

func _init()->void:
    OS.add_logger(self)

func _log_error(function: String,file: String,line: int,code: String,  _rational: String, _type: bool, error_type: int, _script_backtraces: Array) -> void:
    var _log:String= "%s [%s:%s:%d] %s\n" % [
        "SCRIPT ERROR" if error_type == 2 else "ERROR",
        file, function, line, code
    ]
    push_error(log)
    # Optionally write to a file or send to a server
    var f :FileAccess= FileAccess.open("user://crash_log.txt", FileAccess.READ_WRITE)
    if f:
        f.seek_end(0)
        f.store_string(Time.get_datetime_string_from_system() + " " + _log + "\n")   