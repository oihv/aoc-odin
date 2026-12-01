package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:testing"

INPUT_TEST :: """
  L68
  L30
  R48
  L5
  R60
  L55
  L1
  L99
  R14
  L82
  """


main :: proc() {
	fmt.println(process(INPUT_TEST))

	input, _ := os.read_entire_file("./1_input.txt", context.allocator)

	fmt.println(process(string(input)))
}

process :: proc(input: string) -> [2]int {
	curr := 50
	result: [2]int
	for line in strings.split_lines(input) {
		// skip blank line
		if len(line) == 0 {continue}

		num, _ := strconv.parse_int(line[1:])

		next: int
		if line[0] == 'L' {
			next = curr - num
		} else {
			next = curr + num
		}

		result[1] += math.abs(next) / 100 + int(next == 0 || (next < 0 && curr > 0))

		curr = next %% 100

		result[0] += int(curr == 0)
	}

	return result
}

@(test)
input_test :: proc(t: ^testing.T) {
	testing.expect_value(t, process(INPUT_TEST), 3)
}

@(test)
real_input_test :: proc(t: ^testing.T) {
	input, _ := os.read_entire_file("./1_input.txt", context.allocator)
	testing.expect_value(t, process(string(input)), 1023)
}
