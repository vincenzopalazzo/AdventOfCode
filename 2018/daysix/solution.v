module daysix

import strconv
import utils

struct Point {
	x int
	y int
}

fn parse_points(input_path string) []Point {
	lines := utils.get_input_from_file(input_path)
	mut points := []Point{}
	for line in lines {
		if line.len == 0 {
			continue
		}
		parts := line.split(', ')
		points << Point{
			x: strconv.atoi(parts[0]) or { exit(1) }
			y: strconv.atoi(parts[1]) or { exit(1) }
		}
	}
	return points
}

fn bounding_box(points []Point) (int, int, int, int) {
	mut min_x := points[0].x
	mut max_x := points[0].x
	mut min_y := points[0].y
	mut max_y := points[0].y
	for p in points {
		if p.x < min_x {
			min_x = p.x
		}
		if p.x > max_x {
			max_x = p.x
		}
		if p.y < min_y {
			min_y = p.y
		}
		if p.y > max_y {
			max_y = p.y
		}
	}
	return min_x, max_x, min_y, max_y
}

fn manhattan(ax int, ay int, bx int, by int) int {
	mut dx := ax - bx
	if dx < 0 {
		dx = -dx
	}
	mut dy := ay - by
	if dy < 0 {
		dy = -dy
	}
	return dx + dy
}

/// Day 6 part 1: largest non-infinite area closest to a single coordinate.
pub fn largest_finite_area(input_path string) int {
	points := parse_points(input_path)
	min_x, max_x, min_y, max_y := bounding_box(points)
	mut areas := map[int]int{}
	mut infinite := map[int]bool{}
	for y in min_y .. max_y + 1 {
		for x in min_x .. max_x + 1 {
			mut best_dist := 1 << 30
			mut best_idx := -1
			mut best_count := 0
			for i, p in points {
				d := manhattan(x, y, p.x, p.y)
				if d < best_dist {
					best_dist = d
					best_idx = i
					best_count = 1
				} else if d == best_dist {
					best_count++
				}
			}
			if best_count == 1 {
				areas[best_idx] = areas[best_idx] + 1
				if x == min_x || x == max_x || y == min_y || y == max_y {
					infinite[best_idx] = true
				}
			}
		}
	}
	mut biggest := 0
	for i, area in areas {
		if i !in infinite && area > biggest {
			biggest = area
		}
	}
	return biggest
}

/// Day 6 part 2: size of the region where the sum of distances to every
/// coordinate is less than `limit`.
pub fn total_distance_region(input_path string, limit int) int {
	points := parse_points(input_path)
	min_x, max_x, min_y, max_y := bounding_box(points)
	n := points.len
	margin := limit / n + 2
	mut size := 0
	for y in min_y - margin .. max_y + margin + 1 {
		for x in min_x - margin .. max_x + margin + 1 {
			mut sum := 0
			for p in points {
				sum += manhattan(x, y, p.x, p.y)
			}
			if sum < limit {
				size++
			}
		}
	}
	return size
}
