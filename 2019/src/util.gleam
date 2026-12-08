// Erlang FFI helpers: argv + file reading.

import gleam/bit_array
import gleam/list

@external(erlang, "init", "get_plain_arguments")
fn plain_args() -> List(String)

@external(erlang, "erlang", "list_to_binary")
fn to_binary(x: String) -> String

pub fn argv() -> List(String) {
  list.map(plain_args(), to_binary)
}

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

@external(erlang, "math", "atan2")
pub fn atan2(y: Float, x: Float) -> Float
