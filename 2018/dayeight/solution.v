module dayeight

import strconv
import utils

struct Node {
	children []Node
	metadata []int
}

fn parse_numbers(input_path string) []int {
	content := utils.get_input_from_file_raw(input_path)
	mut out := []int{}
	for token in content.split_any(' \t\r\n') {
		if token.len == 0 {
			continue
		}
		out << strconv.atoi(token) or { exit(1) }
	}
	return out
}

fn read_node(numbers []int, mut state []int) Node {
	pos := state[0]
	num_children := numbers[pos]
	num_metadata := numbers[pos + 1]
	state[0] = pos + 2
	mut children := []Node{}
	for _ in 0 .. num_children {
		children << read_node(numbers, mut state)
	}
	mut metadata := []int{}
	for _ in 0 .. num_metadata {
		metadata << numbers[state[0]]
		state[0] = state[0] + 1
	}
	return Node{
		children: children
		metadata: metadata
	}
}

fn metadata_sum(node Node) int {
	mut sum := 0
	for child in node.children {
		sum += metadata_sum(child)
	}
	for m in node.metadata {
		sum += m
	}
	return sum
}

fn node_value(node Node) int {
	if node.children.len == 0 {
		mut sum := 0
		for m in node.metadata {
			sum += m
		}
		return sum
	}
	mut sum := 0
	for m in node.metadata {
		if m >= 1 && m <= node.children.len {
			sum += node_value(node.children[m - 1])
		}
	}
	return sum
}

/// Day 8 part 1: sum of every metadata entry in the tree.
pub fn tree_metadata_sum(input_path string) int {
	numbers := parse_numbers(input_path)
	mut state := [0]
	root := read_node(numbers, mut state)
	return metadata_sum(root)
}

/// Day 8 part 2: value of the root node.
pub fn root_node_value(input_path string) int {
	numbers := parse_numbers(input_path)
	mut state := [0]
	root := read_node(numbers, mut state)
	return node_value(root)
}
