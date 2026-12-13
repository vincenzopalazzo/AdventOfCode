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
  var px: array(i64, 1000);
  var py: array(i64, 1000);
  var n: i32 = 0;

  var nl: i32 = ('\n' as i32);
  var comma: i32 = (',' as i32);
  var zero: i32 = ('0' as i32);
  var nine: i32 = ('9' as i32);
  var neg: i32 = ('-' as i32);
  var isDigit: i32 = 0;
  var state: i32 = 0;
  var cur: i64 = 0;
  var sign: i64 = 1;
  var a: i64 = 0;
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    isDigit = 0;
    if (c >= zero) {
      if (c <= nine) { isDigit = 1; }
    }
    if (isDigit == 1) {
      cur = cur * 10 + ((c - zero) as i64);
    } else if (c == neg) {
      sign = -1;
    } else if (c == comma) {
      if (state == 0) { a = cur * sign; }
      state = 1;
      cur = 0;
      sign = 1;
    } else if (c == nl) {
      if (state == 1) {
        if (n < 1000) {
          px[n] = a;
          py[n] = cur * sign;
          ++n;
        }
      }
      cur = 0;
      sign = 1;
      state = 0;
    }
    c = Core.ReadChar();
  }

  var XMIN: i64 = px[0];
  var XMAX: i64 = px[0];
  var YMAX: i64 = py[0];
  var i: i32 = 1;
  while (i < n) {
    if (px[i] < XMIN) { XMIN = px[i]; }
    if (px[i] > XMAX) { XMAX = px[i]; }
    if (py[i] > YMAX) { YMAX = py[i]; }
    ++i;
  }

  var vxx: array(i64, 1000);
  var vyd1: array(i64, 1000);
  var vyd2: array(i64, 1000);
  var nv: i32 = 0;
  var hxa: array(i64, 1000);
  var hxb: array(i64, 1000);
  var hyy: array(i64, 1000);
  var nh: i32 = 0;
  i = 0;
  while (i < n) {
    var j: i32 = i + 1;
    if (j == n) { j = 0; }
    if (px[i] == px[j]) {
      vxx[nv] = px[i];
      if (py[i] <= py[j]) { vyd1[nv] = py[i]; vyd2[nv] = py[j]; } else { vyd1[nv] = py[j]; vyd2[nv] = py[i]; }
      ++nv;
    } else {
      hxa[nh] = px[i];
      if (px[j] < px[i]) { hxa[nh] = px[j]; }
      hxb[nh] = px[i];
      if (px[j] > px[i]) { hxb[nh] = px[j]; }
      hyy[nh] = py[i];
      ++nh;
    }
    ++i;
  }

  // part 1
  var part1: i64 = 0;
  i = 0;
  while (i < n) {
    var jj: i32 = i + 1;
    while (jj < n) {
      var dx: i64 = px[i] - px[jj];
      if (dx < 0) { dx = -dx; }
      var dy: i64 = py[i] - py[jj];
      if (dy < 0) { dy = -dy; }
      var area: i64 = (dx + 1) * (dy + 1);
      if (area > part1) { part1 = area; }
      ++jj;
    }
    ++i;
  }

  // sorted unique red y values (events)
  var ev: array(i64, 1000);
  i = 0;
  while (i < n) { ev[i] = py[i]; ++i; }
  i = 1;
  while (i < n) {
    var key: i64 = ev[i];
    var b2: i32 = i - 1;
    while (b2 >= 0) {
      if (ev[b2] > key) { ev[b2 + 1] = ev[b2]; --b2; } else { break; }
    }
    ev[b2 + 1] = key;
    ++i;
  }
  var evU: array(i64, 1000);
  var u: i32 = 0;
  i = 0;
  while (i < n) {
    if (u == 0) {
      evU[0] = ev[0];
      u = 1;
    } else if (ev[i] != evU[u - 1]) {
      evU[u] = ev[i];
      ++u;
    }
    ++i;
  }

  var bandLo: array(i64, 1000);
  var bandHi: array(i64, 1000);
  i = 0;
  while (i < u) {
    bandLo[i] = evU[i];
    if (i + 1 < u) { bandHi[i] = evU[i + 1] - 1; } else { bandHi[i] = YMAX; }
    ++i;
  }

  var gapRS: array(i64, 200000);
  var gapRE: array(i64, 200000);
  var gapIS: array(i64, 200000);
  var gapIE: array(i64, 200000);
  var gapCntR: array(i32, 1001);
  var gapCntI: array(i32, 1001);

  // precompute coverage gaps per band: row = bandLo[k] (red, includes horizontal edges)
  // and shared gap list for interior rows (vertical crossings only)
  i = 0;
  while (i < u) {
    var row: i64 = bandLo[i];
    // interior list: paired vertical crossings, no horizontal edges
    var xs: array(i64, 1100);
    var m: i32 = 0;
    var e2: i32 = 0;
    while (e2 < nv) {
      if (vyd1[e2] <= row) {
        if (row < vyd2[e2]) { xs[m] = vxx[e2]; ++m; }
      }
      ++e2;
    }
    var s2: i32 = 1;
    while (s2 < m) {
      var key2: i64 = xs[s2];
      var b3: i32 = s2 - 1;
      while (b3 >= 0) {
        if (xs[b3] > key2) { xs[b3 + 1] = xs[b3]; --b3; } else { break; }
      }
      xs[b3 + 1] = key2;
      ++s2;
    }
    var spA: array(i64, 800);
    var spB: array(i64, 800);
    var sc: i32 = 0;
    var p: i32 = 0;
    while (p + 1 < m) {
      spA[sc] = xs[p];
      spB[sc] = xs[p + 1];
      ++sc;
      p = p + 2;
    }
    // interior gaps over [XMIN, XMAX]
    var pos: i64 = XMIN;
    var t: i32 = 0;
    var goff: i32 = i * 400;
    var gc: i32 = 0;
    while (t < sc) {
      var sa: i64 = spA[t];
      var sb: i64 = spB[t];
      var skip: i32 = 0;
      if (sb < pos) { skip = 1; }
      if (skip == 0) {
        if (sa > pos) {
          var idxI: i32 = goff + gc;
          gapIS[idxI] = pos;
          gapIE[idxI] = sa - 1;
          ++gc;
        }
        if (sb + 1 > pos) { pos = sb + 1; }
      }
      ++t;
    }
    if (pos <= XMAX) {
      var idxI2: i32 = goff + gc;
      gapIS[idxI2] = pos;
      gapIE[idxI2] = XMAX;
      ++gc;
    }
    gapCntI[i] = gc;

    // red row list: crossings plus horizontal edges, merged
    var sc2: i32 = sc;
    e2 = 0;
    while (e2 < nh) {
      if (hyy[e2] == row) {
        spA[sc2] = hxa[e2];
        spB[sc2] = hxb[e2];
        ++sc2;
      }
      ++e2;
    }
    // insertion sort spans by (start, end)
    var a3: i32 = 1;
    while (a3 < sc2) {
      var ka: i64 = spA[a3];
      var kb: i64 = spB[a3];
      var b4: i32 = a3 - 1;
      while (b4 >= 0) {
        var take: i32 = 0;
        if (spA[b4] > ka) { take = 1; } else if (spA[b4] == ka) {
          if (spB[b4] > kb) { take = 1; }
        }
        if (take == 1) {
          spA[b4 + 1] = spA[b4];
          spB[b4 + 1] = spB[b4];
          --b4;
        } else { break; }
      }
      spA[b4 + 1] = ka;
      spB[b4 + 1] = kb;
      ++a3;
    }
    pos = XMIN;
    t = 0;
    gc = 0;
    while (t < sc2) {
      var sa2: i64 = spA[t];
      var sb2: i64 = spB[t];
      var skip2: i32 = 0;
      if (sb2 < pos) { skip2 = 1; }
      if (skip2 == 0) {
        if (sa2 > pos) {
          var idxR: i32 = goff + gc;
          gapRS[idxR] = pos;
          gapRE[idxR] = sa2 - 1;
          ++gc;
        }
        if (sb2 + 1 > pos) { pos = sb2 + 1; }
      }
      ++t;
    }
    if (pos <= XMAX) {
      var idxR2: i32 = goff + gc;
      gapRS[idxR2] = pos;
      gapRE[idxR2] = XMAX;
      ++gc;
    }
    gapCntR[i] = gc;
    ++i;
  }

  // part 2: best rectangle with all-green interior
  var best: i64 = 0;
  i = 0;
  while (i < n) {
    var j2: i32 = i + 1;
    while (j2 < n) {
      var dx2: i64 = px[i] - px[j2];
      if (dx2 < 0) { dx2 = -dx2; }
      var dy2: i64 = py[i] - py[j2];
      if (dy2 < 0) { dy2 = -dy2; }
      var area2: i64 = (dx2 + 1) * (dy2 + 1);
      if (area2 > best) {
        var xlo: i64 = px[i];
        var xhi: i64 = px[j2];
        if (xhi < xlo) { xlo = px[j2]; xhi = px[i]; }
        var r1: i64 = py[i];
        var r2: i64 = py[j2];
        if (r2 < r1) { r1 = py[j2]; r2 = py[i]; }
        var ok: i32 = 1;
        var k: i32 = 0;
        while (k < u) {
          if (bandLo[k] <= r2) {
            if (bandHi[k] >= r1) {
              var goff2: i32 = k * 400;
              // interior rows in [max(r1, bandLo+1), min(r2, bandHi)]
              var loI: i64 = r1;
              if (bandLo[k] + 1 > loI) { loI = bandLo[k] + 1; }
              var hiI: i64 = r2;
              if (bandHi[k] < hiI) { hiI = bandHi[k]; }
              if (loI <= hiI) {
                var tI: i32 = 0;
                var cntI: i32 = gapCntI[k];
                while (tI < cntI) {
                  var idxT: i32 = goff2 + tI;
                  var g0: i64 = gapIS[idxT];
                  var g1: i64 = gapIE[idxT];
                  var hit: i32 = 0;
                  if (g1 >= xlo) {
                    if (g0 <= xhi) { hit = 1; }
                  }
                  if (hit == 1) { tI = cntI; ok = 0; } else { ++tI; }
                }
              }
              if (ok == 1) {
                // red row of this band in [r1, r2]?
                if (bandLo[k] >= r1) {
                  var tR: i32 = 0;
                  var cntR: i32 = gapCntR[k];
                  while (tR < cntR) {
                    var idxTR: i32 = goff2 + tR;
                    var g02: i64 = gapRS[idxTR];
                    var g12: i64 = gapRE[idxTR];
                    var hit2: i32 = 0;
                    if (g12 >= xlo) {
                      if (g02 <= xhi) { hit2 = 1; }
                    }
                    if (hit2 == 1) { tR = cntR; ok = 0; } else { ++tR; }
                  }
                }
              }
            }
          }
          if (bandLo[k] > r2) { break; }
          if (ok == 0) { break; }
          ++k;
        }
        if (ok == 1) { best = area2; }
      }
      ++j2;
    }
    ++i;
  }

  Core.PrintStr("part1 ");
  PrintI64(part1);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(best);
  Core.PrintChar('\n');
}
