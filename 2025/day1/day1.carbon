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
  var pos: i64 = 50;
  var part1: i64 = 0;
  var part2: i64 = 0;
  var nl: i32 = ('\n' as i32);
  var zero: i32 = ('0' as i32);
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    var dir: i32 = c;
    var dist: i64 = 0;
    c = Core.ReadChar();
    while ((c != nl) and (c != Core.EOF())) {
      dist = dist * 10 + ((c - zero) as i64);
      c = Core.ReadChar();
    }
    if (dir == (('R' as i32))) {
      part2 += (pos + dist) / 100;
      pos = (pos + dist) % 100;
    } else {
      part2 += (((100 - pos) % 100) + dist) / 100;
      var r: i64 = (pos - dist) % 100;
      if (r < 0) { r = r + 100; }
      pos = r;
    }
    if (pos == 0) { part1 += 1; }
    if (c == nl) { c = Core.ReadChar(); }
  }
  Core.PrintStr("part1 ");
  PrintI64(part1);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(part2);
  Core.PrintChar('\n');
}
