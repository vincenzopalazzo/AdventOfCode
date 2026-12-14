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

fn Gcd(a: i64, b: i64) -> i64 {
  var x: i64 = a;
  var y: i64 = b;
  if (x < 0) { x = -x; }
  if (y < 0) { y = -y; }
  while (y != 0) {
    var t: i64 = y;
    y = x % y;
    x = t;
  }
  return x;
}

fn Lcm(a: i64, b: i64) -> i64 {
  if (a == 0) { return 0; }
  if (b == 0) { return 0; }
  return (a / Gcd(a, b)) * b;
}

fn CeilI(n: i64, d: i64) -> i64 {
  // d > 0 always; C truncation toward zero means floor == q for n >= 0 or exact division
  var q: i64 = n / d;
  if (n % d == 0) { return q; }
  if (n > 0) { return q + 1; }
  return q;
}

fn FloorI(n: i64, d: i64) -> i64 {
  // d > 0 always
  var q: i64 = n / d;
  if (n % d == 0) { return q; }
  if (n < 0) { return q - 1; }
  return q;
}

fn Run() {
  var nl: i32 = ('\n' as i32);
  var lb: i32 = ('[' as i32);
  var rb: i32 = (']' as i32);
  var lp: i32 = ('(' as i32);
  var rp: i32 = (')' as i32);
  var lc: i32 = ('{' as i32);
  var rc: i32 = ('}' as i32);
  var comma: i32 = (',' as i32);
  var zero: i32 = ('0' as i32);
  var nine: i32 = ('9' as i32);
  var dot: i32 = ('.' as i32);
  var hash: i32 = ('#' as i32);

  var part1: i64 = 0;
  var part2: i64 = 0;
  var machines: i32 = 0;
  var unsolved: i32 = 0;

  var target: i64 = 0;
  var diagPos: i32 = 0;
  var mode: i32 = 0; // 0 = outside, 1 = in diag, 2 = in button, 3 = in jolts
  var cur: i64 = 0;
  var nButtons: i32 = 0;
  var nJolts: i32 = 0;
  var btnLightMask: array(i64, 13);
  var btnCnt: array(i32, 169); // 13 buttons x 13 counters
  var btnLen: array(i32, 13);
  var jolts: array(i64, 10);
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    var isDigit: i32 = 0;
    if (c >= zero) {
      if (c <= nine) { isDigit = 1; }
    }
    if (c == lb) {
      target = 0;
      diagPos = 0;
      mode = 1;
      cur = 0;
      nButtons = 0;
      nJolts = 0;
    } else if (c == rb) {
      if (mode == 1) { mode = 0; }
    } else if (c == lp) {
      mode = 2;
      cur = 0;
      btnLen[nButtons] = 0;
    } else if (c == rp) {
      if (mode == 2) {
        btnCnt[nButtons * 13 + btnLen[nButtons]] = (cur as i32);
        ++btnLen[nButtons];
        ++nButtons;
        mode = 0;
      }
    } else if (c == lc) {
      mode = 3;
      cur = 0;
    } else if (c == rc) {
      if (mode == 3) {
        jolts[nJolts] = cur;
        ++nJolts;
        mode = 0;
      }
    } else if (isDigit == 1) {
      cur = cur * 10 + ((c - zero) as i64);
    } else if (c == comma) {
      if (mode == 2) {
        btnCnt[nButtons * 13 + btnLen[nButtons]] = (cur as i32);
        ++btnLen[nButtons];
        cur = 0;
      } else if (mode == 3) {
        jolts[nJolts] = cur;
        ++nJolts;
        cur = 0;
      }
    } else if (mode == 1) {
      if (c == hash) {
        target = target | (1 << diagPos);
        ++diagPos;
      } else if (c == dot) {
        ++diagPos;
      }
    } else if (c == nl) {
      if (nButtons > 0) {
        // finalize button light masks from counter lists
        var bi: i32 = 0;
        while (bi < nButtons) {
          var m: i64 = 0;
          var kj: i32 = 0;
          while (kj < btnLen[bi]) {
            m = m | (1 << btnCnt[bi * 13 + kj]);
            ++kj;
          }
          btnLightMask[bi] = m;
          ++bi;
        }

        // part 1: min presses toggling lights to target
        var best1: i64 = 4611686018427387904;
        if (target == 0) {
          best1 = 0;
        } else {
          var mask: i32 = 1;
          var lim: i32 = 1 << nButtons;
          while (mask < lim) {
            var xo: i64 = 0;
            var cnt: i64 = 0;
            var j: i32 = 0;
            var mm: i32 = mask;
            while (j < nButtons) {
              if ((mm & 1) == 1) {
                xo = xo ^ btnLightMask[j];
                ++cnt;
              }
              mm = mm >> 1;
              ++j;
            }
            if (xo == target) {
              if (cnt < best1) { best1 = cnt; }
            }
            ++mask;
          }
        }
        if (best1 == 4611686018427387904) { unsolved = unsolved + 1; } else { part1 = part1 + best1; }

        // part 2: exact rational solve (Gaussian elim + lattice box search)
        var m2: i32 = nJolts;
          var nb2: i32 = nButtons;
          var Efl: array(i64, 150);
          var Efl2: array(i64, 150);
          var z: i32 = 0;
          while (z < 150) { Efl[z] = 0; Efl2[z] = 1; ++z; }
          var e0: i32 = 0;
          while (e0 < m2) {
            var jj2: i32 = 0;
            while (jj2 < nb2) {
              var v2: i64 = 0;
              var k2: i32 = 0;
              while (k2 < btnLen[jj2]) {
                if (btnCnt[jj2 * 13 + k2] == e0) { v2 = 1; }
                ++k2;
              }
              Efl[e0 * 15 + jj2] = v2;
              ++jj2;
            }
            Efl[e0 * 15 + nb2] = jolts[e0];
            ++e0;
          }

          var row: i32 = 0;
          var pivCols: array(i32, 13);
          var pivRows: array(i32, 13);
          var npiv: i32 = 0;
          var col: i32 = 0;
          while (col < nb2) {
            var pr: i32 = -1;
            var er: i32 = row;
            while (er < m2) {
              if (Efl[er * 15 + col] != 0) { pr = er; break; }
              ++er;
            }
            if (pr == -1) {
              ++col;
            } else {
              var c2: i32 = 0;
              while (c2 <= nb2) {
                var tn: i64 = Efl[row * 15 + c2];
                Efl[row * 15 + c2] = Efl[pr * 15 + c2];
                Efl[pr * 15 + c2] = tn;
                var td: i64 = Efl2[row * 15 + c2];
                Efl2[row * 15 + c2] = Efl2[pr * 15 + c2];
                Efl2[pr * 15 + c2] = td;
                ++c2;
              }
              var pn: i64 = Efl[row * 15 + col];
              var pd: i64 = Efl2[row * 15 + col];
              var g0: i64 = Gcd(pn, pd);
              pn = pn / g0;
              pd = pd / g0;
              if (pd < 0) { pn = -pn; pd = -pd; }
              if (pn < 0) { pn = -pn; pd = -pd; }
              Efl[row * 15 + col] = pn;
              Efl2[row * 15 + col] = pd;
              var er2: i32 = 0;
              while (er2 < m2) {
                if (er2 != row) {
                  var en: i64 = Efl[er2 * 15 + col];
                  if (en != 0) {
                    var ed: i64 = Efl2[er2 * 15 + col];
                    var fnx: i64 = en * pd;
                    var fdx: i64 = ed * pn;
                    var g1: i64 = Gcd(fnx, fdx);
                    fnx = fnx / g1;
                    fdx = fdx / g1;
                    if (fdx < 0) { fnx = -fnx; fdx = -fdx; }
                    var c3: i32 = 0;
                    while (c3 <= nb2) {
                      var cn: i64 = Efl[er2 * 15 + c3];
                      var cd: i64 = Efl2[er2 * 15 + c3];
                      var rn: i64 = Efl[row * 15 + c3];
                      var rd: i64 = Efl2[row * 15 + c3];
                      var tnum: i64 = fnx * rn;
                      var tden: i64 = fdx * rd;
                      var g2: i64 = Gcd(tnum, tden);
                      tnum = tnum / g2;
                      tden = tden / g2;
                      if (tden < 0) { tnum = -tnum; tden = -tden; }
                      var nn: i64 = cn * tden - tnum * cd;
                      var dd: i64 = cd * tden;
                      var g3: i64 = Gcd(nn, dd);
                      nn = nn / g3;
                      dd = dd / g3;
                      if (dd < 0) { nn = -nn; dd = -dd; }
                      Efl[er2 * 15 + c3] = nn;
                      Efl2[er2 * 15 + c3] = dd;
                      ++c3;
                    }
                  }
                }
                ++er2;
              }
              pivCols[npiv] = col;
              pivRows[npiv] = row;
              ++npiv;
              ++row;
              if (row == m2) { break; }
              ++col;
            }
          }

          var incons: i32 = 0;
          var ir: i32 = 0;
          while (ir < m2) {
            var allz: i32 = 1;
            var c4: i32 = 0;
            while (c4 < nb2) {
              if (Efl[ir * 15 + c4] != 0) { allz = 0; }
              ++c4;
            }
            if (allz == 1) {
              if (Efl[ir * 15 + nb2] != 0) { incons = 1; }
            }
            ++ir;
          }

          if (incons == 1) {
            unsolved = unsolved + 1;
          } else {
            var isPiv: array(i32, 13);
            var ix: i32 = 0;
            while (ix < nb2) { isPiv[ix] = 0; ++ix; }
            ix = 0;
            while (ix < npiv) { isPiv[pivCols[ix]] = 1; ++ix; }
            var dt: i32 = nb2 - npiv;
            var x0n: array(i64, 13);
            var x0d: array(i64, 13);
            var dcn: array(i64, 39);
            var dcd: array(i64, 39);
            ix = 0;
            while (ix < nb2) {
              x0n[ix] = 0;
              x0d[ix] = 1;
              var k3: i32 = 0;
              while (k3 < 3) {
                dcn[ix * 3 + k3] = 0;
                dcd[ix * 3 + k3] = 1;
                ++k3;
              }
              ++ix;
            }
            ix = 0;
            while (ix < nb2) {
              if (isPiv[ix] == 0) {
                var fp: i32 = 0;
                var fc2: i32 = 0;
                while (fc2 < ix) {
                  if (isPiv[fc2] == 0) { ++fp; }
                  ++fc2;
                }
                dcn[ix * 3 + fp] = 1;
              } else {
                var fi: i32 = 0;
                var found: i32 = -1;
                while (fi < npiv) {
                  if (pivCols[fi] == ix) { found = fi; break; }
                  ++fi;
                }
                var rr3: i32 = pivRows[found];
                var n1: i64 = Efl[rr3 * 15 + nb2] * Efl2[rr3 * 15 + ix];
                var d1: i64 = Efl2[rr3 * 15 + nb2] * Efl[rr3 * 15 + ix];
                var g4: i64 = Gcd(n1, d1);
                n1 = n1 / g4;
                d1 = d1 / g4;
                if (d1 < 0) { n1 = -n1; d1 = -d1; }
                x0n[ix] = n1;
                x0d[ix] = d1;
                var fc: i32 = 0;
                var fp2: i32 = 0;
                while (fc < nb2) {
                  if (isPiv[fc] == 0) {
                    var n2: i64 = -Efl[rr3 * 15 + fc] * Efl2[rr3 * 15 + ix];
                    var d2: i64 = Efl2[rr3 * 15 + fc] * Efl[rr3 * 15 + ix];
                    var g5: i64 = Gcd(n2, d2);
                    n2 = n2 / g5;
                    d2 = d2 / g5;
                    if (d2 < 0) { n2 = -n2; d2 = -d2; }
                    dcn[ix * 3 + fp2] = n2;
                    dcd[ix * 3 + fp2] = d2;
                    ++fp2;
                  }
                  ++fc;
                }
              }
              ++ix;
            }
            var Nkv: array(i64, 39);
            var MkA: array(i64, 3);
            var k4: i32 = 0;
            while (k4 < dt) {
              var L: i64 = 1;
              var p4: i32 = 0;
              while (p4 < nb2) {
                L = Lcm(L, dcd[p4 * 3 + k4]);
                ++p4;
              }
              var ivec: array(i64, 13);
              var gx: i64 = 0;
              p4 = 0;
              while (p4 < nb2) {
                ivec[p4] = dcn[p4 * 3 + k4] * (L / dcd[p4 * 3 + k4]);
                var av: i64 = ivec[p4];
                if (av < 0) { av = -av; }
                if (gx == 0) { gx = av; } else { gx = Gcd(gx, av); }
                ++p4;
              }
              if (gx == 0) { gx = 1; }
              p4 = 0;
              while (p4 < nb2) {
                Nkv[k4 * 13 + p4] = ivec[p4] / gx;
                ++p4;
              }
              MkA[k4] = L / gx;
              ++k4;
            }
            var R: i64 = 1;
            ix = 0;
            while (ix < nb2) {
              R = Lcm(R, x0d[ix]);
              ++ix;
            }
            k4 = 0;
            while (k4 < dt) {
              R = Lcm(R, MkA[k4]);
              ++k4;
            }
            if (dt == 0) {
              var ok0: i32 = 1;
              var s0: i64 = 0;
              ix = 0;
              while (ix < nb2) {
                if (x0d[ix] != 1) { ok0 = 0; }
                if (x0n[ix] < 0) { ok0 = 0; }
                s0 = s0 + x0n[ix];
                ++ix;
              }
              if (ok0 == 1) { part2 = part2 + s0; } else { unsolved = unsolved + 1; }
            } else {
              var maxJol: i64 = jolts[0];
              ix = 1;
              while (ix < m2) {
                if (jolts[ix] > maxJol) { maxJol = jolts[ix]; }
                ++ix;
              }
              var biA: array(i64, 13);
              var ssum: i64 = 0;
              ix = 0;
              while (ix < nb2) {
                biA[ix] = x0n[ix] * (R / x0d[ix]);
                ssum = ssum + biA[ix];
                ++ix;
              }
              var H: i32 = 2 * nb2;
              var rhsA: array(i64, 26);
              var hcA: array(i64, 78);
              var hf: i32 = 0;
              ix = 0;
              while (ix < nb2) {
                rhsA[hf] = -biA[ix];
                hcA[hf * 3 + 0] = Nkv[ix];
                hcA[hf * 3 + 1] = 0;
                hcA[hf * 3 + 2] = 0;
                if (dt > 1) { hcA[hf * 3 + 1] = Nkv[13 + ix]; }
                if (dt > 2) { hcA[hf * 3 + 2] = Nkv[26 + ix]; }
                ++hf;
                rhsA[hf] = R * maxJol - biA[ix];
                hcA[hf * 3 + 0] = Nkv[ix];
                hcA[hf * 3 + 1] = 0;
                hcA[hf * 3 + 2] = 0;
                if (dt > 1) { hcA[hf * 3 + 1] = Nkv[13 + ix]; }
                if (dt > 2) { hcA[hf * 3 + 2] = Nkv[26 + ix]; }
                ++hf;
                ++ix;
              }
              var ckA: array(i64, 3);
              k4 = 0;
              while (k4 < dt) {
                var s7: i64 = 0;
                ix = 0;
                while (ix < nb2) {
                  s7 = s7 + Nkv[k4 * 13 + ix];
                  ++ix;
                }
                ckA[k4] = s7;
                ++k4;
              }
              var foundV: i32 = 0;
              var loN: array(i64, 3);
              var loD: array(i64, 3);
              var hiN: array(i64, 3);
              var hiD: array(i64, 3);
              k4 = 0;
              while (k4 < dt) {
                loN[k4] = 4611686018427387904;
                loD[k4] = 1;
                hiN[k4] = -4611686018427387904;
                hiD[k4] = 1;
                ++k4;
              }
              var t: i32 = 0;
              while (t < H) {
                if (dt == 1) {
                  if (hcA[t * 3] != 0) {
                    var cN: i64 = rhsA[t];
                    var cD: i64 = hcA[t * 3];
                    if (cD < 0) { cN = -cN; cD = -cD; }
                    var okA: i32 = 1;
                    ix = 0;
                    while (ix < nb2) {
                      var sN: i64 = Nkv[ix] * cN;
                      var loB: i64 = -biA[ix] * cD;
                      var hiB: i64 = (R * maxJol - biA[ix]) * cD;
                      if (sN < loB) { okA = 0; }
                      if (sN > hiB) { okA = 0; }
                      ++ix;
                    }
                    if (okA == 1) {
                      foundV = 1;
                      if (loN[0] == 4611686018427387904) { loN[0] = cN; loD[0] = cD; } else if (cN * loD[0] < loN[0] * cD) { loN[0] = cN; loD[0] = cD; }
                      if (hiN[0] == -4611686018427387904) { hiN[0] = cN; hiD[0] = cD; } else if (cN * hiD[0] > hiN[0] * cD) { hiN[0] = cN; hiD[0] = cD; }
                    }
                  }
                } else if (dt == 2) {
                } else {
                }
                ++t;
              }
              if (dt == 2) {
                var t1: i32 = 0;
                while (t1 < H) {
                  var t2b: i32 = t1 + 1;
                  while (t2b < H) {
                    var a: i64 = hcA[t1 * 3 + 0];
                    var b: i64 = hcA[t1 * 3 + 1];
                    var c: i64 = hcA[t2b * 3 + 0];
                    var d: i64 = hcA[t2b * 3 + 1];
                    var det: i64 = a * d - b * c;
                    if (det != 0) {
                      var nx: i64 = rhsA[t1] * d - rhsA[t2b] * b;
                      var ny: i64 = a * rhsA[t2b] - c * rhsA[t1];
                      if (det < 0) { det = -det; nx = -nx; ny = -ny; }
                      var okA: i32 = 1;
                      ix = 0;
                      while (ix < nb2) {
                        var sN: i64 = Nkv[ix] * nx + Nkv[13 + ix] * ny;
                        var loB: i64 = -biA[ix] * det;
                        var hiB: i64 = (R * maxJol - biA[ix]) * det;
                        if (sN < loB) { okA = 0; }
                        if (sN > hiB) { okA = 0; }
                        ++ix;
                      }
                      if (okA == 1) {
                        foundV = 1;
                        if (loN[0] == 4611686018427387904) { loN[0] = nx; loD[0] = det; } else if (nx * loD[0] < loN[0] * det) { loN[0] = nx; loD[0] = det; }
                        if (loN[1] == 4611686018427387904) { loN[1] = ny; loD[1] = det; } else if (ny * loD[1] < loN[1] * det) { loN[1] = ny; loD[1] = det; }
                        if (hiN[0] == -4611686018427387904) { hiN[0] = nx; hiD[0] = det; } else if (nx * hiD[0] > hiN[0] * det) { hiN[0] = nx; hiD[0] = det; }
                        if (hiN[1] == -4611686018427387904) { hiN[1] = ny; hiD[1] = det; } else if (ny * hiD[1] > hiN[1] * det) { hiN[1] = ny; hiD[1] = det; }
                      }
                    }
                    ++t2b;
                  }
                  ++t1;
                }
              } else if (dt == 3) {
                var t1: i32 = 0;
                while (t1 < H) {
                  var t2b: i32 = t1 + 1;
                  while (t2b < H) {
                    var t3b: i32 = t2b + 1;
                    while (t3b < H) {
                      var a: i64 = hcA[t1 * 3 + 0];
                      var b: i64 = hcA[t1 * 3 + 1];
                      var c: i64 = hcA[t1 * 3 + 2];
                      var d: i64 = hcA[t2b * 3 + 0];
                      var e: i64 = hcA[t2b * 3 + 1];
                      var f: i64 = hcA[t2b * 3 + 2];
                      var g: i64 = hcA[t3b * 3 + 0];
                      var h: i64 = hcA[t3b * 3 + 1];
                      var ir9: i64 = hcA[t3b * 3 + 2];
                      var ei: i64 = e * ir9 - f * h;
                      var di_: i64 = d * ir9 - f * g;
                      var dg_: i64 = d * h - e * g;
                      var det: i64 = a * ei - b * di_ + c * dg_;
                      if (det != 0) {
                        var rt: i64 = rhsA[t1];
                        var ru: i64 = rhsA[t2b];
                        var rv: i64 = rhsA[t3b];
                        var nx: i64 = rt * ei - b * (ru * ir9 - f * rv) + c * (ru * h - e * rv);
                        var ny: i64 = a * (ru * ir9 - f * rv) - rt * di_ + c * (d * rv - ru * g);
                        var nz: i64 = a * (e * rv - ru * h) - b * (d * rv - ru * g) + rt * dg_;
                        if (det < 0) { det = -det; nx = -nx; ny = -ny; nz = -nz; }
                        var okA: i32 = 1;
                        ix = 0;
                        while (ix < nb2) {
                          var sN: i64 = Nkv[ix] * nx + Nkv[13 + ix] * ny + Nkv[26 + ix] * nz;
                          var loB: i64 = -biA[ix] * det;
                          var hiB: i64 = (R * maxJol - biA[ix]) * det;
                          if (sN < loB) { okA = 0; }
                          if (sN > hiB) { okA = 0; }
                          ++ix;
                        }
                        if (okA == 1) {
                          foundV = 1;
                          if (loN[0] == 4611686018427387904) { loN[0] = nx; loD[0] = det; } else if (nx * loD[0] < loN[0] * det) { loN[0] = nx; loD[0] = det; }
                          if (loN[1] == 4611686018427387904) { loN[1] = ny; loD[1] = det; } else if (ny * loD[1] < loN[1] * det) { loN[1] = ny; loD[1] = det; }
                          if (loN[2] == 4611686018427387904) { loN[2] = nz; loD[2] = det; } else if (nz * loD[2] < loN[2] * det) { loN[2] = nz; loD[2] = det; }
                          if (hiN[0] == -4611686018427387904) { hiN[0] = nx; hiD[0] = det; } else if (nx * hiD[0] > hiN[0] * det) { hiN[0] = nx; hiD[0] = det; }
                          if (hiN[1] == -4611686018427387904) { hiN[1] = ny; hiD[1] = det; } else if (ny * hiD[1] > hiN[1] * det) { hiN[1] = ny; hiD[1] = det; }
                          if (hiN[2] == -4611686018427387904) { hiN[2] = nz; hiD[2] = det; } else if (nz * hiD[2] > hiN[2] * det) { hiN[2] = nz; hiD[2] = det; }
                        }
                      }
                      ++t3b;
                    }
                    ++t2b;
                  }
                  ++t1;
                }
              }
              if (foundV == 0) {
                unsolved = unsolved + 1;
              } else {
                var tLo: array(i64, 3);
                var tHi: array(i64, 3);
                k4 = 0;
                while (k4 < dt) {
                  tLo[k4] = CeilI(loN[k4], loD[k4]);
                  tHi[k4] = FloorI(hiN[k4], hiD[k4]);
                  ++k4;
                }
                var suffixNN: array(i32, 4);
                suffixNN[0] = 1;
                suffixNN[1] = 1;
                suffixNN[2] = 1;
                suffixNN[3] = 1;
                k4 = dt - 1;
                while (k4 >= 0) {
                  suffixNN[k4] = suffixNN[k4 + 1];
                  if (ckA[k4] < 0) { suffixNN[k4] = 0; }
                  --k4;
                }
                var INF3: i64 = 4611686018427387904;
                var bestNum: i64 = INF3;
                var capR: i64 = R * maxJol;
                var t0v: i64 = tLo[0];
                while (t0v <= tHi[0]) {
                  var cur1: i64 = ssum + t0v * ckA[0];
                  var go1: i32 = 1;
                  if (bestNum < INF3) {
                    if (suffixNN[1] == 1) {
                      if (cur1 >= bestNum) { go1 = 0; }
                    }
                  }
                  if (dt == 1) {
                    if (go1 == 1) {
                      var okA: i32 = 1;
                      ix = 0;
                      while (ix < nb2) {
                        var xsN: i64 = biA[ix] + t0v * Nkv[ix];
                        if (xsN % R != 0) { okA = 0; }
                        if (xsN < 0) { okA = 0; }
                        if (xsN > capR) { okA = 0; }
                        ++ix;
                      }
                      if (okA == 1) {
                        if (cur1 < bestNum) { bestNum = cur1; }
                      }
                    }
                  } else {
                    if (go1 == 1) {
                      var t1v: i64 = tLo[1];
                      while (t1v <= tHi[1]) {
                        var cur2: i64 = cur1 + t1v * ckA[1];
                        var go2: i32 = 1;
                        if (bestNum < INF3) {
                          if (suffixNN[2] == 1) {
                            if (cur2 >= bestNum) { go2 = 0; }
                          }
                        }
                        if (dt == 2) {
                          if (go2 == 1) {
                            var okA: i32 = 1;
                            ix = 0;
                            while (ix < nb2) {
                              var xsN: i64 = biA[ix] + t0v * Nkv[ix] + t1v * Nkv[13 + ix];
                              if (xsN % R != 0) { okA = 0; }
                              if (xsN < 0) { okA = 0; }
                              if (xsN > capR) { okA = 0; }
                              ++ix;
                            }
                            if (okA == 1) {
                              if (cur2 < bestNum) { bestNum = cur2; }
                            }
                          }
                        } else {
                          if (go2 == 1) {
                            var t2v: i64 = tLo[2];
                            while (t2v <= tHi[2]) {
                              var cur3: i64 = cur2 + t2v * ckA[2];
                              var takeIt: i32 = 0;
                              if (bestNum >= INF3) { takeIt = 1; }
                              if (cur3 < bestNum) { takeIt = 1; }
                              if (takeIt == 1) {
                                var okA: i32 = 1;
                                ix = 0;
                                while (ix < nb2) {
                                  var xsN: i64 = biA[ix] + t0v * Nkv[ix] + t1v * Nkv[13 + ix] + t2v * Nkv[26 + ix];
                                  if (xsN % R != 0) { okA = 0; }
                                  if (xsN < 0) { okA = 0; }
                                  if (xsN > capR) { okA = 0; }
                                  ++ix;
                                }
                                if (okA == 1) {
                                  if (cur3 < bestNum) { bestNum = cur3; }
                                }
                              }
                              ++t2v;
                            }
                          }
                        }
                        ++t1v;
                      }
                    }
                  }
                  ++t0v;
                }
                if (bestNum >= INF3) {
                  unsolved = unsolved + 1;
                } else {
                  part2 = part2 + bestNum / R;
                }
              }
            }
          }
        ++machines;
      }
    }
    c = Core.ReadChar();
  }

  Core.PrintStr("part1 ");
  PrintI64(part1);
  Core.PrintChar('\n');
  Core.PrintStr("part2 ");
  PrintI64(part2);
  Core.PrintChar('\n');
  Core.PrintStr("machines ");
  PrintI64(machines as i64);
  Core.PrintChar('\n');
  Core.PrintStr("unsolved ");
  PrintI64(unsolved as i64);
  Core.PrintChar('\n');
}
