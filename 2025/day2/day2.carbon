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

fn IsInvalidAny(n: i64) -> bool {
  var d: i32 = 0;
  var t: i64 = n;
  var pow: array(i64, 12);
  pow[0] = 1;
  var pi: i32 = 1;
  while (pi < 12) { pow[pi] = pow[pi - 1] * 10; ++pi; }
  while (t > 0) { t = t / 10; ++d; }
  var k: i32 = 1;
  while (k <= d / 2) {
    if ((d % k) == 0) {
      var first: i64 = n % pow[k];
      var p: i64 = pow[k];
      var ok: bool = true;
      var shift: i32 = k;
      while (shift < d) {
        if (((n / p) % pow[k]) != first) { ok = false; }
        p = p * pow[k];
        shift += k;
      }
      if (ok) { return true; }
    }
    ++k;
  }
  return false;
}

fn IsInvalidTwice(n: i64) -> bool {
  var d: i32 = 0;
  var t: i64 = n;
  while (t > 0) { t = t / 10; ++d; }
  if ((d % 2) != 0) { return false; }
  var k: i32 = d / 2;
  var p: i64 = 1;
  var j: i32 = 0;
  while (j < k) { p = p * 10; ++j; }
  return (n / p) == (n % p);
}

fn Run() {
  var total1: i64 = 0;
  var total2: i64 = 0;
  var num: i64 = 0;
  var a: i64 = 0;
  var mode: i32 = 0;
  var nl: i32 = ('\n' as i32);
  var comma: i32 = (',' as i32);
  var dash: i32 = ('-' as i32);
  var zero: i32 = ('0' as i32);
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    if (c == dash) {
      a = num; num = 0; mode = 1;
    } else if ((c == comma) or (c == nl)) {
      var n: i64 = a;
      while (n <= num) {
        if (IsInvalidTwice(n)) { total1 += n; }
        if (IsInvalidAny(n)) { total2 += n; }
        n += 1;
      }
      num = 0; mode = 0;
    } else if ((c >= zero) and (c <= (('9' as i32)))) {
      num = num * 10 + ((c - zero) as i64);
    }
    c = Core.ReadChar();
  }
  if (mode == 1) {
    var n: i64 = a;
    while (n <= num) {
      if (IsInvalidTwice(n)) { total1 += n; }
      if (IsInvalidAny(n)) { total2 += n; }
      n += 1;
    }
  }
  Core.PrintStr("part1 ");
  PrintI64(total1);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(total2);
  Core.PrintChar('\n');
}
