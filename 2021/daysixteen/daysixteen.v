module daysixteen

import utils

struct Packet {
mut:
	version int
	type_id int
	children []Packet
	value    u64
}

struct Decoder {
mut:
	bits string
	pos  int
}

fn bin_to_uint(s string) int {
	mut v := 0
	for ch in s {
		v = v * 2 + if ch == `1` { 1 } else { 0 }
	}
	return v
}

fn (mut d Decoder) read(n int) int {
	v := bin_to_uint(d.bits[d.pos .. d.pos + n])
	d.pos += n
	return v
}

fn (mut d Decoder) packet() Packet {
	version := d.read(3)
	type_id := d.read(3)
	if type_id == 4 {
		mut value := u64(0)
		for {
			group := d.read(5)
			value = (value << 4) | u64(group & 0xf)
			if group & 0x10 == 0 {
				break
			}
		}
		return Packet{version, type_id, []Packet{}, value}
	}
	length_id := d.read(1)
	mut children := []Packet{}
	if length_id == 0 {
		sublen := d.read(15)
		end := d.pos + sublen
		for d.pos < end {
			children << d.packet()
		}
	} else {
		count := d.read(11)
		for _ in 0 .. count {
			children << d.packet()
		}
	}
	return Packet{version, type_id, children, 0}
}

fn version_sum(p Packet) u64 {
	if p.type_id == 4 {
		return u64(p.version)
	}
	mut total := u64(p.version)
	for c in p.children {
		total += version_sum(c)
	}
	return total
}

fn packet_value(p Packet) u64 {
	if p.type_id == 4 {
		return p.value
	}
	mut total := u64(0)
	mut vals := []u64{}
	for c in p.children {
		vals << packet_value(c)
	}
	match p.type_id {
		0 {
			for v in vals {
				total += v
			}
		}
		1 {
			total = 1
			for v in vals {
				total *= v
			}
		}
		2 {
			total = vals[0]
			for v in vals {
				if v < total {
					total = v
				}
			}
		}
		3 {
			total = vals[0]
			for v in vals {
				if v > total {
					total = v
				}
			}
		}
		5 {
			total = if vals[0] > vals[1] { u64(1) } else { u64(0) }
		}
		6 {
			total = if vals[0] < vals[1] { u64(1) } else { u64(0) }
		}
		7 {
			total = if vals[0] == vals[1] { u64(1) } else { u64(0) }
		}
		else {}
	}
	return total
}

fn decode_from_file(path string) Packet {
	lines := utils.get_input_from_file(path)
	hexline := if lines.len > 0 { lines[0].trim_space() } else { '' }
	mut bits := []string{}
	for ch in hexline {
		v := match ch {
			`0`...`9` { int(ch - `0`) }
			`A`...`F` { int(ch - `A`) + 10 }
			`a`...`f` { int(ch - `a`) + 10 }
			else { 0 }
		}
		for i in 0 .. 4 {
			bit := (v >> u32(3 - i)) & 1
			bits << if bit == 1 { '1' } else { '0' }
		}
	}
	bitstr := bits.join('')
	mut d := Decoder{bitstr, 0}
	return d.packet()
}

pub fn packet_version_sum(path string) u64 {
	return version_sum(decode_from_file(path))
}

pub fn packet_expression_value(path string) u64 {
	return packet_value(decode_from_file(path))
}
