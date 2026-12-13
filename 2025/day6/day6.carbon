import Core library "io";

fn PrintI64(x: i64) {
  if (x == 0) { Core.PrintChar('0'); return; }
  var v: i64 = x;
  if (v < 0) { Core.PrintChar('-'); v = -v; }
  var buf: array(char, 24);
  var i: i32 = 0;
  while (v > 0) {
    buf[i] = (((v % 10) as u8) + ('0' as u8)) as char;
    v = v / 10;
    ++i;
  }
  while (i > 0) { --i; Core.PrintChar(buf[i]); }
}

fn Run() {
  var rows: array(array(char, 4096), 5);
  var width: i32 = 0;
  var row: i32 = 0;
  var col: i32 = 0;
  var zero: i32 = ('0' as i32);
  var nine: i32 = ('9' as i32);
  var nl: i32 = ('\n' as i32);
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    if (c == nl) {
      ++row;
      col = 0;
      c = Core.ReadChar();
    } else {
      if (row < 5) {
        rows[row][col] = (c as u8) as char;
        if (col >= width) { width = col + 1; }
        ++col;
      }
      c = Core.ReadChar();
    }
  }

  // find column segments separated by all-space columns
  var total: i64 = 0;
  var total2: i64 = 0;
  var i: i32 = 0;
  while (i < width) {
    var j: i32 = i;
    var allSpace: i32 = 1;
    while ((j < width) and (allSpace == 1)) {
      var k: i32 = 0;
      while (k < 5) {
        if (rows[k][j] != ' ') { allSpace = 0; }
        ++k;
      }
      if (allSpace == 1) { ++j; }
    }
    if (allSpace == 1) { i = j; } else {
      var start: i32 = j;
      var end: i32 = j;
      while (end < width) {
        var k: i32 = 0;
        allSpace = 1;
        while (k < 5) {
          if (rows[k][end] != ' ') { allSpace = 0; }
          ++k;
        }
        if (allSpace == 1) { break; }
        ++end;
      }
      // compute this problem
      var op: i32 = (rows[4][start] as i32);
      var nums: array(i64, 4);
      var n: i32 = 0;
      var k: i32 = 0;
      while (k < 4) {
        var v: i64 = 0;
        var p: i32 = start;
        while (p < end) {
          var ch: i32 = (rows[k][p] as i32);
          if ((ch >= zero) and (ch <= nine)) {
            v = v * 10 + ((ch - zero) as i64);
          }
          ++p;
        }
        nums[k] = v;
        ++n;
        ++k;
      }
      var result: i64 = 0;
      if (op == ('+' as i32)) {
        result = 0;
        k = 0;
        while (k < n) { result += nums[k]; ++k; }
      } else {
        result = 1;
        k = 0;
        while (k < n) { result *= nums[k]; ++k; }
      }
      total += result;
      // part 2: each column is one number, read right-to-left
      var result2: i64 = 0;
      if (op == ('+' as i32)) { result2 = 0; } else { result2 = 1; }
      var col: i32 = end - 1;
      while (col >= start) {
        var v: i64 = 0;
        var digits: i32 = 0;
        var q: i32 = 0;
        while (q < 4) {
          var ch: i32 = (rows[q][col] as i32);
          if ((ch >= zero) and (ch <= nine)) {
            v = v * 10 + ((ch - zero) as i64);
            ++digits;
          }
          ++q;
        }
        if (digits > 0) {
          if (op == ('+' as i32)) { result2 += v; } else { result2 *= v; }
        }
        --col;
      }
      total2 += result2;
      i = end;
    }
  }

  Core.PrintStr("part1 ");
  PrintI64(total);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(total2);
  Core.PrintChar('\n');
}
