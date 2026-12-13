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

fn CountAdj(grid: array(i32, 40000), rr: i32, cc: i32, rows: i32, cols: i32) -> i32 {
  var adj: i32 = 0;
  var dr: i32 = -1;
  while (dr <= 1) {
    var dc: i32 = -1;
    while (dc <= 1) {
      if ((dr != 0) or (dc != 0)) {
        var nr: i32 = rr + dr;
        var nc: i32 = cc + dc;
        if ((nr >= 0) and (nr < rows) and (nc >= 0) and (nc < cols)) {
          adj += grid[(nr * 200) + nc];
        }
      }
      ++dc;
    }
    ++dr;
  }
  return adj;
}

fn Run() {
  var rows: i32 = 0;
  var cols: i32 = 0;
  var grid: array(i32, 40000);
  var mark: array(i32, 40000);
  var c: i32 = Core.ReadChar();
  var at: i32 = ('@' as i32);
  var dot: i32 = ('.' as i32);
  var nl: i32 = ('\n' as i32);
  var r: i32 = 0;
  var k: i32 = 0;
  while (c != Core.EOF()) {
    if (c == nl) {
      if (k > cols) { cols = k; }
      k = 0;
      ++r;
      c = Core.ReadChar();
    } else if (c == at) {
      grid[(r * 200) + k] = 1;
      ++k;
      c = Core.ReadChar();
    } else if (c == dot) {
      grid[(r * 200) + k] = 0;
      ++k;
      c = Core.ReadChar();
    } else {
      c = Core.ReadChar();
    }
  }
  rows = r;
  var part1: i64 = 0;
  var rr: i32 = 0;
  while (rr < rows) {
    var cc: i32 = 0;
    while (cc < cols) {
      if (grid[(rr * 200) + cc] == 1) {
        if (CountAdj(grid, rr, cc, rows, cols) < 4) { part1 += 1; }
      }
      ++cc;
    }
    ++rr;
  }
  var part2: i64 = 0;
  var again: i32 = 1;
  while (again == 1) {
    var removed: i64 = 0;
    rr = 0;
    while (rr < rows) {
      var cc: i32 = 0;
      while (cc < cols) {
        mark[(rr * 200) + cc] = 0;
        if (grid[(rr * 200) + cc] == 1) {
          if (CountAdj(grid, rr, cc, rows, cols) < 4) {
            mark[(rr * 200) + cc] = 1;
          }
        }
        ++cc;
      }
      ++rr;
    }
    rr = 0;
    while (rr < rows) {
      var cc: i32 = 0;
      while (cc < cols) {
        if (mark[(rr * 200) + cc] == 1) {
          grid[(rr * 200) + cc] = 0;
          removed += 1;
        }
        ++cc;
      }
      ++rr;
    }
    if (removed == 0) {
      again = 0;
    } else {
      part2 += removed;
    }
  }
  Core.PrintStr("part1 ");
  PrintI64(part1);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(part2);
  Core.PrintChar('\n');
}
