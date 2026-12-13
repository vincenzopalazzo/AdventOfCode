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
  var rstart: array(i64, 512);
  var rend: array(i64, 512);
  var nr: i32 = 0;
  var fresh: i64 = 0;
  var zero: i32 = ('0' as i32);
  var nl: i32 = ('\n' as i32);
  var dash: i32 = ('-' as i32);
  var inRanges: i32 = 1;
  var part2: i64 = 0;

  // per-line state
  var first: i64 = 0;
  var second: i64 = 0;
  var sawDash: i32 = 0;
  var lineChars: i32 = 0;

  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    if (c == nl) {
      if (lineChars == 0) {
        if (inRanges == 1) { inRanges = 0; }
      } else if (inRanges == 1) {
        rstart[nr] = first;
        rend[nr] = second;
        ++nr;
      } else {
        var id: i64 = first;
        var ok: i32 = 0;
        var j: i32 = 0;
        var done: i32 = 0;
        while ((j < nr) and (done == 0)) {
          if ((rstart[j] <= id) and (id <= rend[j])) {
            ok = 1;
            done = 1;
          }
          ++j;
        }
        if (ok == 1) { fresh += 1; }
      }
      first = 0;
      second = 0;
      sawDash = 0;
      lineChars = 0;
      c = Core.ReadChar();
    } else if ((c == dash) and (inRanges == 1)) {
      sawDash = 1;
      ++lineChars;
      c = Core.ReadChar();
    } else if ((c >= zero) and (c <= ('9' as i32))) {
      var d: i64 = ((c - zero) as i64);
      if (sawDash == 1) {
        second = second * 10 + d;
      } else {
        first = first * 10 + d;
      }
      ++lineChars;
      c = Core.ReadChar();
    } else {
      c = Core.ReadChar();
    }
  }
  if (lineChars > 0) {
    if (inRanges == 1) {
      rstart[nr] = first;
      rend[nr] = second;
      ++nr;
    } else {
      var id: i64 = first;
      var ok: i32 = 0;
      var j: i32 = 0;
      while (j < nr) {
        if ((rstart[j] <= id) and (id <= rend[j])) {
          ok = 1;
          j = nr;
        }
        ++j;
      }
      if (ok == 1) { fresh += 1; }
    }
  }

  // part 2: union length of fresh ranges
  // insertion sort by start
  var i: i32 = 1;
  while (i < nr) {
    var s: i64 = rstart[i];
    var e: i64 = rend[i];
    var j: i32 = i - 1;
    while ((j >= 0) and (rstart[j] > s)) {
      rstart[j + 1] = rstart[j];
      rend[j + 1] = rend[j];
      --j;
    }
    rstart[j + 1] = s;
    rend[j + 1] = e;
    ++i;
  }
  var curStart: i64 = rstart[0];
  var curEnd: i64 = rend[0];
  i = 1;
  while (i < nr) {
    if (rstart[i] <= curEnd + 1) {
      if (rend[i] > curEnd) { curEnd = rend[i]; }
    } else {
      part2 += curEnd - curStart + 1;
      curStart = rstart[i];
      curEnd = rend[i];
    }
    ++i;
  }
  part2 += curEnd - curStart + 1;

  Core.PrintStr("part1 ");
  PrintI64(fresh);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(part2);
  Core.PrintChar('\n');
}
