// Advent of Code 2025 — Day 12: Christmas Tree Farm
//
// Input: six polyomino shapes (3x3 diagrams), then ~1000 tree regions of
// the form `WxH: q0 q1 q2 q3 q4 q5` where qN is the number of presents of
// shape N that must fit into the W x H region, perfectly on the unit
// grid, rotated and flipped freely, with no overlapping cells.
//
// Part 1 asks how many regions can fit all listed presents. A pure area
// check is not enough: example region `12x5: 1 0 1 0 3 2` has enough area
// but cannot be packed. The solver is exact-cover-style backtracking from
// the first undecided cell; every cell is either covered by a placed
// present or explicitly left empty (skip branch).
//
// Part 2 of the puzzle is the event outro ("Finish Decorating the North
// Pole"); it has no numeric answer, so this program prints a `part2`
// marker only. See 2025/README.md for the site-verified log.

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
  var nl: i32 = ('\n' as i32);
  var colon: i32 = (':' as i32);
  var xch: i32 = ('x' as i32);
  var spch: i32 = (' ' as i32);
  var zero: i32 = ('0' as i32);
  var nine: i32 = ('9' as i32);
  var dot: i32 = ('.' as i32);
  var hash: i32 = ('#' as i32);

  // ---------- Phase 0: read shapes + regions from stdin ----------
  var shapeCnt: array(i32, 6);   // '#' cells per shape (5..7)
  var cellList: array(i32, 54);  // 6 shapes x up to 9 cell bits (r*3+c)

  var i: i32 = 0;
  while (i < 6) { shapeCnt[i] = 0; ++i; }
  i = 0;
  while (i < 54) { cellList[i] = 0; ++i; }

  var regW: array(i32, 1100);
  var regH: array(i32, 1100);
  var regQ: array(i32, 6600);   // region r * 6 + shape index
  var regN: i32 = 0;

  var curShape: i32 = -1;
  var curRow: i32 = 0;

  var ln: array(char, 128);
  var c: i32 = Core.ReadChar();
  while (c != Core.EOF()) {
    var lnLen: i32 = 0;
    while (c != nl) {
      if (c == Core.EOF()) { break; }
      if (lnLen < 128) {
        ln[lnLen] = (c as u8) as char;
        ++lnLen;
      }
      c = Core.ReadChar();
    }
    if (lnLen == 0) {
      if (c == nl) { c = Core.ReadChar(); }
      continue;
    }
    // Shape header: "<digit>:"
    var l0: i32 = (ln[0] as i32);
    if (l0 >= zero) {
      if (l0 <= nine) {
        if (lnLen == 2) {
          if ((ln[1] as i32) == colon) {
            curShape = l0 - zero;
            curRow = 0;
            if (c == nl) { c = Core.ReadChar(); }
            continue;
          }
        }
      }
    }
    // Shape row: only '#' and '.'
    var j: i32 = 0;
    var rowOk: i32 = 1;
    while (j < lnLen) {
      var cj: i32 = (ln[j] as i32);
      if (cj == dot) { ++j; continue; }
      if (cj == hash) { ++j; continue; }
      rowOk = 0;
      break;
    }
    if (rowOk == 1) {
      if (curShape >= 0) {
        var b: i32 = 0;
        while (b < lnLen) {
          if ((ln[b] as i32) == hash) {
            cellList[curShape * 9 + shapeCnt[curShape]] = curRow * 3 + b;
            ++shapeCnt[curShape];
          }
          ++b;
        }
        ++curRow;
        if (c == nl) { c = Core.ReadChar(); }
        continue;
      }
    }
    // Region line: "<w>x<h>: q0 q1 ... q5"
    var foundX: i32 = -1;
    i = 0;
    while (i < lnLen) {
      if ((ln[i] as i32) == xch) { foundX = i; break; }
      ++i;
    }
    if (foundX > 0) {
      var wv: i32 = 0;
      i = 0;
      while (i < foundX) { wv = wv * 10 + ((ln[i] as i32) - zero); ++i; }
      i = foundX + 1;
      var hv: i32 = 0;
      while (i < lnLen) {
        var cy: i32 = (ln[i] as i32);
        if (cy == colon) { ++i; break; }
        hv = hv * 10 + (cy - zero);
        ++i;
      }
      var qi: i32 = 0;
      var num: i32 = -1;
      var qbase: i32 = regN * 6;
      while (i < lnLen) {
        var cx: i32 = (ln[i] as i32);
        if (cx == spch) {
          if (num >= 0) {
            if (qi < 6) { regQ[qbase + qi] = num; }
            ++qi;
            num = -1;
          }
          ++i;
          continue;
        }
        if (num < 0) { num = cx - zero; } else { num = num * 10 + (cx - zero); }
        ++i;
      }
      if (num >= 0) {
        if (qi < 6) { regQ[qbase + qi] = num; }
        ++qi;
      }
      if (regN < 1100) {
        regW[regN] = wv;
        regH[regN] = hv;
        ++regN;
      }
      if (c == nl) { c = Core.ReadChar(); }
      continue;
    }
    if (c == nl) { c = Core.ReadChar(); }
  }

  // ---------- Phase 1: precompute orientations ----------
  // 8 transforms per shape: mirror across the vertical axis when
  // transform index >= 4, then rotate 90 deg CCW (transform % 4 times).
  var oriN: array(i32, 48);     // shape s, transform t -> slot s*8+t
  var oriBits: array(i32, 432); // 48 slots x 9 cell bits

  i = 0;
  while (i < 48) { oriN[i] = 0; ++i; }
  i = 0;
  while (i < 432) { oriBits[i] = 0; ++i; }

  var tri: i32 = 0;
  var j: i32 = 0;
  var tr: array(i32, 9);
  var tc: array(i32, 9);
  while (tri < 6) {
    var cnt0: i32 = shapeCnt[tri];
    i = 0;
    while (i < 8) {
      var ti: i32 = i;
      j = 0;
      var minr: i32 = 100;
      var minc: i32 = 100;
      while (j < cnt0) {
        var bit0: i32 = cellList[tri * 9 + j];
        var r0: i32 = bit0 / 3;
        var c0: i32 = bit0 % 3;
        if (ti >= 4) { c0 = 0 - c0; }
        var rot: i32 = ti % 4;
        while (rot > 0) {
          var nr: i32 = c0;
          var nc: i32 = 0 - r0;
          r0 = nr;
          c0 = nc;
          --rot;
        }
        if (r0 < minr) { minr = r0; }
        if (c0 < minc) { minc = c0; }
        tr[j] = r0;
        tc[j] = c0;
        ++j;
      }
      j = 0;
      while (j < cnt0) {
        oriBits[(tri * 8 + ti) * 9 + j] = (tr[j] - minr) * 3 + (tc[j] - minc);
        ++j;
      }
      oriN[tri * 8 + ti] = cnt0;
      ++i;
    }
    ++tri;
  }

  // ---------- Phase 2: solve each region ----------
  var grid: array(i32, 2500);
  var st_i: array(i32, 4096);
  var st_k: array(i32, 4096);
  var st_left: array(i32, 4096);
  var st_free: array(i32, 4096);
  var st_phase: array(i32, 4096);    // 0 = ENTER, 1 = ENUM (resume)
  var st_t: array(i32, 4096);
  var st_o: array(i32, 4096);
  var st_c: array(i32, 4096);
  var st_place_t: array(i32, 4096);  // -1 none, -2 skip pending, >=0 placed type
  var st_place_o: array(i32, 4096);
  var st_place_br: array(i32, 4096);
  var st_place_bc: array(i32, 4096);
  var pm: array(i32, 9);

  var rIdx: i32 = 0;
  var part1: i64 = 0;
  while (rIdx < regN) {
    var W: i32 = regW[rIdx];
    var H: i32 = regH[rIdx];
    var N: i32 = W * H;

    var q: array(i32, 6);
    var need: i32 = 0;
    i = 0;
    while (i < 6) {
      q[i] = regQ[rIdx * 6 + i];
      need = need + q[i] * shapeCnt[i];
      ++i;
    }
    ++rIdx;

    if (need > N) { continue; }

    i = 0;
    while (i < N) { grid[i] = 0; ++i; }

    var totalPieces: i32 = 0;
    i = 0;
    while (i < 6) { totalPieces = totalPieces + q[i]; ++i; }

    var sp: i32 = 0;
    st_i[0] = 0; st_left[0] = totalPieces; st_free[0] = N; st_phase[0] = 0;
    st_place_t[0] = -1;
    sp = 1;

    var solved: i32 = 0;

    while (sp > 0) {
      var f: i32 = sp - 1;
      if (st_phase[f] == 0) {
        if (st_left[f] == 0) {
          solved = 1;
          sp = 0;
          continue;
        }
        var k: i32 = st_i[f];
        while (k < N) {
          if (grid[k] == 0) { break; }
          ++k;
        }
        var need2: i32 = 0;
        i = 0;
        while (i < 6) { need2 = need2 + q[i] * shapeCnt[i]; ++i; }
        if (need2 > st_free[f]) { sp = sp - 1; continue; }
        if (k == N) { sp = sp - 1; continue; }
        st_k[f] = k;
        st_phase[f] = 1;
        st_t[f] = 0; st_o[f] = 0; st_c[f] = 0;
        st_place_t[f] = -1;
        continue;
      }
      // ENUM / resume path.
      if (st_place_t[f] == -2) {
        grid[st_k[f]] = 0;
        sp = sp - 1;
        continue;
      }
      if (st_place_t[f] >= 0) {
        var tp: i32 = st_place_t[f];
        var op: i32 = st_place_o[f];
        var brp: i32 = st_place_br[f];
        var bcp: i32 = st_place_bc[f];
        var arp: i32 = (st_k[f] / W) - brp;
        var acp: i32 = (st_k[f] % W) - bcp;
        var cntp: i32 = oriN[tp * 8 + op];
        i = 0;
        while (i < cntp) {
          var bitp: i32 = oriBits[(tp * 8 + op) * 9 + i];
          grid[(arp + bitp / 3) * W + acp + (bitp % 3)] = 0;
          ++i;
        }
        q[tp] = q[tp] + 1;
        st_place_t[f] = -1;
      }
      var r0: i32 = st_k[f] / W;
      var c0: i32 = st_k[f] % W;
      var placed: i32 = 0;
      while (st_t[f] < 6) {
        if (placed == 1) { break; }
        var t2: i32 = st_t[f];
        if (q[t2] == 0) { st_t[f] = t2 + 1; st_o[f] = 0; st_c[f] = 0; continue; }
        var oBase: i32 = t2 * 8;
        while (st_o[f] < 8) {
          if (placed == 1) { break; }
          var o2: i32 = st_o[f];
          var cnt2: i32 = oriN[oBase + o2];
          if (cnt2 == 0) { st_o[f] = o2 + 1; st_c[f] = 0; continue; }
          while (st_c[f] < cnt2) {
            var ci2: i32 = st_c[f];
            st_c[f] = ci2 + 1;
            var bit2: i32 = oriBits[(oBase + o2) * 9 + ci2];
            var br2: i32 = bit2 / 3;
            var bc2: i32 = bit2 % 3;
            var ar2: i32 = r0 - br2;
            var ac2: i32 = c0 - bc2;
            if (ar2 < 0) { continue; }
            if (ac2 < 0) { continue; }
            if (ar2 > H - 3) { continue; }
            if (ac2 > W - 3) { continue; }
            var good: i32 = 1;
            i = 0;
            while (i < cnt2) {
              var bitj: i32 = oriBits[(oBase + o2) * 9 + i];
              var idxj: i32 = (ar2 + bitj / 3) * W + ac2 + (bitj % 3);
              if (grid[idxj] != 0) { good = 0; }
              pm[i] = idxj;
              ++i;
            }
            if (good == 0) { continue; }
            i = 0;
            while (i < cnt2) { grid[pm[i]] = 1; ++i; }
            q[t2] = q[t2] - 1;
            st_place_t[f] = t2; st_place_o[f] = o2;
            st_place_br[f] = br2; st_place_bc[f] = bc2;
            var top: i32 = sp;
            st_i[top] = st_k[f] + 1;
            st_left[top] = st_left[f] - 1;
            st_free[top] = st_free[f] - cnt2;
            st_phase[top] = 0;
            st_place_t[top] = -1;
            sp = sp + 1;
            placed = 1;
          }
          if (placed == 0) { st_o[f] = st_o[f] + 1; st_c[f] = 0; }
        }
        if (placed == 0) { st_t[f] = st_t[f] + 1; st_o[f] = 0; st_c[f] = 0; }
      }
      if (placed == 1) { continue; }
      // No placement covers this cell: leave it empty forever.
      grid[st_k[f]] = 2;
      st_place_t[f] = -2;
      var top2: i32 = sp;
      st_i[top2] = st_k[f] + 1;
      st_left[top2] = st_left[f];
      st_free[top2] = st_free[f] - 1;
      st_phase[top2] = 0;
      st_place_t[top2] = -1;
      sp = sp + 1;
    }

    if (solved == 1) { part1 = part1 + 1; }
  }

  Core.PrintStr("part1 ");
  PrintI64(part1);
  Core.PrintChar('\n');
  Core.PrintStr("part2");
  Core.PrintChar('\n');
}
