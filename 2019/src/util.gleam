// Erlang FFI helpers: argv + file reading.

import gleam/list
import gleam/string
import gleam/bit_array

@external(erlang, "init", "get_plain_arguments")
pub fn argv() -> List(String)

@external(erlang, "file", "read_file")
pub fn read_file(path: String) -> Result(BitArray, String)

pub fn read_text(path: String) -> String {
  let assert Ok(bytes) = read_file(path)
  let assert Ok(text) = bit_array.to_string(bytes)
  text
}

pub fn range(from: Int, to: Int) -> List(Int) {
  case from > to {
    True -> []
    False -> [from, ..range(from + 1, to)]
  }
}
