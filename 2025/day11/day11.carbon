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

// Device names are exactly 3 lowercase ASCII letters; index by base-26.
fn Idx(c0: i32, c1: i32, c2: i32) -> i32 {
  var a: i32 = ('a' as i32);
  return (c0 - a) * 676 + (c1 - a) * 26 + (c2 - a);
}

fn Run() {
  var adj: array(i32, 439400);   // 17576 nodes * 25 max outputs
  var outCnt: array(i32, 17576);
  var memo: array(i64, 17576);
  var color: array(i32, 17576);
  var order: array(i32, 17576);
  var stk: array(i32, 65536);
  var i: i32 = 0;
  while (i < 17576) {
    color[i] = 0;
    memo[i] = 0;
    outCnt[i] = 0;
    ++i;
  }

  var nl: i32 = ('\n' as i32);
  var space: i32 = (' ' as i32);

  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    var c0: i32 = c;
    c = Core.ReadChar(); var c1: i32 = c;
    c = Core.ReadChar(); var c2: i32 = c;
    c = Core.ReadChar();  // ':'
    c = Core.ReadChar();  // ' '
    var id: i32 = Idx(c0, c1, c2);
    var cnt: i32 = 0;
    c = Core.ReadChar();  // first token char of this line
    var run: i32 = 1;
    while (run == 1) {
      if (c == nl) { run = 0; }
      else if (c == Core.EOF()) { run = 0; }
      else {
        var t0: i32 = c;
        c = Core.ReadChar(); var t1: i32 = c;
        c = Core.ReadChar(); var t2: i32 = c;
        var oid: i32 = Idx(t0, t1, t2);
        adj[id * 25 + cnt] = oid;
        ++cnt;
        c = Core.ReadChar();
        if (c == space) { c = Core.ReadChar(); }
      }
    }
    outCnt[id] = cnt;
    c = Core.ReadChar();
  }

  var outId: i32 = Idx('o' as i32, 'u' as i32, 't' as i32);
  var youId: i32 = Idx('y' as i32, 'o' as i32, 'u' as i32);

  // Phase 1: iterative DFS from you, record finish order.
  var sp: i32 = 0;
  var nOrder: i32 = 0;
  stk[sp] = youId * 2;
  ++sp;
  while (sp > 0) {
    --sp;
    var item: i32 = stk[sp];
    var node: i32 = item / 2;
    var phase: i32 = item % 2;
    if (phase == 0) {
      if (color[node] >= 1) { continue; }
      color[node] = 1;
      stk[sp] = node * 2 + 1;
      ++sp;
      var j: i32 = 0;
      while (j < outCnt[node]) {
        var o: i32 = adj[node * 25 + j];
        if (o != outId) {
          if (color[o] == 0) {
            stk[sp] = o * 2;
            ++sp;
          }
        }
        ++j;
      }
    } else {
      color[node] = 2;
      order[nOrder] = node;
      ++nOrder;
    }
  }

  // Phase 2: finish order already lists children before parents (DAG), so
  // iterate forward.
  var k: i32 = 0;
  while (k < nOrder) {
    var node: i32 = order[k];
    var total: i64 = 0;
    var j: i32 = 0;
    while (j < outCnt[node]) {
      var o: i32 = adj[node * 25 + j];
      if (o == outId) {
        total += 1;
      } else {
        total += memo[o];
      }
      ++j;
    }
    memo[node] = total;
    ++k;
  }

  // ---------- Part 2: paths svr -> out visiting both dac and fft ----------
  var dacId: i32 = Idx('d' as i32, 'a' as i32, 'c' as i32);
  var fftId: i32 = Idx('f' as i32, 'f' as i32, 't' as i32);
  var svrId: i32 = Idx('s' as i32, 'v' as i32, 'r' as i32);

  var memo4: array(i64, 70304);    // state = id * 4 + d * 2 + f
  var color4: array(i32, 70304);
  var order4: array(i32, 70304);
  var stk4: array(i32, 300000);
  i = 0;
  while (i < 70304) { color4[i] = 0; memo4[i] = 0; ++i; }

  var sp2: i32 = 0;
  var nOrder2: i32 = 0;
  stk4[sp2] = svrId * 4 * 2;   // flags 00
  ++sp2;
  while (sp2 > 0) {
    --sp2;
    var item2: i32 = stk4[sp2];
    var node2: i32 = item2 / 2;
    var phase2: i32 = item2 % 2;
    if (phase2 == 0) {
      if (color4[node2] >= 1) { continue; }
      color4[node2] = 1;
      stk4[sp2] = node2 * 2 + 1;
      ++sp2;
      var id2: i32 = node2 / 4;
      var fl: i32 = node2 % 4;
      var d: i32 = fl / 2;
      var f: i32 = fl % 2;
      var j2: i32 = 0;
      while (j2 < outCnt[id2]) {
        var o2: i32 = adj[id2 * 25 + j2];
        if (o2 == outId) {
          ++j2;
          continue;
        }
        var nd: i32 = d;
        var nf: i32 = f;
        if (o2 == dacId) { nd = 1; }
        if (o2 == fftId) { nf = 1; }
        var child: i32 = o2 * 4 + nd * 2 + nf;
        if (color4[child] == 0) {
          stk4[sp2] = child * 2;
          ++sp2;
        }
        ++j2;
      }
    } else {
      color4[node2] = 2;
      order4[nOrder2] = node2;
      ++nOrder2;
    }
  }

  var k2: i32 = 0;
  while (k2 < nOrder2) {
    var st: i32 = order4[k2];
    var id: i32 = st / 4;
    var fl: i32 = st % 4;
    var d: i32 = fl / 2;
    var f: i32 = fl % 2;
    var total2: i64 = 0;
    var j: i32 = 0;
    while (j < outCnt[id]) {
      var o: i32 = adj[id * 25 + j];
      var nd2: i32 = d;
      var nf2: i32 = f;
      if (o == dacId) { nd2 = 1; }
      if (o == fftId) { nf2 = 1; }
      if (o == outId) {
        if (nd2 == 1) {
          if (nf2 == 1) { total2 += 1; }
        }
      } else {
        total2 += memo4[o * 4 + nd2 * 2 + nf2];
      }
      ++j;
    }
    memo4[st] = total2;
    ++k2;
  }

  Core.PrintStr("part1 ");
  PrintI64(memo[youId]);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(memo4[svrId * 4]);
  Core.PrintChar('\n');
}
