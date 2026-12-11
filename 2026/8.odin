#+private
#+feature dynamic-literals
package main

import "core:container/queue"
import "core:fmt"
import "core:math"
import "core:math/linalg"
import "core:os"
import "core:slice"
import "core:strconv"
import "core:strings"
import "core:testing"
import "core:unicode/utf8"

main :: proc() {
	context.allocator = context.temp_allocator
	fmt.println("tests:")
	input, _ := os.read_entire_file("./8_test.txt", context.temp_allocator)
	fmt.printfln("part1 naive: %v", day8_naive(string(input)))
	fmt.printfln("part1 series: %v", day8_series(string(input)))
	fmt.printfln("part2 series: %v", day8_series(string(input), true))

	input, _ = os.read_entire_file("./8_input.txt", context.temp_allocator)
	fmt.println("real input:")
	fmt.printfln("part1 naive: %v", day8_naive(string(input)))
	// fmt.printfln("part2 naive: %v", day8_naive(string(input), true))
	fmt.printfln("part1 series: %v", day8_series(string(input)))
	fmt.printfln("part2 series: %v", day8_series(string(input), true))
}

parse_input :: proc(input: string) -> (start, length: int, seed: string) {
	input := strings.trim_space(input)

	for line, i in strings.split_lines(input) {
		split := strings.split(line, ":")
		if i == 0 {
			seed = strings.trim_space(split[1])
		} else if i == 1 {
			start, _ = strconv.parse_int(strings.trim_space(split[1]))
		} else if i == 2 {
			length, _ = strconv.parse_int(strings.trim_space(split[1]))
		}
	}

	return
}

day8_naive :: proc(input: string, is_part2 := false) -> (result: string) {
	start, length, seed := parse_input(input)

	if is_part2 {start += 100_000_000_000_000}

	extended_seed := make([dynamic]u8, 0, start + length)
	for char in seed {
		append(&extended_seed, u8(char)) // safe cast since we know the chars will be ascii anyway
	}

	n := 1
	for len(extended_seed) < start + length {
		to_copy := slice.clone(extended_seed[n - 1:(n - 1) + n])

		slice.reverse(to_copy)
		for char in to_copy {
			append(&extended_seed, u8(char))
		}

		n += 1
		// fmt.println(len(extended_seed))
	}

	final_seed := string(extended_seed[:])
	// fmt.println("final_seed: ", final_seed)
	result = strings.cut(final_seed, start - 1, length) // -1 because of 0-indexing

	return
}

day8_series :: proc(input: string, is_part2 := false) -> (result: string) {
	start, length, seed := parse_input(input)

	if is_part2 {start += 100_000_000_000_000}

	start -= 1 // zero-indexing

	result_bytes := make([dynamic]u8, 0, length)

	for idx in start ..< start + length {
		idx := idx
		n: int

		if idx < len(seed) {
			n = idx
		} else {
			n = positive_quadratic_root(1, 1, -2 * idx + 2 * len(seed))
			if n >= len(seed) {
				for idx >= len(seed) {
					s_prev := series_sum(n - 1, len(seed))

					local_idx := idx - s_prev

					rev_local_idx := n - local_idx

					idx = n + rev_local_idx

					n = positive_quadratic_root(1, 1, -2 * idx + 2 * len(seed))
				}

        n = idx
			}
		}

		append(&result_bytes, seed[n])
	}

	result = string(result_bytes[:])

	return
}

// answer is rounded to nearest int
positive_quadratic_root :: proc(a, b, c: int) -> int {
	return int((f64(-b) + math.sqrt(f64(math.pow(f64(b), 2) - f64(4 * a * c)))) / f64(2 * a))
}

// 1 + 2 + 3 + 4 ...
// n: the n-th
series_sum :: proc(n: int, a: int) -> int {
	return (n + 1) * (n + 2) / 2 + a
}

@(test)
quadrative_root :: proc(t: ^testing.T) {
	testing.expect_value(t, positive_quadratic_root(1, 1, -2 * 13 + 2 * 5), 3)
	testing.expect_value(t, positive_quadratic_root(1, 1, -2 * 46 + 2 * 5), 8)
	testing.expect_value(t, positive_quadratic_root(1, 1, -2 * 5 + 2 * 5), 0)
	testing.expect_value(t, positive_quadratic_root(1, 1, -2 * 8 + 2 * 5), 2)

	free_all(context.temp_allocator)
}

@(test)
day_7_part1 :: proc(t: ^testing.T) {
	// testing.expect_value(t, day5_naive("???")[0], 1)

	free_all(context.temp_allocator)
}

@(test)
day_7_part_2 :: proc(t: ^testing.T) {
}
