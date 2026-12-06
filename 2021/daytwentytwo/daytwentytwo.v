module daytwentytwo

import utils

struct Cuboid {
	mut:
	x0 i64
	x1 i64
	y0 i64
	y1 i64
	z0 i64
	z1 i64
}

struct Step {
	mut:
	on  bool
	x0  i64
	x1  i64
	y0  i64
	y1  i64
	z0  i64
	z1  i64
}

fn parse(path string) []Step {
	lines := utils.get_input_from_file(path)
	mut out := []Step{}
	for line in lines {
		s := line.trim_space()
		if s.len == 0 {
			continue
		}
		sp := s.split_nth(' ', 2)
		on := sp[0] == 'on'
		rest := sp[1]
		axis := rest.split(',')
		mut ax := ['', '', '']
		for i, a in axis {
			sp2 := a.split_nth('=', 2)
			ax[i] = sp2[1]
		}
		get_range := fn (t string) []i64 {
			r := t.split('..')
			return [r[0].i64(), r[1].i64()]
		}
		mut xr := get_range(ax[0])
		mut yr := get_range(ax[1])
		mut zr := get_range(ax[2])
		out << Step{
			on: on
			x0: xr[0]
			x1: xr[1]
			y0: yr[0]
			y1: yr[1]
			z0: zr[0]
			z1: zr[1]
		}
	}
	return out
}

fn clip(c Cuboid) Cuboid {
	return Cuboid{
		x0: if c.x0 < -50 { -50 } else { c.x0 }
		x1: if c.x1 > 50 { 50 } else { c.x1 }
		y0: if c.y0 < -50 { -50 } else { c.y0 }
		y1: if c.y1 > 50 { 50 } else { c.y1 }
		z0: if c.z0 < -50 { -50 } else { c.z0 }
		z1: if c.z1 > 50 { 50 } else { c.z1 }
	}
}

fn intersects_region(c Cuboid) bool {
	return c.x0 <= 50 && c.x1 >= -50 && c.y0 <= 50 && c.y1 >= -50 && c.z0 <= 50 && c.z1 >= -50
}

fn subtract(c Cuboid, b Cuboid) []Cuboid {
	ix0 := if c.x0 > b.x0 { c.x0 } else { b.x0 }
	ix1 := if c.x1 < b.x1 { c.x1 } else { b.x1 }
	iy0 := if c.y0 > b.y0 { c.y0 } else { b.y0 }
	iy1 := if c.y1 < b.y1 { c.y1 } else { b.y1 }
	iz0 := if c.z0 > b.z0 { c.z0 } else { b.z0 }
	iz1 := if c.z1 < b.z1 { c.z1 } else { b.z1 }
	if ix0 > ix1 || iy0 > iy1 || iz0 > iz1 {
		return [c]
	}
	mut out := []Cuboid{}
	if c.x0 < ix0 {
		out << Cuboid{x0: c.x0, x1: ix0 - 1, y0: c.y0, y1: c.y1, z0: c.z0, z1: c.z1}
	}
	if c.x1 > ix1 {
		out << Cuboid{x0: ix1 + 1, x1: c.x1, y0: c.y0, y1: c.y1, z0: c.z0, z1: c.z1}
	}
	if c.y0 < iy0 {
		out << Cuboid{x0: ix0, x1: ix1, y0: c.y0, y1: iy0 - 1, z0: c.z0, z1: c.z1}
	}
	if c.y1 > iy1 {
		out << Cuboid{x0: ix0, x1: ix1, y0: iy1 + 1, y1: c.y1, z0: c.z0, z1: c.z1}
	}
	if c.z0 < iz0 {
		out << Cuboid{x0: ix0, x1: ix1, y0: iy0, y1: iy1, z0: c.z0, z1: iz0 - 1}
	}
	if c.z1 > iz1 {
		out << Cuboid{x0: ix0, x1: ix1, y0: iy0, y1: iy1, z0: iz1 + 1, z1: c.z1}
	}
	return out
}

fn volume(c Cuboid) i64 {
	return (c.x1 - c.x0 + 1) * (c.y1 - c.y0 + 1) * (c.z1 - c.z0 + 1)
}

fn apply_steps(steps []Step, init_region bool) i64 {
	mut on := []Cuboid{}
	for st in steps {
		mut cb := Cuboid{x0: st.x0, x1: st.x1, y0: st.y0, y1: st.y1, z0: st.z0, z1: st.z1}
		if init_region {
			if !intersects_region(cb) {
				continue
			}
			cb = clip(cb)
		}
		mut next := []Cuboid{}
		for c in on {
			next << subtract(c, cb)
		}
		if st.on {
			next << cb
		}
		on = next.clone()
	}
	mut total := i64(0)
	for c in on {
		total += volume(c)
	}
	return total
}

pub fn cubes_on_init(path string) i64 {
	steps := parse(path)
	return apply_steps(steps, true)
}

pub fn cubes_on_all(path string) i64 {
	steps := parse(path)
	return apply_steps(steps, false)
}
