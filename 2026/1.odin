package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"

main :: proc() {
	test_input, _ := os.read_entire_file("./1_test.txt", context.temp_allocator)
	// fmt.println(day_1_naive(string(test_input)))

	input, _ := os.read_entire_file("./1_input.txt", context.temp_allocator)
	// fmt.println(day_1_naive(string(input)))
}

day_1_naive :: proc(input: string) -> (result: [2]int) {
	id_map := make(map[int]int, context.temp_allocator)

	for line in strings.split_lines(input, context.temp_allocator) {
		if len(line) == 0 {continue}
		num, _ := strconv.parse_int(line)

		id_map[num] += 1
	}

	Entry :: struct {
		key: int,
		val: int,
	}
	entries := make([dynamic]Entry, context.temp_allocator)

	for k, v in id_map {
		append(&entries, Entry{k, v})
	}

	slice.sort_by(entries[:], proc(a, b: Entry) -> bool {return a.val > b.val})

	result[0] = 1
	for entry in entries[0:3] {
		result[0] *= entry.key
	}

	result[1] = 1
	for entry in entries[len(entries) - 3:] {
		result[1] *= entry.key
	}

	return
}

@(test)
day_1_part_1 :: proc(t: ^testing.T) {
	test_input, _ := os.read_entire_file("./1_test.txt", context.temp_allocator)
	testing.expect_value(t, day_1_naive(string(test_input))[0], 186276)

	input, _ := os.read_entire_file("./1_input.txt", context.temp_allocator)
	testing.expect_value(t, day_1_naive(string(input))[0], 65837772)

	free_all(context.temp_allocator)
}

@(test)
day_1_part_2 :: proc(t: ^testing.T) {
	test_input, _ := os.read_entire_file("./1_test.txt", context.temp_allocator)
	testing.expect_value(t, day_1_naive(string(test_input))[1], 193050)

	input, _ := os.read_entire_file("./1_input.txt", context.temp_allocator)
	testing.expect_value(t, day_1_naive(string(input))[1], 49776384)

	free_all(context.temp_allocator)
}
