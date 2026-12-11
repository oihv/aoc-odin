#+private
#+feature dynamic-literals
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:testing"

main :: proc() {
  fmt.println("tests:")
	fmt.println(day_2_part1_naive("obbvb"))
	fmt.println(day_2_part1_naive("roygbv"))
	fmt.println(day_2_part1_naive("vbgyor"))
	fmt.println(day_2_part1_naive("vvvvvv"))
	fmt.println(day_2_part1_naive("or"))
	fmt.println(day_2_part1_naive("r"))
	fmt.println(day_2_part2_naive("roygbvroygbvroygbv"))

  fmt.println("real:")
	input, _ := os.read_entire_file("./2/input.txt", context.temp_allocator)
	fmt.println(day_2_part1_naive(string(input)))
	fmt.println(day_2_part2_naive(string(input)))
}

day_2_part1_naive :: proc(input: string) -> (result: int) {
	waypoint_idx := map[rune]int {
		'r' = 0,
		'o' = 1,
		'y' = 2,
		'g' = 3,
		'b' = 4,
		'v' = 5,
	}

	prev_idx := 0
	for char in strings.trim_space(input) {
		idx := waypoint_idx[char]
		if idx == prev_idx {
			result += 6
		} else {
			result += (idx - prev_idx) %% 6 // wrap it if negative
		}

    prev_idx = idx
	}

	return
}

// this functions naively assumes that all input have all colors
day_2_part2_naive :: proc(input: string) -> (result: int) {
	count_map := map[rune]int {
		'r' = 0,
		'o' = 0,
		'y' = 0,
		'g' = 0,
		'b' = 0,
		'v' = 0,
	}

  for char in strings.trim_space(input) {
    count_map[char] += 1
  }

  result += count_map['r'] * 6

  delete_key(&count_map, 'r')

  result += 5 * 5 // change of color distance

  for k, v in count_map {
    result += (v-1) * 6
  }

  return
}

@(test)
day_2_part_1 :: proc(t: ^testing.T) {
	testing.expect_value(t, day_2_part1_naive("obbvb"), 16)
	testing.expect_value(t, day_2_part1_naive("roygbv"), 11)
	testing.expect_value(t, day_2_part1_naive("vbgyor"), 30)
	testing.expect_value(t, day_2_part1_naive("vvvvvv"), 35)

	input, _ := os.read_entire_file("./1_input.txt", context.temp_allocator)
	// testing.expect_value(t, day_2_naive(string(input))[0], 65837772)

	free_all(context.temp_allocator)
}

@(test)
day_2_part_2 :: proc(t: ^testing.T) {
	testing.expect_value(t, day_2_part2_naive("roygbvroygbvroygbv"), 103)

	input, _ := os.read_entire_file("./1_input.txt", context.temp_allocator)
	testing.expect_value(t, day_2_part2_naive(string(input)), 49776384)

	free_all(context.temp_allocator)
}
