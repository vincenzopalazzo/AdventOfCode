A68 := ./a68

.PHONY: default check

default:
	$(A68) ga68 -O2 -I lib -I . -o aoc main.a68

check: default
	$(A68) ./aoc --day 0 --problem 1 --example
