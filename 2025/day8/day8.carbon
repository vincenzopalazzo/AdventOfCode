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
  var px: array(i32, 1000);
  var py: array(i32, 1000);
  var pz: array(i32, 1000);
  var n: i32 = 0;

  var nl: i32 = ('\n' as i32);
  var comma: i32 = (',' as i32);
  var zero: i32 = ('0' as i32);
  var nine: i32 = ('9' as i32);
  var neg: i32 = ('-' as i32);
  var state: i32 = 0;
  var cur: i64 = 0;
  var sign: i64 = 1;
  var a: i32 = 0;
  var b: i32 = 0;
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    var isDigit: i32 = 0;
    if (c >= zero) {
      if (c <= nine) { isDigit = 1; }
    }
    if (isDigit == 1) {
      cur = cur * 10 + ((c - zero) as i64);
    } else if (c == neg) {
      sign = -1;
    } else if (c == comma) {
      if (state == 0) { a = ((cur * sign) as i32); } else { b = ((cur * sign) as i32); }
      cur = 0;
      sign = 1;
      ++state;
    } else if (c == nl) {
      if (state == 2) {
        if (n < 1000) {
          px[n] = a;
          py[n] = b;
          pz[n] = ((cur * sign) as i32);
          ++n;
        }
      }
      cur = 0;
      sign = 1;
      state = 0;
    }
    c = Core.ReadChar();
  }

  var ddist: array(i64, 500000);
  var didx: array(i32, 500000);
  var nPairs: i32 = 0;
  var i: i32 = 0;
  while (i < n) {
    var j: i32 = i + 1;
    while (j < n) {
      var dx: i64 = (px[i] - px[j]) as i64;
      var dy: i64 = (py[i] - py[j]) as i64;
      var dz: i64 = (pz[i] - pz[j]) as i64;
      ddist[nPairs] = dx * dx + dy * dy + dz * dz;
      didx[nPairs] = i * 1024 + j;
      ++nPairs;
      ++j;
    }
    ++i;
  }

  // heapsort ascending by (dist, idx); max-heap
  var sift: i32 = nPairs / 2 - 1;
  while (sift >= 0) {
    var root: i32 = sift;
    while (true) {
      var best: i32 = root;
      var bd: i64 = ddist[best];
      var bi: i32 = didx[best];
      var left: i32 = 2 * root + 1;
      if (left < nPairs) {
        var ld: i64 = ddist[left];
        var li: i32 = didx[left];
        var take: i32 = 0;
        if (ld > bd) { take = 1; } else if (ld == bd) { if (li > bi) { take = 1; } }
        if (take == 1) { best = left; bd = ld; bi = li; }
      }
      var right: i32 = left + 1;
      if (right < nPairs) {
        var rd: i64 = ddist[right];
        var ri: i32 = didx[right];
        var take2: i32 = 0;
        if (rd > bd) { take2 = 1; } else if (rd == bd) { if (ri > bi) { take2 = 1; } }
        if (take2 == 1) { best = right; bd = rd; bi = ri; }
      }
      if (best == root) { break; }
      var tmpD: i64 = ddist[root];
      var tmpI: i32 = didx[root];
      ddist[root] = ddist[best];
      didx[root] = didx[best];
      ddist[best] = tmpD;
      didx[best] = tmpI;
      root = best;
    }
    --sift;
  }
  var end: i32 = nPairs - 1;
  while (end > 0) {
    var tmpD2: i64 = ddist[0];
    var tmpI2: i32 = didx[0];
    ddist[0] = ddist[end];
    didx[0] = didx[end];
    ddist[end] = tmpD2;
    didx[end] = tmpI2;
    var root2: i32 = 0;
    while (true) {
      var best2: i32 = root2;
      var bd2: i64 = ddist[best2];
      var bi2: i32 = didx[best2];
      var left2: i32 = 2 * root2 + 1;
      if (left2 < end) {
        var ld2: i64 = ddist[left2];
        var li2: i32 = didx[left2];
        var take3: i32 = 0;
        if (ld2 > bd2) { take3 = 1; } else if (ld2 == bd2) { if (li2 > bi2) { take3 = 1; } }
        if (take3 == 1) { best2 = left2; bd2 = ld2; bi2 = li2; }
      }
      var right2: i32 = left2 + 1;
      if (right2 < end) {
        var rd2: i64 = ddist[right2];
        var ri2: i32 = didx[right2];
        var take4: i32 = 0;
        if (rd2 > bd2) { take4 = 1; } else if (rd2 == bd2) { if (ri2 > bi2) { take4 = 1; } }
        if (take4 == 1) { best2 = right2; bd2 = rd2; bi2 = ri2; }
      }
      if (best2 == root2) { break; }
      var tmpD3: i64 = ddist[root2];
      var tmpI3: i32 = didx[root2];
      ddist[root2] = ddist[best2];
      didx[root2] = didx[best2];
      ddist[best2] = tmpD3;
      didx[best2] = tmpI3;
      root2 = best2;
    }
    --end;
  }

  var parent: array(i32, 1000);
  var sz: array(i32, 1000);
  i = 0;
  while (i < n) { parent[i] = i; sz[i] = 1; ++i; }

  var merges: i32 = 0;
  var part1: i64 = 0;
  var part2: i64 = 0;
  i = 0;
  while (i < nPairs) {
    var idx: i32 = didx[i];
    var ai: i32 = idx / 1024;
    var bi: i32 = idx - ai * 1024;

    var ri: i32 = ai;
    while (parent[ri] != ri) { ri = parent[ri]; }
    var ci: i32 = ai;
    while (parent[ci] != ri) { var nx: i32 = parent[ci]; parent[ci] = ri; ci = nx; }

    var rj: i32 = bi;
    while (parent[rj] != rj) { rj = parent[rj]; }
    var cj: i32 = bi;
    while (parent[cj] != rj) { var nx2: i32 = parent[cj]; parent[cj] = rj; cj = nx2; }

    var merged: i32 = 0;
    if (ri != rj) {
      if (sz[ri] < sz[rj]) { var swp: i32 = ri; ri = rj; rj = swp; }
      parent[rj] = ri;
      sz[ri] = sz[ri] + sz[rj];
      merged = 1;
    }

    if (i == 999) {
      var m1: i32 = 0;
      var m2: i32 = 0;
      var m3: i32 = 0;
      var k: i32 = 0;
      while (k < n) {
        if (parent[k] == k) {
          var s: i32 = sz[k];
          if (s > m1) { m3 = m2; m2 = m1; m1 = s; } else if (s > m2) { m3 = m2; m2 = s; } else if (s > m3) { m3 = s; }
        }
        ++k;
      }
      part1 = (m1 as i64) * (m2 as i64) * (m3 as i64);
    }

    if (merged == 1) {
      merges = merges + 1;
      if (merges == n - 1) {
        part2 = (px[ai] as i64) * (px[bi] as i64);
        break;
      }
    }
    ++i;
  }

  Core.PrintStr("part1 ");
  PrintI64(part1);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(part2);
  Core.PrintChar('\n');
}
