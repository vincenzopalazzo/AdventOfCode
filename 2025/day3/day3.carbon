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

fn BestJoltage(digits: array(i32, 256), n: i32, k: i32) -> i64 {
  var start: i32 = 0;
  var result: i64 = 0;
  var pick: i32 = 0;
  while (pick < k) {
    var end: i32 = n - (k - pick);
    var best: i32 = -1;
    var bestpos: i32 = start;
    var i: i32 = start;
    while (i <= end) {
      if (digits[i] > best) { best = digits[i]; bestpos = i; }
      ++i;
    }
    result = result * 10 + (best as i64);
    start = bestpos + 1;
    ++pick;
  }
  return result;
}

fn Run() {
  var part1: i64 = 0;
  var part2: i64 = 0;
  var zero: i32 = ('0' as i32);
  var digits: array(i32, 256);
  var n: i32 = 0;
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    if ((c >= zero) and (c <= (('9' as i32)))) {
      digits[n] = c - zero;
      ++n;
      c = Core.ReadChar();
    } else {
      if (n > 0) {
        part1 += BestJoltage(digits, n, 2);
        part2 += BestJoltage(digits, n, 12);
        n = 0;
      }
      c = Core.ReadChar();
    }
  }
  if (n > 0) {
    part1 += BestJoltage(digits, n, 2);
    part2 += BestJoltage(digits, n, 12);
  }
  Core.PrintStr("part1 ");
  PrintI64(part1);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(part2);
  Core.PrintChar('\n');
}
