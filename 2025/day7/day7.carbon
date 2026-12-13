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
  var rows: array(array(char, 200), 200);
  var height: i32 = 0;
  var width: i32 = 0;
  var nl: i32 = ('\n' as i32);
  var c: i32 = Core.ReadChar();
  var col: i32 = 0;
  while (c != Core.EOF()) {
    if (c == nl) {
      height = height + 1;
      col = 0;
      c = Core.ReadChar();
    } else {
      if (height < 200) {
        rows[height][col] = (c as u8) as char;
        if (col >= width) { width = col + 1; }
        ++col;
      }
      c = Core.ReadChar();
    }
  }

  // locate S in row 0
  var start: i32 = -1;
  var i: i32 = 0;
  while (i < width) {
    if (rows[0][i] == 'S') { start = i; }
    ++i;
  }

  var active: array(i32, 200);
  var ways: array(i64, 200);
  var nextActive: array(i32, 200);
  var nextWays: array(i64, 200);

  i = 0;
  while (i < 200) { active[i] = 0; ways[i] = 0; nextActive[i] = 0; nextWays[i] = 0; ++i; }
  active[start] = 1;
  ways[start] = 1;

  var splits: i64 = 0;
  var r: i32 = 1;
  while (r < height) {
    i = 0;
    while (i < 200) { nextActive[i] = 0; nextWays[i] = 0; ++i; }
    i = 0;
    while (i < width) {
      if (active[i] == 1) {
        if (rows[r][i] == '^') {
          splits = splits + 1;
          if (i > 0) {
            nextActive[i - 1] = 1;
            nextWays[i - 1] = nextWays[i - 1] + ways[i];
          }
          if (i + 1 < width) {
            nextActive[i + 1] = 1;
            nextWays[i + 1] = nextWays[i + 1] + ways[i];
          }
        } else {
          nextActive[i] = 1;
          nextWays[i] = nextWays[i] + ways[i];
        }
      }
      ++i;
    }
    i = 0;
    while (i < 200) {
      active[i] = nextActive[i];
      ways[i] = nextWays[i];
      ++i;
    }
    ++r;
  }

  var totalWays: i64 = 0;
  i = 0;
  while (i < 200) { totalWays = totalWays + ways[i]; ++i; }

  Core.PrintStr("part1 ");
  PrintI64(splits);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(totalWays);
  Core.PrintChar('\n');
}
