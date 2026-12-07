// Erlang FFI helpers: argv + file reading.

@external(erlang, "init", "get_plain_arguments")
pub fn argv() -> List(String)

@external(erlang, "file", "read_file")
pub fn read_file(path: String) -> Result(BitArray, String)
